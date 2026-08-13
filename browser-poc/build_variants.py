from __future__ import annotations

import gzip
import json
import shutil
import subprocess
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
POC = ROOT / "browser-poc"
TARGET = POC / "target"
PKG = POC / "web" / "pkg"
WASM_BINDGEN = ROOT / "target" / "wasm-tools" / "bin" / "wasm-bindgen.exe"
WASM_NAME = "cetz_renderer_browser_poc"
EXAMPLES = {
    "editor-export.typ": ROOT / "examples" / "editor-export" / "editor-export.typ",
    "ddr3l-power-domain.typ": ROOT / "examples" / "ddr3l-power-domain" / "ddr3l-power-domain.typ",
    "company-risk-card.typ": ROOT / "examples" / "company-risk-card" / "company-risk-card.typ",
    "uv-meter-front.typ": ROOT / "examples" / "uv-meter-front" / "uv-meter-front.typ",
}


def run(*args: str) -> None:
    subprocess.run(args, cwd=ROOT, check=True)


def bindgen(wasm: Path, output: Path) -> None:
    if output.exists():
        shutil.rmtree(output)
    output.mkdir(parents=True)
    run(
        str(WASM_BINDGEN),
        "--target",
        "web",
        "--out-dir",
        str(output),
        "--out-name",
        WASM_NAME,
        str(wasm),
    )


def optimize(source: Path, output: Path) -> None:
    shutil.copytree(source, output, dirs_exist_ok=True)
    wasm = output / f"{WASM_NAME}_bg.wasm"
    run(
        "npx.cmd",
        "--yes",
        "--package",
        "binaryen@131.0.0",
        "wasm-opt",
        "--all-features",
        "-Oz",
        str(source / wasm.name),
        "-o",
        str(wasm),
    )


def compress(directory: Path) -> dict[str, int]:
    wasm = directory / f"{WASM_NAME}_bg.wasm"
    data = wasm.read_bytes()
    gzip_data = gzip.compress(data, compresslevel=9)
    wasm.with_suffix(".wasm.gz").write_bytes(gzip_data)
    sizes = {"wasm": len(data), "gzip": len(gzip_data)}
    try:
        import brotli

        brotli_data = brotli.compress(data, quality=11)
        wasm.with_suffix(".wasm.br").write_bytes(brotli_data)
        sizes["brotli"] = len(brotli_data)
    except ImportError:
        print("warning: Python brotli module unavailable; skipped .wasm.br")
    return sizes


def main() -> None:
    example_dir = POC / "web" / "examples"
    example_dir.mkdir(parents=True, exist_ok=True)
    for name, source in EXAMPLES.items():
        shutil.copy2(source, example_dir / name)

    run(
        "cargo",
        "build",
        "--manifest-path",
        "browser-poc/Cargo.toml",
        "--release",
        "--target",
        "wasm32-unknown-unknown",
    )
    full_wasm = TARGET / "wasm32-unknown-unknown" / "release" / f"{WASM_NAME}.wasm"
    bindgen(full_wasm, PKG / "full")

    svg_target = TARGET / "svg-only"
    run(
        "cargo",
        "build",
        "--manifest-path",
        "browser-poc/Cargo.toml",
        "--target-dir",
        str(svg_target),
        "--release",
        "--target",
        "wasm32-unknown-unknown",
        "--no-default-features",
    )
    svg_wasm = svg_target / "wasm32-unknown-unknown" / "release" / f"{WASM_NAME}.wasm"
    bindgen(svg_wasm, PKG / "svg-only")

    optimize(PKG / "full", PKG / "full-opt")
    optimize(PKG / "svg-only", PKG / "svg-only-opt")

    report = {
        name: compress(PKG / name)
        for name in ("full", "full-opt", "svg-only", "svg-only-opt")
    }
    (PKG / "sizes.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
