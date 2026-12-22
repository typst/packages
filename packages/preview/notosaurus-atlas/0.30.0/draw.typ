// The map drawn: its styles, the land, regions, zones, outlines, circles, waters, grid, parallels,
// routes, flows and marks.

#import "data.typ": *
#import "geometry.typ": *
#import "read.typ": *
#import "labels.typ": *

// The least a lake or a land around measures on the page, across, to be drawn: smaller, unseen
// (a 100 km² lake on a map of the United States 8 cm wide: 0.4 pt), its outline only weight in
// the figure (a map of the United States, 222 lakes, most of them Canada's, 146 KB)
#let UNSEEN = 1pt

// The parallels a map can draw (parallels: true): the equator, the tropics and the polar
// circles, their latitude (the tropics' and circles' as the Earth's tilt puts them, 23.44°) and
// their names in the page's languages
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

// In black and white (`print: "bw"`, a page printed in grey): each group's or zone's pattern in
// place of its colour, black on its background: lines at their own angle, a grid, crosses, dots
#let hatched(i, background: white) = {
  let s = 5pt
  let ink = (paint: black, thickness: 0.45pt)
  let marks = (
    () => place(line(start: (0pt, s), end: (s, 0pt), stroke: ink)),
    () => place(line(start: (0pt, s / 2), end: (s, s / 2), stroke: ink)),
    () => place(line(start: (s / 2, 0pt), end: (s / 2, s), stroke: ink)),
    () => place(line(start: (0pt, 0pt), end: (s, s), stroke: ink)),
    () => {
      place(line(start: (0pt, s / 2), end: (s, s / 2), stroke: ink))
      place(line(start: (s / 2, 0pt), end: (s / 2, s), stroke: ink))
    },
    () => place(dx: s / 2 - 0.7pt, dy: s / 2 - 0.7pt, circle(radius: 0.7pt, fill: black)),
    () => {
      place(line(start: (0pt, s), end: (s, 0pt), stroke: ink))
      place(line(start: (0pt, 0pt), end: (s, s), stroke: ink))
    },
    () => place(dx: s / 2 - 1pt, dy: s / 2 - 1pt, rect(width: 2pt, height: 2pt, fill: black)),
    // (the purple's: lines across and a dot; the gray's: rings, no other pattern's)
    () => {
      place(line(start: (0pt, s), end: (s, 0pt), stroke: ink))
      place(dx: s * 0.75 - 0.6pt, dy: s * 0.75 - 0.6pt, circle(radius: 0.6pt, fill: black))
    },
    () => place(dx: s / 2 - 1.2pt, dy: s / 2 - 1.2pt, circle(radius: 1.2pt, stroke: ink)),
  )
  tiling(size: (s, s), {
    if background != none { place(rect(width: s, height: s, fill: background)) }
    marks.at(i)()
  })
}

// The tints and colours drawn: (tints: the reliefs', water, tint: a group's, zone-ink and
// zone-tint: a zone's)
#let map-styles(m, hatch) = {
  let (area-colours, group-colours, sets, groups-n, elevation, ..) = m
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
  // (with the elevation, none: the land's tints are its altitude's, a zone its dashed line)
  let zone-tint(i) = if elevation { none } else if hatch { hatched(zone-colours.at(i), background: none) } else {
    palette.at(zone-colours.at(i)).transparentize(60%)
  }
  (tints: tints, water: water, tint: tint, zone-ink: zone-ink, zone-tint: zone-tint)
}

// Rings to fill, (p: its points or by delta, ..) each, the largest first: by the area of
// their bounds (one lying in another has smaller bounds), read on some 24 of their points (all
// of them made a heavy map some 15 % slower; a ring around another stays the larger read so),
// all worked out at once by the geometry plugin (its `sizes`: the rings read back there)
#let largest-first(rings) = if rings.len() == 0 { () } else {
  let sizes = plugin-sizes(rings.map(r => r.p))
  rings.zip(sizes).sorted(key: ((_, size)) => size).map(((r, _)) => r)
}

// The land's elevation (`elevation: true`, tools/atlas_elevation.py's elevation/<level>.cbor):
// its classes' lower bounds in metres (the file's "t"), each class's tint from the lowlands'
// green to the high mountains' browns, the ice white; in black and white (`print: "bw"`) greys,
// light to dark, as a relief printed in grey: a pattern a class would hide the map's lines
#let ELEVATION-COLOURS = (rgb("#a8d38f"), rgb("#e4e7a2"), rgb("#f3d08c"), rgb("#dfa263"), rgb("#b97a4b"), rgb("#8c5639"))
#let ELEVATION-GREYS = (luma(244), luma(224), luma(202), luma(176), luma(148), luma(118))
#let ICE = white
// (the countries around veiled by this, when some are shown: the map's subject in its own tints)
#let ELEVATION-VEIL = rgb(255, 255, 255, 115)
#let elevation-tints(hatch) = if hatch { ELEVATION-GREYS } else { ELEVATION-COLOURS }

// The level a map draws (the same as its outlines' coast, the tints never past it): a wide
// frame's (the countries' coarse outlines), else a regional map's (m.fine: the countries' fine
// outlines, map-outlines'), else a continent's (a degree this long on the page or less: a
// tolerance of 0.06° under half a point), else a country's
#let MEDIUM-FROM = 7pt
#let elevation-level(m) = if m.coarse { "coarse" } else if m.at("fine", default: false) { "fine" } else if m.unit * m.s <= MEDIUM-FROM { "medium" } else { "normal" }

// A level's file: its classes' lower bounds ("t"), and its polygons ("l", a list a class from
// the second up; "i", the ice's), or, the fine level, its tiles ("c": each its box and its
// file's name, elevation/fine/<name>.cbor, those holding something)
#let elevation-file(m) = cbor("elevation/" + elevation-level(m) + ".cbor")

// The fine level's tiles the frame meets (their names): those a regional map reads, a few,
// not the world's
#let elevation-tiles(m, file) = { let near-frame = m.near-frame; file.c.filter(t => near-frame(t.b)).map(t => t.f) }

// The level's polygons the map reads: its file's, or, the fine level, its tiles' (elevation-tiles)
#let elevation-parts(m) = {
  let file = elevation-file(m)
  if "c" not in file { return file }
  let tiles = elevation-tiles(m, file).map(f => cbor("elevation/fine/" + f + ".cbor"))
  (t: file.t, l: range(file.t.len()).map(i => tiles.map(t => t.l.at(i)).join(default: ())), i: tiles.map(t => t.i).join(default: ()))
}

// The tints: each class over the one below (the lowest the land's own fill: draw-land's), the
// polygons the frame meets, each with its holes; then the ice, white. A level's file cut in
// cells: each polygon edged in its own tint, thin, no seam seen between two cells (all of them
// worked out at once)
#let draw-elevation(m) = {
  let (shape-paths, near-frame, hatch, ..) = m
  let file = elevation-parts(m)
  let tints = elevation-tints(hatch)
  let seen = ()
  for (i, layer) in (..file.l, file.i).enumerate() {
    let fill = if i < file.l.len() { tints.at(i + 1) } else { ICE }
    for p in layer {
      if near-frame(p.b) { seen.push((fill, p)) }
    }
  }
  for ((fill, _), copies) in seen.zip(shape-paths(seen.map(((_, p)) => (r: p.r, b: p.b)))) {
    for pieces in copies { place(curve(fill: fill, fill-rule: "even-odd", stroke: 0.25pt + fill, ..pieces)) }
  }
}

// Whether the map draws some ice (the legend's key then): a polygon of it within the frame
#let ice-seen(m) = { let near-frame = m.near-frame; elevation-parts(m).i.any(p => near-frame(p.b)) }

// Whether a land's own map (a far land's inset) draws some ice: a polygon of it within the land's
// box `b`, on a country's level (the main map's legend says so: an inset has none)
#let ice-within(b) = cbor("elevation/normal.cbor").i.any(p => (p.b.at(2) >= b.at(0) and p.b.at(0) <= b.at(2)
  and p.b.at(3) >= b.at(1) and p.b.at(1) <= b.at(3)))

// The shapes from the back: the seas, a past year's land, the countries around grey, those
// shown white, each group's in its colour. With the elevation, every land in its lowest class's
// tint, the classes over it, then the countries around veiled (an enclave shown left out of its
// veil: Lesotho), their borders over it all
#let draw-land(m) = {
  let (seas, past, coarse, others, shown, sets, near-frame, drawn-of, holes, approximate, dashed, tint, water, ..) = m
  let states = m.states
  let raised = m.elevation
  let low = if raised { elevation-tints(m.hatch).first() }
  // (each layer's rings worked out at once, `rings`: each water's sides along the meridian
  // its own rings', its group)
  let sea-rings = seas.enumerate().map(((j, w)) => w.item.r.map(points => (p: points, g: j))).join(default: ())
  (m.rings)(sea-rings, fill: rgb("#b5d2ec"))
  // A past year: today's land under its states, grey, unoutlined (a land its sources leave
  // to no state, the Gold Coast's inland in 1900, drawn as land, never as the sea)
  if past {
    // (by a loop, never a function given each country: data.typ's atlas)
    let lands = ()
    for (code, c) in atlas().countries {
      if "t" in c or not near-frame(c.b) { continue }
      let b = c.b
      lands += country-outline(code, none, none, coarse: coarse).map(points => (p: points, b: b, g: code, l: UNSEEN))
    }
    (m.rings)(lands, fill: if raised { low } else { luma(228) })
  }
  // The countries around grey, those shown white, each group's in its colour, their borders seen:
  // every ring the largest first, whatever its kind or its group's place, so that one lying in
  // another (a country holds no holes: Lesotho in South Africa, West Berlin in East Germany) is
  // drawn over it, never hidden
  let around = 0.4pt + luma(160)
  // (with the elevation, a country around its fill now, its border later (over the tints),
  // veiled then when some are shown, an enclave shown left out of its holder's veil: Lesotho)
  let veiled = raised and shown.len() > 0
  // (an enclave: a shown country's ring lying within one of a country's rings, some 24 of its
  // points, spread along it, all inside it; a ring merely within its box is none, France's box,
  // its far lands', holding Switzerland, Spain and Italy beside its own. A neighbour's ring
  // touches it along their border: its points elsewhere are outside). A shown ring among a
  // country's around is the same land, never veiled: a far land's inset, French Guiana, has
  // France around, its rings French Guiana's too
  let shown-rings = if veiled {
    shown.map(code => drawn-of(code).map(ring => (ring, points-of(ring))).filter(((_, points)) => points.len() >= 3).map(((ring, points)) => {
      let step = calc.max(1, calc.div-euclid(points.len(), 24))
      (ring, bounds((points,)), range(0, points.len(), step: step).map(i => points.at(i)))
    })).join(default: ())
  } else { () }
  let within-box(c, b) = c.at(0) >= b.at(0) and c.at(2) <= b.at(2) and c.at(1) >= b.at(1) and c.at(3) <= b.at(3)
  let enclaves-in(points, near) = {
    let b = bounds((points-of(points),))
    let boxed = near.filter(((_, c, _)) => within-box(c, b))
    // (their points within it, all at once)
    let some = boxed.map(((_, _, some)) => some)
    let on = each-through(qs => within-rings((points,), qs), some)
    boxed.zip(on).filter(((_, on)) => on.all(v => v)).map((((ring, ..), _)) => ring)
  }
  let filled = ()
  for code in others {
    let rings = drawn-of(code)
    let sides = "o" + code
    let b = states().at(code).b
    let near = shown-rings.filter(((_, c, _)) => within-box(c, b))
    for points in rings {
      // (with the elevation, its fill now in the lowest class's tint, its border later: `later`
      // its veil or none, `enclaves` those left out of it)
      let (later, enclaves) = if raised {
        if shown-rings.any(((q, ..)) => q == points) { (none, ()) } else {
          let e = if near.len() > 0 { enclaves-in(points, near) } else { () }
          if e.len() > 0 { (none, e) } else { (if veiled { ELEVATION-VEIL }, ()) }
        }
      } else { (auto, ()) }
      filled.push((p: points, fill: if raised { low } else { luma(228) }, stroke: around, b: b, g: sides, l: UNSEEN,
        later: later, enclaves: enclaves))
    }
  }
  for code in shown {
    let rings = drawn-of(code)
    let sides = "s" + code
    for points in rings { filled.push((p: points, fill: if raised { low } else { white }, b: states().at(code).b, g: sides)) }
  }
  // (with the elevation, a zone's countries neither shown nor around in their lowest class's
  // tint too, never left the sea's: the zone its dashed line alone, draw-zones', over the tints)
  let zoned = if raised {
    let grouped = sets.map(g => g.countries).join(default: ())
    m.zone-sets.map(z => z.countries).join(default: ()).dedup().filter(code => code not in shown and code not in grouped)
  } else { () }
  for code in zoned {
    let rings = drawn-of(code)
    let sides = "z" + code
    for points in rings { filled.push((p: points, fill: low, b: states().at(code).b, g: sides)) }
  }
  for (i, g) in sets.enumerate() {
    for code in g.countries {
      let rings = drawn-of(code)
      let sides = "g" + str(i) + code
      for points in rings { filled.push((p: points, fill: tint(i), b: states().at(code).b, g: sides)) }
    }
  }
  // (a regioned country's waters its regions surround, as water over its outline, the largest
  // first with the land: an island in one drawn over it)
  for code in (others + shown + zoned + sets.map(g => g.countries).join(default: ())).dedup() {
    for points in holes(code) { filled.push((p: points, fill: water, b: states().at(code).b)) }
  }
  let afters = ()
  // (`g` a ring's group: its country's rings, whose sides along the meridian are its own)
  let filled = largest-first(filled)
  for (r, (now, after)) in filled.zip((m.ring-parts)(filled)) {
    now
    if r.at("later", default: auto) != auto {
      let veil = if r.enclaves.len() > 0 {
        for pieces in (m.shape-paths)(((r: (r.p, ..r.enclaves), b: r.b),)).first() { place(curve(fill: ELEVATION-VEIL, fill-rule: "even-odd", ..pieces)) }
      }
      afters.push(veil + after)
    }
  }
  if raised {
    draw-elevation(m)
    // (a regioned country's waters again, over the tints: they cover its whole outline)
    let waters = (others + shown + zoned).dedup().map(code => holes(code).map(points => (p: points, b: states().at(code).b))).join(default: ())
    (m.rings)(waters, fill: water)
    afters.join()
  }
  // (the groups' borders drawn last, seen over the smaller lands' around them, as before)
  let borders = sets.enumerate().map(((i, g)) => g.countries.map(code => drawn-of(code)
    .map(points => (p: points, b: states().at(code).b, g: str(i) + code))).join(default: ())).join(default: ())
  (m.rings)(borders, stroke: 0.4pt + luma(110))
  // (an approximate border dashed over them all)
  dashed(others.filter(approximate).map(code => (code, if raised { none } else { luma(228) }, 0.4pt, luma(160)))
    + sets.enumerate().map(((i, g)) => g.countries.filter(approximate).map(code => (code, tint(i), 0.4pt, luma(110)))).join(default: ())).join()
}


// The regions asked coloured, their level's others outlined (a région among the régions); with
// the elevation, outlined dark instead (the land's tints are its altitude's)
#let draw-regions(m) = {
  let (areas, group-areas, near-frame, tint, regions-of, ..) = m
  for (code, level) in (areas + group-areas).map(a => (a.at.code, a.at.level)).dedup() {
    let file = regions-of(code)
    let picked = areas.filter(a => a.at.code == code and a.at.level == level).map(a => a.at.index)
    let in-group = group-areas.filter(a => a.at.code == code and a.at.level == level)
    // (the largest first, as the countries: a region lying in another, Brussels in Flanders,
    // drawn over it)
    let filled = ()
    for (i, r) in file.at(level).enumerate() {
      if near-frame(r.b) {
        let fill = if i in picked { if m.elevation { none } else { rgb("#fbd38d") } } else {
          let found = in-group.find(a => a.at.index == i)
          if found == none { none } else { tint(found.group) }
        }
        for points in r.r { filled.push((p: points, fill: fill, b: r.b, g: i)) }
      }
    }
    let filled = largest-first(filled)
    (m.rings)(filled, stroke: 0.4pt + luma(150))
    if m.elevation {
      // (each region's rings its group: their sides along the meridian its own)
      let outlined = picked.enumerate().map(((j, i)) => (j, file.at(level).at(i))).filter(((_, r)) => near-frame(r.b))
        .map(((j, r)) => r.r.map(points => (p: points, b: r.b, g: j))).join(default: ())
      (m.rings)(outlined, stroke: 1pt + luma(40))
    }
  }
}

// The shades' shapes of one's own: each feature in its class's shade, outlined thin (a
// choropleth of one's own areas: cantons, catchments), each polygon its holes left empty
#let draw-shaded-shapes(m) = {
  let (sets, groups-n, shape-pages, tint, ..) = m
  // (every ring's sides cut every degree, on the page at once)
  let shapes = range(groups-n, sets.len()).map(i => sets.at(i).at("shapes", default: ()).map(polygon => (i, polygon))).join(default: ())
  let paged = each-through(shape-pages, shapes.map(((_, polygon)) => polygon.map(r => (p: r, densify: "ring"))))
  for ((i, _), rings) in shapes.zip(paged) {
    place(curve(fill: tint(i), fill-rule: "even-odd", stroke: 0.4pt + luma(110),
      ..rings.map(r => (curve.move(r.first()), ..r.slice(1).map(curve.line), curve.close())).join()))
  }
}

// Zones: tinted, their outline dashed (the borders between their parts left out: one
// area); one spanning cities rounded around them
#let draw-zones(m) = {
  let (zone-sets, zone-areas, zone-towns, drawn-of, regions-of, shape-pages, pages, zone-ink, zone-tint, ..) = m
  for (i, (z, (zas, zts))) in zone-sets.zip(zone-areas.zip(zone-towns)).enumerate() {
    let colour = zone-ink(i)
    let line = (paint: colour, thickness: 1.3pt, dash: "dashed", join: "round")
    let rings = (z.countries.map(drawn-of).join(default: ()) + zas.map(a => regions-of(a.at.code).at(a.at.level).at(a.at.index).r).join(default: ())).map(points-of)
    if not m.elevation {
      (m.rings)(rings.map(points => (p: points)), fill: zone-tint(i))
    }
    // (an edge two of its parts share is inside it)
    let key(a, b) = if (a.at(0), a.at(1)) < (b.at(0), b.at(1)) { repr((a, b)) } else { repr((b, a)) }
    let count = (:)
    for points in rings {
      for (a, b) in (..points, points.first()).windows(2) { let k = key(a, b); count.insert(k, count.at(k, default: 0) + 1) }
    }
    // (its rings, around and shape on the page at once: each ring on one side of the world, never
    // a stroke across the page; around's and the shape's sides cut every degree)
    let around = z.around.len() >= 3
    let paged = shape-pages(rings.map(points => (p: points, densify: none)) + (if around { ((p: z.around, densify: "ring"),) } else { () })
      + z.shape.join(default: ()).map(r => (p: r, densify: "ring")))
    let shape-paged = split-as(paged.slice(rings.len() + if around { 1 } else { 0 }), z.shape)
    for (points, on-page) in rings.zip(paged.slice(0, rings.len())) {
      let run = ()
      let on-page = (..on-page, on-page.first())
      for (j, (a, b)) in (..points, points.first()).windows(2).enumerate() {
        if count.at(key(a, b)) == 1 {
          if run.len() == 0 { run.push(on-page.at(j)) }
          run.push(on-page.at(j + 1))
        } else if run.len() > 0 {
          if run.len() >= 2 { polyline(run, line) }
          run = ()
        }
      }
      if run.len() >= 2 { polyline(run, line) }
    }
    if zts.len() > 0 {
      let outline = rounded-hull(pages(zts.map(c => (c.x, c.y))), 9pt)
      place(polygon(fill: zone-tint(i), stroke: line, ..outline))
    }
    if around { place(polygon(fill: zone-tint(i), stroke: line, ..paged.at(rings.len()))) }
    // (its shape: each polygon with its holes, one path, the holes left out)
    for rings in shape-paged {
      place(curve(fill: zone-tint(i), fill-rule: "even-odd", stroke: line,
        ..rings.map(r => (curve.move(r.first()), ..r.slice(1).map(curve.line), curve.close())).join()))
    }
  }
}

// A zoom inset's ground (zoomed, zoom-areas'): what orients a reader at its scale, light, under
// its places: its countries' first-level divisions' borders, thin and grey, and the atlas's
// rivers crossing it, thin and pale (those asked drawn over them, as on the map); the coasts are
// the countries' own outlines. A past year's: no divisions (its states have none: regions are
// today's countries')
#let draw-context(m) = {
  let (zoomed, near-frame, regions-of, fine, past, ..) = m
  let units = (if past { () } else { zoomed.homes }).map(code => regions-of(code).units.filter(r => near-frame(r.b))
    .map(r => r.r.map(points => (p: points, b: r.b))).join(default: ())).join(default: ())
  (m.rings)(units, stroke: 0.4pt + luma(170))
  let fine-rivers = if fine { fine-places-file("rivers.cbor") } else { () }
  // (their runs within the frame, all at once)
  let rivers = places-file("rivers.cbor").filter(r => near-frame(r.b)).map(river => (kind: "cut",
    l: if fine and "l" in fine-rivers.at(river.index) { fine-rivers.at(river.index).l } else { river.l }))
  for lines in (m.lines-of)(rivers) {
    for line in lines { polyline(line, (paint: rgb("#8db8e0"), thickness: 0.7pt, join: "round", cap: "round")) }
  }
}

// Over the areas: the lines by their points, the regions flows leave from or go to, the
// countries shown's outlines, the polar circle
#let draw-outlines(m) = {
  let (traced, traced-at, flow-zones: zones, shown, pole, s, sign, drawn-of, approximate, dashed, elevation, ..) = m
  let states = m.states
  // Lines by their points, in their style
  for (l, pts) in traced.zip(traced-at) {
    if pts.len() >= 2 { polyline(pts, line-styles.at(l.style)) }
  }
  // The regions flows leave from or go to, in their flow's colour
  // (with the elevation, outlined alone, thicker: the land's tints are its altitude's)
  let places = zones.map(z => {
    let (fill, stroke) = if elevation { (none, 1pt + z.colour) } else { (z.colour.lighten(72%), 0.5pt + z.colour.lighten(20%)) }
    z.places.filter(p => "rings" in p).map(p => p.rings.map(points => (p: points, fill: fill, stroke: stroke))).join(default: ())
  }).join(default: ())
  (m.rings)(places)
  let outlines = shown.map(code => drawn-of(code).map(points => (p: points, b: states().at(code).b, g: code))).join(default: ())
  let parts = (m.ring-parts)(outlines, stroke: 0.7pt + black)
  let approximates = shown.filter(approximate)
  let dashes = dashed(approximates.map(code => (code, white, 0.7pt, black)))
  for code in shown {
    for (r, (now, _)) in outlines.zip(parts).filter(((r, _)) => r.g == code) { now }
    if approximate(code) { dashes.at(approximates.position(c => c == code)) }
  }
  // Centred on a pole: its polar circle, dashed
  if pole != none {
    let circle = PARALLELS.find(p => p.at > 60).at
    let circle-points = (m.lines-of)(((kind: "flat", l: (range(181).map(i => (i * 2 * s - 180 * s, sign * circle * s)),)),)).first().first()
    polyline(circle-points, (paint: rgb("#1f5a8f"), thickness: 0.6pt, dash: "dashed"))
  }
}

// On Equal Earth, the world's edge: the 180th meridian round it, a thin line, what lies beyond
// it white (the page's corners never a sea)
#let draw-world-edge(m) = {
  let (world-edge, bw, bh, s, ..) = m
  if not world-edge { return }
  let around = (m.plane-pages)(range(-90, 91, step: 2).map(y => (180 * s, y * s)) + range(-90, 91, step: 2).rev().map(y => (-180 * s, y * s)))
  let path(points) = (curve.move(points.first()), ..points.slice(1).map(curve.line), curve.close())
  place(curve(fill: white, fill-rule: "even-odd", stroke: none, ..path(((0pt, 0pt), (bw, 0pt), (bw, bh), (0pt, bh))), ..path(around)))
  place(curve(stroke: 0.6pt + luma(110), ..path(around)))
}

// The circles around what is too small to see
#let draw-circles(m) = {
  let (circles-at, sets, group-areas, near-frame, k, unit, pages, group-colours, groups-n, s, ..) = m
  let states = m.states
  // A region asked too small to see at this scale (Hawaii beside the United States): a
  // circle around it
  for (x, y) in circles-at {
    place(dx: x - circle-size, dy: y - circle-size, circle(radius: circle-size, stroke: 1.2pt + rgb("#d9822b")))
  }
  // A grouped country or region too small to see (Malta, Cyprus among Europe's) and apart
  // from its group's others: a circle around it in its group's colour; one beside them
  // shows by their colour (Luxembourg, Lebanon)
  // (a country's main part and those near it, its frame: not its far islands)
  let grouped-parts = sets.enumerate().map(((i, g)) => g.countries.filter(c => c not in g.ruled).map(code => (states().at(code).f, i))).join(default: ())
  grouped-parts += group-areas.map(a => {
    let largest = points-of(region(a).r.first())
    ((calc.min(..largest.map(p => p.at(0))), calc.min(..largest.map(p => p.at(1))),
      calc.max(..largest.map(p => p.at(0))), calc.max(..largest.map(p => p.at(1)))), a.group)
  })
  // A shaded one, none: a choropleth shows how values spread, each country as large as it is
  // (every country its own value, none "apart" from the others: a ring each, sixty on the
  // world's, would cover the map)
  grouped-parts = grouped-parts.filter(((_, i)) => i < groups-n)
  let circled = grouped-parts.enumerate().filter(((n, (b, i))) => {
    let grown = (b.at(0) - s, b.at(1) - s, b.at(2) + s, b.at(3) + s)  // a degree around
    let apart = grouped-parts.enumerate().all(((m, (c, j))) => m == n or j != i or not touches(grown, c))
    apart and near-frame(b) and calc.max((b.at(2) - b.at(0)) * k * unit, (b.at(3) - b.at(1)) * unit) < 10pt
  }).map(((_, part)) => part)
  // (their middles on the page at once)
  let middles = pages(circled.map(((b, _)) => ((b.at(0) + b.at(2)) / 2, (b.at(1) + b.at(3)) / 2)))
  for ((b, i), (x, y)) in circled.zip(middles) {
    place(dx: x - 7pt, dy: y - 7pt, circle(radius: 7pt, stroke: 1.4pt + palette.at(group-colours.at(i)).darken(20%)))
  }
}

// The reliefs, the lakes and the rivers
#let draw-waters(m) = {
  let (lands, lines, seas, past, year, tints, water, near-frame, fine, ..) = m
  // (with the elevation, a relief's name alone: the land's tints show it)
  let reliefs = if m.elevation { () } else { lands.enumerate().map(((j, l)) => l.item.r.map(points => (p: points, g: j, fill: tints.at(l.item.c)))).join(default: ()) }
  (m.rings)(reliefs)
  // (a lake a river drawn ends at, its course cut there: drawn as that river's water, its
  // outline the river's blue, a reservoir as thin as the river read as its course, not a gap)
  let river-ends = lines.map(l => l.item.l.map(points-of).map(p => (p.first(), p.last())).join()).join(default: ())
  // (a reservoir filled after a past map's year: not there, its river's course drawn instead)
  let filled(lake) = not past or lake.at("y", default: 0) <= year
  // (a regional map's lakes, each its fine rings, those it has)
  let fine-lakes = if fine { fine-places-file("lakes.cbor") } else { () }
  // (all of them worked out at once)
  let lake-rings = ()
  for (j, lake) in atlas().lakes.enumerate() {
    if near-frame(lake.b) and filled(lake) {
      let (x0, y0, x1, y1) = lake.b
      let fed = river-ends.any(((x, y)) => x >= x0 - 5 and x <= x1 + 5 and y >= y0 - 5 and y <= y1 + 5)
      let rings = if fine and "r" in fine-lakes.at(j) { fine-lakes.at(j).r } else { lake.r }
      let (fill, stroke) = if fed { (rgb("#b5d2ec"), (paint: rgb("#3b7dc4"), thickness: 1.1pt, join: "round")) } else { (water, 0.3pt + luma(160)) }
      lake-rings += rings.map(points => (p: points, l: UNSEEN, fill: fill, stroke: stroke))
    }
  }
  (m.rings)(lake-rings)
  // (a lake asked: its rings a group, their sides along the meridian its own)
  let lakes = seas.enumerate().filter(((_, w)) => w.item.lake).map(((j, w)) => w.item.r.map(points => (p: points, g: j))).join(default: ())
  (m.rings)(lakes, fill: rgb("#b5d2ec"), stroke: 0.3pt + luma(160))
  // (a past map: a river's course through the reservoirs not filled yet too; every river's runs
  // within the frame at once)
  let courses = lines.map(l => (kind: "runs", l: l.item.l + if past {
    l.item.at("h", default: ()).filter(under => under.y > year).map(under => under.l).join(default: ())
  } else { () }))
  for (l, drawn) in lines.zip((m.lines-of)(courses)) {
    // (a river that runs only in the rains, Australia's Cooper Creek: dashed)
    let stroke = (paint: rgb("#3b7dc4"), thickness: 1.1pt, join: "round", cap: "round",
      dash: if l.item.at("i", default: 0) == 1 { (3pt, 2pt) } else { none })
    for line in drawn { polyline(line, stroke) }
  }
}

// The grid asked (grid: true or a step): its parallels and meridians, thin and grey, under the
// parallels named, the routes and the names (the equator left to the parallels when they are
// drawn); centred on a pole, its parallels circles round it, its meridians rays from it (but
// every 90°, from its first parallel on: never a knot at the pole), its parallels' labels
// where grid-labels put them
#let draw-grid(m, parallels) = {
  let (grid, grid-labels, bw, bh, pole, ..) = m
  if grid == none { return }
  let stroke = 0.4pt + luma(130)
  // (on a conic: each line as drawn, an arc, a line to the apex)
  if grid.at("arcs", default: false) {
    for p in grid.lats.filter(p => not (parallels and p.at == 0)) + grid.lons {
      polyline(p.line, stroke)
    }
    return
  }
  if pole == none {
    for p in grid.lats.filter(p => not (parallels and p.at == 0)) { place(line(start: (0pt, p.y), end: (bw, p.y), stroke: stroke)) }
    for p in grid.lons { place(line(start: (p.x, 0pt), end: (p.x, bh), stroke: stroke)) }
    return
  }
  let (ox, oy) = ((m.px)(0), (m.py)(0))
  for p in grid.lats { place(dx: ox - p.r, dy: oy - p.r, circle(radius: p.r, stroke: stroke)) }
  for p in grid.lons {
    let (dx, dy) = (calc.sin(p.at * 1deg), m.sign * calc.cos(p.at * 1deg))
    place(line(start: (ox + dx * p.start, oy + dy * p.start), end: p.to, stroke: stroke))
  }
  for ((x, y), body, ..) in grid-labels { place(dx: x, dy: y, body) }
}

// The parallels asked: those the frame crosses, dashed, each named where it hides no name
// nor dot: at the map's right edge, else its left (centred on a pole: circles round it,
// named below the pole, else above, left, right), none where all would
#let draw-parallels(m) = {
  let (placed, marks, bw, bh, s, lang, pole, sign, cy, h, unit, px, py, family, frame, ..) = m
  // (and a polar grid's labels)
  let taken = (placed + m.grid-labels).map(((at, _, _, (w, h))) => (at.at(0), at.at(1), at.at(0) + w, at.at(1) + h)) + marks.map(
    ((x, y)) => (x - 3pt, y - 3pt, x + 3pt, y + 3pt))
  let free((x, y), m) = x >= 0pt and y >= 0pt and x + m.width <= bw and y + m.height <= bh and taken.all(b =>
    b.at(2) < x or b.at(0) > x + m.width or b.at(3) < y or b.at(1) > y + m.height)
  // (on a conic: each one's arc across the frame's longitudes, a point a degree, on the page at once)
  let arcs = if family == "curved" {
    let along = PARALLELS.map(par => range(calc.floor(frame.at(0) / s) - 1, calc.ceil(frame.at(2) / s) + 2).map(x => (x * s, par.at * s)))
    each-through(m.plane-pages, along)
  }
  for (n, par) in PARALLELS.enumerate() {
    let y = par.at * s
    let name = text(7.5pt, style: "italic", fill: luma(60), par.names.at(if lang == none { "en" } else { lang }))
    let m = measure(name)
    let line-style = (paint: luma(80), thickness: if par.at == 0 { 0.8pt } else { 0.6pt }, dash: (3pt, 2pt))
    // (on a conic: its arc across the frame's longitudes, named where it meets an edge)
    if family == "curved" {
      if y < frame.at(1) or y > frame.at(3) { continue }
      let arc = arcs.at(n)
      polyline(arc, line-style)
      // (where it meets the right edge, the left, else the top or the bottom: its name beside)
      let (yr, yl, xt, xb) = (crossing(arc, 0, bw), crossing(arc, 0, 0pt), crossing(arc, 1, 0pt), crossing(arc, 1, bh))
      let spots = ((bw - m.width - 3pt, yr), (3pt, yl)).filter(q => q.at(1) != none).map(((x, y)) => (x, y - m.height - 2pt))
      spots += (xt, xb).filter(x => x != none).map(x => ((x + 3pt, 3pt), (x - m.width - 3pt, 3pt), (x + 3pt, bh - m.height - 3pt),
        (x - m.width - 3pt, bh - m.height - 3pt))).join(default: ())
      // (one ending within the frame, on Equal Earth's oval: named at its eastern end, else its western)
      let inside = arc.filter(((x, y)) => x >= 0pt and x <= bw and y >= 0pt and y <= bh)
      if inside.len() > 0 {
        let (e, w) = (inside.last(), inside.first())
        spots += ((e.at(0) - m.width - 3pt, e.at(1) - m.height - 2pt), (w.at(0) + 3pt, w.at(1) - m.height - 2pt))
      }
      let spot = spots.find(q => free(q, m))
      if spot != none {
        place(dx: spot.at(0), dy: spot.at(1), haloed(name))
        taken.push((spot.at(0), spot.at(1), spot.at(0) + m.width, spot.at(1) + m.height))
      }
      continue
    }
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
  let (trips, ink, plane, pole, full, family, middle-x, ..) = m
  // (on a plane, a way across the meridian opposite its middle (Magellan's across the Pacific on
  // Equal Earth's world) cut there, each piece on its own side: seam-pieces; none centred on a
  // pole, every way whole)
  let pieces(way) = if family != "curved" or way.len() < 2 { (way,) } else { seam-pieces(way, middle-x, full) }
  // (each way's pieces, a turn east or west too, through the plane (each side cut every degree
  // first; centred on a pole, the way as drawn: the clip of the page cuts it), on the page, thinned,
  // its end's place last; none where it misses the frame: all at once)
  let moves = if plane { (0,) } else { range(-2, 3).map(j => j * full) }
  let asked = trips.map(t => moves.map(d => (if plane { pieces(t.way) } else { (t.way,) }).map(p => (p: p, shift: d)))).join(default: ())
  let found = each-through(m.ways-of, asked)
  for (i, t) in trips.enumerate() {
    let colour = ink(i)
    let line = (paint: colour, thickness: 1.5pt, join: "round", cap: "round", dash: if t.by == "land" { "dashed" } else { none })
    for (e, d) in moves.enumerate() {
      let parts = found.at(i * moves.len() + e)
      // (its middle's arrowhead on its longest piece, its end's on its last)
      let longest = range(parts.len()).sorted(key: j => -parts.at(j).at(0)).first()
      for (j, (_, kept)) in parts.enumerate() {
        if kept == none or kept.len() < 2 { continue }
        // Its end short of the place's dot, the arrowhead there, pointing the way it comes from
        // 8pt back (not the last few steps of a port's mouth): on its last piece
        let end = none
        if j == parts.len() - 1 {
          let back = range(kept.len() - 1).rev().find(j => unit-of(kept.at(j), kept.last()).at(2) >= 8)
          let (ux, uy, _) = unit-of(kept.at(if back == none { 0 } else { back }), kept.last())
          let tip = (kept.last().at(0) - ux * (dot + 0.8pt), kept.last().at(1) - uy * (dot + 0.8pt))
          kept.last() = (tip.at(0) - ux * 4pt, tip.at(1) - uy * 4pt)
          end = (tip, ux, uy)
        }
        polyline(kept, line)
        if end != none { head(end.at(0), end.at(1), end.at(2), 6pt, colour) }
        if j != longest { continue }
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

// The zoom insets' areas, the proportional circles, the icons, the rings, the peaks, the dots,
// the capes' dots, the names: the larger marks under the smaller (a dot beside a peak's ▲ or an
// icon over it, never under it)
#let draw-marks(m) = {
  let (bubbles, rings-at, peaks-at, marks, drawable, glyphs, ticks, placed, ..) = m
  // Each zoom inset's area: a rectangle
  for (x, y, w, h) in m.zoom-frames {
    place(dx: x, dy: y, rect(width: w, height: h, stroke: zoom-ink))
  }
  // Proportional circles, the largest under
  for b in bubbles.sorted(key: b => -b.r / 1pt) {
    let (x, y) = b.at
    place(dx: x - b.r, dy: y - b.r, circle(radius: b.r, fill: rgb(214, 47, 47, 70), stroke: 0.8pt + rgb("#b52020")))
  }
  for (i, (x, y)) in marks.enumerate().filter(((i, _)) => drawable.at(i)) {
    place(dx: x - icon-size / 2, dy: y - icon-size / 2, glyphs.at(i))
  }
  for (x, y) in rings-at {
    place(dx: x - ring-size, dy: y - ring-size, circle(radius: ring-size, fill: rgb("#b5d2ec"), stroke: 1.2pt + rgb("#1f5a8f")))
  }
  // A peak's ▲ in a relief's brown; a volcano's red, its top cut (its crater): told apart in
  // black and white too
  for p in peaks-at {
    let ((x, y), r) = (p.at, peak-size)
    let top = if p.volcano { ((x + r * 0.35, y - r * 0.8), (x - r * 0.35, y - r * 0.8)) } else { ((x, y - r),) }
    place(polygon(fill: if p.volcano { rgb("#c8381e") } else { rgb("#6b4a1f") },
      stroke: (paint: white, thickness: 0.6pt, join: "round"), (x - r, y + r * 0.8), (x + r, y + r * 0.8), ..top))
  }
  for (i, (x, y)) in marks.enumerate().filter(((i, _)) => not drawable.at(i)) {
    // (an icon not found: the app reads its word in it)
    if glyphs.at(i) != none { place(dx: x, dy: y, glyphs.at(i)) }
    place(dx: x - dot, dy: y - dot, circle(radius: dot, fill: rgb("#d62f2f"), stroke: 0.6pt + white))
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
