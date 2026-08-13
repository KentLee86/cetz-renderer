set shell := ["bash", "-euo", "pipefail", "-c"]
set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-ExecutionPolicy", "Bypass", "-Command"]

default:
    @just --list

check:
    cargo fmt -- --check
    cargo clippy --all-targets -- -D warnings
    cargo test

render-example example:
    cargo build --release --locked
    python scripts/render_examples.py --force --example "{{example}}"

render-examples:
    cargo build --release --locked
    python scripts/render_examples.py --force

browser-poc-build:
    if (-not (Test-Path 'target/wasm-tools/bin/wasm-bindgen.exe')) { cargo install wasm-bindgen-cli --version 0.2.104 --locked --root target/wasm-tools }
    python browser-poc/build_variants.py

browser-poc-serve: browser-poc-build
    python browser-poc/serve.py --bind 0.0.0.0 --port 8000

browser-poc-package-full-br:
    python browser-poc/package_full_br.py

browser-poc-deploy-cloudflare: browser-poc-package-full-br
    npx --yes wrangler@latest deploy --config browser-poc/cloudflare/wrangler.jsonc

sync-readme-ko:
    codex exec --ephemeral --sandbox workspace-write -C "{{justfile_directory()}}" 'First inspect both git diff -- README.md and git diff --cached -- README.md, then read the complete README.md and README.ko.md. Update only README.ko.md so it reflects the current English README. Preserve Markdown structure, links, images, commands, code, paths, flags, identifiers, filenames, and technical meaning. Write fluent, professional Korean for Korean developers: translate by meaning instead of sentence by sentence, freely reorder or split sentences when that reads more naturally, use idiomatic Korean technical wording, and review the result once specifically to remove translationese and English sentence structure. If the Git diff is empty, still compare the complete documents and synchronize any missing or stale content. Before finishing, verify heading hierarchy, fenced code blocks, and link and image targets against README.md, then confirm that no file except README.ko.md was edited by this command. Do not edit README.md or any other file, and do not commit.'

check-version version:
    python -c "import json, subprocess, sys; raw = subprocess.check_output(['cargo', 'metadata', '--no-deps', '--format-version', '1']); actual = json.loads(raw.decode('utf-8-sig'))['packages'][0]['version']; expected = '{{version}}'; sys.exit(0) if actual == expected else sys.exit(f'Cargo.toml version {actual} does not match requested release {expected}')"

release-build target:
    cargo build --release --locked --target {{target}}

package-windows version: (release-build "x86_64-pc-windows-msvc")
    python scripts/render_examples.py --renderer 'target/x86_64-pc-windows-msvc/release/cetz-render.exe' --force
    if (Test-Path 'dist/cetz-render-v{{version}}-windows-x86_64') { Remove-Item -Recurse -Force 'dist/cetz-render-v{{version}}-windows-x86_64' }
    if (Test-Path 'dist/cetz-render-v{{version}}-windows-x86_64.zip') { Remove-Item -Force 'dist/cetz-render-v{{version}}-windows-x86_64.zip' }
    New-Item -ItemType Directory -Force 'dist/cetz-render-v{{version}}-windows-x86_64' | Out-Null
    Copy-Item 'target/x86_64-pc-windows-msvc/release/cetz-render.exe' 'dist/cetz-render-v{{version}}-windows-x86_64/cetz-render.exe'
    Copy-Item 'README.md','README.ko.md','LICENSE' 'dist/cetz-render-v{{version}}-windows-x86_64/'
    Copy-Item -Recurse 'examples' 'dist/cetz-render-v{{version}}-windows-x86_64/examples'
    Compress-Archive -Path 'dist/cetz-render-v{{version}}-windows-x86_64/*' -DestinationPath 'dist/cetz-render-v{{version}}-windows-x86_64.zip'

package-linux version: (release-build "x86_64-unknown-linux-gnu")
    python scripts/render_examples.py --renderer 'target/x86_64-unknown-linux-gnu/release/cetz-render' --force
    rm -rf 'dist/cetz-render-v{{version}}-linux-x86_64'
    rm -f 'dist/cetz-render-v{{version}}-linux-x86_64.tar.gz'
    mkdir -p 'dist/cetz-render-v{{version}}-linux-x86_64'
    cp 'target/x86_64-unknown-linux-gnu/release/cetz-render' 'dist/cetz-render-v{{version}}-linux-x86_64/cetz-render'
    cp README.md README.ko.md LICENSE 'dist/cetz-render-v{{version}}-linux-x86_64/'
    cp -R examples 'dist/cetz-render-v{{version}}-linux-x86_64/examples'
    tar -C dist -czf 'dist/cetz-render-v{{version}}-linux-x86_64.tar.gz' 'cetz-render-v{{version}}-linux-x86_64'

package-linux-local version: (check-version version) render-examples
    docker run --rm --mount "type=bind,source={{justfile_directory()}},target=/work" --mount "source=cetz-renderer-cargo-registry,target=/usr/local/cargo/registry" --workdir /work rust:1.92-bookworm bash -lc "cargo build --release --locked --target x86_64-unknown-linux-gnu && rm -rf 'dist/cetz-render-v{{version}}-linux-x86_64' 'dist/cetz-render-v{{version}}-linux-x86_64.tar.gz' && mkdir -p 'dist/cetz-render-v{{version}}-linux-x86_64' && cp 'target/x86_64-unknown-linux-gnu/release/cetz-render' 'dist/cetz-render-v{{version}}-linux-x86_64/cetz-render' && cp README.md README.ko.md LICENSE 'dist/cetz-render-v{{version}}-linux-x86_64/' && cp -R examples 'dist/cetz-render-v{{version}}-linux-x86_64/examples' && tar -C dist -czf 'dist/cetz-render-v{{version}}-linux-x86_64.tar.gz' 'cetz-render-v{{version}}-linux-x86_64'"

package-all-local version: (check-version version)
    just package-windows {{version}}
    just package-linux-local {{version}}

publish version: (check-version version)
    python -c "import subprocess, sys; tag = subprocess.check_output(['git', 'describe', '--tags', '--exact-match'], text=True).strip(); sys.exit(0) if tag == 'v{{version}}' else sys.exit(f'HEAD is {tag}, expected v{{version}}')"
    gh release create "v{{version}}" "dist/cetz-render-v{{version}}-windows-x86_64.zip" "dist/cetz-render-v{{version}}-linux-x86_64.tar.gz" --repo KentLee86/cetz-renderer --title "cetz-render v{{version}}" --generate-notes --verify-tag

release-tag version: (check-version version) check
    python -c "import subprocess, sys; dirty = subprocess.check_output(['git', 'status', '--porcelain'], text=True); sys.exit(0) if not dirty else sys.exit('release tagging requires a clean worktree')"
    git tag -a 'v{{version}}' -m 'cetz-render v{{version}}'
    git push --atomic origin HEAD 'refs/tags/v{{version}}'

release-local version: (check-version version) check
    python -c "import subprocess, sys; dirty = subprocess.check_output(['git', 'status', '--porcelain'], text=True); sys.exit(0) if not dirty else sys.exit('local release requires a clean worktree')"
    python -c "import subprocess, sys; head = subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip(); tag = subprocess.check_output(['git', 'rev-list', '-n', '1', 'v{{version}}'], text=True).strip(); sys.exit(0) if head == tag else sys.exit('release tag does not point at HEAD')"
    just package-all-local {{version}}
    just publish {{version}}
