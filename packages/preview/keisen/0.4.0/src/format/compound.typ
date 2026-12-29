///! Alignment inside a combined cell.
///!
///! A combine pattern is a closure that returns content, so what it builds
///! cannot be read back directly. The pattern is called once more with a
///! marker in place of each source value, and the content it returns is split
///! at the markers: the markers are the values, everything between them is
///! glue. Each value then lines up down the column on its own separator, and
///! each piece of glue starts right after its value. Glue lines up with the
///! glue at the same place in other rows only where their values are the same
///! width.
///!
///! A pattern can drop the gap in a row that lacks a value. That row is split
///! on its own, and its values are placed by source, so they stay in line with
///! the rows that have every value.

#import "align.typ": align-slots, column-metrics, is-number

// A private-use character fences each marker, so no text a pattern writes is
// mistaken for one.
#let _FENCE = "\u{F8FF}"
#let _marker-text(index) = _FENCE + str(index) + _FENCE

// A marker for the source at `index`, counted from 0 in `from` order. It is
// text, like the formatted content a pattern otherwise receives, so a pattern
// that reads `.text` from its values runs on it too.
#let value-marker(index) = text(_marker-text(index))

#let _marker-index(body) = {
  if type(body) != content or body.func() != text { return none }
  let found = body.text.match(regex("^" + _FENCE + "(\\d+)" + _FENCE + "$"))
  if found == none { none } else { int(found.captures.first()) }
}

// The children of a content tree, with nested sequences expanded in place and
// empty sequences and empty text dropped. `+` flattens a sequence it joins and
// markup nests it, so two calls that build the same text can differ only in
// nesting; this is the form they are compared in. A serialised template
// writes an empty text node before a leading value, which is no glue.
#let flatten(body) = {
  if type(body) != content { return (body,) }
  if body.func() == [].func() { return body.children.map(flatten).join(default: ()) }
  if body.func() == text and body.text == "" { return () }
  (body,)
}

// Wrappers that add no width of their own. Each slot is measured inside its
// wrapper but the wrapper renders once, so any other element, such as `box`
// with an inset or `pad`, would count its extra space once per slot.
#let _inline-wrappers = (strong, emph, highlight, underline, overline, strike, smallcaps, sub, super, link)

// The marker an element wraps, when the marker is its only content and the
// element is an inline wrapper. A `text(..)` call with settings returns a
// styled element instead, whose settings cannot be compared with another row's,
// so it is not a wrapper, and the cell does not split.
#let _wrapped-index(element) = {
  if element.func() not in _inline-wrappers { return none }
  let fields = element.fields()
  if "body" in fields { _marker-index(fields.body) } else { none }
}

// Whether a marker sits anywhere inside an element, however deep, including
// inside a longer string a pattern built from one.
#let _holds-marker(element) = {
  if type(element) != content { return false }
  if element.func() == text { return element.text.contains(_FENCE) }
  if element.func() == [].func() { return element.children.any(_holds-marker) }
  element.fields().values().any(field => (
    (type(field) == content and _holds-marker(field))
      or (type(field) == array and field.any(_holds-marker))
  ))
}

// The pieces of a pattern's output, in order: `(kind: "value", index,
// wrapper)` or `(kind: "glue", body)`. `wrapper` is the element around the
// marker, or `none` for a bare one. Returns `none` when the output cannot be
// split: a marker nested deeper than one wrapper, a source written twice or
// left out. With `partial`, a source can be left out, and one value is enough.
#let split-pattern(output, count, partial: false) = {
  let pieces = ()
  let glue = ()
  let seen = ()
  for child in flatten(output) {
    let index = _marker-index(child)
    let wrapper = none
    if index == none and type(child) == content {
      index = _wrapped-index(child)
      if index != none { wrapper = child }
    }
    if index == none {
      // A run of boxes is one line, so glue that breaks it does not split.
      if _holds-marker(child) or child.func() in (linebreak, parbreak) { return none }
      glue.push(child)
      continue
    }
    if index in seen { return none }
    seen.push(index)
    if glue.len() > 0 { pieces.push((kind: "glue", body: glue.join())) }
    glue = ()
    pieces.push((kind: "value", index: index, wrapper: wrapper))
  }
  if glue.len() > 0 { pieces.push((kind: "glue", body: glue.join())) }
  if seen.len() == 0 or (not partial and seen.len() != count) { return none }
  pieces
}

// Whether the split of `marker-output` describes `real-output`, the pattern's
// output for `values`. The marker call cannot see a pattern that branches on
// its values, such as one that drops a missing error, so the split is kept
// only when putting each value back where its marker was gives exactly the
// real output. Both sides are compared flattened, since `+` and markup nest
// the same value differently.
//
// A wrapper is compared field by field around its value.
#let split-matches(marker-output, real-output, values) = {
  let real = flatten(real-output)
  let at = 0
  for child in flatten(marker-output) {
    let index = _marker-index(child)
    if index != none {
      let expected = flatten(values.at(index))
      if real.slice(at, calc.min(at + expected.len(), real.len())) != expected { return false }
      at += expected.len()
      continue
    }
    if at >= real.len() { return false }
    let found = real.at(at)
    at += 1
    let wrapped = if type(child) == content { _wrapped-index(child) } else { none }
    if wrapped == none {
      if found != child { return false }
      continue
    }
    if type(found) != content or found.func() != child.func() { return false }
    let mine = child.fields()
    let theirs = found.fields()
    if mine.keys().sorted() != theirs.keys().sorted() { return false }
    for (name, field) in mine {
      if name == "body" {
        if flatten(theirs.at(name)) != flatten(values.at(wrapped)) { return false }
      } else if theirs.at(name) != field {
        return false
      }
    }
  }
  at == real.len()
}

// A value's content inside the element the pattern wrapped it in. The marker
// the wrapper holds is replaced by a show rule, which keeps every setting the
// wrapper carries without rebuilding it.
#let _dressed(body, piece) = {
  if piece.wrapper == none { return body }
  show _marker-text(piece.index): _ => body
  piece.wrapper
}

// Glue as it renders in its box. A space at the edge of a box is dropped, so
// each space becomes a non-breaking one, which is kept and measures the same.
#let _glue(body) = flatten(body).map(child => if child.func() == [ ].func() { [#sym.space.nobreak] } else { child }).join(default: [])

#let _is-compound(value) = type(value) == dictionary and value.at("kind", default: none) == "compound"
#let _opaque(value) = if type(value) == content { value } else { [#value] }

// The sources of a split, in the order the pattern writes them.
#let _value-order(pieces) = pieces.filter(piece => piece.kind == "value").map(piece => piece.index)

// One row of a combined column: a compound cell when the row splits, and the
// pattern's own output when it does not. `marked` is the pattern's output for a
// marker in place of every source and `base` its split. `values` are the row's
// formatted sources and `contents` the same as content.
//
// The row keeps the split only when putting its own values back gives what the
// pattern returned for them. A pattern can drop a gap, and that split does not
// describe the row. The pattern is then called once more for the row, with a
// marker for each number and the row's own content for the rest, so it takes the
// branch it took for the real values. The row keeps this split under the same
// condition, and only when its values come in the column's order. A pattern that
// branches on a number keeps its real output in the rows no split describes.
#let compound-cell(pattern, marked, base, values, contents) = {
  let real = pattern(..contents)
  // A cell of words has no separator to line up on, and padding each word
  // to the widest in the column would only open gaps between them.
  if base == none or not values.any(is-number) { return real }

  let shape = base
  let full = split-matches(marked, real, contents)
  if not full {
    let output = pattern(..values.zip(contents).enumerate().map(((index, (value, content))) => {
      if is-number(value) { value-marker(index) } else { content }
    }))
    shape = split-pattern(output, values.len(), partial: true)
    if shape == none or not split-matches(output, real, contents) { return real }
    let order = _value-order(shape)
    if order != _value-order(base).filter(index => index in order) { return real }
  }
  (
    kind: "compound",
    pieces: shape.map(piece => if piece.kind == "value" { piece + (value: values.at(piece.index)) } else { piece }),
    base: base,
    full: full,
    real: real,
  )
}

// The value piece of the source at `index`, or `none` in a row that lacks it.
#let _value-at(pieces, index) = pieces.find(piece => piece.kind == "value" and piece.index == index)

// The widest rendering of each piece of a combined column, measured in each
// cell's text style. The pieces are those of `base`, the shape of a row that
// has every value. A value position holds the decimal metrics of the numbers
// in it, and a width that also covers the widest value that is not a number,
// such as a substituted gap. `start` is the place of a piece in the run, and
// `width` is that of the whole run. Glue is measured on full rows only, so the
// text of a row that lacks a value never widens the column. Returns `none` when
// no cell in the column split.
#let compound-metrics(cells, styles) = {
  let rows = cells.zip(styles).filter(((cell, style)) => _is-compound(cell))
  if rows.len() == 0 { return none }
  let in-style(body, style) = measure(if style == none { body } else { text(..style, body) }).width
  let widest(widths) = calc.max(0pt, ..widths)
  let full = rows.filter(((cell, style)) => cell.full)

  let pieces = rows.first().first().base.enumerate().map(((position, piece)) => {
    if piece.kind == "glue" {
      let widths = full.map(((cell, style)) => in-style(_glue(cell.pieces.at(position).body), style))
      return (kind: "glue", width: widest(widths))
    }
    let entries = rows
      .map(((cell, style)) => (piece: _value-at(cell.pieces, piece.index), style: style))
      .filter(entry => entry.piece != none)
    // The element around a value can differ in a row that lacks another one, so
    // each number is measured inside its own.
    let number = column-metrics(
      entries.map(entry => entry.piece.value),
      styles: entries.map(entry => entry.style),
      dresses: entries.map(entry => body => _dressed(body, entry.piece)),
    )
    let opaque = entries
      .filter(entry => not is-number(entry.piece.value))
      .map(entry => in-style(_dressed(_opaque(entry.piece.value), entry.piece), entry.style))
    let digits = if number == none { 0pt } else { number.values().sum() }
    (kind: "value", index: piece.index, number: number, width: calc.max(digits, widest(opaque)))
  })

  let placed = ()
  let end = 0pt
  for piece in pieces {
    placed.push(piece + (start: end))
    end += piece.width
  }
  (kind: "compound", pieces: placed, width: end)
}

// A value as it renders inside its box: a number padded to `number`, the
// decimal metrics of its position, anything else as it is, both inside the
// pattern's wrapper.
#let _value-body(piece, number) = _dressed(
  if is-number(piece.value) and number != none { align-slots(piece.value, number) } else { _opaque(piece.value) },
  piece,
)

// Each piece of a compound cell as it renders inside its box, padded to the
// column's metrics.
#let compound-pieces(cell, metric) = cell.pieces.map(piece => {
  if piece.kind == "glue" { return _glue(piece.body) }
  _value-body(piece, _value-at(metric.pieces, piece.index).number)
})

// A value as it renders in its box, with the width it leaves to the glue after
// it. A number's trailing slots shrink to its own rendering. The walk goes back
// from the end and stops after the first slot the number fills, so the slots
// before it keep their width and the separators still line up. The separator is
// in the walk: an integer among decimals has none, and its empty box would open
// a gap. A value that is not a number leaves the rest of its box with `hug`, and
// nothing without it. Widths are measured in the text style in force, so this
// runs where the row renders.
#let compound-slack(piece, measures, hug: false) = {
  let number = measures.number
  if not is-number(piece.value) {
    let body = _value-body(piece, number)
    return (body: body, number: number, slack: if hug { measures.width - measure(body).width } else { 0pt })
  }
  let own = column-metrics((piece.value,), dresses: (body => _dressed(body, piece),))
  let slack = 0pt
  for name in ("trail", "exponent", "fraction", "separator") {
    slack += number.at(name) - own.at(name)
    number.insert(name, own.at(name))
    if own.at(name) > 0pt { break }
  }
  (body: _value-body(piece, number), number: number, slack: slack)
}

// Two widths that differ by less than this are the same width: a sum of
// measured widths carries rounding, more so in a row with its own text style.
#let _TOLERANCE = 0.01pt

// A compound cell laid out as a run of boxes. Each value starts at the place of
// its source down the column, and glue fills the space up to the next value the
// row has, or up to the end of the run. A number hugs the end of its value, and
// the width it leaves goes to the glue after it, so glue starts right after its
// value. Glue lines up with other rows only where their values are the same
// width. A value that is not a number starts right after the glue before it.
// At the start of a row there is no such glue, so the value sits at the end of
// its box, and glue there sits against the value after it.
//
// Space with no glue in it is a box, not `h`, which a line end would drop. The
// run keeps its total width, and is pinned left to right like a single number,
// which reads left to right in every script. Overhang is off: it lets a value's
// last full stop hang past its box, where the glue that follows covers it, and
// `n.e.` reads as `n.e`.
//
// A run of boxes cannot wrap, so in a column narrower than the run the cell
// falls back to the pattern's own content, which can. A row that lacks a value
// falls back too when its glue does not fit the space it has.
//
// `layout` is a block, so it is boxed: a footnote mark stays on its line.
#let align-compound(cell, metric) = box(layout(size => {
  let end = metric.width
  if end > size.width + _TOLERANCE { return cell.real }

  let run = ()
  let cursor = 0pt
  for (position, piece) in cell.pieces.enumerate() {
    if piece.kind == "glue" {
      // Glue is one piece up to the next value, so what follows it is a value.
      let next = cell.pieces.at(position + 1, default: none)
      let stop = if next == none { end } else { _value-at(metric.pieces, next.index).start }
      let glue = _glue(piece.body)
      if not cell.full and measure(glue).width > stop - cursor + _TOLERANCE { return cell.real }
      run.push(box(width: stop - cursor, align(if position == 0 { right } else { left }, glue)))
      cursor = stop
      continue
    }
    let measures = _value-at(metric.pieces, piece.index)
    if measures.start > cursor { run.push(box(width: measures.start - cursor)) }
    let (body, slack) = compound-slack(piece, measures, hug: position > 0)
    let width = measures.width - slack
    run.push(box(width: width, align(right, body)))
    cursor = measures.start + width
  }
  if end > cursor { run.push(box(width: end - cursor)) }
  text(dir: ltr, overhang: false, run.join())
}))
