// Around the map and beside it: its icons, the cities' populations, the locator map, the
// grid's labels, the north arrow, the scale, the legend.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *
#import "find.typ": *
#import "read.typ": *
#import "draw.typ": elevation-tints, elevation-file, ice-seen, ICE

// An icon of the map's own, by a word naming it (any case; hyphens as spaces): one colour on a
// white halo (seen on any map's colours), `size` square; a word naming none refused, said
// (icon-lookup, read.typ's)
#let atlas-icon(word, size: 10pt) = {
  let name = sure(icon-lookup(word))
  let d = map-icons.icons.at(name)
  let halo = "<path d='" + d + "' fill='#ffffff' stroke='#ffffff' stroke-width='2.4' stroke-linejoin='round'/>"
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='-1.5 -1.5 18 18'>" + halo + "<path d='" + d + "' fill='#262626'/></svg>"
  image(bytes(svg), format: "svg", width: size, height: size)
}

// The atlas's populations of cities, by their names (as `cities` takes them: "Tripoli, Libya"
// for one of several), for `circles`' values: each its urban area's, in millions, rounded to a tenth
// (0.1 at least). Natural Earth's POP_MAX (populated places, 5.1.2): for the some 500 largest
// urban areas, the UN's World Urbanization Prospects (2007 revision) estimate as Natural Earth
// took it in 2010; for the others, LandScan's of the same years. Circa 2010, then: write
// another source's numbers when the map needs today's.
#let population(..names) = {
  if names.named().len() > 0 { panic("population takes cities' names: population(\"Tokyo\", \"Delhi\")") }
  names.pos().map(name => {
    if type(name) != str { panic("population takes cities' names, not " + repr(name)) }
    // (a name cities of several countries share: population() knows no map's countries, so
    // it never picks one; "Name, CC" names the one meant, and the map draws that one, the
    // same city whose number it is)
    let (bare, code) = qualified(name)
    if code == none {
      let key = fold(bare)
      let homes = ()
      for i in city-keys().at(key, default: ()) { homes.push(atlas().cities.at(i).c) }
      homes = homes.dedup()
      if homes.len() > 1 {
        panic("several cities called \"" + name + "\" in the atlas: population needs the one meant, " + homes.map(h => "\"" + bare + ", " + short-code(h) + "\"").join(" or ") + " (written so in circles' values, the map draws that one)")
      }
    }
    let c = find-city(name, ())
    (name, calc.max(0.1, calc.round(c.p / 1000000, digits: 1)))
  }).to-dict()
}

// A locator map: where a map lies, the world or its part around the map's frame (`frame`: its
// box in the atlas's units, as the map cut it), today's land grey, the frame's rectangle in
// red (a dot when too small to see), `width` wide. Its extent: six times the frame's, 40° of
// longitude at least, the frame in its middle; the world beyond 120° (a continent's map)
#let LOCATOR-RED = rgb("#d62f2f")

#let locator-map(frame, width) = {
  let s = atlas-scale
  let (x0, y0, x1, y1) = frame
  let (cx, cy) = ((x0 + x1) / 2, (y0 + y1) / 2)
  // (its own projection: equirectangular around its middle latitude, as a map's; the world's
  // plain, its poles' empty bands left out)
  let world = (x1 - x0) * 6 >= 120 * s
  let (l, b, r, t, k) = if world { (-180 * s, -58 * s, 180 * s, 84 * s, 1) } else {
    let k = calc.cos(cy / s * 1deg)
    let w = calc.max((x1 - x0) * 6, 40 * s)
    let h = calc.max((y1 - y0) * 6, w * k * 0.7)
    let (b, t) = (calc.max(cy - h / 2, -LAT-MOST * s), calc.min(cy + h / 2, LAT-MOST * s))
    (cx - w / 2, b, cx + w / 2, t, k)
  }
  let unit = width / ((r - l) * k)
  let height = (t - b) * unit
  let at((x, y)) = ((x - l) * k * unit, (t - y) * unit)
  box(width: width, height: height, clip: true, fill: rgb("#dbe9f6"), stroke: 0.6pt + luma(90), canvas({
    for (code, c) in atlas().countries {
      if "t" in c or not touches(c.b, (l, b, r, t)) { continue }
      for ring in country-outline(code, none, none) {
        // (a point less than half a point from the last kept skipped: a locator is small)
        let kept = ()
        for q in points-of(ring) {
          let (x, y) = at(q)
          if kept.len() == 0 or calc.abs((x - kept.last().at(0)) / 1pt) + calc.abs((y - kept.last().at(1)) / 1pt) >= 0.5 {
            kept.push((x, y))
          }
        }
        if kept.len() >= 3 { place(polygon(fill: luma(200), stroke: none, ..kept)) }
      }
    }
    let (a, z) = (at((x0, y1)), at((x1, y0)))
    if z.at(0) - a.at(0) < 4pt and z.at(1) - a.at(1) < 4pt {
      let (mx, my) = ((a.at(0) + z.at(0)) / 2, (a.at(1) + z.at(1)) / 2)
      place(dx: mx - 2pt, dy: my - 2pt, circle(radius: 2pt, fill: LOCATOR-RED, stroke: 0.5pt + white))
    } else {
      place(dx: a.at(0), dy: a.at(1), rect(width: z.at(0) - a.at(0), height: z.at(1) - a.at(1),
        stroke: 1pt + LOCATOR-RED))
    }
  }))
}

// The atlas's rings (or lines; by delta read back) on the page as drawn, all at once: on a curved projection, through
// its plane (the geometry plugin's, `plane-pages`); and boxes of the atlas's on the page, each
// around its corners as drawn. The locator's corner and the zoom insets' both by these: what they
// keep clear is where the map draws it. Not map-page's `pages`, each point where it is seen (a
// turn east or west: seen-x): a ring across the 180th meridian would have its points on both
// edges of the page, its sides across it, and a corner within it
#let page-rings(m, rings) = {
  let (plane, plane-pages, px, py, ..) = m
  each-through(if plane { plane-pages } else { points => points.map(((x, y)) => (px(x), py(y))) }, rings.map(points-of))
}
#let page-boxes(m, boxes) = page-rings(m, boxes.map(b => ((b.at(0), b.at(1)), (b.at(0), b.at(3)), (b.at(2), b.at(1)),
  (b.at(2), b.at(3))))).map(corners => {
  let (xs, ys) = (corners.map(q => q.at(0)), corners.map(q => q.at(1)))
  (calc.min(..xs), calc.min(..ys), calc.max(..xs), calc.max(..ys))
})

// The locator in the corner the map needs least: the one covering the fewest names and dots,
// then the least of the regions and groups asked, then the least of the countries shown's
// land (top right, bottom right, top left, bottom left on a tie); none centred on a pole
#let add-locator(drawn, m) = {
  let (frame, bw, bh, areas, group-areas, sets, shown, year, placed, marks, ..) = m
  let (states, history) = (m.states, (m.borders)())
  let small = locator-map(frame, calc.min(bw, bh) * 0.3)
  let (lw, lh) = { let size = measure(small); (size.width, size.height) }
  let pad = 4pt
  let corners = ((bw - lw - pad, pad), (bw - lw - pad, bh - lh - pad), (pad, pad), (pad, bh - lh - pad))
  let overlap(a, b) = calc.max(0pt, calc.min(a.at(2), b.at(2)) - calc.max(a.at(0), b.at(0))) / 1pt * calc.max(0pt, calc.min(a.at(3), b.at(3)) - calc.max(a.at(1), b.at(1))) / 1pt
  let picked = page-boxes(m, (areas + group-areas).map(a => region(a).b) + sets.map(g => g.countries).join(default: ()).map(code => states().at(code).f))
  // (the countries shown's land: their coarse outlines on the page, in points; each corner's
  // points on it, all the corners' at once)
  let lands = page-rings(m, shown.map(code => country-outline(code, year, history)).join(default: ()))
    .map(ring => ring.map(q => q.map(v => v / 1pt)))
  let samples = corners.map(((x, y)) => range(5).map(i => range(4).map(j => ((x + lw * (i + 0.5) / 5) / 1pt,
    (y + lh * (j + 0.5) / 4) / 1pt))).join())
  let on-land = each-through(points => within-rings(lands, points), samples).map(on => on.filter(v => v).len())
  let cost(((x, y), on)) = {
    let here = (x - pad, y - pad, x + lw + pad, y + lh + pad)
    let names = placed.filter(((at, _, _, (w, h))) => overlap(here, (at.at(0), at.at(1), at.at(0) + w, at.at(1) + h)) > 0).len()
    let dots = marks.filter(((mx, my)) => mx >= here.at(0) and mx <= here.at(2) and my >= here.at(1) and my <= here.at(3)).len()
    (names + dots, picked.map(c => overlap(here, c)).sum(default: 0), on)
  }
  let (x, y) = corners.zip(on-land).sorted(key: cost).first().first()
  box(width: bw, height: bh, canvas({ place(top, drawn); place(top, dx: x, dy: y, small) }))
}

// The zoom insets in the map's corners (`sizes`, each's), when each hides nothing of what it is
// about: no name, no mark, no zoom's rectangle, no region or group asked, none of the countries
// shown's land (Sardinia's south under Campania's inset: no), the sea and the land around only
// (top right, bottom right, top left, bottom left), each its own corner; none when one finds no
// corner (all under the map)
#let zoom-corners(m, sizes) = {
  let (bw, bh, areas, group-areas, sets, shown, year, placed, marks, zoom-frames, ..) = m
  let (states, history) = (m.states, (m.borders)())
  let pad = 4pt
  let overlap(a, b) = calc.max(0pt, calc.min(a.at(2), b.at(2)) - calc.max(a.at(0), b.at(0))) / 1pt * calc.max(0pt, calc.min(a.at(3), b.at(3)) - calc.max(a.at(1), b.at(1))) / 1pt
  // (rings of the atlas on the page, in points)
  let in-points(rings) = page-rings(m, rings).map(ring => ring.map(q => q.map(v => v / 1pt)))
  let taken = placed.map(((at, _, _, (w, h))) => (at.at(0), at.at(1), at.at(0) + w, at.at(1) + h))
  taken += marks.map(((x, y)) => (x - 3pt, y - 3pt, x + 3pt, y + 3pt))
  taken += zoom-frames.map(((x, y, w, h)) => (x, y, x + w, y + h))
  taken += page-boxes(m, (areas + group-areas).map(a => region(a).b) + sets.map(g => g.countries).join(default: ()).map(code => states().at(code).f))
  let lands = in-points(shown.map(code => country-outline(code, year, history)).join(default: ()))
  // What the map was asked to show besides its land, never hidden under an inset: its zones
  // (their outlines, by shape, around, countries or regions, and the cities they span: a point
  // of theirs in a corner, or the corner on them), its lines and rivers (a point of theirs, or
  // of a side, in it), its waters and reliefs (more than half of them under it). An inset hid a
  // zone of one's own whole, its legend left naming nothing seen
  let (zone-sets, zone-areas, zone-towns) = (m.at("zone-sets", default: ()), m.at("zone-areas", default: ()), m.at("zone-towns", default: ()))
  let zones = in-points(zone-sets.zip(zone-areas).map(((z, zas)) => (z.shape.map(polygon => polygon.first())
    + (if z.around.len() >= 3 { (z.around,) } else { () })
    + z.countries.map(code => country-outline(code, year, history)).join(default: ())
    + zas.map(a => region(a).r).join(default: ()))).join(default: ())
    + zone-towns.join(default: ()).map(c => ((c.x, c.y),)))
  // (a side's points every few points along it: a long one crossing a corner, its ends outside)
  let along(line) = line.windows(2).map(((a, b)) => range(4).map(t => (a.at(0) + (b.at(0) - a.at(0)) * t / 4,
    a.at(1) + (b.at(1) - a.at(1)) * t / 4))).join(default: ()) + line.slice(-1)
  let strokes = m.at("traced-at", default: ()).map(line => along(line.map(((x, y)) => (x / 1pt, y / 1pt))))
  strokes += in-points(m.at("lines", default: ()).map(l => l.item.l).join(default: ())).map(along)
  let areas-asked = page-boxes(m, (m.at("seas", default: ()) + m.at("lands", default: ())).filter(w => w.item.at("r", default: ()).len() > 0)
    .map(w => w.item.b))
  // (each inset's corners, and each corner's middle within the zones and on the land: all of them
  // at once, the geometry plugin given the rings once)
  let corners-of((w, h)) = ((bw - w - pad, pad), (bw - w - pad, bh - h - pad), (pad, pad), (pad, bh - h - pad))
  let middles = sizes.map(size => corners-of((size.width, size.height)).map(((x, y)) => (
    ((x - pad) / 1pt + (x + size.width + pad) / 1pt) / 2, ((y - pad) / 1pt + (y + size.height + pad) / 1pt) / 2)))
  let zone-rings = zones.filter(ring => ring.len() >= 3)
  let (in-zones, on-land) = (each-through(points => within-rings(zone-rings, points), middles),
    each-through(points => within-rings(lands, points), middles))
  let used = ()
  for (k, size) in sizes.enumerate() {
    let (w, h) = (size.width, size.height)
    let corners = corners-of((w, h)).zip(in-zones.at(k), on-land.at(k)).filter(((c, ..)) => c not in used)
    let free = corners.filter((((x, y), ..)) => w + 2 * pad <= bw and h + 2 * pad <= bh
      and taken.all(t => overlap((x - pad, y - pad, x + w + pad, y + h + pad), t) == 0)).map((((x, y), in-zone, landed)) => {
      // (a point of their outlines within it, or its middle on their land)
      let (x0, y0, x1, y1) = ((x - pad) / 1pt, (y - pad) / 1pt, (x + w + pad) / 1pt, (y + h + pad) / 1pt)
      let within((qx, qy)) = qx >= x0 and qx <= x1 and qy >= y0 and qy <= y1
      let edge = lands.any(ring => ring.any(within))
      let asked = (zones.any(ring => ring.any(within)) or in-zone
        or strokes.any(line => line.any(within))
        or areas-asked.any(b => {
          let size = (b.at(2) - b.at(0)) / 1pt * (b.at(3) - b.at(1)) / 1pt
          size > 0 and overlap((x - pad, y - pad, x + w + pad, y + h + pad), b) > size / 2
        }))
      (x, y, edge or asked or landed)
    }).filter(c => not c.at(2))
    if free.len() == 0 { return none }
    let corner = free.first().slice(0, 2)
    used.push(corner)
    taken.push((corner.at(0), corner.at(1), corner.at(0) + w, corner.at(1) + h))
  }
  used
}

// Two thin lines from a zoom's rectangle on the map to its inset in a corner of it: between
// their corners of one side (top left to top left…), the two crossing neither (their outer
// sides), those over the fewest names first
#let zoom-leads(frame, inset, placed) = {
  let corners((x, y, w, h)) = ((x, y), (x + w, y), (x, y + h), (x + w, y + h))
  let inside((qx, qy), (x, y, w, h)) = qx > x + 0.5pt and qx < x + w - 0.5pt and qy > y + 0.5pt and qy < y + h - 0.5pt
  let along((a, b)) = range(1, 20).map(t => (a.at(0) + (b.at(0) - a.at(0)) * t / 20, a.at(1) + (b.at(1) - a.at(1)) * t / 20))
  let outer = corners(frame).zip(corners(inset)).filter(p => along(p).all(q => not inside(q, frame) and not inside(q, inset)))
  let names = placed.map(((at, _, _, (w, h))) => (at.at(0), at.at(1), w, h))
  outer.sorted(key: p => along(p).filter(q => names.any(n => inside(q, n))).len()).slice(0, calc.min(2, outer.len()))
}

// The grid's frame and labels around the map (grid-room's room): a thin black frame, a tick out
// of it at each line, each line's degrees beyond its tick, the parallels' on the left and the
// right, the meridians' above and below (centred on a pole, each meridian's where its ray leaves
// the frame); a label that would pass its edge's ends left out, its tick kept (never cut, never
// in a corner); labels too close along an edge, one line in 2 (3, 4…) labelled, at a multiple of
// as many steps: 0°, 20°, 40°, never a label skipped here and there
#let add-grid(drawn, m) = {
  let (grid, room, bw, bh, lang, pole, ..) = m
  if grid == none { return drawn }
  let (l, t) = (room.left, room.top)
  // (each label: its edge, its place along it, its line's degrees and step)
  let marks = if grid.at("arcs", default: false) {
    // (on a conic: each line's label where it crosses the edge, none where it doesn't)
    (grid.lats.map(p => (("left", p.y, p.at, "lat"), ("right", p.y2, p.at, "lat"))).join(default: ())
      + grid.lons.map(p => (("bottom", p.x, p.at, "lon"), ("top", p.x2, p.at, "lon"))).join(default: ())).filter(k => k.at(1) != none)
  } else if pole == none {
    (grid.lats.map(p => (("left", p.y, p.at, "lat"), ("right", p.y, p.at, "lat"))).join(default: ())
      + grid.lons.map(p => (("top", p.x, p.at, "lon"), ("bottom", p.x, p.at, "lon"))).join(default: ()))
  } else {
    // (where a ray from a to b leaves the frame: Liang-Barsky's last bound)
    grid.lons.map(p => {
      let ((ax, ay), (bx, by)) = (p.from, p.to)
      let (enter, leave) = (0, 1)
      for (q, d) in ((ax / 1pt, (ax - bx) / 1pt), ((bw - ax) / 1pt, (bx - ax) / 1pt), (ay / 1pt, (ay - by) / 1pt), ((bh - ay) / 1pt, (by - ay) / 1pt)) {
        if d == 0 { if q < 0 { leave = -1 } } else if d > 0 { leave = calc.min(leave, q / d) } else { enter = calc.max(enter, q / d) }
      }
      if leave <= enter or leave >= 1 { return none }
      let (x, y) = (ax + (bx - ax) * leave, ay + (by - ay) * leave)
      let near = 0.01pt
      let edge = if calc.abs(x) < near { "left" } else if calc.abs(x - bw) < near { "right" } else if calc.abs(y) < near { "top" } else { "bottom" }
      (edge, if edge in ("left", "right") { y } else { x }, p.at, "lon")
    }).filter(x => x != none)
  }
  let step(axis) = if axis == "lat" { grid.lat-step } else { grid.lon-step }
  box(width: l + bw + room.right, height: t + bh + room.bottom, canvas({
    place(dx: l, dy: t, drawn)
    place(dx: l, dy: t, rect(width: bw, height: bh, stroke: 0.6pt + black))
    for edge in ("left", "right", "top", "bottom") {
      let across = edge in ("left", "right")
      let out = if edge in ("left", "top") { -GRID-TICK } else { GRID-TICK }
      // (its labels, each its span along the edge; those within the edge's ends)
      let here = marks.filter(k => k.at(0) == edge).sorted(key: k => k.at(1)).map(((_, at, v, axis)) => {
        let body = grid-label(degrees(v, axis, lang))
        let size = measure(body)
        let half = if across { size.height / 2 } else { size.width / 2 }
        (at: at, v: v, axis: axis, body: body, size: size, half: half)
      })
      for k in here {
        let (x, y) = if across { (if edge == "left" { l } else { l + bw }, t + k.at) } else { (l + k.at, if edge == "top" { t } else { t + bh }) }
        place(line(start: (x, y), end: if across { (x + out, y) } else { (x, y + out) }, stroke: 0.6pt + black))
      }
      let span = if across { bh } else { bw }
      let whole = here.filter(k => k.at - k.half >= 0pt and k.at + k.half <= span)
      // (one line in n labelled, the fewest n whose labels stand apart)
      let every(n) = whole.filter(k => calc.abs(calc.rem(calc.round(k.v / step(k.axis)), n)) == 0)
      let apart(ks) = range(1, ks.len()).all(i => ks.at(i).at - ks.at(i).half >= ks.at(i - 1).at + ks.at(i - 1).half + 3pt)
      let n = range(1, 13).find(n => apart(every(n)))
      for k in if n == none { () } else { every(n) } {
        let (lx, ly) = if across {
          (if edge == "left" { l - GRID-TICK - GRID-GAP - k.size.width } else { l + bw + GRID-TICK + GRID-GAP }, t + k.at - k.half)
        } else { (l + k.at - k.half, if edge == "top" { t - GRID-TICK - GRID-GAP - k.size.height } else { t + bh + GRID-TICK + GRID-GAP }) }
        place(dx: lx, dy: ly, k.body)
      }
    }
  }))
}

// The scale asked: a bar under the map, a round number of kilometres about a quarter of its
// width, true along the meridians and at the frame's middle latitude (none on a map taller
// than 80° of latitude, the world's: no one scale holds there)
// The north arrow: an arrowhead, its left half black, pointing up, an N above it (the same
// letter in the page's six languages); the map's north is up wherever it is not centred on a pole
#let north-arrow = box(width: 10pt, height: 22pt, canvas({
  place(dx: 5pt - 2.5pt, text(7pt, weight: "bold", "N"))
  place(dy: 9pt, polygon(fill: black, stroke: 0.5pt + black, (5pt, 0pt), (0pt, 12pt), (5pt, 9pt)))
  place(dy: 9pt, polygon(fill: white, stroke: 0.5pt + black, (5pt, 0pt), (10pt, 12pt), (5pt, 9pt)))
}))

// Under the map: its scale bar (`scale`, left), its north arrow (`north`, right)
#let add-scale(drawn, m, scale: true, north: false) = {
  let (s, unit, bw, room, ..) = m
  let bar = if scale {
    // (on Equal Earth, its scale along the parallel at the map's middle: a degree of longitude
    // there as long on the plane as on the globe, not as at the equator; Europe's bar 11 % off)
    let stretch = if not m.stretched { 1 } else {
      let (cx, cy, flats, unflat, ..) = m
      let (x, y) = unflat((cx, cy))
      let ((u0, _), (u1, _)) = flats(((x - s / 2, y), (x + s / 2, y)))
      calc.abs(u1 - u0) / (s * calc.cos(y / s * 1deg))
    }
    let km-per-pt = KM-PER-DEGREE / s / (unit / 1pt) / stretch
    let wanted = bw / 1pt / 4 * km-per-pt
    let magnitude = calc.pow(10, calc.floor(calc.log(wanted)))
    let km = (5, 2, 1).map(f => f * magnitude).find(v => v <= wanted)
    let length = km / km-per-pt * 1pt
    let km-text = if km == calc.round(km) { str(int(km)) } else { str(km) }
    let bar = box(height: 14pt, width: length + 30pt, canvas({
      place(dy: 9pt, rect(width: length / 2, height: 3pt, fill: black, stroke: 0.5pt + black))
      place(dx: length / 2, dy: 9pt, rect(width: length / 2, height: 3pt, fill: white, stroke: 0.5pt + black))
      place(dx: -2pt, text(7pt, "0"))
      place(dx: length - 4pt, text(7pt, km-text + " km"))
    }))
    bar
  } else { none }
  // (the scale alone as ever, under the map's left edge; a grid's labels around it, under its frame's)
  if not north { return stack(spacing: 3pt, drawn, pad(left: 2pt + room.left, bar)) }
  let row = grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
    if bar == none { [] } else { pad(left: 2pt + room.left, bar) }, if north { pad(right: 2pt + room.right, north-arrow) } else { [] })
  stack(spacing: 3pt, drawn, block(width: room.left + bw + room.right, row))
}

// The elevation's legend words in the page's languages (English for another): its title, the
// ice's name, and how a number of metres is written (the thousands apart as CLDR writes them:
// French a narrow space, English a comma, German, Italian and Portuguese a dot, Spanish none
// under 10,000); a class "< 200 m", "200–500 m", "> 3 000 m"
#let ELEVATION-WORDS = (
  fr: (title: "Altitude", ice: "Glaciers", thousands: "\u{202F}", colon: "\u{202F}:"),
  en: (title: "Elevation", ice: "Glaciers", thousands: ",", colon: ":"),
  de: (title: "Höhe", ice: "Gletscher", thousands: ".", colon: ":"),
  es: (title: "Altitud", ice: "Glaciares", thousands: "", colon: ":"),
  it: (title: "Altitudine", ice: "Ghiacciai", thousands: ".", colon: ":"),
  pt: (title: "Altitude", ice: "Geleiras", thousands: ".", colon: ":"),
)
#let elevation-classes(bounds, words) = {
  let number(v) = { let t = str(v); if t.len() > 3 { t.slice(0, -3) + words.thousands + t.slice(-3) } else { t } }
  let m = sym.space.nobreak + "m"
  ("<" + sym.space.nobreak + number(bounds.first()) + m,) + range(bounds.len() - 1).map(i =>
    number(bounds.at(i)) + "–" + number(bounds.at(i + 1)) + m) + (">" + sym.space.nobreak + number(bounds.last()) + m,)
}

// The legend under the map, when it has anything to say (add-legend's keys); the map alone else
#let add-legend(drawn, m) = {
  let (kinds, town-icons, drawable, draw-icon, traced, sets, zone-sets, trips, values, value-unit, most-valued,
    bubble-r, ink, tint, zone-ink, zone-tint, hatch, lang, past, others, shown, page, pages, bw, bh, approximate, shades, groups-n, room, ..) = m
  let states = m.states
  let outlined = others + shown + sets.map(g => g.countries).join(default: ())
  // (the legend's word only when a dashed line is seen: one of them within the frame)
  // (on a plane, their points on the page at once)
  let seen((x, y)) = x >= 0pt and x <= bw and y >= 0pt and y <= bh
  let approximate-drawn = past and {
    let lines = outlined.filter(approximate).map(code => states().at(code).at("l", default: ())).join(default: ()).map(points-of)
    if m.plane { pages(lines.join(default: ())).any(seen) } else { lines.any(line => line.any(q => seen(page(q)))) }
  }
  let edge-sample = (paint: luma(110), thickness: 0.7pt, dash: "dashed")
  let named-kinds = kinds.enumerate().filter(((_, k)) => k != none)
  // The icons' legend: each label once, its icon
  let icon-keys = ()
  // (a town's in a zoom inset too: the inset has no legend of its own)
  let specs = town-icons.enumerate().filter(((i, _)) => drawable.at(i, default: false)).map(((_, spec)) => spec)
  specs += m.zoom-icons
  for spec in specs {
    if spec != none and spec.label != none and icon-keys.all(k => k.label != spec.label) {
      icon-keys.push((label: spec.label, glyph: draw-icon(spec.word, size: 10pt)))
    }
  }
  let named-lines = traced.filter(l => l.name != none)
  let any-key = (if m.elevation { 1 } else { 0 }) + sets.len() + zone-sets.len() + trips.len() + named-kinds.len() + values.len() + icon-keys.len()
  if any-key + named-lines.len() == 0 and not approximate-drawn { drawn } else {
    // The legend under the map: each group's colour and its name, each route's line, each
    // kind of flow's arrow, in their order
    let key(sample, name) = box(inset: (right: 5pt), stack(dir: ltr, spacing: 3pt, sample, text(8pt, name)))
    let arrow(colour, thickness, dash) = box(width: 16pt, height: 7pt, canvas({
      place(dy: 3.5pt, line(length: 11pt, stroke: (paint: colour, thickness: thickness, dash: dash)))
      place(dx: 10pt, polygon(fill: colour, (0pt, 0.5pt), (6pt, 3.5pt), (0pt, 6.5pt)))
    }))
    // (a pattern's sample larger: two of its lines seen at least)
    let (sw, sh) = if hatch { (14pt, 11pt) } else { (10pt, 7pt) }
    // (the shades first, the map's subject: their unit, then each class, light to dark)
    // (each its own key: a long legend goes on to the next line)
    let keys = if shades == none { () } else {
      (box(text(8pt, shades.unit + ":")),) + range(groups-n, sets.len()).map(i => key(box(width: sw, height: sh, fill: tint(i), stroke: 0.5pt + luma(110)), sets.at(i).name))
    }
    // (the elevation's, the map's ground: its title, each class low to high, the ice when seen)
    if m.elevation {
      let words = ELEVATION-WORDS.at(if lang == none { "en" } else { lang })
      let tints = elevation-tints(hatch)
      let bounds = elevation-file(m).t
      keys.push(box(text(8pt, words.title + words.colon)))
      keys += elevation-classes(bounds, words).enumerate().map(((i, c)) => key(box(width: sw, height: sh, fill: tints.at(i), stroke: 0.5pt + luma(110)), c))
      if m.far-ice or ice-seen(m) { keys.push(key(box(width: sw, height: sh, fill: ICE, stroke: 0.5pt + luma(110)), words.ice)) }
    }
    keys += sets.slice(0, groups-n).enumerate().map(((i, g)) => key(box(width: sw, height: sh, fill: tint(i), stroke: 0.5pt + luma(110)), g.name))
    keys += trips.enumerate().map(((i, t)) => key(arrow(ink(i), 1.5pt, if t.by == "land" { "dashed" } else { none }), t.name))
    keys += named-kinds.map(((i, k)) => key(arrow(ink(trips.len() + i), 2pt, none), k))
    keys += zone-sets.enumerate().map(((i, z)) => key(box(width: sw, height: sh, fill: zone-tint(i),
      stroke: (paint: zone-ink(i), thickness: 1pt, dash: "dashed")), z.name))
    keys += named-lines.map(l => key(box(width: 16pt, height: 7pt, canvas(place(dy: 3.5pt, line(length: 16pt, stroke: line-styles.at(l.style))))), l.name))
    keys += icon-keys.map(k => key(box(height: 10pt, k.glyph), k.label))
    if approximate-drawn {
      let word = (fr: "frontière approximative", en: "approximate border", de: "ungefähre Grenze",
        es: "frontera aproximada", it: "confine approssimativo", pt: "fronteira aproximada")
      keys.push(key(box(width: 16pt, height: 7pt, canvas(place(dy: 3.5pt, line(length: 16pt, stroke: edge-sample)))),
        word.at(if lang == none { "en" } else { lang })))
    }
    // The circles: the largest value's and a round one below it, each its number
    if values.len() > 0 {
      let written(v) = {
        let t = if type(v) == float and v == calc.round(v) { str(int(v)) } else { str(v) }
        if text.lang in comma-languages { t.replace(".", ",") } else { t }
      }
      let small = round-below(most-valued / 4)
      // (each number with its unit: "35,7 millions d'habitants")
      let sample(v) = {
        let r = bubble-r(v)
        box(grid(columns: 2, column-gutter: 3pt, align: horizon,
          circle(radius: r, fill: rgb(214, 47, 47, 70), stroke: 0.8pt + rgb("#b52020")), text(8pt, written(v) + " " + value-unit)))
      }
      keys += (box(inset: (right: 5pt), grid(columns: 2, column-gutter: 8pt, align: horizon, sample(most-valued), sample(small))),)
    }
    stack(spacing: 5pt, drawn, block(width: room.left + bw + room.right, {
      set text(8pt)
      set par(leading: 0.6em)
      keys.join([ ])
    }))
  }
}
