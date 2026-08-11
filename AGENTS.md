# CeTZ Renderer agent entrypoint

## Mission

Maintain a small, native Rust renderer that turns user-supplied Typst/CeTZ files
into SVG, PNG, and PDF. Optimize both one-shot latency and concurrent daemon throughput
without changing document semantics or hiding cold-start costs.

## Read first

Load only what the task needs:

| Task | Source of truth |
| --- | --- |
| Role and decision criteria | `docs/PERSONA.md` |
| Architecture, timing fields, performance rationale | `docs/ARCHITECTURE_AND_PERFORMANCE.md` |
| CLI and HTTP usage | `README.md` |
| Dependency and toolchain constraints | `Cargo.toml`, `Cargo.lock` |

## Repository map

- `src/main.rs`: CLI parsing, `render` and `serve` entrypoints, warm-up.
- `src/engine.rs`: Typst world, path containment, compile, SVG/PNG/PDF export, writes.
- `src/server.rs`: HTTP routes, bounded admission queue, worker pool, artifacts.
- `examples/`: runnable Typst/CeTZ inputs used for smoke verification.
- `docs/`: architectural decisions and project persona.
- `paseo.json`: supervised build, test, smoke-render, and daemon entrypoints.

## Required behavior

- Keep `render` and `serve` in one binary named `cetz-render`.
- Compile once when a request asks for multiple output formats.
- Keep inputs inside `--root`; do not weaken canonical-path containment.
- Keep system font discovery disabled unless the caller opts in.
- Preserve bounded concurrency and HTTP 429 backpressure.
- Ensure daemon requests observe changed project files while retaining reusable
  Typst/compiler state.
- Report engine initialization or queue wait, compile, export, write, and total
  duration separately. Never present build time as render time.
- Avoid adding Node, an external `typst.exe`, or Sharp to the runtime path.

## Validation

Run the narrowest relevant checks, then the full local gate before committing:

```powershell
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo test
cargo run -- render --root . --format all --output-dir rendered-rs --json examples/editor-export/editor-export.typ
```

Generated files belong in `target/`, `rendered-rs/`, or
`rendered-rs-daemon/`; never commit them. Update documentation and measured
claims together when timing fields or execution paths change.
