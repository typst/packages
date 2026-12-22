# Unified Academic Presentation Themes (Sorbonne, SPH & AP-HP)

A non-official structured presentation template for Typst, providing three institutional themes: [**Sorbonne University**](https://www.sorbonne-universite.fr/), **Sorbonne Public Health Institute (SPH)**, and [**AP-HP**](https://www.aphp.fr/). Built on top of the [presentate](https://typst.app/universe/package/presentate) and [navigator](https://typst.app/universe/package/navigator) packages, with an experimental build of the Sorbonne and SPH themes also available on [typstage](https://typst.app/universe/package/typstage) — see [Typstage Variant](#typstage-variant-experimental).

> **IPLESP has been renamed Sorbonne Public Health Institute (SPH).** The `iplesp-template` theme is **deprecated** and will be removed in a future version — use `sph-template` instead (same layout and colors, only the name and logos change). See [Migrating from IPLESP](#migrating-from-iplesp-deprecated).

---

> **Note:** The institutional logos in this unofficial version have been replaced by generic placeholders. You can easily replace them with your own assets using the `logo` parameters.


## Overview

This package offers customizable, academic-ready slide decks with a shared core engine. All three themes benefit from the same powerful features:

- **Institutional Identities**: Pre-configured colors and logos for Sorbonne University, SPH, and AP-HP.
- **Dark Mode**: Full support for dark-themed slides via the `dark-mode` parameter (Sorbonne & SPH).
- **Smart Navigation**: Automatic breadcrumbs, transition slides with roadmaps, and flexible hierarchy mapping.
- **Dynamic Content**: Seamless integration of `pause`, `uncover`, and `only` for step-by-step reveals.

The drawing code behind colors, transitions, boxes, and the footer breadcrumb lives in a shared, engine-independent module (`src/shared/`), so the typstage variant below renders the Sorbonne and SPH identities from the *same* code as the presentate-based themes, not a separate approximation of them.

## Sorbonne Theme Presets

Switch between Sorbonne University faculties using the `faculty` and `dark-mode` parameters.

| Mode | Univ | Sante | Sciences | Lettres |
|:---:|:---:|:---:|:---:|:---:|
| **Light** | <img src="docs/sorbonne/faculty-univ.png" width="200" alt="Sorbonne Univ light theme"> | <img src="docs/sorbonne/faculty-sante.png" width="200" alt="Sorbonne Santé light theme"> | <img src="docs/sorbonne/faculty-sciences.png" width="200" alt="Sorbonne Sciences light theme"> | <img src="docs/sorbonne/faculty-lettres.png" width="200" alt="Sorbonne Lettres light theme"> |
| **Dark** | <img src="docs/sorbonne/faculty-univ-dark.png" width="200" alt="Sorbonne Univ dark theme"> | <img src="docs/sorbonne/faculty-sante-dark.png" width="200" alt="Sorbonne Santé dark theme"> | <img src="docs/sorbonne/faculty-sciences-dark.png" width="200" alt="Sorbonne Sciences dark theme"> | <img src="docs/sorbonne/faculty-lettres-dark.png" width="200" alt="Sorbonne Lettres dark theme"> |

- `univ`: Sorbonne Blue (University-wide)
- `sante`: Sorbonne Red (Faculty of Health)
- `sciences`: Sorbonne Light Blue (Faculty of Science & Engineering)
- `lettres`: Sorbonne Yellow/Ocre (Faculty of Humanities)

---

## SPH Theme Presets

The SPH (Sorbonne Public Health Institute) theme provides multiple color variants via the `theme` parameter. It features a modern header with a logo bar (Inserm, SPH, Sorbonne Health).

| Mode | Blue | Red | Green | Purple |
|:---:|:---:|:---:|:---:|:---:|
| **Light** | <img src="docs/sph/theme-blue.png" width="200" alt="SPH blue light theme"> | <img src="docs/sph/theme-red.png" width="200" alt="SPH red light theme"> | <img src="docs/sph/theme-green.png" width="200" alt="SPH green light theme"> | <img src="docs/sph/theme-purple.png" width="200" alt="SPH purple light theme"> |
| **Dark** | <img src="docs/sph/theme-blue-dark.png" width="200" alt="SPH blue dark theme"> | <img src="docs/sph/theme-red-dark.png" width="200" alt="SPH red dark theme"> | <img src="docs/sph/theme-green-dark.png" width="200" alt="SPH green dark theme"> | <img src="docs/sph/theme-purple-dark.png" width="200" alt="SPH purple dark theme"> |

*Other available colors: `yellow`, `teal`, `orange`, `slate`.*

### Migrating from IPLESP (deprecated)

The IPLESP institute has been renamed SPH. `iplesp-template` still works in this version but is **deprecated** and will be removed in a future release. The SPH theme is an exact copy of it — same layout, header, title slide, transitions, colors and parameters — with only the institute name and default logos changed. Migrating is a rename:

| Deprecated (IPLESP) | Replacement (SPH) |
|---|---|
| `iplesp-template` | `sph-template` |
| `iplesp-typstage-template` (in `typstage-themes`) | `sph-typstage-template` |
| `iplesp-red`, `iplesp-blue`, … `iplesp-text` | `sph-red`, `sph-blue`, … `sph-text` |

---

## AP-HP Theme

The AP-HP theme (`aphp-template`) reproduces the official AP-HP institutional PowerPoint layout in Typst. 

Two cover styles are available via the `cover-style` parameter:

| Full (default) | Light |
|:---:|:---:|
| <img src="docs/aphp/cover-style-full.png" width="200" alt="AP-HP full cover style"> | <img src="docs/aphp/cover-style-light.png" width="200" alt="AP-HP light cover style"> |

- **`"full"`** (default): Large navy panel on the right half of the title slide. The title appears as one or two blue blocks on the white left area.
- **`"light"`**: White background throughout. An optional classification banner (e.g. `"Internal"`) appears at the very top.

---

## Quick Start

### For Sorbonne University
```typ
#import "@preview/unofficial-sorbonne-presentation:0.7.0": sorbonne-template, slide, pause

#show: sorbonne-template.with(
  title: [Academic Discovery],
  author: [John Doe],
  faculty: "sciences",
)

= Introduction
#slide[
  - High performance Typst engine
  #pause
  - Custom Sorbonne styling
]
```

### For SPH (Sorbonne Public Health Institute)
```typ
#import "@preview/unofficial-sorbonne-presentation:0.7.0": sph-template, slide

#show: sph-template.with(
  title: [Epidemiological Study],
  author: [Jane Smith],
  theme: "teal",
)

= Methodology
#slide[
  Research conducted at Laboratory...
]
```

### For AP-HP
```typ
#import "@preview/unofficial-sorbonne-presentation:0.7.0": aphp-template, slide

#show: aphp-template.with(
  title: [Résultats de l'étude],
  title-line2: [Service d'épidémiologie],
  author: [Dr. Marie Dupont],
  affiliation: [AP-HP · Sorbonne Université],
  date: [Janvier 2026],
)

= Introduction
#slide[
  - Contexte et objectifs
  - Population étudiée
]
```

### On typstage (experimental)

An alternative build of the Sorbonne and SPH themes on [typstage](https://typst.app/universe/package/typstage) instead of presentate/navigator — same visual identity (colors, transitions, footer breadcrumb, box family), a different underlying engine, notably one that also exports to animated HTML from the same source. They live in their own module, `typstage-themes`, because both engines define the same names (`slide`, `pause`, …) — import one or the other, not both:

```typ
#import "@preview/unofficial-sorbonne-presentation:0.7.0": typstage-themes
#import typstage-themes: *

#show: sorbonne-typstage-template.with(
  title: [Academic Discovery],
  author: [John Doe],
  faculty: "sciences",
  slide-level: 2,
)

= Introduction

== Getting started

- High performance Typst engine
#pause
- Custom Sorbonne styling
```

```bash
typst compile deck.typ deck.pdf
typst compile deck.typ deck.html --format html --features html
```

For SPH, use `sph-typstage-template` instead (same parameters as `sph-template`: `theme`, logo slots, …). No AP-HP build yet — see [Typstage Variant](#typstage-variant-experimental) below for what is and isn't there yet.

---

## Documentation & Demo

The [**`examples/demo.typ`**](examples/demo.typ) file is a comprehensive feature gallery and technical manual. The [**`examples/demo-4-3.typ`**](examples/demo-4-3.typ) file shows a simple 4:3 layout for all three themes.

Both files use the `--input` flag to switch between themes:

```bash
# Full feature demo — Sorbonne (Light)
typst compile examples/demo.typ --input theme=sorbonne

# Full feature demo — SPH (Dark)
typst compile examples/demo.typ --input theme=sph --input dark=true

# Full feature demo — AP-HP
typst compile examples/demo.typ --input theme=aphp

# 4:3 layout demo — all three themes
typst compile examples/demo-4-3.typ --input theme=sorbonne
typst compile examples/demo-4-3.typ --input theme=sph
typst compile examples/demo-4-3.typ --input theme=aphp

# Handout version (static slides + notes)
typst compile examples/demo.typ --input handout=true
```

Available inputs for `demo.typ`:
- `theme`: `"sorbonne"` (default), `"sph"`, `"aphp"`, or `"iplesp"` (deprecated).
- `dark`: `"true"` or `"false"` (default).
- `handout`: `"true"` or `"false"` (default).

The typstage variant has its own demos, one file per theme: [`examples/demo-typstage.typ`](examples/demo-typstage.typ) (Sorbonne) and [`examples/demo-typstage-sph.typ`](examples/demo-typstage-sph.typ) (SPH), each taking `--input dark=true` and `--input aspect=4-3`, and compilable to PDF or HTML.

---

## Typstage Variant (experimental)

The `typstage-themes` module (`#import "@preview/unofficial-sorbonne-presentation:0.7.0": typstage-themes`, then `#import typstage-themes: *`) offers `sorbonne-typstage-template` and `sph-typstage-template` (plus the deprecated `iplesp-typstage-template`): the Sorbonne and SPH identities built on [typstage](https://typst.app/universe/package/typstage) instead of presentate/navigator. Same drawing code, a different engine — notably one that also exports to animated HTML (`typst compile deck.typ deck.html --format html --features html`, [Typst's HTML export](https://typst.app/docs/reference/html/) is still experimental) from the same source that produces the PDF.

Kept as a **separate module** on purpose: both engines define the same names (`slide`, `pause`, `alert`, …), so a deck uses one or the other.

**Available now**, all rendering from the same `src/shared/` code the presentate-based themes use:
- Sorbonne faculty colors and SPH color variants, their logos (including SPH's three-logo bar), dark mode, `primary-color`/`alert-color`/logo overrides.
- Part/section transition slides with a roadmap, both layouts (`transition-part-layout`/`transition-section-layout`: `"centered"`/`"stack"` (default) or `"grid"`).
- The footer breadcrumb, page numbering, `footer-title`/`footer-author` toggles.
- The box family: `highlight-box`, `alert-box`, `example-box`, `algorithm-box`, `themed-block`, plus `alert`/`muted`/`subtle` — pixel-identical to the presentate-based ones, same shared drawing code. (typstage's own `card`/`callout` are also available, unchanged, re-exported alongside `pause`, `stagger`, `contents`, etc. — a different, generic widget family with no named presets of its own.)

**Not yet there**, both needing a real design pass rather than a port:
- **Annex/appendix mode**: presentate's `appendix()` resets pagination state specific to presentate; typstage tracks its own document structure independently, with no "reset the running count mid-deck" concept to hook into.
- **`focus-slide()` / `ending-slide()`**: called by a deck at an arbitrary point in presentate, creating a full-bleed slide on the spot. typstage only has two full-bleed, theme-drawn slide *kinds* — title and section — both structural (triggered by heading depth), never a function a deck calls directly.
- **AP-HP**: Sorbonne and SPH only, so far.
- **Per-slide subtitles** and **`math-font`** in the SPH build.

---

## Logo Customization

You can easily replace the institutional logos with your own by using the following parameters.

### AP-HP Logo Slots
The AP-HP theme places two institutional logos at the bottom of every slide. Both can be replaced:
- **`logo-left`**: Replaces the bottom-left logo (default: AP-HP / Sorbonne Université).
- **`logo-right`**: Replaces the bottom-right logo (default: AP-HP full logo).

Accepts a file path (string), any Typst content, or `none` (restores the default).

### SPH Logo Slots
The SPH theme (like the deprecated IPLESP theme) features a three-logo bar in the header. You can customize each slot individually:
- **`logo-left`** / **`logo-left-transition`**: Replaces the Inserm logo.
- **`logo-center`** / **`logo-center-transition`**: Replaces the SPH logo.
- **`logo-right`** / **`logo-right-transition`**: Replaces the Sorbonne Health logo.

If you provide **`logo-slide`**, it will override the entire three-logo bar with a single centered logo.

### `logo-transition` (Monochrome/White version)
Used on **solid theme-colored backgrounds**.
- **Sorbonne**: Title slide (bottom right), Transitions (top left), Focus & Ending slides.
- **SPH**: Title & Special slides (top right logo bar). Also used as fallback for `logo-left-transition`, etc.

### `logo-slide` (Color version)
Used on **standard slides** (white background).
- **Sorbonne**: Header next to title.
- **SPH**: Overrides the entire logo bar if provided. Otherwise, individual slots are used.

---

## Configuration Reference

### Common Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `none` | Main presentation title |
| `short-title` | content | `none` | Short version for footer |
| `subtitle` | content | `none` | Optional subtitle |
| `author` | content | `none` | Presenter's name |
| `short-author` | content | `none` | Short version for footer |
| `affiliation` | content | `none` | Department or Laboratory |
| `date` | content | `datetime...` | Custom date display |
| `math-font` | string/none | (see below) | Custom math font (set to `none` for default serif) |
| `dark-mode` | bool | `false` | Enable dark theme for content slides |
| `handout` | bool | `false` | Disable animations and enable physical notes pages |
| `aspect-ratio` | string | `"16-9"` | `"16-9"` or `"4-3"` |
| `text-size` | length | `20pt` | Base text size |
| `show-outline` | bool | `false` | Toggle summary slide |
| `mapping` | dict | `(sec: 1, sub: 2)` | Logic mapping for headings |
| `progress-bar` | string | `"none"` | Position: `"none"`, `"top"`, or `"bottom"` |
| `progress-bar-height` | length | `2pt` | Height of the progress bar |
| `title-smallcaps` | bool | `true` | Apply smallcaps to slide header titles |
| `part-title` | content | `[Part]` | Label for part transition slides |
| `appendix-title` | content | `[Appendix]` | Label for individual appendix transition slides |
| `appendix-main-title` | content | `[Appendices]` | Title of the focus slide introducing appendices |
| `appendix-numbering-format` | string | `"I"` | Numbering style for appendices (e.g. `"A"`, `"I"`, `"1"`) |
| `equation-definitions-width` | ratio | `85%` | Width of the equation definitions block |
| `transition-roadmap-width` | ratio | `60%` | Width of the roadmap in section transition slides |

### Theme-Specific Parameters

- **Sorbonne (`sorbonne-template`)**:
  - `faculty`: `"univ"`, `"sante"`, `"sciences"`, `"lettres"`.
  - `text-font`: Default `"Fira Sans"`.
  - `math-font`: Default `"Fira Math"`.
  - `margin-top`: Header height / top page margin. Default `4.5em`.
  - `footer-func`: Custom footer function. Default `base-footer`. Pass `none` to disable.
- **SPH (`sph-template`)** — also applies to the deprecated `iplesp-template`, which takes exactly the same parameters:
  - `theme`: `"blue"`, `"red"`, `"yellow"`, `"green"`, `"teal"`, `"purple"`, `"orange"`, `"slate"`.
  - `text-font`: Default `"Lato"`.
  - `math-font`: Default `"Noto Sans Math"`.
  - `logo-left`, `logo-center`, `logo-right`: Individual logo slots for the header bar.
  - `logo-left-transition`, `logo-center-transition`, `logo-right-transition`: Monochrome versions for dark backgrounds.
  - `footer-func`: Custom footer function. Default `base-footer`. Pass `none` to disable.
- **AP-HP (`aphp-template`)**:
  - `cover-style`: `"full"` (default, navy right panel) or `"light"` (white background).
  - `classification`: Content shown in a banner at the top in `"light"` mode (e.g. `[C1 — Internal]`). Default `none`.
  - `title-line2`: Optional second title line on the cover slide. When provided, the main `title` appears in a first block and `title-line2` in a second. Default `none`.
  - `logo-left`: Override for the bottom-left logo. Default `none` (uses AP-HP / Sorbonne Université logo).
  - `logo-right`: Override for the bottom-right logo. Default `none` (uses AP-HP full logo).
  - `title-bg-light`: Background color of the title slide. Default `white`.
  - `title-bg-dark`: Background color of the title slide in dark mode. Default `white`.
  - `sidebar-align`: Horizontal alignment of section/subsection titles in the left sidebar. `left`, `center` (default), or `right`. When set to `center` or `right`, level indents are automatically removed so all titles align consistently.
  - `text-font`: Default `("Open Sans", "Lato", "Fira Sans")`.
  - `math-font`: Default `"Noto Sans Math"`.

---

## Component Reference

*Illustrated with Sorbonne Theme.*

### Slide Types
- `#slide(title: none, subtitle: none, allow-slide-breaks: false, background: none, body)`: Standard content slide.
  ![Standard content slide example](docs/sorbonne/component-slide.png)
- `#focus-slide(body, subtitle: none)`: Highlight slide on solid theme background.
  ![Focus Slide](docs/sorbonne/component-focus-slide.png)
- `#figure-slide(fig, title: none, caption: none, ..)`: Centered figure slide.
  ![Figure Slide](docs/sorbonne/component-figure-slide.png)
- `#equation-slide(equation, title: none, definitions: none, citation: none, ..)`: Large equation with "signature".
  ![Equation Slide](docs/sorbonne/component-equation-slide.png)
- `#acknowledgement-slide(people: (), institutions: (), ..)`: Thank-you slide.
  ![Acknowledgement Slide](docs/sorbonne/component-acknowledgement-slide.png)
- `#ending-slide(title: none, subtitle: none, contact: ())`: Closing slide.
  ![Ending Slide](docs/sorbonne/component-ending-slide.png)

### Text Helpers
- `#alert[text]`: Highlighted bold text in primary color.
- `#muted[text]`: Gray secondary text.
- `#subtle[text]`: Light gray tertiary text.
![Text Helpers](docs/sorbonne/helper-text.png)

### Citations
- Inline and corner citations.
  `#cite-box("smith2023", position: "bottom-right")`
  ![Inline and corner citation examples](docs/sorbonne/component-citations.png)

### Layout & Boxes
- `#two-col(left, right, columns: (1fr, 1fr))`: Balanced columns.
  ![Layout 2-col](docs/sorbonne/layout-2col.png)
- `#three-col(left, center, right)`: Three column layout.
  ![Layout 3-col](docs/sorbonne/layout-3col.png)
- `#grid-2x2(tl, tr, bl, br)`: Four-quadrant grid layout.
  ![Layout Grid-2x2](docs/sorbonne/layout-grid2x2.png)
- **Boxes**: All boxes support the `fill-mode` parameter (`"outline"`, `"fill"`, `"full"`).
  ![Highlight, alert, example, algorithm and themed box examples](docs/sorbonne/component-boxes.png)
  - `#highlight-box(title, body)`: Blue university-styled box for key points.
  - `#alert-box(title, body)`: Red cautionary box for warnings.
  - `#example-box(title, body)`: Green academic box for examples.
  - `#algorithm-box(title, body)`: Monospace box for code/logic.
  - `#themed-block(title, body)`: Box automatically matching the theme color.

---

## Handout Mode & Notes

This package provides a dedicated **Handout Mode** (`handout: true`) designed for printing or distributing a static version of your presentation.

- **Animations Disabled**: All dynamic content (`pause`, `uncover`, `only`, etc.) is shown immediately on a single page per logical slide.
- **Physical Notes Pages**: When `handout` is enabled, any content provided via the `#note(body)` function will be rendered on a **new, dedicated page** following the corresponding slide. 

```typ
#import "@preview/unofficial-sorbonne-presentation:0.7.0": sorbonne-template, slide, note

#show: sorbonne-template.with(title: [My Talk], handout: true)

#slide(title: "My Slide")[
  Main content...
  
  #note[
    Additional details, references, or explanations 
    that should only appear in the handout version.
  ]
]
```

Multiple calls to `#note()` within the same slide will be concatenated, separated by a paragraph break.

---

## Credits

- **Underlying Packages**: Built with [presentate](https://typst.app/universe/package/presentate) and [navigator](https://typst.app/universe/package/navigator); the experimental typstage variant (`typstage-themes`) is built with [typstage](https://typst.app/universe/package/typstage) instead.
- **Inspiration**: Layout features were inspired by the [calmly-touying](https://typst.app/universe/package/calmly-touying) theme.

## Changelog

### v0.7.0

- **New theme: SPH** (`sph-template`, and `sph-typstage-template` in `typstage-themes`) for the Sorbonne Public Health Institute, ex-IPLESP. Identical to the IPLESP theme — layout, header, title slide, transitions, the 8 color variants and every parameter — with only the institute name and default logos changed. Colors exported as `sph-red`, `sph-blue`, … `sph-text`.
- **Deprecated: `iplesp-template` / `iplesp-typstage-template`** (and the `iplesp-*` colors): IPLESP has been renamed SPH. Still available in this version, unchanged; will be removed in a future release. Migrate by renaming `iplesp-` to `sph-` (see [Migrating from IPLESP](#migrating-from-iplesp-deprecated)).
- **typstage variant: IPLESP/SPH build** — the typstage entry point now covers the IPLESP/SPH identity (three-logo bar, color variants, "grid" transitions) in addition to Sorbonne. The title-slide and transition logo bar now uses the same size and position as on ordinary slides.
- **typstage variant: native structure introspection** — transition slides and roadmaps now rely on typstage's own introspection instead of hidden headings; `numbering-format` / `part-numbering-format` are now real parameters of the typstage templates. Requires `@preview/typstage:0.3.0`.
- **IPLESP/SPH title slide**: wider author column (2fr/1fr instead of 1fr/1fr), accent line above the title removed.
- **Breaking — presentate 0.3**: the animation syntax follows presentate's own rework. `#show: pause` becomes `#pause` (a marker, no longer a show rule); in code mode, `show: pause` becomes `pause`. `uncover`, `only`, `fragments` and `step-item` are unchanged. Also re-exported now: `meanwhile`, `jump`, `marker`, `reveal-item` (see the [presentate documentation](https://typst.app/universe/package/presentate)). Animations keep working inside this package's own containers (`two-col`/`three-col`/`grid-2x2`, the box family, `alert`/`muted`/`subtle`, `equation-slide`'s `definitions`). As with any presentate 0.3 theme, an animation placed inside a deck's own `context { … }` block is no longer seen by presentate and raises an "unreachable contents" error.
- **Sorbonne logo placement**: on ordinary slides the logo no longer moves with the number of title lines, and it now has the same size and position on ordinary, transition, focus and ending slides (light and dark), so it no longer jumps between them. Applies to both `sorbonne-template` and `sorbonne-typstage-template`. Its distance to the left and top page edges equals the width of the stylized "S". Custom logos (`logo-slide`, `logo-transition`) are both drawn 4.5em wide at (2em, 0.8em).
- **Footnotes**: in the Sorbonne, SPH and IPLESP themes, footnotes (and the line above them) now follow the side margins of the slide body instead of running from edge to edge.
- **typstage variant: importable from the published package** — the typstage themes are now exposed by the package itself as the `typstage-themes` module. The `…/lib-typstage.typ` import path documented in v0.6.0 is not accepted by Typst for a published package.
- **typstage variants: footer clearance** — the room reserved at the bottom of a slide now matches the theme's footer, so content no longer runs under it. A very full slide may therefore be scaled down in the PDF (typstage's own behavior) where it used to touch the footer.
- **Dependencies**: `presentate` 0.3.2, `typstage` 0.3.0.

### v0.6.0

- **Breaking — raised compiler floor**: `compiler` is now `"0.15.0"` (was `"0.12.0"`), for every user of this package, including presentate-only ones. Required for the new typstage variant below; the presentate-based themes themselves are otherwise unchanged in this release (verified byte-for-byte identical output against the previous version).
- **New: experimental typstage variant** (`lib-typstage.typ`, `sorbonne-typstage-template`) — the Sorbonne identity built on [typstage](https://typst.app/universe/package/typstage) instead of presentate/navigator, notably able to export the same deck to animated HTML. See [Typstage Variant](#typstage-variant-experimental) above for what's available (dark mode, both transition layouts, the full box family, faculty/logo overrides) and what isn't yet (annex mode, `focus-slide`/`ending-slide`, IPLESP/AP-HP).
- **Internal — shared drawing code**: the part of `src/core.typ` that draws (not the presentate-specific state/pagination plumbing) moved to `src/shared/visuals.typ` and `src/shared/faculties.typ`, engine-independent and parameterized purely by a plain `conf` dictionary. This is what lets the typstage variant render pixel-identical transitions, footer and box family instead of a separate approximation of them. No behavior change for existing presentate users: the full example/test suite was verified byte-for-byte identical before and after this refactor.

### v0.5.0

- **New parameter `raw-block-style`** (default: `true`, all three themes): Controls whether the theme wraps block code elements in a styled rectangle (gray background, border, rounded corners). Set to `false` when using an external tool such as [Calepin](https://vincentarelbundock.github.io/calepin/) that provides its own code block styling, to avoid a double rectangle around code chunks.

- **New theme: AP-HP** (`aphp-template`): Institutional theme for AP-HP (Assistance Publique – Hôpitaux de Paris) presentations. 
  - `cover-style: "full"` (default) — navy right panel with title in blue blocks.
  - `cover-style: "light"` — white background with optional classification banner (`classification` parameter).
  - `title-line2` — optional second line on the title cover.
  - `logo-left` / `logo-right` — bottom logo overrides (accept path, content, or `none`).
  - `title-bg-light` / `title-bg-dark` — title slide background color (default `white`).
  - `sidebar-align` — horizontal alignment of section/subsection titles in the left sidebar (`left`, `center` (default), `right`).
- **New demo `examples/demo-4-3.typ`**: Simple 4:3 showcase for all three themes, compiled via `--input theme=sorbonne/iplesp/aphp`.
- **Config key homogenization** across the three themes:
  - `footer-func` exposed in `sorbonne-template` and `iplesp-template` (default: `base-footer`; pass `none` to disable).
  - `margin-top` exposed in `sorbonne-template` (default: `4.5em`).
  - `title-bg-light` / `title-bg-dark` added to APHP conf and exposed as user-facing parameters.

### v0.4.0

- **Breaking — appendix parameters renamed**: `annex-title`, `annex-main-title`, and `annex-numbering-format` are now `appendix-title`, `appendix-main-title`, and `appendix-numbering-format`, matching the public `appendix()` function. Default values changed from French (`[Annexe]`/`[Annexes]`) to English (`[Appendix]`/`[Appendices]`).
- **New parameter `title-smallcaps`** (default: `true`): Controls whether slide header titles are rendered in smallcaps. Set to `false` to preserve the original casing — useful for acronyms, proper nouns, or stylistic preference.
- **New parameter `part-title`** (default: `[Part]`): The label shown on part transition slides is now configurable. Previously hardcoded in French (`"Partie"`).
- **New parameter `progress-bar-height`** (default: `2pt`): Controls the height of the progress bar.
- **New parameter `equation-definitions-width`** (default: `85%`): Controls the width of the definitions block in `equation-slide`.
- **New parameter `transition-roadmap-width`** (default: `60%`): Controls the width of the roadmap block in section transition slides.
- **New parameter `code-font`** (default: `("Fira Code", "DejaVu Sans Mono")`): Specifies the monospace font used for code blocks and `#algorithm-box`. Can be overridden per-template call.
- **New parameter `font` in `algorithm-box`** (default: `none`, falls back to template `code-font`): Allows overriding the font for a specific algorithm box without changing the global template setting.
- **Automatic box title text color**: `#highlight-box`, `#alert-box`, `#example-box`, and `#themed-block` now automatically choose white or black title text based on the perceived luminance of the header background (ITU-R BT.601 coefficients), ensuring readability across all theme colors.
- **Bug fix — notes page titles**: When a slide title comes from a heading (i.e. no explicit `title:` argument to `#slide()`), the corresponding notes page in handout mode now displays the correct title instead of a blank one.
- **Bug fix — outline indentation**: The outline indentation is now computed relative to the mapping's minimum heading level, fixing misalignment when the mapping starts at a heading level greater than 1.
- **Bug fix — footer page counter**: The page number in the footer is now right-aligned without a fixed-width box, preventing clipping on high slide counts.
- **Internal — `resolve-current-slide-meta()`**: Slide metadata resolution is now centralised in a single helper used by both `base-header` and `base-footer`, eliminating duplicated query logic.

### v0.3.1
- **Math Font Customization**: Added `math-font` parameter to all templates.
- **Improved Math Rendering**: Fixed a bug where math fonts would fallback to serif when bold weight was requested (e.g. in `equation-slide`).
- **Standardized Defaults**: Sorbonne defaults to `Fira Math`, IPLESP defaults to `Noto Sans Math` for better visual consistency.

### v0.3.0
- **Native Handout Support**: Integrated `presentate`'s native handout mode.
- **Physical Notes**: Added `#note()` function to generate dedicated notes pages in handout mode. Successive calls to `#note()` are separated by paragraph breaks.
- **Outline Improvements**: 
  - Hidden page numbers and fill by default for a cleaner presentation look.
  - Automatic exclusion of appendix entries from the table of contents.

### v0.2.0
- **New template**: the IPLESP template was added, with the same features than the already available Sorbonne template
- **Dark mode**: all themes of all templates has a new dark-mode parameter

### v0.1.1
- **Fix**: Improved `max-length` option. It now automatically maps role names (`part`, `section`, `subsection`) to their corresponding heading levels for breadcrumb truncation.
- **Maintenance**: Minor internal optimizations.

## License

MIT License. See [LICENSE](LICENSE) for details.
