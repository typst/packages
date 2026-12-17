// Lists (`itemize`, `enumerate`, `description` from `report.cls` at 12pt).
//
// LaTeX right-aligns each label in a box that ends `\labelsep` before the item
// text, and indents the text by the `\leftmargin` of the nesting level. The
// level counts all list kinds together; labels count bullets and numbers
// separately.

#import "metrics.typ": *
#import "page-shrink.typ": body-stream, end-marker, nested, nested-par-skip

/// `\labelsep`: 0.5em of Computer Modern 12pt.
#let label-sep = 5.87494 * tpt

/// Geometry per nesting level, from `size12.clo`: `\leftmargin`, the space
/// above the list (`\topsep` + `\parsep`, plus `\partopsep` when it follows a
/// paragraph), below it (`\topsep` + `\parskip` after the outermost list), and
/// between items (`\itemsep` + `\parsep`).
#let levels = (
  (margin: list-indent, above: 9 * tpt + 5 * tpt, below: 10 * tpt + par-skip, between: 10 * tpt),
  (margin: 25.84982 * tpt, above: 7.5 * tpt + 2.5 * tpt, below: 5 * tpt, between: 5 * tpt),
  (margin: 22.32468 * tpt, above: 2.5 * tpt + 1 * tpt, below: 2.5 * tpt, between: 2.5 * tpt),
  (margin: 19.97487 * tpt, above: 2.5 * tpt, below: 2.5 * tpt, between: 2.5 * tpt),
)
#let deepest = levels.len() - 1

/// `\labelitemi` ... `\labelitemiv`.
#let item-labels = ([•], text(weight: "bold")[–], [∗], [·])
/// `\labelenumi` ... `\labelenumiv`.
#let enum-patterns = ("1.", "(a)", "i.", "A.")

/// Nesting depth of all lists, and of bullet and numbered lists separately
/// (which select the label), counted from 0 outside any list.
#let depth = state("meliora-rochester-list-depth", (all: 0, items: 0, enums: 0))

/// A label right-aligned in the box that ends `\labelsep` before the text.
#let label-box(level, label) = box(width: levels.at(level).margin - label-sep, align(right, label))

/// The bullet of the current list (call inside the list).
#let bullet = context {
  let d = depth.get()
  label-box(calc.min(d.all - 1, deepest), item-labels.at(calc.min(d.items - 1, deepest)))
}

/// The number label of the current list (call inside the list).
#let enum-label(n) = context {
  let d = depth.get()
  let pattern = enum-patterns.at(calc.min(d.enums - 1, deepest))
  label-box(calc.min(d.all - 1, deepest), numbering(pattern, n))
}

/// Show rule for lists and enumerations: track the depth, add the block
/// spacing of the list's level, and give lists nested in it the item spacing
/// of the next level. (A list's own settings are fixed before its show rule
/// runs, so they must come from the enclosing list.)
#let show-list(it) = (
  context {
  let d = depth.get()
  let level = calc.min(d.all, deepest)
  let next = levels.at(calc.min(d.all + 1, deepest))
  let kind = if it.func() == list { "items" } else { "enums" }
  depth.update(d => d + (all: d.all + 1, (kind): d.at(kind) + 1))
  block(above: levels.at(level).above, below: levels.at(level).below, nested({
    set list(spacing: next.between)
    set enum(spacing: next.between)
    it
  }))
  depth.update(d)
  }
) + end-marker(body-stream)

/// Show rule for term lists (`description`): bold terms that hang into the
/// list's left margin.
#let show-terms(it) = block(above: levels.first().above, below: levels.first().below, nested({
  set par(first-line-indent: 0pt, hanging-indent: list-indent)
  for (index, item) in it.children.enumerate() {
    if index > 0 { v(levels.first().between - nested-par-skip) }
    [#text(weight: "bold", item.term)#h(label-sep)#item.description]
    parbreak()
  }
}) + end-marker(body-stream))

/// List settings for the whole document.
#let lists(body) = {
  set list(indent: 0pt, body-indent: label-sep, spacing: levels.first().between, marker: bullet)
  set enum(indent: 0pt, body-indent: label-sep, spacing: levels.first().between, numbering: enum-label)
  show list: show-list
  show enum: show-list
  show terms: show-terms
  body
}
