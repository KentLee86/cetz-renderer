# CeTZ Renderer

[한국어](README.ko.md)

CeTZ Renderer turns Typst and CeTZ documents into production-quality SVG and
high-resolution PNG and PDF. Use it for technical diagrams, hardware front panels,
embedded UI mockups, report graphics, product illustrations, and other visuals
that need deterministic, scriptable output.

One native Rust binary provides both a single-file CLI and a concurrent HTTP
rendering service. Typst compilation, CeTZ package resolution, embedded fonts,
SVG export, PNG rasterization, and PDF export all run in-process; `typst.exe`, Node, and
Sharp are not launched.

## What you can build

The examples cover more than basic shapes:

| Example | What it demonstrates |
| --- | --- |
| [`editor-export.typ`](examples/editor-export/editor-export.typ) | Named shapes, connectors, rotation, and editor-generated CeTZ source |
| [`embedded-noto.typ`](examples/embedded-noto/embedded-noto.typ) | Korean, English, numbers, and the embedded Noto Sans KR font |
| [`korean-business-forms.typ`](examples/korean-business-forms/korean-business-forms.typ) | A two-page Korean quotation and transaction statement with itemized totals and VAT |
| [`company-risk-card.typ`](examples/company-risk-card/company-risk-card.typ) | Report cards, icons, score rings, badges, and structured information panels |
| [`ddr3l-power-domain.typ`](examples/ddr3l-power-domain/ddr3l-power-domain.typ) | Dense technical diagrams, package pins, circuit symbols, and aligned annotations |
| [`serial-protocol.typ`](examples/serial-protocol/serial-protocol.typ) | Reusable packet components and a nine-page Korean UART specification; the README previews pages 1-2 |
| [`uv-meter-front.typ`](examples/uv-meter-front/uv-meter-front.typ) | Industrial instrument panels, segmented LCDs, labels, and tactile controls |
| [`monstar-deck-front.typ`](examples/monstar-deck-front/monstar-deck-front.typ) | Product front views, display grids, bezels, and status interfaces |
| [`monstar-deck-isometric.typ`](examples/monstar-deck-isometric/monstar-deck-isometric.typ) | Raised three-quarter product illustrations with visible front and side surfaces |

## Outputs and integration

- **SVG** preserves vector geometry for documentation, web use, and further editing.
- **PNG** rasterizes at a caller-selected PPI for reports, previews, and UI assets.
- **PDF** provides a single portable document, including all pages of multi-page inputs.
- **Both** compiles the Typst document once, then exports SVG and PNG from the
  same compiled pages.
- **All** compiles once and exports SVG, PNG, and PDF together.
- **CLI** supports local files, scripts, build pipelines, and batch jobs.
- **HTTP daemon** provides warm, bounded-concurrency rendering for applications
  and services.

Multi-page inputs produce numbered SVG/PNG files and one multi-page PDF.
System font discovery is disabled by default; Noto Sans KR Regular is embedded
for deterministic Korean and Latin text rendering.

## Build

```powershell
cargo build --release
```

The binary is `target/release/cetz-render.exe`.

## Single-file converter

Each example ships with its Typst source plus rendered SVG, PNG, and PDF outputs. Release
packaging refreshes every output first, then includes the complete `examples/`
directory in the archive. Examples follow `examples/NAME/NAME.typ`; the render
script discovers these folders automatically, so adding an example does not
require editing the justfile. Use `just render-example NAME` for one example or
`just render-examples` for all examples.

### CeTZ editor export

[Typst source](examples/editor-export/editor-export.typ) · [SVG output](examples/editor-export/editor-export.svg) · [PNG output](examples/editor-export/editor-export.png) · [PDF output](examples/editor-export/editor-export.pdf)

<p><img src="examples/editor-export/editor-export.png" alt="CeTZ editor export preview" width="620"></p>

```powershell
# SVG
target/release/cetz-render.exe render `
  --root . `
  examples/editor-export/editor-export.typ

# SVG, PNG, and PDF from one Typst compilation
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  --json `
  examples/editor-export/editor-export.typ

# Local CeTZ checkout import
target/release/cetz-render.exe render `
  --root ../cetz `
  --format all `
  ../cetz/rendered/local-demo.typ
```

System font scanning is disabled by default. Use `--system-fonts` or repeated `--font-path DIR` options when a document needs additional fonts.

### Embedded Korean font

Noto Sans KR Regular is embedded in the binary. This example renders Korean,
English, and numbers to SVG, PNG, and PDF without enabling system fonts or supplying a
font path:

[Typst source](examples/embedded-noto/embedded-noto.typ) · [SVG output](examples/embedded-noto/embedded-noto.svg) · [PNG output](examples/embedded-noto/embedded-noto.png) · [PDF output](examples/embedded-noto/embedded-noto.pdf)

<p><img src="examples/embedded-noto/embedded-noto.png" alt="Embedded Korean font preview" width="620"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  --json `
  examples/embedded-noto/embedded-noto.typ
```

### DDR3L power-domain diagram

This dense technical example shows package pins, power rails, circuit symbols,
and aligned annotations:

[Typst source](examples/ddr3l-power-domain/ddr3l-power-domain.typ) · [SVG output](examples/ddr3l-power-domain/ddr3l-power-domain.svg) · [PNG output](examples/ddr3l-power-domain/ddr3l-power-domain.png) · [PDF output](examples/ddr3l-power-domain/ddr3l-power-domain.pdf)

<p><img src="examples/ddr3l-power-domain/ddr3l-power-domain.png" alt="DDR3L power-domain diagram preview" width="720"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/ddr3l-power-domain/ddr3l-power-domain.typ
```

### Company risk card

The company risk-card example keeps its source in a dedicated example folder
and uses only CeTZ primitives plus the embedded Korean font:

[Typst source](examples/company-risk-card/company-risk-card.typ) · [SVG output](examples/company-risk-card/company-risk-card.svg) · [PNG output](examples/company-risk-card/company-risk-card.png) · [PDF output](examples/company-risk-card/company-risk-card.pdf)

<p><img src="examples/company-risk-card/company-risk-card.png" alt="Company risk card preview" width="720"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/company-risk-card/company-risk-card.typ
```

### Korean quotation and transaction statement

This two-page A4 example combines a Korean quotation and transaction statement.
It exercises company-information panels, itemized tables, VAT summaries, payment
conditions, balances, and custom vector logo and seal assets using only the embedded font:

[Typst source](examples/korean-business-forms/korean-business-forms.typ) ·
[Page 1 SVG](examples/korean-business-forms/korean-business-forms-001.svg) ·
[Page 2 SVG](examples/korean-business-forms/korean-business-forms-002.svg) ·
[PDF output](examples/korean-business-forms/korean-business-forms.pdf)

<p>
  <img src="examples/korean-business-forms/korean-business-forms-001.png" alt="Korean quotation preview" width="390">
  <img src="examples/korean-business-forms/korean-business-forms-002.png" alt="Korean transaction statement preview" width="390">
</p>

```powershell
target/debug/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/korean-business-forms/korean-business-forms.typ
```

### Serial protocol specification

The nine-page serial protocol example demonstrates a reusable Typst component
module for packet frames, command cards, parameter tables, and callouts. It
derives SOF, LEN, response CMD, and XOR checksum bytes from command-specific
data, then renders a Korean UART datasheet without system fonts. The README
preview intentionally shows only the first two pages:

[Typst source](examples/serial-protocol/serial-protocol.typ) ·
[Component source](examples/serial-protocol/protocol-components.typ) ·
[Page 1 SVG](examples/serial-protocol/serial-protocol-001.svg) ·
[Page 2 SVG](examples/serial-protocol/serial-protocol-002.svg) ·
[PDF output](examples/serial-protocol/serial-protocol.pdf)

<p>
  <img src="examples/serial-protocol/serial-protocol-001.png" alt="Serial protocol preview page 1" width="390">
  <img src="examples/serial-protocol/serial-protocol-002.png" alt="Serial protocol preview page 2" width="390">
</p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/serial-protocol/serial-protocol.typ
```

### UV meter front panel

The front-panel example models a UV meter with a segmented LCD and five tactile
buttons:

[Typst source](examples/uv-meter-front/uv-meter-front.typ) · [SVG output](examples/uv-meter-front/uv-meter-front.svg) · [PNG output](examples/uv-meter-front/uv-meter-front.png) · [PDF output](examples/uv-meter-front/uv-meter-front.pdf)

<p><img src="examples/uv-meter-front/uv-meter-front.png" alt="UV meter front-panel preview" width="420"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/uv-meter-front/uv-meter-front.typ
```

### LCD key deck front view

A second front-view device example reconstructs a 3 x 5 LCD key deck with a
narrow system-status display from a physical reference:

[Typst source](examples/monstar-deck-front/monstar-deck-front.typ) · [SVG output](examples/monstar-deck-front/monstar-deck-front.svg) · [PNG output](examples/monstar-deck-front/monstar-deck-front.png) · [PDF output](examples/monstar-deck-front/monstar-deck-front.pdf)

<p><img src="examples/monstar-deck-front/monstar-deck-front.png" alt="LCD key deck front-view preview" width="620"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/monstar-deck-front/monstar-deck-front.typ
```

### LCD key deck isometric view

The same device is also available in a raised three-quarter perspective matched
to the physical reference, with visible front and side surfaces:

[Typst source](examples/monstar-deck-isometric/monstar-deck-isometric.typ) · [SVG output](examples/monstar-deck-isometric/monstar-deck-isometric.svg) · [PNG output](examples/monstar-deck-isometric/monstar-deck-isometric.png) · [PDF output](examples/monstar-deck-isometric/monstar-deck-isometric.pdf)

<p><img src="examples/monstar-deck-isometric/monstar-deck-isometric.png" alt="LCD key deck isometric preview" width="620"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/monstar-deck-isometric/monstar-deck-isometric.typ
```

Use `--format pdf` for PDF only, `--format both` for SVG and PNG, or
`--format all` for all three outputs. Multi-page inputs produce numbered SVG/PNG
files and one multi-page `name.pdf` document.

## Daemon

```powershell
target/release/cetz-render.exe serve `
  --root . `
  --output-root rendered-rs-daemon `
  --bind 127.0.0.1:7439 `
  --workers 8 `
  --queue-capacity 64 `
  --warmup examples/editor-export/editor-export.typ
```

Health:

```powershell
Invoke-RestMethod http://127.0.0.1:7439/health
```

Render:

```powershell
$body = @{
  input = "examples/editor-export/editor-export.typ"
  format = "all"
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
Typst compile, SVG/PNG/PDF export, artifact write, and end-to-end total where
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

After changing this English README, run `just sync-readme-ko`. It uses
`codex exec` to inspect the Git changes and update only `README.ko.md` with
natural Korean while preserving commands, paths, links, and technical meaning.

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
