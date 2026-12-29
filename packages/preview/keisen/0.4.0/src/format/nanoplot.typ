///! Nanoplot protocol and shared domains.
///!
///! The core owns the protocol, the domain, and the cell box. A nanoplot is
///! drawn by whichever renderer is passed as `plot`, and src/format/renderers.typ
///! provides four drawn with native Typst primitives. A renderer is a dictionary
///! of `draw`, `readings` and `axis`, and the core never looks inside a cell
///! value: `readings` is how a renderer says which numbers it contains.
///!
///! The domain spans every row in the column, because comparability down the
///! column is the whole point of a nanoplot: sparklines scaled per cell say
///! nothing. It is computed from the column being formatted rather than taken
///! as an argument, so a directive cannot be handed one column's readings and
///! aimed at another.

#import "../utils/errors.typ": check, check-domain, check-type, fail, fail-type
#import "number.typ": reading-of

// One entry for each element, so that a reading keeps its position, and none
// for a gap.
#let series-of(value) = {
  if type(value) != array { return () }
  value.map(reading-of)
}

#let values-of(value) = series-of(value).filter(entry => entry != none)

// A renderer's readings of one cell value. The renderer may be written in a
// document, so what it returns is checked before the core counts or spans it.
#let _readings-of(readings, value) = {
  let numbers = readings(value)
  check(
    type(numbers) == array and numbers.all(entry => type(entry) in (int, float, decimal)),
    "format-nanoplot",
    "readings must return an array of numbers",
    value: numbers,
    hint: "Return () for a value the renderer cannot read.",
  )
  // A renderer written in a document can return NaN, which is a gap here too.
  let numbers = numbers.filter(entry => not float(entry).is-nan())
  check(
    numbers.all(entry => not float(entry).is-infinite()),
    "format-nanoplot",
    "readings must be finite",
    value: numbers,
    hint: "Replace the infinite reading, or write none to leave a gap.",
  )
  numbers
}

// The domain across every row of the column, so each cell draws on the same
// scale. An explicit domain overrides it.
#let shared-domain(values, readings, given: auto) = {
  if given != auto { return given }
  let numbers = values.map(value => _readings-of(readings, value)).flatten()
  if numbers.len() == 0 { return none }
  (calc.min(..numbers), calc.max(..numbers))
}

// Every parameter of `text` but `fill`, read from the table, so that a style on a
// cell gives a plot its colour only.
#let table-text() = (
  font: text.font,
  fallback: text.fallback,
  style: text.style,
  weight: text.weight,
  stretch: text.stretch,
  size: 1em.to-absolute(),
  stroke: text.stroke,
  tracking: text.tracking,
  spacing: text.spacing,
  cjk-latin-spacing: text.cjk-latin-spacing,
  baseline: text.baseline,
  overhang: text.overhang,
  top-edge: text.top-edge,
  bottom-edge: text.bottom-edge,
  lang: text.lang,
  region: text.region,
  script: text.script,
  dir: text.dir,
  hyphenate: text.hyphenate,
  costs: text.costs,
  kerning: text.kerning,
  alternates: text.alternates,
  stylistic-set: text.stylistic-set,
  ligatures: text.ligatures,
  discretionary-ligatures: text.discretionary-ligatures,
  historical-ligatures: text.historical-ligatures,
  number-type: text.number-type,
  number-width: text.number-width,
  slashed-zero: text.slashed-zero,
  fractions: text.fractions,
  features: text.features,
)

// The OpenType features that are on until something turns them off and that no
// parameter of `text` sets.
#let _DEFAULT-FEATURES = ("abvm", "blwm", "calt", "ccmp", "curs", "dist", "locl", "mark", "mkmk", "rclt", "rlig", "rvrn")

// What the parameters of `text` give a feature that `features` does not name.
#let _feature-value(tag, table) = {
  if tag.match(regex("^ss\d\d$")) != none {
    return int(int(tag.slice(2)) in (table.stylistic-set,).flatten())
  }
  if tag == "salt" { return int(table.alternates) }
  let on = (
    kern: table.kerning,
    liga: table.ligatures,
    clig: table.ligatures,
    dlig: table.discretionary-ligatures,
    hlig: table.historical-ligatures,
    lnum: table.number-type == "lining",
    onum: table.number-type == "old-style",
    pnum: table.number-width == "proportional",
    tnum: table.number-width == "tabular",
    zero: table.slashed-zero,
    frac: table.fractions,
  )
  int(on.at(tag, default: tag in _DEFAULT-FEATURES))
}

// `body` in the text of the table. Typst merges `features` down the style chain
// and cannot clear it, so each feature that reaches this point and that the table
// does not name is set back by name.
#let in-table-text(table, body) = {
  if table == (:) { return body }
  context {
    let features = (:)
    for tag in text.features.keys() {
      features.insert(tag, _feature-value(tag, table))
    }
    text(..table + (features: features + table.features), body)
  }
}

// Whether the cell of this value draws a plot rather than staying empty.
#let draws-plot(options, value) = _readings-of(options.plot.readings, value).len() > 0

// The cell formatter, built once the column's domain is known. `apply-formats`
// is what knows it, since it is what holds the column.
#let nanoplot-cell(options, domain, width, plot-text: (:)) = value => {
  if not draws-plot(options, value) { return [] }
  in-table-text(plot-text, box(
    width: width,
    height: options.height,
    baseline: options.baseline,
    (options.plot.draw)(value, domain: domain, width: width, height: options.height),
  ))
}

#let format-nanoplot(
  columns,
  rows: auto,
  plot: none,
  width: 4em,
  height: 0.8em,
  baseline: 15%,
  domain: auto,
) = {
  let is-renderer = (
    type(plot) == dictionary
      and plot.at("kind", default: none) == "nanoplot-renderer"
      and ("draw", "readings", "axis").all(key => key in plot)
  )
  if not is-renderer {
    fail-type(
      "format-nanoplot",
      "plot",
      plot,
      "a nanoplot renderer",
      hint: "Call the renderer, as in nanoplot-line(), or pass a dictionary with kind: \"nanoplot-renderer\".",
    )
  }
  // The keys are there, but a dictionary merged over a renderer can replace
  // any of them with something that cannot be called.
  for name in ("draw", "readings") {
    if type(plot.at(name)) != function {
      fail-type(
        "format-nanoplot",
        name,
        plot.at(name),
        "a function",
        hint: "Give a function of the cell value, or call the renderer as it ships.",
      )
    }
  }
  if plot.axis != none and type(plot.axis) != function {
    fail-type(
      "format-nanoplot",
      "axis",
      plot.axis,
      "none or a function",
      hint: "Give none for no axis.",
    )
  }
  let ink-end = plot.at("ink-end", default: none)
  check-type(
    "format-nanoplot",
    "ink-end",
    ink-end,
    (std.function, none),
    "a function",
    hint: "Leave the key out for a mark at the edge of the plot.",
  )
  check-domain("format-nanoplot", domain)
  // A fractional width would have to be resolved inside the cell with layout(),
  // which forbids page breaking there; em and pt need no such thing.
  for (name, size) in (("width", width), ("height", height)) {
    check(
      type(size) != fraction,
      "format-nanoplot",
      name + " cannot be a fraction",
      value: size,
      hint: "Give it in em or pt: resolving a fraction inside a cell forbids page breaking there.",
    )
  }
  // The column is sized from the plot width, so it is a fixed length: a
  // percentage has no column width to be a share of until the column has one.
  if type(width) != length {
    fail-type("format-nanoplot", "width", width, "a length", hint: "Give it in em or pt.")
  }
  check-type(
    "format-nanoplot",
    "height",
    height,
    (length, ratio, relative, auto),
    "a length or a ratio",
    hint: "Give it in em or pt.",
  )
  check-type(
    "format-nanoplot",
    "baseline",
    baseline,
    (length, ratio, relative, alignment, dictionary, auto),
    "a length, a ratio, an alignment, a dictionary or auto",
    hint: "Give a length or a ratio, such as 15%.",
  )

  (
    kind: "format",
    columns: columns,
    rows: rows,
    scope: "format-nanoplot",
    nanoplot: (plot: plot, width: width, height: height, baseline: baseline, domain: domain),
    // A plot is drawn from the column's values, not from the row around them.
    cell: false,
    // Every other format directive carries a formatter, and the paths that
    // aggregate a column reach for it. A column of readings has nothing to
    // aggregate, so this says so rather than returning a plot of a total.
    function: value => fail(
      "format-nanoplot",
      "a column of nanoplots cannot be summarised",
      value: value,
      hint: "Name the other columns in summary-rows: aggregating series of readings has no meaning.",
    ),
  )
}
