///! Data-driven colour across a column.

#import "../data.typ": column
#import "../format/apply.typ": matches-row
#import "../format/number.typ": reading-of
#import "../utils/colour.typ": fraction-of, palette-scale, readable-on, resolve-colour
#import "../utils/errors.typ": check, check-type, column-name, fail

// `palette` is a positional argument for the same reason `columns` is on the
// format family: a positional parameter cannot carry a default.
#let data-colour(
  palette,
  columns: auto,
  rows: auto,
  domain: auto,
  target: "fill",
  missing: none,
  reverse: false,
) = {
  check-type("data-colour", "reverse", reverse, bool, "true or false")
  let listed = type(palette) == array
  let items = if listed { palette } else { (palette,) }
  // A gradient or a tiling paints text. A fill cannot take one, since the text
  // colour is read off the fill. An unknown target is reported with the table.
  let paints = if target == "fill" { () } else { (gradient, tiling) }
  // Typst mixes two or more items, so one of them may be a gradient stop, such
  // as (red, 0%), and none may be a paint.
  let item-types = (color, str) + if items.len() == 1 { paints } else { (array,) }
  for item in items {
    check-type(
      "data-colour",
      if listed { "each palette item" } else { "palette" },
      item,
      item-types,
      if listed { "a colour or a hex string" } else { "a colour, a hex string or an array of them" },
      hint: "Write red, \"#08519c\" or (white, red).",
    )
  }
  check-type(
    "data-colour",
    "missing",
    missing,
    (color, str, none) + paints,
    "a colour, a hex string or none",
    hint: "Write gray or \"#cccccc\".",
  )
  // A stop is a colour and its offset, such as (red, 30%). These are the rules
  // of `gradient.linear`, checked here so that Typst does not report them.
  let HINT = "Write (white, red), or give every stop an offset from 0% to 100%: ((white, 0%), (red, 30%), (blue, 100%))."
  let paired = items.filter(item => type(item) == array)
  check(
    paired.len() in (0, items.len()),
    "data-colour",
    "the palette mixes colours and stops with an offset",
    value: palette,
    hint: HINT,
  )
  for item in paired {
    check(
      item.len() == 2 and type(item.first()) in (color, str) and type(item.last()) == ratio,
      "data-colour",
      "a palette stop must be a colour and its offset",
      value: item,
      hint: HINT,
    )
  }
  if paired.len() > 0 {
    let offsets = paired.map(item => item.last())
    check(
      offsets.first() == 0% and offsets.last() == 100% and offsets == offsets.sorted(),
      "data-colour",
      "the palette offsets must run from 0% to 100% in order",
      value: offsets,
      hint: HINT,
    )
  }
  let resolve(colour) = resolve-colour(colour, "data-colour", "palette")
  let stops = items.map(item => if type(item) == array {
    (resolve(item.first()), item.last())
  } else {
    resolve(item)
  })
  check(
    stops.len() > 0,
    "data-colour",
    "the palette is empty",
    hint: "Give at least one colour, or two for a gradient.",
  )
  (
  kind: "colour",
  palette: stops,
  columns: columns,
  rows: rows,
  domain: domain,
  target: target,
  missing: resolve-colour(missing, "data-colour", "missing"),
  reverse: reverse,
  )
}

// The domain spans every matching row in the column, not each group separately:
// per-group scaling is one data-colour per group with a rows predicate, which
// keeps one rule rather than adding an option.
#let _domain(directive, rows, name) = {
  if directive.domain != auto { return directive.domain.map(float) }
  let matched = rows.filter(row => matches-row(directive.rows, row))
  let numbers = column(matched, name).map(reading-of)
  // A span that ends at infinity places no value on the palette.
  let infinite = numbers.position(number => number != none and number.is-infinite())
  if infinite != none {
    fail(
      "data-colour",
      "column " + column-name(name) + " holds an infinite value in row " + str(matched.at(infinite)._index),
      hint: "Give a domain, such as domain: (0, 100), which clamps an infinite value.",
    )
  }
  let values = numbers.filter(number => number != none)
  if values.len() == 0 { return none }
  (calc.min(..values), calc.max(..values))
}

// Styles for one column, keyed by row position, so the caller merges them into
// the style index like any other source of cell styling.
#let colour-styles(directive, rows, name) = {
  // A column the scale can place nothing in has no domain, and every matching
  // row in it is a gap: `_domain` reads the same rows this loop does, so a
  // column with a domain of none holds no number for the loop to place. The
  // missing colour still applies, which is why there is no early return here.
  let domain = _domain(directive, rows, name)

  let scale = palette-scale(directive.palette)

  let styles = (:)
  for row in rows {
    if not matches-row(directive.rows, row) { continue }
    let value = row.at(name, default: none)
    let number = reading-of(value)
    if number == none {
      if directive.missing != none {
        styles.insert(
          str(row._index),
          if directive.target == "fill" {
            (fill: directive.missing, text: (fill: readable-on(directive.missing)))
          } else {
            (text: (fill: directive.missing))
          },
        )
      }
      continue
    }

    let fraction = fraction-of(number, domain.first(), domain.last())
    if directive.reverse { fraction = 1.0 - fraction }
    let colour = scale(fraction)

    styles.insert(
      str(row._index),
      if directive.target == "fill" {
        // Text contrast is chosen rather than left to chance: a dark fill under
        // black text is unreadable, and nothing else would notice.
        (fill: colour, text: (fill: readable-on(colour)))
      } else {
        (text: (fill: colour))
      },
    )
  }
  styles
}
