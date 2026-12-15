# The mules guide

- [The deck](#the-deck)
- [Slides](#slides)
- [Parts](#parts)
- [The appendix](#the-appendix)
- [On a slide](#on-a-slide)
- [Colours](#colours)
- [The script](#the-script)
- [Recipes](#recipes)
- [Moving a deck from `theme.typ`](#moving-a-deck-from-themetyp)

Everything below is imported with

```typ
#import "@preview/mules:0.1.0": *
```

## The deck

```typ
#show: deck.with(...)
```

applies the theme to all that follows. Every argument may be left out.

| Argument | Default | |
|---|---|---|
| `accent` | `indigo` | The first colour: the title slide, `#hl`, `#claim`, `#stat`, and the slides outside every part. |
| `emphasis` | `auto` | The colour of `#hl`. `auto` is the accent. Set it to `ink` in a deck whose colours carry a meaning of their own (see [Recipes](#recipes)). |
| `palette` | `auto` | The colours of the parts, in turn; they repeat when the parts outnumber them. `auto` is the accent followed by the rest of indigo, amber, coral, sage. One colour, `palette: indigo`, gives a deck in one colour. |
| `scheme` | `schemes.parchment` | The colours of the page. See [Colours](#colours). |
| `total` | `false` | `true` prints the slide number as "3 / 12". |
| `footer` | `none` | A line at the foot of every slide, on the left. |
| `font` | `"New Computer Modern"` | The text's font. |
| `math-font` | `"New Computer Modern Math"` | The font of the mathematics. |
| `size` | `21pt` | The size of the body's type. Every other size on a slide is a multiple of it. |
| `paper` | `"presentation-16-9"` | Any paper Typst knows; `"presentation-4-3"` for 4:3. |
| `flipped` | `false` | Passed to the page. |
| `margin` | `(:)` | Any of `x`, `top`, `bottom`; the defaults are 1.6 cm, 2.95 cm, 1.5 cm. The head of a slide (the part's name, the title, the progress line) lies in the top margin. |
| `preview` | `none` | The slides' PDF, for the script to show each slide beside its words. See [The script](#the-script). |
| `script-paper` | `"a4"` | The paper of the script. |
| `script-size` | `12.5pt` | The size of the script's type. |

Anything Typst can set can still be set after it:

```typ
#show: deck.with(accent: sage)
#set text(lang: "de")
#show raw: set text(font: "Fira Code")
```

## Slides

### `title-slide`

```typ
#title-slide(
  title: [Quiet slides \ for a talk with parts],
  subtitle: [A tour],
  authors: [A. Author#super[1] and B. Author#super[2]],
  affiliations: [#super[1]An Institute #h(1em) #super[2]A University],
  date: [A conference, 2026],
  logos: (image("a.svg", height: 1.2cm), image("b.svg", height: 1.6cm)),
)
```

Every argument is optional. The title is set at the largest size at which it fits on
the lines you gave it: break it with `\` where it should break. The logos stand in a
row at the top left; give each its height.

### `slide`

```typ
#slide(title: [A slide])[...]
```

| Argument | Default | |
|---|---|---|
| `title` | `none` | A slide without a title has no head: no part's name, no progress line. |
| `big` | `false` | Sets the body larger, for a slide of a few lines. |
| `align` | `horizon` | Where the body lies in the height of the slide: `horizon`, `top` or `bottom`. |

A title too long for its line is set smaller, in three steps, before it is broken. A
deck of titles of two lines wants a larger top margin: `deck.with(margin: (top:
3.8cm))`.

Lists take the part's colour: the bullets of `-`, the numbers of `+`.

### `standout`

```typ
#standout[One statement, alone on its slide.]
```

The page in a wash of the part's colour and the statement large in the middle. It is
counted and numbered like any slide, though its number is not shown.

### `outline-slide`

```typ
#outline-slide()             // or: #outline-slide(title: [Plan])
```

Lists the parts of the talk, each with its number in its colour. It finds them
itself, wherever in the deck it stands.

## Parts

```typ
#part-slide[Results]   // a slide that opens the part
#part[Results]         // the same, without a slide
#part(none)            // ends the part
```

A part gives the slides after it its name, above their titles, and its colour: the
first part the first colour of the palette, the second the second, and so on. A row
of small squares at the head of each slide, one a part, shows which part the talk is
in.

The slide `part-slide` makes has no number and is not counted. After `part(none)`
the slides have no name above the title and take the accent: use it before the
summary and the last slide.

## The appendix

```typ
#appendix()
```

ends the talk and makes no slide. The slides after it are numbered A1, A2, ...; they
are not in the total of `total: true`, and the progress line stays full on them.

To point at them from a slide of the talk, mark them with `keep` and name them with
`slides-of`:

```typ
#slide(title: [Results])[
  ...
  #align(right, aside[All plots: appendix #slides-of("plots")])   // "A1–A3", a link
]

#appendix()
#slide(title: [More plots])[#keep("plots") ...]
```

The numbers are counted, so they follow the slides as the appendix changes. `keep`
and `slides-of` work for any slides, not only those of the appendix.

## On a slide

| | |
|---|---|
| `hl[...]` | Emphasis: bold, in the deck's `emphasis` colour. |
| `aside[...]` | A small grey note. |
| `claim(color: auto)[...]` | The one statement of a slide: italic on a wash of the colour, a bar at its left. `auto` is the accent. |
| `stat(value, label, color: auto)` | A key number in large type over what it is. |
| `stats(..pairs, color: auto, gutter: 1cm)` | Several in a row: `#stats(([42], [lorem ipsum]), ([7], [dolor sit]))`. |
| `cols(..bodies, widths: auto, gutter: 1cm, align: horizon)` | Columns, of equal width unless `widths` says otherwise: `#cols(widths: (2fr, 1fr))[wide][narrow]`. |
| `panel(body, caption, frame: true)` | A figure over a small caption, on a plate unless `frame` is `false`. |
| `plate(body)` | The plate alone: a white box with a hairline about it. |
| `marked(color)` | Makes a mark of the deck's own: `#let warm = marked(deep(coral))`, then `#warm[lorem ipsum]`. |

Typst's own `#figure` is set as a panel: its image on a plate and its caption small
under it, with no "Figure 1:". The plate is there so that a plot drawn on white is a
plate on the page and not a patch; it is drawn outside the image and moves nothing.

Tables keep Typst's ways. The rules of a journal's table are

```typ
#table(
  columns: 3, stroke: none,
  table.hline(stroke: 1pt + ink),
  table.header([], aside[LOREM], aside[IPSUM]),
  table.hline(stroke: 0.4pt + ink),
  [Dolor sit amet], [12], [34],
  table.hline(stroke: 1pt + ink),
)
```

## Colours

**The palette** is `indigo`, `amber`, `coral`, `sage`. Any colour can be the accent
or in the palette: `deck.with(accent: teal, palette: (teal, maroon))`.

**A scheme** is the colours of the page:

| Key | |
|---|---|
| `ground` | the page |
| `ink` | the type |
| `muted` | the small grey type: asides, captions, the footer |
| `track` | hairlines, and the unfilled length of the progress line |
| `shade` | the fill behind a `claim` in a colour without hue, such as the ink |
| `plate` | the plate under a figure |

There are three: `schemes.parchment` (the default: a warm page and charcoal type),
`schemes.paper` (white, for a projector that washes colours out, or for print) and
`schemes.night` (dark). A dictionary with only some of the keys replaces those of
the parchment scheme:

```typ
#show: deck.with(scheme: schemes.night)
#show: deck.with(scheme: (ground: rgb("#F4F7FA"), shade: rgb("#E6ECF2")))
#show: deck.with(scheme: schemes.night + (plate: rgb("#F0F0F0")))
```

`ground`, `ink`, `muted` and `track` are also there as names, with the parchment
scheme's values; in a deck with another scheme use `schemes.night.ink` and the like.

**A colour comes in three strengths**: itself, for rules and small marks; deep, for
small type; and a wash of it over the page, for whatever is filled.

| | |
|---|---|
| `deep(c, lightness: 50%, ground: ...)` | `c` made strong enough for small type: darkened on a light page, lightened on a dark one. |
| `wash(c, strength: 15%, ground: ...)` | A tint of the page in `c`. |
| `on(c, light: white, dark: ink)` | The colour of text that lies on `c`. |

`ground` is the page they are made for and defaults to the parchment's; on another
page pass it: `deep(coral, ground: schemes.night.ground)`.

## The script

What is said over a slide is written after it:

```typ
#slide(title: [A slide])[...]
#say(25, shows: [Three points and a statement.])[
  What is said over the slide, in 25 seconds.
]
```

`say` puts nothing on the slides. Its first argument is the seconds the words take;
`shows` is an optional line on what the slide shows, for the speaker's eye.

```bash
typst compile talk.typ
```

```bash
typst compile --input script=true talk.typ script.pdf
```

The second command lays the same file out as a document on A4: a section for each
slide that has a `say`, with the slide's number and title, when it begins and ends on
the clock (the seconds added up), and the words. Under the title is the length of the
talk. The slides themselves are not drawn. A slide that opens a part has no words: the
script marks where it is clicked through.

To show each slide small beside its words, tell the deck where the slides' PDF is:

```typ
#show: deck.with(preview: path("talk.pdf"))
```

Compile the slides first, then the script. The pictures are the pages of that PDF,
found by counting, so they are as new as that PDF, and a slide whose body runs over
onto a second page puts those after it one out. (`path(...)` makes the name relative
to the deck; the bytes, `read("talk.pdf", encoding: none)`, do as well.)

## Recipes

**A deck whose colours mean something.** Where the curves of the plots have colours,
keep those colours for those things alone: make the emphasis the ink, and a mark for
each.

```typ
#let lorem = marked(teal)
#let ipsum = marked(maroon)
#show: deck.with(emphasis: ink)
// ... #lorem[lorem ipsum] against #ipsum[dolor sit]
```

**References.**

```typ
#slide(title: [References], align: top)[
  #set text(size: 0.8em)
  #bibliography("refs.bib", title: none, style: "apa")
]
```

**A logo on every slide.** `footer` takes any content:

```typ
#show: deck.with(footer: image("logo.svg", height: 0.5cm))
```

**Helpers of the deck's own.** A deck that shows many plots the same way says so
once:

```typ
#let plot(name, caption, ..size) = panel(image("figures/" + name + ".pdf", ..size), caption)
#slide(title: [Two plots])[
  #cols(plot("lorem", [Lorem ipsum], height: 6cm), plot("dolor", [Dolor sit], height: 6cm))
]
```

**Slide numbers of the deck's own.** `slide-number` is the counter of the slides:
`context slide-number.display()`.

## Moving a deck from `theme.typ`

The theme began as a single file copied from deck to deck. A deck written for it
needs these changes:

- `#import "theme.typ": *` becomes `#import "@preview/mules:0.1.0": *`.
- The script's pictures: `--input slides=deck.pdf` is gone; give the deck
  `preview: path("deck.pdf")` instead. `--input script=true` is as it was.
- A deck's own `kept` and `see-appendix` become `keep` and `slides-of`.
- The sizes of type are now multiples of `size`, the ornaments of the slides follow
  the height of the page, and a long title shrinks before it breaks. At the defaults
  the slides look as they did.
