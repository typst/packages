// Frames drawn with Typst's `curve`: they scale to any size.
//
// A frame line follows a rectangle whose corners are shaped: "square",
// "concave" (a quarter circle centered on the corner), "chamfer" (a straight
// cut) or "step" (two steps bitten into the corner). Lines drawn at an
// offset inside the same rectangle stay parallel (concave corners are
// concentric), so a double frame never crosses itself.

/// The shape of each corner, from one shape (str) or a dictionary with
/// `top-left`, `top-right`, `bottom-right`, `bottom-left` (missing: "square").
#let corner-shapes(shape) = {
  let names = ("top-left", "top-right", "bottom-right", "bottom-left")
  if type(shape) == str { names.map(_ => shape) } else { names.map(n => shape.at(n, default: "square")) }
}

// The points of one corner, in the corner's own coordinates (a, b): `a`
// along the edge the path leaves by, `b` along the edge it arrives by (both
// pointing into the rectangle). The path arrives at (o, ..) and leaves at
// (.., o). `r` is the corner's size, `o` the line's offset.
#let corner-segments(shape, r, o) = {
  if shape == "square" or r <= 0pt {
    (("line", (o, o)),)
  } else if shape == "chamfer" {
    let c = r + o * (calc.sqrt(2) - 1)
    (("line", (o, c)), ("line", (c, o)))
  } else if shape == "step" {
    let h = r / 2
    (("line", (o, r + o)), ("line", (h + o, r + o)), ("line", (h + o, h + o)), ("line", (r + o, h + o)), ("line", (r + o, o)))
  } else if shape == "concave" {
    // a circle of radius r + o around the corner, between the two offset edges
    let big = r + o
    let s = calc.sqrt(calc.pow(big / 1pt, 2) - calc.pow(o / 1pt, 2)) * 1pt
    let theta = 90deg - 2 * calc.asin(o / big)
    let l = 4 / 3 * calc.tan(theta / 4) * big
    // tangents: perpendicular to the radius, towards the leaving edge
    let c1 = (o + l * (s / big), s - l * (o / big))
    let c2 = (s - l * (o / big), o + l * (s / big))
    (("line", (o, s)), ("cubic", c1, c2, (s, o)))
  } else {
    panic("frame corner: unknown shape " + repr(shape) + "; use \"square\", \"concave\", \"chamfer\" or \"step\"")
  }
}

/// A frame line around the rectangle (x0, y0)-(x1, y1), `o` inside it, with
/// corners of size `r` (capped at half the shorter side) shaped by `shape`.
/// The other arguments go to `curve` (`stroke`, `fill`).
#let frame-curve(x0, y0, x1, y1, shape: "square", r: 0pt, o: 0pt, ..args) = {
  let w = x1 - x0
  let h = y1 - y0
  let r = calc.max(0pt, calc.min(r, calc.min(w, h) / 2 - o - 0.5pt))
  // each corner: its point, the direction the path leaves by (a), and the
  // direction it arrives by, reversed (b), so the path goes clockwise
  let corners = (
    ((x0, y0), (1, 0), (0, 1)),
    ((x1, y0), (0, 1), (-1, 0)),
    ((x1, y1), (-1, 0), (0, -1)),
    ((x0, y1), (0, -1), (1, 0)),
  )
  let shapes = corner-shapes(shape)
  let parts = ()
  for (i, ((px, py), (ux, uy), (vx, vy))) in corners.enumerate() {
    let at((a, b)) = (px + a * ux + b * vx, py + a * uy + b * vy)
    for seg in corner-segments(shapes.at(i), r, o) {
      if seg.first() == "line" {
        parts.push(if parts.len() == 0 { curve.move(at(seg.at(1))) } else { curve.line(at(seg.at(1))) })
      } else {
        parts.push(curve.cubic(at(seg.at(1)), at(seg.at(2)), at(seg.at(3))))
      }
    }
  }
  curve(..args, ..parts, curve.close(mode: "straight"))
}

#let thickness(s) = if s == none { 0pt } else {
  let t = std.stroke(s).thickness
  if t == auto { 1pt } else { t }
}

/// A box of `width` x `height` with a double frame: `stroke` on its edge,
/// `inner` (or none) `gap` inside it, both with `shape` corners of size
/// `notch`, filled with `fill`.
#let notched-frame(width, height, notch: 6pt, shape: "concave", stroke: 1pt, inner: none, gap: 2pt, fill: none) = {
  let o = thickness(stroke) / 2
  place(top + left, frame-curve(0pt, 0pt, width, height, shape: shape, r: notch, o: o, stroke: stroke, fill: fill))
  if inner != none {
    let oi = thickness(stroke) + gap + thickness(inner) / 2
    place(top + left, frame-curve(0pt, 0pt, width, height, shape: shape, r: notch, o: oi, stroke: inner))
  }
}
