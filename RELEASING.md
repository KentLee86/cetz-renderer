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
just render-card
just package-windows 0.1.0
```

On Linux, `just package-linux 0.1.0` produces the equivalent native archive.
The platform recipes deliberately build natively so the release does not rely
on an unverified cross-linker.

From a clean, committed default branch, `just release 0.1.0` verifies the
version, runs the full gate, creates `v0.1.0`, and atomically pushes the branch
and tag. The tag starts the release workflow, which builds both archives and
publishes the GitHub Release. Build time is packaging evidence, not render-time
performance evidence.
