# Releasing cetz-render

`Cargo.toml` is the source of truth for the release version. Releases use
Semantic Versioning and tags named `vMAJOR.MINOR.PATCH`.

- Patch: compatible fixes, performance improvements, documentation, and build
  or packaging changes.
- Minor: new compatible CLI or HTTP capabilities. Before 1.0, an intentional
  breaking change also increments minor and must be called out in release notes.
- Major: breaking CLI or HTTP changes after 1.0.

Update the package version in `Cargo.toml`, refresh `Cargo.lock`, and commit both
before releasing. The first release uses the existing `0.1.0` version.

## Local commands

Install [just](https://github.com/casey/just), then run:

```powershell
just check
just render-example company-risk-card
just render-examples
just package-windows 0.1.0
```

`just package-all-local 0.1.0` builds Windows natively and Linux/amd64 in the
local Docker Linux engine, then creates both archives under `dist/`. This is the
default release path and keeps compilation on the current computer. Packaging
refreshes every example SVG/PNG/PDF output before archiving and includes the Typst
sources and previews under `examples/` in both archives.

From a clean, committed default branch, `just release-tag 0.1.0` verifies the
version, runs the full gate, creates `v0.1.0`, and atomically pushes the branch
and tag. Run `just release-local 0.1.0` at that tagged commit to build both local
archives and publish the GitHub Release.

CI never runs a release build from a tag automatically. Only when a hosted build
is explicitly wanted, dispatch the workflow with an existing version tag:

```powershell
gh workflow run Release --ref main -f version=0.1.0
```

Build time is packaging evidence, not render-time performance evidence.
