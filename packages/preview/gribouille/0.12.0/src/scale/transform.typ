///! Axis transforms built from a pair of functions.
///!
///! Pass the result to `transform:` of \@scale-continuous, or to `x:` or `y:`
///! of \@coord-transform, in place of a transform name.

#import "../utils/errors.typ": (
  assert-number, check, fail, fail-enum, fail-range, fail-type,
)
#import "../utils/pretty.typ": pretty-symlog, symlog
#import "../utils/types.typ": check-number

// The names `transform:` accepts. `transform-fwd` and `transform-inv`
// (train.typ) implement the first four, `resolve-transform` the rest.
#let _TRANSFORMS = (
  "identity",
  "reverse",
  "log10",
  "sqrt",
  "asinh",
  "pseudo-log",
)

// `breaks` maps the visible `(lo, hi)` to break positions, or to `none` for the
// linear ones. `custom` marks functions that a user wrote, whose results need a
// check.
#let _transform(forward, inverse, breaks: none, custom: false) = (
  kind: "transform",
  forward: forward,
  inverse: inverse,
  breaks: breaks,
  custom: custom,
)

#let is-transform(value) = (
  type(value) == dictionary and value.at("kind", default: none) == "transform"
)

#let is-custom(value) = is-transform(value) and value.custom

/// Axis transform from a pair of functions.
///
/// `forward` maps a data value to its place on the axis, and `inverse` maps it back. `forward` must increase over the data, and `inverse` must undo it. A plot checks both on its own values, and fails on the first value that breaks a rule.
///
/// The axis extends a little past the data, so `inverse` must also accept values just outside the range that `forward` returns.
///
/// Automatic breaks are evenly spaced in data units. If they crowd together, set `breaks:` on the scale.
///
/// - forward: Function from a data value to a transformed number. It must be increasing.
/// - inverse: Function from a transformed number back to the data value.
///
/// Returns: Transform for `transform:` of `scale-continuous`, or `x:` and `y:` of `coord-transform`.
///
/// See also: `transform-pseudo-log`, `scale-continuous`, `coord-transform`.
///
/// A cube-root axis, which spreads values around zero on both sides.
///
/// ```typst
/// #let cube-root = transform-custom(
///   forward: x => if x < 0 { -calc.root(-x, 3) } else { calc.root(x, 3) },
///   inverse: x => calc.pow(x, 3),
/// )
/// #plot(
///   data: (-5, -3, -1, 0, 1, 3, 5).map(i => (x: i * i * i, y: i)),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-point(size: 3pt),),
///   scales: scales(x: scale-continuous(
///     transform: cube-root,
///     breaks: (-125, -27, -1, 0, 1, 27, 125),
///   )),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let transform-custom(forward: none, inverse: none) = {
  for (name, value) in (forward: forward, inverse: inverse) {
    if type(value) != function {
      fail-type("transform-custom", name, value, "a function")
    }
  }
  _transform(forward, inverse, custom: true)
}

/// Pseudo-log axis transform, for data that spans decades on both sides of zero.
///
/// It is close to linear around zero and close to a logarithm far from it, so it accepts zero and negative values, which a log axis rejects. It is often called a symmetric log, or symlog. `transform: "pseudo-log"` is the short form for the default arguments.
///
/// The formula is `asinh(x / (2 * sigma)) / ln(base)`, as in `scales::transform_pseudo_log()`.
///
/// - sigma: Size of the near-linear part around zero, in data units; must be positive.
/// - base: Base of the logarithm, and of the powers that get a tick; must be above 1.
///
/// Returns: Transform for `transform:` of `scale-continuous`, or `x:` and `y:` of `coord-transform`.
///
/// See also: `transform-custom`, `scale-continuous`, `scale-log10`.
///
/// Gains and losses over several decades on one axis.
///
/// ```typst
/// #plot(
///   data: (
///     (x: "A", y: -40000), (x: "B", y: -600), (x: "C", y: -8),
///     (x: "D", y: 15), (x: "E", y: 2000), (x: "F", y: 90000),
///   ),
///   mapping: aes(x: "x", y: "y"),
///   layers: (geom-col(),),
///   scales: scales(y: scale-continuous(transform: transform-pseudo-log(sigma: 2))),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let transform-pseudo-log(sigma: 1, base: 10) = {
  let scope = "transform-pseudo-log"
  assert-number(scope, "sigma", sigma, positive: true)
  check-number(scope, "base", base)
  if base <= 1 { fail-range(scope, "base", base, 1, float.inf) }
  _transform(
    symlog.with(sigma: sigma, base: base),
    x => 2 * sigma * calc.sinh(x * calc.ln(base)),
    breaks: pretty-symlog.with(sigma: sigma, base: base),
  )
}

#let _asinh = _transform(
  calc.asinh,
  calc.sinh,
  breaks: pretty-symlog.with(sigma: 0.5),
)

// The transform behind a checked `transform:` value: a transform dictionary for
// the names defined by a pair of functions, else the value itself.
#let resolve-transform(value) = {
  if value == "asinh" { return _asinh }
  if value == "pseudo-log" { return transform-pseudo-log() }
  value
}

#let check-transform(scope, name, value) = {
  if is-transform(value) or value in _TRANSFORMS { return }
  fail-enum(
    scope,
    name,
    value,
    _TRANSFORMS,
    hint: "For any other transform, pass `transform-custom(forward:, inverse:)`.",
  )
}

// Whether `transform` warps the rows before the statistics run. `identity` and
// `reverse` act at mapping time only.
#let is-pre-stat(transform) = transform not in ("identity", "reverse")

#let _is-finite(value) = (
  type(value) == int
    or (
      type(value) == float
        and not float.is-nan(value)
        and not float.is-infinite(value)
    )
)

// Fail when a custom transform cannot carry `v`, the parsed form of the user
// value `raw`, to the axis and back.
#let _check-round-trip(scope, name, raw, v, transform) = {
  let there = (transform.forward)(v)
  if not _is-finite(there) {
    fail(
      scope,
      name
        + " must give a finite number through `forward` of the custom transform; got "
        + repr(raw)
        + ", which gave "
        + repr(there),
    )
  }
  let back = (transform.inverse)(there)
  let tol = 1e-6 * calc.max(calc.abs(v), 1e-6)
  if not _is-finite(back) or calc.abs(back - v) > tol {
    fail(
      scope,
      name
        + " must survive `forward` then `inverse` of the custom transform; got "
        + repr(raw)
        + ", which came back as "
        + repr(back),
    )
  }
}

// Fail when `v`, the parsed form of the user value `raw`, lies outside the
// domain of `transform`. The message prints `raw`, as the user wrote it.
#let check-transform-domain(scope, name, raw, v, transform) = {
  if transform == "log10" and v <= 0 {
    fail-type(scope, name, raw, "positive on a log10 scale")
  }
  if transform == "sqrt" and v < 0 {
    fail-type(scope, name, raw, "non-negative on a sqrt scale")
  }
  if type(transform) == dictionary and transform.custom {
    _check-round-trip(scope, name, raw, v, transform)
  }
}

// Fail when a custom transform decreases anywhere over `values`. A constant
// stretch already fails the round trip.
#let check-increasing(scope, name, values, transform) = {
  let mapped = values.sorted().map(transform.forward)
  check(
    mapped == mapped.sorted(),
    scope,
    "the custom transform on " + name + " must be increasing",
    hint: "To flip an axis, use `transform: \"reverse\"`.",
  )
}
