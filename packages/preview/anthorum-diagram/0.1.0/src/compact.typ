// Compact print of a big board, like a cheat sheet: cut the drawing into
// blocks at its natural breaks (between ranks, where the fewest lines cross,
// so a process splits between its phases), crop each block to what is on it,
// and pack the blocks in reading order into columns (top-down boards) or
// rows (left-right boards) on as few pages as possible, at a readable size.
// A line that continues anywhere but straight into the next block below (or
// beside) it gets a "→ N" tag naming its block.

#import "paginate.typ": min-scale, markers, tile-view, center

#let label-room = 12 // pt above each block for its number
#let gutter = 10 // pt between columns or rows

// Along-axis interval and across-axis interval of a node.
#let span(n, down) = if down { (n.y, n.y + n.h) } else { (n.x, n.x + n.w) }
#let across(n, down) = if down { (n.x, n.x + n.w) } else { (n.y, n.y + n.h) }

// Blocks cut while packing, like text flowing through newspaper columns:
// each lane (a column for top-down boards, a row for left-right ones) takes
// the next block up to the room it has left, cut at a gap between ranks
// where the fewest lines cross; a lane is as wide as its widest block, and a
// lane that doesn't fit beside the others starts the next sheet.
// Returns (tiles: blocks in board units, sheets: lists of (index, dx, dy) in
// pt), or none when a block is wider than a sheet. `w` x `h` is the sheet in
// pt, `k` the scale.
#let flow(b, nodes, edges, by-id, down, w, h, k, frames: ()) = {
  let (lo, hi) = if down { (b.y0, b.y1) } else { (b.x0, b.x1) }
  let (room, depth) = if down { (w, h) } else { (h, w) }
  let spans = nodes.map(n => span(n, down)).sorted(key: s => s.at(0))
  let gaps = ()
  let reach = none
  for s in spans {
    if reach != none and s.at(0) > reach {
      gaps.push((reach + s.at(0)) / 2)
    }
    reach = if reach == none { s.at(1) } else { calc.max(reach, s.at(1)) }
  }
  // Between two frames is a gap too.
  for f in frames {
    let e = if down { f.y + f.h } else { f.x + f.w }
    if spans.all(s => not (s.at(0) < e + 2 and e + 2 < s.at(1))) { gaps.push(e + 2) }
  }
  let mid(n) = { let s = span(n, down); (s.at(0) + s.at(1)) / 2 }
  let ends = edges.map(e => {
    let a = by-id.at(e.at("from"), default: none)
    let z = by-id.at(e.at("to"), default: none)
    if a == none or z == none { none } else { (mid(a), mid(z)) }
  }).filter(e => e != none)
  // Lines crossing a cut, and a heavy cost for cutting through a frame
  // (a journey section, a group), so blocks keep frames whole.
  let fspan(f) = if down { (f.y, f.y + f.h) } else { (f.x, f.x + f.w) }
  let crossing(p) = ends.filter(e => (e.at(0) - p) * (e.at(1) - p) < 0).len() + 100 * frames.filter(f => {
    let (a, z) = fspan(f)
    a < p and p < z
  }).len()
  // A block's across extent: its nodes and the bends of lines inside it.
  let extent(u0, u1) = {
    let mine = nodes.filter(n => { let m = mid(n); m >= u0 and m <= u1 })
    if mine.len() == 0 { return none }
    let vs = mine.map(n => across(n, down))
    let v0 = calc.min(..vs.map(v => v.at(0)))
    let v1 = calc.max(..vs.map(v => v.at(1)))
    for e in edges {
      for p in e.at("via", default: ()) {
        let (pu, pv) = if down { (p.at(1), p.at(0)) } else { (p.at(0), p.at(1)) }
        if pu >= u0 and pu <= u1 {
          v0 = calc.min(v0, pv)
          v1 = calc.max(v1, pv)
        }
      }
    }
    // Frames in the block show whole across; a frame the block cuts (a
    // group wider than a page) still shows its borders and title.
    for f in frames {
      let (a, z) = fspan(f)
      if a < u1 and z > u0 {
        let (c, d) = if down { (f.x, f.x + f.w) } else { (f.y, f.y + f.h) }
        v0 = calc.min(v0, c)
        v1 = calc.max(v1, d)
      }
    }
    (v0 - 6, v1 + 6)
  }
  let tiles = ()
  let sheets = ()
  let sheet = ()
  let lane-at = 0 // pt across the sheet where the current lane starts
  let lane-w = 0 // pt, widest block in the current lane
  let at = 0 // pt along the current lane
  let start = lo
  let guard = 0
  while start < hi - 0.5 and guard < 500 {
    guard += 1
    let left = (depth - at - label-room) / k
    // Too little room left in this lane: next lane.
    if at > 0 and left < 0.3 * (depth - label-room) / k {
      lane-at += lane-w + gutter
      lane-w = 0
      at = 0
      continue
    }
    let cut = if hi - start <= left { hi } else {
      let near = gaps.filter(p => p > start + (if at == 0 { 0.5 } else { 0 }) * left and p <= start + left)
      if near.len() == 0 and at > 0 {
        lane-at += lane-w + gutter
        lane-w = 0
        at = 0
        continue
      }
      if near.len() == 0 { near = gaps.filter(p => p > start and p <= start + left) }
      if near.len() == 0 { start + left } else {
        let best = near.at(0)
        for p in near {
          if crossing(p) <= crossing(best) { best = p }
        }
        best
      }
    }
    let ext = extent(start, cut)
    if ext == none {
      start = cut
      continue
    }
    let (v0, v1) = ext
    let bw = (v1 - v0) * k + (if down { 0 } else { label-room })
    if bw > room + 0.5 { return none }
    // Doesn't fit beside the lanes already on this sheet: new sheet.
    if lane-at + calc.max(lane-w, bw) > room + 0.5 {
      if at > 0 or lane-at == 0 {
        lane-at += lane-w + gutter
        lane-w = 0
        at = 0
      }
      sheets.push(sheet)
      sheet = ()
      lane-at = 0
      lane-w = 0
      at = 0
      continue
    }
    let t = if down {
      (x0: v0, x1: v1, y0: start, y1: cut, row: tiles.len(), col: 0)
    } else {
      (x0: start, x1: cut, y0: v0, y1: v1, row: 0, col: tiles.len())
    }
    sheet.push(if down { (tiles.len(), lane-at, at) } else { (tiles.len(), at, lane-at) })
    tiles.push(t)
    lane-w = calc.max(lane-w, bw)
    at += (cut - start) * k + (if down { label-room } else { gutter })
    start = cut
  }
  if sheet.len() > 0 { sheets.push(sheet) }
  (tiles: tiles, sheets: sheets)
}

// Which sheet and lane each block landed in, to know which neighbours read
// on directly (no tag needed).
#let follows(sheets, down) = {
  let place-of = (:)
  for (s, sheet) in sheets.enumerate() {
    for (i, dx, dy) in sheet {
      place-of.insert(str(i), (s, if down { dx } else { dy }))
    }
  }
  place-of
}

// One sheet: the blocks of `sheet` drawn at scale k, each with its number.
#let sheet-view(drawing, b, tiles, sheet, k, edges, by-id, label, place-of, w, h) = {
  // As tall as what is on it, so the next sheet can follow in a note.
  let used = calc.max(..sheet.map(((i, dx, dy)) => {
    let t = tiles.at(i)
    dy + (t.y1 - t.y0) * k + label-room
  }))
  box(width: w * 1pt, height: calc.min(h, used) * 1pt, {
    for (i, dx, dy) in sheet {
      let t = tiles.at(i)
      let here = place-of.at(str(i))
      // Tag lines that don't go straight on into the next or previous block
      // of the same lane on the same sheet.
      let marks = markers(tiles, i, edges, by-id).filter(m => {
        let o = m.at(1) - 1
        let there = place-of.at(str(o), default: none)
        not (calc.abs(o - i) == 1 and there == here)
      })
      place(top + left, dx: dx * 1pt, dy: dy * 1pt, {
        text(size: 7pt, fill: rgb("#1a73e8"), weight: "bold")[#(i + 1)]
        place(top + left, dy: label-room * 1pt, tile-view(drawing, b, t, k, marks, label))
      })
    }
  })
}
