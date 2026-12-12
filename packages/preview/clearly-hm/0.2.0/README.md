# clearly-hm

An unofficial [Touying](https://github.com/touying-typ/touying) theme for
presentations at [HM](https://www.hm.edu), Hochschule München University of
Applied Sciences.

![Title page](thumbnail.png)

## Install

Nothing to install: Typst downloads `@preview/clearly-hm` on first use. To use
this checkout instead, before a release, link it as a local package; this needs
[just](https://just.systems) and [jq](https://jqlang.org).

```sh
just install   # link this checkout as @local/clearly-hm:0.2.0
```

## Usage

Start a new presentation from the template:

```sh
typst init @preview/clearly-hm
```

Or add the theme to a document:

```typst
#import "@preview/clearly-hm:0.2.0": *

#show: clearly-hm-theme.with(
  config-info(
    title: [Project Title],
    subtitle: [Subtitle],
    author: [Your Name],
    institution: [Fakultät für Informatik und Mathematik],
    date: datetime.today(),
  ),
)

#title-slide()
#outline-slide()

= Section

== Slide Title

- Content
```

A first-level heading starts a section, a second-level heading a slide. The
package re-exports Touying, so `#pause`, `config-colors` and the rest of
[its features](https://touying-typ.github.io) work without a second import.

The main font is _Helvetica Neue_, with _Nimbus Sans_ as fallback. HM's own
font is _Untitled Sans_, which HM members get from their department; with it
installed, set `font: "Untitled Sans"`.

![Feature overview](examples/features.png)

More in the [feature overview](examples/feature-overview.typ)
([PDF](examples/feature-overview.pdf)).

## Slides

| Function            | Slide                                                       |
| ------------------- | ----------------------------------------------------------- |
| `title-slide`       | HM logo and `config-info`; named arguments override it      |
| `outline-slide`     | List of the sections                                        |
| `slide`             | Content slide, for slides without a heading or with options |
| `new-section-slide` | Shown for each `=` heading; `<touying:skip>` leaves it out  |
| `focus-slide`       | One statement on a full page in the primary color           |
| `ending-slide`      | Thank-you slide with `contact` from `config-info`            |
| `bmftr-note`        | BMFTR funding note, e.g. `#title-slide[#bmftr-note()]`      |
| `hm-logo`           | HM logo in any color, e.g. `#hm-logo(fill: black)`          |

Layouts are options of `slide`:

```typst no-run
#slide(align: horizon)[Vertically centered]
#slide(align: center + horizon)[Centered]
#slide(composer: (1fr, 2fr))[Narrow column][Wide column]
#slide(composer: (1fr, 2fr), align: horizon)[Each column][centered on its own]
#slide(composer: (1fr, 2fr), panel: colors.light-gray)[On a panel][Beside it]
#slide(composer: (1fr, 2fr), panel: image("lab.jpg"))[Beside the picture]
#slide(config: config-store(footer: false))[No footer]
```

## Options

| Option          | Default      | Description                                       |
| --------------- | ------------ | ------------------------------------------------- |
| `aspect-ratio`  | `"16-9"`     | `"16-9"` or `"4-3"`                               |
| `font`          | Helvetica    | Font family, the first one installed is used      |
| `size`          | `16pt`       | Base text size                                    |
| `faculty`       | `none`       | Faculty code such as `"FK07"` for color and name  |
| `dark`          | `false`      | Light text on a dark background                   |
| `align`         | `top`        | Where content sits on a slide                     |
| `footer`        | `true`       | Footer on content slides                          |
| `footer-total`  | `true`       | Number of slides in the footer                    |
| `section-style` | `"progress"` | `"outline"` lists all sections on section slides |

Store options can change for the rest of the presentation:

```typst no-run
#show: touying-set-config.with(config-store(section-style: "outline"))
```

## Colors

`colors` holds the HM palette of the design guidelines: `red` and the grays
`light-gray`, `mid-gray` and `dark-gray`, then the secondary colors `yellow`,
`green`, `dark-green`, `turquoise`, `light-blue`, `blue`, `dark-blue` and
`violet`. Red is the primary color; pick another with
`config-colors(primary: colors.blue)`.
`neutral-darkest` is the text color and `neutral-lightest` the background; a
single slide takes its own with `#slide(config: config-colors(..))[..]`.
Panels and focus slides choose black or white text by contrast; set it with
`#slide(panel: colors.red, panel-text: white)` or `#focus-slide(text: white)`.

The HM logo takes the primary color on white pages, and black or white on gray,
colored and dark ones.

`faculty: "FK07"` uses the color of a faculty instead, as on its website, and
its name as `institution` unless `config-info` sets one: German with
`#set text(lang: "de")`, English otherwise. The codes are `FK01` to `FK14`,
`MUC.DAI` and `MUC.HEALTH`; `faculties` maps them to their `color` and their
`name` by language, `de` and `en`. `dark: true` sets light gray text on a near-black background, as
HM's website does for dark sections.

```typst no-run
#show: clearly-hm-theme.with(faculty: "FK07", dark: true)
```

![HM red, FK07, and FK07 dark](examples/variants.png)

Where a color is hard to read on the background, markers, lines and `#alert`
use a darker or, on dark slides, lighter shade of it, following WCAG contrast.

## Migrating from 0.1

| 0.1                                         | 0.2                                         |
| ------------------------------------------- | ------------------------------------------- |
| `setup.with(title: ..)`                     | `clearly-hm-theme.with(config-info(..))`    |
| `institute`                                 | `institution`                               |
| `new-section("Name")`                       | `= Name`                                    |
| `new-section("Name", show-slide: false)`    | `= Name <touying:skip>`                     |
| `new-section-orientation("Name")`           | `section-style: "outline"`                  |
| `slide-toc()`                               | `outline-slide()`                           |
| `slide-vertical("Title")[..]`               | `== Title` + `#slide(align: horizon)[..]`   |
| `slide-centered("Title")[..]`               | `#slide(align: center + horizon)[..]`       |
| `slide-split-2(..)`, `slide-split-1-2(..)`  | `#slide(composer: (1fr, 2fr))[..][..]`      |
| `show-footer`, `show-footer-num-pages`      | `footer`, `footer-total`                    |
| `title-slide(uppercase-title: false)`       | `title-slide()`, capitals with `uppercase`  |
| `content-overlay: bmftr-note(language: ..)` | `title-slide[#bmftr-note(lang: ..)]`        |
| `colors.light-gray`                         | `colors.mid-gray`                           |
| `colors.accent1` to `colors.accent4`        | the secondary colors, e.g. `colors.violet`  |
