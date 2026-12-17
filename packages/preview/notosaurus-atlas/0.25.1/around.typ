// Around the map and beside it: its icons, the cities' populations, the locator map, the
// north arrow, the scale, the legend.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *
#import "find.typ": *
#import "read.typ": *

// An icon of the map's own, by a word naming it (any case; hyphens as spaces): one colour on a
// white halo (seen on any map's colours), `size` square; a word naming none refused, said
#let atlas-icon(word, size: 10pt) = {
  let key = if type(word) == str { fold(word) } else { none }
  let name = map-icons.words.at(key, default: none)
  if name == none {
    let known = map-icons.words.keys().sorted().map(w => "\"" + w + "\"").join(", ")
    panic("no icon called " + repr(word) + " among the map's " + str(map-icons.icons.len()) + " (Maki's), named " + known + "; or icon-set: a function of your own")
  }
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
      let homes = atlas.cities.filter(c => key in c.k).map(c => c.c).dedup()
      if homes.len() > 1 {
        panic("several cities called \"" + name + "\" in the atlas: population needs the one meant, " + homes.map(h => "\"" + bare + ", " + short-code(h) + "\"").join(" or ") + " (written so in circles' values, the map draws that one)")
      }
    }
    let c = find-city(name, ())
    (name, calc.max(0.1, calc.round(c.p / 1000000, digits: 1)))
  }).to-dict()
}

// A degree of latitude in kilometres (the Earth's mean, a meridian's degree)
#let KM-PER-DEGREE = 111.2

// A locator map: where a map lies, the world or its part around the map's frame (`frame`: its
// box in the atlas's units, as the map cut it), today's land grey, the frame's rectangle in
// red (a dot when too small to see), `width` wide. Its extent: six times the frame's, 40° of
// longitude at least, the frame in its middle; the world beyond 120° (a continent's map)
#let LOCATOR-RED = rgb("#d62f2f")

#let locator-map(frame, width) = {
  let s = atlas.scale
  let (x0, y0, x1, y1) = frame
  let (cx, cy) = ((x0 + x1) / 2, (y0 + y1) / 2)
  // (its own projection: equirectangular around its middle latitude, as a map's; the world's
  // plain, its poles' empty bands left out)
  let world = (x1 - x0) * 6 >= 120 * s
  let (l, b, r, t, k) = if world { (-180 * s, -58 * s, 180 * s, 84 * s, 1) } else {
    let k = calc.cos(cy / s * 1deg)
    let w = calc.max((x1 - x0) * 6, 40 * s)
    let h = calc.max((y1 - y0) * 6, w * k * 0.7)
    let (b, t) = (calc.max(cy - h / 2, -85 * s), calc.min(cy + h / 2, 85 * s))
    (cx - w / 2, b, cx + w / 2, t, k)
  }
  let unit = width / ((r - l) * k)
  let height = (t - b) * unit
  let at((x, y)) = ((x - l) * k * unit, (t - y) * unit)
  box(width: width, height: height, clip: true, fill: rgb("#dbe9f6"), stroke: 0.6pt + luma(90), {
    let outlines = unpacked-outlines(cbor("coarse.cbor"))
    for (code, c) in atlas.countries.pairs().filter(((_, c)) => "t" not in c and touches(c.b, (l, b, r, t))) {
      for ring in outlines.at(code, default: c.r) {
        // (a point less than half a point from the last kept skipped: a locator is small)
        let kept = ()
        for q in ring {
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
  })
}

// The locator in the corner the map needs least: the one covering the fewest names and dots,
// then the least of the regions and groups asked, then the least of the countries shown's
// land (top right, bottom right, top left, bottom left on a tie); none centred on a pole
#let add-locator(drawn, m) = {
  let (frame, bw, bh, px, py, areas, group-areas, sets, shown, year, placed, marks, ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
  let small = locator-map(frame, calc.min(bw, bh) * 0.3)
  let m = measure(small)
  let (lw, lh) = (m.width, m.height)
  let pad = 4pt
  let corners = ((bw - lw - pad, pad), (bw - lw - pad, bh - lh - pad), (pad, pad), (pad, bh - lh - pad))
  let overlap(a, b) = calc.max(0pt, calc.min(a.at(2), b.at(2)) - calc.max(a.at(0), b.at(0))) / 1pt * calc.max(0pt, calc.min(a.at(3), b.at(3)) - calc.max(a.at(1), b.at(1))) / 1pt
  let on-page(b) = {
    let ((ax, ay), (zx, zy)) = ((px(b.at(0)), py(b.at(3))), (px(b.at(2)), py(b.at(1))))
    (calc.min(ax, zx), calc.min(ay, zy), calc.max(ax, zx), calc.max(ay, zy))
  }
  let picked = (areas + group-areas).map(a => on-page(region(a).b)) + sets.map(g => g.countries).join(default: ()).map(code => on-page(all.at(code).f))
  // (the countries shown's land: their coarse outlines on the page, a corner's points in them)
  let lands = shown.map(code => coarse-outlines(year, history).at(code, default: all.at(code).r)).join(default: ())
    .map(ring => ring.map(((x, y)) => (px(x), py(y))))
  let on-land((x, y)) = lands.any(ring => {
    let inside = false
    for (i, (bx, by)) in ring.enumerate() {
      let (ax, ay) = ring.at(i - 1)
      if (ay > y) != (by > y) and x < ax + (bx - ax) * ((y - ay) / (by - ay)) { inside = not inside }
    }
    inside
  })
  let cost((x, y)) = {
    let here = (x - pad, y - pad, x + lw + pad, y + lh + pad)
    let names = placed.filter(((at, _, _, (w, h))) => overlap(here, (at.at(0), at.at(1), at.at(0) + w, at.at(1) + h)) > 0).len()
    let dots = marks.filter(((mx, my)) => mx >= here.at(0) and mx <= here.at(2) and my >= here.at(1) and my <= here.at(3)).len()
    let samples = range(5).map(i => range(4).map(j => (x + lw * (i + 0.5) / 5, y + lh * (j + 0.5) / 4))).join()
    (names + dots, picked.map(c => overlap(here, c)).sum(default: 0), samples.filter(on-land).len())
  }
  let (x, y) = corners.sorted(key: cost).first()
  box(width: bw, height: bh, { place(top, drawn); place(top, dx: x, dy: y, small) })
}

// The scale asked: a bar under the map, a round number of kilometres about a quarter of its
// width, true along the meridians and at the frame's middle latitude (none on a map taller
// than 80° of latitude, the world's: no one scale holds there)
// The north arrow: an arrowhead, its left half black, pointing up, an N above it (the same
// letter in the page's six languages); the map's north is up wherever it is not centred on a pole
#let north-arrow = box(width: 10pt, height: 22pt, {
  place(dx: 5pt - 2.5pt, text(7pt, weight: "bold", "N"))
  place(dy: 9pt, polygon(fill: black, stroke: 0.5pt + black, (5pt, 0pt), (0pt, 12pt), (5pt, 9pt)))
  place(dy: 9pt, polygon(fill: white, stroke: 0.5pt + black, (5pt, 0pt), (10pt, 12pt), (5pt, 9pt)))
})

// Under the map: its scale bar (`scale`, left), its north arrow (`north`, right)
#let add-scale(drawn, m, scale: true, north: false) = {
  let (s, unit, bw, ..) = m
  let bar = if scale {
    let km-per-pt = KM-PER-DEGREE / s / (unit / 1pt)
    let wanted = bw / 1pt / 4 * km-per-pt
    let magnitude = calc.pow(10, calc.floor(calc.log(wanted)))
    let km = (5, 2, 1).map(f => f * magnitude).find(v => v <= wanted)
    let length = km / km-per-pt * 1pt
    let km-text = if km == calc.round(km) { str(int(km)) } else { str(km) }
    let bar = box(height: 14pt, width: length + 30pt, {
      place(dy: 9pt, rect(width: length / 2, height: 3pt, fill: black, stroke: 0.5pt + black))
      place(dx: length / 2, dy: 9pt, rect(width: length / 2, height: 3pt, fill: white, stroke: 0.5pt + black))
      place(dx: -2pt, text(7pt, "0"))
      place(dx: length - 4pt, text(7pt, km-text + " km"))
    })
    bar
  } else { none }
  // (the scale alone as ever, under the map's left edge)
  if not north { return stack(spacing: 3pt, drawn, pad(left: 2pt, bar)) }
  let row = grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
    if bar == none { [] } else { pad(left: 2pt, bar) }, if north { pad(right: 2pt, north-arrow) } else { [] })
  stack(spacing: 3pt, drawn, block(width: bw, row))
}

// The legend under the map, when it has anything to say (add-legend's keys); the map alone else
#let add-legend(drawn, m) = {
  let (kinds, town-icons, drawable, draw-icon, traced, sets, zone-sets, trips, values, value-unit, most-valued,
    bubble-r, ink, tint, zone-ink, zone-tint, hatch, lang, past, others, shown, page, bw, bh, approximate, shades, groups-n, ..) = m
  let all = (m.states)()
  let outlined = others + shown + sets.map(g => g.countries).join(default: ())
  // (the legend's word only when a dashed line is seen: one of them within the frame)
  let seen(q) = { let (x, y) = page(q); x >= 0pt and x <= bw and y >= 0pt and y <= bh }
  let approximate-drawn = past and outlined.filter(approximate).any(code =>
    all.at(code).at("l", default: ()).any(line => line.any(seen)))
  let edge-sample = (paint: luma(110), thickness: 0.7pt, dash: "dashed")
  let named-kinds = kinds.enumerate().filter(((_, k)) => k != none)
  // The icons' legend: each label once, its icon
  let icon-keys = ()
  for (i, spec) in town-icons.enumerate() {
    if spec != none and spec.label != none and drawable.at(i, default: false) and icon-keys.all(k => k.label != spec.label) {
      icon-keys.push((label: spec.label, glyph: draw-icon(spec.word, size: 10pt)))
    }
  }
  let named-lines = traced.filter(l => l.name != none)
  let any-key = sets.len() + zone-sets.len() + trips.len() + named-kinds.len() + values.len() + icon-keys.len()
  if any-key + named-lines.len() == 0 and not approximate-drawn { drawn } else {
    // The legend under the map: each group's colour and its name, each route's line, each
    // kind of flow's arrow, in their order
    let key(sample, name) = box(inset: (right: 5pt), stack(dir: ltr, spacing: 3pt, sample, text(8pt, name)))
    let arrow(colour, thickness, dash) = box(width: 16pt, height: 7pt, {
      place(dy: 3.5pt, line(length: 11pt, stroke: (paint: colour, thickness: thickness, dash: dash)))
      place(dx: 10pt, polygon(fill: colour, (0pt, 0.5pt), (6pt, 3.5pt), (0pt, 6.5pt)))
    })
    // (a pattern's sample larger: two of its lines seen at least)
    let (sw, sh) = if hatch { (14pt, 11pt) } else { (10pt, 7pt) }
    // (the shades first, the map's subject: their unit, then each class, light to dark)
    // (each its own key: a long legend goes on to the next line)
    let keys = if shades == none { () } else {
      (box(text(8pt, shades.unit + ":")),) + range(groups-n, sets.len()).map(i => key(box(width: sw, height: sh, fill: tint(i), stroke: 0.5pt + luma(110)), sets.at(i).name))
    }
    keys += sets.slice(0, groups-n).enumerate().map(((i, g)) => key(box(width: sw, height: sh, fill: tint(i), stroke: 0.5pt + luma(110)), g.name))
    keys += trips.enumerate().map(((i, t)) => key(arrow(ink(i), 1.5pt, if t.by == "land" { "dashed" } else { none }), t.name))
    keys += named-kinds.map(((i, k)) => key(arrow(ink(trips.len() + i), 2pt, none), k))
    keys += zone-sets.enumerate().map(((i, z)) => key(box(width: sw, height: sh, fill: zone-tint(i),
      stroke: (paint: zone-ink(i), thickness: 1pt, dash: "dashed")), z.name))
    keys += named-lines.map(l => key(box(width: 16pt, height: 7pt, place(dy: 3.5pt, line(length: 16pt, stroke: line-styles.at(l.style)))), l.name))
    keys += icon-keys.map(k => key(box(height: 10pt, k.glyph), k.label))
    if approximate-drawn {
      let word = (fr: "frontière approximative", en: "approximate border", de: "ungefähre Grenze",
        es: "frontera aproximada", it: "confine approssimativo", pt: "fronteira aproximada")
      keys.push(key(box(width: 16pt, height: 7pt, place(dy: 3.5pt, line(length: 16pt, stroke: edge-sample))),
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
    stack(spacing: 5pt, drawn, block(width: bw, {
      set text(8pt)
      set par(leading: 0.6em)
      keys.join([ ])
    }))
  }
}
