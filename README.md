# CeTZ Renderer

CeTZ Renderer turns Typst and CeTZ documents into production-quality SVG and
high-resolution PNG. Use it for technical diagrams, hardware front panels,
embedded UI mockups, report graphics, product illustrations, and other visuals
that need deterministic, scriptable output.

One native Rust binary provides both a single-file CLI and a concurrent HTTP
rendering service. Typst compilation, CeTZ package resolution, embedded fonts,
SVG export, and PNG rasterization all run in-process; `typst.exe`, Node, and
Sharp are not launched.

## What you can build

The examples cover more than basic shapes:

| Example | What it demonstrates |
| --- | --- |
| [`editor-export.typ`](examples/editor-export.typ) | Named shapes, connectors, rotation, and editor-generated CeTZ source |
| [`embedded-noto.typ`](examples/embedded-noto/embedded-noto.typ) | Korean, English, numbers, and the embedded Noto Sans KR font |
| [`company-risk-card.typ`](examples/company-risk-card/company-risk-card.typ) | Report cards, icons, score rings, badges, and structured information panels |
| [`ddr3l-power-domain.typ`](examples/ddr3l-power-domain/ddr3l-power-domain.typ) | Dense technical diagrams, package pins, circuit symbols, and aligned annotations |
| [`uv-meter-front.typ`](examples/uv-meter-front.typ) | Industrial instrument panels, segmented LCDs, labels, and tactile controls |
| [`monstar-deck-front.typ`](examples/monstar-deck-front.typ) | Product front views, display grids, bezels, and status interfaces |
| [`monstar-deck-isometric.typ`](examples/monstar-deck-isometric.typ) | Raised three-quarter product illustrations with visible front and side surfaces |

## Outputs and integration

- **SVG** preserves vector geometry for documentation, web use, and further editing.
- **PNG** rasterizes at a caller-selected PPI for reports, previews, and UI assets.
- **Both** compiles the Typst document once, then exports SVG and PNG from the
  same compiled pages.
- **CLI** supports local files, scripts, build pipelines, and batch jobs.
- **HTTP daemon** provides warm, bounded-concurrency rendering for applications
  and services.

Multi-page inputs produce `name-001.svg`, `name-002.svg`, and equivalent PNG
names. System font discovery is disabled by default; Noto Sans KR Regular is
embedded for deterministic Korean and Latin text rendering.

## Build

```powershell
cargo build --release
```

The binary is `target/release/cetz-render.exe`.

## Single-file converter

```powershell
# SVG
target/release/cetz-render.exe render `
  --root . `
  examples/editor-export.typ

# SVG and PNG from one Typst compilation
target/release/cetz-render.exe render `
  --root . `
  --format both `
  --output-dir rendered-rs `
  --json `
  examples/editor-export.typ

# Local CeTZ checkout import
target/release/cetz-render.exe render `
  --root ../cetz `
  --format both `
  ../cetz/rendered/local-demo.typ
```

Render any bundled example by replacing the final input path. For example:

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format both `
  --output-dir rendered-rs `
  --json `
  examples/ddr3l-power-domain/ddr3l-power-domain.typ
```

Use `--system-fonts` or repeated `--font-path DIR` options when a document needs
fonts beyond the embedded Noto Sans KR face.

## Daemon

```powershell
target/release/cetz-render.exe serve `
  --root . `
  --output-root rendered-rs-daemon `
  --bind 127.0.0.1:7439 `
  --workers 8 `
  --queue-capacity 64 `
  --warmup examples/editor-export.typ
```

Health:

```powershell
Invoke-RestMethod http://127.0.0.1:7439/health
```

Render:

```powershell
$body = @{
  input = "examples/editor-export.typ"
  format = "both"
  ppi = 144
} | ConvertTo-Json

Invoke-RestMethod `
  -Method Post `
  -ContentType "application/json" `
  -Body $body `
  http://127.0.0.1:7439/render
```

Every request receives a unique job directory. Returned `url` values are available below `/artifacts/<job-id>/...`.

The daemon admits at most `workers + queue-capacity` requests. When full, it responds with HTTP 429 instead of creating unbounded work or memory use. Input paths are resolved under `--root` and cannot escape it.

`--warmup` compiles one representative document before the HTTP listener starts,
so font, package, CeTZ/WASM, and memoization cold-start work is not paid by the
first user request. JSON timings separate engine initialization, queue wait,
Typst compile, SVG/PNG export, artifact write, and end-to-end total where
applicable.

## Using it from another repository

This is an independent Git project. A consumer such as CeTZ Studio can invoke
the installed binary or daemon over HTTP. If source-level pinning is preferred,
add this repository as a Git submodule in the consumer; do not copy renderer
source back into the application repository.

See `docs/ARCHITECTURE_AND_PERFORMANCE.md` for component boundaries, measured
timings, and the rationale for the daemon architecture.

## Development

Read `AGENTS.md` first when working with an AI coding agent. It routes repository
knowledge, commands, invariants, and the role definitions in `docs/PERSONA.md`.

### Agent skill

The portable Agent Skills source is `skills/cetz-renderer`. It follows the open
`SKILL.md` format and can be shared by Codex CLI, Claude Code, and other
compatible agents. Install it at project scope with either script:

```powershell
.\scripts\install-agent-skill.ps1
```

```bash
sh scripts/install-agent-skill.sh
```

The installer asks separately about the universal `.agents/skills` target,
Claude Code, Pi, and OpenHands, then offers a symbolic link (recommended) or a
copy. It never replaces an existing target without confirmation. Claude Code
officially supports symlinked skill directories in version 2.1.203 and later;
use copy mode for older versions. Non-interactive dry runs are also available:

```powershell
.\scripts\install-agent-skill.ps1 -Mode Symlink -Yes -DryRun
```

```bash
sh scripts/install-agent-skill.sh --mode symlink --yes --dry-run
```

```powershell
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo test
```

Paseo users can run the same checks or start the daemon from the workspace
Scripts panel. The service receives its assigned port through `PASEO_PORT`; an
explicit `--port` or `--bind` remains available outside Paseo.
