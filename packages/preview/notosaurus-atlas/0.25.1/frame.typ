// The map's frame: the box it shows (asked, or around what it shows), the room its names
// take, its projection, its clip, its page, the outlines it draws.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *
#import "find.typ": *

// A frame asked (a continent, a part of the world, a country, a region, a sea): its boxes, it
// alone, whatever else is drawn (an empire's lands in Africa framed on Africa, the rest cut)
#let asked-frame(m, frame) = {
  let (past, about, ..) = m
  let atlas = atlas-of()
  let all = (m.states)()
  let asked = if type(frame) == str { (frame,) } else { frame }
  let (reliefs-all, waters-all) = (places-file("reliefs.cbor"), places-file("waters.cbor"))
  asked.map(name => {
    let key = fold(name)
    let code = country-code(name, all: all)
    // (a region of the map's own countries before a country elsewhere of its name: Georgia,
    // the state, on a map of the United States)
    let own = if past or (code != none and code in about) { none } else { region-of(name, about) }
    if own != none { return region((at: own)).b }
    if code != none { return all.at(code).f }
    let found = reliefs-all.filter(x => key in x.k) + waters-all.filter(x => key in x.k)
    let r = if past or found.len() > 0 { none } else { region-of(name, about) }
    if r != none { return region((at: r)).b }
    // (a part of the world: its countries, today's, as when shown, Russia cut to its part
    // nearest the others)
    let part = if found.len() == 0 { area-codes(name) } else { none }
    if part != none { return union(trimmed(part.map(c => atlas.countries.at(c).f), false)) }
    if found.len() == 0 {
      panic("no place called \"" + name + "\" to frame the map on (a continent or a part of one, a country, a region of a country shown, a sea): another, or leave the frame out")
    }
    found.sorted(key: x => -size(x.b)).first().b
  })
}

// The frame's boxes: the countries, regions, groups and cities asked; else the rivers, reliefs
// and waters (an ocean only when nothing smaller is); a frame asked alone: (boxes, framed)
#let frame-boxes(m, frame) = {
  let (shown, areas, towns, sets, grouped, group-areas, zone-sets, zone-areas, zone-towns, traced, trips, arrows,
    lines, lands, seas, s, ..) = m
  let all = (m.states)()
  let boxes = shown.map(code => all.at(code).f) + areas.map(a => region(a).b)
  let points = towns.map(t => (t.city.x, t.city.y, t.city.x, t.city.y))
  // (with groups, the cities weighed with the areas, as ever; shown countries alone weighed
  // against each other only: a country is never cut to its cities)
  let weighed = sets.len() > 0 or shown.len() + areas.len() > 1
  if sets.len() > 0 {
    boxes += points
    boxes += grouped.filter(code => code not in shown).map(code => all.at(code).f)
    boxes += group-areas.map(a => region(a).b)
  }
  if weighed { boxes = trimmed(boxes, sets.len() > 0) }
  if sets.len() == 0 { boxes += points }
  // Zones framed whole
  for (z, (zas, zts)) in zone-sets.zip(zone-areas.zip(zone-towns)) {
    boxes += z.countries.map(code => all.at(code).f) + zas.map(a => region(a).b)
    boxes += zts.map(c => (c.x, c.y, c.x, c.y))
    boxes += z.around.map(((x, y)) => (x, y, x, y))
    boxes += z.shape.map(polygon => bounds(polygon))
  }
  // Every line framed whole
  for l in traced { boxes += l.at.map(((x, y)) => (x, y, x, y)) }
  // Every route's way and every flow's ends framed
  for t in trips {
    let (xs, ys) = (t.way.map(p => p.at(0)), t.way.map(p => p.at(1)))
    boxes.push((calc.min(..xs), calc.min(..ys), calc.max(..xs), calc.max(..ys)))
  }
  for f in arrows {
    for (x, y) in (f.from.at, f.to.at) { boxes.push((x, y, x, y)) }
    // A region's places whole (a country's main part)
    for p in (f.from, f.to).filter(s => s.name != none).map(s => s.places).join(default: ()) {
      boxes.push(if p.kind == "country" { p.f } else { (..p.xy, ..p.xy) })
    }
  }
  if boxes.len() == 0 { boxes = lines.map(l => l.item.b) + lands.map(l => l.item.b) }
  if boxes.len() == 0 {
    let small = seas.filter(w => calc.max(w.item.b.at(2) - w.item.b.at(0), w.item.b.at(3) - w.item.b.at(1)) <= 30 * s)
    boxes = (if small.len() > 0 { small } else { seas }).map(w => w.item.b)
  }
  let framed = frame != none
  if framed {
    boxes = asked-frame(m, frame)
  }
  if boxes.len() == 0 { panic("a map shows at least one country, city, region, group, zone, route, flow, river, relief, water, point or line") }
  (boxes: boxes, framed: framed)
}

// The frame's extent: (boxes: with a place for each river's, relief's or water's name, k: a
// longitude's shortening, cx, cy: its middle, w, h: its size, in the atlas's units)
#let frame-extent(m, least) = {
  let (boxes, framed, seas, lands, lines, moving, s, ..) = m
  // A river, relief or water asked has a place for its name in the frame: the nearest one
  // added when it has none (the Atlantic beside France)
  let around = (
    calc.min(..boxes.map(b => b.at(0))), calc.min(..boxes.map(b => b.at(1))),
    calc.max(..boxes.map(b => b.at(2))), calc.max(..boxes.map(b => b.at(3))),
  )
  let (mx, my) = ((around.at(0) + around.at(2)) / 2, (around.at(1) + around.at(3)) / 2)
  let within((x, y)) = x >= around.at(0) and x <= around.at(2) and y >= around.at(1) and y <= around.at(3)
  let candidates = seas.map(w => w.item.at) + lands.map(l => l.item.at) + lines.map(l => l.item.l.flatten().chunks(2))
  for places in if framed { () } else { candidates } {
    if places.len() > 0 and not places.any(within) {
      let (x, y) = places.sorted(key: ((x, y)) => calc.abs(x - mx) + calc.abs(y - my)).first()
      boxes.push((x, y, x, y))
    }
  }
  let xs = boxes.map(b => b.at(0)) + boxes.map(b => b.at(2))
  let ys = boxes.map(b => b.at(1)) + boxes.map(b => b.at(3))
  // Equirectangular around the frame's middle latitude: true enough for a country
  let k = calc.cos((calc.min(..ys) + calc.max(..ys)) / 2 / s * 1deg)
  // With routes or flows, the world's smallest part holding them (across the 180th meridian
  // when it is: the Pacific's middle); without, that part too when it is narrower than from
  // the westmost to the eastmost (Fiji's islands, points on either side of the 180th meridian)
  let (x0, x1) = {
    let (a, b) = spread(boxes)
    if moving or b - a < calc.max(..xs) - calc.min(..xs) - s { (a * k, b * k) } else { (calc.min(..xs) * k, calc.max(..xs) * k) }
  }
  let (y0, y1) = (calc.min(..ys), calc.max(..ys))
  // Room around (a tenth, a few degrees at least: a city alone shows its region)
  let least = least * s
  let (cx, cy) = ((x0 + x1) / 2, (y0 + y1) / 2)
  let (w, h) = (calc.max(x1 - x0, least) * 1.2, calc.max(y1 - y0, least) * 1.2)
  // Neither a strip nor a band: a long country (Chile) shows its neighbours, its names fit
  let (w, h) = (calc.max(w, h * 0.75), calc.max(h, w * 0.55))
  // Never more than the world once
  let (w, h) = if moving { (calc.min(w, 360 * s * k), calc.min(h, 180 * s)) } else { (w, h) }
  (boxes: boxes, k: k, cx: cx, cy: cy, w: w, h: h)
}

// With routes and flows, the names of the places they pass whole within the frame: grown
// until each has room around its place (half its width each side, its height above and
// below), the scale found again each time
#let names-room(m, width, height) = {
  let (towns, trips, arrows, k, s, cx, cy, w, h, ..) = m
  let names = towns.filter(t => t.name != none).map(t => (t.city.x, t.city.y, t.name))
  names += trips.map(t => t.stops.zip(if t.by == "sea" { t.at } else { t.stops.map(p => p.xy) })
    .filter(((p, at)) => p.kind != "city" and at != none).map(((p, at)) => (..at, p.name))).join(default: ())
  names += arrows.map(f => (f.from, f.to).map(e => (..e.at, if e.name != none { e.name } else { e.places.first().name })))
    .join(default: ()).filter(n => towns.all(t => t.name != n.at(2)))
  let sizes = names.map(n => measure(text(8pt, n.at(2))))
  for _ in range(2) {
    let unit = calc.min(width / w, height / h)
    let (l, r, b, t) = (cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2)
    for ((x, y, _), m) in names.zip(sizes) {
      let x = x * k
      let x = x + calc.round((cx - x) / (360 * s * k)) * 360 * s * k  // the turn nearest the frame
      let (dx, dy) = ((m.width / 2 + 3pt) / unit, (m.height + 6pt) / unit)
      (l, r, b, t) = (calc.min(l, x - dx), calc.max(r, x + dx), calc.min(b, y - dy), calc.max(t, y + dy))
    }
    (cx, cy) = ((l + r) / 2, (b + t) / 2)
    (w, h) = (calc.min(r - l, 360 * s * k), calc.min(t - b, 180 * s))
  }
  (cx: cx, cy: cy, w: w, h: h)
}

// The projection: the scale (`unit`, a length per atlas unit) fitting the frame in width ×
// height, a point's place on the page (px, py; `flat` centred on a pole), the frame's box
// (left, right, `frame`), whether a point is in it (`inside`)
// Centred on a pole (the Arctic, Antarctica): azimuthal equidistant, a point as far from
// the middle as from the pole, in the direction of its longitude (Greenwich down for the
// north, up for the south); framed on what is shown, down to 50° of latitude at most
#let map-projection(m, width, height) = {
  let (boxes, pole, s, k, cx, cy, w, h, ..) = m
  let sign = if pole == "south" { -1 } else { 1 }
  let flat((x, y)) = {
    let (r, a) = (90 * s - sign * y, x / s * 1deg)
    (r * calc.sin(a), -sign * r * calc.cos(a))
  }
  // (a long side cut every degree first: a parallel, the 49th between the United States and
  // Canada, drawn as the arc it is)
  let curved(points, closed: true) = {
    let out = ()
    for (i, b) in points.enumerate() {
      if i > 0 or closed {
        let a = points.at(i - 1)
        let n = calc.ceil(calc.max(calc.abs(b.at(0) - a.at(0)), calc.abs(b.at(1) - a.at(1))) / s)
        for j in range(1, n) { out.push((a.at(0) + (b.at(0) - a.at(0)) * j / n, a.at(1) + (b.at(1) - a.at(1)) * j / n)) }
      }
      out.push(b)
    }
    out
  }
  let reach = if pole == none { 0 } else {
    calc.min(calc.max(..boxes.map(b => 90 * s - sign * (if sign > 0 { b.at(1) } else { b.at(3) }))), 40 * s)
  }
  if pole != none {
    // (each box's edges along its parallels, cut to that reach, as drawn)
    let points = boxes.map(b => range(13).map(i => b.at(0) + (b.at(2) - b.at(0)) * i / 12).map(x => (b.at(1), b.at(3))
      .map(y => (x, if sign > 0 { calc.max(y, 90 * s - reach) } else { calc.min(y, reach - 90 * s) })))).flatten().chunks(2)
      .map(flat)
    let (xs, ys) = (points.map(q => q.at(0)), points.map(q => q.at(1)))
    (cx, cy) = ((calc.min(..xs) + calc.max(..xs)) / 2, (calc.min(..ys) + calc.max(..ys)) / 2)
    (w, h) = ((calc.max(..xs) - calc.min(..xs)) * 1.1, (calc.max(..ys) - calc.min(..ys)) * 1.1)
    (w, h) = (calc.max(w, h * 0.75, 8 * s), calc.max(h, w * 0.55, 8 * s))
    k = 1
  }
  let unit = calc.min(width / w, height / h)  // a length per atlas unit
  let (bw, bh) = (w * unit, h * unit)
  let px(x) = (x * k - (cx - w / 2)) * unit
  let py(y) = ((cy + h / 2) - y) * unit
  let left = (cx - w / 2) / k
  let right = (cx + w / 2) / k
  let frame = (left, cy - h / 2, right, cy + h / 2)
  // (a point of the atlas within the frame: as drawn, when centred on a pole)
  let inside(q) = {
    let (x, y) = if pole == none { q } else { flat(q) }
    x >= left and x <= right and y >= cy - h / 2 and y <= cy + h / 2
  }
  (sign: sign, flat: flat, curved: curved, k: k, cx: cx, cy: cy, w: w, h: h, unit: unit, bw: bw, bh: bh, px: px,
    py: py, left: left, right: right, frame: frame, inside: inside)
}

// What outlines are drawn with: cut to the frame, a little beyond (fx0, fx1, fy0, fy1; clipped,
// runs), thinned, seen a turn east or west too (spans, moved), drawn (ring)
#let map-clip(m) = {
  let (pole, s, sign, flat, curved, cx, cy, w, h, k, unit, left, right, px, py, moving, ..) = m
  // A ring cut to the frame, a little beyond (Sutherland-Hodgman): what isn't seen isn't
  // drawn, the figure stays light
  let (fx0, fx1) = (left - (right - left) * 0.05, right + (right - left) * 0.05)
  let (fy0, fy1) = (cy - h * 0.55, cy + h * 0.55)
  let at-x(a, b, x) = (x, a.at(1) + (b.at(1) - a.at(1)) * (x - a.at(0)) / (b.at(0) - a.at(0)))
  let at-y(a, b, y) = (a.at(0) + (b.at(0) - a.at(0)) * (y - a.at(1)) / (b.at(1) - a.at(1)), y)
  // (a side of the frame: its axis, 0 x or 1 y, its bound, the side kept, low or high; the test
  // written in the loop, never a function called a point: Typst keeps some 300 bytes for each
  // call, a map's tens of thousands of points hundreds of megabytes)
  let cut(points, axis, bound, low) = {
    let out = ()
    for (i, b) in points.enumerate() {
      let a = points.at(i - 1)
      let (va, vb) = (a.at(axis), b.at(axis))
      let (in-a, in-b) = if low { (va >= bound, vb >= bound) } else { (va <= bound, vb <= bound) }
      if in-b {
        if not in-a { out.push(if axis == 0 { at-x(a, b, bound) } else { at-y(a, b, bound) }) }
        out.push(b)
      } else if in-a { out.push(if axis == 0 { at-x(a, b, bound) } else { at-y(a, b, bound) }) }
    }
    out
  }
  let clipped(points) = {
    let p = cut(points, 0, fx0, true)
    if p.len() > 0 { p = cut(p, 0, fx1, false) }
    if p.len() > 0 { p = cut(p, 1, fy0, true) }
    if p.len() > 0 { p = cut(p, 1, fy1, false) }
    p
  }
  // Points as drawn (thin), a square of the page `detail` wide its cell (a point by default)
  // (centred on a pole, every coast of the Arctic in the frame: a point and a half)
  let step = (if pole != none { 1.6 } else { 1 }) * m.at("detail", default: 1pt).abs / 1pt
  // (px and py written in the loop, as the projection writes them: no call a point)
  let (x0, y0) = (cx - w / 2, cy + h / 2)
  let thinned(points) = {
    let on-page = ()
    for q in points { on-page.push(((q.at(0) * k - x0) * unit, (y0 - q.at(1)) * unit)) }
    thin(on-page, step)
  }
  // A river's lines: the runs of points within the frame (a little beyond), one point past
  let runs(points) = {
    let out = ()
    let run = ()
    for (i, q) in points.enumerate() {
      let wide = q.at(0) >= fx0 and q.at(0) <= fx1 and q.at(1) >= fy0 and q.at(1) <= fy1
      if wide {
        if run.len() == 0 and i > 0 { run.push(points.at(i - 1)) }
        run.push(q)
      } else if run.len() > 0 {
        run.push(q)
        out.push(run)
        run = ()
      }
    }
    if run.len() > 0 { out.push(run) }
    out.filter(r => r.len() >= 2)
  }
  // With routes or flows, the world drawn round: what lies a turn east or west drawn there
  // too (Alaska beside Asia on a map of the Pacific)
  let full = 360 * s
  // (and on a frame across the 180th meridian: what lies beyond it drawn there, Fiji's east)
  let spans = if pole == none and (moving or left < -180 * s or right > 180 * s) { (0, full, -full) } else { (0,) }
  let moved(points, d) = if d == 0 { points } else {
    let out = ()
    for (x, y) in points { out.push((x + d, y)) }
    out
  }
  // (its sides but the seams, as lines: each run from one seam to the next)
  let unseamed(points, seam) = {
    let pieces = ((points.first(),),)
    for (a, b) in (..points, points.first()).windows(2) {
      if seam(a, b) { pieces.push((b,)) } else { pieces.last().push(b) }
    }
    // (the last run on into the first when the ring's start is no seam: one line, no break)
    if pieces.len() > 1 and pieces.last().len() >= 2 {
      pieces = (pieces.last() + pieces.first().slice(1), ..pieces.slice(1, -1))
    }
    pieces.filter(p => p.len() >= 2)
  }
  // A ring drawn: `cut` its shape's sides along the 180th meridian (meridian-sides of all its
  // rings; its own alone by default); `least`, the size on the page it is drawn from (a lake, a
  // land around: one too small to see left out, the figure light; a place asked always drawn)
  let ring(points, fill, stroke, b: none, cut: none, least: 0pt) = {
    let cut = if cut == none { meridian-sides((points,)) } else { cut }
    let seam(a, b) = seam-side(a, b, cut, sign: if pole == none { none } else { sign })
    // (a side on the meridian, or any on a map centred on a pole, asked whether a seam: the
    // test in the loop, no call a side)
    let seams = ()
    let (edge, near, n) = (180 * s, 0.01 * s, points.len())
    for i in range(n) {
      let (a, b) = (points.at(i), points.at(calc.rem(i + 1, n)))
      let both = calc.abs(calc.abs(a.at(0)) - edge) <= near and calc.abs(calc.abs(b.at(0)) - edge) <= near
      if (pole != none or both) and seam(a, b) { seams.push((a, b)) }
    }
    let seamed = stroke != none and seams.len() > 0
    let lines(runs-of, stroke) = for run in runs-of {
      let line = thinned(run)
      if line.len() >= 2 { place(curve(stroke: stroke, curve.move(line.first()), ..line.slice(1).map(curve.line))) }
    }
    // (its seams covered in its own colour: two parts of a land side by side, the page showed
    // through between them, a pale line down Chukotka; an opaque colour only, a tint left alone)
    let cover = if seams.len() > 0 and type(fill) == color and fill.components().last() == 100% {
      (paint: fill, thickness: 0.8pt)
    }
    // (its points on the page's plane, a copy moved by `d`: its sides cut to the frame)
    let on-plane(points, d) = if pole != none { runs(curved(points, closed: false).map(flat)) } else { runs(moved(points, d)) }
    // (a copy moved round the world drawn only where it meets the frame: on a world map
    // crossed by routes, each ring is worked out once, not three times)
    for d in if pole != none { (0,) } else { copies(b, spans, (fx0, fy0, fx1, fy1)) } {
      let kept = thinned(clipped(if pole != none { curved(points).map(flat) } else { moved(points, d) }))
      // (its size on the page, across: a ring smaller than `least` left out)
      let seen = least == 0pt or kept.len() >= 3 and {
        let (xs, ys) = (kept.map(p => p.at(0)).sorted(), kept.map(p => p.at(1)).sorted())
        xs.last() - xs.first() >= least or ys.last() - ys.first() >= least
      }
      if kept.len() >= 3 and seen {
        place(polygon(fill: fill, stroke: if seamed { none } else { stroke }, ..kept))
        if cover != none { for side in seams { lines(on-plane(side, d), cover) } }
        if seamed { for piece in unseamed(points, seam) { lines(on-plane(piece, d), stroke) } }
      }
    }
  }
  (fx0: fx0, fx1: fx1, fy0: fy0, fy1: fy1, clipped: clipped, thinned: thinned, runs: runs, full: full,
    spans: spans, moved: moved, ring: ring)
}

// The atlas's points on the page: (near-frame, seen-x, page, shape-page, place-of, river-place)
#let map-page(m) = {
  let (pole, s, sign, cx, cy, w, h, k, spans, fx0, fx1, fy0, fy1, flat, px, py, left, right, inside, moved, runs,
    ..) = m
  let near-frame(b) = if pole != none {
    // (centred on a pole: what comes within the frame's corners of it)
    90 * s - sign * (if sign > 0 { b.at(3) } else { b.at(1) }) <= calc.sqrt(calc.pow(calc.abs(cx) + w / 2, 2) + calc.pow(calc.abs(cy) + h / 2, 2))
  } else { spans.any(d => touches((b.at(0) + d, b.at(1), b.at(2) + d, b.at(3)), (fx0, fy0, fx1, fy1))) }
  // A point where it is seen (a turn east or west, with routes or flows)
  let seen-x(x) = if pole != none { x } else {
    let found = spans.map(d => x + d).find(x => x >= fx0 and x <= fx1)
    if found == none { x } else { found }
  }
  // A point of the atlas on the page
  let page((x, y)) = if pole != none { let (u, v) = flat((x, y)); (px(u), py(v)) } else { (px(seen-x(x)), py(y)) }
  // A shape's points on the page, all on one side of the world (the turn putting its middle
  // nearest the frame's): a line or an outline across the 180th meridian never split in two
  let shape-page(points) = if pole != none or points.len() == 0 { points.map(page) } else {
    let xs = points.map(q => q.at(0))
    let mid = (calc.min(..xs) + calc.max(..xs)) / 2
    let d = spans.sorted(key: d => calc.abs(mid + d - (left + right) / 2)).first()
    points.map(((x, y)) => (px(x + d), py(y)))
  }
  // Where a name goes: a region's, relief's or water's first place in the frame; a river's
  // middle point within it
  let place-of(item) = {
    let found = spans.map(d => moved(item.at, d)).join().filter(inside)
    // (the one nearest the frame's middle)
    let off(q) = {
      let (x, y) = if pole != none { flat(q) } else { (q.at(0) * k, q.at(1)) }
      calc.abs(x - cx) / w + calc.abs(y - cy) / h
    }
    if found.len() == 0 { none } else { found.sorted(key: off).first() }
  }
  let river-place(item) = {
    let pts = if pole != none { item.l.join().filter(inside) } else {
      spans.map(d => item.l.map(p => runs(moved(p, d)))).join().flatten().chunks(2).filter(inside)
    }
    if pts.len() == 0 { none } else { pts.at(calc.div-euclid(pts.len(), 2)) }
  }
  (near-frame: near-frame, seen-x: seen-x, page: page, shape-page: shape-page, place-of: place-of,
    river-place: river-place)
}

// The countries' outlines as drawn (coarse, outline, drawn-of), the countries around
// (`others`: their codes), a past state's approximate borders (approximate, dashed)
#let map-outlines(m) = {
  let (pole, fx0, fx1, s, past, year, areas, group-areas, about, near-frame, runs, flat, spans, moved, thinned,
    ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
  // A country's outline at the frame's scale: on a wide frame (a continent or more), its
  // coarse one ("q": simplified for a world map, its specks left out), the same borders as
  // its neighbours'; its full one else (a country, a region, an inset)
  let coarse = pole != none or fx1 - fx0 >= COARSE * s
  let coarse-of = if coarse { coarse-outlines(year, history) } else { (:) }
  // (a country whose regions are drawn: the outline they make, their edges' own points; its
  // own, another source's coarser line, ran beside them, the regions over it here and there)
  let regioned = if past or coarse { () } else { (areas + group-areas).map(a => a.at.code).dedup() }
  let outline(code) = {
    let own = if code in regioned { regions-file(code).outline } else { () }
    if own.len() > 0 { own } else { coarse-of.at(code, default: all.at(code).r) }
  }
  // A country as the map draws it: its outline without its own copy of a far part the atlas
  // has as a place of its own (France's La Réunion, Portugal's Azores: Natural Earth's
  // countries hold them, coarse), and those parts on their own outline instead, in its style:
  // each such island drawn once, on its finer outline, whatever the map (today's only)
  let parts-of = if past { (:) } else {
    let found = (:)
    for (code, c) in all.pairs().filter(((_, c)) => "t" in c and "o" in c) {
      found.insert(c.o, found.at(c.o, default: ()) + (code,))
    }
    found
  }
  let drawn-of(code) = {
    let parts = parts-of.at(code, default: ())
    if parts.len() == 0 { return outline(code) }
    without-copies(outline(code), parts.map(p => all.at(p).b)) + parts.map(outline).join(default: ())
  }
  // (a country's far part drawn with it: its rings are its country's)
  let others = all.pairs().filter(((code, c)) => code not in about and "t" not in c and near-frame(c.b))
    .map(((code, _)) => code)
  // A past state whose borders are approximate ("a": made of today's divisions, the history's
  // tools/atlas-past-fills.json): the part of its outline they make ("l": not its coast, nor a
  // border of a state known) drawn dashed over its outline, over a line of its own colour that
  // hides it there; the legend says so
  let approximate(code) = all.at(code).at("a", default: 0) == 1
  let dashed(code, fill, thickness, paint) = {
    let lines = all.at(code).at("l", default: ())
    let all-runs = if pole != none { lines.map(p => runs(p.map(flat))).join(default: ()) } else {
      spans.map(d => lines.map(p => runs(moved(p, d)))).join().join(default: ())
    }
    for run in all-runs {
      let kept = thinned(run)
      if kept.len() >= 2 {
        let path = (curve.move(kept.first()), ..kept.slice(1).map(curve.line))
        if fill != none { place(curve(stroke: (paint: fill, thickness: thickness * 3, cap: "round"), ..path)) }
        place(curve(stroke: (paint: paint, thickness: thickness, dash: "dashed"), ..path))
      }
    }
  }
  (coarse: coarse, outline: outline, drawn-of: drawn-of, others: others, approximate: approximate, dashed: dashed)
}
