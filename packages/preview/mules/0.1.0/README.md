<h1 align="center">
  <img src="logo/logo.svg" alt="The mules logo: the name under a rule in four colours, on a parchment card with a quarter-disc and three arcs in its corner" width="440">
</h1>

A [Typst](https://typst.app) theme for slides in the manner of a well-made journal:
a quiet page, the type of a paper, and a palette of four colours, one for each part
of the talk in turn. The script of the talk is written in the deck and compiled from
the same file.

![Six slides of the demo deck: the title slide, a slide of bullets with a statement, a slide of one statement, the slide that opens a part, a slide of key numbers, and a slide of two figures](docs/gallery.png)

- **A colour for each part.** The part's name, the progress line, the bullets and
  the tick beside the slide's number take the part's colour. Nothing on a slide of
  content is filled; the colour opens out only on the title slide, the slides that
  open a part, and the slides of one statement.
- **The script in the deck.** `#say(25)[...]` after a slide holds what is said over
  it. One more compile turns the same file into a script on A4, with each slide
  beside its words and the clock added up.
- **An appendix that stays out of the way.** Slides after `#appendix()` are numbered
  A1, A2, ... and are not in the total.
- **Nothing to install but the theme.** No other package; the default fonts are
  built into Typst.
- **Yours to change.** Accent, palette, page colours (light, white or dark), fonts,
  size, paper and margins are arguments of one function.

Full PDFs: [the demo deck](examples/demo.pdf) and
[its script](examples/demo-script.pdf), both made from
[examples/demo.typ](examples/demo.typ).

## Install

Nothing to install: import it, and Typst fetches it. It needs Typst 0.15 or later.

```typ
#import "@preview/mules:0.1.0": *
```

## A deck

Start from the template:

```bash
typst init @preview/mules:0.1.0 my-talk
```

or write one:

```typ
#import "@preview/mules:0.1.0": *

#show: deck.with(total: true)

#title-slide(
  title: [The title of the talk],
  authors: [First Author and Second Author],
  affiliations: [An Institute],
  date: [A conference, 2026],
)

#part-slide[Results]

#slide(title: [A slide])[
  - A point, with #hl[what matters] in it
  - Another point

  #claim[The one statement of this slide.]
]
#say(30)[What is said over this slide, in thirty seconds.]

#standout[Thank you. \ Questions?]
```

```bash
typst compile my-talk/main.typ
```

```bash
typst compile --input script=true my-talk/main.typ my-talk/script.pdf
```

## What there is

| | |
|---|---|
| `deck.with(...)` | applies the theme; takes the colours, fonts, paper |
| `title-slide(title:, subtitle:, authors:, affiliations:, date:, logos:)` | the first slide |
| `outline-slide()` | the parts of the talk, listed |
| `part-slide[Name]` | opens a part with a slide of its own |
| `part[Name]`, `part(none)` | names a part without a slide; ends the part |
| `slide(title:, big:, align:)[...]` | a slide |
| `standout[...]` | a slide of one statement |
| `appendix()` | ends the talk; later slides are A1, A2, ... |
| `hl[...]`, `aside[...]`, `claim[...]` | emphasis, a small grey note, a statement |
| `stat(value, label)`, `stats(..pairs)` | a key number; several in a row |
| `cols[..][..]` | columns |
| `panel(body, caption)`, `#figure` | a figure on a plate over its caption |
| `keep(key)`, `slides-of(key)` | point from a slide to slides of the appendix |
| `say(seconds, shows:)[...]` | the script |
| `indigo`, `amber`, `coral`, `sage`, `schemes`, `deep`, `wash`, `marked` | colours |

The [guide](docs/guide.md) describes each, with every argument.

## Changing the look

```typ
#import "@preview/mules:0.1.0": *

#show: deck.with(
  accent: coral,                    // the first colour
  palette: (coral, sage),           // the parts' colours in turn
  scheme: schemes.night,            // parchment, paper, night, or your own
  font: "Libertinus Serif",
  size: 22pt,
  paper: "presentation-4-3",
)
```

## Developing

To work on the theme, clone [the repository](https://github.com/Qazalbash/mules).
Its Makefile compiles the examples (`make`), checks that the template compiles as
slides and as a script (`make check`), draws the logo (`make logo`) and the
thumbnail (`make thumbnail`), and links the checkout as `@local/mules`
(`make install`), so that a deck can be tried against it.

## License

MIT-0: use it, the template included, without attribution. See [LICENSE](LICENSE).
