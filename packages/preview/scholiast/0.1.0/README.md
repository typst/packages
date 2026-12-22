# scholiast

Tufte-style margin notes for Typst, with the feature set of the LaTeX
[`sidenotes`](https://ctan.org/pkg/sidenotes) package: numbered and unnumbered
notes, split mark/text pairs, margin figures and tables, captions set beside
their figure, and blocks that span the text and the margin.

A *scholiast* was an annotator who wrote notes in the margins of classical
manuscripts.

Positioning is handled by [`marginalia`](https://typst.app/universe/package/marginalia),
which supplies collision avoidance, two-sided margin swapping and wide blocks.
scholiast adds the LaTeX feature set and API on top of it.

```typ
#import "@preview/scholiast:0.1.0": *

#show: setup.with(book: true)

Notes work as they do in LaTeX#sidenote[A superscript marker in the text and
another beside this body, with automatic collision avoidance.], and a note may
outgrow its column for one-off wide content#sidenote(width: 150%)[
  #rect(width: 100%, height: 1cm)
  A widened note.
].
```

For a complete document, see [*Rhetorical figures*](https://github.com/mruessler/scholiast/blob/4a8a2d48bbc8602192952d5afd3b5684e556268e8b5be54f2a688aaf7a967218/examples/rhetorical-figures.pdf)
and its [source](https://github.com/mruessler/scholiast/blob/4a8a2d48bbc8602192952d5afd3b5684e556268e8b5be54f2a688aaf7a967218/examples/rhetorical-figures.typ).

## Setting up

`setup` configures the page and the default styling of note bodies. Wrap the
document in it with a show rule.

| Argument | Default | Meaning |
| --- | --- | --- |
| `inner` | `(far: 10mm, width: 30mm, sep: 6mm)` | Left margin: page edge to note column, the column itself, column to text block |
| `outer` | as `inner` | Right margin, described the same way |
| `top`, `bottom` | `25mm` | Vertical margins |
| `book` | `false` | Two-sided: margins alternate, and `"outer"`/`"inner"` become meaningful |
| `clearance` | `12pt` | Minimum gap between adjacent notes |
| `text-style` | `(size: 8pt)` | Merged into the text style of note bodies |
| `par-style` | `(justify: false, leading: 0.5em, spacing: 0.8em)` | Merged into the paragraph style of note bodies |

## Notes

```typ
#import "@preview/scholiast:0.1.0": *
#show: setup

#sidenote[Numbered, counter stepped.]
#sidenote(number: 42)[Numbered by hand; the counter is untouched.]
#margin-note[Unnumbered.]
#side-text[Free-standing margin text, set to yield to numbered notes.]
```

`sidenote` and `margin-note` take `dy` for a vertical offset, `side` for
`auto`/`"outer"`/`"inner"`/`"left"`/`"right"`/`"near"`, and `shift` to control
whether the note may move to avoid its neighbours. Reset the counter per chapter
with `sidenote-counter.update(0)`.

### Widening a single note

A note may be laid out wider than its column:

```typ
#import "@preview/scholiast:0.1.0": *
#show: setup
#let diagram = rect(width: 100%, height: 1cm)

#sidenote(width: 40mm)[#diagram Grown outwards, into the trim margin.]
#sidenote(width: 150%, extend: "inward")[#diagram Grown across the gutter.]
#margin-note(width: 45mm, extend: "both")[#figure(diagram, caption: [Both ways.])]
```

`width` is a length or a ratio of the column width; `extend` is `"outward"`
(default), `"inward"` or `"both"`. The body is boxed at the target width and
then displaced with `move`, which preserves layout size — so the natural height
is unchanged and collision avoidance still works. Only the horizontal overflow
is unmanaged: there is no clamping, and a width beyond the column plus `far`
(outward) or plus `sep` (inward) will run off the trim edge or over the text.

For a *widened* margin figure, compose with `margin-note` rather than reaching
for `margin-figure`: the latter measures its caption against the column, so a
wide body would leave the caption wrapping narrowly.

### Marks apart from their text

Where a note body cannot be written in place — inside a table cell, say — split
it in two:

```typ
#import "@preview/scholiast:0.1.0": *
#show: setup

A claim#sidenote-mark() and its evidence. #sidenote-text[The body, supplied later.]
```

Marks and texts are paired in document order, so an ordinary `sidenote` may
safely appear between the two halves.

## Figures

```typ
#import "@preview/scholiast:0.1.0": *
#show: setup
#let picture = rect(width: 100%, height: 2cm)
#let data = table(columns: 2, [a], [b])

// Wholly in the margin
#margin-figure(picture, caption: [In the margin.], label: "fig-a")
#margin-table(data, caption: [A small table.])

// Caption in the margin
#side-caption(picture, caption: [Beside its figure.], vpos: "top")

// Spanning text and margin
#wide-figure(picture, caption: [A wide figure.])
#wide-table(data, caption: [A wide table.])
#wide-block[Any content, spanning text and margin.]

See @fig-a.
```

`side-caption` keeps the figure at text-block width and moves only its caption,
aligning it to the `"top"`, `"centre"` or `"bottom"` of the figure. The default
per figure kind is set document-wide:

```typ
#import "@preview/scholiast:0.1.0": *
#show: setup

#set-caption-vpos("figure", "centre") // or "top", "bottom"
```

Because these functions return `context` blocks, a trailing `<label>` cannot
reach the figure inside them. Pass `label: "fig-a"` instead and reference it
with `@fig-a` as usual.

## Correspondence with LaTeX

The kebab-case names above are canonical; the LaTeX spellings are exported as
aliases for porting existing documents.

| LaTeX | scholiast |
| --- | --- |
| `\sidenote[num][off]{…}` | `sidenote(body, number:, dy:)` |
| `\sidenotemark[num]` | `sidenote-mark(number:)` |
| `\sidenotetext[num][off]{…}` | `sidenote-text(body, number:, dy:)` |
| `\marginnote{…}` | `margin-note(body)` |
| `sidetext` environment | `side-text(body)` |
| `\sidecaption[entry][off]{…}` | `side-caption(body, caption:, vpos:)` |
| `\sidecaptionvpos{figure}{c}` | `set-caption-vpos("figure", "c")` |
| `marginfigure` environment | `margin-figure(body, caption:)` |
| `margintable` environment | `margin-table(body, caption:)` |
| `figure*`, `table*` | `wide-figure`, `wide-table` |
| `\widetext` | `wide-block` |
| `sidenote` counter | `sidenote-counter` |

### Deliberate divergences

- **Split-note numbering.** LaTeX steps the counter at `\sidenotetext`, so an
  intervening `\sidenote` silently reuses a number. scholiast pairs marks with
  texts in document order instead, which makes interleaving safe.
- **No margin float.** A note anchored near the foot of a page is shifted up to
  stay inside the bottom margin rather than moving to the next page. LaTeX's
  `marginnote` behaves the same way; only `\marginpar` floats.
- **Wide floats do not float.** `wide-figure` is set where it is written.
  Wrapping it in `place(float: true)` breaks marginalia's position bookkeeping.
- **`side-caption` alignment is measured**, so it is exact for fixed-height
  content and approximate where the body reflows. `dy` is there for tuning.

## Also exported

`resolve-side(side)` turns `auto`/`"outer"`/`"inner"` into `"left"`/`"right"`
for the current page, and `widen(body, width, extend, side)` performs the
widening described above. Both require context and are useful when writing your
own wrappers.

## Tests

`tests/run.sh` compiles each case under `tests/` and compares the render against
a stored reference; `tests/run.sh update` regenerates the references.

The comparison is pixel by pixel and needs ImageMagick. The references were made
with Typst 0.15.1. On 0.13.1 and on the declared minimum, 0.12.0, every case
compiles with the same layout, but superscript markers are drawn slightly
differently, so the comparison fails there.

## Licence

MIT.
