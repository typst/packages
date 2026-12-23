# rpg-forge

Themed layouts for tabletop RPG supplements, scenarios and game master screens, in your language.

## Showcase

Every component in each of the 11 themes, ready to browse:

| | PDF | Source |
|---|---|---|
| **Book**: title page, text, boxes, characters, tables, scenario | [showcase-book.pdf](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/showcase-book.pdf) | [showcase-book.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/showcase-book.typ) |
| **Game-master screen**: three panels per theme | [showcase-gm-screen.pdf](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/showcase-gm-screen.pdf) | [showcase-gm-screen.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/showcase-gm-screen.typ) |

[![A page of the starter template, with the fantasy theme](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/rpg-forge.png?raw=true)](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/showcase-book.pdf)

Smaller examples, one per feature:

- [components.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/components.typ): boxes, characters and tables;
- [scenario.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/scenario.typ): scenes, locations, clues, handouts and timeline;
- [gm-screen-fantasy.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/gm-screen-fantasy.typ) and [gm-screen-portrait.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/gm-screen-portrait.typ):
  game-master screens, landscape and portrait;
- [book-french-custom-theme.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/book-french-custom-theme.typ): a book in French, with a customised theme.

## Quick start

```typst
#import "@preview/rpg-forge:1.0.0": *

#show: book.with(
  theme: themes.plain,
  title: "My Scenario",
  authors: ("Myself",),
  lang: "en",
  columns: 2,
  toc: true,
)

= Introduction
...
```

### Components

```typst
#import "@preview/rpg-forge:1.0.0": *

#read-aloud[A cold mist rises from the graveyard…]
#callout(title: "Optional rule", kind: "rule")[...]   // kinds: note, tip, warning, rule
#sidebar(title: "Legend")[...]

// Statistics: one row of pairs, or several titled rows. Then any number of
// free sections, each below a rule.
#npc(name: "Velka", subtitle: "Necromancer",
  stats: (Attributes: (STR: 8, INT: 17), Combat: (HP: 24)),
)[/ Traits: Cunning, Cowardly][Notes…]
#stat-block(name: "Giant rat", stats: (HP: 7))[*Attack:* Bite, 1d4]

// Dice ranges are computed; (weight, result) covers several faces.
#random-table(dice: "1d6", title: "Encounters",
  ("Rats", "Skeleton", (2, "Nothing"), "Ghoul", "The lich"))
#reference-table(title: "Difficulties", header: ("DC", "Task"), [10], [Easy], [15], [Hard])
```

Supported dice: `dX`, `NdX` (`1d6`, `2d6`, `d100`…) and `d66`. See [examples/components.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/components.typ).

### Scenario components and ornaments

```typst
#import "@preview/rpg-forge:1.0.0": *

#scene(title: "The ambush", fields: (Where: [The old bridge], Goal: [Survive]))  // "Scene 1 · The ambush"
#location(name: "The ossuary", map: "B3", label: <ossuary>)[...]                 // numbered locations
#clue(title: "Bloody footprints", label: <footprints>)[...]
#handout(title: "The baron's letter")[...]       // never split, dashed border to cut along
#timeline(title: "Before the adventure", ("−300 years", [The lich is sealed.]), ("Last week", [...]))

See @ossuary and @footprints.                    // "Location 1", "Clue 1" (translated)

#drop-cap[Once upon a time…]                     // `lines: 3` for a taller initial
#separator()
```

Locations, clues, handouts and scenes are numbered automatically; `location(number: 7)`
restarts the count. Scenes are headings, so they appear in the table of contents.
See [examples/scenario.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/scenario.typ).

### Page size

Both layouts accept `paper` (any Typst paper name such as `"a5"` or `"us-letter"`, or custom
dimensions) and `orientation` (`"portrait"` or `"landscape"`):

```typst
#import "@preview/rpg-forge:1.0.0": *

#show: book.with(paper: "a5")
// or: #show: book.with(paper: (width: 20cm, height: 25cm))
// or: #show: gm-screen.with(orientation: "portrait")
```

The default is A4, portrait for `book` and landscape for `gm-screen`. Custom dimensions are used
as given. Font sizes and margins do not change with the paper: on a small format, adjust them with
`customize(theme, (sizes: (body: 9pt), page: (margin: (x: 1.6cm, top: 2cm, bottom: 2cm))))`.

### Game-master screen

One page per panel, landscape A4 by default (see [Page size](#page-size)). Each panel is a grid of cells holding any component.

```typst
#import "@preview/rpg-forge:1.0.0": *

#show: gm-screen.with(theme: themes.fantasy, panels: 1, debug: false)

#panel(columns: 3, rows: 2, title: "Combat")[
  #cell(title: "Turn order")[...]
  #cell(colspan: 2)[
    #reference-table(header: ("DC", "Task"), [10], [Easy], [15], [Hard])
  ]
  #cell(rowspan: 2)[
    #random-table(dice: "1d4", ("Rats", "Skeleton", "Ghoul", "The lich"))
  ]
]
```

- `columns` and `rows`: a number of equal tracks, or track sizes such as `(1fr, 2fr)`.
  An `auto` row is as tall as its content, e.g. `rows: (auto, auto, 1fr)`.
- `cell(colspan:, rowspan:, x:, y:, title:)`: `x` and `y` (from 0) place a cell explicitly.
- Text is never shrunk: content that does not fit is cut off. With `debug: true`, the grid is drawn
  and overflowing cells are outlined in red with the missing height. A banner also shows when the
  number of panels differs from `panels`.

See [examples/gm-screen-fantasy.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/gm-screen-fantasy.typ), and
[examples/gm-screen-portrait.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/examples/gm-screen-portrait.typ) for portrait panels.

### Themes

Compare them in the [showcase](#showcase).

| Theme | Look | Fonts (free, OFL unless noted) |
|---|---|---|
| `themes.plain` | Sober, no image, cheap to print | Embedded in Typst |
| `themes.fantasy` | Parchment, oxblood and gold, ornamented frames and page border | [Cinzel](https://fonts.google.com/specimen/Cinzel), [Cinzel Decorative](https://fonts.google.com/specimen/Cinzel+Decorative), [EB Garamond](https://fonts.google.com/specimen/EB+Garamond) |
| `themes.cyberpunk` | Dark page with a grid, neon cyan and magenta, chamfered panels, HUD brackets | [Orbitron](https://fonts.google.com/specimen/Orbitron), [Rajdhani](https://fonts.google.com/specimen/Rajdhani), [IBM Plex Sans](https://fonts.google.com/specimen/IBM+Plex+Sans), [Share Tech Mono](https://fonts.google.com/specimen/Share+Tech+Mono) |
| `themes.cyberpunk-light` | The cyberpunk theme on white paper, deep cyan and magenta, amber accent | Same as cyberpunk |
| `themes.western` | Sun-faded paper, barn red and turquoise, "wanted poster" border with sheriff stars, cartridge and bullet-hole bullets | [Rye](https://fonts.google.com/specimen/Rye), [Old Standard TT](https://fonts.google.com/specimen/Old+Standard+TT) |
| `themes.pirates` | Sea chart with compass rose and chequered border, navy, blood red and gold, rope frames, doubloon bullets | [Pirata One](https://fonts.google.com/specimen/Pirata+One), [IM Fell English SC](https://fonts.google.com/specimen/IM+Fell+English+SC), [Alegreya](https://fonts.google.com/specimen/Alegreya) |
| `themes.pulp` | 1930s adventure: kraft paper, travel map with a dotted flight route, poster titles with a drop shadow, sun-ray title page, fedora bullets | [Alfa Slab One](https://fonts.google.com/specimen/Alfa+Slab+One), [Oswald](https://fonts.google.com/specimen/Oswald), [Libre Baskerville](https://fonts.google.com/specimen/Libre+Baskerville), [Special Elite](https://fonts.google.com/specimen/Special+Elite) (Apache 2.0) |
| `themes.cthulhu` | Cosmic horror: pale greenish paper, abyssal greens, tentacles rising from the page and curling in frame corners, eyes and suckers | [Grenze Gotisch](https://fonts.google.com/specimen/Grenze+Gotisch), [IM Fell English SC](https://fonts.google.com/specimen/IM+Fell+English+SC), [EB Garamond](https://fonts.google.com/specimen/EB+Garamond), [Special Elite](https://fonts.google.com/specimen/Special+Elite) (Apache 2.0) |
| `themes.verne` | Extraordinary voyages: ivory paper, deep-sea blue, copper and brass, riveted border and title rules, cogwheels, a faint globe | [Abril Fatface](https://fonts.google.com/specimen/Abril+Fatface), [Playfair Display](https://fonts.google.com/specimen/Playfair+Display), [Old Standard TT](https://fonts.google.com/specimen/Old+Standard+TT) |
| `themes.dark-sf` | Dark science fiction: concrete-grey paper, ruins of a drowned city, tendrils of darkness in the corners, luminous cyan HUD lines, hexagon and shard bullets | [Oxanium](https://fonts.google.com/specimen/Oxanium), [Exo 2](https://fonts.google.com/specimen/Exo+2), [Share Tech Mono](https://fonts.google.com/specimen/Share+Tech+Mono) |
| `themes.steampunk` | Smoke-stained paper framed by a brass pipe with a valve and a pressure gauge, meshing cogwheels, screwed plates, mahogany and verdigris, gauge and screw bullets | [Smythe](https://fonts.google.com/specimen/Smythe), [Alegreya](https://fonts.google.com/specimen/Alegreya), [Special Elite](https://fonts.google.com/specimen/Special+Elite) (Apache 2.0) |

The cyberpunk page is dark and uses a lot of ink: `themes.cyberpunk-light` is the same theme on
white paper, with deeper colours so that titles stay readable.

A Typst package cannot ship fonts: install them on your computer, or upload them
to your project on typst.app. Missing fonts fall back to the fonts embedded in Typst.

The repository contains these fonts in [fonts/](https://github.com/Ajrarn/rpg-forge/tree/1.0.0/fonts) (TTF, some of them variable,
each family with its license: `OFL.txt`, or `LICENSE.txt` for Special Elite). They are not part of the published package.

### Writing a theme

A theme is a dictionary (see [lib/themes/plain/theme.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/lib/themes/plain/theme.typ)). Besides
fonts, sizes and colours, it can define:

- `fonts.top-edge`: for fonts with wrong metrics, e.g. `(heading: "bounds")` (Rye declares a
  tiny cap height, which squeezes table headers and badges);
- `frames`: the boxes of each component (`callout`, `sidebar`, `read-aloud`, `stat-block`, `npc`,
  `clue`, `handout`), see [lib/frames/frame.typ](https://github.com/Ajrarn/rpg-forge/blob/1.0.0/lib/frames/frame.typ);
- `page`: `background` (the decor), `border` (the frame of the page, drawn over panel backdrops),
  `backdrop-shape` (a function `(theme, fill) => content` drawing a panel backdrop inside the frame),
  `margin`, `column-gutter`, `header-rule`, `screen-margin`;
- `ornaments`: `heading-rule`, `separator` (also used on the title page), `list-markers`, `enum-numbering`,
  `drop-cap-overhang` (for fonts with swashes: how far some initials are drawn beyond their width, in em, e.g. `(Q: 0.6)`);
- `components`: functions replacing the drawing of a component, e.g. `heading`, `title-page`,
  `location`, `timeline`… They receive the theme first, then the component arguments.

### List bullets

Each theme can draw its own list bullets, one per nesting level, and the numbers of numbered
lists. To use your own images (SVG or PNG), size them with `bullet`:

```typst no-run
#import "@preview/rpg-forge:1.0.0": *

#let my-theme = customize(themes.plain, (ornaments: (
  list-markers: (bullet(image("skull.svg")), bullet(image("bone.svg"), height: 0.5em), [–]),
  enum-numbering: "I.",
)))
```

`list-markers` and `enum-numbering` may also be functions `theme => value`, so that they follow
the theme colours after `customize` (see the fantasy and cyberpunk themes).

### Term lists

Term lists (`/ Term: description`) follow the theme too: each theme styles the term and the
separator after it. Change them with `ornaments.terms` (a dictionary, or a function
`theme => dictionary`); the keys you leave out keep their default:

```typst
#import "@preview/rpg-forge:1.0.0": *

#let my-theme = customize(themes.plain, (ornaments: (terms: (
  term: t => text(fill: red, smallcaps(t)),   // style of the term
  separator: [ — ],                           // between the term and the description
  hanging-indent: 1.2em,                      // indent of the following lines
))))
```

### Backdrop

Over a busy page background (the darkness in the corners of `dark-sf`, for instance), a
component can be drawn over a light, partly transparent backdrop. Every component accepts
`backdrop`: `false` (none), `true` (white at 70%), an opacity such as `50%`, or a colour.
For a theme with a dark page, such as `cyberpunk`, the backdrop is black instead of white.
Framed components get a backdrop in the shape of their frame.

```typst
#import "@preview/rpg-forge:1.0.0": *

#npc(name: "Velka", backdrop: true)[...]
#callout(title: "Optional rule", backdrop: 85%)[...]
```

The default is `auto`: it follows the `backdrop` key of the theme, which is off unless you
set it, e.g. `customize(themes.dark-sf, (backdrop: true))` for every component. A frame drawn
with a `background` shape can give its backdrop the same shape with `backdrop-shape`.

On a GM screen, `panel` takes `backdrop` too (`auto` follows the theme key): the backdrop is
drawn over the page decor but under the frame of the page, in its shape. The components of
such a panel then skip their own backdrop, unless they ask for one explicitly.

```typst
#import "@preview/rpg-forge:1.0.0": *

#show: gm-screen.with(theme: customize(themes.dark-sf, (backdrop: true)))
#panel(title: "Combat")[#cell[...]]                 // backdrop from the theme
#panel(title: "Maps", backdrop: false)[#cell[...]]  // none on this panel
```

### Customising a theme

```typst
#import "@preview/rpg-forge:1.0.0": *

#show: book.with(
  theme: customize(themes.plain, (colors: (primary: rgb("#2a4d14")))),
)
```

### Languages

Labels follow `lang` (or `text.lang`), with English as fallback. Built-in: `en`, `fr`.
Override or add labels with `custom-i18n: (fr: (contents: "Table des matières"))`.

## Development

Tests use [tytanic](https://github.com/typst-community/tytanic) with the fonts of the repository:

```bash
tt run --font-path fonts
```

To compile a file by hand: `typst compile --root . --font-path fonts file.typ`
(or set `TYPST_FONT_PATHS=fonts`). Visual references are rendered with these fonts
and the embedded ones only, never with system fonts, so they are the same on every machine.

After a change in a theme or a component, update the PDFs of the showcase:

```bash
for f in book gm-screen; do
  sed 's|@preview/rpg-forge:1.0.0|/lib/main.typ|' examples/showcase-$f.typ |
    typst compile --root . --font-path fonts - examples/showcase-$f.pdf
done
```

## License

MIT
