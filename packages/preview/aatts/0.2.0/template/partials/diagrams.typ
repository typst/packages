// diagrams drawn with third-party packages, in the aatts palette and the units of the
// active theme; each takes its content as arguments and is at most as wide as its container

#import "@preview/cetz:0.5.3"
#import "@preview/fletcher:0.6.0" as fletcher
#import "@preview/tdtr:0.6.1" as tdtr

#import "@preview/aatts:0.2.0": constants
#import "helpers.typ": scales, strokes, fit


// arrow of a cetz line in `stroke` (a dictionary of stroke and mark)
#let arrow(stroke) = (
  stroke: stroke,
  mark: (end: "stealth", fill: std.stroke(stroke).paint, scale: .6),
)

// width of `body` in canvas units of one text size (context only)
#let width-of(body) = measure(body).width / scales().font.md

// cetz canvas of `draw`, one unit is the text size of the theme (context only)
#let canvas(draw) = align(center, fit(cetz.canvas(length: scales().font.md, draw)))


// ============================================================
// Structures
// ============================================================

// constituency tree from a nested bullet list: unboxed labels, straight edges;
// `sink(n)` after a label moves its node down by n levels, so that the leaves align
#let syntax-tree(body) = context {
  let font = scales().font

  align(center, fit(tdtr.tidy-tree-graph(
    text-size: font.md,
    spacing: (font.md, font.md),
    draw-node: (stroke: none, defocus: 0),
    draw-edge: (
      tdtr.tidy-tree-draws.south-north-draw-edge,
      (marks: "-", stroke: strokes().dark),
    ),
    body,
  )))
}
#let sink(n) = tdtr.node-attr(sink: n)

// labelled arcs above `words`, each `(head, dependent, label)` by index;
// the height of an arc follows from the arcs below it
#let dependency(words, arcs, gap: 2.2) = context {
  let font = scales().font
  let dark = strokes().dark
  let height = 1.3

  // centres of the words
  let widths = words.map(width-of)
  let centres = ()
  let x = 0
  for width in widths {
    centres.push(x + width / 2)
    x += width + gap
  }

  // shorter arcs first: an arc lies above all arcs within its span
  let span(arc) = (calc.min(arc.at(0), arc.at(1)), calc.max(arc.at(0), arc.at(1)))
  let levels = ()
  for arc in arcs.sorted(key: arc => calc.abs(arc.at(0) - arc.at(1))) {
    let (start, end) = span(arc)
    let below = levels.filter(((other, _)) => {
      let (s, e) = span(other)
      start <= s and e <= end
    })
    levels.push((arc, calc.max(0, ..below.map(((_, level)) => level)) + 1))
  }

  canvas({
    import cetz.draw: *

    for (word, centre) in words.zip(centres) {
      content((centre, 0), text(top-edge: "ascender", bottom-edge: "descender", word))
    }
    for (((head, dep, label), level)) in levels {
      // tails on the same side of a head fan out, the lower arcs further out
      let side = if dep > head { 1 } else { -1 }
      let lane = levels.filter((((h, d, _), l)) => h == head and (d > h) == (dep > head) and l >= level).len()
      let (from, to) = (centres.at(head) + side * lane * .25, centres.at(dep))
      let top = .9 + level * height
      let control = (top - .25) / .75
      bezier((from, .9), (to, .9), (from, control), (to, control), ..arrow(dark))
      content(((from + to) / 2, top - .03), box(
        fill: white,
        inset: (x: .2em, y: .1em),
        text(size: font.xs, label),
      ))
    }
  })
}

// nested levels as rings, from the inside out: one `(name, unit)` per level,
// the name along the top of its ring and the unit along the bottom
#let levels(color: constants.palette.red, ring: 2.4, ..entries) = context {
  let font = scales().font
  let entries = entries.pos()
  let radius(i) = ring * (i + 1.6)
  let name-style = (size: font.sm, weight: "bold")
  let unit-style = (size: font.sm)

  // letters along the circle of `radius`, centred on top (upright) or at the bottom
  let arc-text(radius, body, style, top) = {
    import cetz.draw: *
    let space = width-of(text(..style)[x x]) - width-of(text(..style)[xx])
    let letters = body.clusters()
    let widths = letters.map(it => if it == " " { space } else { width-of(text(..style, it)) })
    let half = widths.sum() / radius / 2 * 1rad
    let offset = 0
    for (letter, width) in letters.zip(widths) {
      let along = (offset + width / 2) / radius * 1rad
      offset += width
      let angle = if top { 90deg + half - along } else { -90deg - half + along }
      content(
        (angle, radius),
        angle: if top { angle - 90deg } else { angle + 90deg },
        text(..style, top-edge: "cap-height", bottom-edge: "baseline", letter),
      )
    }
  }

  canvas({
    import cetz.draw: *

    for i in range(entries.len()).rev() {
      circle((0, 0), radius: radius(i), fill: color.lighten(calc.min(92%, 55% + 10% * i)), stroke: strokes().light)
    }
    for (i, (name, unit)) in entries.enumerate() {
      if i == 0 {
        content((0, .65), text(..name-style, upper(name)))
        content((0, -.65), text(..unit-style, unit))
      } else {
        arc-text(radius(i) - ring / 2, upper(name), name-style, true)
        arc-text(radius(i) - ring / 2, unit, unit-style, false)
      }
    }
  })
}


// ============================================================
// Relations
// ============================================================

// triangle of three `corners` (left, top, right) w/ labelled `edges`
// (left to top, top to right, left to right), the base dotted
#let triangle(corners, edges) = context {
  let dark = strokes().dark
  let (left, top, right) = ((0, 0), (7, 5.5), (14, 0))
  let slope = calc.atan2(7, 5.5)

  canvas({
    import cetz.draw: *

    line(left, top, right, stroke: dark)
    line(left, right, stroke: (paint: dark.paint, thickness: dark.thickness, dash: "dotted"))

    set-style(content: (padding: .5))
    for (position, anchor, label) in ((left, "north", corners.at(0)), (top, "south", corners.at(1)), (right, "north", corners.at(2))) {
      content(position, anchor: anchor, strong(label))
    }
    for (from, to, anchor, angle, label) in (
      (left, top, "south", slope, edges.at(0)),
      (top, right, "south", -slope, edges.at(1)),
      (left, right, "north", 0deg, edges.at(2)),
    ) {
      content((from, 50%, to), anchor: anchor, angle: angle, text(
        style: "italic",
        fill: constants.palette.grey.medium,
        label,
      ))
    }
  })
}

// pairs of points joined by offsets, e.g. word vectors: one `(source, target)` per pair,
// each a `(position, label)`, the positions in units of the text size
#let offsets(
  colors: (constants.palette.blue, constants.palette.red),
  title: none,
  ..pairs,
) = context {
  let font = scales().font
  let (light, dark) = strokes()
  let positions = pairs.pos().join().map(((position, _)) => position)
  // axes end beyond the outermost points
  let (x, y) = (0, 1).map(axis => calc.max(..positions.map(it => it.at(axis))) + 1.5)

  canvas({
    import cetz.draw: *

    line((0, 0), (x, 0), ..arrow(dark))
    line((0, 0), (0, y), ..arrow(dark))
    for (source, target) in pairs.pos() {
      line(
        (source.at(0), .3, target.at(0)), (target.at(0), .3, source.at(0)),
        ..arrow((paint: light.paint, thickness: dark.thickness, dash: "dashed")),
      )
      for (((position, label), color)) in ((source, target).zip(colors)) {
        circle(position, radius: .2, fill: color, stroke: none)
        content(position, anchor: "south", padding: .5, text(size: font.sm, label))
      }
    }
    if title != none {
      content((x / 2, -.5), anchor: "north", strong(title))
    }
  })
}

// `items` converging on one `result`, e.g. word forms on their stem
#let converge(items, result, title: none, color: constants.palette.blue, gap: 1.6) = context {
  let font = scales().font
  let widest = calc.max(..items.map(width-of))
  let result = text(weight: "bold", fill: color, result)
  let (start, end) = (widest + .6, widest + 3.6)
  let centre = -(items.len() - 1) / 2 * gap
  let right = end + .4 + width-of(result)

  canvas({
    import cetz.draw: *

    if title != none {
      content((right / 2, gap * 1.2), anchor: "south", padding: .3, strong(title))
      line((0, gap * 1.2), (right, gap * 1.2), stroke: scales().weight.lg + color)
    }
    for (i, item) in items.enumerate() {
      content((0, -i * gap), anchor: "west", item)
      line((start, -i * gap), (end, centre + (items.len() / 2 - i - .5) * .2), ..arrow(strokes().dark))
    }
    content((end + .4, centre), anchor: "west", result)
  })
}


// ============================================================
// Processes
// ============================================================

// steps joined by arrows in rows of `columns`, every second row from right to left;
// `columns: 1` stacks them
#let flow(columns: 4, width: 8em, height: 3.4em, ..steps) = context {
  let font = scales().font
  let steps = steps.pos()
  let position(i) = {
    let (row, column) = (calc.quo(i, columns), calc.rem(i, columns))
    (if calc.even(row) { column } else { columns - 1 - column }, row)
  }

  set par(justify: false, leading: .5em)
  align(center, fit(fletcher.diagram(
    spacing: font.md * 2,
    node-fill: constants.palette.grey.light,
    node-corner-radius: scales().weight.lg,
    edge-stroke: strokes().dark,
    ..steps.enumerate().map(((i, step)) => fletcher.node(
      position(i),
      step,
      width: width.to-absolute(),
      height: height.to-absolute(),
    )),
    ..range(steps.len() - 1).map(i => fletcher.edge(position(i), position(i + 1), "-|>")),
  )))
}
