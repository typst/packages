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
// a small region's circle, a peak's ▲ (half its width)
#let dot = 2.4pt

#let gap = 2.5pt

#let icon-size = 11pt

#let ring-size = 4pt

#let circle-size = 9pt

#let peak-size = 4pt

// Zoom insets: marks too close to be told apart on the map (a city's dot, a peak's ▲, an icon:
// their centres nearer than their sizes and a name's gap, Paris, La Défense and Rungis on a map
// of France, Naples, Pompeii and Vesuvius on Italy's, one over the other) each group drawn again
// enlarged in an inset under the map, their marks and names there only, the area a rectangle
// on the map. `zoom`: auto (the groups the map finds, `zoom-most` at most, of `zoom-places`
// places each at most: a map of the world's hundred largest cities is not an inset of half of
// them), false (none), or the places of one asked by their names (and those crowding them);
// `inset-size`: the inset's map's width and height. (zooms: each its frame (an atlas box: x0,
// y0, x1, y1), its own projection's middle and size (k, cx, cy, w, h), its towns and its peaks;
// zoom-frames: those frames on the map's page; the towns, their icons and the reliefs left to
// the map; zoom-icons: the icons drawn of the towns zoomed, for the map's legend)
#let zoom-most = 2

// (a zoom's rectangle on the map and its inset's frame: one stroke, the one read as the other)
#let zoom-ink = 0.7pt + luma(60)

#let zoom-places = 10

// The most an inset enlarges: `zoom-times` the map's scale, and never finer than 1:`zoom-finest`
// (the atlas's data is Natural Earth's at 1:10,000,000, read closer, its coasts and rivers turn
// angular and wrong: Valparaíso's at ×120 off its coast); places too close to be told apart even
// so are one agglomeration on the map (zoom-areas)
#let zoom-times = 20

#let zoom-finest = 2000000

// (an agglomeration's names, each after the other, the most populated first)
#let joined-by = " – "

#let zoom-areas(m, zoom, inset-size) = {
  let (towns, town-icons, lands, draw-icon, pages, places-of, unit, bw, bh, plane, s, k, past, lang, ..) = m
  let none-zoomed = (zooms: (), zoom-frames: (), zoom-icons: ())
  if zoom == false { return none-zoomed }
  let left = ()
  let (iw, ih) = inset-size
  // Each mark: its town's index or its relief's, its place in the atlas and on the page, its
  // half size
  let glyph(i) = {
    let spec = town-icons.at(i, default: none)
    if spec == none or draw-icon == none { none } else { draw-icon(spec.word, size: icon-size) }
  }
  // (their places on the page at once)
  let towns-at = pages(towns.map(t => (t.city.x, t.city.y)))
  let marks = towns.enumerate().map(((i, t)) => {
    let g = glyph(i)
    (town: i, name: t.name, xy: (t.city.x, t.city.y), at: towns-at.at(i),
      r: if g != none and measure(g).width > 0pt { icon-size / 2 } else { dot })
  })
  let peaks = lands.enumerate().filter(((_, l)) => l.item.c in ("peak", "volcano"))
  let peaks = peaks.zip(places-of(peaks.map(((_, l)) => l.item))).filter(((_, p)) => p != none)
  for (((j, l), p), at) in peaks.zip(pages(peaks.map(((_, p)) => p))) {
    marks.push((land: j, name: l.name, xy: p, at: at, r: peak-size))
  }
  // (those the frame holds: one out of it is not drawn)
  marks = marks.filter(q => q.at.at(0) >= 0pt and q.at.at(0) <= bw and q.at.at(1) >= 0pt and q.at.at(1) <= bh)
  let apart(a, b) = calc.sqrt(calc.pow((a.at.at(0) - b.at.at(0)) / 1pt, 2) + calc.pow((a.at.at(1) - b.at.at(1)) / 1pt, 2)) * 1pt
  let reach(a, b) = a.r + b.r + gap
  // The most an inset enlarges, its points per atlas unit: `zoom-times` the map's, 1:`zoom-finest`
  // at most (a degree's kilometres on the page at that scale, a millimetre 72/25.4 points)
  let by-data = KM-PER-DEGREE * 1000000 / (m.s * zoom-finest) * (72pt / 25.4)
  let most = calc.min(zoom-times * unit, by-data)
  // Towns too close to be told apart even so (Valparaíso and Viña del Mar on Chile's map), auto:
  // one agglomeration, the most populated one's dot, their names joined after it, never an
  // inset; their dots one over the other, their names off with lines, read as one blob
  if zoom == auto {
    // (the atlas's towns only: points of one's own, sites, finds, each its own mark)
    let dots = marks.filter(q => "town" in q and q.r == dot and type(q.name) == str and not towns.at(q.town).at("own", default: false))
    let into = range(dots.len())
    for i in range(dots.len()) {
      for j in range(i + 1, dots.len()) {
        if into.at(i) != into.at(j) and apart(dots.at(i), dots.at(j)) / unit * most < reach(dots.at(i), dots.at(j)) {
          let (from, to) = (into.at(j), into.at(i))
          into = into.map(g => if g == from { to } else { g })
        }
      }
    }
    let size(i) = towns.at(dots.at(i).town).city.at("p", default: 0)
    let gone = ()
    for g in into.dedup().map(g => range(dots.len()).filter(i => into.at(i) == g)).filter(g => g.len() > 1) {
      let g = g.sorted(key: i => -size(i))
      let main = dots.at(g.first()).town
      towns.at(main) += (joined: g.map(i => towns.at(dots.at(i).town)))
      gone += g.slice(1).map(i => dots.at(i).town)
    }
    if gone.len() > 0 {
      let kept = range(towns.len()).filter(i => i not in gone)
      (towns, town-icons) = (kept.map(i => towns.at(i)), kept.map(i => town-icons.at(i, default: none)))
      let index = kept.enumerate().map(((n, i)) => (str(i), n)).to-dict()
      marks = marks.filter(q => "town" not in q or q.town not in gone).map(q => if "town" in q { q + (town: index.at(str(q.town))) } else { q })
    }
  }
  let agglomerated = (towns: towns, town-icons: town-icons)
  // The groups: marks nearer each other than their reach, and those nearer one of them
  let group = range(marks.len())
  for i in range(marks.len()) {
    for j in range(i + 1, marks.len()) {
      if group.at(i) != group.at(j) and apart(marks.at(i), marks.at(j)) < reach(marks.at(i), marks.at(j)) {
        let (from, to) = (group.at(j), group.at(i))
        group = group.map(g => if g == from { to } else { g })
      }
    }
  }
  let groups = group.dedup().map(g => range(marks.len()).filter(i => group.at(i) == g))
  let picked = if zoom == auto {
    // (the most crowded first)
    let crowded = groups.filter(g => g.len() >= 2 and g.len() <= zoom-places).sorted(key: g => -g.len())
    crowded.slice(0, calc.min(zoom-most, crowded.len()))
  } else {
    // (a zoom asked: its places, by their names as the map takes them, and those crowding them)
    let asked = if type(zoom) == str { (zoom,) } else { zoom }
    // (lenient: one the map does not mark left out, said)
    let wanted = ()
    for name in asked {
      let i = range(marks.len()).find(i => type(marks.at(i).name) == str and fold(marks.at(i).name) == fold(name))
      if i == none {
        let said = ("zoom names places the map marks (its cities, points and peaks, as they are asked): \"" + name + "\" is none of "
          + marks.filter(q => type(q.name) == str).map(q => "\"" + q.name + "\"").join(", ", last: " or ") + "; or zoom: auto, false")
        if not m.lenient { panic(said) }
        left.push(left-out("zoom", name, said))
        continue
      }
      wanted += groups.find(g => i in g)
    }
    if wanted.len() == 0 { () } else { (wanted.dedup(),) }
  }
  let zooms = ()
  let taken = ()
  // A group's projection, the map's enlarged (its longitudes shortened as the map's: its
  // rectangle there in the inset's very proportions), and how much it may enlarge: `tight`, its marks each their reach from the
  // nearest; `fits`, its marks within the inset's middle two thirds (each its name around it);
  // `pair`, its two nearest by their reach
  let fitted(g) = {
    let q = g.map(i => marks.at(i))
    // (on a conic's, Lambert's or Equal Earth's plane, whose `k` is 1, the shortening at the
    // group's own latitude, as an equirectangular map's: an inset of Paris on Europe's conic was
    // stretched east–west half again, Versailles far west of Paris)
    let k = if plane { calc.cos(q.map(p => p.xy.at(1)).sum() / q.len() / s * 1deg) } else { k }
    let flat = q.map(p => (p.xy.at(0) * k, p.xy.at(1)))
    let (x0, x1) = (calc.min(..flat.map(p => p.at(0))), calc.max(..flat.map(p => p.at(0))))
    let (y0, y1) = (calc.min(..flat.map(p => p.at(1))), calc.max(..flat.map(p => p.at(1))))
    let (tight, pair) = (0pt, (0, 0))
    for i in range(q.len()) {
      for j in range(i + 1, q.len()) {
        let d = calc.sqrt(calc.pow(flat.at(i).at(0) - flat.at(j).at(0), 2) + calc.pow(flat.at(i).at(1) - flat.at(j).at(1), 2))
        if d > 0 and reach(q.at(i), q.at(j)) / d > tight { (tight, pair) = (reach(q.at(i), q.at(j)) / d, (i, j)) }
      }
    }
    let fits = calc.min(iw / calc.max((x1 - x0) * 1.5, 0.01), ih / calc.max((y1 - y0) * 1.5, 0.01))
    (k: k, flat: flat, box: (x0, y0, x1, y1), tight: tight, fits: fits, pair: pair)
  }
  for g in picked {
    // (a group too wide for its two nearest to be told apart in its inset, Santiago with
    // Valparaíso and Viña del Mar: its marks farthest from them left to the map, uncrowded
    // there once these are in the inset)
    let f = fitted(g)
    while zoom == auto and f.fits < f.tight and g.len() > 2 {
      let (a, b) = f.pair.map(i => f.flat.at(i))
      let mid = ((a.at(0) + b.at(0)) / 2, (a.at(1) + b.at(1)) / 2)
      let far = range(g.len()).sorted(key: i => -calc.abs(f.flat.at(i).at(0) - mid.at(0)) - calc.abs(f.flat.at(i).at(1) - mid.at(1))).first()
      g = g.enumerate().filter(((i, _)) => i != far).map(((_, x)) => x)
      f = fitted(g)
    }
    let (k, tight, fits) = (f.k, f.tight, f.fits)
    let (x0, y0, x1, y1) = f.box
    // Its scale: its marks each four times their reach from the nearest (their names beside
    // them apart too), four times the map's at least, as far as it fits
    let u = calc.min(fits, calc.max(4 * tight, 4 * unit), most)
    // (a zoom asked whose places even the most it may enlarge can't tell apart: refused; lenient,
    // left out)
    if zoom != auto and u < tight {
      // (which limit it is: an inset's ×20, or the data's 1:2,000,000)
      let why = if zoom-times * unit <= by-data { ", the most an inset enlarges a map" } else {
        ", the most this atlas's data allows (Natural Earth's, read no closer than 1:2,000,000)"
      }
      let said = ("the places zoom names are too close to be told apart at ×" + str(calc.round(most / unit)) + why
        + ": leave zoom out to draw them as one agglomeration")
      if not m.lenient { panic(said) }
      left.push(left-out("zoom", (if type(zoom) == str { (zoom,) } else { zoom }).join(", "), said))
      continue
    }
    // (an inset no larger than the map, whatever was crowded there: none)
    if zoom == auto and (u < 2 * unit or u < tight) { continue }
    let (w, h) = (iw / u, ih / u)
    let (cx, cy) = ((x0 + x1) / 2, (y0 + y1) / 2)
    let frame = ((cx - w / 2) / k, cy - h / 2, (cx + w / 2) / k, cy + h / 2)
    // (and every other mark it holds, drawn in it only)
    let held = range(marks.len()).filter(i => i not in taken and (i in g or {
      let (x, y) = marks.at(i).xy
      x >= frame.at(0) and x <= frame.at(2) and y >= frame.at(1) and y <= frame.at(3)
    }))
    taken += held
    let held = held.map(i => marks.at(i))
    // (its main place, kept on the map too, in its rectangle: its most populated town, else its
    // first peak; Paris never gone from a map of France)
    let size(p) = if "town" in p { towns.at(p.town).city.at("p", default: 0) } else { -1 }
    let main = held.sorted(key: p => -size(p)).first()
    zooms.push((frame: frame, k: k, cx: cx, cy: cy, w: w, h: h, times: calc.max(1, calc.round(u / unit)),
      letter: "ABCDEFGHIJ".at(zooms.len()), main: main,
      towns: held.filter(p => "town" in p).map(p => p.town).sorted(),
      peaks: held.filter(p => "land" in p).map(p => p.land).sorted()))
  }
  if zooms.len() == 0 { return none-zoomed + agglomerated + (left-out: m.left-out + left) }
  // (a main place that would crowd a mark the map keeps, its group's farthest left there
  // (Santiago beside Valparaíso): the rectangle alone)
  let left-marks = range(marks.len()).filter(i => i not in taken).map(i => marks.at(i))
  let zooms = zooms.map(z => if left-marks.all(q => apart(q, z.main) >= reach(q, z.main)) { z } else { z + (main: (:)) })
  let zoomed-towns = zooms.map(z => z.towns.filter(i => z.main.at("town", default: none) != i)).join()
  let zoomed-lands = zooms.map(z => z.peaks.filter(j => z.main.at("land", default: none) != j)).join()
  let kept = range(towns.len()).filter(i => i not in zoomed-towns)
  // Each zoom's title: the smallest region holding all its places, a first-level division (a
  // département, a province) whose name is none of theirs (Naples's province is « Naples »:
  // Campania said instead), else their group (Île-de-France); none holds them all (Brazzaville
  // and Kinshasa, two countries), its most populated town's name, else its first place's
  let states = m.states
  let homes = (m.shown + towns.map(t => t.city.at("c", default: none))).filter(c => type(c) == str and c in states() and "t" not in states().at(c)).dedup()
  let title(z) = {
    let points = z.towns.map(i => (towns.at(i).city.x, towns.at(i).city.y)) + places-of(z.peaks.map(j => lands.at(j).item))
    let names = (z.towns.map(i => towns.at(i).name) + z.peaks.map(j => lands.at(j).name)).filter(n => type(n) == str).map(fold)
    let holds(r) = (points.all(((x, y)) => x >= r.b.at(0) and x <= r.b.at(2) and y >= r.b.at(1) and y <= r.b.at(3))
      and within-rings(r.r, points).all(on => on))
    if not past {
      for code in homes {
        let file = regions-file(code)
        let unit = file.units.find(r => holds(r) and r.k.all(k => k not in names))
        if unit != none { return name-in(unit, lang) }
        let group = file.groups.find(holds)
        if group != none { return name-in(group, lang) }
      }
    }
    let named = z.towns.filter(i => type(towns.at(i).name) == str)
    if named.len() > 0 {
      let i = named.sorted(key: i => -towns.at(i).city.at("p", default: 0)).first()
      label-of(towns.at(i).name, towns.at(i).city, lang)
    } else if z.peaks.len() > 0 { label-of(lands.at(z.peaks.first()).name, lands.at(z.peaks.first()).item, lang) } else { none }
  }
  // (each zoom's towns and peaks themselves, for its inset; their legend's icons on the map's)
  let zooms = zooms.map(z => z + (title: title(z), towns: z.towns.map(i => towns.at(i)),
    town-icons: z.towns.map(i => town-icons.at(i, default: none)), peaks: z.peaks.map(j => lands.at(j).name),
    homes: homes))
  (zooms: zooms,
    // (the inset's extent, its proportions; too small to see (Naples's on Italy's map), grown
    // whole to 6pt across its narrower side: seen around the dot in it)
    zoom-frames: zooms.zip(each-through(pages, zooms.map(z => ((z.frame.at(0), z.frame.at(3)), (z.frame.at(2), z.frame.at(1)))))).map(((z, ((ax, ay), (zx, zy)))) => {
      let grow = calc.max(1, 6pt / calc.min(zx - ax, zy - ay))
      let (w, h) = ((zx - ax) * grow, (zy - ay) * grow)
      ((ax + zx - w) / 2, (ay + zy - h) / 2, w, h)
    }),
    zoom-icons: zoomed-towns.filter(i => { let g = glyph(i); g != none and measure(g).width > 0pt }).map(i => town-icons.at(i)),
    towns: kept.map(i => towns.at(i)), town-icons: kept.map(i => town-icons.at(i, default: none)),
    lands: range(lands.len()).filter(j => j not in zoomed-lands).map(j => lands.at(j)), left-out: m.left-out + left)
}

// The towns on the page, their circles and icons, their names wanted: (marks, most-valued,
// bubble-r, bubbles: the proportional circles, glyphs: the icons, drawable, wanted: the names to
// place, the towns' first)
#let town-labels(m) = {
  let (towns, town-icons, values, valued, draw-icon, pages, quiet, number-of, numbered, lang, ..) = m
  let marks = pages(towns.map(t => (t.city.x, t.city.y)))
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
    if t.name == none or t.at("joined", default: (t,)).all(u => quiet("cities", u.name)) { continue }
    let mark = bubbles.find(b => b.index == i)
    wanted.push((at: marks.at(i), dot: true, mark: if drawable.at(i) { icon-size / 2 + 0.5pt } else if mark == none { dot } else { calc.max(dot, mark.r) },
      marked: number-of("cities", t.name) != none,
      body: {
        // (an agglomeration's: each of its towns' after the other, zoom-areas')
        let one(u) = { let n = number-of("cities", u.name); if n != none { numbered(n, "cities") } else {
          text(8pt, weight: if u.city.cap { "bold" } else { "regular" }, label-of(u.name, u.city, lang)) } }
        let parts = t.at("joined", default: (t,)).filter(u => not quiet("cities", u.name)).map(one)
        let line = parts.join(text(8pt, joined-by))
        // (one too long for its map, three quarters of its width (an inset's narrow): each name
        // on a line of its own, after the dash, never cut inside a name)
        if parts.len() < 2 or measure(line).width <= m.bw * 0.75 { line } else {
          box({ set par(leading: 0.35em); parts.join(text(8pt, joined-by.trim(at: end)) + linebreak()) })
        }
      }))
  }
  (marks: marks, most-valued: most-valued, bubble-r: bubble-r, bubbles: bubbles, glyphs: glyphs,
    drawable: drawable, wanted: wanted)
}

// The names of the regions, reliefs, waters and rivers asked wanted: (wanted, circles-at: the
// circles round regions too small to see, rings-at: the rings at waters too small, peaks-at: the
// peaks' marks, small-water)
#let area-labels(m) = {
  let (areas, lands, seas, lines, wanted, quiet, number-of, numbered, lang, pages, places-of, river-places, near-frame, k, unit, ..) = m
  // (`yields`: a name left out where its least covering spot would lie over another name,
  // never laid on it: a relief's, a river's, a sea's, whose place is seen without it; over a
  // line or a dot as ever; a city's, a region's, a country's asked always written)
  // (`kind`: its places' numbers, `numbers`', in place of their names: never left out)
  // (`places`: each item's, found at once; each item's name wanted, none where it has no place)
  let named(items, places, style, kind, yields: false) = {
    let found = items.zip(places).filter(((_, p)) => p != none)
    let at = pages(found.map(((_, p)) => p))
    let out = ()
    let i = 0
    for (it, p) in items.zip(places) {
      if p == none { out.push(none); continue }
      let n = number-of(kind, it.name)
      out.push((at: at.at(i), dot: false, yields: yields and n == none, marked: n != none,
        body: if n != none { numbered(n, kind) } else { style(label-of(it.name, it.at("item", default: none), lang)) }))
      i += 1
    }
    out
  }
  // A region asked too small to see at this scale (Hawaii beside the United States, an
  // island far from its country): a circle around it, its name beside the circle (each its
  // circle's place on the page, or none)
  let centre(a) = {
    let largest = points-of(region(a).r.first())  // its largest part (an archipelago's main island)
    let b = (calc.min(..largest.map(p => p.at(0))), calc.min(..largest.map(p => p.at(1))),
             calc.max(..largest.map(p => p.at(0))), calc.max(..largest.map(p => p.at(1))))
    if near-frame(b) and calc.max((b.at(2) - b.at(0)) * k * unit, (b.at(3) - b.at(1)) * unit) < 10pt {
      ((b.at(0) + b.at(2)) / 2, (b.at(1) + b.at(3)) / 2)
    } else { none }
  }
  let centres = areas.map(centre)
  let centres-at = pages(centres.filter(c => c != none))
  let circled = ()
  let i = 0
  for c in centres {
    if c == none { circled.push(none) } else { circled.push(centres-at.at(i)); i += 1 }
  }
  let circles-at = circled.filter(c => c != none)
  let regions-named = areas.zip(circled).filter(((a, _)) => not quiet("regions", a.name))
  let regions-placed = regions-named.filter(((_, c)) => c == none).map(((a, _)) => (name: a.name, item: region(a), at: a.at))
  let regions-placed = named(regions-placed, places-of(regions-placed.map(a => a.item)), n => text(7.5pt, fill: luma(40), n), "regions")
  let i = 0
  for (a, c) in regions-named {
    if c != none {
      let n = number-of("regions", a.name)
      wanted.push((at: c, dot: true, mark: circle-size, crowd: true, body: if n != none { numbered(n, "regions") } else { text(7.5pt, fill: luma(40), label-of(a.name, region(a), lang)) }))
    } else {
      let found = regions-placed.at(i)
      i += 1
      if found != none { wanted.push(found) }
    }
  }
  let relief-style(n) = text(8pt, style: "italic", fill: rgb("#6b4a1f"), n)
  let outlined = lands.filter(l => l.item.r.len() > 0).filter(l => not quiet("reliefs", l.name))
  wanted += named(outlined, places-of(outlined.map(l => l.item)), relief-style, "reliefs", yields: true).filter(w => w != none)
  // A relief at a point (no outline): a peak's ▲ there (a volcano's apart: peaks-at), its name
  // beside it; a landform's name alone there. Always written: no tint shows it without
  let peak-lands = lands.filter(l => l.item.c in ("peak", "volcano"))
  let peak-places = peak-lands.zip(places-of(peak-lands.map(l => l.item))).filter(((_, p)) => p != none)
  let peak-places = peak-places.zip(pages(peak-places.map(((_, p)) => p)))
  let peaks-at = peak-places.map((((l, _), at)) => (at: at, volcano: l.item.c == "volcano"))
  wanted += peak-places.filter((((l, _), _)) => not quiet("reliefs", l.name)).map((((l, _), at)) => {
    let n = number-of("reliefs", l.name)
    (at: at, dot: true, mark: peak-size, crowd: true, marked: n != none,
      body: if n != none { numbered(n, "reliefs") } else { relief-style(label-of(l.name, l.item, lang)) })
  })
  let landforms = lands.filter(l => l.item.c == "landform" and not quiet("reliefs", l.name))
  wanted += named(landforms, places-of(landforms.map(l => l.item)), relief-style, "reliefs").filter(w => w != none)
  // A water too small to see at this scale (a strait, a canal, a lake on a world map: less
  // than 10pt across), or a point (a passage the atlas has no area for): a ring at its place,
  // its name beside it, further off if need be, a line leading to it
  let small-water(item) = item.r.len() == 0 or calc.max((item.b.at(2) - item.b.at(0)) * k * unit, (item.b.at(3) - item.b.at(1)) * unit) < 10pt
  let sea-places = seas.zip(places-of(seas.map(w => w.item))).filter(((_, p)) => p != none)
  let sea-places = sea-places.zip(pages(sea-places.map(((_, p)) => p)))
  let rings-at = sea-places.filter((((w, _), _)) => small-water(w.item)).map(((_, at)) => at)
  wanted += sea-places.filter((((w, _), _)) => not quiet("waters", w.name)).map((((w, _), at)) => {
    let small = small-water(w.item)
    // (a water too small to see: its ring's name always written, the ring alone names nothing)
    let n = number-of("waters", w.name)
    (at: at, dot: small, mark: if small { ring-size } else { dot }, crowd: small, yields: not small and n == none, marked: n != none,
      body: if n != none { numbered(n, "waters") } else { text(8pt, style: "italic", fill: rgb("#1f5a8f"), label-of(w.name, w.item, lang)) })
  })
  let rivers = lines.filter(l => not quiet("rivers", l.name))
  wanted += named(rivers, river-places(rivers.map(l => l.item)), n => text(7.5pt, style: "italic", fill: rgb("#1f5a8f"), n), "rivers", yields: true).filter(w => w != none)
  (wanted: wanted, circles-at: circles-at, rings-at: rings-at, peaks-at: peaks-at, small-water: small-water)
}

// Flows: a curved arrow each, from its start to its end (shortened by a dot), drawn where
// its middle is seen; as wide as its value ranks among theirs (the least the thinnest, the
// largest the widest: told apart at a glance); never shorter than its arrowhead's reach
#let flow-curves(m) = {
  let (arrows, trips, kinds, ink, plane, pages, px, py, seen-x, ..) = m
  let flowing = arrows.filter(f => f.value != none).map(f => f.value)
  let (least, most) = if flowing.len() == 0 { (none, none) } else { (calc.min(..flowing), calc.max(..flowing)) }
  let shortest = 22pt
  // (on a plane, their ends on the page at once)
  let ends = if plane { pages(arrows.map(f => (f.from.at, f.to.at)).join(default: ())) }
  let curves = arrows.enumerate().map(((i, f)) => {
    let (ax, ay) = f.from.at
    let (bx, by) = (ax + east(f.to.at.at(0) - ax), f.to.at.at(1))
    let d = seen-x((ax + bx) / 2) - (ax + bx) / 2
    let (a, b) = if plane { (ends.at(2 * i), ends.at(2 * i + 1)) } else { ((px(ax + d), py(ay)), (px(bx + d), py(by))) }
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
  let (arrows, curves, wanted, pages, ..) = m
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
  let middles = ()
  for (f, c) in arrows.zip(curves) {
    for s in (f.from, f.to).filter(s => s.name != none) {
      if zones.any(z => z.name == s.name) { continue }
      let points = unwrapped(s.places.map(p => p.xy))
      let weights = s.places.map(p => if p.kind == "country" { size(p.f) } else { 0 } + 1)
      let total = weights.sum()
      middles.push(range(2).map(e => points.zip(weights).map(((q, w)) => q.at(e) * w).sum() / total))
      zones.push((name: s.name, places: s.places, colour: c.colour))
    }
  }
  // (their names at their middles, on the page at once)
  for (z, at) in zones.zip(pages(middles)) {
    wanted.push((at: at, dot: false, body: wrapped(text(7.5pt, weight: "bold", fill: z.colour.darken(35%), z.name))))
  }
  (wanted: wanted, flow-zones: zones)
}

// The names of the places routes and flows pass wanted: (wanted, rings-at, ticks: the capes'
// dots)
#let passed-labels(m, cities, waters, reliefs) = {
  let (regions, towns, trips, arrows, rings-at, wanted, insides, seen-x, pages, small-water, lang, ..) = m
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
  // (a sea's spots, the nearest turn to where the way meets it: those the frame holds, all the
  // seas' found at once)
  let spots-of(p, toward) = p.spots.map(((sx, sy)) => (toward.at(0) + east(sx - toward.at(0)), sy))
  let seas = passed.filter(((p, at, _)) => p.kind == "water" and at != none).map(((p, _, toward)) => spots-of(p, toward))
  let seas-seen = each-through(spots => insides(spots.map(((sx, sy)) => (seen-x(sx), sy))), seas)
  let sea = 0
  // (each name's point, on the page at once after)
  let found = ()
  for (p, at, toward) in passed {
    let seen-here = none
    if p.kind == "water" and at != none {
      seen-here = seas-seen.at(sea)
      sea += 1
    }
    if p.kind == "city" or p.name in said or at == none { continue }
    said.push(p.name)
    // (a sea or an ocean named on itself: its own place nearest that point, in the frame; a
    // strait's is the strait)
    // (a continent or a mountain range: its spot nearest where the way or the arrow meets it,
    // Europe's south-west for an arrow from it to West Africa, not Russia's middle)
    let (x, y) = if p.kind == "relief" and p.at("spots", default: ()).len() > 1 {
      p.spots.sorted(key: q => far(q, toward)).first()
    } else if p.kind in ("country", "relief") { p.xy } else if p.kind == "water" {
      let seen = spots-of(p, toward).zip(seen-here).filter(((_, i)) => i).map(((q, _)) => q)
      (if seen.len() > 0 { seen } else { (at,) }).sorted(key: q => far(q, toward)).first()
    } else { at }
    let style = if p.kind in ("country", "relief") { n => text(7.5pt, fill: luma(40), n) } else { water-style }
    // (a strait or a canal too small to see: a ring at its place, as waters' are, its name
    // beside it, not over the way)
    let small = p.kind == "canal" or (p.kind == "water" and small-water((r: p.rings, b: bounds(p.rings.map(points-of)))))
    found.push(((x, y), small, p.kind == "cape", style(label-of(p.name, p.at("item", default: none), lang))))
  }
  for ((_, small, cape, body), at) in found.zip(pages(found.map(f => f.first()))) {
    if small { rings-at.push(at) }
    wanted.push((at: at, dot: cape or small, mark: if small { ring-size } else { dot }, crowd: small, body: body))
    if cape { ticks.push(at) }
  }
  (wanted: wanted, rings-at: rings-at, ticks: ticks)
}

// The countries' names (a map of several countries: Southern Africa's; asked with
// `labels: (countries: true)`, the grouped ones too): (name, code, asked) each
#let countries-to-name(m, countries, names) = {
  let (shown-by, shown, sets, zone-sets, past, as-country, quiet, number-of, frame, ..) = m
  let states = m.states
  let to-name = if names == false { () } else {
    // (a part of the world: each of its countries by its own name)
    // (each with whether it was asked by itself: a country listed alone, or every one with
    // `labels: (countries: true)`, named even too small for its name, beside it with a line; one of a part
    // of the world only where its name fits on its land)
    let listed = countries.zip(shown-by).map(((n, codes)) => if codes.len() == 1 { ((n, codes.first()),) } else {
      // (by its English name: written in the page's language, label-of)
      codes.map(c => (name-in(states().at(c), "en"), c, names == true))
    }).join(default: ()).map(t => if t.len() == 2 { (..t, true) } else { t })
    if names == true {
      // (the shorter of the description's name and the atlas's: "France", not a past year's
      // official "Troisième République française"; "Tchéquie", not "République tchèque")
      listed += sets.map(g => g.countries.zip(g.names).filter(((c, _)) => c not in g.ruled and c not in shown)
        .map(((c, n)) => ((n, states().at(c).n.first(default: n)).sorted(key: m => m.len()).first(), c, true))).join(default: ())
      listed += zone-sets.map(z => z.countries).join(default: ()).filter(c => c not in shown).map(c => (if past { states().at(c).n.first() } else { name-in(states().at(c), "en") }, c, true))
      // (no country asked, grouped or in a zone, a map framed on a part of the world or a past
      // year's: the states within the frame, each where its name fits, as a part of the world's)
      if shown.len() == 0 and sets.len() == 0 and zone-sets.len() == 0 {
        // (the frame's latitudes and longitudes: on a conic, those its edges reach)
        let (left, y0, right, y1) = frame
        // (by a loop, never a function given each state: data.typ's atlas)
        for (c, x) in states() {
          if "f" in x and x.n.len() > 0 and x.f.at(0) < right and x.f.at(2) > left and x.f.at(1) < y1 and x.f.at(3) > y0 {
            listed.push((if past { x.n.first() } else { name-in(x, "en") }, c, false))
          }
        }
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
  let (wanted, past, pole, plane, page, pages, bw, bh, k, unit, outline, quiet, number-of, numbered, lang, frame,
    ..) = m
  let states = m.states
  if to-name.len() > 0 {
    // (its name's point: atlas.cbor's, a past state's alike; ways.cbor, three times larger, read
    // only for routes and flows)
    let points = to-name.map(((_, code, _)) => {
      let c = states().at(code)
      if "at" in c { c.at } else if "f" in c { ((c.f.at(0) + c.f.at(2)) / 2, (c.f.at(1) + c.f.at(3)) / 2) } else { (0, 0) }
    })
    // (each one's point and, on a plane, its main part's box's corners and sides, on the page at once)
    let points-at = pages(points)
    let edges = if plane {
      let around = to-name.map(((_, code, _)) => if "f" in states().at(code) { edge-points(states().at(code).f, 4) } else { () })
      each-through(pages, around)
    }
    for (n, (name, code, asked)) in to-name.enumerate() {
      if asked and quiet("countries", name) { continue }
      let c = states().at(code)
      let number = if asked { number-of("countries", name) }
      let name = label-of(name, c, lang)
      // (a past state's name, as Wikidata's French writes it, "royaume de Saxe": on the map
      // with a capital, as every name there)
      let name = if past and name.len() > 0 { let cs = name.clusters(); upper(cs.first()) + cs.slice(1).join(default: "") } else { name }
      let at = points.at(n)
      let at-page = points-at.at(n)
      // (its place out of the frame, a frame cut on another place or a map centred on a pole:
      // named at the middle of its part the frame holds when that is its land, a sprawling
      // empire cut to the others; else not named, as a city out of it; its name moved in would
      // name another land)
      let (ax, ay) = at-page
      if ax < 0pt or ax > bw or ay < 0pt or ay > bh {
        if pole != none { continue }
        // (on a conic, the frame's latitudes and longitudes; its middle there on the page too)
        let (fl, fb, fr, ft) = frame
        let (x0, y0) = (calc.max(c.f.at(0), fl), calc.max(c.f.at(1), fb))
        let (x1, y1) = (calc.min(c.f.at(2), fr), calc.min(c.f.at(3), ft))
        if x0 >= x1 or y0 >= y1 { continue }
        at = ((x0 + x1) / 2, (y0 + y1) / 2)
        at-page = page(at)
        if plane { let (ax, ay) = at-page; if ax < 0pt or ax > bw or ay < 0pt or ay > bh { continue } }
        // (on its largest land: an island of it there, Elba on a map of Corsica, would name it
        // in the frame's corner)
        let surface(r) = calc.abs(r.enumerate().map(((i, (x, y))) => { let (u, v) = r.at(i - 1); u * y - x * v }).sum())
        if not within-rings((c.r.map(points-of).sorted(key: r => -surface(r)).first(),), (at,)).first() { continue }
      }
      // (its main part's box on the page: on a conic, around its corners and sides as drawn)
      let (tl, br) = if not plane { (page((c.f.at(0), c.f.at(3))), page((c.f.at(2), c.f.at(1)))) } else {
        let around = edges.at(n)
        let (xs, ys) = (around.map(q => q.at(0)), around.map(q => q.at(1)))
        ((calc.min(..xs), calc.min(..ys)), (calc.max(..xs), calc.max(..ys)))
      }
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
        let (pw, ph) = if plane { (br.at(0) - tl.at(0), br.at(1) - tl.at(1)) } else {
          ((c.f.at(2) - c.f.at(0)) * k * unit, (c.f.at(3) - c.f.at(1)) * unit)
        }
        bodies = bodies.filter(body => { let m = measure(body); m.width <= pw and m.height <= ph })
      }
      // (its land's rings, for the geometry plugin: encoded once, for its names on one line and on two)
      let land = if pole == none and bodies.len() > 0 { cbor.encode(if asked { c.r } else { outline(code) }) }
      for body in bodies {
        wanted.push((at: at-page, dot: false, optional: true, country: code, within: if pole == none { (..tl, ..br) } else { none },
          land: land, body: body,
          chosen: not asked))
      }
      if asked { wanted.push((at: at-page, dot: false, country: code, far: true, body: if number != none { numbered(number, "countries") } else { text(7pt, fill: luma(55), name) })) }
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
  let (wanted, marks, drawable, traced, curves, rings-at, circles-at, peaks-at, moving, bw, bh, shape-pages, spots-on-land,
    ..) = m
  // (a peak's ▲ kept clear of the names as a small water's ring, as large)
  let rings-at = rings-at + peaks-at.map(p => p.at)
  let placed = ()
  let taken = ()
  // The flows' arrows: boxes along them, no name on them; the icons and the lines too
  let strokes = ()
  for (i, q) in marks.enumerate().filter(((i, _)) => drawable.at(i)) {
    strokes.push((q.at(0) - icon-size / 2, q.at(1) - icon-size / 2, icon-size, icon-size))
  }
  // (a zoom inset's area on the map: no name across its rectangle's sides; its main place's
  // name beside its dot within it as ever)
  for (x, y, w, h) in m.zoom-frames {
    strokes += ((x - 1pt, y - 1pt, w + 2pt, 2pt), (x - 1pt, y + h - 1pt, w + 2pt, 2pt),
      (x - 1pt, y - 1pt, 2pt, h + 2pt), (x + w - 1pt, y - 1pt, 2pt, h + 2pt))
  }
  let traced-at = shape-pages(traced.map(l => (p: l.at, densify: "line")))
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
    // (the names that may be left out placed after the others always written, the countries'
    // last as ever: a relief's area's, a river's, a sea's placed first took the spot beside a
    // peak's ▲ or a city's dot, whose name was then sent off with a line, the Great Rift's
    // beside Kilimanjaro's ▲)
    let order((_, w)) = if "country" in w { 2 } else if w.at("yields", default: false) { 1 } else { 0 }
    for (i, want) in wanted.enumerate().sorted(key: order) {
      // (a country named already, at a larger size or on its land)
      if want.at("country", default: none) in countries-named { continue }
      let (x, y) = want.at
      let size = measure(want.body)
      let (lw, lh) = (size.width, size.height)
      // (its letters beyond its box, from the capitals' top to the baseline: an accent above, a
      // descender below; kept off the other names' letters: Kilimanjaro's j was on the Great
      // Rift's name, their boxes one on the other's top)
      let above = calc.max(0pt, measure({ set text(top-edge: "bounds", bottom-edge: "baseline"); want.body }).height - lh)
      let below = calc.max(0pt, measure({ set text(top-edge: "cap-height", bottom-edge: "bounds"); want.body }).height - lh)
      // (a dot's or a ring's size; a ring's name, with routes and flows, may go further)
      let rad = want.at("mark", default: dot)
      let crowd = moving or want.at("marked", default: false) or want.at("crowd", default: false)
      let (tries, near) = label-tries(want, x, y, lw, lh, rad, crowd)
      let inside-frame((ax, ay)) = ax >= 1pt and ay >= 1pt and ax + lw <= bw - 1pt and ay + lh <= bh - 1pt
      let apart((ax, ay), (bx, by, bw2, bh2)) = ax + lw <= bx or bx + bw2 <= ax or ay + lh <= by or by + bh2 <= ay
      // (with routes and flows, names a little apart: two side by side read as one)
      let room = if moving { 2pt } else { 0pt }
      let apart-name((ax, ay), (bx, by, bw2, bh2)) = (ax + lw <= bx - room or bx + bw2 + room <= ax
        or ay + lh + below <= by - room / 2 or by + bh2 + room / 2 <= ay - above)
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
        let near-dots = near-in(mark-grid, (ax - r, ay - r, lw + 2 * r, lh + 2 * r)).filter(m => not (want.dot and m == i and "zoom" not in want))
        (near-dots.map(m => marks.at(m)) + others-at).all(q => reach((ax, ay), q) > r)
      }
      // (a country's name: each of its spots on its land or not, all at once, the geometry plugin's)
      let on-land = if want.at("land", default: none) != none { spots-on-land(want.land, lw, lh, tries) }
      let clear(j) = {
        let (ax, ay) = tries.at(j)
        (
          inside-frame((ax, ay))
            and near-in(taken-grid, (ax - room, ay - room - above, lw + 2 * room, lh + above + below + 2 * room)).all(m => apart-name((ax, ay), taken.at(m)))
            and near-in(mark-grid, (ax, ay, lw, lh)).all(m => {
              let (mx, my) = marks.at(m)
              (want.dot and m == i and "zoom" not in want) or mx + dot <= ax or ax + lw <= mx - dot or my + dot <= ay or ay + lh <= my - dot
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
            and (on-land == none or on-land.at(j))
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
          // (another name's letters against its own)
          let ink = (ax, ay - above, lw, lh + above + below)
          let near = near-in(mark-grid, here).map(m => mark-boxes.at(m)) + spots
          (20 * (near.map(o => overlap(here, o)).sum(default: 0) + near-in(taken-grid, ink).map(m => overlap(ink, taken.at(m))).sum(default: 0))
            + near-in(stroke-grid, here).map(m => overlap(here, strokes.at(m))).sum(default: 0)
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
          let ink = (ax, ay - above, lw, lh + above + below)
          if near-in(taken-grid, ink).any(m => overlap(ink, taken.at(m)) > 0) { continue }
        }
      }
      let at = within(tries.at(if k == none { 0 } else { k }))
      // (its letters' box: its own, its accents and descenders too)
      taken.push((at.at(0), at.at(1) - above, lw, lh + above + below))
      for key in cell-keys(taken.last()) { taken-grid.insert(key, taken-grid.at(key, default: ()) + (taken.len() - 1,)) }
      // (a thin line to its place when it stands off it: beyond its near spots, or further
      // than beside its dot)
      let off = k != none and (k >= near or reach(at, (x, y)) > rad + 2 * gap + 1pt)
      placed.push((at, want.body, if off { (x, y) } else { none }, (lw, lh)))
    }
  }
  (placed: placed, traced-at: traced-at)
}

// A grid's parallels centred on a pole, written on the map (their circles never meet its edges
// the same way twice): along the one meridian, among every 45°, where their labels hide the
// fewest names and dots, each on its circle; one that would hide a name or a dot, or another
// label, left out (grid-labels: each its spot, body, none, size, as `placed`'s; none on another map)
#let grid-labels(m) = {
  let (grid, pole, placed, marks, bw, bh, lang, sign, ..) = m
  if grid == none or pole == none { return (grid-labels: ()) }
  let taken = placed.map(((at, _, _, (w, h))) => (at.at(0), at.at(1), at.at(0) + w, at.at(1) + h)) + marks.map(
    ((x, y)) => (x - 3pt, y - 3pt, x + 3pt, y + 3pt))
  let (ox, oy) = ((m.px)(0), (m.py)(0))
  let bodies = grid.lats.map(p => haloed(grid-label(degrees(p.at, "lat", lang))))
  let sizes = bodies.map(measure)
  let along(v) = {
    let (dx, dy) = (calc.sin(v * 1deg), sign * calc.cos(v * 1deg))
    let (kept, hidden) = ((), 0)
    for (p, (body, size)) in grid.lats.zip(bodies.zip(sizes)) {
      let (x, y) = (ox + dx * p.r - size.width / 2, oy + dy * p.r - size.height / 2)
      let b = (x, y, x + size.width, y + size.height)
      let clear(o) = o.at(2) < b.at(0) or o.at(0) > b.at(2) or o.at(3) < b.at(1) or o.at(1) > b.at(3)
      let seen = b.at(0) >= 0pt and b.at(1) >= 0pt and b.at(2) <= bw and b.at(3) <= bh
      if not seen { continue }
      if taken.all(clear) and kept.all(k => clear(k.box)) { kept.push((box: b, body: body, size: size)) } else { hidden += 1 }
    }
    (hidden, -kept.len(), kept)
  }
  let best = range(8).map(i => along(i * 45)).sorted(key: c => (c.at(0), c.at(1))).first()
  (grid-labels: best.at(2).map(k => ((k.box.at(0), k.box.at(1)), k.body, none, (k.size.width, k.size.height))))
}
