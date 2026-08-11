use std::net::SocketAddr;
use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::time::Instant;

use anyhow::{Context, Result};
use axum::extract::State;
use axum::http::StatusCode;
use axum::response::{IntoResponse, Response};
use axum::routing::{get, post};
use axum::{Json, Router};
use serde::{Deserialize, Serialize};
use tokio::sync::Semaphore;
use tower_http::services::ServeDir;
use tracing::info;
use uuid::Uuid;

use crate::engine::{OutputFormat, Renderer, TYPST_VERSION, millis, write_artifacts};
use crate::{FormatArg, formats_for};

#[derive(Clone)]
pub struct ServerConfig {
    pub bind: SocketAddr,
    pub output_root: PathBuf,
    pub workers: usize,
    pub queue_capacity: usize,
}

#[derive(Clone)]
struct AppState {
    renderer: Arc<Renderer>,
    output_root: Arc<PathBuf>,
    workers: Arc<Semaphore>,
    queue: Arc<Semaphore>,
    worker_count: usize,
    queue_capacity: usize,
}

#[derive(Debug, Deserialize)]
pub struct RenderRequest {
    pub input: PathBuf,
    #[serde(default)]
    pub format: FormatArg,
    #[serde(default = "default_ppi")]
    pub ppi: f32,
}

fn default_ppi() -> f32 {
    144.0
}

#[derive(Debug, Serialize)]
struct ArtifactResponse {
    format: OutputFormat,
    #[serde(skip_serializing_if = "Option::is_none")]
    page: Option<usize>,
    bytes: usize,
    path: PathBuf,
    url: String,
}

#[derive(Debug, Serialize)]
struct RenderResponse {
    job_id: String,
    input: PathBuf,
    queue_wait_ms: f64,
    compile_ms: f64,
    export_ms: f64,
    write_ms: f64,
    total_ms: f64,
    warnings: Vec<String>,
    outputs: Vec<ArtifactResponse>,
}

#[derive(Debug, Serialize)]
struct HealthResponse {
    status: &'static str,
    typst_version: &'static str,
    engine_init_ms: f64,
    root: PathBuf,
    workers: usize,
    available_workers: usize,
    queue_capacity: usize,
    admission_capacity: usize,
    available_admission_slots: usize,
}

#[derive(Debug)]
struct ApiError {
    status: StatusCode,
    message: String,
}

impl ApiError {
    fn internal(error: impl std::fmt::Display) -> Self {
        Self {
            status: StatusCode::INTERNAL_SERVER_ERROR,
            message: error.to_string(),
        }
    }
}

impl IntoResponse for ApiError {
    fn into_response(self) -> Response {
        (
            self.status,
            Json(serde_json::json!({ "error": self.message })),
        )
            .into_response()
    }
}

async fn health(State(state): State<AppState>) -> Json<HealthResponse> {
    Json(HealthResponse {
        status: "ok",
        typst_version: TYPST_VERSION,
        engine_init_ms: millis(state.renderer.initialization_duration()),
        root: state.renderer.root().to_path_buf(),
        workers: state.worker_count,
        available_workers: state.workers.available_permits(),
        queue_capacity: state.queue_capacity,
        admission_capacity: state.worker_count + state.queue_capacity,
        available_admission_slots: state.queue.available_permits(),
    })
}

async fn render_handler(
    State(state): State<AppState>,
    Json(request): Json<RenderRequest>,
) -> Result<Json<RenderResponse>, ApiError> {
    let request_started = Instant::now();
    let queue_permit = state
        .queue
        .clone()
        .try_acquire_owned()
        .map_err(|_| ApiError {
            status: StatusCode::TOO_MANY_REQUESTS,
            message: "render queue is full".to_owned(),
        })?;
    let worker_permit = state
        .workers
        .clone()
        .acquire_owned()
        .await
        .map_err(ApiError::internal)?;
    let queue_wait_ms = millis(request_started.elapsed());

    let renderer = state.renderer.clone();
    let input = request.input.clone();
    let formats = formats_for(request.format);
    let ppi = request.ppi;
    let job_id = Uuid::new_v4().simple().to_string();
    let output_dir = state.output_root.join(&job_id);
    let blocking_output_dir = output_dir.clone();
    let rendered = tokio::task::spawn_blocking(move || -> Result<_> {
        let outcome = renderer.render(&input, &formats, ppi)?;
        let write_started = Instant::now();
        let written = write_artifacts(&outcome, &blocking_output_dir)?;
        Ok((outcome, written, write_started.elapsed()))
    })
    .await
    .map_err(ApiError::internal)?
    .map_err(ApiError::internal)?;

    drop(worker_permit);
    drop(queue_permit);
    let (outcome, written, write_duration) = rendered;
    let outputs = written
        .into_iter()
        .map(|artifact| {
            let file_name = artifact
                .path
                .file_name()
                .and_then(|value| value.to_str())
                .unwrap_or("artifact")
                .to_owned();
            ArtifactResponse {
                format: artifact.format,
                page: artifact.page,
                bytes: artifact.bytes,
                path: artifact.path,
                url: format!("/artifacts/{job_id}/{file_name}"),
            }
        })
        .collect();

    Ok(Json(RenderResponse {
        job_id,
        input: outcome.input,
        queue_wait_ms,
        compile_ms: millis(outcome.compile_duration),
        export_ms: millis(outcome.export_duration),
        write_ms: millis(write_duration),
        total_ms: millis(request_started.elapsed()),
        warnings: outcome.warnings,
        outputs,
    }))
}

pub async fn serve(renderer: Renderer, config: ServerConfig) -> Result<()> {
    if config.workers == 0 {
        anyhow::bail!("workers must be greater than zero");
    }
    let output_root = absolute_directory(&config.output_root)?;
    let state = AppState {
        renderer: Arc::new(renderer),
        output_root: Arc::new(output_root.clone()),
        workers: Arc::new(Semaphore::new(config.workers)),
        queue: Arc::new(Semaphore::new(config.workers + config.queue_capacity)),
        worker_count: config.workers,
        queue_capacity: config.queue_capacity,
    };
    let app = Router::new()
        .route("/health", get(health))
        .route("/render", post(render_handler))
        .nest_service("/artifacts", ServeDir::new(output_root))
        .with_state(state);

    let listener = tokio::net::TcpListener::bind(config.bind)
        .await
        .with_context(|| format!("failed to bind {}", config.bind))?;
    info!(bind = %config.bind, workers = config.workers, "cetz-render daemon ready");
    axum::serve(listener, app)
        .with_graceful_shutdown(async {
            let _ = tokio::signal::ctrl_c().await;
        })
        .await
        .context("HTTP server failed")
}

fn absolute_directory(path: &Path) -> Result<PathBuf> {
    std::fs::create_dir_all(path)
        .with_context(|| format!("failed to create {}", path.display()))?;
    path.canonicalize()
        .with_context(|| format!("failed to resolve {}", path.display()))
}
