// Big boards in print: keep text readable, then split over pages.
// 1. One page (portrait or landscape, whichever is larger) if the drawing
//    fits with its text at least `min-scale` of the drawn size (cards use
//    11 pt titles, so 0.65 keeps them at about 7 pt).
// 2. Otherwise tiles at a readable scale: cuts go through gaps between nodes
//    (ranks, branches, generations) where there is one, neighbouring tiles
//    overlap a little, a line that leaves a tile is marked with the part it
//    continues on, and an overview of the whole board with the tile grid
//    comes first.

#let min-scale = 0.65
#let overlap = 24

// Cut positions along one axis: each tile at most `size` long; a cut moves
// back into a gap between node spans when one lies in its last 40%.
#let cuts(lo, hi, size, spans) = {
  if hi - lo <= size { return ((lo, hi),) }
  let tiles = ()
  let start = lo
  while start < hi {
    if hi - start <= size {
      tiles.push((start, hi))
      break
    }
    let ideal = start + size
    let cut = ideal
    // Gap = a position no span covers; take the latest in [start + 0.6 size, ideal].
    let floor = start + size * 0.6
    let candidates = spans
      .map(s => s.at(1) + 4)
      .filter(p => p >= floor and p <= ideal)
      .filter(p => spans.all(s => not (s.at(0) < p and p < s.at(1))))
    if candidates.len() > 0 { cut = calc.max(..candidates) }
    tiles.push((start, cut))
    start = calc.max(cut - overlap, start + size * 0.5)
  }
  tiles
}

#let center(n) = (n.x + n.w / 2, n.y + n.h / 2)

#let inside(p, t) = p.at(0) >= t.x0 and p.at(0) <= t.x1 and p.at(1) >= t.y0 and p.at(1) <= t.y1

// Where segment p->q (p inside t, q outside) crosses t's border.
#let exit-point(p, q, t) = {
  let dx = q.at(0) - p.at(0)
  let dy = q.at(1) - p.at(1)
  let ts = ()
  if dx > 0 { ts.push((t.x1 - p.at(0)) / dx) }
  if dx < 0 { ts.push((t.x0 - p.at(0)) / dx) }
  if dy > 0 { ts.push((t.y1 - p.at(1)) / dy) }
  if dy < 0 { ts.push((t.y0 - p.at(1)) / dy) }
  let s = calc.min(..ts.filter(v => v >= 0), 1)
  (p.at(0) + dx * s, p.at(1) + dy * s)
}

// Tiles of the board `b` (bounds) for a drawing area of `w` x `h` (pt) at `scale`.
#let tiles-for(b, nodes, w, h, scale) = {
  let size-x = w / scale
  let size-y = h / scale
  let xs = cuts(b.x0, b.x1, size-x, nodes.map(n => (n.x, n.x + n.w)))
  let ys = cuts(b.y0, b.y1, size-y, nodes.map(n => (n.y, n.y + n.h)))
  let tiles = ()
  for (r, (y0, y1)) in ys.enumerate() {
    for (c, (x0, x1)) in xs.enumerate() {
      let t = (x0: x0, y0: y0, x1: x1, y1: y1, row: r, col: c)
      // Skip a tile with nothing on it.
      if nodes.any(n => n.x < x1 and n.x + n.w > x0 and n.y < y1 and n.y + n.h > y0) {
        tiles.push(t)
      }
    }
  }
  tiles
}

// The part (1-based tile index) whose tile holds node `id`'s centre.
#let part-of(tiles, by-id, id) = {
  let n = by-id.at(id, default: none)
  if n == none { return none }
  let p = center(n)
  for (i, t) in tiles.enumerate() {
    if inside(p, t) { return i + 1 }
  }
  none
}

// Off-tile markers for tile `k` (index): a line from a node on this tile to
// a node on another part gets "→ N" where it leaves the tile.
#let markers(tiles, k, edges, by-id) = {
  let t = tiles.at(k)
  let out = ()
  for e in edges {
    let a = by-id.at(e.at("from"), default: none)
    let z = by-id.at(e.at("to"), default: none)
    if a == none or z == none { continue }
    let pa = part-of(tiles, by-id, e.at("from"))
    let pz = part-of(tiles, by-id, e.at("to"))
    if pa == pz { continue }
    let points = (center(a),) + e.at("via", default: ()).map(p => (p.at(0), p.at(1))) + (center(z),)
    for (here, other, pts) in ((pa, pz, points), (pz, pa, points.rev())) {
      if here != k + 1 or other == none { continue }
      for i in range(pts.len() - 1) {
        if inside(pts.at(i), t) and not inside(pts.at(i + 1), t) {
          out.push((exit-point(pts.at(i), pts.at(i + 1), t), other))
          break
        }
      }
    }
  }
  out
}

#let marker(x, y, label, t) = {
  // Keep the tag inside the tile.
  let mx = calc.max(t.x0 + 2, calc.min(x - 22, t.x1 - 46))
  let my = calc.max(t.y0 + 2, calc.min(y - 8, t.y1 - 18))
  place(top + left, dx: mx * 1pt, dy: my * 1pt, box(
    fill: rgb("#fff4d6"),
    stroke: (paint: rgb("#b08800"), thickness: 0.6pt),
    radius: 3pt,
    inset: (x: 3pt, y: 2pt),
    text(size: 8pt / min-scale, fill: rgb("#6b5300"))[#label],
  ))
}

// One tile of `drawing` (a box in board coordinates from b.x0/b.y0), scaled.
#let tile-view(drawing, b, t, k, marks, label) = {
  let w = (t.x1 - t.x0) * 1pt
  let h = (t.y1 - t.y0) * 1pt
  scale(k * 100%, origin: top + left, reflow: true, box(width: w, height: h, clip: true, stroke: none,
    move(dx: (b.x0 - t.x0) * 1pt, dy: (b.y0 - t.y0) * 1pt, [
      #drawing
      #for (p, other) in marks {
        place(top + left, dx: (-b.x0) * 1pt, dy: (-b.y0) * 1pt,
          marker(p.at(0), p.at(1), [→ #label(other)], t))
      }
    ])))
}

// The whole board small, with the tiles outlined and numbered.
#let overview(drawing, b, tiles, k, label) = {
  scale(k * 100%, origin: top + left, reflow: true, box(
    width: (b.x1 - b.x0) * 1pt,
    height: (b.y1 - b.y0) * 1pt,
    [
      #drawing
      #for (i, t) in tiles.enumerate() {
        place(top + left, dx: (t.x0 - b.x0) * 1pt, dy: (t.y0 - b.y0) * 1pt, box(
          width: (t.x1 - t.x0) * 1pt,
          height: (t.y1 - t.y0) * 1pt,
          stroke: (paint: rgb("#1a73e8"), thickness: 1.5pt / k, dash: "dashed"),
          inset: 4pt / k,
          text(size: 12pt / k, weight: "bold", fill: rgb("#1a73e8"))[#label(i + 1)],
        ))
      }
    ],
  ))
}
