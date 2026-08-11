# CeTZ example authoring

Use this reference for `.typ` examples, visual fidelity, font work, and projected
device or diagram views.

## Start from repository evidence

- Inspect the closest existing file under `examples/` before inventing syntax.
- Keep `@preview/cetz` at the repository-pinned version.
- Use `#set page(width: auto, height: auto, ...)` for tightly bounded examples.
- Import drawing primitives inside `cetz.canvas` with
  `import cetz.draw: *`.
- Prefer named colors, small drawing helpers, and data-driven repeated elements
  over copied coordinate blocks.

## Fonts

- Select a bundled font explicitly when the example validates that font.
- Test with system font discovery disabled and no external font path.
- Treat a missing-font warning or substituted glyph as a failure.
- Inspect the PNG for visible glyph correctness; valid SVG/PNG/PDF signatures alone
  do not prove font fidelity.

## Projection and reference matching

- Use `ortho` for true isometric views with parallel edges.
- Use `perspective` when camera convergence matters.
- For a specific photograph, compare the four enclosure corners, vanishing
  directions, visible faces, and relative key sizes. A manually mapped
  quadrilateral can match the reference more faithfully than a generic camera.
- Preserve a separate front-view example when adding a three-quarter view.
- Check enclosure proportions, face thickness, key spacing, active/blank key
  positions, display content, and shadows against the supplied reference.

## Visual acceptance

Render all formats:

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  --json `
  examples/<example>.typ
```

Require zero unexpected warnings. Inspect the PNG at original resolution and
confirm the SVG and PDF are non-empty. Report deliberate deviations from the reference
instead of calling an approximate angle or layout exact.
