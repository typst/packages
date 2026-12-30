#import "themes.typ": classic, minimal, resolve-theme, property, typography, inherit, flexible-roles, scale-color, scale-text, scale-legend, highlight-surface
#let make-stroke = stroke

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
  fill: auto, stroke: auto, role: "node", radius: auto, text-fill: auto, auto-width: auto, auto-height: auto,
  initial: false, accepting: false, tags: (), visible: true) = {
  assert(type(id) == str and id != "", message: "nlpict: node id must be a nonempty string")
  assert(type(role) == str, message: "nlpict: semantic role must be a string")
  assert(auto-width in (auto, true, false) and auto-height in (auto, true, false),
    message: "nlpict: automatic dimensions must be auto or booleans")
  assert(point(at), message: "nlpict: at must be a numeric (x, y) pair")
  assert(point(size) and size.all(x => x > 0), message: "nlpict: size must contain two positive numbers")
  assert(shape in ("circle", "rect", "none", "point"), message: "nlpict: shape must be circle, rect, none, or point")
  assert(shape != "circle" or size.at(0) == size.at(1), message: "nlpict: circles need equal width and height")
  assert(not accepting or shape == "circle", message: "nlpict: accepting nodes must be circles")
  (id: id, body: body, at: at, shape: shape, size: if shape == "point" { (0.01, 0.01) } else { size },
    fill: fill, stroke: stroke, role: role, radius: radius, text-fill: text-fill, auto-width: auto-width, auto-height: auto-height,
    initial: initial, accepting: accepting, tags: tags, visible: visible)
}

// Invisible connection point: edges end at its exact position, without a label.
#let anchor(id, at, tags: (), visible: true) = node(id, [], at: at, shape: "point", tags: tags, visible: visible)

#let state(id, body: auto, role: "state", ..options) = node(id, if body == auto { id } else { body }, role: role, ..options)

#let transition(from, to, body: none, bend: 0, loop: "north", via: (), label-position: 0.5,
  label-offset: (0, 0.28), label-gap: none, stroke: auto, arrow: auto, role: "edge", text-fill: auto, id: none, tags: (), visible: true) = {
  assert(type(from) == str and type(to) == str, message: "nlpict: transition endpoints must be node ids")
  assert(type(role) == str, message: "nlpict: semantic role must be a string")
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
    role: role, text-fill: text-fill, id: if id == none { from + "->" + to } else { id }, tags: tags, visible: visible)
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

// Strings/arrays retain one accent. Dictionary entries color semantic groups;
// later entries win when their selectors overlap. `auto` uses the theme accent.
#let highlight-groups(value, accent) = {
  if type(value) != dictionary { return ((selectors: selectors(value), color: accent, rank: 0),) }
  value.pairs().enumerate().map(((rank, pair)) => {
    let (selector, color) = pair
    assert(type(color) == type(black) or color == auto,
      message: "nlpict: highlight dictionary values must be colors or auto")
    (selectors: (selector,), color: if color == auto { accent } else { color }, rank: rank)
  })
}

#let enclosure(from, to, fill: auto, stroke: auto, radius: auto, role: "enclosure") = {
  assert(type(role) == str, message: "nlpict: semantic role must be a string")
  assert(point(from) and point(to) and from.at(0) < to.at(0) and from.at(1) < to.at(1),
    message: "nlpict: enclosure corners must be bottom-left and top-right")
  (from: from, to: to, fill: fill, stroke: stroke, radius: radius, role: role)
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
#let fit-axis(cells, axis, factor, constraints: ()) = {
  let bands = ()
  for n in cells.sorted(key: n => n.at.at(axis) - n.size.at(axis) / 2) {
    let left = n.at.at(axis) - n.size.at(axis) / 2
    let right = n.at.at(axis) + n.size.at(axis) / 2
    let scale = factor(n)
    if bands.len() > 0 and left < bands.last().right - 0.0000001 {
      let previous = bands.pop()
      bands.push((left: previous.left, right: calc.max(previous.right, right),
        factor: calc.max(previous.factor, scale)))
    } else { bands.push((left: left, right: right, factor: scale)) }
  }
  // Spanning labels constrain their occupied columns without stretching the
  // gaps between those columns (e.g. entity labels above several NER tokens).
  for n in constraints.sorted(key: n => n.width-span.at(1) - n.width-span.at(0)) {
    let left = n.width-span.at(0)
    let right = n.width-span.at(1)
    let overlap(b) = calc.max(0, calc.min(right, b.right) - calc.max(left, b.left))
    let occupied = bands.map(overlap).sum(default: 0)
    let current = right - left + bands.map(b => overlap(b) * (b.factor - 1)).sum(default: 0)
    let needed = factor(n) * n.size.at(axis) - current
    if needed > 0.0000001 {
      if occupied > 0 {
        bands = bands.map(b => if overlap(b) > 0 { (..b, factor: b.factor + needed / occupied) } else { b })
      } else {
        bands.push((left: left, right: right, factor: 1 + needed / (right - left)))
      }
    }
  }
  value => {
    let extra = 0
    for b in bands { extra += calc.max(0, calc.min(value, b.right) - b.left) * (b.factor - 1) }
    value + extra
  }
}

#let fit-columns(nodes, edges, enclosures, unit, padding: 0.75em, theme: minimal) = {
  let nodes = nodes.map(n => (..n, auto-width: n.shape == "rect" and inherit((n.at("auto-width", default: auto),
    property(theme, n.at("role", default: "node"), "auto-width", fallback: auto)), n.at("role", default: "node") in flexible-roles)))
  // Resolve em in the same styled context as the labels. Include half the
  // widest (highlight) border so the requested inset is visible inside it.
  let inset = measure(box(width: padding)).width + 0.8pt
  let headers = (:)
  for n in nodes.filter(n => "column-header" in n) {
    let key = n.column-header
    headers.insert(key, calc.max(headers.at(key, default: 0pt), measure(n.body).width))
  }
  let cells = nodes.filter(n => n.at("auto-width", default: false) and "width-span" not in n)
  let x = fit-axis(cells, 0, n => {
    let width = calc.max(measure(n.body).width,
      headers.at(n.at("column-key", default: ""), default: 0pt))
    let cell-inset = measure(box(width: n.at("cell-padding", default:
      property(theme, n.at("role", default: "node"), "cell-padding", fallback: padding)))).width + 0.8pt
    calc.max(1, (width + 2 * cell-inset) / (n.size.at(0) * unit),
      width / (0.85 * n.size.at(0) * unit))
  }, constraints: nodes.filter(n => n.at("auto-width", default: false) and "width-span" in n))
  let xy(p) = (x(p.at(0)), p.at(1))
  let nodes = nodes.map(n => {
    let center = if "width-span" in n {
      (x(n.width-span.at(0)) + x(n.width-span.at(1))) / 2
    } else { x(n.at.at(0)) }
    let width = if "width-span" in n and n.shape == "rect" {
      calc.max(n.size.at(0), x(n.width-span.at(1)) - x(n.width-span.at(0)))
    } else if n.at("auto-width", default: false) {
      x(n.at.at(0) + n.size.at(0) / 2) - x(n.at.at(0) - n.size.at(0) / 2)
    } else { n.size.at(0) }
    (..n, at: (center, n.at.at(1)), size: (width, n.size.at(1)))
  })
  let rows = (:)
  for n in nodes.filter(n => "row-header" in n) {
    let key = n.row-header
    rows.insert(key, calc.max(rows.at(key, default: 0pt), measure(n.body).width))
  }
  let nodes = nodes.map(n => {
    if "row-header" not in n { return n }
    let cells = nodes.filter(cell => cell.at("matrix-key", default: none) == n.row-header)
    if cells.len() == 0 { return n }
    let left = calc.min(..cells.map(cell => cell.at.at(0) - cell.size.at(0) / 2))
    let center = left - (rows.at(n.row-header) / 2 + 1.5pt + inset / 2) / unit
    (..n, at: (calc.min(n.at.at(0), center), n.at.at(1)))
  })
  (nodes: nodes, edges: edges.map(e => (..e, via: e.via.map(xy))),
    enclosures: enclosures.map(e => (..e, from: xy(e.from), to: xy(e.to))))
}

// Text-only offset labels can move to additional lanes without moving the
// underlying character boundaries or source offsets. Hidden text is measured.
#let fit-label-rows(nodes, unit) = {
  let placed = (:)
  let result = ()
  for n in nodes {
    if "label-lanes" not in n { result.push(n); continue }
    let m = measure(box(inset: 1.5pt, n.body))
    let size = (m.width / unit, m.height / unit)
    let at = n.at
    let group = placed.at(n.label-lanes, default: ())
    while group.any(p => calc.abs(p.at.at(0) - at.at(0)) < (p.size.at(0) + size.at(0)) / 2 + 0.12
      and calc.abs(p.at.at(1) - at.at(1)) < (p.size.at(1) + size.at(1)) / 2 + 0.12) {
      at = sub(at, (0, calc.max(0.7, size.at(1) + 0.15)))
    }
    placed.insert(n.label-lanes, (..group, (at: at, size: size)))
    result.push((..n, at: at))
  }
  result
}

// The same monotone band mapping in y preserves row gaps, routes and enclosures
// when text needs taller boxes. This keeps small diagram units from shrinking type.
#let fit-rows(nodes, edges, enclosures, unit, theme: minimal) = {
  let nodes = nodes.map(n => (..n, auto-height: n.shape == "rect" and inherit((n.at("auto-height", default: auto),
    property(theme, n.at("role", default: "node"), "auto-height", fallback: auto)), n.at("role", default: "node") in flexible-roles)))
  let headers = (:)
  for n in nodes.filter(n => "row-label-for" in n) {
    headers.insert(n.row-label-for, measure(n.body).height)
  }
  let y = fit-axis(nodes.filter(n => n.auto-height), 1, n =>
    calc.max(1, calc.max(measure(n.body).height, headers.at(n.at("row-key", default: ""), default: 0pt)) /
      (n.size.at(1) * unit * 0.85)))
  let xy(p) = (p.at(0), y(p.at(1)))
  let nodes = nodes.map(n => {
    let height = if n.auto-height { y(n.at.at(1) + n.size.at(1) / 2) - y(n.at.at(1) - n.size.at(1) / 2) } else { n.size.at(1) }
    let center = if "height-span" in n {
      (y(n.height-span.at(0)) + y(n.height-span.at(1))) / 2
    } else { y(n.at.at(1)) }
    (..n, at: (n.at.at(0), center), size: (n.size.at(0), height))
  })
  let tops = (:)
  for n in nodes.filter(n => "matrix-key" in n) {
    tops.insert(n.matrix-key, calc.max(tops.at(n.matrix-key, default: -calc.inf), n.at.at(1) + n.size.at(1) / 2))
  }
  let clearance = (measure(box(width: 0.35em)).width + 0.8pt) / unit
  let nodes = nodes.map(n => {
    if "header-for" not in n or n.header-for not in tops { return n }
    let half = (measure(n.body).height / 2 + 1.5pt) / unit
    (..n, at: (n.at.at(0), calc.max(n.at.at(1), tops.at(n.header-for) + half + clearance)))
  })
  for n in nodes.filter(n => "header-for" in n) {
    tops.insert(n.header-for, calc.max(tops.at(n.header-for, default: -calc.inf), n.at.at(1) + (measure(n.body).height / 2 + 1.5pt) / unit))
  }
  let nodes = nodes.map(n => {
    if "table-title" not in n or n.table-title not in tops { return n }
    let half = (measure(n.body).height / 2 + 1.5pt) / unit
    (..n, at: (n.at.at(0), calc.max(n.at.at(1), tops.at(n.table-title) + half + clearance)))
  })
  (nodes: nodes, edges: edges.map(e => (..e, via: e.via.map(xy))),
    enclosures: enclosures.map(e => (..e, from: xy(e.from), to: xy(e.to))))
}

// Trace the union boundary of selected grid cells. Shared sides cancel, so a
// selected row/column has one outline and keeps its thin interior grid lines.
#let grid-outlines(cells) = {
  let same(a, b) = norm(sub(a, b)) < 0.0000001
  let segments = ()
  for n in cells {
    let (x, y) = n.at
    let (w, h) = mul(n.size, 0.5)
    let corners = ((x - w, y - h), (x + w, y - h), (x + w, y + h), (x - w, y + h))
    for i in range(4) {
      segments.push((group: n.matrix-key, role: n.role, accent: n.at("grid-accent", default: auto),
        p: corners.at(i), q: corners.at(calc.rem(i + 1, 4))))
    }
  }
  let boundary = segments.filter(s => not segments.any(other =>
    s.group == other.group and s.accent == other.accent and same(s.p, other.q) and same(s.q, other.p)))
  let paths = ()
  while boundary.len() > 0 {
    let first = boundary.remove(0)
    let points = (first.p, first.q)
    let parts = (first,)
    while not same(points.first(), points.last()) {
      let candidates = boundary.enumerate().filter(((i, s)) => s.group == first.group and s.accent == first.accent and same(s.p, points.last()))
      assert(candidates.len() > 0, message: "nlpict: grid highlight boundary must close")
      let direction = sub(points.last(), points.at(-2))
      // Prefer a left turn at touching corners to keep diagonal cells separate.
      let turn(s) = {
        let next = sub(s.q, s.p)
        let cross = direction.at(0) * next.at(1) - direction.at(1) * next.at(0)
        if cross > 0.0000001 { 3 } else if cross < -0.0000001 { 1 } else { 2 }
      }
      let (index, edge) = candidates.sorted(key: ((i, s)) => -turn(s)).first()
      let removed = boundary.remove(index)
      points.push(edge.q)
      parts.push(edge)
    }
    paths.push((group: first.group, role: first.role, points: points, parts: parts))
  }
  paths
}

#let grid-key(group, p, q) = {
  let ordered = if p.at(0) < q.at(0) or (p.at(0) == q.at(0) and p.at(1) < q.at(1)) { (p, q) } else { (q, p) }
  group + repr(ordered.map(p => p.map(v => calc.round(v, digits: 7))))
}

// Every shared grid edge is painted once. Selection edges are reserved for the
// final pass, so a later cell cannot cover half of an earlier highlight.
#let grid-edges(cells) = {
  let result = (:)
  for n in cells {
    let (x, y) = n.at
    let (w, h) = mul(n.size, 0.5)
    let corners = ((x - w, y - h), (x + w, y - h), (x + w, y + h), (x - w, y + h))
    for i in range(4) {
      let p = corners.at(i)
      let q = corners.at(calc.rem(i + 1, 4))
      let key = grid-key(n.matrix-key, p, q)
      let old = result.at(key, default: (p: p, q: q, owners: ()))
      result.insert(key, (..old, owners: (..old.owners, n)))
    }
  }
  result.pairs().map(((key, edge)) => {
    let selected = edge.owners.filter(n => n.grid-highlight)
    let masked = edge.owners.filter(n => n.grid-dashed)
    let boundary = selected.len() == 1 or selected.map(n => n.at("grid-accent", default: auto)).dedup().len() > 1
    let priority = calc.max(..edge.owners.map(n => n.grid-priority))
    let base = if masked.len() > 0 { masked.first().grid-stroke } else {
      edge.owners.filter(n => n.grid-priority == priority)
        .sorted(key: n => -n.at("grid-rank", default: 0)).first().grid-stroke
    }
    let style = if boundary {
      (..selected.sorted(key: n => -n.at("grid-rank", default: 0)).first().grid-highlight-stroke,
        dash: if masked.len() > 0 { make-stroke(base).dash } else { none })
    } else { base }
    (key, (..edge, selected: boundary, stroke: style))
  }).to-dict()
}

// Refit projective dependency arches after nonuniform token-column expansion.
// Keeping the parent's height/span ratio above its children preserves nesting.
#let fit-nested-curves(nodes, edges) = {
  let lookup = nodes.map(n => (n.id, n)).to-dict()
  let span(e) = {
    let a = lookup.at(e.from).at.at(0)
    let b = lookup.at(e.to).at.at(0)
    (left: calc.min(a, b), right: calc.max(a, b))
  }
  let result = edges
  let placed = ()
  for (i, e) in edges.enumerate().filter(((i, e)) => e.at("nested", default: false))
    .sorted(key: ((i, e)) => span(e).right - span(e).left) {
    let interval = span(e)
    let width = interval.right - interval.left
    let height = calc.abs(e.bend)
    for child in placed {
      if interval.left <= child.left and child.right <= interval.right {
        height = calc.max(height, width * child.height / (child.right - child.left))
      }
    }
    result.at(i) = (..e, bend: if e.bend < 0 { -height } else { height })
    placed.push((..interval, height: height))
  }
  let tops = result.filter(e => e.at("measured-label", default: false)).map(e => {
    let g = edge-geometry(lookup.at(e.from), lookup.at(e.to), e)
    calc.max(..g.points.map(p => p.at(1)))
  })
  let nodes = if tops.len() == 0 { nodes } else { nodes.map(n =>
    if n.at("dependency-root", default: false) {
      (..n, at: (n.at.at(0), calc.max(n.at.at(1), calc.max(..tops) + 1)))
    } else { n }) }
  (nodes: nodes, edges: result)
}

#let fit-edge-labels(nodes, edges, geometry, unit) = {
  if not edges.any(e => e.at("measured-label", default: false)) { return (:) }
  let samples = ()
  for g in geometry {
    if g.kind == "curve" {
      samples += range(101).map(i => cubic-point(..g.points, i / 100))
    } else {
      for (a, b) in g.points.slice(0, -1).zip(g.points.slice(1)) {
        samples += range(21).map(i => add(a, mul(sub(b, a), i / 20)))
      }
    }
  }
  let planned = (:)
  let placed = ()
  for (e, g) in edges.zip(geometry).filter(((e, g)) => e.body != none and not e.at("measured-label", default: false)) {
    let m = measure(box(inset: 1.5pt, e.body))
    placed.push((at: edge-label-at(e, g, e.body, unit), size: (m.width / unit, m.height / unit)))
  }
  for (e, g) in edges.zip(geometry) {
    if e.body == none or not e.at("measured-label", default: false) { continue }
    let m = measure(box(inset: 1.5pt, e.body))
    let size = (m.width / unit, m.height / unit)
    let overlaps(at, other) = (
      calc.abs(at.at(0) - other.at.at(0)) < (size.at(0) + other.size.at(0)) / 2 + 0.1 and
      calc.abs(at.at(1) - other.at.at(1)) < (size.at(1) + other.size.at(1)) / 2 + 0.1
    )
    let clear(at) = (not placed.any(p => overlaps(at, p)) and
      not nodes.filter(n => n.shape != "point").any(n => overlaps(at, n)) and
      not samples.any(p => calc.abs(p.at(0) - at.at(0)) < size.at(0) / 2 + 0.04 and
        calc.abs(p.at(1) - at.at(1)) < size.at(1) / 2 + 0.04))
    let chosen = none
    for offset in range(12).map(i => e.label-offset.at(1) + i * (size.at(1) + 0.15)) {
      for t in (e.label-position, 0.5, 0.35, 0.65, 0.2, 0.8) {
        let at = add(cubic-point(..g.points, t), (e.label-offset.at(0), offset))
        if clear(at) { chosen = at; break }
      }
      if chosen != none { break }
    }
    assert(chosen != none, message: "nlpict: dependency relation labels need more vertical space")
    planned.insert(e.id, chosen)
    placed.push((at: chosen, size: size))
  }
  planned
}

#let diagram(nodes, edges: (), enclosures: (), unit: 1cm, stroke: auto,
  fill: auto, label-fill: auto, text-size: auto, font: auto, math-font: auto, math-style: auto, text-fill: auto, theme: minimal,
  highlight: (), highlight-color: auto, dim: false, blank: (), cell-padding: auto) = {
  let theme = resolve-theme(theme)
  let token(role, key, explicit: auto, fallback: none) = property(theme, role, key, explicit: explicit, fallback: fallback)
  let highlight-color = token("diagram", "highlight-color", explicit: highlight-color, fallback: classic.global.highlight-color)
  let explicit-padding = cell-padding
  let cell-padding = token("diagram", "cell-padding", explicit: cell-padding, fallback: 0.75em)
  let base-fill(n) = {
    let explicit = inherit((n.fill, fill), auto)
    if "encoding" in n {
      let component = theme.components.at(n.role, default: (:)).at("fill", default: auto)
      return inherit((explicit, component), scale-color(theme, n.encoding.scale,
        n.encoding.value, masked: n.encoding.masked))
    }
    token(n.at("role", default: "node"), "fill", explicit: explicit, fallback: white)
  }
  let groups = highlight-groups(highlight, highlight-color)
  let highlighting = groups.any(g => g.selectors.len() > 0)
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
  typography(theme: theme, font: font, math-font: math-font, math-style: math-style, text-size: text-size, text-fill: text-fill, context {
    assert(type(cell-padding) == length and cell-padding >= 0pt,
      message: "nlpict: cell-padding must be a nonnegative length")
    let nodes = nodes.map(n => if "scale-legend" in n {
      (..n, body: scale-legend(theme, n.scale-legend))
    } else { n })
    let nodes = nodes.map(n => (..n, cell-padding: token(n.at("role", default: "node"), "cell-padding",
      explicit: n.at("cell-padding", default: explicit-padding), fallback: cell-padding)))
    let fitted = fit-columns(nodes, edges, enclosures, unit, padding: cell-padding, theme: theme)
    let rows = fit-rows(fitted.nodes, fitted.edges, fitted.enclosures, unit, theme: theme)
    let curves = fit-nested-curves(fit-label-rows(rows.nodes, unit), rows.edges)
    let nodes = curves.nodes
    let edges = curves.edges
    let enclosures = rows.enclosures
    let selection(id, tags) = groups.rev().find(g => matches(id, tags, g.selectors))
    let active(id, tags) = selection(id, tags) != none
    let accent(id, tags) = {
      let group = selection(id, tags)
      if group == none { highlight-color } else { group.color }
    }
    let muted(id, tags) = dim and highlighting and not active(id, tags)
    let ink(id, tags) = if active(id, tags) { accent(id, tags) }
      else if muted(id, tags) { token("diagram", "dim-text", fallback: rgb("bbc1c5")) } else { auto }
    let styled-stroke(id, tags, original, role: "diagram") = if active(id, tags) { token(role, "highlight-stroke", fallback: 1.6pt) + accent(id, tags) }
      else if muted(id, tags) { token(role, "dim-stroke", fallback: 0.6pt + rgb("c9cdd0")) } else { original }
    let grouped(n) = ("matrix-key" in n and active(n.id, n.tags) and n.visible
      and token(n.role, "group-highlight", fallback: false))
    let nodes = nodes.map(n => {
      if n.shape != "none" { return n }
      let m = measure(n.body)
      (..n, size: (m.width / unit + 0.24, m.height / unit + 0.24))
    })
    let lookup = nodes.map(n => (n.id, n)).to-dict()
    let geometry = edges.map(e => edge-geometry(lookup.at(e.from), lookup.at(e.to), e))
    let edge-labels = fit-edge-labels(nodes, edges, geometry, unit)
    let labels = nodes.filter(n => n.shape != "point").map(n => {
      let body = n.body
      let color = ink(n.id, n.tags)
      if ("encoding" in n and base-fill(n) != none and
        theme.at("scales", default: classic.scales).at(n.encoding.scale).at("contrast", default: true)) {
        // Selection changes the outline, not the numerical color encoding or
        // its contrasting text. Blanking still hides values without reflow.
        color = inherit((n.at("text-fill", default: auto), text-fill,
          theme.components.at(n.role, default: (:)).at("text-fill", default: auto)),
          scale-text(theme, n.encoding.scale, base-fill(n)))
      }
      if color == auto { color = token(n.at("role", default: "node"), "text-fill",
        explicit: if n.at("text-fill", default: auto) == auto { text-fill } else { n.text-fill }, fallback: auto) }
      if color != auto and color != none { body = text(fill: color, body) }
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
        if color == auto { color = token(e.at("role", default: "edge"), "text-fill",
          explicit: if e.at("text-fill", default: auto) == auto { text-fill } else { e.text-fill }, fallback: auto) }
        if color != auto and color != none { body = text(fill: color, body) }
        if matches(e.id, e.tags, blank) { body = hide(body) }
        labels.push((at: edge-labels.at(e.id, default: edge-label-at(e, g, body, unit)), body: body,
          fill: token(e.at("role", default: "edge"), "label-fill", explicit: label-fill), visible: e.visible))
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
    let path(points, stroke: auto, cubic: false, arrow: true, arrow-length: 0.17, arrow-width: 0.075) = {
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
        let back = sub(tip, mul(u, arrow-length))
        place(top + left, curve(stroke: stroke,
          curve.move(xy(add(back, mul(v, arrow-width)))), curve.line(xy(tip)),
          curve.line(xy(sub(back, mul(v, arrow-width)))),
        ))
      }
    }
    // Everything is native Typst content: no external drawing package or WASM.
    block(width: (xmax - xmin) * unit, height: (ymax - ymin) * unit, breakable: false, {
      for r in enclosures {
        at((r.from.at(0), r.to.at(1)), rect(width: (r.to.at(0) - r.from.at(0)) * unit,
          height: (r.to.at(1) - r.from.at(1)) * unit,
          fill: token(r.at("role", default: "enclosure"), "fill", explicit: r.fill),
          stroke: token(r.at("role", default: "enclosure"), "stroke", explicit: r.stroke),
          radius: token(r.at("role", default: "enclosure"), "radius", explicit: r.at("radius", default: auto), fallback: 3pt)))
      }
      for (e, g) in edges.zip(geometry) {
        if e.visible {
          let role = e.at("role", default: "edge")
          path(g.points, cubic: g.kind == "curve", arrow: token(role, "arrow", explicit: e.arrow, fallback: true),
            arrow-length: token(role, "arrow-length", fallback: 0.17),
            arrow-width: token(role, "arrow-width", fallback: 0.075),
            stroke: styled-stroke(e.id, e.tags, token(role, "stroke",
              explicit: if e.stroke == auto { stroke } else { e.stroke }, fallback: 0.8pt + rgb("333333")), role: role))
        }
      }
      let grid-cells = ()
      for n in nodes {
        if not n.visible { continue }
        let role = n.at("role", default: "node")
        let original = token(role, "stroke",
          explicit: if n.stroke == auto { stroke } else { n.stroke }, fallback: 0.8pt + rgb("333333"))
        if "encoding" in n and n.encoding.masked and n.stroke == auto and stroke == auto {
          original = inherit((theme.at("scales", default: classic.scales).at(n.encoding.scale).mask-stroke,), original)
        }
        let s = styled-stroke(n.id, n.tags, original, role: role)
        if grouped(n) { s = original }
        if ("matrix-key" in n and type(original) == dictionary and "dash" in original) {
          s = if active(n.id, n.tags) and not grouped(n) {
            (..original, paint: accent(n.id, n.tags), thickness: token(role, "highlight-stroke", fallback: 1.6pt))
          } else { original }
        }
        if "matrix-key" in n {
          let base = if original == none { none } else { make-stroke(original) }
          grid-cells.push((..n, grid-stroke: s, grid-highlight: grouped(n), grid-accent: accent(n.id, n.tags),
            grid-rank: if active(n.id, n.tags) { selection(n.id, n.tags).rank } else { -1 },
            grid-priority: if active(n.id, n.tags) { 2 } else if muted(n.id, n.tags) { 0 } else { 1 },
            grid-dashed: base != none and base.dash not in (auto, none),
            grid-highlight-stroke: (paint: accent(n.id, n.tags), thickness: token(role, "highlight-stroke", fallback: 1.6pt))))
          s = none
        }
        let f = base-fill(n)
        // Keep intentional transparent fills; fade actual painted surfaces.
        if "encoding" not in n {
          if f != none and muted(n.id, n.tags) { f = token(role, "dim-fill", fallback: f) }
          if f != none and active(n.id, n.tags) { f = highlight-surface(theme, role, accent(n.id, n.tags), f) }
        }
        let top-left = add(n.at, (-n.size.at(0) / 2, n.size.at(1) / 2))
        if n.shape == "circle" {
          at(top-left, circle(radius: n.size.at(0) / 2 * unit, fill: f, stroke: s))
          if n.accepting {
            at(add(n.at, (-n.size.at(0) * 0.4, n.size.at(1) * 0.4)),
              circle(radius: n.size.at(0) * 0.4 * unit, fill: none, stroke: s))
          }
        } else if n.shape == "rect" {
          at(top-left, rect(width: n.size.at(0) * unit, height: n.size.at(1) * unit, fill: f, stroke: s,
            radius: token(role, "radius", explicit: n.at("radius", default: auto), fallback: 0pt)))
        }
        if n.initial {
          let q = sub(n.at, (n.size.at(0) / 2, 0))
          path((sub(q, (0.8, 0)), q), stroke: s,
            arrow-length: token(role, "arrow-length", fallback: 0.17), arrow-width: token(role, "arrow-width", fallback: 0.075))
        }
      }
      let borders = grid-edges(grid-cells)
      for edge in borders.values().filter(e => not e.selected and e.stroke != none) {
        let s = make-stroke(edge.stroke)
        path((edge.p, edge.q), arrow: false, stroke: (paint: s.paint, thickness: s.thickness, dash: s.dash, cap: "square"))
      }
      let painted = (:)
      for outline in grid-outlines(grid-cells.filter(n => n.grid-highlight)) {
        let chunks = ()
        let distance = 0pt
        let interrupted = false
        for part in outline.parts {
          let key = grid-key(outline.group, part.p, part.q)
          let length = norm(sub(part.q, part.p)) * unit
          if key in painted {
            distance += length
            interrupted = true
            continue
          }
          painted.insert(key, true)
          let s = make-stroke(borders.at(key).stroke)
          if not interrupted and chunks.len() > 0 and chunks.last().stroke == s {
            let previous = chunks.pop()
            chunks.push((..previous, points: (..previous.points, part.q)))
          } else {
            chunks.push((stroke: s, phase: distance, points: (part.p, part.q)))
          }
          interrupted = false
          distance += length
        }
        // Join matching first/last chunks across the closing corner.
        if (chunks.len() > 1 and chunks.first().stroke == chunks.last().stroke
          and norm(sub(chunks.last().points.last(), chunks.first().points.first())) < 0.0000001) {
          let last = chunks.pop()
          let first = chunks.remove(0)
          chunks.push((..last, points: (..last.points, ..first.points.slice(1))))
        }
        for chunk in chunks {
          let s = chunk.stroke
          let dash = s.dash
          if dash not in (auto, none) and dash.array.all(x => type(x) == length) {
            let lengths = dash.array.map(x => measure(box(width: x)).width)
            let period = lengths.sum()
            let cycles = calc.max(1, int(calc.round(distance / period)))
            let factor = distance / (cycles * period)
            let pattern = lengths.map(x => x * factor)
            dash = (array: pattern, phase: measure(box(width: dash.phase)).width + chunk.phase + pattern.first() / 2)
          }
          let closed = norm(sub(chunk.points.first(), chunk.points.last())) < 0.0000001
          place(top + left, curve(stroke: (paint: s.paint, thickness: s.thickness, dash: dash),
            curve.move(xy(chunk.points.first())),
            ..if closed {
              (..chunk.points.slice(1, -1).map(p => curve.line(xy(p))), curve.close())
            } else { chunk.points.slice(1).map(p => curve.line(xy(p))) }))
        }
      }
      for l in labels {
        if l.visible { at(add(l.at, (-l.size.at(0) / 2, l.size.at(1) / 2)), l.body) }
      }
    })
  })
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

