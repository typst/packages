// What goes on a slide: emphasis, notes, statements, numbers, figures, columns.

#import "core.typ": *

// Bold in a colour: the mark of a deck whose colours mean something.
//   #let warm = marked(deep(coral))
//   #warm[lorem ipsum]
#let marked(color) = body => text(fill: color, weight: "bold", body)

// Emphasis, in the colour the deck chose for it.
#let hl(body) = context text(fill: config.get().emphasis, weight: "bold", body)

// A small grey note.
#let aside(body) = context text(size: sized(0.6), fill: scheme().muted, body)

// The one statement of a slide: italic on a wash of the accent or of `color`, a bar in
// that colour at its left.
#let claim(color: auto, body) = context block(
  width: 100%,
  inset: (x: 0.9em, y: 0.65em),
  fill: behind(chosen(color)),
  stroke: (left: 3pt + chosen(color)),
  text(style: "italic", body),
)

// A key number in large type over what it is.
#let stat(value, label, color: auto) = context stack(
  spacing: 0.45em,
  text(size: 1.6em, weight: "bold", fill: chosen(color), value),
  text(size: 0.62em, fill: scheme().muted, label),
)

// Key numbers in a row, each a pair of a value and what it is:
//   #stats(([42], [lorem ipsum]), ([7], [dolor sit]))
#let stats(color: auto, gutter: 1cm, ..cells) = grid(
  columns: cells.pos().map(_ => 1fr),
  column-gutter: gutter,
  ..cells.pos().map(((value, label)) => stat(value, label, color: color)),
)

// Columns side by side, of equal width unless `widths` says otherwise:
//   #cols[left][right]
//   #cols(widths: (2fr, 1fr))[wide][narrow]
#let cols(widths: auto, gutter: 1cm, align: horizon, ..columns) = grid(
  columns: if widths == auto { columns.pos().map(_ => 1fr) } else { widths },
  column-gutter: gutter,
  align: align,
  ..columns.pos(),
)

// The caption under a figure: small, italic, grey. `panel` and #figure share it.
#let caption-text(body) = context text(
  size: sized(0.6),
  style: "italic",
  fill: scheme().muted,
  body,
)
// The plate a plot lies on, with a hairline about it, so that a plot drawn on white is
// a plate on the page and not a patch. It is drawn outside the plot and moves nothing.
#let plate(body) = context box(
  fill: scheme().plate,
  stroke: 0.5pt + scheme().track,
  outset: 0.1cm,
  body,
)

// A figure with a small caption centred under it, on a plate unless `frame` is false.
#let panel(body, caption, frame: true) = align(center, stack(
  spacing: caption-gap,
  if frame { plate(body) } else { body },
  caption-text(caption),
))

// Marks the slide it is on with `key`, and `slides-of(key)` names the slides so
// marked, as a link to the first: "A1–A3". For pointing from a slide of the talk to
// what is kept in the appendix.
//   #slide(title: [Results])[... #aside[All plots: appendix #slides-of("plots")]]
//   #slide(title: [More plots])[#keep("plots") ...]
#let keep(key) = [#metadata(key)<mules-kept>]
#let slides-of(key) = context {
  let marks = query(<mules-kept>).filter(m => m.value == key)
  assert(marks.len() > 0, message: "no slide is marked with #keep(\"" + key + "\")")
  let first = slide-label-at(marks.first().location())
  let last = slide-label-at(marks.last().location())
  link(marks.first().location(), if first == last { first } else { first + "–" + last })
}
