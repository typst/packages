# Examples

Minimal working examples for the ported features of the `fau` theme. Compile from
the repository root:

```sh
typst compile --root . --font-path fonts examples/<name>.typ examples/<name>.pdf
```

(`--font-path fonts` makes the bundled Arimo font available; without it the
theme falls back to the system default font.)

- `minimal.typ` — smallest deck: title bar with separation line, sidebar margin,
  footline with `n / total` (`total-foot: true`), and an explicit
  `#slide(title: ...)` call.
- `palette.typ` — color palettes (base/dark + shades A–D, separation line, title
  font) of all six institutes (`colors.palette`).
- `institute-*.typ` — per-institute theming via `institute: "<Inst>"` for all six
  institutes (FAU, Med, Nat, Phil, RW, Tech): title slide with `<Inst>Title.jpg`
  art, normal slide with the palette accents, and a `title-frame` with the
  white wordmark + `<Inst>KennungWhite`.
- `aspect-43.typ` — 4:3 geometry via `aspect-ratio: "4-3"`.
- `scale.typ` — whole-canvas scaling via `scale: 1.2`.
- `slides.typ` — slide variants: `title-slide()`, automatic section pages,
  `outline-slide()`, `title-frame`, `titleimage-frame`, `plain-slide`,
  `blank-slide`.
- `content.typ` — content elements: `fau-block` (incl. columns and empty title),
  list markers, overlays (`#pause`), `#alert`, links, math symbols, figures.
