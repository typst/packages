#let numeric(x) = type(x) in (int, float)
#let point(p) = type(p) == array and p.len() == 2 and p.all(numeric)
#let add(a, b) = (a.at(0) + b.at(0), a.at(1) + b.at(1))
#let sub(a, b) = (a.at(0) - b.at(0), a.at(1) - b.at(1))
#let mul(a, s) = (a.at(0) * s, a.at(1) * s)
#let norm(a) = calc.sqrt(a.at(0) * a.at(0) + a.at(1) * a.at(1))
#let unit(a) = {
  assert(norm(a) > 0, message: "nlpict: edge direction must be nonzero")
  mul(a, 1 / norm(a))
}

// Coordinates and dimensions are numbers in diagram units; y increases upwards.
#let node(id, body, at: (0, 0), shape: "circle", size: (1.2, 1.2),
  fill: auto, stroke: auto, initial: false, accepting: false, tags: (), visible: true) = {
  assert(type(id) == str and id != "", message: "nlpict: node id must be a nonempty string")
  assert(point(at), message: "nlpict: at must be a numeric (x, y) pair")
  assert(point(size) and size.all(x => x > 0), message: "nlpict: size must contain two positive numbers")
  assert(shape in ("circle", "rect", "none", "point"), message: "nlpict: shape must be circle, rect, none, or point")
  assert(shape != "circle" or size.at(0) == size.at(1), message: "nlpict: circles need equal width and height")
  assert(not accepting or shape == "circle", message: "nlpict: accepting nodes must be circles")
  (id: id, body: body, at: at, shape: shape, size: if shape == "point" { (0.01, 0.01) } else { size },
    fill: fill, stroke: stroke, initial: initial, accepting: accepting, tags: tags, visible: visible)
}

// Invisible connection point: edges end at its exact position, without a label.
#let anchor(id, at, tags: (), visible: true) = node(id, [], at: at, shape: "point", tags: tags, visible: visible)

#let state(id, body: auto, ..options) = node(id, if body == auto { id } else { body }, ..options)

#let transition(from, to, body: none, bend: 0, loop: "north", via: (), label-position: 0.5,
  label-offset: (0, 0.28), label-gap: none, stroke: auto, arrow: true, id: none, tags: (), visible: true) = {
  assert(type(from) == str and type(to) == str, message: "nlpict: transition endpoints must be node ids")
  assert(numeric(bend), message: "nlpict: bend must be a number")
  assert(loop in ("north", "south", "east", "west"), message: "nlpict: invalid loop direction")
  assert(type(via) == array and via.all(point), message: "nlpict: via must be an array of numeric points")
  assert(point(label-offset), message: "nlpict: label-offset must be a numeric pair")
  assert(label-gap == none or type(label-gap) == length, message: "nlpict: label-gap must be a length or none")
  assert(numeric(label-position) and 0 <= label-position and label-position <= 1,
    message: "nlpict: label-position must be between 0 and 1")
  assert(via.len() == 0 or bend == 0, message: "nlpict: choose via or bend")
  assert(from != to or via.len() == 0, message: "nlpict: self-loops use loop, not via")
  (from: from, to: to, body: body, bend: bend, loop: loop, via: via,
    label-offset: label-offset, label-gap: label-gap, label-position: label-position, stroke: stroke, arrow: arrow,
    id: if id == none { from + "->" + to } else { id }, tags: tags, visible: visible)
}

// Prefixes select an entire component; tags select semantic groups across it.
#let matches(id, tags, selectors) = {
  (id, ..tags).any(key => selectors.any(s => key == s or key.starts-with(s + "/")))
}

#let selectors(value) = {
  let result = if type(value) == str { (value,) } else { value }
  assert(type(result) == array and result.all(s => type(s) == str),
    message: "nlpict: selectors must be a string or an array of strings")
  result
}

#let enclosure(from, to, fill: rgb("f6f5fb"), stroke: (paint: rgb("555555"), thickness: 0.7pt, dash: "dashed")) = {
  assert(point(from) and point(to) and from.at(0) < to.at(0) and from.at(1) < to.at(1),
    message: "nlpict: enclosure corners must be bottom-left and top-right")
  (from: from, to: to, fill: fill, stroke: stroke)
}

#let cubic-point(p, q, c1, c2, t) = add(
  add(mul(p, calc.pow(1 - t, 3)), mul(c1, 3 * calc.pow(1 - t, 2) * t)),
  add(mul(c2, 3 * (1 - t) * t * t), mul(q, t * t * t)),
)

// Intersect a ray with a shape; unframed labels use their measured text bounds.
#let boundary(n, direction) = {
  if n.shape == "point" { return n.at }
  let u = unit(direction)
  let r = if n.shape == "circle" { n.size.at(0) / 2 } else {
    calc.min(
      if u.at(0) == 0 { calc.inf } else { n.size.at(0) / 2 / calc.abs(u.at(0)) },
      if u.at(1) == 0 { calc.inf } else { n.size.at(1) / 2 / calc.abs(u.at(1)) },
    )
  }
  add(n.at, mul(u, r))
}

#let edge-geometry(a, b, e) = {
  if a.id == b.id {
    let u = (north: (0, 1), south: (0, -1), east: (1, 0), west: (-1, 0)).at(e.loop)
    let v = (-u.at(1), u.at(0))
    let reach = calc.max(..a.size) * 1.4
    let p = boundary(a, add(u, mul(v, 0.7)))
    let q = boundary(a, sub(u, mul(v, 0.7)))
    let c1 = add(a.at, add(mul(u, reach), mul(v, reach)))
    let c2 = add(a.at, sub(mul(u, reach), mul(v, reach)))
    return (kind: "curve", points: (p, q, c1, c2), label: cubic-point(p, q, c1, c2, e.label-position))
  }
  let delta = sub(b.at, a.at)
  assert(norm(delta) > 0, message: "nlpict: connected nodes must have different positions")
  if e.via.len() > 0 {
    let p = boundary(a, sub(e.via.first(), a.at))
    let q = boundary(b, sub(e.via.last(), b.at))
    let pts = (p, ..e.via, q)
    let mid = calc.floor((pts.len() - 1) / 2)
    return (kind: "line", points: pts, label: mul(add(pts.at(mid), pts.at(mid + 1)), 0.5))
  }
  let normal = unit((-delta.at(1), delta.at(0)))
  let c1 = add(add(a.at, mul(delta, 1 / 3)), mul(normal, e.bend))
  let c2 = add(add(a.at, mul(delta, 2 / 3)), mul(normal, e.bend))
  let p = boundary(a, sub(c1, a.at))
  let q = boundary(b, sub(c2, b.at))
  if e.bend == 0 { return (kind: "line", points: (p, q), label: add(p, mul(sub(q, p), e.label-position))) }
  (kind: "curve", points: (p, q, c1, c2), label: cubic-point(p, q, c1, c2, e.label-position))
}

// Alias avoids shadowing the vector helper with diagram's `unit` length.
#let unit-vector = unit

// Reserve real text space beyond the edge's label anchor. This is measured in
// the renderer's font context, so subscripts, larger fonts and smaller units
// cannot move a label back onto its horizontal channel.
#let edge-label-at(edge, geometry, body, unit) = {
  let offset = edge.label-offset
  if edge.at("label-gap", default: none) != none {
    assert(edge.label-gap >= 0pt, message: "nlpict: label-gap must be nonnegative")
    let direction = if norm(offset) == 0 { (0, 1) } else { unit-vector(offset) }
    let size = measure(box(inset: 1.5pt, body))
    let clearance = (calc.abs(direction.at(0)) * size.width / 2
      + calc.abs(direction.at(1)) * size.height / 2 + edge.label-gap + 0.8pt) / unit
    offset = mul(direction, calc.max(norm(offset), clearance))
  }
  add(geometry.label, offset)
}

// Expand occupied column bands after measuring labels in the actual diagram
// font. A monotone x mapping moves downstream blocks, routed edges and frames
// together, preserving gaps and keeping the scene API independent of context.
// Overlapping bands (e.g. Q above K) share a scale; touching columns stay separate.
#let fit-columns(nodes, edges, enclosures, unit, padding: 0.75em) = {
  // Resolve em in the same styled context as the labels. Include half the
  // widest (highlight) border so the requested inset is visible inside it.
  let inset = measure(box(width: padding)).width + 0.8pt
  let cells = nodes.filter(n => n.at("auto-width", default: false))
  let bands = ()
  for n in cells.sorted(key: n => n.at.at(0) - n.size.at(0) / 2) {
    let left = n.at.at(0) - n.size.at(0) / 2
    let right = n.at.at(0) + n.size.at(0) / 2
    let width = measure(n.body).width
    let factor = calc.max(1, (width + 2 * inset) / (n.size.at(0) * unit),
      width / (0.85 * n.size.at(0) * unit))
    if bands.len() > 0 and left < bands.last().right - 0.0000001 {
      let previous = bands.pop()
      bands.push((left: previous.left, right: calc.max(previous.right, right),
        factor: calc.max(previous.factor, factor)))
    } else { bands.push((left: left, right: right, factor: factor)) }
  }
  let x(value) = {
    let extra = 0
    for b in bands {
      extra += calc.max(0, calc.min(value, b.right) - b.left) * (b.factor - 1)
    }
    value + extra
  }
  let xy(p) = (x(p.at(0)), p.at(1))
  let nodes = nodes.map(n => {
    let center = if "width-span" in n {
      (x(n.width-span.at(0)) + x(n.width-span.at(1))) / 2
    } else { x(n.at.at(0)) }
    let width = if n.at("auto-width", default: false) {
      x(n.at.at(0) + n.size.at(0) / 2) - x(n.at.at(0) - n.size.at(0) / 2)
    } else { n.size.at(0) }
    (..n, at: (center, n.at.at(1)), size: (width, n.size.at(1)))
  })
  (nodes: nodes, edges: edges.map(e => (..e, via: e.via.map(xy))),
    enclosures: enclosures.map(e => (..e, from: xy(e.from), to: xy(e.to))))
}

#let diagram(nodes, edges: (), enclosures: (), unit: 1cm, stroke: 0.8pt + rgb("333333"),
  fill: white, label-fill: none, text-size: 11pt, font: "New Computer Modern Math",
  highlight: (), highlight-color: rgb("247b98"), dim: false, blank: (), cell-padding: 0.75em) = {
  let highlight = selectors(highlight)
  let blank = selectors(blank)
  assert(type(nodes) == array and nodes.len() > 0, message: "nlpict: diagram needs at least one node")
  let ids = nodes.map(n => n.id)
  assert(ids.dedup().len() == ids.len(), message: "nlpict: duplicate node id")
  let lookup = nodes.map(n => (n.id, n)).to-dict()
  for e in edges {
    assert(e.from in ids and e.to in ids, message: "nlpict: unknown transition endpoint " + e.from + " -> " + e.to)
  }
  assert(type(unit) == length and unit > 0pt, message: "nlpict: unit must be a positive length")
  // Enter the styled context before measuring so measure() sees these rules.
  set text(font: font, size: text-size)
  show math.equation: set text(font: font)
  context {
    assert(type(cell-padding) == length and cell-padding >= 0pt,
      message: "nlpict: cell-padding must be a nonnegative length")
    let fitted = fit-columns(nodes, edges, enclosures, unit, padding: cell-padding)
    let nodes = fitted.nodes
    let edges = fitted.edges
    let enclosures = fitted.enclosures
    let active(id, tags) = matches(id, tags, highlight)
    let muted(id, tags) = dim and highlight.len() > 0 and not active(id, tags)
    let ink(id, tags) = if active(id, tags) { highlight-color }
      else if muted(id, tags) { rgb("bbc1c5") } else { auto }
    let styled-stroke(id, tags, original) = if active(id, tags) { 1.6pt + highlight-color }
      else if muted(id, tags) { 0.6pt + rgb("c9cdd0") } else { original }
    let nodes = nodes.map(n => {
      if n.shape != "none" { return n }
      let m = measure(n.body)
      (..n, size: (m.width / unit + 0.24, m.height / unit + 0.24))
    })
    let lookup = nodes.map(n => (n.id, n)).to-dict()
    let geometry = edges.map(e => edge-geometry(lookup.at(e.from), lookup.at(e.to), e))
    let labels = nodes.filter(n => n.shape != "point").map(n => {
      let body = n.body
      let color = ink(n.id, n.tags)
      if color != auto { body = text(fill: color, body) }
      if matches(n.id, n.tags, blank) { body = hide(body) }
      if n.shape != "none" {
        let m = measure(body)
        let factor = if n.shape == "circle" { 0.7 } else { 0.85 }
        let fit = calc.min(1, n.size.at(0) * unit * factor / calc.max(m.width, 0.01pt),
          n.size.at(1) * unit * factor / calc.max(m.height, 0.01pt))
        if fit < 1 { body = scale(x: fit * 100%, y: fit * 100%, reflow: true, body) }
      }
      (at: n.at, body: body, fill: none, visible: n.visible)
    })
    for (e, g) in edges.zip(geometry) {
      if e.body != none {
        let body = e.body
        let color = ink(e.id, e.tags)
        if color != auto { body = text(fill: color, body) }
        if matches(e.id, e.tags, blank) { body = hide(body) }
        labels.push((at: edge-label-at(e, g, body, unit), body: body, fill: label-fill, visible: e.visible))
      }
    }
    labels = labels.map(l => {
      let body = box(inset: 1.5pt, fill: l.fill, l.body)
      let size = measure(body)
      (..l, body: body, size: (size.width / unit, size.height / unit))
    })
    let points = ()
    for n in nodes {
      points += (sub(n.at, mul(n.size, 0.5)), add(n.at, mul(n.size, 0.5)))
      if n.initial { points.push(sub(n.at, (n.size.at(0) / 2 + 0.8, 0))) }
    }
    for g in geometry { points += g.points }
    for l in labels { points += (sub(l.at, mul(l.size, 0.5)), add(l.at, mul(l.size, 0.5))) }
    for r in enclosures { points += (r.from, r.to) }
    let xmin = calc.min(..points.map(p => p.at(0))) - 0.2
    let xmax = calc.max(..points.map(p => p.at(0))) + 0.2
    let ymin = calc.min(..points.map(p => p.at(1))) - 0.2
    let ymax = calc.max(..points.map(p => p.at(1))) + 0.2
    let xy(p) = ((p.at(0) - xmin) * unit, (ymax - p.at(1)) * unit)
    let at(p, body) = {
      let (x, y) = xy(p)
      place(top + left, dx: x, dy: y, body)
    }
    let path(points, stroke: stroke, cubic: false, arrow: true) = {
      place(top + left, curve(stroke: stroke,
        curve.move(xy(points.first())),
        ..if cubic {
          (curve.cubic(xy(points.at(2)), xy(points.at(3)), xy(points.at(1))),)
        } else { points.slice(1).map(p => curve.line(xy(p))) },
      ))
      if arrow {
        let tip = if cubic { points.at(1) } else { points.last() }
        let previous = if cubic { points.at(3) } else { points.at(-2) }
        let u = unit-vector(sub(tip, previous))
        let v = (-u.at(1), u.at(0))
        let back = sub(tip, mul(u, 0.17))
        place(top + left, curve(stroke: stroke,
          curve.move(xy(add(back, mul(v, 0.075)))), curve.line(xy(tip)),
          curve.line(xy(sub(back, mul(v, 0.075)))),
        ))
      }
    }
    // Everything is native Typst content: no external drawing package or WASM.
    block(width: (xmax - xmin) * unit, height: (ymax - ymin) * unit, breakable: false, {
      for r in enclosures {
        at((r.from.at(0), r.to.at(1)), rect(width: (r.to.at(0) - r.from.at(0)) * unit,
          height: (r.to.at(1) - r.from.at(1)) * unit, fill: r.fill, stroke: r.stroke, radius: 3pt))
      }
      for (e, g) in edges.zip(geometry) {
        if e.visible {
          path(g.points, cubic: g.kind == "curve", arrow: e.arrow,
            stroke: styled-stroke(e.id, e.tags, if e.stroke == auto { stroke } else { e.stroke }))
        }
      }
      for n in nodes {
        if not n.visible { continue }
        let s = styled-stroke(n.id, n.tags, if n.stroke == auto { stroke } else { n.stroke })
        let f = if n.fill == auto { fill } else { n.fill }
        let top-left = add(n.at, (-n.size.at(0) / 2, n.size.at(1) / 2))
        if n.shape == "circle" {
          at(top-left, circle(radius: n.size.at(0) / 2 * unit, fill: f, stroke: s))
          if n.accepting {
            at(add(n.at, (-n.size.at(0) * 0.4, n.size.at(1) * 0.4)),
              circle(radius: n.size.at(0) * 0.4 * unit, fill: none, stroke: s))
          }
        } else if n.shape == "rect" {
          at(top-left, rect(width: n.size.at(0) * unit, height: n.size.at(1) * unit, fill: f, stroke: s))
        }
        if n.initial {
          let q = sub(n.at, (n.size.at(0) / 2, 0))
          path((sub(q, (0.8, 0)), q), stroke: s)
        }
      }
      for l in labels {
        if l.visible { at(add(l.at, (-l.size.at(0) / 2, l.size.at(1) / 2)), l.body) }
      }
    })
  }
}

// Components are plain scene records, composed before a single render pass.
#let scene(nodes: (), edges: (), enclosures: (), ..extra) = (
  nodes: nodes, edges: edges, enclosures: enclosures, ..extra.named(),
)

#let combine(..parts) = {
  let result = scene()
  for part in parts.pos() {
    result.nodes += part.nodes
    result.edges += part.edges
    result.enclosures += part.enclosures
  }
  result
}

#let render(part, ..style) = diagram(part.nodes, edges: part.edges, enclosures: part.enclosures, ..style)

