///! Group and grand summary rows.
///!
///! An aggregation is any `values => value`, so the built-ins below and a
///! bespoke closure are interchangeable. They run on raw values, before the
///! format stage, which is what lets a summary cell format through the same
///! path as the body cells above it.

#import "../data.typ": column
#import "../format/apply.typ": matches-column, matches-label, names-column, nanoplot-columns
#import "../format/number.typ": decimal-max, reading-of, to-decimal
#import "../utils/errors.typ": NUMBER-TYPES, check, check-type
#import "substitutions.typ": is-missing

// Gaps are skipped rather than poisoning the result: a column with one missing
// reading still has a mean. Values arrive through the same door the formatters
// use, so a column of numeric strings aggregates as readily as it formats.
//
// The numbers are decimals. If a finite value does not fit one, such as 1e30 or
// 1e-40, they are all floats, so that no value is left out.
#let _numbers(values) = {
  let exact = values.map(to-decimal).filter(value => value != none)
  let readings = values.map(reading-of).filter(value => value != none and not value.is-infinite())
  if exact.len() == readings.len() { exact } else { readings }
}

// Division and roots have no decimal form, so these convert to floats.
#let _floats(values) = _numbers(values).map(float)

// Typst stops on a decimal total past the decimal range. A total can also leave
// the range and come back, so each step is checked.
#let _total(numbers) = {
  if type(numbers.first()) == float { return numbers.sum() }
  let zero = decimal("0")
  let one = decimal("1")
  let total = zero
  for number in numbers {
    let grows = total != zero and (total > zero) == (number > zero)
    if grows and calc.abs(total) > decimal-max - calc.abs(number) - one { return numbers.map(float).sum() }
    total += number
  }
  total
}

#let aggregate-sum(values) = {
  let numbers = _numbers(values)
  if numbers.len() == 0 { return none }
  _total(numbers)
}

// Every value that is present, of whatever type: a column of names has a count.
#let aggregate-count(values) = values.filter(value => not is-missing(value)).len()

#let aggregate-mean(values) = {
  let numbers = _floats(values)
  if numbers.len() == 0 { return none }
  numbers.sum() / numbers.len()
}

#let aggregate-min(values) = {
  let numbers = _numbers(values)
  if numbers.len() == 0 { return none }
  calc.min(..numbers)
}

#let aggregate-max(values) = {
  let numbers = _numbers(values)
  if numbers.len() == 0 { return none }
  calc.max(..numbers)
}

// Linear interpolation between order statistics, which is R's type 7 default;
// stated here because the nine competing definitions disagree.
#let aggregate-quantile(probability) = {
  check-type("aggregate-quantile", "probability", probability, NUMBER-TYPES, "a number")
  values => {
    // A decimal does not multiply with a float, and NaN does not compare with a
    // number.
    let share = float(probability)
    check(
      not share.is-nan() and probability >= 0 and probability <= 1,
      "aggregate-quantile",
      "probability must lie between 0 and 1",
      value: probability,
    )
    let numbers = _floats(values).sorted()
    if numbers.len() == 0 { return none }
    if numbers.len() == 1 { return numbers.first() }
    let position = share * (numbers.len() - 1)
    let lower = int(calc.floor(position))
    let upper = int(calc.ceil(position))
    if lower == upper { return numbers.at(lower) }
    numbers.at(lower) + (position - lower) * (numbers.at(upper) - numbers.at(lower))
  }
}

#let aggregate-median = aggregate-quantile(0.5)

// The sample definition, with n - 1 in the denominator.
#let aggregate-standard-deviation(values) = {
  let numbers = _floats(values)
  if numbers.len() < 2 { return none }
  let mean = numbers.sum() / numbers.len()
  calc.sqrt(numbers.map(value => calc.pow(value - mean, 2)).sum() / (numbers.len() - 1))
}

// A type is accepted as an aggregation because Typst calls its constructor.
#let _check-functions(scope, functions) = {
  let hint = "Write (Total: aggregate-sum)."
  check-type(scope, "functions", functions, dictionary, "a dictionary of labels to functions", hint: hint)
  for (label, aggregate) in functions {
    check-type(scope, "functions entry " + repr(label), aggregate, (function, type), "a function", hint: hint)
  }
}

// `functions` is named rather than positional so the call reads as what it is,
// a dictionary of label to aggregation: summary-rows(functions: (Total: sum)).
#let summary-rows(functions: (:), columns: auto, groups: auto, format: none, side: bottom) = {
  _check-functions("summary-rows", functions)
  (
    kind: "summary",
    scope: "group",
    functions: functions,
    columns: columns,
    groups: groups,
    format: format,
    side: side,
  )
}

#let grand-summary-rows(functions: (:), columns: auto, format: none, side: bottom) = {
  _check-functions("grand-summary-rows", functions)
  (
    kind: "summary",
    scope: "grand",
    functions: functions,
    columns: columns,
    groups: auto,
    format: format,
    side: side,
  )
}

// The label of each row a set of summary directives produces, in the order they
// are produced. The location DSL names these, so it must read the same order as
// `_rows-for` below: directive order, then the order the functions were written
// in.
#let summary-labels(directives) = directives.map(directive => directive.functions.keys()).flatten()

// The positions, among the rows a set of summary directives produces, of the
// rows that go on one side. A position counts in directive order whatever the
// side, so a location reaches the same row wherever it is put.
#let summary-positions(directives, side) = (
  directives
    .map(directive => (directive.side,) * directive.functions.len())
    .flatten()
    .enumerate()
    .filter(((_, placed)) => placed == side)
    .map(array.first)
)

// Directives that apply to one group, so a groups selector actually narrows the
// rows it produces.
//
// The location DSL reads a group selector through the same matcher, which is
// what makes a summary row and a style addressing it mean one group. They were
// spelled separately and drifted.
#let directives-for(directives, label) = {
  directives.filter(directive => matches-label(directive.groups, label))
}

// Columns holding a value no aggregation can carry, with the first row that
// does. `_numbers` drops an infinite reading, so the total printed under it
// would be the total of the other rows, claiming to be the total of the column.
// A result that overflows from finite readings leaves no row out, so it stays.
#let infinite-columns(rows, columns) = {
  columns
    .map(name => (
      name: name,
      row: rows.position(row => row.at(name, default: none) in (float.inf, -float.inf)),
    ))
    .filter(entry => entry.row != none)
}

// One entry per summary row: its label and the aggregated value per column.
//
// `named-only` is the column that only a directive naming it fills, or `none`.
#let _rows-for(directives, rows, columns, named-only) = {
  directives
    .map(directive => directive.functions
      .pairs()
      .map(((label, aggregate)) => (
        label: label,
        format: directive.format,
        values: {
          let out = (:)
          for name in columns.filter(name => matches-column(directive.columns, name)) {
            if name == named-only and not names-column(directive.columns, name) { continue }
            out.insert(name, aggregate(column(rows, name)))
          }
          out
        },
      )))
    .flatten()
}

// The rows of every group, in group order, and of the body as a whole.
#let _summarise(spec, columns, named-only) = (
  groups: spec.groups.map(group => _rows-for(
    directives-for(spec.summaries, group.label),
    group.rows.map(position => spec.data.at(position)),
    columns,
    named-only,
  )),
  grand: _rows-for(spec.grand-summaries, spec.data, columns, named-only),
)

// Whether the summary labels take a column of their own, in front of the first.
//
// With a stub they sit in it. Without one they sit in the first column, which
// leaves no room there for a value, so a directive that names that column and
// has a value for it gives the labels a column. `auto` and a predicate do not:
// a table that starts with a year would gain a column and a sum of its years.
//
// Reads `spec.groups`, so it takes a spec that is already built.
#let label-column(spec) = {
  if spec.stub.rowname != none or spec.columns.len() == 0 { return false }
  let first = spec.columns.first()
  let directives = spec.summaries + spec.grand-summaries
  if not directives.any(directive => names-column(directive.columns, first)) { return false }
  let rows = _summarise(spec, (first,), first)
  (rows.groups.flatten() + rows.grand).any(row => row.values.at(first, default: none) != none)
}

// Whether a column stands in front of the visible ones: the stub, or the label
// column. A summary label sits there, under an address that names no column.
#let has-leading-column(spec) = spec.stub.rowname != none or label-column(spec)

// Summaries per group, in group order, and then for the body as a whole.
//
// Nanoplot and combined columns are left out of every summary: a series of
// readings has no total, and a combined column holds content built from columns
// that are no longer shown. A column holding an infinity is left out for the
// same reason, since no aggregation can carry one. Naming any of them explicitly
// is refused when the spec is validated; this is what makes `columns: auto` skip
// them quietly.
//
// Beside a label column, the first column is filled only by a directive that
// names it. Without one the label covers that cell, so a total that another
// directive computes there through `auto` must not appear once it is uncovered.
#let summary-values(spec) = {
  let skip = (
    nanoplot-columns(spec.formats, spec.columns)
      + spec.combines.map(directive => directive.into)
      + infinite-columns(spec.data, spec.columns).map(entry => entry.name)
  )
  let columns = spec.columns.filter(name => name not in skip)
  _summarise(spec, columns, if label-column(spec) { spec.columns.first() })
}
