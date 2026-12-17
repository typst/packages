// SVG backend: the whole geometry becomes ONE SVG image (fast for thousands of primitives);
// labels stay native Typst content.
//
// To guarantee the same size and label placement as the CeTZ backend, the image and the labels
// are laid out by a tiny CeTZ canvas (1 image + N labels): the image is placed exactly on the
// geometry bounding box computed by the shim (same exact-extrema rule CeTZ uses), and labels go
// through the very same `content` call as in the CeTZ backend. Strokes may overflow the bounding
// box (as in CeTZ), so the SVG has a margin and the image is shifted back by it.
#import "@preview/cetz:0.5.3"
#import "common.typ": draw-labels, gradient-of, draw-marker

#let _n(v) = str(calc.round(v, digits: 3)).replace("\u{2212}", "-")  // Typst prints U+2212 for negatives

// Dash pattern of a style as numbers in pt, or none.
#let _dash-pt(s) = {
  if s.dash == none { return none }
  let arr = if type(s.dash) == str { stroke(dash: s.dash).dash.array } else { s.dash.map(v => v * 1pt) }
  arr.map(v => if v == "dot" { s.width } else { v.pt() })
}

// SVG presentation attributes for one jsdraw style.
#let _attrs(s) = {
  let out = ()
  if s.stroke == none {
    out.push("stroke=\"none\"")
  } else {
    // gradient paints are set on each element (url(#id)), see geometry-svg
    if type(s.stroke) == str {
      let a = rgb(s.stroke).components().at(3) / 100%
      out.push("stroke=\"" + s.stroke.slice(0, 7) + "\"")
      if a < 1 { out.push("stroke-opacity=\"" + _n(a) + "\"") }
    }
    out.push("stroke-width=\"" + _n(s.width) + "\"")
    out.push("stroke-linecap=\"" + s.cap + "\" stroke-linejoin=\"" + s.join + "\" stroke-miterlimit=\"4\"")
    let d = _dash-pt(s)
    if d != none { out.push("stroke-dasharray=\"" + d.map(_n).join(" ") + "\"") }
  }
  if s.fill == none {
    out.push("fill=\"none\"")
  } else {
    if type(s.fill) == str {
      let a = rgb(s.fill).components().at(3) / 100%
      out.push("fill=\"" + s.fill.slice(0, 7) + "\"")
      if a < 1 { out.push("fill-opacity=\"" + _n(a) + "\"") }
    }
    out.push("fill-rule=\"" + (if s.rule == "evenodd" { "evenodd" } else { "nonzero" }) + "\"")
  }
  out.join(" ")
}

// ---------------------------------------------------------------- gradients
// Exact bounding box (world units) of one command: needed for linear gradients, whose angle Typst
// corrects with the aspect ratio of the shape's box (isolines stay perpendicular to the angle).
#let _cubic-ext(p0, p1, p2, p3) = {
  let pts = (p0, p3)
  for k in (0, 1) {
    let a = -p0.at(k) + 3 * p1.at(k) - 3 * p2.at(k) + p3.at(k)
    let b = 2 * (p0.at(k) - 2 * p1.at(k) + p2.at(k))
    let c = p1.at(k) - p0.at(k)
    let ts = if calc.abs(a) < 1e-12 { if calc.abs(b) > 1e-12 { (-c / b,) } else { () } } else {
      let d = b * b - 4 * a * c
      if d < 0 { () } else { ((-b + calc.sqrt(d)) / (2 * a), (-b - calc.sqrt(d)) / (2 * a)) }
    }
    for t in ts {
      if t > 0 and t < 1 {
        let v = 1 - t
        pts.push(range(2).map(j => v * v * v * p0.at(j) + 3 * v * v * t * p1.at(j) + 3 * v * t * t * p2.at(j) + t * t * t * p3.at(j)))
      }
    }
  }
  pts
}
#let _q2c(p0, c, p1) = (p0, range(2).map(j => p0.at(j) + 2 / 3 * (c.at(j) - p0.at(j))),
  range(2).map(j => p1.at(j) + 2 / 3 * (c.at(j) - p1.at(j))), p1)
#let _arc-cubics(cx, cy, r, start, delta) = {
  let n = calc.max(1, calc.min(calc.ceil(calc.abs(delta) / 90), 4))
  let d = delta / n
  let k = 4 / 3 * calc.tan(d * 1deg / 4)
  range(n).map(i => {
    let a0 = (start + d * i) * 1deg
    let a1 = (start + d * (i + 1)) * 1deg
    ((cx + r * calc.cos(a0), cy + r * calc.sin(a0)),
     (cx + r * (calc.cos(a0) - k * calc.sin(a0)), cy + r * (calc.sin(a0) + k * calc.cos(a0))),
     (cx + r * (calc.cos(a1) + k * calc.sin(a1)), cy + r * (calc.sin(a1) - k * calc.cos(a1))),
     (cx + r * calc.cos(a1), cy + r * calc.sin(a1)))
  })
}
#let _cmd-bbox(c, ctrl: false) = {
  let _cubic-ext = if ctrl { (..p) => p.pos() } else { _cubic-ext }
  let k = c.at(0)
  let pts = if k == "L" { c.slice(3).chunks(2) }
    else if k == "R" { ((c.at(2), c.at(3)), (c.at(4), c.at(5))) }
    else if k == "E" { ((c.at(2) - c.at(4), c.at(3) - c.at(5)), (c.at(2) + c.at(4), c.at(3) + c.at(5))) }
    else if k == "A" {
      let (_, _, cx, cy, rr, start, delta, mode) = c
      let out = _arc-cubics(cx, cy, rr, start, delta).map(q => _cubic-ext(..q)).join()
      if mode == "pie" { out.push((cx, cy)) }
      out
    } else if k == "B" {
      let p = c.slice(2).chunks(2)
      if p.len() == 3 { _cubic-ext(.._q2c(..p)) } else { _cubic-ext(..p) }
    } else {
      let out = ()
      for sub in c.at(2) {
        let cur = sub.slice(1, 3)
        out.push(cur)
        let i = 3
        while i < sub.len() {
          let kk = sub.at(i)
          if kk == "L" { cur = sub.slice(i + 1, i + 3); out.push(cur); i += 3 }
          else if kk == "Q" {
            let e = sub.slice(i + 3, i + 5)
            out += _cubic-ext(.._q2c(cur, sub.slice(i + 1, i + 3), e)); cur = e; i += 5
          } else {
            let e = sub.slice(i + 5, i + 7)
            out += _cubic-ext(cur, sub.slice(i + 1, i + 3), sub.slice(i + 3, i + 5), e); cur = e; i += 7
          }
        }
      }
      out
    }
  let xs = pts.map(p => p.at(0))
  let ys = pts.map(p => p.at(1))
  (calc.min(..xs), calc.min(..ys), calc.max(..xs), calc.max(..ys))
}

// <linearGradient>/<radialGradient> equivalent to the Typst gradient of `g` on a shape whose box has
// the given aspect ratio (width / height). Colors are sampled from the Typst gradient itself, so the
// interpolation (Oklab by default in Typst, sRGB in SVG) matches.
#let _grad-def(id, g, box) = {
  let (bx, by, bw, bh) = box
  let aspect = if bh > 1e-9 { bw / bh } else { float.inf }
  let units = "gradientUnits=\"userSpaceOnUse\" gradientTransform=\"matrix(" + (bw, 0, 0, bh, bx, by).map(_n).join(" ") + ")\""
  let tg = gradient-of(g)
  // uniform samples plus the exact stop offsets (keeps sharp transitions in place)
  let n = 64
  let ts = (range(n + 1).map(i => i / n) + g.stops.map(s => s.at(1))).sorted().dedup()
  let stops = ts.map(t => {
    let col = tg.sample(t * 100%)
    let hex = col.to-hex()
    let a = rgb(col).components().at(3) / 100%
    ("<stop offset=\"" + _n(t) + "\" stop-color=\"" + hex.slice(0, 7) + "\""
      + (if a < 1 { " stop-opacity=\"" + _n(a) + "\"" } else { "" }) + "/>")
  }).join()
  if g.type == "linear" {
    let th = -g.angle * 1deg   // Typst angle (clockwise, y down)
    let b = if aspect > 0 and aspect < float.inf { calc.atan2(calc.cos(th) * aspect, calc.sin(th)) } else { th }
    let (cb, sb) = (calc.cos(b), calc.sin(b))
    let len = calc.abs(cb) + calc.abs(sb)
    let (x1, y1) = (if cb < 0 { 1 } else { 0 }, if sb < 0 { 1 } else { 0 })
    ("<linearGradient id=\"" + id + "\" " + units + " x1=\"" + _n(x1) + "\" y1=\"" + _n(y1)
      + "\" x2=\"" + _n(x1 + cb * len) + "\" y2=\"" + _n(y1 + sb * len) + "\">" + stops + "</linearGradient>")
  } else {
    let (cx, cy) = (_n(g.cx), _n(1 - g.cy))
    ("<radialGradient id=\"" + id + "\" " + units + " cx=\"" + cx + "\" cy=\"" + cy
      + "\" r=\"" + _n(g.r) + "\" fx=\"" + cx + "\" fy=\"" + cy + "\">" + stops + "</radialGradient>")
  }
}

/// Build the SVG source of the geometry.
/// Returns (svg: str, margin: float (pt), width: float (pt), height: float (pt)).
#let geometry-svg(fig, u) = {
  let (bx0, by0, bx1, by1) = fig.bbox
  // margin for strokes overflowing the bbox (miter joins can reach 4 × half width)
  let m = 1.0
  for s in fig.styles {
    if s.stroke != none { m = calc.max(m, s.width / 2 * (if s.join == "miter" { 4 } else { 1.5 }) + 1) }
  }
  let X(x) = _n((x - bx0) * u + m)
  let Y(y) = _n((by1 - y) * u + m)
  let P(p) = X(p.at(0)) + "," + Y(p.at(1))
  let W = (bx1 - bx0) * u + 2 * m
  let H = (by1 - by0) * u + 2 * m

  let parts = ("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + _n(W) + "pt\" height=\"" + _n(H)
    + "pt\" viewBox=\"0 0 " + _n(W) + " " + _n(H) + "\">",)
  let attrs = fig.styles.map(_attrs)
  let has-grad = fig.styles.map(s => type(s.fill) == dictionary or type(s.stroke) == dictionary)
  let defs = ()
  let cur-style = none
  for c in fig.cmds {
    let k = c.at(0)
    let si = c.at(1)
    if si != cur-style {
      if cur-style != none { parts.push("</g>") }
      parts.push("<g " + attrs.at(si) + ">")
      cur-style = si
    }
    if k == "L" {
      let tag = if c.at(2) == 1 { "polygon" } else { "polyline" }
      parts.push("<" + tag + " points=\"" + c.slice(3).chunks(2).map(P).join(" ") + "\"/>")
    } else if k == "R" {
      // same vertex order as CeTZ (top-left, bottom-left, bottom-right, top-right), so dashes match
      let (_, _, x0, y0, x1, y1) = c
      parts.push("<path d=\"M" + P((x0, y1)) + "L" + P((x0, y0)) + "L" + P((x1, y0)) + "L" + P((x1, y1)) + "Z\"/>")
    } else if k == "E" {
      // same 4 cubic curves as CeTZ's ellipse drawable (start at the top, counter-clockwise)
      let (_, _, x, y, rx, ry) = c
      let (mx, my) = (0.551784 * rx, 0.551784 * ry)
      let (l, r, t, b) = (x - rx, x + rx, y + ry, y - ry)
      parts.push("<path d=\"M" + P((x, t))
        + "C" + P((x - mx, t)) + " " + P((l, y + my)) + " " + P((l, y))
        + "C" + P((l, y - my)) + " " + P((x - mx, b)) + " " + P((x, b))
        + "C" + P((x + mx, b)) + " " + P((r, y - my)) + " " + P((r, y))
        + "C" + P((r, y + my)) + " " + P((x + mx, t)) + " " + P((x, t)) + "Z\"/>")
    } else if k == "A" {
      // same construction as CeTZ's arc drawable: ≤ 90° cubic pieces from the start angle,
      // "pie" adds a line to the center, "pie"/"chord" close the path
      let (_, _, cx, cy, rr, start, delta, mode) = c
      let n = calc.max(1, calc.min(calc.ceil(calc.abs(delta) / 90), 4))
      let d = delta / n
      let kk = 4 / 3 * calc.tan(d * 1deg / 4)
      let pt(a) = (cx + rr * calc.cos(a * 1deg), cy + rr * calc.sin(a * 1deg))
      let path = "M" + P(pt(start))
      for i in range(n) {
        let a0 = (start + d * i) * 1deg
        let a1 = (start + d * (i + 1)) * 1deg
        path += ("C" + P((cx + rr * (calc.cos(a0) - kk * calc.sin(a0)), cy + rr * (calc.sin(a0) + kk * calc.cos(a0))))
          + " " + P((cx + rr * (calc.cos(a1) + kk * calc.sin(a1)), cy + rr * (calc.sin(a1) - kk * calc.cos(a1))))
          + " " + P((cx + rr * calc.cos(a1), cy + rr * calc.sin(a1))))
      }
      if mode == "pie" and calc.abs(delta) < 360 { path += "L" + P((cx, cy)) }
      if mode != "open" { path += "Z" }
      parts.push("<path d=\"" + path + "\"/>")
    } else if k == "B" {
      let p = c.slice(2).chunks(2)
      let d = if p.len() == 3 { "M" + P(p.at(0)) + "Q" + P(p.at(1)) + " " + P(p.at(2)) }
        else { "M" + P(p.at(0)) + "C" + P(p.at(1)) + " " + P(p.at(2)) + " " + P(p.at(3)) }
      parts.push("<path d=\"" + d + "\"/>")
    } else if k == "P" {
      let d = ""
      for sub in c.at(2) {
        d += "M" + P(sub.slice(1, 3))
        let i = 3
        let n = sub.len()
        while i < n {
          let kk = sub.at(i)
          if kk == "L" { d += "L" + P(sub.slice(i + 1, i + 3)); i += 3 }
          else if kk == "Q" { d += "Q" + P(sub.slice(i + 1, i + 3)) + " " + P(sub.slice(i + 3, i + 5)); i += 5 }
          else { d += "C" + P(sub.slice(i + 1, i + 3)) + " " + P(sub.slice(i + 3, i + 5)) + " " + P(sub.slice(i + 5, i + 7)); i += 7 }
        }
        if sub.at(0) == 1 { d += "Z" }
      }
      parts.push("<path d=\"" + d + "\"/>")
    } else {
      panic("jsdraw: unknown command type " + repr(k))
    }
    // gradient paints: one definition per element (the linear angle depends on the element's box)
    if has-grad.at(si) {
      let st = fig.styles.at(si)
      let (gx0, gy0, gx1, gy1) = _cmd-bbox(c)
      // the gradient box in SVG coordinates (pt, y down)
      let gbox = ((gx0 - bx0) * u + m, (by1 - gy1) * u + m, (gx1 - gx0) * u, (gy1 - gy0) * u)
      let extra = ""
      for (which, paint) in (("fill", st.fill), ("stroke", st.stroke)) {
        if type(paint) == dictionary {
          let id = "g" + str(defs.len())
          defs.push(_grad-def(id, paint, gbox))
          extra += " " + which + "=\"url(#" + id + ")\""
        }
      }
      parts.at(-1) = parts.at(-1).slice(0, -2) + extra + "/>"
    }
  }
  if cur-style != none { parts.push("</g>") }
  if defs.len() > 0 { parts.insert(1, "<defs>" + defs.join("\n") + "</defs>") }
  parts.push("</svg>")
  (svg: parts.join("\n"), margin: m, width: W, height: H)
}

#let render-svg(fig, unit: 1cm, scope: (:), marker: none) = context {
  let label-scope = scope
  let u = unit.to-absolute().pt()
  let geo = if fig.bbox != none and fig.cmds.len() > 0 { geometry-svg(fig, u) }
  cetz.canvas(length: unit, {
    import cetz.draw: *
    if geo != none {
      let (bx0, by0, bx1, by1) = fig.bbox
      let img = image(bytes(geo.svg), format: "svg", width: geo.width * 1pt, height: geo.height * 1pt)
      content((bx0, by1), (bx1, by0), place(top + left, dx: -geo.margin * 1pt, dy: -geo.margin * 1pt, img))
    }
    draw-labels(cetz, fig.labels, label-scope)
    draw-marker(cetz, fig, marker)
  })
}
