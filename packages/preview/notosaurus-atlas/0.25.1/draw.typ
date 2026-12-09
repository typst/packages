// The map drawn: its styles, the land, regions, zones, outlines, circles, waters, parallels,
// routes, flows and marks.

#import "data.typ": *
#import "geometry.typ": *
#import "read.typ": *
#import "labels.typ": *

// The parallels a map can draw (parallels: true): the equator, the tropics and the polar
// circles, their latitude (the tropics' and circles' as the Earth's tilt puts them, 23.44°) and
// their names in the page's languages
// The least a lake or a land around measures on the page, across, to be drawn: smaller, unseen
// (a 100 km² lake on a map of the United States 8 cm wide: 0.4 pt), its outline only weight in
// the figure (a map of the United States, 222 lakes, most of them Canada's, 146 KB)
#let UNSEEN = 1pt

#let PARALLELS = (
  (at: 0, names: (fr: "Équateur", en: "Equator", de: "Äquator", es: "Ecuador", it: "Equatore", pt: "Equador")),
  (at: 23.44, names: (fr: "Tropique du Cancer", en: "Tropic of Cancer", de: "Wendekreis des Krebses",
    es: "Trópico de Cáncer", it: "Tropico del Cancro", pt: "Trópico de Câncer")),
  (at: -23.44, names: (fr: "Tropique du Capricorne", en: "Tropic of Capricorn", de: "Wendekreis des Steinbocks",
    es: "Trópico de Capricornio", it: "Tropico del Capricorno", pt: "Trópico de Capricórnio")),
  (at: 66.56, names: (fr: "Cercle polaire arctique", en: "Arctic Circle", de: "Nördlicher Polarkreis",
    es: "Círculo polar ártico", it: "Circolo polare artico", pt: "Círculo Polar Ártico")),
  (at: -66.56, names: (fr: "Cercle polaire antarctique", en: "Antarctic Circle", de: "Südlicher Polarkreis",
    es: "Círculo polar antártico", it: "Circolo polare antartico", pt: "Círculo Polar Antártico")),
)

// The tints and colours drawn: (tints: the reliefs', water, tint: a group's, zone-ink and
// zone-tint: a zone's)
#let map-styles(m, hatch) = {
  let (area-colours, group-colours, sets, groups-n, ..) = m
  let tints = (
    mountain: rgb(150, 100, 50, 90), plateau: rgb(190, 150, 90, 80), desert: rgb(235, 200, 110, 130),
    plain: rgb(120, 180, 90, 80), land: rgb(240, 190, 90, 90),
  )
  let water = rgb("#e8f1f8")
  // (a group's: i its place among the groups, its colour group-colours')
  // (a shade's, after the groups: its class's)
  let tint(i) = if i >= groups-n { sets.at(i).shade } else if hatch { hatched(group-colours.at(i)) } else { palette.at(group-colours.at(i)).lighten(35%) }
  // A zone's colours: its own asked, else those the groups leave, the blues and purple first
  // (an orange zone would read as a relief's tint): area-colours'
  let zone-colours = area-colours.slice(groups-n)
  let zone-ink(i) = if hatch { black } else { palette.at(zone-colours.at(i)).darken(20%) }
  let zone-tint(i) = if hatch { hatched(zone-colours.at(i), background: none) } else {
    palette.at(zone-colours.at(i)).transparentize(60%)
  }
  (tints: tints, water: water, tint: tint, zone-ink: zone-ink, zone-tint: zone-tint)
}

// The shapes from the back: the seas, a past year's land, the countries around grey, those
// shown white, each group's in its colour
#let draw-land(m) = {
  let (seas, past, coarse, others, shown, sets, ring, near-frame, drawn-of, approximate, dashed, tint, ..) = m
  let atlas = atlas-of()
  let all = (m.states)()
  for w in seas {
    let cut = meridian-sides(w.item.r)
    for points in w.item.r { ring(points, rgb("#b5d2ec"), none, cut: cut) }
  }
  // A past year: today's land under its states, grey, unoutlined (a land its sources leave
  // to no state, the Gold Coast's inland in 1900, drawn as land, never as the sea)
  if past {
    let today = if coarse { unpacked-outlines(cbor("coarse.cbor")) } else { (:) }
    for (code, c) in atlas.countries.pairs().filter(((_, c)) => "t" not in c and near-frame(c.b)) {
      let rings = today.at(code, default: c.r)
      let cut = meridian-sides(rings)
      for points in rings { ring(points, luma(228), none, b: c.b, cut: cut, least: UNSEEN) }
    }
  }
  for (code, c) in others.map(code => (code, all.at(code))) {
    let rings = drawn-of(code)
    let cut = meridian-sides(rings)
    for points in rings { ring(points, luma(228), 0.4pt + luma(160), b: c.b, cut: cut, least: UNSEEN) }
    if approximate(code) { dashed(code, luma(228), 0.4pt, luma(160)) }
  }
  for code in shown {
    let rings = drawn-of(code)
    let cut = meridian-sides(rings)
    for points in rings { ring(points, white, none, b: all.at(code).b, cut: cut) }
  }
  // Each group's countries in its colour, their borders seen
  for (i, g) in sets.enumerate() {
    for code in g.countries {
      let rings = drawn-of(code)
      let cut = meridian-sides(rings)
      for points in rings { ring(points, tint(i), 0.4pt + luma(110), b: all.at(code).b, cut: cut) }
      if approximate(code) { dashed(code, tint(i), 0.4pt, luma(110)) }
    }
  }
}

// The regions asked coloured, their level's others outlined (a région among the régions)
#let draw-regions(m) = {
  let (areas, group-areas, near-frame, ring, tint, ..) = m
  for (code, level) in (areas + group-areas).map(a => (a.at.code, a.at.level)).dedup() {
    let file = regions-file(code)
    let picked = areas.filter(a => a.at.code == code and a.at.level == level).map(a => a.at.index)
    let in-group = group-areas.filter(a => a.at.code == code and a.at.level == level)
    for (i, r) in file.at(level).enumerate() {
      if near-frame(r.b) {
        let fill = if i in picked { rgb("#fbd38d") } else {
          let found = in-group.find(a => a.at.index == i)
          if found == none { none } else { tint(found.group) }
        }
        let cut = meridian-sides(r.r)
        for points in r.r { ring(points, fill, 0.4pt + luma(150), b: r.b, cut: cut) }
      }
    }
  }
}

// Zones: tinted, their outline dashed (the borders between their parts left out: one
// area); one spanning cities rounded around them
#let draw-zones(m) = {
  let (zone-sets, zone-areas, zone-towns, drawn-of, ring, shape-page, page, curved, zone-ink, zone-tint, ..) = m
  for (i, (z, (zas, zts))) in zone-sets.zip(zone-areas.zip(zone-towns)).enumerate() {
    let colour = zone-ink(i)
    let line = (paint: colour, thickness: 1.3pt, dash: "dashed", join: "round")
    let rings = z.countries.map(drawn-of).join(default: ()) + zas.map(a => region(a).r).join(default: ())
    for points in rings { ring(points, zone-tint(i), none) }
    // (an edge two of its parts share is inside it)
    let key(a, b) = if (a.at(0), a.at(1)) < (b.at(0), b.at(1)) { repr((a, b)) } else { repr((b, a)) }
    let count = (:)
    for points in rings {
      for (a, b) in (..points, points.first()).windows(2) { let k = key(a, b); count.insert(k, count.at(k, default: 0) + 1) }
    }
    for points in rings {
      let run = ()
      // (the ring on one side of the world: never a stroke across the page)
      let on-page = shape-page(points)
      let on-page = (..on-page, on-page.first())
      for (j, (a, b)) in (..points, points.first()).windows(2).enumerate() {
        if count.at(key(a, b)) == 1 {
          if run.len() == 0 { run.push(on-page.at(j)) }
          run.push(on-page.at(j + 1))
        } else if run.len() > 0 {
          if run.len() >= 2 { place(curve(stroke: line, curve.move(run.first()), ..run.slice(1).map(curve.line))) }
          run = ()
        }
      }
      if run.len() >= 2 { place(curve(stroke: line, curve.move(run.first()), ..run.slice(1).map(curve.line))) }
    }
    if zts.len() > 0 {
      let outline = rounded-hull(zts.map(c => page((c.x, c.y))), 9pt)
      place(polygon(fill: zone-tint(i), stroke: line, ..outline))
    }
    if z.around.len() >= 3 { place(polygon(fill: zone-tint(i), stroke: line, ..shape-page(curved(z.around)))) }
    // (its shape: each polygon with its holes, one path, the holes left out)
    for polygon in z.shape {
      let rings = polygon.map(r => shape-page(curved(r)))
      place(curve(fill: zone-tint(i), fill-rule: "even-odd", stroke: line,
        ..rings.map(r => (curve.move(r.first()), ..r.slice(1).map(curve.line), curve.close())).join()))
    }
  }
}

// Over the areas: the lines by their points, the regions flows leave from or go to, the
// countries shown's outlines, the polar circle
#let draw-outlines(m) = {
  let (traced, traced-at, flow-zones: zones, shown, pole, s, sign, flat, thinned, ring, drawn-of, approximate,
    dashed, ..) = m
  let all = (m.states)()
  // Lines by their points, in their style
  for (l, pts) in traced.zip(traced-at) {
    if pts.len() >= 2 { place(curve(stroke: line-styles.at(l.style), curve.move(pts.first()), ..pts.slice(1).map(curve.line))) }
  }
  // The regions flows leave from or go to, in their flow's colour
  for z in zones {
    for p in z.places.filter(p => "rings" in p) {
      for points in p.rings { ring(points, z.colour.lighten(72%), 0.5pt + z.colour.lighten(20%)) }
    }
  }
  for code in shown {
    let rings = drawn-of(code)
    let cut = meridian-sides(rings)
    for points in rings { ring(points, none, 0.7pt + black, b: all.at(code).b, cut: cut) }
    if approximate(code) { dashed(code, white, 0.7pt, black) }
  }
  // Centred on a pole: its polar circle, dashed
  if pole != none {
    let circle-points = thinned(range(181).map(i => (i * 2 * s - 180 * s, sign * 66.56 * s)).map(flat))
    place(curve(stroke: (paint: rgb("#1f5a8f"), thickness: 0.6pt, dash: "dashed"),
      curve.move(circle-points.first()), ..circle-points.slice(1).map(curve.line)))
  }
}

// The circles around what is too small to see
#let draw-circles(m) = {
  let (circles-at, sets, group-areas, near-frame, k, unit, page, group-colours, groups-n, s, ..) = m
  let all = (m.states)()
  // A region asked too small to see at this scale (Hawaii beside the United States): a
  // circle around it
  for (x, y) in circles-at {
    place(dx: x - circle-size, dy: y - circle-size, circle(radius: circle-size, stroke: 1.2pt + rgb("#d9822b")))
  }
  // A grouped country or region too small to see (Malta, Cyprus among Europe's) and apart
  // from its group's others: a circle around it in its group's colour; one beside them
  // shows by their colour (Luxembourg, Lebanon)
  // (a country's main part and those near it, its frame: not its far islands)
  let grouped-parts = sets.enumerate().map(((i, g)) => g.countries.filter(c => c not in g.ruled).map(code => (all.at(code).f, i))).join(default: ())
  grouped-parts += group-areas.map(a => {
    let largest = region(a).r.first()
    ((calc.min(..largest.map(p => p.at(0))), calc.min(..largest.map(p => p.at(1))),
      calc.max(..largest.map(p => p.at(0))), calc.max(..largest.map(p => p.at(1)))), a.group)
  })
  for (n, (b, i)) in grouped-parts.enumerate() {
    let grown = (b.at(0) - s, b.at(1) - s, b.at(2) + s, b.at(3) + s)  // a degree around
    let apart = grouped-parts.enumerate().all(((m, (c, j))) => m == n or j != i or not touches(grown, c))
    if apart and near-frame(b) and calc.max((b.at(2) - b.at(0)) * k * unit, (b.at(3) - b.at(1)) * unit) < 10pt {
      let (x, y) = page(((b.at(0) + b.at(2)) / 2, (b.at(1) + b.at(3)) / 2))
      place(dx: x - 7pt, dy: y - 7pt, circle(radius: 7pt, stroke: 1.4pt + if i >= groups-n { sets.at(i).shade.darken(20%) } else { palette.at(group-colours.at(i)).darken(20%) }))
    }
  }
}

// The reliefs, the lakes and the rivers
#let draw-waters(m) = {
  let (lands, lines, seas, past, year, tints, water, ring, near-frame, pole, flat, runs, spans, moved, thinned,
    ..) = m
  let atlas = atlas-of()
  for l in lands {
    let cut = meridian-sides(l.item.r)
    for points in l.item.r { ring(points, tints.at(l.item.c), none, cut: cut) }
  }
  // (a lake a river drawn ends at, its course cut there: drawn as that river's water, its
  // outline the river's blue, a reservoir as thin as the river read as its course, not a gap)
  let river-ends = lines.map(l => l.item.l.map(p => (p.first(), p.last())).join()).join(default: ())
  // (a reservoir filled after a past map's year: not there, its river's course drawn instead)
  let filled(lake) = not past or lake.at("y", default: 0) <= year
  for lake in atlas.lakes {
    if near-frame(lake.b) and filled(lake) {
      let (x0, y0, x1, y1) = lake.b
      let fed = river-ends.any(((x, y)) => x >= x0 - 5 and x <= x1 + 5 and y >= y0 - 5 and y <= y1 + 5)
      for points in lake.r.map(unring) {
        if fed {
          ring(points, rgb("#b5d2ec"), (paint: rgb("#3b7dc4"), thickness: 1.1pt, join: "round"), least: UNSEEN)
        } else { ring(points, water, 0.3pt + luma(160), least: UNSEEN) }
      }
    }
  }
  for w in seas.filter(w => w.item.lake) {
    let cut = meridian-sides(w.item.r)
    for points in w.item.r { ring(points, rgb("#b5d2ec"), 0.3pt + luma(160), cut: cut) }
  }
  for l in lines {
    // (a past map: its course through the reservoirs not filled yet too)
    let courses = l.item.l + if past { l.item.at("h", default: ()).filter(under => under.y > year).map(under => under.l).join(default: ()) } else { () }
    let all-runs = if pole != none { courses.map(p => runs(p.map(flat))).join(default: ()) } else {
      spans.map(d => courses.map(p => runs(moved(p, d)))).join().join(default: ())
    }
    for run in all-runs {
      let kept = thinned(run)
      if kept.len() >= 2 {
        // (a river that runs only in the rains, Australia's Cooper Creek: dashed)
        place(curve(stroke: (paint: rgb("#3b7dc4"), thickness: 1.1pt, join: "round", cap: "round",
            dash: if l.item.at("i", default: 0) == 1 { (3pt, 2pt) } else { none }),
          curve.move(kept.first()), ..kept.slice(1).map(curve.line)))
      }
    }
  }
}

// The parallels asked: those the frame crosses, dashed, each named where it hides no name
// nor dot: at the map's right edge, else its left (centred on a pole: circles round it,
// named below the pole, else above, left, right), none where all would
#let draw-parallels(m) = {
  let (placed, marks, bw, bh, s, lang, pole, sign, cy, h, unit, px, py, ..) = m
  let taken = placed.map(((at, _, _, (w, h))) => (at.at(0), at.at(1), at.at(0) + w, at.at(1) + h)) + marks.map(
    ((x, y)) => (x - 3pt, y - 3pt, x + 3pt, y + 3pt))
  let free((x, y), m) = x >= 0pt and y >= 0pt and x + m.width <= bw and y + m.height <= bh and taken.all(b =>
    b.at(2) < x or b.at(0) > x + m.width or b.at(3) < y or b.at(1) > y + m.height)
  for par in PARALLELS {
    let y = par.at * s
    let name = text(6.5pt, style: "italic", fill: luma(60), par.names.at(if lang == none { "en" } else { lang }))
    let m = measure(name)
    let line-style = (paint: luma(80), thickness: if par.at == 0 { 0.8pt } else { 0.6pt }, dash: (3pt, 2pt))
    if pole == none and (y < cy - h / 2 or y > cy + h / 2) { continue }
    if pole != none and sign * par.at <= 0 { continue }
    let (ox, oy) = (px(0), py(0))
    let r = (90 - sign * par.at) * s * unit
    if pole == none {
      place(line(start: (0pt, py(y)), end: (bw, py(y)), stroke: line-style))
    } else {
      place(dx: ox - r, dy: oy - r, circle(radius: r, stroke: line-style))
    }
    let spots = if pole == none {
      ((bw - m.width - 3pt, py(y) - m.height - 2pt), (3pt, py(y) - m.height - 2pt))
    } else {
      ((ox - m.width / 2, oy + r + 1pt), (ox - m.width / 2, oy - r - m.height - 1pt),
        (ox - r - m.width - 2pt, oy - m.height / 2), (ox + r + 2pt, oy - m.height / 2))
    }
    let spot = spots.find(q => free(q, m))
    if spot != none {
      place(dx: spot.at(0), dy: spot.at(1), haloed(name))
      taken.push((spot.at(0), spot.at(1), spot.at(0) + m.width, spot.at(1) + m.height))
    }
  }
}

// Routes: each its way in its colour (a land route dashed), an arrowhead at its end and
// one halfway, seen a turn east or west too
#let draw-routes(m) = {
  let (trips, ink, pole, full, curved, flat, moved, fx0, fy0, fx1, fy1, thinned, px, py, ..) = m
  for (i, t) in trips.enumerate() {
    let colour = ink(i)
    let line = (paint: colour, thickness: 1.5pt, join: "round", cap: "round", dash: if t.by == "land" { "dashed" } else { none })
    for d in if pole != none { (0,) } else { range(-2, 3).map(j => j * full) } {
      // (centred on a pole, the way as drawn: the clip of the page cuts it)
      let way = if pole != none { curved(t.way, closed: false).map(flat) } else { moved(t.way, d) }
      let (xs, ys) = (way.map(p => p.at(0)), way.map(p => p.at(1)))
      if not touches((calc.min(..xs), calc.min(..ys), calc.max(..xs), calc.max(..ys)), (fx0, fy0, fx1, fy1)) { continue }
      let kept = thinned(way)
      let last = (px(way.last().at(0)), py(way.last().at(1)))
      if kept.last() != last { kept.push(last) }
      if kept.len() < 2 { continue }
      // Its end short of the place's dot, the arrowhead there, pointing the way it comes
      // from 8pt back (not the last few steps of a port's mouth)
      let back = range(kept.len() - 1).rev().find(j => unit-of(kept.at(j), kept.last()).at(2) >= 8)
      let (ux, uy, _) = unit-of(kept.at(if back == none { 0 } else { back }), kept.last())
      let tip = (kept.last().at(0) - ux * (dot + 0.8pt), kept.last().at(1) - uy * (dot + 0.8pt))
      kept.last() = (tip.at(0) - ux * 4pt, tip.at(1) - uy * 4pt)
      place(curve(stroke: line, curve.move(kept.first()), ..kept.slice(1).map(curve.line)))
      head(tip, ux, uy, 6pt, colour)
      // Halfway along it, its direction
      let lengths = range(1, kept.len()).map(j => unit-of(kept.at(j - 1), kept.at(j)).at(2))
      let (total, run) = (lengths.sum(), 0)
      for (j, l) in lengths.enumerate() {
        if run + l >= total / 2 and l > 0 {
          let (ux, uy, _) = unit-of(kept.at(j), kept.at(j + 1))
          let f = (total / 2 - run) / l
          let a = kept.at(j)
          head((a.at(0) + (kept.at(j + 1).at(0) - a.at(0)) * f + ux * 2.5pt, a.at(1) + (kept.at(j + 1).at(1) - a.at(1)) * f + uy * 2.5pt), ux, uy, 5pt, colour)
          break
        }
        run += l
      }
    }
  }
}

// Flows: their curved arrows
#let draw-flows(m) = {
  let (curves, ..) = m
  for c in curves {
    let (ux, uy, _) = unit-of(c.c, c.b)
    let (vx, vy, _) = unit-of(c.a, c.c)
    let size = calc.min(calc.max(6pt, c.width * 2.2), c.length / 3)
    let start = (c.a.at(0) + vx * c.gaps.at(0), c.a.at(1) + vy * c.gaps.at(0))
    let tip = (c.b.at(0) - ux * c.gaps.at(1), c.b.at(1) - uy * c.gaps.at(1))
    let end = (tip.at(0) - ux * size * 0.8, tip.at(1) - uy * size * 0.8)
    place(curve(stroke: (paint: c.colour, thickness: c.width, cap: "butt"), curve.move(start), curve.quad(c.c, end)))
    head(tip, ux, uy, size, c.colour)
  }
}

// The proportional circles, the rings, the dots and icons, the capes' dots, the names
#let draw-marks(m) = {
  let (bubbles, rings-at, marks, drawable, glyphs, ticks, placed, ..) = m
  // Proportional circles, the largest under
  for b in bubbles.sorted(key: b => -b.r / 1pt) {
    let (x, y) = b.at
    place(dx: x - b.r, dy: y - b.r, circle(radius: b.r, fill: rgb(214, 47, 47, 70), stroke: 0.8pt + rgb("#b52020")))
  }
  for (x, y) in rings-at {
    place(dx: x - ring-size, dy: y - ring-size, circle(radius: ring-size, fill: rgb("#b5d2ec"), stroke: 1.2pt + rgb("#1f5a8f")))
  }
  for (i, (x, y)) in marks.enumerate() {
    if drawable.at(i) {
      place(dx: x - icon-size / 2, dy: y - icon-size / 2, glyphs.at(i))
    } else {
      // (an icon not found: the app reads its word in it)
      if glyphs.at(i) != none { place(dx: x, dy: y, glyphs.at(i)) }
      place(dx: x - dot, dy: y - dot, circle(radius: dot, fill: rgb("#d62f2f"), stroke: 0.6pt + white))
    }
  }
  for (x, y) in ticks {
    place(dx: x - 1.6pt, dy: y - 1.6pt, circle(radius: 1.6pt, fill: luma(50), stroke: 0.5pt + white))
  }
  // A name placed further: a thin line from its place to it
  for ((ax, ay), _, from, (lw, lh)) in placed.filter(p => p.at(2) != none) {
    let (x, y) = from
    let to = (calc.max(ax, calc.min(x, ax + lw)), calc.max(ay, calc.min(y, ay + lh)))
    place(line(start: from, end: to, stroke: 0.5pt + luma(90)))
  }
  for ((ax, ay), body, ..) in placed {
    place(dx: ax, dy: ay, haloed(body))
  }
}
