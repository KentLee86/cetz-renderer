#!/usr/bin/env python3
"""Render and verify the SVG/PNG outputs shipped with repository examples."""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path


EXAMPLES = (
    (
        Path("examples/editor-export.typ"),
        (
            Path("examples/editor-export.svg"),
            Path("examples/editor-export.png"),
            Path("examples/editor-export.pdf"),
        ),
    ),
    (
        Path("examples/embedded-noto/embedded-noto.typ"),
        (
            Path("examples/embedded-noto/embedded-noto.svg"),
            Path("examples/embedded-noto/embedded-noto.png"),
            Path("examples/embedded-noto/embedded-noto.pdf"),
        ),
    ),
    (
        Path("examples/company-risk-card/company-risk-card.typ"),
        (
            Path("examples/company-risk-card/company-risk-card.svg"),
            Path("examples/company-risk-card/company-risk-card.png"),
            Path("examples/company-risk-card/company-risk-card.pdf"),
        ),
    ),
    (
        Path("examples/serial-protocol/serial-protocol.typ"),
        (
            Path("examples/serial-protocol/serial-protocol-001.svg"),
            Path("examples/serial-protocol/serial-protocol-001.png"),
            Path("examples/serial-protocol/serial-protocol-002.svg"),
            Path("examples/serial-protocol/serial-protocol-002.png"),
            Path("examples/serial-protocol/serial-protocol.pdf"),
        ),
    ),
    (
        Path("examples/uv-meter-front.typ"),
        (
            Path("examples/uv-meter-front.svg"),
            Path("examples/uv-meter-front.png"),
            Path("examples/uv-meter-front.pdf"),
        ),
    ),
    (
        Path("examples/monstar-deck-front.typ"),
        (
            Path("examples/monstar-deck-front.svg"),
            Path("examples/monstar-deck-front.png"),
            Path("examples/monstar-deck-front.pdf"),
        ),
    ),
    (
        Path("examples/monstar-deck-isometric.typ"),
        (
            Path("examples/monstar-deck-isometric.svg"),
            Path("examples/monstar-deck-isometric.png"),
            Path("examples/monstar-deck-isometric.pdf"),
        ),
    ),
)


def default_renderer() -> Path:
    executable = "cetz-render.exe" if sys.platform == "win32" else "cetz-render"
    return Path("target/release") / executable


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--renderer",
        type=Path,
        default=default_renderer(),
        help="Path to the built cetz-render executable",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Refresh every preview instead of rendering only missing outputs",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    root = Path(__file__).resolve().parents[1]
    renderer = args.renderer
    if not renderer.is_absolute():
        renderer = root / renderer
    if not renderer.is_file():
        raise SystemExit(f"renderer not found: {renderer}")

    for source, outputs in EXAMPLES:
        absolute_outputs = tuple(root / output for output in outputs)
        if not args.force and all(output.is_file() for output in absolute_outputs):
            print(f"preview present: {source}")
            continue

        print(f"rendering preview: {source}")
        subprocess.run(
            [
                str(renderer),
                "render",
                "--root",
                ".",
                "--format",
                "all",
                "--output-dir",
                str(source.parent),
                str(source),
            ],
            cwd=root,
            check=True,
        )

        missing = [str(output) for output in absolute_outputs if not output.is_file()]
        if missing:
            raise SystemExit(f"expected preview was not generated: {', '.join(missing)}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
