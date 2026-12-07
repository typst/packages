// displays of text and data set with plain Typst: annotated examples, tables, matrices
//
// all sizes are relative to the text, so the same call works in each format

#import "@preview/aatts:0.2.0": constants, widgets
#import "helpers.typ": fit


// ============================================================
// Annotated Text
// ============================================================

// quotation as a tinted card, w/ an optional `attribution` below
#let quoted(
  attribution: none,
  highlight: constants.palette.blue,
  width: 100%,
  body,
) = widgets.card(width: width, highlight: highlight, {
  set par(justify: false)
  emph(body)
  if attribution != none {
    linebreak()
    text(size: .9em, weight: "bold", fill: constants.palette.grey.medium, attribution)
  }
})

// words marked inline w/ a small `label`, e.g. `tag("ORG", color: ..)[Trier University]`
#let tag(label, color: constants.palette.blue, body) = box(
  fill: color.lighten(75%),
  radius: .2em,
  inset: (x: .25em),
  outset: (y: .25em),
  [#body #text(size: .65em, weight: "bold", fill: color.darken(45%), label)],
)

// words shared between two versions of a text
#let match = highlight.with(
  fill: constants.palette.olive.lighten(55%),
  extent: .08em,
)

// labelled bracketing, nested for phrases, e.g. `bracket("NP")[every draft]`
#let bracket(label, body) = [\[#box(text(size: .7em, baseline: .25em, label))#h(.2em)#body\]]


// ============================================================
// Tables
// ============================================================

// table w/ rules between groups only: one `(group, rows)` per group, the group name
// spans its rows; `header` is an array of cells, `args` go to the table
// (inside a `figure`, pass `kind: table`)
#let grouped-table(header, ..args) = {
  set par(justify: false)
  let groups = args.pos()

  table(
    columns: header.len(),
    align: left + horizon,
    stroke: none,
    ..args.named(),
    table.header(..header),
    ..groups.map(((group, rows)) => (
      table.hline(stroke: .05em + constants.palette.grey.medium),
      table.cell(rowspan: rows.len(), strong(group)),
      ..rows.flatten(),
    )).flatten(),
    table.hline(stroke: .05em + constants.palette.grey.medium),
  )
}

// grid of tiles, one `(glyph, ..captions)` array each: a large glyph above its captions,
// the first caption dark, the others muted
#let tiles(columns: 4, size: 1.6em, ..entries) = {
  set par(justify: false, leading: .4em)

  grid(
    columns: (1fr,) * columns,
    gutter: 1em,
    ..entries.pos().map(((glyph, ..captions)) => block(
      width: 100%,
      fill: constants.palette.grey.light,
      radius: .25em,
      inset: .8em,
      align(center, stack(
        spacing: .6em,
        // same height for every glyph, so the captions of a row stay aligned
        box(height: size, align(horizon, text(size: size, glyph))),
        ..captions.enumerate().map(((i, caption)) => text(
          size: .9em,
          weight: if i == 0 { "semibold" } else { "regular" },
          fill: if i == 0 { constants.palette.grey.dark } else { constants.palette.grey.medium },
          caption,
        )),
      )),
    )),
  )
}


// ============================================================
// Matrices and Spans
// ============================================================

// sequential colours, from pale (0) to dark red (1)
#let heat = gradient.linear(
  constants.palette.olive.lighten(88%),
  constants.palette.olive.lighten(30%),
  constants.palette.red,
  constants.palette.red.darken(45%),
)

// matrix of `values` (rows of numbers between 0 and 1) as coloured cells w/ a colour bar;
// the rows are named by `labels`, the columns by `column-labels` (default: the same, rotated)
#let heatmap(labels, values, column-labels: auto, cell: 3em) = {
  let column-labels = if column-labels == auto {
    labels.map(label => rotate(-90deg, reflow: true, label))
  } else {
    column-labels
  }
  assert(
    values.len() == labels.len() and values.all(row => row.len() == column-labels.len()),
    message: "heatmap: `values` must hold one row per label and one value per column",
  )
  // `share` 0 to 1 with two decimals
  let number(share) = {
    let cents = str(calc.round(share * 100))
    if share >= .995 { "1.00" } else { "0." + "0" * (2 - cents.len()) + cents }
  }
  let matrix = grid(
    columns: (auto,) + (cell,) * column-labels.len(),
    rows: (cell,) * labels.len() + (auto,),
    align: (x, y) => if x == 0 { right + horizon } else if y < labels.len() { center + horizon } else { center + top },
    inset: (x, y) => if x == 0 { (right: .6em) } else if y == labels.len() { (top: .6em) } else { 0pt },
    fill: (x, y) => if x > 0 and y < labels.len() { heat.sample(calc.clamp(values.at(y).at(x - 1), 0, 1) * 100%) },
    ..labels.zip(values).map(((label, row)) => (
      label,
      ..row.map(value => text(
        size: .9em,
        fill: if value > .5 { white } else { constants.palette.grey.dark },
        number(value),
      )),
    )).flatten(),
    [], ..column-labels,
  )
  let bar = grid(
    columns: (.8em, auto),
    rows: (cell * labels.len() / 4,) * 4,
    column-gutter: .4em,
    grid.cell(rowspan: 4, rect(width: 100%, height: 100%, stroke: none, fill: gradient.linear(..heat.stops(), angle: -90deg))),
    align(top)[1], [], [], align(bottom)[0],
  )

  set par(justify: false)
  fit(grid(columns: 2, column-gutter: 1em, matrix, bar))
}

// bars spanning consecutive `words`, e.g. the phrases of a sentence: one array of
// `(start, count, label)` per level, from top to bottom
#let spans(words, color: constants.palette.blue, ..levels) = context fit(grid(
  // as wide as the words, not stretched by the bars
  columns: words.map(word => measure(word).width + 1em),
  column-gutter: .3em,
  row-gutter: .4em,
  ..levels.pos().enumerate().map(((y, level)) => level.map(((start, count, label)) => grid.cell(
    x: start,
    y: y,
    colspan: count,
    block(
      width: 100%,
      fill: color.lighten(75%),
      radius: .2em,
      inset: .35em,
      align(center, text(size: .75em, weight: "bold", fill: color.darken(45%), label)),
    ),
  ))).flatten(),
  ..words.enumerate().map(((x, word)) => grid.cell(
    x: x,
    y: levels.pos().len(),
    align: center,
    inset: (top: .3em),
    word,
  )),
))
