from __future__ import annotations

import re
import shutil
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE_WEB = ROOT / "browser-poc" / "web"
SOURCE_PKG = SOURCE_WEB / "pkg" / "full"
OUTPUT = ROOT / "dist" / "browser-poc-full-br"
WASM_NAME = "cetz_renderer_browser_poc_bg.wasm"
CLOUDFLARE_WASM_NAME = "cetz_renderer_browser_poc_bg.cloudflare-v1.wasm"
EXAMPLES = {
    "editor-export.typ": ROOT / "examples" / "editor-export" / "editor-export.typ",
    "ddr3l-power-domain.typ": ROOT / "examples" / "ddr3l-power-domain" / "ddr3l-power-domain.typ",
    "company-risk-card.typ": ROOT / "examples" / "company-risk-card" / "company-risk-card.typ",
    "uv-meter-front.typ": ROOT / "examples" / "uv-meter-front" / "uv-meter-front.typ",
}


def main() -> None:
    required = [
        SOURCE_WEB / "index.html",
        SOURCE_PKG / "cetz_renderer_browser_poc.js",
        SOURCE_PKG / f"{WASM_NAME}.br",
    ]
    missing = [path for path in required if not path.is_file()]
    if missing:
        joined = "\n".join(str(path) for path in missing)
        raise SystemExit(f"missing browser build artifacts:\n{joined}\nrun: just browser-poc-build")

    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    package_dir = OUTPUT / "pkg" / "full"
    package_dir.mkdir(parents=True)

    index = (SOURCE_WEB / "index.html").read_text(encoding="utf-8")
    index, count = re.subn(r"\s*<nav>.*?</nav>", "", index, count=1, flags=re.DOTALL)
    if count != 1:
        raise SystemExit("failed to remove variant navigation from index.html")
    index = index.replace(
        'const variants = new Set(["full", "full-opt", "svg-only", "svg-only-opt"]);',
        'const variants = new Set(["full"]);',
    )
    index = index.replace(WASM_NAME, CLOUDFLARE_WASM_NAME)
    (OUTPUT / "index.html").write_text(index, encoding="utf-8")

    shutil.copy2(SOURCE_PKG / "cetz_renderer_browser_poc.js", package_dir)
    shutil.copy2(
        SOURCE_PKG / f"{WASM_NAME}.br",
        package_dir / f"{CLOUDFLARE_WASM_NAME}.br",
    )
    example_dir = OUTPUT / "examples"
    example_dir.mkdir()
    for name, source in EXAMPLES.items():
        shutil.copy2(source, example_dir / name)
    shutil.copy2(ROOT / "browser-poc" / "serve.py", OUTPUT / "serve.py")
    (OUTPUT / "README.txt").write_text(
        "CeTZ Renderer browser PoC - Full + Brotli\n\n"
        "Local/LAN server:\n"
        "  python serve.py --directory . --bind 0.0.0.0 --port 8000\n\n"
        "The WASM exists only as .wasm.br. Other static hosts must rewrite the\n"
        ".wasm request to .wasm.br and send Content-Encoding: br plus\n"
        "Content-Type: application/wasm.\n",
        encoding="utf-8",
    )
    size = sum(path.stat().st_size for path in OUTPUT.rglob("*") if path.is_file())
    print(f"created {OUTPUT} ({size} bytes)")


if __name__ == "__main__":
    main()
