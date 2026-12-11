// Shared helpers for both backends: style conversion, labels, input conversion.

/// Convert a Typst value to something JSON-encodable for the JS `input` global.
#let to-js(v, path: "data") = {
  let t = type(v)
  if v == none or t in (bool, int, float, str) { return v }
  if t == array { return v.enumerate().map(((i, x)) => to-js(x, path: path + ".at(" + str(i) + ")")) }
  if t == dictionary {
    let out = (:)
    for (k, x) in v { out.insert(k, to-js(x, path: path + "." + k)) }
    return out
  }
  if t == length {
    assert(v.em == 0, message: "jsdraw: " + path + " is a length relative to the font (em); use an absolute length")
    return v.abs.pt()
  }
  if t == angle { return v.deg() }
  if t == ratio { return v / 100% }
  if t == decimal { return float(v) }
  if t == color { return v.to-hex() }
  panic("jsdraw: " + path + " has type " + str(t) + ", which cannot be passed to JavaScript (use numbers, strings, booleans, arrays, dictionaries, lengths, angles or colors)")
}

/// Typst gradient for a jsdraw gradient spec (positions relative to the shape's bounding box).
/// jsdraw angles are counter-clockwise with y up; Typst's are clockwise (y down), hence the sign flip.
#let gradient-of(g) = {
  let stops = g.stops.map(((c, t)) => (rgb(c), t * 100%))
  if g.type == "linear" {
    gradient.linear(..stops, angle: -g.angle * 1deg)
  } else {
    gradient.radial(..stops, center: (g.cx * 100%, (1 - g.cy) * 100%), radius: g.r * 100%)
  }
}

/// Typst paint (color or gradient) for a jsdraw paint ("#rrggbbaa", gradient spec or none).
#let paint-of(p) = if p == none { none } else if type(p) == str { rgb(p) } else { gradient-of(p) }

/// Typst stroke dictionary for a jsdraw style, or none.
#let stroke-of(s) = {
  if s.stroke == none { return none }
  let dash = if s.dash == none { "solid" } else if type(s.dash) == str { s.dash } else {
    (array: s.dash.map(d => d * 1pt), phase: 0pt)
  }
  (paint: paint-of(s.stroke), thickness: s.width * 1pt, dash: dash, cap: s.cap, join: s.join)
}

#let fill-of(s) = paint-of(s.fill)

/// Evaluated label body: Typst markup → content, with size and color applied.
/// `l` = (text, x, y, anchor, size, color, angle)
#let label-body(l, scope) = {
  let (txt, _, _, _, size, color, _) = l
  let body = eval(txt, mode: "markup", scope: scope)
  let args = (:)
  if size != none { args.insert("size", size * 1pt) }
  if color != none { args.insert("fill", rgb(color)) }
  if args.len() > 0 { text(..args, body) } else { body }
}

/// Draw all labels with CeTZ `content` (shared by both backends so they match exactly).
/// `keep` (array of bool, optional): labels marked false are hidden but keep their place.
#let draw-labels(cetz, labels, scope, keep: none) = {
  for (i, l) in labels.enumerate() {
    let c = cetz.draw.content((l.at(1), l.at(2)), label-body(l, scope), anchor: l.at(3), angle: l.at(6) * 1deg)
    if keep == none or keep.at(i) { c } else { cetz.draw.hide(c, bounds: true) }
  }
}

/// Which commands and labels to keep visible in pick mode: those drawn by a line of the figure
/// code in `pick.from ..= pick.to` (needs a figure evaluated with source lines).
#let pick-keep(fig, pick) = {
  let inside(n) = n >= pick.at("from", default: 0) and n <= pick.at("to", default: 1e9)
  (cmds: fig.lines.map(inside), labels: fig.label_lines.map(inside))
}

/// Invisible marker for editors (click on the figure → line of code): a `metadata` placed exactly
/// on the figure point (bbox.x0, bbox.y0), carrying the code and the inputs needed to evaluate the
/// figure again with source lines. No size, no ink: the figure is unchanged.
#let draw-marker(cetz, fig, marker) = {
  if marker != none and fig.bbox != none {
    cetz.draw.content((fig.bbox.at(0), fig.bbox.at(1)), marker, anchor: "center", padding: 0)
  }
}
