// Geometry and drawing primitives.
// A picture is a list of parts (pts, f, s, w, closed); render-parts() draws them.
#import "@preview/cetz:0.5.3": draw

#let navy = rgb("#23405c")

// ───────── Geometry ─────────
#let vec-add(a, b) = (a.at(0) + b.at(0), a.at(1) + b.at(1))
#let vec-scale(a, k) = (a.at(0) * k, a.at(1) * k)
#let vec-rotate(p, w) = (p.at(0)*calc.cos(w) - p.at(1)*calc.sin(w), p.at(0)*calc.sin(w) + p.at(1)*calc.cos(w))
#let catmull-rom(a, b, c, d, t) = 0.5*(2*b + (c - a)*t + (2*a - 5*b + 4*c - d)*t*t + (3*b - a - 3*c + d)*t*t*t)
/// Smooth Catmull-Rom curve through points (tuples of any length).
#let smooth(pts, closed: false, n: 8) = {
  let m = pts.len()
  let p(i) = if closed { pts.at(calc.rem(i + m, m)) } else { pts.at(calc.max(0, calc.min(m - 1, i))) }
  let out = ()
  for i in range(if closed { m } else { m - 1 }) {
    for k in range(n) { out.push(range(pts.at(0).len()).map(j => catmull-rom(p(i - 1).at(j), p(i).at(j), p(i + 1).at(j), p(i + 2).at(j), k/n))) }
  }
  if not closed { out.push(pts.last()) }
  out
}
#let ellipse-pts(x, y, rx, ry, a0: 0deg, a1: 360deg, n: 36, w: 0deg) = range(n + 1).map(i => {
  let a = a0 + (a1 - a0)*i/n
  vec-add((x, y), vec-rotate((rx*calc.cos(a), ry*calc.sin(a)), w)) })
// ───────── Parts: (pts, f: fill, s: stroke, w: width, closed) ─────────
#let fill-part(pts, f, s: none, w: 0.05) = ((pts: pts, f: f, s: s, w: w, closed: true),)
#let line-part(pts, s, w: 0.05) = ((pts: pts, f: none, s: s, w: w, closed: false),)
/// Several shapes sharing one outer outline.
#let merged(shapes, outline, w) = {
  if w > 0 { for (p, _) in shapes { fill-part(p, outline, s: outline, w: 2*w) } }
  for (p, f) in shapes { fill-part(p, f) }
}
#let place-parts(t, x: 0, y: 0, q: 1, w: 0deg, flip: false) = t.map(e => {
  e.pts = e.pts.map(p => { let p = vec-rotate((if flip { -p.at(0) } else { p.at(0) }, p.at(1)), w); (x + q*p.at(0), y + q*p.at(1)) }); e.w = e.w*q; e })
#let render-parts(parts, x: 0, y: 0, q: 1) = draw.get-ctx(ctx => {
  let m = ctx.transform
  let e = ctx.length * calc.sqrt(calc.pow(m.at(0).at(0), 2) + calc.pow(m.at(1).at(0), 2))
  for t in place-parts(parts, x: x, y: y, q: q) {
    let st = if t.s == none { none } else { (paint: t.s, thickness: t.w*e, cap: "round", join: "round") }
    draw.line(..t.pts, close: t.closed, fill: t.f, stroke: st)
  }
})
