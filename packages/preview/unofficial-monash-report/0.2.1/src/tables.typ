#import "design.typ": zero, table-body-inset, min-cell-budget
#import "table-floor.typ": min-fixed-width, safe-measure
#let table-columns(it) = if type(it.columns) == int {
  (auto,) * calc.max(it.columns, 1)
} else if type(it.columns) == array {
  if it.columns.len() == 0 { (auto,) } else { it.columns }
} else { (it.columns,) }
#let fixed-track(track, available) = if type(track) == length {
  track.to-absolute()
} else if type(track) == ratio {
  track * available
} else if type(track) == relative {
  track.ratio * available + track.length.to-absolute()
} else { none }
#let inset-side(v, fallback, available) = if v == auto {
  fallback
} else if v == none {
  zero
} else if type(v) == length {
  v.to-absolute()
} else if type(v) == ratio {
  v * available
} else if type(v) == relative {
  v.ratio * available + v.length.to-absolute()
} else { fallback }
#let inset-sides(spec, base-l, base-r, available) = if spec == auto {
  (base-l, base-r)
} else if spec == none {
  (zero, zero)
} else if type(spec) in (length, ratio, relative) {
  let side = inset-side(spec, base-l, available)
  (side, side)
} else if type(spec) == dictionary {
  let fb-l = if "x" in spec { inset-side(spec.x, base-l, available) } else if "rest" in spec {
    inset-side(spec.rest, base-l, available)
  } else { base-l }
  let fb-r = if "x" in spec { inset-side(spec.x, base-r, available) } else if "rest" in spec {
    inset-side(spec.rest, base-r, available)
  } else { base-r }
  let l = if "left" in spec { inset-side(spec.left, fb-l, available) } else { fb-l }
  let r = if "right" in spec { inset-side(spec.right, fb-r, available) } else { fb-r }
  (l, r)
} else { (base-l, base-r) }
#let cell-horiz-inset(table-inset, cell-inset, x, y, default-x, available) = {
  let spec = if type(table-inset) == function {
    table-inset(x, y)
  } else if type(table-inset) == array and table-inset.len() > 0 {
    table-inset.at(calc.rem(x, table-inset.len()))
  } else { table-inset }
  let (tl, tr) = inset-sides(spec, default-x, default-x, available)
  let (cl, cr) = inset-sides(cell-inset, tl, tr, available)
  cl + cr
}
// Typst repeats the last supplied gutter for remaining gaps; empty defaults to zero.
#let padded-gutters(it, ncols, available) = {
  let count = calc.max(ncols - 1, 0)
  let gutter = it.at("column-gutter", default: ())
  let raw = if type(gutter) == array { gutter } else { (gutter,) * count }
  let resolve(g) = {
    let value = fixed-track(g, available)
    if value == none { zero } else { value }
  }
  let widths = raw.slice(0, calc.min(raw.len(), count)).map(resolve)
  let pad = if widths.len() > 0 { widths.last() } else { zero }
  widths + (pad,) * calc.max(count - widths.len(), 0)
}
// Tag each cell with its group id (0 for body; distinct positive ids for each
// table.header / table.footer) so groups own contiguous exclusive rows cleanly.
#let table-entries(children, gid: 0, next-gid: 1) = {
  let out = ()
  let ng = next-gid
  for child in children {
    if child.func() in (table.header, table.footer) {
      let (sub, ng2) = table-entries(child.children, gid: ng, next-gid: ng + 1)
      if sub.len() == 0 {
        out.push((gid: ng, cell: none))
      } else {
        out += sub
      }
      ng = ng2
    } else if child.func() not in (table.hline, table.vline) {
      out.push((gid: gid, cell: child))
    }
  }
  (out, ng)
}
// Cap overflowing `auto` tracks in mixed `auto`+`fr` tables (including multi-column
// auto and fr spans) and return resolved tracks plus measured column widths.
#let resolve-mixed-columns(it, columns, gutters, table-inset, default-x, available) = {
  let ncols = columns.len()
  let (fixed-sum, auto-count, fr-count, fr-total) = (zero, 0, 0, 0.0)
  for track in columns {
    let fixed = fixed-track(track, available)
    if fixed != none {
      fixed-sum += fixed
    } else if type(track) == fraction {
      fr-count += 1
      fr-total += track / 1fr
    } else { auto-count += 1 }
  }
  if auto-count == 0 or fr-total <= 0 { return (columns: columns, nat: none) }
  let rem = calc.max(zero, available - fixed-sum - gutters.sum(default: zero))
  let nat = (zero,) * ncols
  let min-w = (zero,) * ncols
  let fr-span-need = zero
  let occupied = ()
  let row-owner = (:)
  let group-bounds = (:)
  let (row, col) = (0, 0)
  let row-blocked(owners, ry, gid) = {
    let owner = owners.at(str(ry), default: none)
    owner != none and owner != gid
  }
  for entry in table-entries(it.children).first() {
    let gid = entry.gid
    let cell = entry.cell
    if cell == none {
      let ey = row
      while row-blocked(row-owner, ey, gid) or occupied.any(p => p.first() == ey) {
        ey += 1
      }
      row-owner.insert(str(ey), gid)
      row = ey + 1
      col = 0
      continue
    }
    let is-cell = cell.func() == table.cell
    let has-x = is-cell and cell.has("x") and cell.x != auto
    let has-y = is-cell and cell.has("y") and cell.y != auto
    let (x, y) = if has-x and has-y {
      (cell.x, cell.y)
    } else if has-x {
      let ey = 0
      while row-blocked(row-owner, ey, gid) or (ey, cell.x) in occupied { ey += 1 }
      (cell.x, ey)
    } else if has-y {
      let ex = 0
      while ex < ncols and (cell.y, ex) in occupied { ex += 1 }
      (calc.min(ex, ncols - 1), cell.y)
    } else {
      while row-blocked(row-owner, row, gid) or (row, col) in occupied {
        if row-blocked(row-owner, row, gid) {
          col = 0
          row += 1
        } else {
          col += 1
          if col >= ncols { col = 0; row += 1 }
        }
      }
      (col, row)
    }
    let cspan = if is-cell { calc.min(cell.at("colspan", default: 1), ncols - x) } else { 1 }
    let rspan = if is-cell { cell.at("rowspan", default: 1) } else { 1 }
    if gid > 0 {
      let gkey = str(gid)
      let prev = group-bounds.at(gkey, default: (y, y + rspan - 1))
      let lo = calc.min(prev.first(), y)
      let hi = calc.max(prev.last(), y + rspan - 1)
      group-bounds.insert(gkey, (lo, hi))
      for ry in range(lo, hi + 1) { row-owner.insert(str(ry), gid) }
    } else {
      for dy in range(rspan) {
        let rk = str(y + dy)
        if rk not in row-owner { row-owner.insert(rk, gid) }
      }
    }
    for dy in range(rspan) { for dx in range(cspan) { occupied.push((y + dy, x + dx)) } }
    let body = if is-cell { cell.body } else { cell }
    let cell-inset = if is-cell and cell.has("inset") { cell.inset } else { auto }
    let cell-x = cell-horiz-inset(table-inset, cell-inset, x, y, default-x, available)
    let floor-w = min-fixed-width(body)
    let w = calc.max(
      safe-measure({ show footnote: none; body }).width, floor-w,
    ) + cell-x
    if cspan == 1 {
      nat.at(x) = calc.max(nat.at(x), w)
      if floor-w > zero { min-w.at(x) = calc.max(min-w.at(x), floor-w + cell-x) }
    } else {
      let span-tracks = columns.slice(x, x + cspan)
      let span-g = gutters.slice(x, x + cspan - 1).sum(default: zero)
      if span-tracks.all(t => type(t) == fraction and t > 0fr) {
        let span-f = span-tracks.map(t => t / 1fr).sum()
        fr-span-need = calc.max(fr-span-need, calc.max(zero, w - span-g) * (fr-total / span-f))
      } else {
        let span-fixed = span-tracks.map(t => {
          let f = fixed-track(t, available)
          if f == none { zero } else { f }
        }).sum(default: zero)
        let auto-idx = range(x, x + cspan).filter(j => {
          let t = columns.at(j)
          fixed-track(t, available) == none and type(t) != fraction
        })
        if auto-idx.len() > 0 {
          let each = calc.max(zero, w - span-g - span-fixed) / auto-idx.len()
          for j in auto-idx { nat.at(j) = calc.max(nat.at(j), each) }
          if floor-w > zero {
            let each-min = calc.max(zero, floor-w + cell-x - span-g - span-fixed) / auto-idx.len()
            for j in auto-idx { min-w.at(j) = calc.max(min-w.at(j), each-min) }
          }
        }
      }
    }
    if not has-x and not has-y {
      col = x + cspan
      if col >= ncols { col = 0; row += 1 }
    }
  }
  let (fr-nat, auto-sum) = (fr-span-need, zero)
  for (j, track) in columns.enumerate() {
    if type(track) == fraction and track > 0fr {
      fr-nat = calc.max(fr-nat, nat.at(j) * (fr-total / (track / 1fr)))
    } else if fixed-track(track, available) == none { auto-sum += nat.at(j) }
  }
  if auto-sum + fr-nat <= rem { return (columns: columns, nat: nat) }
  let fr-reserve = calc.min(fr-nat, rem * fr-count / (auto-count + fr-count))
  let floors = columns.enumerate().map(((j, track)) => {
    let is-auto = fixed-track(track, available) == none and type(track) != fraction
    if is-auto { calc.min(nat.at(j), min-w.at(j)) } else { zero }
  })
  let floor-sum = floors.sum(default: zero)
  let max-auto = calc.max(min-cell-budget * auto-count, rem - min-cell-budget * fr-count)
  let auto-pool = calc.min(max-auto, calc.max(rem - fr-reserve, floor-sum))
  let base = if floor-sum > auto-pool and floor-sum > zero {
    floors.map(f => f * (auto-pool / floor-sum))
  } else { floors }
  let extra = calc.max(zero, auto-pool - base.sum(default: zero))
  let extra-share = extra / auto-count
  let (used-small, wide-count) = (zero, 0)
  for (j, track) in columns.enumerate() {
    if fixed-track(track, available) == none and type(track) != fraction {
      let need = calc.max(zero, nat.at(j) - base.at(j))
      if need <= extra-share { used-small += need } else { wide-count += 1 }
    }
  }
  let wide-extra = if wide-count > 0 {
    calc.max(zero, (extra - used-small) / wide-count)
  } else { extra-share }
  let resolved = columns.enumerate().map(((j, track)) => {
    let is-auto = fixed-track(track, available) == none and type(track) != fraction
    if is-auto and nat.at(j) > base.at(j) + extra-share {
      calc.max(min-cell-budget, base.at(j) + wide-extra)
    } else { track }
  })
  (columns: resolved, nat: nat)
}
// Width needed by explicit fixed column tracks and gutters alone.
#let fixed-width(it, available) = {
  let columns = table-columns(it)
  let gutters = padded-gutters(it, columns.len(), available)
  let fixed = columns.map(track => {
    let value = fixed-track(track, available)
    if value == none { zero } else { value }
  })
  (fixed + gutters).sum(default: zero)
}
// Per-column track budgets, allocating fr tracks strictly proportionally (fr / fr-total)
// after subtracting fixed tracks, gutters, and any remaining auto columns.
#let column-plan(columns, nat, gutters, table-inset, default-x, available) = {
  let ncols = columns.len()
  let gutter-sum = gutters.sum(default: zero)
  let (fixed-sum, auto-count, fr-total) = (zero, 0, 0.0)
  for track in columns {
    let fixed = fixed-track(track, available)
    if fixed != none {
      fixed-sum += fixed
    } else if type(track) == fraction {
      fr-total += track / 1fr
    } else {
      auto-count += 1
    }
  }
  let rem = calc.max(zero, available - fixed-sum - gutter-sum)
  let auto-used = if nat != none {
    columns.enumerate().map(((j, track)) => {
      if fixed-track(track, available) == none and type(track) != fraction {
        nat.at(j)
      } else { zero }
    }).sum(default: zero)
  } else { zero }
  let fr-pool = calc.max(zero, rem - auto-used)
  let widths = columns.enumerate().map(((j, track)) => {
    let fixed = fixed-track(track, available)
    if fixed != none {
      fixed
    } else if type(track) == fraction and fr-total > 0 {
      fr-pool * ((track / 1fr) / fr-total)
    } else if nat != none {
      calc.min(nat.at(j), rem)
    } else {
      rem / calc.max(1, auto-count)
    }
  })
  (
    ncols: ncols, widths: widths, gutters: gutters,
    table-inset: table-inset, default-x: default-x, available: available,
  )
}
