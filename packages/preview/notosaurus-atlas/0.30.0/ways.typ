// A sea route's way: the shortest over the sea ways (ways.cbor), by A*.

#import "data.typ": *
#import "geometry.typ": *

// Routes and flows: the places they pass found in the atlas, a sea route's way computed
// over the sea ways (ways.cbor, made by tools/atlas.py: nodes off the coasts and over the
// open sea, each joined to those it sees), never drawn by eye

// How far apart two points are, as ways.cbor measures it (a degree of longitude shortened
// by its latitude's cosine)
#let far(a, b) = {
  let dx = east(b.at(0) - a.at(0)) * calc.cos((a.at(1) + b.at(1)) / 2 / atlas-scale * 1deg)
  calc.sqrt(dx * dx + calc.pow(b.at(1) - a.at(1), 2))
}

// Beyond the polar circles the sea is ice: a route goes there only when it names a place there
#let polar = 66.5 * atlas-scale

// The shortest way over the sea from any of `sources` ((node, cost from the place)) to any
// of `targets` (node as a string: its cost to the place), toward `goal` (a point, or none):
// its nodes, or none when the sea joins them nowhere (A*, a heap of (estimate, cost, node)).
// `ways`: ways.cbor, by a function (data.typ's atlas)
#let sea-way(ways, sources, targets, goal, icy) = {
  let (points, joins) = (ways().p, ways().a)
  let n = points.len()
  let best = (none,) * n
  let prev = (none,) * n
  let guess(u) = if goal == none { 0 } else { far(ways().p.at(u), goal) * 0.95 }
  let heap = ()
  for (u, c) in sources {
    if best.at(u) == none or c < best.at(u) { best.at(u) = c }
  }
  for (u, c) in sources {
    if c == best.at(u) { heap.push((c + guess(u), c, u)) }
  }
  heap = heap.sorted(key: e => e.at(0))  // sorted, a heap already
  let found = none
  // (a for loop: Typst stops a while loop after ten thousand turns; at most a turn per way in)
  let turns = sources.len()
  for a in joins { turns += a.len() }
  for _ in range(turns) {
    if heap.len() == 0 { break }
    let top = heap.first()
    if found != none and top.at(0) >= found.at(0) { break }
    let last = heap.pop()
    if heap.len() > 0 {
      heap.at(0) = last
      let i = 0
      let m = heap.len()
      while true {
        let (l, r) = (2 * i + 1, 2 * i + 2)
        let least = i
        if l < m and heap.at(l).at(0) < heap.at(least).at(0) { least = l }
        if r < m and heap.at(r).at(0) < heap.at(least).at(0) { least = r }
        if least == i { break }
        (heap.at(i), heap.at(least)) = (heap.at(least), heap.at(i))
        i = least
      }
    }
    let (_, g, u) = top
    if g > best.at(u) { continue }
    let key = str(u)
    if key in targets {
      let total = g + targets.at(key)
      if found == none or total < found.at(0) { found = (total, u) }
    }
    let next = joins.at(u)
    for j in range(0, next.len(), step: 2) {
      let v = next.at(j)
      let d = g + next.at(j + 1)
      if (best.at(v) == none or d < best.at(v)) and (icy or calc.abs(points.at(v).at(1)) <= polar) {
        best.at(v) = d
        prev.at(v) = u
        heap.push((d + guess(v), d, v))
        let i = heap.len() - 1
        while i > 0 {
          let up = calc.div-euclid(i - 1, 2)
          if heap.at(up).at(0) <= heap.at(i).at(0) { break }
          (heap.at(i), heap.at(up)) = (heap.at(up), heap.at(i))
          i = up
        }
      }
    }
  }
  if found == none { return none }
  let u = found.at(1)
  let way = (u,)
  while prev.at(u) != none and way.len() <= n {
    u = prev.at(u)
    way.push(u)
  }
  way.rev()
}
