///! Secondary axes for continuous x and y scales.
///!
///! A secondary axis draws an extra set of ticks on the opposite side of the
///! panel, optionally derived from the primary axis through a transformation
///! function. Pass the result of `dup-axis` or `sec-axis` to the `secondary:`
///! parameter of `scale-continuous`.
///!
///! A panel has no opposite edge to draw on under `coord-radial`, so a
///! secondary axis degrades to a no-op there.

#import "../utils/errors.typ": check, fail-type

/// Duplicate the primary axis on the opposite side of the panel.
///
/// Draws the same ticks as the primary axis but on the top edge for x or the right edge for y, optionally with a different title. Degrades to a no-op under `coord-radial`, which has no opposite edge to draw on.
///
/// - name: Title shown above or beside the secondary axis, or `none`.
/// - breaks: Array of break values in primary units, a function of the trained values returning them (the `breaks-*` helpers return such a function), or `auto` to mirror the primary axis.
/// - labels: Array of labels aligned with `breaks`, a function of the break value, or `auto` to format each break.
///
/// Returns: Secondary axis dictionary consumed by `scale-continuous`.
///
/// See also: `sec-axis`, `scale-continuous`.
///
/// Mirror the x axis on top with a different title.
///
/// ```typst
/// #let d = range(0, 11).map(i => (x: i, y: i * i))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt),),
///   scales: scales(
///     x: scale-continuous(name: "x", secondary: dup-axis(name: "x'")),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// Mirror the y axis on the right with custom break positions.
///
/// ```typst
/// #let d = range(0, 11).map(i => (x: i, y: i * i))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt),),
///   scales: scales(
///     y: scale-continuous(
///       name: "y",
///       secondary: dup-axis(breaks: (0, 25, 50, 75, 100)),
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let dup-axis(name: none, breaks: auto, labels: auto) = (
  kind: "secondary-axis",
  transform: "identity",
  name: name,
  breaks: breaks,
  labels: labels,
)

/// Secondary axis derived from the primary through a transformation.
///
/// `transform` is a function mapping a primary-axis value to its secondary-axis value. Use `"identity"` to mirror the primary axis exactly, or pass any callable, e.g., `x => x * 9 / 5 + 32` for Celsius to Fahrenheit. Degrades to a no-op under `coord-radial`, which has no opposite edge to draw on.
///
/// - transform: Function or `"identity"` mapping primary values to secondary values.
/// - name: Title shown above or beside the secondary axis, or `none`.
/// - breaks: Array of break values in primary units, a function of the trained values returning them (the `breaks-*` helpers return such a function), or `auto` to mirror the primary axis.
/// - labels: Array of labels aligned with `breaks`, a function of the transformed break value, or `auto` to format each break.
///
/// Returns: Secondary axis dictionary consumed by `scale-continuous`.
///
/// See also: `dup-axis`, `scale-continuous`.
///
/// Celsius primary axis with a Fahrenheit secondary derived through a callable.
///
/// ```typst
/// #let d = range(0, 11).map(i => (c: i * 5, mpg: i))
/// #plot(
///   data: d,
///   mapping: aes(x: "c", y: "mpg"),
///   layers: (geom-point(size: 2pt),),
///   scales: scales(
///     x: scale-continuous(
///       name: "Celsius",
///       secondary: sec-axis(transform: x => x * 9 / 5 + 32, name: "Fahrenheit"),
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// A y secondary axis converting metres to feet, useful for dual-unit displays.
///
/// ```typst
/// #let d = range(0, 11).map(i => (x: i, m: i * 3))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "m"),
///   layers: (geom-line(stroke: 1pt),),
///   scales: scales(
///     y: scale-continuous(
///       name: "Metres",
///       secondary: sec-axis(transform: m => m * 3.281, name: "Feet"),
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let sec-axis(
  transform: "identity",
  name: none,
  breaks: auto,
  labels: auto,
) = {
  if transform != "identity" and type(transform) != function {
    fail-type(
      "sec-axis",
      "transform",
      transform,
      "a function or \"identity\"",
      hint: "Write `transform: x => x * 2`.",
    )
  }
  (
    kind: "secondary-axis",
    transform: transform,
    name: name,
    breaks: breaks,
    labels: labels,
  )
}

/// Line up a secondary axis with the primary through a straight line.
///
/// Returns the function that sends `primary.at(0)` to `secondary.at(0)` and `primary.at(1)` to `secondary.at(1)`, with every value in between placed in proportion. Pass it as `transform:` of `sec-axis` when the two axes measure the same thing in different units and you know one pair of values on each. The counterpart of `ggplot2::help_secondary()`.
///
/// - primary: Array of two different primary-axis values.
/// - secondary: Array of the two secondary-axis values that match them.
///
/// Returns: A function `value => value` for the `transform:` of `sec-axis`.
///
/// See also: `sec-axis`.
///
/// A secondary axis in percent of the largest value, 0 to 50 on the primary matching 0 to 100.
///
/// ```typst
/// #let d = range(0, 6).map(i => (x: i, y: i * 10))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 2pt),),
///   scales: scales(
///     y: scale-continuous(
///       secondary: sec-axis(
///         transform: help-secondary((0, 50), (0, 100)),
///         name: "Percent",
///       ),
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let help-secondary(primary, secondary) = {
  for (name, pair) in (primary: primary, secondary: secondary) {
    if type(pair) != array or pair.len() != 2 or pair.any(v => type(v) not in (int, float)) {
      fail-type("help-secondary", name, pair, "an array of two numbers")
    }
  }
  check(
    primary.at(0) != primary.at(1),
    "help-secondary",
    "primary needs two different values; got " + repr(primary),
  )
  let (p0, p1) = primary
  let (s0, s1) = secondary
  let slope = (s1 - s0) / (p1 - p0)
  value => s0 + (value - p0) * slope
}

// Map a primary value through the secondary's transformation.
#let apply-transform(sec, value) = {
  let t = sec.transform
  if t == "identity" or t == none { return value }
  t(value)
}
