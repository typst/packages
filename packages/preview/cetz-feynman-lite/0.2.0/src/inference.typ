#import "constraints.typ": position-lines

// Traversal is undirected: the arrow and the declaration order are independent
// of whether an external leg is incoming or outgoing.
#let adjacency(vertices, edges) = {
  let adj = (:)
  for v in vertices { adj.insert(v.id, ()) }
  for e in edges {
    adj.at(e.from).push(e.to)
    adj.at(e.to).push(e.from)
  }
  adj
}

#let fermion-lines(graph, incoming, outgoing) = {
  let fermions = graph.edges.filter(e => e.particle == "fermion")
  if fermions.len() == 0 { return none }
  let adj = adjacency(graph.vertices, fermions)
  let lines = ()
  let used = ()
  for start in incoming {
    if adj.at(start).len() != 1 { return none }
    let line = (start,)
    let next = adj.at(start).first()
    while not outgoing.contains(next) {
      if incoming.contains(next) or used.contains(next) or line.contains(next) { return none }
      let links = adj.at(next)
      if links.len() != 2 { return none }
      let forward = links.filter(id => id != line.last())
      if forward.len() != 1 { return none }
      line.push(next)
      next = forward.first()
    }
    if line.len() < 2 or used.contains(next) or adj.at(next).len() != 1 { return none }
    line.push(next)
    lines.push(line)
    used += line
  }
  lines
}

// Nested intervals get progressively taller. Interleaving photon edges
// stay on the same side to preserve crossings. Coils have no crossing gaps,
// so prefer the other side for an interleaving gluon when possible.
#let bridges-for(edges, line) = {
  let spans = ()
  for e in edges {
    if e.particle == "fermion" or not (line.contains(e.from) and line.contains(e.to)) { continue }
    let (a, b) = (line.position(x => x == e.from), line.position(x => x == e.to)).sorted()
    spans.push((id: e.id, a: a, b: b, coil: e.style.line == "coil"))
  }
  let routes = (:)
  for s in spans.sorted(key: s => (s.a, s.b, s.id)) {
    let crossed = spans.filter(t =>
      (s.a < t.a and t.a < s.b and s.b < t.b) or (t.a < s.a and s.a < t.b and t.b < s.b))
    let below = s.coil and crossed.any(t => t.coil and t.id in routes and routes.at(t.id).side == "above")
    let level = calc.ceil((s.b - s.a)/2) + if crossed.len() > 0 {1} else {0}
    routes.insert(s.id, (side: if below {"below"} else {"above"}, level: level))
  }
  routes
}

#let fermion-layout(graph, lines, adj) = {
  let members = lines.flatten()
  let rest = graph.vertices.map(v => v.id).filter(id => not members.contains(id))
  // Only place a single auxiliary vertex or a two-vertex insertion here.
  // Other subgraphs need the general component placement.
  if rest.len() > 2 { return none }
  let anchors = ()
  for id in rest {
    let links = adj.at(id).filter(v => members.contains(v))
    if links.len() == 0 { return none }
    anchors += links
  }
  if rest.len() == 2 and not adj.at(rest.first()).contains(rest.last()) { return none }
  if rest.len() > 0 and lines.len() != 1 { return none }
  // Do not reinterpret an already well-formed single column of scatterers.
  if lines.all(line => line.len() == 3) { return none }
  let bridges = (:)
  for line in lines { bridges += bridges-for(graph.edges, line) }
  let positions = position-lines(lines, (:), ())
  let bends = (:)
  if rest.len() > 0 {
    let xs = anchors.map(id => positions.at(id).first())
    let center = (calc.min(..xs) + calc.max(..xs))/2
    let ordered = rest.sorted().sorted(key: id => calc.min(..adj.at(id)
      .filter(v => members.contains(v)).map(v => positions.at(v).first())))
    for (i, id) in ordered.enumerate() {
      positions.insert(id, (center + 2.2*(i - (rest.len()-1)/2), 2.5))
    }
    let loop = graph.edges.filter(e => rest.contains(e.from) and rest.contains(e.to)).sorted(key: e => e.id)
    if loop.len() == 2 {
      for (i, e) in loop.enumerate() {
        bends.insert(e.id, if (e.from == ordered.first()) == (i == 0) {0.85} else {-0.85})
      }
    }
  }
  let backbone = graph.edges.filter(e => e.particle == "fermion" and members.contains(e.from) and members.contains(e.to))
  (positions: positions, bridges: bridges, bends: bends, backbone: backbone.map(e => e.id))
}

// Walk the two rails together. Each column must have exactly one rung and
// one successor per rail. Never infer a ladder from vertex names or counts.
#let ladder-layout(graph, adj, incoming, outgoing) = {
  if incoming.len() > 2 { return none }
  let capped = incoming.len() == 1
  let ids = graph.vertices.filter(v => v.role == "interaction").map(v => v.id)
  if ids.len() < 4 or not calc.even(ids.len()) or not ids.all(id =>
    adj.at(id).len() == 3 and adj.at(id).dedup().len() == 3) { return none }
  let left = incoming.map(id => adj.at(id).first())
  let right = outgoing.map(id => adj.at(id).first())
  if not (left + right).all(id => ids.contains(id)) or (left + right).dedup().len() != 2*left.len() { return none }
  let pair = if capped {adj.at(left.first()).filter(id => not incoming.contains(id)).sorted()} else {left}
  let seen = if capped {left} else {()}
  let columns = ()
  let target = if capped {(right.first(),)*2} else {outgoing}
  while pair.sorted() != target {
    if pair.len() != 2 or pair.first() == pair.last() or not pair.all(id => ids.contains(id) and not seen.contains(id)) { return none }
    if not adj.at(pair.first()).contains(pair.last()) { return none }
    seen += pair
    columns.push(pair)
    let next = pair.map(id => adj.at(id).filter(v => not seen.contains(v) and not incoming.contains(v)))
    if not next.all(row => row.len() == 1) { return none }
    pair = next.flatten()
  }
  if capped { seen += right }
  if seen.sorted() != ids.sorted() or columns.len() == 0 { return none }
  let positions = (:)
  for (i, col) in columns.enumerate() {
    let x = 3*(i - (columns.len()-1)/2)
    positions.insert(col.first(), (x, 1.9))
    positions.insert(col.last(), (x, -1.9))
  }
  if capped {
    let span = 1.5*(columns.len()+1)
    positions.insert(left.first(), (-span, 0))
    positions.insert(right.first(), (span, 0))
  }
  for external in incoming + outgoing {
    let (x, y) = positions.at(adj.at(external).first())
    positions.insert(external, (x + if incoming.contains(external) {-2.3} else {2.3}, y))
  }
  // A single rung in a closed loop looks clearer with rounded rails.
  let bends = (:)
  if capped and columns.len() == 1 {
    for e in graph.edges.filter(e => ids.contains(e.from) and ids.contains(e.to)) {
      let (x1, y1) = positions.at(e.from)
      let (x2, y2) = positions.at(e.to)
      if x1 != x2 { bends.insert(e.id, if (x2 - x1)*(y1+y2) > 0 {0.38} else {-0.38}) }
    }
  }
  (positions: positions, bridges: (:), bends: bends, backbone: ())
}

#let infer-layout(graph, options) = {
  if (not options.infer or options.external-gap != 2.4 or options.main-lines.len() > 0 or
    options.incoming-order.len() > 0 or options.outgoing-order.len() > 0) { return none }
  if graph.vertices.any(v => v.at != auto or v.size > 0.5) or graph.edges.any(e =>
    e.from == e.to or e.bend != auto or e.controls != none or e.route != none) { return none }
  let external(role) = graph.vertices.filter(v => v.role == role).map(v => v.id).sorted()
  let incoming = external("incoming")
  let outgoing = external("outgoing")
  if incoming.len() == 0 or incoming.len() != outgoing.len() { return none }
  let adj = adjacency(graph.vertices, graph.edges)
  if not (incoming + outgoing).all(id => adj.at(id).len() == 1) { return none }
  let lines = fermion-lines(graph, incoming, outgoing)
  if lines != none { return fermion-layout(graph, lines, adj) }
  // An ambiguous or branching external fermion flow must not be reclassified.
  let external-ids = incoming + outgoing
  if graph.edges.any(e => e.particle == "fermion" and
    (external-ids.contains(e.from) or external-ids.contains(e.to))) { return none }
  ladder-layout(graph, adj, incoming, outgoing)
}
