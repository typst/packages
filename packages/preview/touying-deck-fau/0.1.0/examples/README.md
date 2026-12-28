# Examples

Minimal working examples for the ported features of the `fau` theme. The
examples import the theme as `@preview/touying-deck-fau:0.1.0`, so the package
must be installed first (e.g. via `typst init` or a local package override).
Compile from the repository root:

```sh
typst compile --root . examples/<name>.typ examples/<name>.pdf
```

Install Arimo from [Google Fonts](https://fonts.google.com/specimen/Arimo) for
the intended look; without it the theme falls back to the system default font.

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
