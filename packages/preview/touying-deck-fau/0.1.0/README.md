Create slides in the FAU corporate design.

# fau

Presentation theme in the corporate design of
[Friedrich-Alexander-Universität Erlangen-Nürnberg](https://www.fau.de/) for the
[touying](https://typst.app/universe/package/touying) framework, ported from the
LaTeX [fau-beamer](https://github.com/Lucew/fau-beamer) template (beamer class,
FAU style guide 2021). Entrypoint `fau/lib.typ`, license GPL-2.0-only.

![FAU corporate design animation](assets/fau-animation.gif)

## New project from template

```sh
typst init @preview/touying-deck-fau:0.1.0
```

This copies a starter `main.typ` into a new `fau/` directory. Adjust title,
author and `institute` there, then compile with `typst compile main.typ`.

## Manual setup

### Arimo font

The theme's primary font is Arimo (Arial-metric). Download it from
[Google Fonts](https://fonts.google.com/specimen/Arimo) and install it
system-wide; without it the theme falls back to Liberation Sans, Arial or
Helvetica.

```typst
#import "@preview/touying-deck-fau:0.1.0": *
#import "@preview/touying:0.8.1": config-info, alert

#show: fau-theme.with(
  config-info(
    title: [My Talk],
    short-title: [My Talk],
    subtitle: [A subtitle],
    author: [Jane Doe],
    institution: [Friedrich-Alexander-Universität Erlangen-Nürnberg],
    date: datetime.today(),
  ),
  institute: "FAU",
  aspect-ratio: "16-9",
  total-foot: true,
)

#title-slide()

= Section

== Slide

Hello #alert[world]!
```

Build the demo deck from the repository root:

```sh
typst compile --root . main.typ main.pdf
```

The theme font chain is `("Arimo", "Liberation Sans", "Arial", "Helvetica")`.

General options: `aspect-ratio: "16-9"` (338.7×190.5mm) or `"4-3"`
(254×190.5mm), `scale: 1.0` scales paper, margins and base font, and
`total-foot: true` shows `n / total` in the footline.

## Frames

Slide variants of the touying port:

- `slide(title:, subtitle:, align:)` and `== Slide`: ordinary slide with title
  bar, separation line and footline.
- `title-slide()`: title page with the institute title art.
- Automatic section pages (`= Section`) and `outline-slide(on-title:)` for a
  beamer-style table of contents.
- `title-frame`: base-color background, Kennung/wordmark title bar, no footline
  (LaTeX `[title]`).
- `titleimage-frame`: like `title-frame`, plus the institute title art
  (LaTeX `[titleimage]`).
- `plain-slide`: no sidebar, headline or footline (LaTeX `plain`).
- `blank-slide`: full-bleed, no page furniture at all.

Normal slide:

![Normal slide](assets/slide-normal.png)

Title frame:

![Title frame](assets/slide-title-frame.png)

Title image frame:

![Title image frame](assets/slide-titleimage-frame.png)

All variants are exercised in `examples/slides.typ`.

## Colors

Each institute has a base color and a dark base color, plus shades A–D. Choose
them with `institute: "FAU"` (one of FAU, Med, Nat, Phil, RW, Tech) or inspect
them via `colors.palette(institute)`; `examples/palette.typ` shows all six
palettes.

| Institute | BaseColor (RGB) | BaseDarkColor (RGB) |
| --- | --- | --- |
| FAU | 0, 47, 108 | 4, 30, 66 |
| Med | 0, 163, 224 | 0, 97, 160 |
| Nat | 67, 176, 42 | 34, 136, 72 |
| Phil | 255, 184, 28 | 232, 119, 34 |
| RW | 200, 16, 46 | 151, 27, 47 |
| Tech | 119, 159, 181 | 65, 116, 141 |

## Logos

Title bar and title frames use the bundled artwork in `fau/art/` (SVG, because
Typst cannot embed PDF pages as images):

- `FAUWortmarkeBlau.svg` / `FAUWortmarkeWhite.svg` — wordmark, identical for all
  institutes,
- `<Inst>Kennung.svg` / `<Inst>KennungWhite.svg` — institute kennung,
- `<Inst>Title.jpg` — title-art background.

The `fau-theme` options `wordmark`, `wordmark-title` and `wordmark-left` take
image paths (`auto` uses the bundled files), `title-art: auto` selects the
institute title art, and `second-logo` / `third-logo` add extra logos to the
title bar.

## Examples

Minimal working examples for all features are in [`examples/`](examples/) — see
[`examples/README.md`](examples/README.md). The full demo deck mirroring the
LaTeX template's `main.tex` is `main.typ` + `sections/`. `PLAN.md`, `NOTES.md`
and `RESULTS.md` document the porting process.

## License

GPL-2.0-only, like the original
[fau-beamer](https://github.com/Lucew/fau-beamer) template by
[Tim Roith](https://timroith.github.io/).
