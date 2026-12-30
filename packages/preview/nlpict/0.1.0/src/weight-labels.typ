#import "core.typ": add, sub, mul, edge-geometry

// Label placement for straight, fully connected networks. All bounds use the
// actual math font and text size supplied by the caller's context.
#let overlaps(a, b, padding: 0.06) = (
  calc.abs(a.at.at(0) - b.at.at(0)) < (a.size.at(0) + b.size.at(0)) / 2 + padding
  and calc.abs(a.at.at(1) - b.at.at(1)) < (a.size.at(1) + b.size.at(1)) / 2 + padding
)

#let crosses(p, q, label) = {
  let delta = sub(q, p)
  let lo = 0.0
  let hi = 1.0
  for axis in (0, 1) {
    let lower = label.at.at(axis) - label.size.at(axis) / 2 - 0.025
    let upper = label.at.at(axis) + label.size.at(axis) / 2 + 0.025
    if delta.at(axis) == 0 {
      if p.at(axis) < lower or p.at(axis) > upper { return false }
    } else {
      let a = (lower - p.at(axis)) / delta.at(axis)
      let b = (upper - p.at(axis)) / delta.at(axis)
      lo = calc.max(lo, calc.min(a, b))
      hi = calc.min(hi, calc.max(a, b))
      if hi < lo { return false }
    }
  }
  true
}

#let weight-size(body, unit: 1cm, inline: false) = {
  let m = measure(body)
  if inline {
    // Match the renderer's 85% text area in rectangular nodes without shrinking.
    (m.width / unit / 0.85 + 0.12, m.height / unit / 0.85 + 0.12)
  } else {
    ((m.width + 3pt) / unit, (m.height + 3pt) / unit)
  }
}

#let layout-weights(nodes, edges, unit: 1cm, inline: false) = {
  let lookup = nodes.map(n => (n.id, n)).to-dict()
  let geometry = edges.map(e => edge-geometry(lookup.at(e.from), lookup.at(e.to), e))
  let sizes = edges.map(e => {
    if e.body == none { return (0, 0) }
    weight-size(e.body, unit: unit, inline: inline)
  })
  let order = range(edges.len()).filter(i => edges.at(i).body != none)
    .sorted(key: i => -sizes.at(i).at(0))
  let planned = edges
  let placed = ()
  let complete = true
  for index in order {
    let e = edges.at(index)
    let pts = geometry.at(index).points
    let delta = sub(pts.last(), pts.first())
    let best = none
    let best-score = calc.inf
    // Spread labels over the whole inter-layer space. The short initial list
    // preserves familiar positions when the network is small.
    let positions = (0.35, 0.2, 0.5, 0.65, 0.8,
      ..range(10, 91, step: 2).map(i => i / 100))
    let offsets = if inline { ((0, 0),) } else {
      (e.label-offset, (0, -e.label-offset.at(1)), (0, 0.45), (0, -0.45))
    }
    for offset in offsets {
      for t in positions {
        let label = (at: add(add(pts.first(), mul(delta, t)), offset), size: sizes.at(index))
        if placed.any(other => overlaps(label, other)) { continue }
        if nodes.any(n => overlaps(label, (at: n.at, size: n.size), padding: 0.08)) { continue }
        let crossings = geometry.filter(g => crosses(g.points.first(), g.points.last(), label)).len()
        let score = crossings * 10 + calc.abs(t - 0.35) + calc.abs(offset.at(1) - e.label-offset.at(1))
        if score < best-score {
          best-score = score
          best = (label: label, position: t, offset: offset)
        }
      }
      if best-score < 1 { break }
    }
    if best == none {
      complete = false
      let offset = if inline { (0, 0) } else { e.label-offset }
      placed.push((at: add(geometry.at(index).label, offset), size: sizes.at(index)))
      planned.at(index) = (..e, label-offset: offset)
    } else {
      placed.push(best.label)
      planned.at(index) = (..e, label-position: best.position, label-offset: best.offset)
    }
  }
  (edges: planned, labels: placed, complete: complete)
}
