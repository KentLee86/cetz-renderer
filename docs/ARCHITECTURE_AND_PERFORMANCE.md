# Architecture and performance

## Project boundary

CeTZ Renderer is an independent Rust project. It does not depend on the CeTZ
Studio application repository. A caller supplies a Typst/CeTZ `.typ` file and
receives SVG, PNG, PDF, or a supported combination. Applications should integrate through the executable,
HTTP API, or a pinned Git submodule.

## Execution paths

- `cetz-render render` starts the embedded Typst engine, compiles one file, exports
  requested formats, writes artifacts, and exits.
- `cetz-render serve` retains the engine, fonts, package resolver, CeTZ/WASM state,
  and Typst memoization cache in one process.
- The daemon uses a bounded worker semaphore and admission queue. Full admission
  returns HTTP 429 instead of growing memory without limit.
- SVG, PNG, and PDF requested together are exported from one compiled Typst document.
- Project source files are resolved on every request so edits are observed while
  reusable compiler state remains warm.
- The binary includes Typst's default font set plus Noto Sans KR Regular. The
  latter is available without system font discovery or an explicit font path.

## Measured reference

Measurement environment: Windows 11 Pro, Ryzen 9 7950X3D, Rust release build,
Typst 0.14.2, CeTZ 0.5.2, system-font discovery disabled.

| Path | Init / queue | Compile | SVG + PNG export | Write | End-to-end |
| --- | ---: | ---: | ---: | ---: | ---: |
| One-shot cold CLI | 5.70 ms | 49.13 ms | 1.18 ms | 0.92 ms | 57.11 ms |
| Warmed daemon request | 0.004 ms | 1.37 ms | 1.11 ms | 1.20 ms | 4.27 ms |

Eight concurrent warmed requests completed in 24.0 ms batch wall time, about
334 jobs/s for the representative document. A more complex local CeTZ document
with grids, hobby curves, and `cetz-core.wasm` took 527.9 ms in a cold one-shot
release process.

The Noto Sans KR addition was measured separately on the same Windows machine
with the release binary and `examples/editor-export/editor-export.typ`. These are single-run
before/after observations, not a replacement for the reference benchmark above.

| Font set | Binary size | Init | Compile | Export | Write | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Typst defaults | 45,782,016 bytes | 6.01 ms | 54.46 ms | 1.26 ms | 1.42 ms | 63.34 ms |
| Defaults + Noto Sans KR Regular | 50,430,976 bytes | 8.68 ms | 49.22 ms | 1.10 ms | 1.01 ms | 60.16 ms |

Embedding the 4,644,748-byte font increased the stripped executable by
4,648,960 bytes (4.43 MiB). Initialization increased by 2.67 ms in this sample;
the other timing differences are normal single-run variation and should not be
attributed to the font change.

These values are workload- and machine-specific. JSON responses expose engine
initialization or queue wait, compile, export, write, and total duration so each
deployment can collect its own distribution.

## Why time is spent there

- Cold compilation initializes embedded fonts, including Noto Sans KR Regular,
  resolves package sources, loads
  CeTZ/WASM, evaluates Typst/CeTZ functions, and fills memoization caches.
- A compiled executable removes Rust build time and external process startup, but
  cannot precompute document-dependent Typst/CeTZ evaluation.
- `--warmup` moves representative cold work before the HTTP listener accepts user
  traffic.
- Warm PNG rendering still performs rasterization and compression. Request SVG
  only, or reduce PPI, when PNG quality is not required.
- System font enumeration is intentionally off by default. Enable `--system-fonts`
  only when necessary, or supply a small explicit `--font-path`.

## Recommended deployment

Build once with `cargo build --release`, run one daemon per machine, start with
4–8 workers, configure a bounded queue, and warm up with a representative CeTZ
document. Measure actual queue and render timings before increasing concurrency.
