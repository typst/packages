///! Selector matching and format application.
///!
///! Selectors are uniform across every directive, and every predicate takes one
///! argument: Typst closures fail on arity mismatch, and `row => ..` is what
///! people write. Row position travels on the reserved `_index` key instead of
///! a second parameter.

#import "../data.typ": column
#import "../parts/substitutions.typ": substitution-for
#import "../theme/options.typ": option
#import "../utils/errors.typ": check, fail, fail-type
#import "nanoplot.typ": draws-plot, nanoplot-cell, shared-domain

// One entry per field a selector addresses, so a directive is answered in the
// words of the field the caller wrote. A note is matched through `matches-row`
// and a synthetic row, so it took the rows wording and pointed the caller at
// `row.units`, which `cells-source-notes` does not take.
#let SELECTOR-FIELDS = (
  columns: (
    expected: "auto, a name, an array of names, or a predicate",
    hint: "Write \"units\", (\"units\", \"price\"), or name => name != \"units\".",
  ),
  rows: (
    expected: "auto, an index, an array of indices, or a predicate",
    hint: "Write 0, (0, 2), or row => row.units > 100.",
  ),
  notes: (
    expected: "auto, a note position, an array of positions, or a predicate",
    hint: "Notes are numbered from zero, in the order the footer prints them.",
  ),
)

#let fail-selector(field, selector) = {
  let (expected, hint) = SELECTOR-FIELDS.at(field)
  fail-type(field, "selector", selector, expected, hint: hint)
}

#let matches-column(selector, name) = {
  if selector == auto {
    true
  } else if type(selector) == str {
    selector == name
  } else if type(selector) == array {
    name in selector
  } else if type(selector) == function {
    selector(name)
  } else {
    fail-selector("columns", selector)
  }
}

// Whether a selector spells the column out, as against matching it through
// `auto` or a predicate.
#let names-column(selector, name) = selector == name or (type(selector) == array and name in selector)

// A group label is one value for many rows, so it takes only a directive that
// names its column and addresses neither rows nor the row: a blanket format was
// written for the body.
#let reaches-group-label(directive, name) = (
  names-column(directive.columns, name)
    and directive.rows == auto
    and not directive.at("cell", default: false)
    and "nanoplot" not in directive
)

// `field` names what the selector addresses. Notes ride this matcher on a
// synthetic row carrying only `_index`, and say so, so a bad note selector is
// not reported as a bad row selector.
#let matches-row(selector, row, field: "rows") = {
  if selector == auto {
    true
  } else if type(selector) == int {
    row._index == selector
  } else if type(selector) == array {
    row._index in selector
  } else if type(selector) == function {
    selector(row)
  } else {
    fail-selector(field, selector)
  }
}

// Group and spanner labels are selected by equality rather than by name: a group
// label comes from the data or from `table-row-group`, and a spanner label is
// content written by hand. Both live here because two places read them, the
// location DSL and the summary directives, and each had its own reading. The
// summaries coerced every numeric selector to a string, so a group labelled with
// the integer 3 answered to a style and not to a summary, and the two disagreed
// about which group they meant.
#let matches-label(selector, label) = {
  if selector == auto {
    true
  } else if type(selector) == array {
    selector.any(candidate => matches-label(candidate, label))
  } else if type(selector) == function {
    selector(label)
  } else if type(label) == str and type(selector) in (int, float) {
    // A group derived from a numeric column carries its label as a string, so a
    // numeric selector matches the label it obviously means. A label that is
    // itself a number is compared as one.
    str(selector) == label
  } else {
    selector == label
  }
}

// What a selector spells out, as against what it filters for. A name that does
// not resolve is a typo and is reported; `auto` and a predicate match nothing in
// silence, since a table built from filtered data legitimately has fewer rows on
// some renderings than on others. Every directive that names something draws the
// line here, so the location DSL and the format directives cannot disagree.
// What a selector spells out is held to the kind the field reads. An array of
// the wrong kind used to be filtered instead: an index written among the column
// names was dropped, so the directive landed on fewer columns than the caller
// wrote and said nothing about why.
//
// A value that is neither the kind, an array, `auto` nor a predicate is refused
// here rather than left to the matchers. They see one candidate at a time, so a
// table with no notes, no rows or no columns never ran them and the selector
// went unread. Whether a selector is usable does not depend on what the table
// turned out to hold, and an empty part is where a caller has least to go on.
//
// That holds for every selector a directive carries: the columns, the rows, and
// every selector of the location DSL. The rows of a format, a substitution, a
// colour directive and a group are matched a row at a time, so `_validate` reads
// each of them through `check-selector` or `check-rows` below.
//
// The whole selector is reported rather than the one element, since that is what
// was written, and the message is the one the matchers give. `field` is carried
// for the same reason `matches-row` carries it: the kind alone cannot tell a
// note position from a row index.
#let named(selector, kind, field: auto) = {
  if type(selector) == kind { return (selector,) }
  let named-field = if field != auto { field } else if kind == str { "columns" } else { "rows" }
  if type(selector) != array {
    if selector == auto or type(selector) == function { return () }
    fail-selector(named-field, selector)
  }
  if selector.all(candidate => type(candidate) == kind) { return selector }
  fail-selector(named-field, selector)
}

// The reading on its own, for a field whose elements nothing then walks. A
// caller that has something to do with the positions loops over `named`
// instead.
#let check-selector(selector, kind, field: auto) = {
  let _ = named(selector, kind, field: field)
}

// A row the data does not have, in one reading for every directive that
// addresses rows. The location DSL and `table-row-group` each wrote it out, so
// the two could drift apart.
#let check-rows(scope, selector, count) = {
  for position in named(selector, int) {
    check(
      position >= 0 and position < count,
      scope,
      "row " + repr(position) + " is not in the data",
      hint: "Rows are numbered from zero, and this table has " + str(count) + " of them.",
    )
  }
}

// The last matching directive wins for a given cell, which makes "format the
// column, then override a few rows" read in the order it is written. Formatters
// always see the raw value, never an already-formatted one, so replacing rather
// than composing is safe.
// Substitutions are tested before formatting, so a gap never reaches a
// formatter that would refuse it, and a substituted cell is opaque content.
#let _substitution(substitutions, name, row, value) = substitution-for(
  substitutions.filter(directive => matches-column(directive.columns, name) and matches-row(directive.rows, row)),
  value,
)

// The position of the directive that formats a row, or none.
#let _chosen(applicable, row) = {
  let chosen = none
  for (position, directive) in applicable.enumerate() {
    if matches-row(directive.rows, row) { chosen = position }
  }
  chosen
}

// Which columns hold nanoplots, so the parts that aggregate can leave them out:
// a series of readings has no total, no mean, and no minimum.
#let nanoplot-columns(formats, columns) = {
  columns.filter(name => formats.any(directive => (
    "nanoplot" in directive and matches-column(directive.columns, name)
  )))
}

// A nanoplot is the one formatter whose output depends on the rest of the
// column, so its cell function is built here, where the column is: the domain
// spans the values below rather than arriving as an argument nobody can check.
// The formatter a directive stands for, given the theme it is rendered under.
//
// A number directive carries how to build its formatter rather than the
// formatter itself, since `group-separator: auto`, `decimal-separator: auto` and
// `rounding: auto` are answered by "number-group-separator",
// "number-decimal-separator" and "number-rounding" on the theme, which does not
// exist when the directive is written. Body cells and summary cells both come
// through here, so both read the same conventions.
#let formatter-for(directive, options) = {
  // A summary takes a bare formatter function as well as a directive, and a
  // function is already the thing a directive is unwrapped into.
  if type(directive) == function { return directive }
  if "family" not in directive { return directive.function }
  (directive.family)((
    group: option(options, "number-group-separator"),
    decimal: option(options, "number-decimal-separator"),
    rounding: option(options, "number-rounding"),
  ))
}

// A cell inset side, held to a plain length: an array or a function is not an
// inset a width can be taken from.
#let _inset-length(inset, value) = {
  check(
    type(value) == length,
    "cell-inset",
    "a table with a nanoplot column needs an inset given as a length",
    value: inset,
    hint: "Give a length or a dictionary of lengths, such as (x: 0.5em).",
  )
  value
}

// The left and right shares of a cell inset, following Typst: a side wins over
// `x`, which wins over `rest`, and a side nothing names keeps the table's own
// 5pt, as the table it is handed to does. Read only for a nanoplot column, so a
// table without one keeps whatever inset it had.
#let _horizontal-inset(inset) = {
  if type(inset) != dictionary { return (left: _inset-length(inset, inset), right: _inset-length(inset, inset)) }
  let side(name) = _inset-length(inset, inset.at(name, default: inset.at("x", default: inset.at("rest", default: 5pt))))
  (left: side("left"), right: side("right"))
}

// Every nanoplot directive naming a column, in the order they were written.
#let nanoplot-directives(formats, name) = formats.filter(directive => (
  "nanoplot" in directive and matches-column(directive.columns, name)
))

// The least width of a column that no `columns-width` names: the plot plus the
// inset on both sides.
#let nanoplot-track(directive, inset) = {
  let (left, right) = _horizontal-inset(inset)
  directive.nanoplot.width + left + right
}

// Several directives can name one column, and the column holds the widest plot.
// If two widths are equal, the later directive wins.
// Some widths do not have the same order at all font sizes, for example 4em and 60pt.
// Those are compared at the current font size, which needs `context`.
// Other widths need no `context`.
#let widest-nanoplot(directives) = directives.fold(none, (widest, directive) => {
  if widest == none { return directive }
  let difference = directive.nanoplot.width - widest.nanoplot.width
  if difference.abs >= 0pt and difference.em >= 0 { return directive }
  if difference.abs <= 0pt and difference.em <= 0 { return widest }
  if directive.nanoplot.width.to-absolute() >= widest.nanoplot.width.to-absolute() { directive } else { widest }
})

// The rows of a column whose cell draws a plot, as against text, a substitution
// or nothing.
#let plot-rows(spec, name) = {
  let applicable = spec.formats.filter(directive => matches-column(directive.columns, name))
  range(spec.data.len()).filter(position => {
    let row = spec.data.at(position)
    let value = row.at(name, default: none)
    if _substitution(spec.substitutions, name, row, value) != none { return false }
    let chosen = _chosen(applicable, row)
    if chosen == none { return false }
    let directive = applicable.at(chosen)
    "nanoplot" in directive and draws-plot(directive.nanoplot, value)
  })
}

// What the plot may draw in, given the column's `columns-width` entry, or
// `auto` when it has none. A column width includes the inset, so a width that is
// not a fixed length, or that leaves nothing inside the inset, cannot hold a
// plot.
#let _WIDTH-HINT = "Give it in em or pt, wider than twice the cell inset."

#let _check-fixed-width(given) = {
  if type(given) == length { return }
  fail(
    "columns-width",
    "a nanoplot column needs a fixed width",
    value: given,
    hint: _WIDTH-HINT,
  )
}

#let content-width(directive, given, inset, mark-room: 0pt, indent-room: 0pt) = {
  let (left, right) = _horizontal-inset(inset)
  if given == auto { return directive.nanoplot.width }
  _check-fixed-width(given)
  let content = given - left - right
  // A width in em and the inset in pt (or the reverse) cannot be ordered outside
  // `context`, so only a width that is no wider in either unit is refused.
  check(
    content.abs > 0pt or content.em > 0,
    "columns-width",
    "a nanoplot column is narrower than its cell inset",
    value: given,
    hint: _WIDTH-HINT,
  )
  // An indent and a mark are measured, so there is a context to resolve the em in.
  if indent-room != 0pt {
    check(
      content.to-absolute() > indent-room,
      "columns-width",
      "a nanoplot column has no room for its plot beside the stub indent",
      value: given,
      hint: "Widen the column, or lower stub-indent-step.",
    )
  }
  if mark-room != 0pt {
    check(
      content.to-absolute() - indent-room > mark-room,
      "columns-width",
      "a nanoplot column has no room for its plot beside the footnote mark",
      value: given,
      hint: "Widen the column, or put the footnote on the column label.",
    )
  }
  content - indent-room - mark-room
}

// The content width of a column, from its `columns-width` entry. An entry of
// `auto` names the column and gives it no width, which is not the same as
// naming nothing.
//
// A combined cell holds text beside its plot, so the plot keeps its own width
// and the text takes the rest of the column.
#let _column-content-width(directive, widths, name, inset, room) = {
  if name in widths { _check-fixed-width(widths.at(name)) }
  let given = widths.at(name, default: auto)
  let content = content-width(
    directive,
    given,
    inset,
    mark-room: room.at("mark", default: 0pt),
    indent-room: room.at("indent", default: 0pt),
  )
  if given == auto or not room.at("combined", default: false) { return content }
  let width = directive.nanoplot.width
  check(
    (content - width).to-absolute() > -0.01pt,
    "columns-width",
    "a combined column is narrower than its nanoplot",
    value: given,
    hint: "Widen the column, or give format-nanoplot a smaller width.",
  )
  width
}

// Whether a column is combined with its own plot, as against being a plot alone.
#let holds-combined-plot(combines, name) = {
  let own = combines.filter(directive => directive.into == name)
  own.len() > 0 and name in own.last().from
}

// How far the ink of each row's plot stops short of the plot box, as its renderer
// reports it with `ink-end`. A renderer without the key fills the box.
#let plot-gaps(spec, name, rows, room) = {
  let applicable = spec.formats.filter(directive => matches-column(directive.columns, name))
  let inset = option(spec.options, "cell-inset")
  let values = column(spec.data, name)
  // One domain and one width for each directive, not for each row.
  let reported = applicable.map(directive => {
    if "nanoplot" not in directive { return none }
    let nanoplot = directive.nanoplot
    let ink-end = nanoplot.plot.at("ink-end", default: none)
    if ink-end == none { return none }
    (
      ink-end: ink-end,
      domain: shared-domain(values, nanoplot.plot.readings, given: nanoplot.domain),
      width: _column-content-width(directive, spec.widths, name, inset, room),
    )
  })
  rows
    .map(row => {
      let found = reported.at(_chosen(applicable, spec.data.at(row)))
      if found == none { return (str(row), 0pt) }
      let end = (found.ink-end)(values.at(row), domain: found.domain, width: found.width)
      check(
        type(end) == length,
        "format-nanoplot",
        "ink-end must return a length",
        value: end,
        hint: "Return the distance from the left edge of the plot, such as 2em.",
      )
      let width = found.width.to-absolute()
      (str(row), width - calc.max(0pt, calc.min(end.to-absolute(), width)))
    })
    .to-dict()
}

#let _formatter(directive, values, options, width, plot-text) = {
  if "nanoplot" not in directive { return formatter-for(directive, options) }
  let nanoplot = directive.nanoplot
  let domain = shared-domain(values, nanoplot.plot.readings, given: nanoplot.domain)
  nanoplot-cell(nanoplot, domain, width, plot-text: plot-text)
}

#let apply-formats(
  rows,
  formats,
  name,
  substitutions: (),
  options: (:),
  widths: (:),
  plot-text: (:),
  room: (:),
) = {
  let values = column(rows, name)
  // Which directives name this column does not vary by row, and a nanoplot's
  // domain does not vary by cell, so both are settled once for the column.
  let applicable = formats.filter(directive => matches-column(directive.columns, name))
  let inset = option(options, "cell-inset")
  let formatters = applicable.map(directive => _formatter(
    directive,
    values,
    options,
    if "nanoplot" in directive { _column-content-width(directive, widths, name, inset, room) },
    plot-text,
  ))

  rows.map(row => {
    let value = row.at(name, default: none)

    let substitution = _substitution(substitutions, name, row, value)
    if substitution != none { return substitution.replacement }

    let chosen = _chosen(applicable, row)
    // A cell formatter is handed the row it sits in; every other formatter sees
    // the value alone, because that is what people write.
    if chosen == none {
      value
    } else if applicable.at(chosen).cell {
      (formatters.at(chosen))(row)
    } else {
      (formatters.at(chosen))(value)
    }
  })
}

// The axes a column asks for, one `(top, bottom)` pair per column. The directive
// is the one the column's track is sized from, and the domain and the content
// width are the ones `apply-formats` hands the cells, so an axis lines up with
// the plots under it. A column with no readings has no domain, hence no axis.
#let column-axes(spec, rooms: (:)) = {
  let inset = option(spec.options, "cell-inset")
  spec.columns.map(name => {
    let none-drawn = (top: none, bottom: none)
    let directive = widest-nanoplot(nanoplot-directives(spec.formats, name))
    if directive == none { return none-drawn }
    let nanoplot = directive.nanoplot
    if nanoplot.plot.axis == none { return none-drawn }
    let domain = shared-domain(column(spec.data, name), nanoplot.plot.readings, given: nanoplot.domain)
    if domain == none { return none-drawn }
    let width = _column-content-width(directive, spec.widths, name, inset, rooms.at(name, default: (:)))
    let draw(side) = {
      let drawn = (nanoplot.plot.axis)(domain: domain, width: width, side: side)
      check(
        type(drawn) in (content, str, type(none)),
        "format-nanoplot",
        "axis must return content or none",
        value: drawn,
        hint: "Return none for no axis on that side.",
      )
      drawn
    }
    (top: draw("top"), bottom: draw("bottom"))
  })
}
