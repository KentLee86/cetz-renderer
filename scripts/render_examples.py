#!/usr/bin/env python3
"""Discover, render, and verify the outputs shipped with repository examples."""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path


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
    parser.add_argument(
        "--example",
        metavar="NAME",
        help="Render only examples/NAME/NAME.typ",
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="List automatically discovered example names and exit",
    )
    return parser.parse_args()


def discover_examples(root: Path) -> list[Path]:
    examples_root = root / "examples"
    root_sources = sorted(examples_root.glob("*.typ"))
    if root_sources:
        names = ", ".join(path.name for path in root_sources)
        raise SystemExit(
            f"examples must use examples/NAME/NAME.typ directories; found: {names}"
        )

    sources: list[Path] = []
    for directory in sorted(examples_root.iterdir()):
        if not directory.is_dir() or directory.name.startswith("."):
            continue
        source = directory / f"{directory.name}.typ"
        if not source.is_file():
            raise SystemExit(f"example entrypoint not found: {source.relative_to(root)}")
        sources.append(source.relative_to(root))

    if not sources:
        raise SystemExit("no examples found under examples/NAME/NAME.typ")
    return sources


def outputs_present(directory: Path, stem: str) -> bool:
    return (
        (directory / f"{stem}.pdf").is_file()
        and any(directory.glob(f"{stem}*.svg"))
        and any(directory.glob(f"{stem}*.png"))
    )


def main() -> int:
    args = parse_args()
    root = Path(__file__).resolve().parents[1]
    renderer = args.renderer
    sources = discover_examples(root)
    if args.list:
        for source in sources:
            print(source.parent.name)
        return 0

    if args.example:
        sources = [source for source in sources if source.parent.name == args.example]
        if not sources:
            available = ", ".join(source.parent.name for source in discover_examples(root))
            raise SystemExit(f"unknown example '{args.example}'; available: {available}")

    if not renderer.is_absolute():
        renderer = root / renderer
    if not renderer.is_file():
        raise SystemExit(f"renderer not found: {renderer}")

    for source in sources:
        output_directory = root / source.parent
        if not args.force and outputs_present(output_directory, source.stem):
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

        if not outputs_present(output_directory, source.stem):
            raise SystemExit(f"SVG, PNG, or PDF output was not generated for: {source}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
