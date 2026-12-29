///! Layout decisions taken before any cell is emitted.
///!
///! Alignment per column, the decimal metrics a column is padded to, and the
///! content a summary cell ends up holding. `assemble.typ` reads these and puts
///! cells together; nothing here knows what a `table.cell` is.

#import "../data.typ": column
#import "../format/align.typ": align-slots, fitted, is-number, styled-metrics
#import "../format/compound.typ": align-compound, compound-cell, compound-metrics, split-pattern, value-marker
#import "../format/date.typ": iso-pattern
#import "../format/apply.typ": apply-formats, formatter-for, matches-column, reaches-group-label
#import "../format/number.typ": reading-of
#import "../parts/substitutions.typ": is-missing, substitution-for
#import "../theme/options.typ": option
#import "../utils/errors.typ": fail

// Directives that cover a whole column rather than picking rows out of it.
//
// This is the one predicate that decides whether a summary row is formatted at
// all, and it is asked three times: once for the metrics a column is padded to,
// once for the cell that padding is applied to, and once for substitutions. The
// first two disagreeing is what put summary cells outside their column's
// metrics, so they ask the same question here rather than each spelling it.
// A cell formatter reads the row it sits in, and a summary row is an aggregate
// with no row behind it, so it covers nothing here: the column falls back to
// whichever plain directive covers it, or to the aggregate itself.
#let covering(directives, name) = {
  directives.filter(directive => (
    matches-column(directive.columns, name)
      and directive.rows == auto
      and not directive.at("cell", default: false)
  ))
}

// Numeric columns sit against the end edge, everything else against the start
// edge. Direction-relative, because Typst lays cells out along the writing
// direction and reverses column order in right-to-left text.
// A gap is read through `is-missing`, so the three spellings of one answer the
// same way: `none`, an empty string, and `float.nan`. Testing against `none`
// alone made the empty string a value, which is the spelling a CSV or a JSON
// export writes, so a column of numbers with one gap in it stopped looking
// numeric and moved to the start edge. It also made a column of all `float.nan`
// look numeric, since nothing in it was `none`, so a column holding nothing sat
// against the end edge.
#let infer-alignment(rows, name) = {
  let values = column(rows, name).filter(value => not is-missing(value))
  if values.len() == 0 { return start }
  if values.all(value => reading-of(value) != none) { end } else { start }
}

// A combined column has no data of its own to infer from. When `cells` is
// given, one with a row that split lines up its values on their separators, so
// it takes the end edge like a numeric column.
#let column-alignments(spec, cells: none) = {
  let infer = option(spec.options, "infer-alignment")
  spec.columns.enumerate().map(((position, name)) => {
    let inferred = if not infer {
      start
    } else if cells != none and cells.at(position).any(cell => (
      type(cell) == dictionary and cell.at("kind", default: none) == "compound"
    )) {
      end
    } else {
      infer-alignment(spec.data, name)
    }
    spec.align.at(name, default: inferred)
  })
}

// The stub is not in the column list, so it is read by name rather than by
// position. Start is where a row name goes, and nothing is inferred: the stub
// labels the rows rather than carrying data to line up.
//
// A table with no stub has no row-name column, and a dictionary cannot be asked
// for a key of none, so the absence is answered before the lookup.
#let stub-alignment(spec) = {
  if spec.stub.rowname == none { return start }
  spec.align.at(spec.stub.rowname, default: start)
}

// The theme option when it names an alignment, the column's own edge when it
// leaves the choice to the column. Both label rows follow the rule, so both read
// it from here rather than each spelling it.
#let label-alignment(named, fallback) = if named == auto { fallback } else { named }

// A summary label sits in the leading column, a stub or a label column, where
// there is one and in the first column where there is not, and follows that
// column's edge as every other cell in the column does. A label column has no
// stub to take an edge from, so it takes the start edge. Both summary-label
// cells read it from here, so the two answers agree by construction rather than
// by two people writing the same thing.
// A table whose every column is hidden still draws a grand summary, and there
// is then no column for the label to follow, so it takes the start edge.
#let summary-label-alignment(alignments, has-leading-column, stub-align) = {
  if has-leading-column { return stub-align }
  alignments.at(0, default: start)
}

// The types that Typst can only print as code, with the article that the error
// message needs.
#let _NO-DISPLAY = (duration: "a duration", array: "an array", dictionary: "a dictionary")

// Built-in formatters return the alignment dictionary rather than content, so
// the slots can be padded to line a column up on its separator. Always returns
// content: a cell holds content, and an unformatted column still carries
// whatever the data had in it.
#let slots-to-content(value) = {
  if value == none { return [] }
  if type(value) == content { return value }
  if type(value) == dictionary and value.at("kind", default: none) == "compound" { return value.real }
  if is-number(value) {
    let digits = value.integer + value.separator + value.fraction
    // Only the slots that carry something are joined, so a plain number stays
    // one piece of content rather than becoming a sequence padded with empties.
    // Slot order matches align-slots, which puts the sign ahead of the symbol:
    // -€5 is a debt and €-5 is a typo.
    let pieces = if value.prefix == none {
      ([#(value.sign + digits)],)
    } else {
      ([#(value.sign)], [#(value.prefix)], [#digits])
    }
    if value.exponent != none { pieces.push([#(value.exponent)]) }
    if value.suffix != none { pieces.push([#(value.suffix)]) }
    return pieces.join()
  }
  if type(value) == bool { return [#repr(value)] }
  if type(value) == datetime { return [#value.display(iso-pattern(value))] }
  let kind = repr(type(value))
  if kind in _NO-DISPLAY {
    fail(
      "display-table",
      "a cell holds " + _NO-DISPLAY.at(kind) + ", which has no display of its own",
      value: value,
      hint: "Name the column in format() and return the text to show.",
    )
  }
  [#value]
}

// The formatted cells of every visible column, in column order.
//
// A combined column has no data of its own: its cells are built by handing the
// pattern the formatted content of its sources. That is why combine sits after
// format in the pipeline.
//
// The pattern returns content, which cannot be lined up, so it is also called
// once with a marker in place of each source and its output split into values
// and glue. With decimal alignment off, for the table or for this combine with
// `align: false`, it is not, so a pattern that cannot take a marker still has a
// way to run. The markers are the same in every row, so one call serves the whole
// column. `compound-cell` decides which rows keep the split.
#let column-cells(spec, plot-text: (:), rooms: (:)) = {
  let formatted(name) = apply-formats(
    spec.data,
    spec.formats,
    name,
    substitutions: spec.substitutions,
    options: spec.options,
    widths: spec.widths,
    plot-text: plot-text,
    room: rooms.at(name, default: (:)),
  )

  spec.columns.map(name => {
    let combine = spec.combines.filter(directive => directive.into == name)
    if combine.len() == 0 { return formatted(name) }

    // The last directive wins, as everywhere else.
    let directive = combine.last()
    let sources = directive.from.map(formatted)
    let aligned = option(spec.options, "decimal-align") and directive.align
    let marked = if aligned { (directive.pattern)(..range(sources.len()).map(value-marker)) } else { none }
    let pieces = if aligned { split-pattern(marked, sources.len()) } else { none }
    range(spec.data.len()).map(position => {
      let values = sources.map(cells => cells.at(position))
      compound-cell(directive.pattern, marked, pieces, values, values.map(slots-to-content))
    })
  })
}

// The stub's cells, ready to render. The stub is formatted like any other
// column, so a format directive naming the row-name column reaches it, but it
// takes no decimal metric: those are computed per data column and the stub is
// not among them, so a stub of figures is ragged where the same figures in a
// data column line up.
//
// Named here rather than written inside the renderer, so that rule is one call
// and a test can read what the renderer emits.
#let stub-cells(spec, plot-text: (:), rooms: (:)) = {
  if spec.stub.rowname == none { return () }
  apply-formats(
    spec.data,
    spec.formats,
    spec.stub.rowname,
    substitutions: spec.substitutions,
    options: spec.options,
    widths: spec.widths,
    plot-text: plot-text,
    room: rooms.at(spec.stub.rowname, default: (:)),
  ).map(slots-to-content)
}

// The group labels, ready to render, one per group. A derived label is a
// `group-by` key, which is always a string, so a directive reads the typed value
// from the first row of the group. `spec.groups` keeps the raw labels, which
// summaries and locations select by.
#let group-labels(spec) = {
  let name = spec.stub.group
  if name == none { return spec.groups.map(group => [#group.label]) }
  let formats = spec.formats.filter(directive => reaches-group-label(directive, name))
  let substitutions = spec.substitutions.filter(directive => reaches-group-label(directive, name))
  spec.groups.map(group => {
    let value = spec.data.at(group.rows.first()).at(name, default: none)
    let substitution = substitution-for(substitutions, value)
    if substitution != none { return slots-to-content(substitution.replacement) }
    if formats.len() == 0 { return slots-to-content(value) }
    slots-to-content(formatter-for(formats.last(), spec.options)(value))
  })
}

// One indentation level per row, taken from the column the stub names. A table
// with no indent column has no levels at all, and a row that carries no value in
// that column sits flat rather than failing: a sparse row store is data with a
// gap in it, not data with an error in it.
//
// Always one entry per row, so the renderer indexes it by row position without
// asking whether there are levels at all.
#let stub-depths(spec) = {
  if spec.stub.indent == none { return (0,) * spec.data.len() }
  column(spec.data, spec.stub.indent).map(level => if level == none { 0 } else { level })
}

// The `text` settings that keisen gives a label, less those that the style of
// its cell sets. The style is outside the label, so a setting kept here wins.
#let label-settings(properties, ..settings) = {
  // A serialised `"text": null` arrives as `none`, which sets nothing.
  let styled = (:) + properties.at("text", default: none)
  settings.named().pairs().filter(((key, _)) => key not in styled).to-dict()
}

// A stub cell's body: the row name in the stub's weight, moved one indentation
// step in per level of depth.
//
// Named here rather than written inside the renderer, for the reason
// `stub-cells` is: the rule is then one call, and a test can measure what the
// renderer emits rather than rebuilding it.
#let stub-body(spec, name, depth, properties: (:)) = {
  let weight = option(spec.options, "stub-weight")
  let named = text(..label-settings(properties, weight: weight), name)
  if depth == 0 { return named }
  h(option(spec.options, "stub-indent-step") * depth) + named
}

// What a summary cell shows: `none` for a blank cell, the replacement of a
// substitution, or the value formatted through the same path as the body cells
// above it, either by its own format or by whichever directive covers the
// column.
#let summary-slots(spec, entry, name) = {
  // A column that the summary does not cover has no key. Its cell is blank and
  // takes no substitution, because nothing is missing there.
  if name not in entry.values { return none }
  let value = entry.values.at(name)

  // A covered column takes the substitutions that cover the whole column, also
  // when its aggregate returns `none`.
  let substitution = substitution-for(covering(spec.substitutions, name), value)
  if substitution != none { return substitution.replacement }

  if value == none { return none }
  if entry.format != none { return (formatter-for(entry.format, spec.options))(value) }
  let directives = covering(spec.formats, name)
  if directives.len() == 0 {
    value
  } else {
    (formatter-for(directives.last(), spec.options))(value)
  }
}

// The content of one summary cell, padded to its column's metrics. `style` is
// the cell's `text` style, as `metrics` read it.
#let summarised(spec, entry, name, metric, style: none) = {
  let slots = summary-slots(spec, entry, name)
  if slots == none { return [] }
  slots-to-content(align-slots(slots, fitted(metric, style)))
}

// The widest rendering of each slot per column, measured over the body cells and
// the summary cells together: a subtotal sitting outside its column's metrics is
// a subtotal that does not line up with the rows it totals.
//
// Measuring needs context, which the table body has, and the metrics are taken
// once per column rather than once per cell.
//
// `text-style` answers a cell's `text` style, or `none`, by the address
// `assemble` styles it under: a bold row renders wider digits, so it is
// measured bold. Body cells are addressed by data row, group summaries by
// `(group, row)`, grand summaries by their index.
#let metrics(spec, cells, summaries, text-style: (part, row, name) => none) = {
  if not option(spec.options, "decimal-align") { return spec.columns.map(name => none) }
  let addressed = ()
  for (group, entries) in summaries.groups.enumerate() {
    for (row, entry) in entries.enumerate() {
      addressed.push((entry: entry, part: "summary", row: (group: group, row: row)))
    }
  }
  for (row, entry) in summaries.grand.enumerate() {
    addressed.push((entry: entry, part: "grand-summary", row: row))
  }
  spec.columns
    .enumerate()
    .map(((position, name)) => {
      let body = cells.at(position)
      let summary = addressed
        .map(item => (slots: summary-slots(spec, item.entry, name), style: text-style(item.part, item.row, name)))
        .filter(item => item.slots != none)
      let styles = range(body.len()).map(row => text-style("body", row, name))
      let compound = compound-metrics(body, styles)
      if compound != none { return compound }
      styled-metrics(body + summary.map(item => item.slots), styles + summary.map(item => item.style))
    })
}

// One body cell as it renders: a compound cell as its run of boxes, a number
// padded to its column's separator, anything else as it is.
// `style` is the cell's `text` style, as `metrics` read it.
#let align-cell(value, metric, style: none) = {
  let compound = type(value) == dictionary and value.at("kind", default: none) == "compound"
  if compound and metric != none and metric.at("kind", default: none) == "compound" {
    return align-compound(value, metric)
  }
  if metric != none and metric.at("kind", default: none) == "compound" { return slots-to-content(value) }
  slots-to-content(align-slots(value, fitted(metric, style)))
}
