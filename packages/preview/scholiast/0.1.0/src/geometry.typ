#import "@preview/marginalia:0.3.1"
#import "config.typ": config

/// Resolve a side specification to a concrete side on the current page.
///
/// Requires context.
/// -> str
#let resolve-side(
  /// -> auto | str
  side,
) = {
  if side in ("left", "right", "near") { return side }
  assert(
    side == auto or side in ("outer", "inner"),
    message: "side must be auto, \"outer\", \"inner\", \"left\", \"right\" or \"near\".",
  )
  let flip = config.get().book and calc.even(here().page())
  if side == auto or side == "outer" {
    if flip { "left" } else { "right" }
  } else {
    if flip { "right" } else { "left" }
  }
}

/// Lay a note body out wider than its margin column.
///
/// The body is boxed at the target width and then displaced horizontally with
/// `move`, which preserves layout size. Marginalia therefore still measures the
/// body's natural height and its collision avoidance is unaffected; only the
/// horizontal overflow is unmanaged.
///
/// Requires context.
/// -> content
#let widen(
  /// -> content
  body,
  /// A length, or a ratio of the margin column width.
  /// -> length | ratio
  width,
  /// Direction in which the surplus width grows: ```typc "outward"``` towards
  /// the page edge, ```typc "inward"``` towards the text block, or
  /// ```typc "both"```.
  /// -> str
  extend,
  /// A side already resolved by @resolve-side.
  /// -> str
  side,
) = {
  assert(
    extend in ("outward", "inward", "both"),
    message: "extend must be \"outward\", \"inward\" or \"both\".",
  )
  let margin = if side == "left" { marginalia.get-left() } else { marginalia.get-right() }
  let target = if type(width) == ratio { margin.width * width } else { width.to-absolute() }
  let extra = target - margin.width

  if extra <= 0pt { return box(width: target, body) }

  // Boxes grow rightwards, so any growth towards the left needs a displacement.
  let dx = if extend == "both" {
    -extra / 2
  } else if (side == "right") == (extend == "outward") {
    0pt
  } else {
    -extra
  }

  move(dx: dx, box(width: target, body))
}
