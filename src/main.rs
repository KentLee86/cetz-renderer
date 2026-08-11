mod engine;
mod server;

use anyhow::{Context, Result};
use clap::{Args, Parser, Subcommand, ValueEnum};
use engine::{EngineConfig, OutputFormat, Renderer, TYPST_VERSION, millis, write_artifacts};
use serde::{Deserialize, Serialize};
use server::ServerConfig;
use std::net::SocketAddr;
use std::path::PathBuf;
use std::time::Instant;
use tracing_subscriber::EnvFilter;

#[derive(Debug, Parser)]
#[command(
    name = "cetz-render",
    version,
    about = "Native CeTZ/Typst SVG, PNG, and PDF renderer"
)]
struct Cli {
    #[command(subcommand)]
    command: Command,
}

#[derive(Debug, Subcommand)]
enum Command {
    /// Render one Typst/CeTZ file and exit.
    Render(RenderArgs),
    /// Start a long-running HTTP renderer with a bounded worker pool.
    Serve(ServeArgs),
}

#[derive(Debug, Clone, Args)]
struct CommonEngineArgs {
    /// Typst project root. Inputs cannot escape this directory.
    #[arg(long, default_value = ".")]
    root: PathBuf,
    /// Discover all system fonts during startup.
    #[arg(long)]
    system_fonts: bool,
    /// Additional font directories. May be repeated.
    #[arg(long = "font-path")]
    font_paths: Vec<PathBuf>,
    /// Number of recent compilation generations retained by comemo.
    #[arg(long, default_value_t = 10)]
    cache_generations: usize,
}

#[derive(Debug, Args)]
struct RenderArgs {
    /// Input .typ file, absolute or relative to --root.
    input: PathBuf,
    /// Output format.
    #[arg(short, long, value_enum, default_value_t = FormatArg::Svg)]
    format: FormatArg,
    /// Output directory.
    #[arg(short, long, default_value = "rendered-rs")]
    output_dir: PathBuf,
    /// PNG pixels per inch.
    #[arg(long, default_value_t = 144.0)]
    ppi: f32,
    /// Emit a JSON result.
    #[arg(long)]
    json: bool,
    #[command(flatten)]
    engine: CommonEngineArgs,
}

#[derive(Debug, Args)]
struct ServeArgs {
    /// HTTP listen address.
    #[arg(long, default_value = "127.0.0.1:7439")]
    bind: SocketAddr,
    /// Override the listen port. Reads PASEO_PORT for managed workspace services.
    #[arg(long, env = "PASEO_PORT")]
    port: Option<u16>,
    /// Directory used for per-job artifacts.
    #[arg(long, default_value = "rendered-rs-daemon")]
    output_root: PathBuf,
    /// Maximum simultaneously compiling requests.
    #[arg(long, default_value_t = default_workers())]
    workers: usize,
    /// Requests allowed to wait beyond active workers.
    #[arg(long, default_value_t = 64)]
    queue_capacity: usize,
    /// Render this input once before accepting requests to warm compiler caches.
    #[arg(long)]
    warmup: Option<PathBuf>,
    #[command(flatten)]
    engine: CommonEngineArgs,
}

#[derive(Debug, Clone, Copy, Default, ValueEnum, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum FormatArg {
    #[default]
    Svg,
    Png,
    Pdf,
    Both,
    All,
}

pub fn formats_for(format: FormatArg) -> Vec<OutputFormat> {
    match format {
        FormatArg::Svg => vec![OutputFormat::Svg],
        FormatArg::Png => vec![OutputFormat::Png],
        FormatArg::Pdf => vec![OutputFormat::Pdf],
        FormatArg::Both => vec![OutputFormat::Svg, OutputFormat::Png],
        FormatArg::All => vec![OutputFormat::Svg, OutputFormat::Png, OutputFormat::Pdf],
    }
}

#[derive(Debug, Serialize)]
struct CliResponse {
    typst_version: &'static str,
    input: PathBuf,
    engine_init_ms: f64,
    compile_ms: f64,
    export_ms: f64,
    write_ms: f64,
    total_ms: f64,
    warnings: Vec<String>,
    outputs: Vec<engine::WrittenArtifact>,
}

fn default_workers() -> usize {
    std::thread::available_parallelism()
        .map(usize::from)
        .unwrap_or(1)
        .min(8)
}

fn create_renderer(args: &CommonEngineArgs) -> Result<Renderer> {
    Renderer::new(EngineConfig {
        root: args.root.clone(),
        system_fonts: args.system_fonts,
        font_paths: args.font_paths.clone(),
        cache_generations: args.cache_generations,
    })
}

fn run_render(args: RenderArgs) -> Result<()> {
    let total_started = Instant::now();
    let renderer = create_renderer(&args.engine)?;
    let outcome = renderer.render(&args.input, &formats_for(args.format), args.ppi)?;
    let write_started = Instant::now();
    let outputs = write_artifacts(&outcome, &args.output_dir)?;
    let write_duration = write_started.elapsed();
    let response = CliResponse {
        typst_version: TYPST_VERSION,
        input: outcome.input,
        engine_init_ms: millis(renderer.initialization_duration()),
        compile_ms: millis(outcome.compile_duration),
        export_ms: millis(outcome.export_duration),
        write_ms: millis(write_duration),
        total_ms: millis(total_started.elapsed()),
        warnings: outcome.warnings,
        outputs,
    };
    if args.json {
        println!("{}", serde_json::to_string_pretty(&response)?);
    } else {
        for output in &response.outputs {
            println!(
                "{:?} {} ({} bytes)",
                output.format,
                output.path.display(),
                output.bytes
            );
        }
        println!(
            "Typst {}: init {:.2} ms, compile {:.2} ms, export {:.2} ms, write {:.2} ms, total {:.2} ms",
            response.typst_version,
            response.engine_init_ms,
            response.compile_ms,
            response.export_ms,
            response.write_ms,
            response.total_ms
        );
        for warning in &response.warnings {
            eprintln!("warning: {warning}");
        }
    }
    Ok(())
}

#[tokio::main]
async fn main() -> Result<()> {
    tracing_subscriber::fmt()
        .with_env_filter(EnvFilter::try_from_default_env().unwrap_or_else(|_| "info".into()))
        .init();
    let cli = Cli::parse();
    match cli.command {
        Command::Render(args) => run_render(args),
        Command::Serve(args) => {
            let renderer = create_renderer(&args.engine)?;
            if let Some(input) = &args.warmup {
                let started = Instant::now();
                renderer
                    .render(input, &[OutputFormat::Svg], 144.0)
                    .with_context(|| format!("failed to warm up with {}", input.display()))?;
                tracing::info!(elapsed_ms = millis(started.elapsed()), input = %input.display(), "renderer warm-up complete");
            }
            let mut bind = args.bind;
            if let Some(port) = args.port {
                bind.set_port(port);
            }
            server::serve(
                renderer,
                ServerConfig {
                    bind,
                    output_root: args.output_root,
                    workers: args.workers,
                    queue_capacity: args.queue_capacity,
                },
            )
            .await
            .context("daemon stopped")
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn both_expands_to_two_exports() {
        assert_eq!(
            formats_for(FormatArg::Both),
            vec![OutputFormat::Svg, OutputFormat::Png]
        );
    }

    #[test]
    fn all_expands_to_three_exports() {
        assert_eq!(
            formats_for(FormatArg::All),
            vec![OutputFormat::Svg, OutputFormat::Png, OutputFormat::Pdf]
        );
    }

    #[test]
    fn worker_default_is_bounded() {
        assert!((1..=8).contains(&default_workers()));
    }
}
