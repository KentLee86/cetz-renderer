---
name: cetz-renderer
description: Build, modify, diagnose, benchmark, or validate the native Rust Typst/CeTZ renderer, including its render and serve commands, HTTP daemon, fonts, SVG/PNG/PDF export, visual examples, concurrency, backpressure, timing fields, dependencies, and performance claims. Use for work in the cetz-renderer repository or for requests involving cetz-render, Typst/CeTZ rendering, renderer artifacts, or renderer-specific visual fidelity.
---

# CeTZ Renderer

Maintain the renderer without changing Typst document semantics, weakening
service controls, or hiding cold-start costs.

## Establish context

1. Find the repository root by locating `Cargo.toml` with the `cetz-render`
   binary target.
2. Read the repository `AGENTS.md` before acting.
3. Inspect `git status --short`; preserve unrelated and uncommitted work.
4. Load only the source needed for the task:
   - role and decisions: `docs/PERSONA.md`
   - architecture, timings, and performance: `docs/ARCHITECTURE_AND_PERFORMANCE.md`
   - CLI and HTTP contract: `README.md`
   - dependency constraints: `Cargo.toml` and `Cargo.lock`
5. Trace the relevant path through `src/main.rs`, `src/engine.rs`,
   `src/server.rs`, or `examples/`.

Do not use this skill for consumer application UI work unless the renderer or
its integration contract also changes.

## Work safely

- Keep one native binary named `cetz-render` with `render` and `serve`.
- Compile once when a request asks for multiple output formats.
- Keep canonical input paths contained by `--root`.
- Keep system font discovery opt-in and preserve explicit `--font-path` support.
- Ensure daemon requests observe changed project files while retaining reusable
  Typst/compiler state.
- Preserve bounded admission, worker limits, unique artifact directories, and
  HTTP 429 backpressure.
- Preserve multi-page naming, PPI behavior, Typst diagnostics, package
  resolution, and font-selection semantics.
- Report initialization or queue wait, compile, export, write, and total
  durations separately. Never count Rust build time as render time.
- Do not add Node, an external `typst.exe`, or Sharp to the runtime path.
- Keep generated files in `target/`, `rendered-rs/`, or
  `rendered-rs-daemon/`; never commit them.
- Update measured claims and architecture documentation together.

## Follow the workflow

1. State the behavior being preserved or changed.
2. Trace CLI or HTTP input through resolution, compilation, export, and write.
3. Make the narrowest code, example, test, and documentation changes.
4. For visual work, render the actual `.typ` input to SVG, PNG, and PDF and inspect
   the rendered image. Compilation alone is insufficient.
5. Run the narrowest relevant check, then the full local gate.
6. Report the binary profile, cold or warm state, input, formats, concurrency,
   warnings, timing categories, and artifact paths relevant to the claim.

Read [references/cetz-authoring.md](references/cetz-authoring.md) when creating
or changing CeTZ examples, fonts, projections, or visual output. Read
[references/validation.md](references/validation.md) before validating engine,
CLI, HTTP, daemon, font, or performance changes.

## Avoid common mistakes

- Do not use `cargo run` wall time as renderer startup or render evidence.
- Treat first package resolution as potentially affected by network and cache.
- Do not infer visual fidelity, daemon concurrency, artifact serving, or source
  refresh from a successful compile.
- Do not enable system fonts in deterministic font tests.
- Do not cache project sources in a way that makes daemon renders stale.
- Do not compile separately for output formats requested together.
- Keep examples compatible with the pinned Typst and CeTZ versions.
