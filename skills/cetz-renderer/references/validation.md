# Renderer validation

Run the narrow check first, then the complete gate:

```powershell
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo test
cargo run -- render --root . --format all --output-dir rendered-rs --json examples/editor-export/editor-export.typ
```

## Match evidence to the claim

- Engine or export: run unit tests and an SVG+PNG+PDF smoke render.
- Font: disable system fonts, omit external font paths, require no missing-font
  warning, verify signatures, and inspect glyphs.
- Visual example: inspect rendered PNG, SVG, and PDF, not only exit status.
- CLI or HTTP: verify JSON fields, warnings, paths, and multi-page names.
- Daemon: verify health, warm-up, changed-source visibility, unique job
  directories, bounded concurrency, and overload HTTP 429.
- Performance: use an already-built release binary; distinguish cold one-shot
  from warmed daemon requests and record machine, workload, formats, cache
  state, workers, queue capacity, and concurrency.

Use this release command for measured one-shot runs:

```powershell
cargo build --release
target/release/cetz-render.exe render --root . --format all --output-dir rendered-rs --json examples/editor-export/editor-export.typ
```

Do not present build duration as render duration. Treat a single timing sample
as an observation, not a benchmark distribution.
