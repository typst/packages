// The map's names: the marks' sizes, the towns', areas', flows' and countries' labels, the
// places passed, each placed where it fits.

#import "geometry.typ": *
#import "names.typ": *
#import "ways.typ": *
#import "read.typ": *

// A name on the map with a halo: its letters first in white, thick, then in their own colour over
// them, legible over a line, a border or a coast without the pale box that lightened a region's
// colour around it (Normandy's orange under its name)
// (its box kept, filled with nothing to see: the place a name takes, as the map placed it)
#let haloed(body) = box(fill: white.transparentize(100%), {
  place(top, { set text(stroke: (paint: white, thickness: 1pt, join: "round", cap: "round")); body })
  body
})

// The marks' sizes on the page: a city's dot, a name's gap to it, an icon, a small water's ring,
// a small region's circle
#let dot = 2.4pt

#let gap = 2.5pt

#let icon-size = 11pt

#let ring-size = 4pt

#let circle-size = 9pt

// The towns on the page, their circles and icons, their names wanted: (marks, most-valued,
// bubble-r, bubbles: the proportional circles, glyphs: the icons, drawable, wanted: the names to
// place, the towns' first)
#let town-labels(m) = {
  let (towns, town-icons, values, valued, draw-icon, page, quiet, number-of, numbered, lang, ..) = m
  let marks = towns.map(t => page((t.city.x, t.city.y)))
  // Proportional circles: the largest value's 11pt its radius, each other's area as
  // its value (its radius as the root of its share), never smaller than a dot
  let most-valued = if values.len() == 0 { none } else { calc.max(..values.values()) }
  let value-of(t) = { let found = valued.find(c => c.city == t.city); if found == none { none } else { found.value } }
  let bubble-r(v) = calc.max(dot, 11pt * calc.sqrt(v / most-valued))
  let bubbles = towns.enumerate().filter(((_, t)) => t.name != none and value-of(t) != none).map(((i, t)) => (
    index: i, at: marks.at(i), r: bubble-r(value-of(t)),
  ))
  // Icons: drawn by the icons' function at their place instead of its dot (one it has no icon
  // for: its dot, the word kept for the app to tell); names keep clear of them
  let glyphs = towns.enumerate().map(((i, t)) => {
    let spec = town-icons.at(i, default: none)
    if spec == none or draw-icon == none { none } else { draw-icon(spec.word, size: icon-size) }
  })
  let drawable = glyphs.map(g => g != none and measure(g).width > 0pt)
  let wanted = ()
  for (i, t) in towns.enumerate() {
    if t.name == none or quiet("cities", t.name) { continue }
    let mark = bubbles.find(b => b.index == i)
    wanted.push((at: marks.at(i), dot: true, mark: if drawable.at(i) { icon-size / 2 + 0.5pt } else if mark == none { dot } else { calc.max(dot, mark.r) },
      marked: number-of("cities", t.name) != none,
      body: { let n = number-of("cities", t.name); if n != none { numbered(n, "cities") } else {
        text(8pt, weight: if t.city.cap { "bold" } else { "regular" }, label-of(t.name, t.city, lang)) } }))
  }
  (marks: marks, most-valued: most-valued, bubble-r: bubble-r, bubbles: bubbles, glyphs: glyphs,
    drawable: drawable, wanted: wanted)
}

// The names of the regions, reliefs, waters and rivers asked wanted: (wanted, circles-at: the
// circles round regions too small to see, rings-at: the rings at waters too small, small-water)
#let area-labels(m) = {
  let (areas, lands, seas, lines, wanted, quiet, number-of, numbered, lang, page, place-of, river-place, near-frame, k, unit, ..) = m
  // (`yields`: a name left out where its least covering spot would lie over another name,
  // never laid on it: a relief's, a river's, a sea's, whose place is seen without it; over a
  // line or a dot as ever; a city's, a region's, a country's asked always written)
  // (`kind`: its places' numbers, `numbers`', in place of their names: never left out)
  let named(items, find, style, kind, yields: false) = items.map(it => (it, find(it), number-of(kind, it.name))).filter(((_, p, _)) => p != none).map(((it, p, n)) => (
    at: page(p), dot: false, yields: yields and n == none, marked: n != none,
    body: if n != none { numbered(n, kind) } else { style(label-of(it.name, it.at("item", default: none), lang)) },
  ))
  // A region asked too small to see at this scale (Hawaii beside the United States, an
  // island far from its country): a circle around it, its name beside the circle
  let circled(a) = {
    let largest = region(a).r.first()  // its largest part (an archipelago's main island)
    let b = (calc.min(..largest.map(p => p.at(0))), calc.min(..largest.map(p => p.at(1))),
             calc.max(..largest.map(p => p.at(0))), calc.max(..largest.map(p => p.at(1))))
    if near-frame(b) and calc.max((b.at(2) - b.at(0)) * k * unit, (b.at(3) - b.at(1)) * unit) < 10pt {
      page(((b.at(0) + b.at(2)) / 2, (b.at(1) + b.at(3)) / 2))
    } else { none }
  }
  let circles-at = areas.map(circled).filter(c => c != none)
  for a in areas.filter(a => not quiet("regions", a.name)) {
    let c = circled(a)
    if c != none {
      let n = number-of("regions", a.name)
      wanted.push((at: c, dot: true, mark: circle-size, crowd: true, body: if n != none { numbered(n, "regions") } else { text(7.5pt, fill: luma(40), label-of(a.name, region(a), lang)) }))
    } else {
      wanted += named(((name: a.name, item: region(a), at: a.at),), a => place-of(a.item), n => text(7.5pt, fill: luma(40), n), "regions")
    }
  }
  wanted += named(lands.filter(l => not quiet("reliefs", l.name)), l => place-of(l.item), n => text(8pt, style: "italic", fill: rgb("#6b4a1f"), n), "reliefs", yields: true)
  // A water too small to see at this scale (a strait, a canal, a lake on a world map: less
  // than 10pt across), or a point (a passage the atlas has no area for): a ring at its place,
  // its name beside it, further off if need be, a line leading to it
  let small-water(item) = item.r.len() == 0 or calc.max((item.b.at(2) - item.b.at(0)) * k * unit, (item.b.at(3) - item.b.at(1)) * unit) < 10pt
  let sea-places = seas.map(w => (w, place-of(w.item))).filter(((_, p)) => p != none)
  let rings-at = sea-places.filter(((w, _)) => small-water(w.item)).map(((_, p)) => page(p))
  wanted += sea-places.filter(((w, _)) => not quiet("waters", w.name)).map(((w, p)) => {
    let small = small-water(w.item)
    // (a water too small to see: its ring's name always written, the ring alone names nothing)
    let n = number-of("waters", w.name)
    (at: page(p), dot: small, mark: if small { ring-size } else { dot }, crowd: small, yields: not small and n == none, marked: n != none,
      body: if n != none { numbered(n, "waters") } else { text(8pt, style: "italic", fill: rgb("#1f5a8f"), label-of(w.name, w.item, lang)) })
  })
  wanted += named(lines.filter(l => not quiet("rivers", l.name)), l => river-place(l.item), n => text(7.5pt, style: "italic", fill: rgb("#1f5a8f"), n), "rivers", yields: true)
  (wanted: wanted, circles-at: circles-at, rings-at: rings-at, small-water: small-water)
}

// Flows: a curved arrow each, from its start to its end (shortened by a dot), drawn where
// its middle is seen; as wide as its value ranks among theirs (the least the thinnest, the
// largest the widest: told apart at a glance); never shorter than its arrowhead's reach
#let flow-curves(m) = {
  let (arrows, trips, kinds, ink, pole, page, px, py, seen-x, ..) = m
  let flowing = arrows.filter(f => f.value != none).map(f => f.value)
  let (least, most) = if flowing.len() == 0 { (none, none) } else { (calc.min(..flowing), calc.max(..flowing)) }
  let shortest = 22pt
  let curves = arrows.map(f => {
    let (ax, ay) = f.from.at
    let (bx, by) = (ax + east(f.to.at.at(0) - ax), f.to.at.at(1))
    let d = seen-x((ax + bx) / 2) - (ax + bx) / 2
    let (a, b) = if pole != none { (page(f.from.at), page(f.to.at)) } else { ((px(ax + d), py(ay)), (px(bx + d), py(by))) }
    let (dx, dy) = (b.at(0) - a.at(0), b.at(1) - a.at(1))
    let length = calc.sqrt(calc.pow(dx / 1pt, 2) + calc.pow(dy / 1pt, 2)) * 1pt
    let (ux, uy) = if length > 0pt { (dx / length, dy / length) } else { (1, 0) }
    // Too short to see (neighbours on a world map): lengthened both ways along it
    if length < shortest {
      let (mx, my) = (a.at(0) + dx / 2, a.at(1) + dy / 2)
      (a, b) = ((mx - ux * shortest / 2, my - uy * shortest / 2), (mx + ux * shortest / 2, my + uy * shortest / 2))
      (dx, dy, length) = (ux * shortest, uy * shortest, shortest)
    }
    // Bent to its left by a sixth of its length
    let c = (a.at(0) + dx / 2 + uy * length / 6, a.at(1) + dy / 2 - ux * length / 6)
    let width = if f.value == none or least == none { 2pt } else if most == least { 3pt } else {
      1.5pt + 4pt * (f.value - least) / (most - least)
    }
    let colour = ink(trips.len() + kinds.position(k => k == f.kind))
    // A city's end short of its dot
    let (ga, gb) = (if f.from.places.len() == 1 and f.from.places.first().kind == "city" { dot + 1.5pt } else { 1pt },
      if f.to.places.len() == 1 and f.to.places.first().kind == "city" { dot + 1pt } else { 1pt })
    (a: a, b: b, c: c, width: width, colour: colour, label: f.label, gaps: (ga, gb), length: length)
  })
  curves
}

// The flows' names wanted, and those of the regions several places make: (wanted, flow-zones:
// those regions, each its places and its flow's colour)
#let flow-labels(m) = {
  let (arrows, curves, wanted, page, ..) = m
  // A long name (a region's, a flow's) on two lines: a world map is narrow for it
  let wrapped(body) = {
    let wide = measure(body).width
    if wide <= 75pt { body } else { box(width: wide / 2 + 12pt, align(center, text(hyphenate: false, body))) }
  }
  wanted += curves.filter(c => c.label != none).map(c => (
    at: ((c.a.at(0) + 2 * c.c.at(0) + c.b.at(0)) / 4, (c.a.at(1) + 2 * c.c.at(1) + c.b.at(1)) / 4),
    dot: false, body: wrapped(text(7.5pt, weight: "bold", fill: c.colour.darken(25%), c.label)),
  ))
  // A region several places make: tinted in its flow's colour, named at its places' middle,
  // each weighed by its size (a country's main part; another place a little)
  let zones = ()
  for (f, c) in arrows.zip(curves) {
    for s in (f.from, f.to).filter(s => s.name != none) {
      if zones.any(z => z.name == s.name) { continue }
      let points = unwrapped(s.places.map(p => p.xy))
      let weights = s.places.map(p => if p.kind == "country" { size(p.f) } else { 0 } + 1)
      let total = weights.sum()
      let (x, y) = range(2).map(e => points.zip(weights).map(((q, w)) => q.at(e) * w).sum() / total)
      zones.push((name: s.name, places: s.places, colour: c.colour))
      wanted.push((at: page((x, y)), dot: false, body: wrapped(text(7.5pt, weight: "bold", fill: c.colour.darken(35%), s.name))))
    }
  }
  (wanted: wanted, flow-zones: zones)
}

// The names of the places routes and flows pass wanted: (wanted, rings-at, ticks: the capes'
// dots)
#let passed-labels(m, cities, waters, reliefs) = {
  let (regions, towns, trips, arrows, rings-at, wanted, inside, seen-x, page, small-water, lang, ..) = m
  // The places routes and flows pass, named when they aren't already (a city by its dot):
  // a cape, a canal, a sea or strait where the way goes, a country or a part of the world
  let said = cities + regions + waters + reliefs + towns.map(t => t.name)
  // (each with the point it is named nearest: a sea between two places, halfway from one to
  // the other; else where the way meets it)
  let passed = trips.map(t => {
    let at = if t.by == "sea" { t.at } else { t.stops.map(p => p.xy) }
    t.stops.zip(at).enumerate().map(((i, (p, a))) => {
      let (before, after) = (at.at(i - 1, default: none), at.at(i + 1, default: none))
      let toward = if i == 0 or before == none or after == none or a == none { a } else {
        (before.at(0) + east(after.at(0) - before.at(0)) / 2, (before.at(1) + after.at(1)) / 2)
      }
      (p, a, toward)
    })
  }).join(default: ())
  // (a flow's end: named where its arrow leaves or comes)
  passed += arrows.map(f => (f.from, f.to).filter(e => e.places.len() == 1).map(e => (e.places.first(), e.at, e.at))).join(default: ())
  let water-style(n) = text(7.5pt, style: "italic", fill: rgb("#1f5a8f"), n)
  let ticks = ()  // a cape's small dot
  for (p, at, toward) in passed {
    if p.kind == "city" or p.name in said or at == none { continue }
    said.push(p.name)
    // (a sea or an ocean named on itself: its own place nearest that point, in the frame; a
    // strait's is the strait)
    // (a continent or a mountain range: its spot nearest where the way or the arrow meets it,
    // Europe's south-west for an arrow from it to West Africa, not Russia's middle)
    let (x, y) = if p.kind == "relief" and p.at("spots", default: ()).len() > 1 {
      p.spots.sorted(key: q => far(q, toward)).first()
    } else if p.kind in ("country", "relief") { p.xy } else if p.kind == "water" {
      let spots = p.spots.map(((sx, sy)) => (toward.at(0) + east(sx - toward.at(0)), sy))
      let seen = spots.filter(((sx, sy)) => inside((seen-x(sx), sy)))
      (if seen.len() > 0 { seen } else { (at,) }).sorted(key: q => far(q, toward)).first()
    } else { at }
    let style = if p.kind in ("country", "relief") { n => text(7.5pt, fill: luma(40), n) } else { water-style }
    // (a strait or a canal too small to see: a ring at its place, as waters' are, its name
    // beside it, not over the way)
    let small = p.kind == "canal" or (p.kind == "water" and small-water((r: p.rings, b: bounds(p.rings))))
    if small { rings-at.push(page((x, y))) }
    wanted.push((at: page((x, y)), dot: p.kind == "cape" or small, mark: if small { ring-size } else { dot }, crowd: small,
      body: style(label-of(p.name, p.at("item", default: none), lang))))
    if p.kind == "cape" { ticks.push(page((x, y))) }
  }
  (wanted: wanted, rings-at: rings-at, ticks: ticks)
}

// The countries' names (a map of several countries: Southern Africa's; asked with
// `labels: (countries: true)`, the grouped ones too): (name, code, asked) each
#let countries-to-name(m, countries, names) = {
  let (shown-by, shown, sets, zone-sets, past, as-country, quiet, number-of, cy, h, left, right, ..) = m
  let all = (m.states)()
  let to-name = if names == false { () } else {
    // (a part of the world: each of its countries by its own name)
    // (each with whether it was asked by itself: a country listed alone, or every one with
    // `labels: (countries: true)`, named even too small for its name, beside it with a line; one of a part
    // of the world only where its name fits on its land)
    let listed = countries.zip(shown-by).map(((n, codes)) => if codes.len() == 1 { ((n, codes.first()),) } else {
      // (by its English name: written in the page's language, label-of)
      codes.map(c => (name-in(all.at(c), "en"), c, names == true))
    }).join(default: ()).map(t => if t.len() == 2 { (..t, true) } else { t })
    if names == true {
      // (the shorter of the description's name and the atlas's: "France", not a past year's
      // official "Troisième République française"; "Tchéquie", not "République tchèque")
      listed += sets.map(g => g.countries.zip(g.names).filter(((c, _)) => c not in g.ruled and c not in shown)
        .map(((c, n)) => ((n, all.at(c).n.first(default: n)).sorted(key: m => m.len()).first(), c, true))).join(default: ())
      listed += zone-sets.map(z => z.countries).join(default: ()).filter(c => c not in shown).map(c => (if past { all.at(c).n.first() } else { name-in(all.at(c), "en") }, c, true))
      // (no country asked, grouped or in a zone, a map framed on a part of the world or a past
      // year's: the states within the frame, each where its name fits, as a part of the world's)
      if shown.len() == 0 and sets.len() == 0 and zone-sets.len() == 0 {
        let (y0, y1) = (cy - h / 2, cy + h / 2)
        listed += all.pairs().filter(((c, x)) => "f" in x and x.n.len() > 0 and x.f.at(0) < right and x.f.at(2) > left and x.f.at(1) < y1 and x.f.at(3) > y0)
          .map(((c, x)) => (if past { x.n.first() } else { name-in(x, "en") }, c, false))
      }
    }
    // (`auto`: the countries asked, two or more, a part of the world counting its own)
    // (a country asked marked named by its mark whatever: an exercise's map of one country)
    if names == auto and shown-by.join(default: ()).dedup().len() < 2 { listed.filter(((n, _, asked)) => asked and number-of("countries", n) != none) } else { listed.dedup(key: ((_, c, _)) => c) }
  }
  // (a region asked that the atlas has as a country, shown as one: named as any region asked,
  // whatever the countries' names, unless the regions' are not written)
  let to-name = (to-name + as-country.filter(n => not quiet("regions", n)).map(n => (n, country-code(n), true)))
    .dedup(key: ((_, c, _)) => c)
  to-name
}

// The countries' names wanted: on their land, else beside it with a line
#let country-labels(m, to-name) = {
  let (wanted, past, pole, page, bw, bh, left, right, cy, h, k, unit, outline, quiet, number-of, numbered, lang, ..) = m
  let all = (m.states)()
  if to-name.len() > 0 {
    for (name, code, asked) in to-name {
      if asked and quiet("countries", name) { continue }
      let c = all.at(code)
      let number = if asked { number-of("countries", name) }
      let name = label-of(name, c, lang)
      // (a past state's name, as Wikidata's French writes it, "royaume de Saxe": on the map
      // with a capital, as every name there)
      let name = if past and name.len() > 0 { let cs = name.clusters(); upper(cs.first()) + cs.slice(1).join(default: "") } else { name }
      // (its name's point: atlas.cbor's, a past state's alike; ways.cbor, three times larger, read
      // only for routes and flows)
      let at = if "at" in c { c.at } else {
        ((c.f.at(0) + c.f.at(2)) / 2, (c.f.at(1) + c.f.at(3)) / 2)
      }
      // (its place out of the frame, a frame cut on another place or a map centred on a pole:
      // named at the middle of its part the frame holds when that is its land, a sprawling
      // empire cut to the others; else not named, as a city out of it; its name moved in would
      // name another land)
      let (ax, ay) = page(at)
      if ax < 0pt or ax > bw or ay < 0pt or ay > bh {
        if pole != none { continue }
        let (x0, y0) = (calc.max(c.f.at(0), left), calc.max(c.f.at(1), cy - h / 2))
        let (x1, y1) = (calc.min(c.f.at(2), right), calc.min(c.f.at(3), cy + h / 2))
        if x0 >= x1 or y0 >= y1 { continue }
        at = ((x0 + x1) / 2, (y0 + y1) / 2)
        // (on its largest land: an island of it there, Elba on a map of Corsica, would name it
        // in the frame's corner)
        let surface(r) = calc.abs(r.enumerate().map(((i, (x, y))) => { let (u, v) = r.at(i - 1); u * y - x * v }).sum())
        if not on-land(c.r.sorted(key: r => -surface(r)).first(), at) { continue }
      }
      let (tl, br) = (page((c.f.at(0), c.f.at(3))), page((c.f.at(2), c.f.at(1))))
      // (on its land, on two lines if one is too long for it, else beside it with a line: too
      // small for its name)
      let words = name.split(" ")
      let bodies = (if number != none { numbered(number, "countries") } else { text(7pt, fill: luma(55), name) },)
      if words.len() > 1 and number == none {
        let cut = range(1, words.len()).sorted(key: i => calc.abs(words.slice(0, i).join(" ").len() - words.slice(i).join(" ").len())).first()
        bodies.push(text(7pt, fill: luma(55), {
          set par(leading: 0.3em)
          align(center, words.slice(0, cut).join(" ") + linebreak() + words.slice(cut).join(" "))
        }))
      }
      // A country not asked by itself (one of a part of the world): named only where its name
      // fits, on one line or two, within its main part's box at the map's scale (Niue,
      // Pitcairn, the Vatican on a world map: none), then on its land (the placing's probes,
      // its outline as drawn)
      if not asked and pole == none {
        let (pw, ph) = ((c.f.at(2) - c.f.at(0)) * k * unit, (c.f.at(3) - c.f.at(1)) * unit)
        bodies = bodies.filter(body => { let m = measure(body); m.width <= pw and m.height <= ph })
      }
      for body in bodies {
        wanted.push((at: page(at), dot: false, optional: true, country: code, within: if pole == none { (..tl, ..br) } else { none },
          land: if pole == none { if asked { c.r } else { outline(code) } } else { none }, body: body,
          chosen: not asked))
      }
      if asked { wanted.push((at: page(at), dot: false, country: code, far: true, body: if number != none { numbered(number, "countries") } else { text(7pt, fill: luma(55), name) })) }
    }
  }
  wanted
}

// A name's spots in their order, and how many are near its place (`near`; the others further
// off, a line leading to it). Labels: cities beside their dot (right, left, above, below); the
// others on their place (on it, above, below, right, left): the first that stays in the frame
// and on no other label or dot
#let label-tries(want, x, y, lw, lh, rad, crowd) = {
  let tries = if want.dot {
    ((x + rad + gap, y - lh / 2), (x - rad - gap - lw, y - lh / 2),
     (x - lw / 2, y - rad - gap - lh), (x - lw / 2, y + rad + gap))
  } else if want.at("far", default: false) {
    // (a country too small for its name: beside it, further each time, a line to it)
    let out = ()
    for d in (1.2, 2, 3) {
      for (ex, ey) in ((1, 0), (-1, 0), (0, -1), (0, 1), (1, -1), (-1, -1), (1, 1), (-1, 1)) {
        out.push((x + ex * (d * lh + lw / 2) - lw / 2, y + ey * d * lh * 1.5 - lh / 2))
      }
    }
    out
  } else if want.at("land", default: none) != none {
    // (a country's name: on its inmost point, else moved about it, nearest first)
    let around = ()
    for dy in (0, -1, 1, -2, 2) {
      for dx in (0, -0.5, 0.5, -1, 1) { around.push((dx, dy)) }
    }
    around.sorted(key: ((dx, dy)) => calc.abs(dx) * 2 + calc.abs(dy)).map(((dx, dy)) => (x - lw / 2 + dx * lw / 2, y - lh / 2 + dy * lh))
  } else {
    ((x - lw / 2, y - lh / 2), (x - lw / 2, y - lh * 1.6), (x - lw / 2, y + lh * 0.6),
     (x + gap, y - lh / 2), (x - gap - lw, y - lh / 2))
  }
  // With routes and flows, more names near each other: the corners around, then further,
  // then further still in eight directions, a thin line then leading to the place
  let near = if want.at("far", default: false) { 0 } else { tries.len() }
  if crowd and not want.at("far", default: false) {
    let (r, l) = (x + rad + gap, x - rad - gap - lw)
    let (above, below) = (y - rad - gap - lh, y + rad + gap)
    tries += ((r, above), (r, below), (l, above), (l, below), (x - lw / 2, above - lh), (x - lw / 2, below + lh),
      (r + lw / 2, y - lh / 2), (l - lw / 2, y - lh / 2))
    near = tries.len()
  }
  // Every map: none of those clear (names of places close together, a dot on the frame's
  // edge), further off in eight directions, a little further each time, a thin line then
  // leading to the place
  // (a country's name the map chose, one of a part of the world: on its land or not at all)
  // (a mark, an exercise's question, never left out: looked for further, a line to its place)
  for f in if want.at("chosen", default: false) { () } else if want.at("marked", default: false) { (1.6, 2.5, 3.6, 5, 6.5) } else { (1.6, 2.5, 3.6) } {
    for (ex, ey) in ((1, 0), (-1, 0), (0, -1), (0, 1), (1, -1), (-1, -1), (1, 1), (-1, 1)) {
      tries.push((x + ex * (f * lh + lw / 2) - lw / 2, y + ey * f * lh - lh / 2))
    }
  }
  (tries, near)
}

// The names placed, each at its first spot clear of the other names, the dots, the strokes and
// the frame, else where it covers least: (placed: each its spot, body, the point its line leads
// to if any, its size; traced-at: the lines by their points on the page)
#let place-names(m, labels) = {
  let (wanted, marks, drawable, traced, curves, rings-at, circles-at, moving, bw, bh, unit, cx, cy, w, h, k, spans,
    shape-page, curved, ..) = m
  let placed = ()
  let taken = ()
  // The flows' arrows: boxes along them, no name on them; the icons and the lines too
  let strokes = ()
  for (i, q) in marks.enumerate().filter(((i, _)) => drawable.at(i)) {
    strokes.push((q.at(0) - icon-size / 2, q.at(1) - icon-size / 2, icon-size, icon-size))
  }
  let traced-at = traced.map(l => shape-page(curved(l.at, closed: false)))
  for (l, pts) in traced.zip(traced-at) {
    let r = line-styles.at(l.style).thickness / 2 + 1pt
    for (a, b) in pts.windows(2) {
      let n = calc.max(1, calc.ceil((calc.abs(b.at(0) - a.at(0)) + calc.abs(b.at(1) - a.at(1))) / 4pt))
      for j in range(n + 1) {
        let (x, y) = (a.at(0) + (b.at(0) - a.at(0)) * j / n, a.at(1) + (b.at(1) - a.at(1)) * j / n)
        strokes.push((x - r, y - r, 2 * r, 2 * r))
      }
    }
  }
  for c in curves {
    let n = calc.max(2, calc.ceil(c.length / 4pt))
    for j in range(n + 1) {
      let t = j / n
      let (x, y) = range(2).map(e => calc.pow(1 - t, 2) * c.a.at(e) + 2 * (1 - t) * t * c.c.at(e) + t * t * c.b.at(e))
      let r = c.width / 2 + 1pt
      strokes.push((x - r, y - r, 2 * r, 2 * r))
    }
  }
  let overlap((ax, ay, aw, ah), (bx, by, bw2, bh2)) = (
    calc.max(0pt, calc.min(ax + aw, bx + bw2) - calc.max(ax, bx)) / 1pt * calc.max(0pt, calc.min(ay + ah, by + bh2) - calc.max(ay, by)) / 1pt
  )
  // A grid over the page, its cells' boxes by their indices: a name tried against the names,
  // dots and strokes near it only, not every one of the map's (a few hundred cities: each name
  // a few dozen tries, each against them all, half a minute)
  let cell = 30pt
  let cell-keys((bx, by, bw2, bh2)) = {
    let (i0, i1) = (calc.floor(bx / cell), calc.floor((bx + bw2) / cell))
    let (j0, j1) = (calc.floor(by / cell), calc.floor((by + bh2) / cell))
    range(i0, i1 + 1).map(i => range(j0, j1 + 1).map(j => str(i) + "," + str(j))).join()
  }
  let gridded(boxes) = {
    let g = (:)
    for (n, b) in boxes.enumerate() {
      for key in cell-keys(b) { g.insert(key, g.at(key, default: ()) + (n,)) }
    }
    g
  }
  let near-in(g, b) = cell-keys(b).map(key => g.at(key, default: ())).join(default: ()).dedup().sorted()
  let mark-boxes = marks.map(((mx, my)) => (mx - dot, my - dot, 2 * dot, 2 * dot))
  let mark-grid = gridded(mark-boxes)
  let stroke-grid = gridded(strokes)
  let taken-grid = (:)
  let countries-named = ()
  // A map of many names (more than `label-cap` places to name): a name that needs a line to
  // its place (none clear beside it) left out, the map's other names readable
  let label-cap = 60
  let crowded = (wanted.filter(w => "country" not in w).len() + wanted.filter(w => "country" in w).map(w => w.country).dedup().len()) > label-cap
  if labels {
    for (i, want) in wanted.enumerate() {
      // (a country named already, at a larger size or on its land)
      if want.at("country", default: none) in countries-named { continue }
      let (x, y) = want.at
      let size = measure(want.body)
      let (lw, lh) = (size.width, size.height)
      // (a dot's or a ring's size; a ring's name, with routes and flows, may go further)
      let rad = want.at("mark", default: dot)
      let crowd = moving or want.at("marked", default: false) or want.at("crowd", default: false)
      let (tries, near) = label-tries(want, x, y, lw, lh, rad, crowd)
      let inside-frame((ax, ay)) = ax >= 1pt and ay >= 1pt and ax + lw <= bw - 1pt and ay + lh <= bh - 1pt
      let apart((ax, ay), (bx, by, bw2, bh2)) = ax + lw <= bx or bx + bw2 <= ax or ay + lh <= by or by + bh2 <= ay
      // (with routes and flows, names a little apart: two side by side read as one)
      let room = if moving { 2pt } else { 0pt }
      let apart-name((ax, ay), (bx, by, bw2, bh2)) = apart((ax, ay), (bx - room, by - room / 2, bw2 + 2 * room, bh2 + room))
      // A name further off: its line to its place over no other name
      let lead((ax, ay)) = {
        let to = (calc.max(ax, calc.min(x, ax + lw)), calc.max(ay, calc.min(y, ay + lh)))
        let n = calc.max(2, calc.ceil(calc.abs(to.at(0) - x) / 2pt + calc.abs(to.at(1) - y) / 2pt))
        let (lx, ly) = (calc.min(x, to.at(0)), calc.min(y, to.at(1)))
        let crossed = near-in(taken-grid, (lx, ly, calc.abs(to.at(0) - x), calc.abs(to.at(1) - y))).map(m => taken.at(m))
        range(n).map(j => (x + (to.at(0) - x) * j / n, y + (to.at(1) - y) * j / n)).all(((qx, qy)) =>
          crossed.all(((bx, by, bw2, bh2)) => qx < bx or qx > bx + bw2 or qy < by or qy > by + bh2))
      }
      // A name further off read as its own place's: nearer it than any other dot, ring or circle
      let reach((ax, ay), (qx, qy)) = calc.max(ax - qx, qx - ax - lw, 0pt) + calc.max(ay - qy, qy - ay - lh, 0pt)
      let others-at = rings-at.filter(q => q != (x, y)) + circles-at.filter(q => q != (x, y))
      let own((ax, ay)) = {
        let r = reach((ax, ay), (x, y))
        // (the dots nearer than its own place: within r of it)
        let near-dots = near-in(mark-grid, (ax - r, ay - r, lw + 2 * r, lh + 2 * r)).filter(m => not (want.dot and m == i))
        (near-dots.map(m => marks.at(m)) + others-at).all(q => reach((ax, ay), q) > r)
      }
      let clear(j) = {
        let (ax, ay) = tries.at(j)
        (
          inside-frame((ax, ay))
            and near-in(taken-grid, (ax - room, ay - room, lw + 2 * room, lh + 2 * room)).all(m => apart-name((ax, ay), taken.at(m)))
            and near-in(mark-grid, (ax, ay, lw, lh)).all(m => {
              let (mx, my) = marks.at(m)
              (want.dot and m == i) or mx + dot <= ax or ax + lw <= mx - dot or my + dot <= ay or ay + lh <= my - dot
            })
            and near-in(stroke-grid, (ax, ay, lw, lh)).all(m => apart((ax, ay), strokes.at(m)))
            and rings-at.all(((qx, qy)) => (qx == x and qy == y) or qx + ring-size <= ax or ax + lw <= qx - ring-size
              or qy + ring-size <= ay or ay + lh <= qy - ring-size)
            and circles-at.all(((qx, qy)) => (qx == x and qy == y) or qx + circle-size <= ax or ax + lw <= qx - circle-size
              or qy + circle-size <= ay or ay + lh <= qy - circle-size)
            and (j < near or (lead((ax, ay)) and own((ax, ay))))
            and (want.at("within", default: none) == none or {
              let (x0, y0, x1, y1) = want.within
              ax >= x0 and ay >= y0 and ax + lw <= x1 and ay + lh <= y1
            })
            // (a country's name on its land: its corners and its sides' middles within it)
            and (want.at("land", default: none) == none or {
              let back((qx, qy)) = (((qx / unit) + cx - w / 2) / k, cy + h / 2 - qy / unit)
              let probes = ((ax, ay), (ax + lw / 2, ay), (ax + lw, ay), (ax, ay + lh), (ax + lw / 2, ay + lh), (ax + lw, ay + lh))
              // (on a frame across the 180th meridian, the land seen a turn east or west)
              probes.map(back).all(((qx, qy)) => spans.any(d => want.land.any(r => on-land(r, (qx - d, qy)))))
            })
        )
      }
      // A city or a ring whose place the frame leaves out: not named (its name, moved in, would
      // name another place)
      if want.dot and (x < 0pt or x > bw or y < 0pt or y > bh) { continue }
      let k = range(tries.len()).find(clear)
      // A name that may be left out (a country's): only where it is clear
      if k == none and want.at("optional", default: false) { continue }
      // (a crowded map: a name its line would lead to, left out)
      if crowded and (k == none or k >= near) { continue }
      if want.at("country", default: none) != none { countries-named.push(want.country) }
      // Never cut by the frame: moved in
      let within((ax, ay)) = (calc.max(1pt, calc.min(ax, bw - 1pt - lw)), calc.max(1pt, calc.min(ay, bh - 1pt - lh)))
      // None clear (a country's name beside it too: every country shown named): the spot where
      // it covers least (another name or a dot far worse than an arrow or a way), the nearer the
      // better; one the frame doesn't cut first (a spot moved in lands on its neighbours: the
      // West's cities stacked on the frame's edge)
      if k == none {
        // (a name or a dot covered far worse than an arrow, a few points further worse still)
        let spots = rings-at.map(((mx, my)) => (mx - ring-size, my - ring-size, 2 * ring-size, 2 * ring-size))
        spots += circles-at.filter(q => q != (x, y)).map(((mx, my)) => (mx - circle-size, my - circle-size, 2 * circle-size, 2 * circle-size))
        let cost(j) = {
          let (ax, ay) = within(tries.at(j))
          let here = (ax, ay, lw, lh)
          let near = (near-in(taken-grid, here).map(m => taken.at(m)) + near-in(mark-grid, here).map(m => mark-boxes.at(m)) + spots)
          (20 * near.map(o => overlap(here, o)).sum(default: 0) + near-in(stroke-grid, here).map(m => overlap(here, strokes.at(m))).sum(default: 0)
            + 8 * (calc.abs(ax + lw / 2 - x) / 1pt + calc.abs(ay + lh / 2 - y) / 1pt)
            + if own((ax, ay)) { 0 } else { 400 })
        }
        let whole = range(tries.len()).filter(j => inside-frame(tries.at(j)))
        // (each spot's cost worked out once: a sort by key works it out at each comparison)
        let costed = (if whole.len() > 0 { whole } else { range(tries.len()) }).map(j => (cost(j), j))
        k = costed.sorted(key: c => c.at(0)).first().at(1)
        // (a relief's, a river's, a sea's name over another name there: left out)
        if want.at("yields", default: false) {
          let (ax, ay) = within(tries.at(k))
          let here = (ax, ay, lw, lh)
          if near-in(taken-grid, here).any(m => overlap(here, taken.at(m)) > 0) { continue }
        }
      }
      let at = within(tries.at(if k == none { 0 } else { k }))
      taken.push((at.at(0), at.at(1), lw, lh))
      for key in cell-keys(taken.last()) { taken-grid.insert(key, taken-grid.at(key, default: ()) + (taken.len() - 1,)) }
      // (a thin line to its place when it stands off it: beyond its near spots, or further
      // than beside its dot)
      let off = k != none and (k >= near or reach(at, (x, y)) > rad + 2 * gap + 1pt)
      placed.push((at, want.body, if off { (x, y) } else { none }, (lw, lh)))
    }
  }
  (placed: placed, traced-at: traced-at)
}
