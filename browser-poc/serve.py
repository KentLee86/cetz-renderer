from __future__ import annotations

import argparse
import functools
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class CompressedWasmHandler(SimpleHTTPRequestHandler):
    def send_head(self):
        requested = Path(self.translate_path(self.path))
        accept_encoding = self.headers.get("Accept-Encoding", "")
        encodings = (
            ("br", requested.with_suffix(requested.suffix + ".br")),
            ("gzip", requested.with_suffix(requested.suffix + ".gz")),
        )
        if requested.suffix == ".wasm":
            for encoding, sidecar in encodings:
                if encoding in accept_encoding and sidecar.is_file():
                    file = sidecar.open("rb")
                    self.send_response(200)
                    self.send_header("Content-Type", "application/wasm")
                    self.send_header("Content-Encoding", encoding)
                    self.send_header("Content-Length", str(sidecar.stat().st_size))
                    self.send_header("Vary", "Accept-Encoding")
                    self.end_headers()
                    return file
        return super().send_head()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--bind", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8000)
    parser.add_argument("--directory", type=Path)
    args = parser.parse_args()
    web_root = args.directory or Path(__file__).resolve().parent / "web"
    web_root = web_root.resolve()
    handler = functools.partial(CompressedWasmHandler, directory=web_root)
    server = ThreadingHTTPServer((args.bind, args.port), handler)
    print(f"Serving {web_root} on http://{args.bind}:{args.port}")
    server.serve_forever()


if __name__ == "__main__":
    main()
