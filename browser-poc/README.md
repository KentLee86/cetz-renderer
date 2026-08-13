# Browser WASM PoC

This proof of concept compiles an in-memory, single-page Typst/CeTZ source and
exports SVG, PNG, and PDF entirely inside the browser. It does not use the native
CLI or HTTP daemon. CeTZ 0.5.2, its Oxifmt 1.0.0 dependency, and the
`cetz_core.wasm` plugin are vendored and resolved from memory.

```powershell
just browser-poc-build
just browser-poc-serve
```

Then open `http://127.0.0.1:8000` on this PC or `http://<PC-LAN-IP>:8000` on a
phone connected to the same network. The development server listens on all
interfaces. The build recipe installs the pinned `wasm-bindgen-cli` under
`target/wasm-tools` when it is not already available.

Current PoC limits:

- exactly one output page;
- one in-memory source file;
- embedded Noto Sans KR only;
- only the bundled `@preview/cetz:0.5.2` package is available;
- no Web Worker or production cache strategy.

The build produces four browser-testable variants under `web/pkg`: `full`,
`full-opt`, `svg-only`, and `svg-only-opt`. The development server serves
precompressed Brotli or gzip WASM sidecars when the browser supports them.
