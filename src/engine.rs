use std::fs;
use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};

use anyhow::{Context, Result, bail};
use serde::Serialize;
use typst::layout::PagedDocument;
use typst_as_lib::file_resolver::FileSystemResolver;
use typst_as_lib::typst_kit_options::TypstKitFontOptions;
use typst_as_lib::{TypstEngine, TypstTemplateCollection};

pub const TYPST_VERSION: &str = "0.14.2";
const NOTO_SANS_KR_REGULAR: &[u8] = include_bytes!("../assets/fonts/NotoSansKR-Regular.otf");

#[derive(Debug, Clone)]
pub struct EngineConfig {
    pub root: PathBuf,
    pub system_fonts: bool,
    pub font_paths: Vec<PathBuf>,
    pub cache_generations: usize,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum OutputFormat {
    Svg,
    Png,
    Pdf,
}

#[derive(Debug)]
pub struct Artifact {
    pub format: OutputFormat,
    pub page: Option<usize>,
    pub file_name: String,
    pub bytes: Vec<u8>,
}

#[derive(Debug)]
pub struct RenderOutcome {
    pub input: PathBuf,
    pub compile_duration: Duration,
    pub export_duration: Duration,
    pub warnings: Vec<String>,
    pub artifacts: Vec<Artifact>,
}

#[derive(Debug, Serialize)]
pub struct WrittenArtifact {
    pub format: OutputFormat,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub page: Option<usize>,
    pub path: PathBuf,
    pub bytes: usize,
}

pub struct Renderer {
    root: PathBuf,
    engine: TypstEngine<TypstTemplateCollection>,
    initialization_duration: Duration,
}

impl Renderer {
    pub fn new(config: EngineConfig) -> Result<Self> {
        let initialization_started = Instant::now();
        let root = config
            .root
            .canonicalize()
            .with_context(|| format!("failed to resolve root {}", config.root.display()))?;

        let font_options = TypstKitFontOptions::new()
            .include_system_fonts(config.system_fonts)
            .include_embedded_fonts(true)
            .include_dirs(config.font_paths);

        // Do not wrap the project resolver in typst-as-lib's source cache: daemon
        // jobs must observe file changes. Typst/comemo still caches unchanged work.
        let mut builder = TypstEngine::builder()
            .fonts([NOTO_SANS_KR_REGULAR])
            .search_fonts_with(font_options)
            .add_file_resolver(FileSystemResolver::new(root.clone()))
            .with_package_file_resolver();
        builder.comemo_evict_max_age(Some(config.cache_generations));

        let engine = builder.build();
        Ok(Self {
            root,
            engine,
            initialization_duration: initialization_started.elapsed(),
        })
    }

    pub fn root(&self) -> &Path {
        &self.root
    }

    pub fn initialization_duration(&self) -> Duration {
        self.initialization_duration
    }

    pub fn resolve_input(&self, input: &Path) -> Result<(PathBuf, String)> {
        let absolute = if input.is_absolute() {
            input.to_path_buf()
        } else {
            self.root.join(input)
        };
        let canonical = absolute
            .canonicalize()
            .with_context(|| format!("input does not exist: {}", absolute.display()))?;
        if !canonical.is_file() {
            bail!("input is not a file: {}", canonical.display());
        }
        if canonical.extension().and_then(|value| value.to_str()) != Some("typ") {
            bail!("input must have a .typ extension: {}", canonical.display());
        }
        let relative = canonical.strip_prefix(&self.root).with_context(|| {
            format!(
                "input {} is outside configured root {}",
                canonical.display(),
                self.root.display()
            )
        })?;
        let virtual_path = relative.to_string_lossy().replace('\\', "/");
        Ok((canonical, virtual_path))
    }

    pub fn render(
        &self,
        input: &Path,
        formats: &[OutputFormat],
        ppi: f32,
    ) -> Result<RenderOutcome> {
        if !ppi.is_finite() || ppi <= 0.0 {
            bail!("ppi must be a positive number");
        }
        let (canonical, virtual_path) = self.resolve_input(input)?;

        let compile_started = Instant::now();
        let warned = self
            .engine
            .compile::<_, PagedDocument>(virtual_path.as_str());
        let compile_duration = compile_started.elapsed();
        let warnings = warned
            .warnings
            .iter()
            .map(|warning| format!("{warning:?}"))
            .collect();
        let document = warned.output.map_err(|error| anyhow::anyhow!(error))?;
        if document.pages.is_empty() {
            bail!("Typst produced no pages");
        }

        let export_started = Instant::now();
        let stem = canonical
            .file_stem()
            .and_then(|value| value.to_str())
            .context("input has no valid UTF-8 file stem")?;
        let many_pages = document.pages.len() > 1;
        let page_format_count = formats
            .iter()
            .filter(|format| **format != OutputFormat::Pdf)
            .count();
        let mut artifacts = Vec::with_capacity(
            document.pages.len() * page_format_count
                + usize::from(formats.contains(&OutputFormat::Pdf)),
        );
        for (index, page) in document.pages.iter().enumerate() {
            let page_number = index + 1;
            for format in formats {
                let extension = match format {
                    OutputFormat::Svg => "svg",
                    OutputFormat::Png => "png",
                    OutputFormat::Pdf => continue,
                };
                let file_name = if many_pages {
                    format!("{stem}-{page_number:03}.{extension}")
                } else {
                    format!("{stem}.{extension}")
                };
                let bytes = match format {
                    OutputFormat::Svg => typst_svg::svg(page).into_bytes(),
                    OutputFormat::Png => typst_render::render(page, ppi / 72.0)
                        .encode_png()
                        .context("failed to encode PNG")?,
                    OutputFormat::Pdf => unreachable!("PDF is exported as one document"),
                };
                artifacts.push(Artifact {
                    format: *format,
                    page: Some(page_number),
                    file_name,
                    bytes,
                });
            }
        }

        if formats.contains(&OutputFormat::Pdf) {
            let bytes = typst_pdf::pdf(&document, &typst_pdf::PdfOptions::default())
                .map_err(|error| anyhow::anyhow!("PDF export failed: {error:?}"))?;
            artifacts.push(Artifact {
                format: OutputFormat::Pdf,
                page: None,
                file_name: format!("{stem}.pdf"),
                bytes,
            });
        }

        Ok(RenderOutcome {
            input: canonical,
            compile_duration,
            export_duration: export_started.elapsed(),
            warnings,
            artifacts,
        })
    }
}

pub fn write_artifacts(outcome: &RenderOutcome, output_dir: &Path) -> Result<Vec<WrittenArtifact>> {
    fs::create_dir_all(output_dir)
        .with_context(|| format!("failed to create {}", output_dir.display()))?;
    outcome
        .artifacts
        .iter()
        .map(|artifact| {
            let path = output_dir.join(&artifact.file_name);
            fs::write(&path, &artifact.bytes)
                .with_context(|| format!("failed to write {}", path.display()))?;
            Ok(WrittenArtifact {
                format: artifact.format,
                page: artifact.page,
                path,
                bytes: artifact.bytes.len(),
            })
        })
        .collect()
}

pub fn millis(duration: Duration) -> f64 {
    duration.as_secs_f64() * 1000.0
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn milliseconds_are_fractional() {
        assert_eq!(millis(Duration::from_micros(1250)), 1.25);
    }

    #[test]
    fn embedded_noto_renders_without_system_fonts() {
        let renderer = Renderer::new(EngineConfig {
            root: PathBuf::from(env!("CARGO_MANIFEST_DIR")),
            system_fonts: false,
            font_paths: Vec::new(),
            cache_generations: 10,
        })
        .expect("renderer should initialize with embedded fonts");

        let outcome = renderer
            .render(
                Path::new("examples/embedded-noto/embedded-noto.typ"),
                &[OutputFormat::Svg, OutputFormat::Png, OutputFormat::Pdf],
                144.0,
            )
            .expect("embedded Noto example should render");

        assert!(
            outcome.warnings.is_empty(),
            "warnings: {:?}",
            outcome.warnings
        );
        assert_eq!(outcome.artifacts.len(), 3);

        let svg = outcome
            .artifacts
            .iter()
            .find(|artifact| artifact.format == OutputFormat::Svg)
            .expect("SVG artifact should exist");
        assert!(svg.bytes.starts_with(b"<svg"));

        let png = outcome
            .artifacts
            .iter()
            .find(|artifact| artifact.format == OutputFormat::Png)
            .expect("PNG artifact should exist");
        assert!(png.bytes.starts_with(b"\x89PNG\r\n\x1a\n"));

        let pdf = outcome
            .artifacts
            .iter()
            .find(|artifact| artifact.format == OutputFormat::Pdf)
            .expect("PDF artifact should exist");
        assert!(pdf.bytes.starts_with(b"%PDF-"));
        assert_eq!(pdf.page, None);
    }
}
