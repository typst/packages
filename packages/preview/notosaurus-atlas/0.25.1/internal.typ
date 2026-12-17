// The map of the figures' "map" family (typst_rules/map.md): countries, cities, regions,
// rivers, reliefs and waters from the atlas (made by tools/atlas.py from Natural Earth),
// never placed by the AI. A place is found by any of its names (the page's languages), a
// country by its three-letter or two-letter code too; one the atlas doesn't have stops the figure, said
// (never placed by guess). Routes and flows go from place to place, a sea route's way
// computed over the sea (ways.cbor). The frame holds the countries, regions, groups, cities,
// routes and flows asked (else the rivers, reliefs and waters); what is around drawn grey,
// cut to it.

// The files, each reading only those before it: data.typ (the atlas's files read back),
// geometry.typ, names.typ, find.typ (places by their names), ways.typ (sea routes), read.typ
// (the map's parameters), frame.typ, labels.typ, draw.typ, around.typ (locator, scale,
// legend); here one map's stages in their order, and map. Each imported whole: lib.typ and the
// tests read everything from here.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *
#import "find.typ": *
#import "ways.typ": *
#import "read.typ": *
#import "frame.typ": *
#import "labels.typ": *
#import "draw.typ": *
#import "around.typ": *

// One map (map's, or an inset's): its stages in their order (docs/how-it-works.md), each a
// function above, what they find handed on in one dictionary (`m`)
#let one-map(countries: (), cities: (), regions: (), rivers: (), reliefs: (), waters: (), groups: (),
  routes: (), flows: (), year: none, pole: none, labels: true, values: (:), unit: none, zones: (),
  names: auto, frame: none, points: (), lines: (), icon: auto, width: 8cm, height: 7cm, least: 4, borders: none,
  lang: auto, silent: (:), numbers: (:), locator: false, scale: false, north: false, parallels: false, hatch: false, shades: none,
  detail: 1pt) = context {
  if type(north) != bool { panic("north is true (a north arrow under the map) or false, not " + repr(north)) }
  if north and pole != none {
    panic("a map centred on a pole has no one north (it lies toward the pole, or away from it): north: false")
  }
  // (a place asked whose name is not written: drawn, its name left out, `silent` by its kind)
  let quiet(kind, name) = name in silent.at(kind, default: ())
  // (a place asked marked: its number or letter in a white box, in place of its name, always
  // written: an exercise's map; none when not. In its kind's ink, as its name would be: a
  // river's blue, a relief's brown, never taken for its neighbour's)
  let number-of(kind, name) = if type(name) == str { numbers.at(kind, default: (:)).at(name, default: none) }
  let mark-inks = (countries: luma(40), cities: black, regions: luma(40), rivers: rgb("#1f5a8f"),
    reliefs: rgb("#6b4a1f"), waters: rgb("#1f5a8f"))
  let numbered(n, kind) = box(fill: white, stroke: 0.6pt + mark-inks.at(kind), radius: 2.5pt, inset: (x: 1.6pt, y: 1.2pt),
    text(7pt, weight: "bold", fill: mark-inks.at(kind), str(n)))
  let lang = map-language(lang, locator, scale, parallels, pole)
  // The states drawn: a past year's (the past's borders, given by notosaurus-atlas-history's
  // map), else today's countries; handed to each stage by a function, as the past's borders are
  // (an argument is hashed at each call, a function's captures once: never the whole atlas)
  let all = year-borders(year, borders)
  // (the values' unit, `value-unit`: the map's own `unit` is the length of an atlas unit; the map's
  // own icons, unless a function of the document's draws them)
  let m = (lang: lang, quiet: quiet, number-of: number-of, numbered: numbered, shades: shades, year: year, pole: pole, past: year != none and year < today-from, s: atlas-scale,
    states: () => all, borders: () => borders, values: values, value-unit: unit, hatch: hatch,
    draw-icon: if icon == auto { atlas-icon } else { icon })
  // Each name found in the atlas, never guessed
  m += read-shown(m, countries, regions, groups)
  m += (zone-sets: read-zones(m, zones))
  m += area-colours(m)
  m += read-towns(m, cities, values, points)
  m += (traced: read-lines(lines))
  m += read-moving(m, routes, flows)
  m += route-colours(m)
  m += find-places(m, rivers, reliefs, waters)
  // The frame, the projection
  m += frame-boxes(m, frame)
  m += frame-extent(m, least)
  if m.moving and pole == none and not m.framed { m += names-room(m, width, height) }
  m += map-projection(m, width, height)
  m += map-clip(m + (detail: detail))
  m += map-page(m)
  m += map-outlines(m)
  // The names wanted, then placed
  m += town-labels(m)
  m += area-labels(m)
  m += (curves: flow-curves(m))
  m += flow-labels(m)
  m += passed-labels(m, cities, waters, reliefs)
  m += (wanted: country-labels(m, countries-to-name(m, countries, names)))
  m += place-names(m, labels)
  // The shapes, from the back to the front
  m += map-styles(m, hatch)
  let drawn = box(width: m.bw, height: m.bh, clip: true, fill: m.water, {
    draw-land(m)
    draw-regions(m)
    draw-zones(m)
    draw-outlines(m)
    draw-circles(m)
    draw-waters(m)
    if parallels { draw-parallels(m) }
    draw-routes(m)
    draw-flows(m)
    draw-marks(m)
  })
  // Around the map: the locator, the scale, the legend
  let drawn = if not locator or pole != none { drawn } else { add-locator(drawn, m) }
  // (a scale on a map of less than 80° of latitude, or centred on a pole; a north arrow asked)
  let scaled = scale and not (pole == none and m.h > 80 * m.s)
  let drawn = if not scaled and not north { drawn } else { add-scale(drawn, m, scale: scaled, north: north) }
  add-legend(drawn, m)
}

// countries: shown white and framed (names or codes); cities: a red dot each; regions: of
// the countries shown, coloured, their country's others outlined; rivers: blue lines;
// reliefs (mountains, deserts, plains, peninsulas, islands) and waters (oceans, seas, gulfs,
// straits, canals, lakes): coloured, a ring when too small to see; groups: countries or regions (of a country shown or grouped) coloured by
// group, one colour each, a legend under the map, all framed; routes: (name, places, by: "sea"
// or "land"), each its way in its colour with arrows; flows: (from, to, kind, value, label),
// a curved arrow each, its kind's colour, as wide as its value; routes and flows in the
// legend, framed; each named when labels; width, height: the most the map takes
#let map(countries: (), cities: (), regions: (), rivers: (), reliefs: (), waters: (), groups: (),
  zones: (), routes: (), flows: (), circles: none, points: (), lines: (), frame: none, pole: none, year: none,
  labels: auto, insets: true, locator: false, scale: false, north: false, parallels: false, print: "colour", icon-set: auto,
  width: 8cm, height: 7cm, lang: auto, borders: none, shades: none, detail: 1pt) = {
  // (the least distance between two points of an outline on the page: finer, heavier)
  if type(detail) != length or detail.em != 0 or detail.abs <= 0pt {
    panic("detail is a length on the page, the least between two points of an outline: 1pt by default, 2pt lighter (coasts a little smoother), not " + repr(detail))
  }
  if print not in ("colour", "bw") {
    panic("print is \"colour\" or \"bw\" (a page printed in black and white: each group and zone a black pattern), not " + repr(print))
  }
  if type(insets) != bool { panic("insets is true (far lands each in an inset under the map) or false (where they lie), not " + repr(insets)) }
  // Proportional circles: (values: a city's name and its value each, unit: as the legend writes it)
  let circle-form = "circles is (values: (\"Tokyo\": 37.4, \"Delhi\": 32.9), unit: \"million people\"): each city's value, or population(\"Tokyo\", \"Delhi\"), and its unit as the legend writes it"
  let (values, unit) = if circles == none { ((:), none) } else {
    if type(circles) != dictionary or "values" not in circles or "unit" not in circles { panic(circle-form) }
    for key in circles.keys() {
      if key not in ("values", "unit") { panic("circles holds values and a unit, not \"" + key + "\"") }
    }
    if type(circles.values) != dictionary { panic(circle-form + "; values not " + repr(circles.values)) }
    (circles.values, circles.unit)
  }
  // Shades (a choropleth): each country's or region's value, their unit as the legend writes
  // it, in classes: `breaks` their bounds (the lesson's: 50, 100, 200), else `classes` (4 by
  // default) of about as many places each, their bounds rounded to two figures
  let shade-form = "shades is (values: (\"France\": 120, \"Spain\": 94), unit: \"inhabitants per km²\"): each country's or region's value, and their unit as the legend writes it; classes: 2 to 6 (4 by default), or breaks: (50, 100, 200), the classes' bounds"
  let shades = if shades == none { none } else {
    if type(shades) != dictionary or "values" not in shades or "unit" not in shades { panic(shade-form) }
    for key in shades.keys() {
      if key not in ("values", "unit", "classes", "breaks") { panic("shades holds values, a unit, classes or breaks, not \"" + key + "\"") }
    }
    let vals = shades.values
    if type(vals) != dictionary or vals.len() == 0 or vals.values().any(v => type(v) not in (int, float)) {
      panic(shade-form + "; values not " + repr(vals))
    }
    if type(shades.unit) not in (str, content) { panic(shade-form + "; unit not " + repr(shades.unit)) }
    let breaks = shades.at("breaks", default: none)
    if breaks == none {
      let k = shades.at("classes", default: 4)
      if type(k) != int or k < 2 or k > 6 { panic(shade-form + "; classes not " + repr(k)) }
      // (a bound rounded to two figures: 1234 → 1200, 0.0456 → 0.046)
      let nice(x) = if x == 0 { 0 } else {
        let d = calc.floor(calc.log(calc.abs(x)))
        calc.round(x / calc.pow(10.0, d - 1)) * calc.pow(10.0, d - 1)
      }
      let sorted = vals.values().sorted()
      let n = sorted.len()
      // (the lowest class never empty, a bound never twice)
      breaks = range(1, k).map(j => nice(sorted.at(calc.min(n - 1, calc.floor(j * n / k))))).dedup().filter(x => x > sorted.first())
    } else {
      if "classes" in shades { panic("shades takes classes or breaks, not both") }
      if (type(breaks) != array or breaks.len() < 1 or breaks.len() > 5 or breaks.any(x => type(x) not in (int, float))
        or range(1, breaks.len()).any(j => breaks.at(j) <= breaks.at(j - 1))) {
        panic(shade-form + "; breaks (one to five numbers, rising) not " + repr(breaks))
      }
    }
    (values: vals, unit: shades.unit, breaks: breaks)
  }
  // (one place by its name alone, or its dictionary alone: countries: (name: "France", label: 1))
  let countries = if type(countries) in (str, dictionary) { (countries,) } else { countries }
  let regions = if type(regions) in (str, dictionary) { (regions,) } else { regions }
  // (the largest cities asked: (largest: 5) alone or among the cities named, those of the
  // countries shown, grouped or in a zone; today's countries': a past year's map names its own)
  let largest(item) = type(item) == dictionary and "largest" in item
  let cities = if type(cities) in (str, dictionary) { (cities,) } else { cities }
  if cities.any(largest) {
    if year != none and year < today-from {
      panic("the largest cities are today's countries': on a map of " + str(year) + ", name the cities")
    }
    let listed(v) = if type(v) in (str, dictionary) { (v,) } else { v }
    let of-each(v) = (if type(v) == dictionary { (v,) } else { v }).map(g => listed(g.at("countries", default: ()))).join(default: ())
    let named = countries + of-each(groups) + of-each(zones)
    let codes = named.map(n => if type(n) == dictionary { n.at("name", default: none) } else { n }).filter(n => type(n) == str)
      .map(n => { let c = country-code(n); if c != none { (c,) } else { area-codes(n) } }).filter(c => c != none).join(default: ()).dedup()
    cities = cities.map(c => if largest(c) { largest-cities(c, codes) } else { (c,) }).join(default: ())
  }
  // (one river, relief or water by its name alone, as one country: rivers: "Loire")
  let (rivers, reliefs, waters) = (rivers, reliefs, waters).map(v => if type(v) in (str, dictionary) { (v,) } else { v })
  let read = read-labels(labels, (countries: countries, cities: cities, regions: regions, rivers: rivers,
    reliefs: reliefs, waters: waters))
  let (countries, cities, regions, rivers, reliefs, waters) = label-kinds.map(kind => read.names.at(kind))
  if year != none and type(year) != int {
    panic("year is a whole number, year: 1914, not " + repr(year))
  }
  let one = one-map.with(rivers: rivers, reliefs: reliefs, waters: waters, groups: groups, routes: routes,
    flows: flows, year: year, pole: pole, labels: read.on, unit: unit, names: read.countries, icon: icon-set, borders: borders,
    lang: lang, silent: read.silent, numbers: read.numbers, parallels: parallels, hatch: print == "bw", shades: shades,
    detail: detail)
  let whole() = one(countries: countries, cities: cities, regions: regions, values: values, zones: zones, frame: frame,
    points: points, lines: lines, width: width, height: height, locator: locator, scale: scale, north: north)
  if (not insets or year != none or pole != none or routes.len() + flows.len() + groups.len() + zones.len() + points.len() + lines.len() > 0
    or values != (:) or frame != none or shades != none) { return whole() }
  let held = countries.map(n => country-code(n)).filter(c => c != none)
  // Far: a country's part ("t") its country's frame does not nearly reach (taken in, that
  // frame would grow by more than a tenth one way: Hawaii, not Kaliningrad beside Russia), or a
  // land it holds ("o") whose frame lies farther than 3° from the country's (the Faroes, not
  // Jersey), the country shown too; asked in countries, or in regions (Guadeloupe among France's)
  let far-from(code) = {
    let c = atlas.countries.at(code)
    let of = c.at("o", default: none)
    if of == none or of not in held { return false }
    let (a, b) = (c.f, atlas.countries.at(of).f)
    if "t" in c {
      let grown(i, j) = (calc.max(a.at(j), b.at(j)) - calc.min(a.at(i), b.at(i))) / calc.max(b.at(j) - b.at(i), 1)
      return grown(0, 2) > 1.1 or grown(1, 3) > 1.1
    }
    calc.max(a.at(0) - b.at(2), b.at(0) - a.at(2), a.at(1) - b.at(3), b.at(1) - a.at(3)) > 3 * atlas.scale
  }
  // (a region of a country shown stays one, coloured among the others: Hawaii among the states;
  // one the atlas has as a country, a part or a land of one shown, is far as it would be among
  // the countries: Greenland among Denmark's regions)
  let asked = countries + regions.filter(n => type(n) == str and region-of(n, held) == none and country-code(n) != none)
  let far = asked.filter(n => type(n) == str and country-code(n) != none and far-from(country-code(n)))
  // (and a far part drawn whenever its country is ("w": a part like its main land, Alaska and
  // Hawaii among the states), asked or not, as a school atlas draws the United States)
  for (code, c) in atlas.countries.pairs() {
    if "w" in c and far-from(code) and not far.any(n => country-code(n) == code) { far.push(name-in(c, "en")) }
  }
  // (and a far part a city asked is in, a degree around it: Cayenne's French Guiana beside
  // France, never the main map stretched across the ocean to it)
  let within-of(c, code) = {
    let b = atlas.countries.at(code).b
    c.x >= b.at(0) - atlas.scale and c.x <= b.at(2) + atlas.scale and c.y >= b.at(1) - atlas.scale and c.y <= b.at(3) + atlas.scale
  }
  let parts = if held.len() == 0 or cities.len() == 0 { () } else { atlas.countries.keys().filter(far-from) }
  for name in cities.filter(n => type(n) == str) {
    let i = city-index(name, held)
    if i == none { continue }
    let part = parts.find(code => within-of(atlas.cities.at(i), code))
    if part != none and not far.any(n => country-code(n) == part) { far.push(name-in(atlas.countries.at(part), "en")) }
  }
  if far.len() == 0 { return whole() }
  // Each city in the inset whose land holds it (a degree around), else the main map's
  let home(name) = {
    let i = city-index(name, held)
    if i == none { return none }
    far.find(n => within-of(atlas.cities.at(i), country-code(n)))
  }
  let homes = cities.map(home)
  // Each river, relief or water in the inset whose land holds it (its box within the land's, a
  // degree around: the Yukon in Alaska's), else the main map's: an inset given the main map's
  // (the Mississippi) was framed on them, its land a speck
  let held-boxes = held.map(code => atlas.countries.at(code).b)
  let near = (calc.min(..held-boxes.map(b => b.at(0))), calc.min(..held-boxes.map(b => b.at(1))),
    calc.max(..held-boxes.map(b => b.at(2))), calc.max(..held-boxes.map(b => b.at(3))))
  let place-homes(names, file, what) = {
    if names.len() == 0 { return () }
    let all = places-file(file)
    names.map(name => if type(name) != str { none } else {
      let b = find-in(all, name, what, near).b
      far.find(n => {
        let l = atlas.countries.at(country-code(n)).b
        (b.at(0) >= l.at(0) - atlas.scale and b.at(2) <= l.at(2) + atlas.scale
          and b.at(1) >= l.at(1) - atlas.scale and b.at(3) <= l.at(3) + atlas.scale)
      })
    })
  }
  let in-place(names, homes, n) = names.zip(homes).filter(((_, h)) => h == n).map(((x, _)) => x)
  let (river-homes, relief-homes, water-homes) = (
    place-homes(rivers, "rivers.cbor", "river"), place-homes(reliefs, "reliefs.cbor", "relief"),
    place-homes(waters, "waters.cbor", "water"))
  let main = one(countries: countries.filter(n => n not in far), regions: regions.filter(n => n not in far),
    cities: cities.zip(homes).filter(((_, h)) => h == none).map(((c, _)) => c), width: width, height: height,
    locator: locator, scale: scale, north: north, rivers: in-place(rivers, river-homes, none),
    reliefs: in-place(reliefs, relief-homes, none), waters: in-place(waters, water-homes, none))
  let columns = calc.min(far.len(), 3)
  let gutter = 4pt
  // (each inset half the map's width at most, and half its main map's height: one alone, Hawaii
  // under the United States, was as large as the map, taller than it)
  let iw = (width - gutter * (columns - 1)) / calc.max(columns, 2)
  context {
    let ih = calc.min((iw - 4pt) * 0.75, measure(main).height / 2)
    let insets = far.map(n => block(stroke: 0.5pt + luma(110), inset: 2pt, breakable: false, stack(spacing: 2pt,
      context {
        let lang = if lang == auto { text.lang } else { lang }
        text(7.5pt, weight: "bold", label-of(n, atlas.countries.at(country-code(n)), if lang in languages { lang }))
      },
      one(countries: (n,), cities: cities.zip(homes).filter(((_, h)) => h == n).map(((c, _)) => c),
        rivers: in-place(rivers, river-homes, n), reliefs: in-place(reliefs, relief-homes, n),
        waters: in-place(waters, water-homes, n), width: iw - 4pt, height: ih, least: 0.5),
    )))
    stack(spacing: 6pt, main, grid(columns: columns, gutter: gutter, ..insets))
  }
}
