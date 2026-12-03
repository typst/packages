// paths.typ - Shared path helpers

/// A copy of `stroke` with round joins and caps, so a sharp turn in a thick
/// line closes in an arc instead of a mitre spike that pokes past the data point.
///
/// - stroke (stroke, length, color): Stroke to round
/// -> stroke
#let round-stroke(stroke) = {
  let s = std.stroke(stroke)
  std.stroke(paint: s.paint, thickness: s.thickness, dash: s.dash, cap: "round", join: "round")
}

/// Draws a connected polyline through `points` as a single stroked curve.
///
/// Emitting one curve instead of one `line()` per segment keeps the corners
/// joined (independent segments meet with butt caps, leaving notches on thick
/// strokes) and keeps dash patterns continuous across the whole series.
///
/// - points (array): Array of `(x, y)` length tuples
/// - stroke (stroke): Stroke applied to the path
/// -> content
#let draw-polyline(points, stroke) = {
  if points.len() < 2 {
    return
  }
  place(
    left + top,
    curve(
      stroke: round-stroke(stroke),
      fill: none,
      curve.move(points.first()),
      ..points.slice(1).map(p => curve.line(p)),
    )
  )
}

/// Places a circle of radius `r` centred on (`x`, `y`).
///
/// - x (length): Centre x
/// - y (length): Centre y
/// - r (length): Radius
/// - fill (none, color, gradient): Fill of the circle
/// - stroke (none, length, color, stroke): Outline of the circle
/// -> content
#let place-dot(x, y, r, fill: none, stroke: none) = place(left + top, dx: x - r, dy: y - r,
  circle(radius: r, fill: fill, stroke: stroke))

/// Room a marker needs at each end of an axis: half of the point `size` when the
/// points are shown and half of the `line-width` otherwise, plus 1pt.
///
/// - show-points (bool): Whether the points are drawn
/// - size (length): Point diameter
/// - line-width (length): Line thickness
/// -> length
#let marker-inset(show-points, size, line-width) = (if show-points { size } else { line-width }) / 2 + 1pt
