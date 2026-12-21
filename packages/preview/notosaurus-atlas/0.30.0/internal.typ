// The map of the figures' "map" family (typst_rules/map.md): countries, cities, regions,
// rivers, reliefs and waters from the atlas (made by tools/atlas.py from Natural Earth),
// never placed by the AI. A place is found by any of its names (the page's languages), a
// country by its three-letter or two-letter code too; one the atlas doesn't have stops the figure, said
// (never placed by guess). Routes and flows go from place to place, a sea route's way
// computed over the sea (ways.cbor). The frame holds the countries, regions, groups, cities,
// routes and flows asked (else the rivers, reliefs and waters); what is around drawn grey,
// cut to it.

// The files, each reading only those before it: plugin.typ (the geometry plugin, its calls and settings),
// data.typ (the atlas's files read back), geometry.typ, names.typ, find.typ (places by their names), ways.typ (sea routes), read.typ
// (the map's parameters), frame.typ, labels.typ, draw.typ, around.typ (locator, scale,
// legend); here one map's stages in their order, and map. Each imported whole: lib.typ takes
// what a document uses from here, the tests everything.

#import "plugin.typ": *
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
// function above, what they find handed on in one dictionary (`m`). `lenient`: what the atlas
// lacks left out, each said in `m.left-out`, the map's metadata <notosaurus-atlas-left-out>
// (`tell`: always, an empty list too; an inset's, only when it left anything out)
// `zoom`: its crowded marks in zoom insets (zoom-areas), under it with the far lands' insets
// `far` (each a function of the insets' width and height drawing one); `zoomed`: a zoom inset's
// own (its frame and projection, its towns and peaks: zoom-areas'), its other places' names
// left to the map (`silent`), no legend (`legend`: the map's says it); `far-ice`: a far land's
// inset under it draws some ice (its legend's key then, the insets having none)
#let one-map(countries: (), cities: (), regions: (), rivers: (), reliefs: (), waters: (), groups: (),
  routes: (), flows: (), year: none, pole: none, labels: true, values: (:), unit: none, zones: (),
  names: auto, frame: none, points: (), lines: (), icon: auto, width: 8cm, height: 7cm, least: 4, borders: none,
  lang: auto, silent: (:), numbers: (:), locator: false, scale: false, north: false, parallels: false, grid: false, hatch: false,
  shades: none, detail: 1pt, lenient: false, tell: true, zoom: false, far: (), zoomed: none, legend: true, projection: auto,
  elevation: false, far-ice: false) = context {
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
  let lang = map-language(lang)
  // The states drawn: a past year's (the past's borders, given by notosaurus-atlas-history's
  // map), else today's countries; handed to each stage by a function, `states`, as the past's
  // borders are (data.typ's atlas: an argument, a function's captures, hashed at each call or
  // each function, a function once), the stages naming `states()`, given on as `states`
  // (the past's borders with the map's year: a refusal tells a state of then from one of another;
  // the states read with them, as data.typ's country-outline reads them again, Typst's memo once)
  let history = if borders == none { none } else { borders + (year: year) }
  let all = year-borders(year, history)
  // (the values' unit, `value-unit`: the map's own `unit` is the length of an atlas unit; the map's
  // own icons, unless a function of the document's draws them)
  let m = (lang: lang, zoomed: zoomed, quiet: quiet, number-of: number-of, numbered: numbered, shades: shades, year: year, pole: pole,
    projection-asked: projection, past: year != none and year < today-from, s: atlas-scale,
    states: () => all, borders: () => history, values: values, value-unit: unit, hatch: hatch,
    draw-icon: if icon == auto { atlas-icon } else { icon }, own-icons: icon == auto, lenient: lenient, left-out: (),
    elevation: elevation, far-ice: far-ice)
  // Each name found in the atlas, never guessed
  m += read-shown(m, countries, regions, groups)
  m += read-zones(m, zones)
  m += area-colours(m)
  m += read-towns(m, cities, values, points)
  // (a zoom inset: the towns the map gave it, found there)
  if zoomed != none { m += (towns: zoomed.towns, town-icons: zoomed.town-icons) }
  let (traced, left) = read-lines(lines, lenient: lenient)
  m += (traced: traced, left-out: m.left-out + left)
  m += read-moving(m, routes, flows)
  m += route-colours(m)
  m += find-places(m, rivers, reliefs, waters)
  // (a zoom inset: of the peaks, its own)
  if zoomed != none { m += (lands: m.lands.filter(l => l.item.c not in ("peak", "volcano") or l.name in zoomed.peaks)) }
  // The frame, the projection (a grid's labels around the map: the map within the rest; a zoom
  // inset's: its own, zoom-areas', no grid)
  m += (room: grid-room(grid, lang, pole))
  // (the insets under it as wide as the map asked, its grid's labels' room too)
  let outer = width
  let (width, height) = (width - m.room.left - m.room.right, height - m.room.top - m.room.bottom)
  // (none left: the map mirrored, or a division by zero)
  if width <= 0pt or height <= 0pt {
    panic("width and height are the most the map takes, its grid's labels around it: " + repr(m.room.left + m.room.right)
      + " across, " + repr(m.room.top + m.room.bottom) + " down; more than them, or grid: false, not " + repr(outer)
      + " × " + repr(height + m.room.top + m.room.bottom))
  }
  if zoomed == none {
    m += frame-boxes(m, frame)
    m += frame-extent(m, least)
  } else {
    let (frame, k, cx, cy, w, h, ..) = zoomed
    m += (boxes: (frame,), framed: true, k: k, cx: cx, cy: cy, w: w, h: h)
  }
  if m.moving and pole == none and not m.framed { m += names-room(m, width, height) }
  m += map-projection(m, width, height)
  // (its pole as the projection found it: Antarctica's, on `projection: auto`)
  let pole = m.pole
  m += map-grid(m, grid)
  m += map-clip(m + (detail: detail))
  m += map-page(m)
  m += map-outlines(m)
  m += fine-places(m)
  // Marks too close to be told apart: enlarged in zoom insets (none with routes, flows or
  // circles, nor centred on a pole: map refuses one asked there), each inset as wide as the
  // far lands' and half the map at most (it may lie in a corner of it), its height three
  // quarters of that, two fifths of the map's at most, their number found first
  let gutter = 4pt
  // (an inset's width with its frame, and its map's height; the map's size named first, never
  // `m`: data.typ's atlas)
  let (bw, bh) = (m.bw, m.bh)
  let inset-size(n) = {
    let columns = calc.min(n, 3)
    let iw = (outer - gutter * (columns - 1)) / calc.max(columns, 2)
    (iw, calc.min((iw - 4pt) * 0.75, bh / 2))
  }
  // (on a conic's, Lambert's or Equal Earth's plane too, the inset its own, equirectangular: Europe
  // on its conic, Paris, Versailles and Saint-Denis in an inset; never centred on a pole)
  let zoom = if zoomed != none or pole != none or m.moving or values != (:) { false } else { zoom }
  let zoom-size(n) = {
    let iw = calc.min(inset-size(n).at(0), bw / 2) - 4pt
    (iw, calc.min(iw * 0.75, bh * 0.4))
  }
  let zoom-sized = zoom-size(far.len() + 1)
  let found = zoom-areas(m, zoom, zoom-sized)
  if found.zooms.len() > 1 {
    zoom-sized = zoom-size(far.len() + found.zooms.len())
    found = zoom-areas(m, zoom, zoom-sized)
  }
  m += found + (zoomed: zoomed)
  // The names wanted, then placed
  m += town-labels(m)
  m += area-labels(m)
  m += (curves: flow-curves(m))
  m += flow-labels(m)
  m += passed-labels(m, cities, waters, reliefs)
  m += (wanted: country-labels(m, countries-to-name(m, m.countries-kept, names)))
  // (each zoom's letter beside its rectangle, placed as a name, always written: A, B…, its
  // inset's title the same letter)
  m += (wanted: m.wanted + m.zooms.zip(m.zoom-frames).map(((z, (x, y, w, h))) => (at: (x + w / 2, y + h / 2),
    dot: true, zoom: true, crowd: true, mark: calc.max(w, h) / 2, body: text(8pt, weight: "bold", z.letter))))
  m += place-names(m, labels)
  m += grid-labels(m)
  // The shapes, from the back to the front
  m += map-styles(m, hatch)
  let drawn = box(width: m.bw, height: m.bh, clip: true, fill: m.water, canvas({
    draw-land(m)
    draw-regions(m)
    draw-shaded-shapes(m)
    draw-zones(m)
    if zoomed != none { draw-context(m) }
    draw-outlines(m)
    draw-circles(m)
    draw-waters(m)
    draw-world-edge(m)
    draw-grid(m, parallels)
    if parallels { draw-parallels(m) }
    draw-routes(m)
    draw-flows(m)
    draw-marks(m)
  }))
  // Its zoom insets, each framed as its rectangle on the map, titled by its letter and its place
  // (« A · Île-de-France »), how much it enlarges in its corner (×4: no word, any language; a
  // scale bar too when the map has one, in its own kilometres), its places named in it alone: in
  // the map's corners when they hide nothing of it (zoom-corners), two thin lines from its
  // rectangle to it, else under it, after the far lands' insets
  let zoom-insets = m.zooms.map(z => {
    let inner = one-map(countries: countries, regions: regions, rivers: rivers, reliefs: reliefs, waters: waters, groups: groups,
      zones: zones, lines: lines, year: year, labels: labels, names: false, icon: icon, borders: borders, lang: lang,
      silent: (countries: countries, cities: silent.at("cities", default: ()), regions: regions, rivers: rivers,
        reliefs: reliefs.filter(n => n not in z.peaks), waters: waters),
      numbers: numbers, hatch: hatch, shades: shades, detail: detail, lenient: lenient, tell: false, scale: scale,
      zoomed: z, legend: false, width: zoom-sized.at(0), height: zoom-sized.at(1), elevation: elevation)
    let title = text(7.5pt, weight: "bold", z.letter + if z.title != none { " · " + z.title })
    let times = text(7pt, fill: luma(90), "×" + str(z.times))
    // (its title on one line: the inset as wide as it, when its map is narrower)
    let wide = calc.max(measure(inner).width, measure(title).width + 4pt + measure(times).width)
    block(stroke: zoom-ink, fill: white, inset: 2pt, breakable: false, stack(spacing: 2pt,
      box(width: wide, std.grid(columns: (1fr, auto), column-gutter: 4pt, title, times)), inner))
  })
  let corners = if locator or zoom-insets.len() == 0 { none } else { zoom-corners(m, zoom-insets.map(measure)) }
  let drawn = if corners == none { drawn } else {
    box(width: m.bw, height: m.bh, canvas({
      place(top, drawn)
      for (b, (x, y), frame) in zoom-insets.zip(corners, m.zoom-frames) {
        let size = measure(b)
        for (a, c) in zoom-leads(frame, (x, y, size.width, size.height), m.placed) {
          place(line(start: a, end: c, stroke: 0.4pt + luma(60)))
        }
        place(top, dx: x, dy: y, b)
      }
    }))
  }
  let under = if corners == none { zoom-insets } else { () }
  // Around the map: the locator, the grid's labels (outside the frame: never under a corner's
  // inset), the scale, the legend
  let drawn = if not locator or pole != none { drawn } else { add-locator(drawn, m) }
  let drawn = add-grid(drawn, m)
  // (a scale on a map of less than 80° of latitude, or centred on a pole; a north arrow asked)
  let scaled = scale and not (pole == none and m.h > 80 * m.s)
  let drawn = if not scaled and not north { drawn } else { add-scale(drawn, m, scale: scaled, north: north) }
  let drawn = if legend { add-legend(drawn, m) } else { drawn }
  let drawn = if lenient and (tell or m.left-out.len() > 0) { drawn + [#metadata(m.left-out)<notosaurus-atlas-left-out>] } else { drawn }
  // Under it, its insets: the far lands' (map's), then the zooms' no corner took
  let n = far.len() + under.len()
  if n == 0 { return drawn }
  let iw = inset-size(n).at(0)
  // (each inset framed in 2pt each side: none left within, its map mirrored)
  if iw <= 4pt {
    let columns = calc.min(n, 3)
    panic("width is the most the map takes, its insets under it side by side, each framed (4pt), " + repr(gutter)
      + " between them: more than " + repr(4pt * calc.max(columns, 2) + gutter * (columns - 1)) + " for " + str(n)
      + if n == 1 { " inset" } else { " insets" } + ", not " + repr(outer))
  }
  let ih = calc.min((iw - 4pt) * 0.75, measure(drawn).height / 2)
  // (the map in a context of its own, as when map laid the far lands' insets out: their pages
  // the same to the pixel)
  stack(spacing: 6pt, context drawn, std.grid(columns: calc.min(n, 3), gutter: gutter, ..far.map(f => f(iw, ih)), ..under))
}

// American spellings, as Typst itself writes them (color, center), taken for the British ones
// the atlas writes (colour, centre): an item's key (a group's, a zone's, a route's, a flow's,
// the shades'), the other its own; both given, refused
#let american = (color: "colour", center: "centre")
#let in-british(item) = if type(item) == array { item.map(in-british) } else if type(item) != dictionary { item } else {
  let item = item
  for (us, uk) in american {
    if us in item {
      if uk in item { panic("\"" + us + "\" and \"" + uk + "\" are the same, given twice: one of them") }
      item.insert(uk, item.remove(us))
    }
  }
  item
}

// countries: shown white and framed (names or codes); cities: a red dot each; regions: of
// the countries shown, coloured, their country's others outlined; rivers: blue lines;
// reliefs (mountains, deserts, plains, peninsulas, islands) and waters (oceans, seas, gulfs,
// straits, canals, lakes): coloured, a ring when too small to see; groups: countries or regions (of a country shown or grouped) coloured by
// group, one colour each, a legend under the map, all framed; routes: (name, places, by: "sea"
// or "land"), each its way in its colour with arrows; flows: (from, to, kind, value, label),
// a curved arrow each, its kind's colour, as wide as its value; routes and flows in the
// legend, framed; each named when labels; grid: meridians and parallels at a step, labelled in
// degrees around the map; width, height: the most the map takes. A country with its far parts
// or lands (its overseas departments, its archipelagos across the sea, Greenland beside
// Denmark): the country's map, each far one in an inset under it, named, at its own scale (an
// island seen, half a degree around it at least), its cities in it; a far part like its main
// land (Alaska, Hawaii: "w") whenever the country is shown. `insets: false` draws them where
// they are (the world). Else, and with routes, flows, groups, zones, values, a frame, a year or
// a pole, one map. `borders`: the past's, given by notosaurus-atlas-history's map (a past year
// drawn only with them). `elevation`: the land in tints of its altitude (draw-elevation), its
// legend under the map; groups and shades refused beside it
#let map(countries: (), cities: (), regions: (), rivers: (), reliefs: (), waters: (), groups: (),
  zones: (), routes: (), flows: (), circles: none, points: (), lines: (), frame: none, pole: none, year: none,
  labels: auto, insets: true, zoom: auto, locator: false, scale: false, north: false, parallels: false, grid: false, print: "color", icon-set: auto,
  width: 8cm, height: 7cm, lang: auto, borders: none, shades: none, detail: 1pt, lenient: false, projection: auto,
  elevation: false) = {
  let (groups, zones, routes, flows, shades) = (groups, zones, routes, flows, shades).map(in-british)
  // (each list a list, one item given alone without its comma; another value refused with its
  // item's form, before any reads it)
  let (groups, zones, routes, flows, points, lines) = ((groups, group-form), (zones, zone-form), (routes, route-form),
    (flows, flow-form), (points, point-form), (lines, line-form)).map(((x, form)) => items(x, form))
  let (print, projection) = read-options(year: year, pole: pole, north: north, locator: locator, scale: scale,
    parallels: parallels, print: print, detail: detail, lenient: lenient, grid: grid, projection: projection, insets: insets,
    zoom: zoom, routes: routes, flows: flows, circles: circles, elevation: elevation, groups: groups, shades: shades,
    width: width, height: height)
  let (values, unit) = read-circles(circles)
  let shades = read-shades(shades, print, lenient)
  // (one place by its name alone, or its dictionary alone: countries: (name: "France", label: 1))
  let (countries, regions) = (named-items(countries, "countries"), named-items(regions, "regions"))
  // (the largest cities asked: (largest: 5) alone or among the cities named, those of the
  // countries shown, grouped or in a zone; today's countries': a past year's map names its own)
  let largest(item) = type(item) == dictionary and "largest" in item
  let cities = named-items(cities, "cities")
  if cities.any(largest) {
    if year != none and year < today-from {
      panic("the largest cities are today's countries': on a map of " + str(year) + ", name the cities")
    }
    let of-each(v, form) = v.map(g => if type(g) == dictionary { listed-in(g, "countries", form) } else { panic(form) }).join(default: ())
    let named = countries + of-each(groups, group-form) + of-each(zones, zone-form)
    let codes = named.map(n => if type(n) == dictionary { n.at("name", default: none) } else { n }).filter(n => type(n) == str)
      .map(n => { let c = country-code(n); if c != none { (c,) } else { area-codes(n) } }).filter(c => c != none).join(default: ()).dedup()
    cities = cities.map(c => if largest(c) { largest-cities(c, codes) } else { (c,) }).join(default: ())
  }
  // (one river, relief or water by its name alone, as one country: rivers: "Loire")
  let (rivers, reliefs, waters) = ("rivers", "reliefs", "waters").zip((rivers, reliefs, waters)).map(((kind, x)) => named-items(x, kind))
  let read = read-labels(labels, (countries: countries, cities: cities, regions: regions, rivers: rivers,
    reliefs: reliefs, waters: waters))
  let (countries, cities, regions, rivers, reliefs, waters) = label-kinds.map(kind => read.names.at(kind))
  let one = one-map.with(rivers: rivers, reliefs: reliefs, waters: waters, groups: groups, routes: routes,
    flows: flows, year: year, pole: pole, labels: read.on, unit: unit, names: read.countries, icon: icon-set, borders: borders,
    lang: lang, silent: read.silent, numbers: read.numbers, parallels: parallels, hatch: print == "bw", shades: shades,
    detail: detail, lenient: lenient, projection: projection, elevation: elevation)
  let whole() = one(countries: countries, cities: cities, regions: regions, values: values, zones: zones, frame: frame,
    points: points, lines: lines, width: width, height: height, locator: locator, scale: scale, north: north, grid: grid, zoom: zoom)
  if (not insets or year != none or pole != none or routes.len() + flows.len() + groups.len() + zones.len() + points.len() + lines.len() > 0
    or values != (:) or frame != none or shades != none) { return whole() }
  let held = countries.map(n => country-code(n)).filter(c => c != none)
  // Far: a country's part ("t") its country's frame does not nearly reach (taken in, that
  // frame would grow by more than a tenth one way: Hawaii, not Kaliningrad beside Russia), or a
  // land it holds ("o") whose frame lies farther than 3° from the country's (the Faroes, not
  // Jersey), the country shown too; asked in countries, or in regions (Guadeloupe among France's)
  let far-from(code) = {
    let c = atlas().countries.at(code)
    let of = c.at("o", default: none)
    if of == none or of not in held { return false }
    let (a, b) = (c.f, atlas().countries.at(of).f)
    if "t" in c {
      let grown(i, j) = (calc.max(a.at(j), b.at(j)) - calc.min(a.at(i), b.at(i))) / calc.max(b.at(j) - b.at(i), 1)
      return grown(0, 2) > 1.1 or grown(1, 3) > 1.1
    }
    calc.max(a.at(0) - b.at(2), b.at(0) - a.at(2), a.at(1) - b.at(3), b.at(1) - a.at(3)) > 3 * atlas-scale
  }
  // (a region of a country shown stays one, coloured among the others: Hawaii among the states;
  // one the atlas has as a country, a part or a land of one shown, is far as it would be among
  // the countries: Greenland among Denmark's regions)
  let asked = countries + regions.filter(n => type(n) == str and region-of(n, held) == none and country-code(n) != none)
  let far = asked.filter(n => type(n) == str and country-code(n) != none and far-from(country-code(n)))
  // (and a far part drawn whenever its country is ("w": a part like its main land, Alaska and
  // Hawaii among the states), asked or not, as a school atlas draws the United States)
  for (code, c) in atlas().countries.pairs() {
    if "w" in c and far-from(code) and not far.any(n => country-code(n) == code) { far.push(name-in(c, "en")) }
  }
  // (and a far part a city asked is in, a degree around it: Cayenne's French Guiana beside
  // France, never the main map stretched across the ocean to it)
  let within-of(c, code) = within((c.x, c.y), atlas().countries.at(code).b, dx: atlas-scale)
  let parts = if held.len() == 0 or cities.len() == 0 { () } else { atlas().countries.keys().filter(far-from) }
  for name in cities.filter(n => type(n) == str) {
    let i = city-index(name, held)
    if i == none { continue }
    let part = parts.find(code => within-of(atlas().cities.at(i), code))
    if part != none and not far.any(n => country-code(n) == part) { far.push(name-in(atlas().countries.at(part), "en")) }
  }
  if far.len() == 0 { return whole() }
  // Each city in the inset whose land holds it (a degree around), else the main map's
  let home(name) = {
    let i = city-index(name, held)
    if i == none { return none }
    far.find(n => within-of(atlas().cities.at(i), country-code(n)))
  }
  let homes = cities.map(home)
  // Each river, relief or water in the inset whose land holds it (its box within the land's, a
  // degree around: the Yukon in Alaska's), else the main map's: an inset given the main map's
  // (the Mississippi) was framed on them, its land a speck
  let near = union(held.map(code => atlas().countries.at(code).b))
  let place-homes(names, file, what) = {
    if names.len() == 0 { return () }
    let file-places = { let read = places-file(file); () => read }
    names.map(name => if type(name) != str { none } else {
      let found = in-lookup(file-places, name, what, near)
      // (lenient: one the atlas lacks left out on the main map, said there)
      if refused(found) and lenient { return none }
      let b = sure(found).b
      far.find(n => {
        let l = atlas().countries.at(country-code(n)).b
        (b.at(0) >= l.at(0) - atlas-scale and b.at(2) <= l.at(2) + atlas-scale
          and b.at(1) >= l.at(1) - atlas-scale and b.at(3) <= l.at(3) + atlas-scale)
      })
    })
  }
  let in-place(names, homes, n) = names.zip(homes).filter(((_, h)) => h == n).map(((x, _)) => x)
  let (river-homes, relief-homes, water-homes) = (
    place-homes(rivers, "rivers.cbor", "river"), place-homes(reliefs, "reliefs.cbor", "relief"),
    place-homes(waters, "waters.cbor", "water"))
  // (each inset without a legend: the main map's says what they draw, the elevation's classes once,
  // its ice too when only an inset's land holds some, Greenland beside Denmark)
  // (each inset half the map's width at most, and half its main map's height: one alone, Hawaii
  // under the United States, was as large as the map, taller than it; laid out by the main
  // map's one-map, its zoom insets beside them: each a function of its width and height)
  let far-inset(n) = (iw, ih) => block(stroke: 0.5pt + luma(110), inset: 2pt, breakable: false, stack(spacing: 2pt,
    context {
      let lang = if lang == auto { text.lang } else { lang }
      text(7.5pt, weight: "bold", label-of(n, atlas().countries.at(country-code(n)), if lang in languages { lang }))
    },
    one(countries: (n,), cities: cities.zip(homes).filter(((_, h)) => h == n).map(((c, _)) => c),
      rivers: in-place(rivers, river-homes, n), reliefs: in-place(reliefs, relief-homes, n),
      waters: in-place(waters, water-homes, n), width: iw - 4pt, height: ih, least: 0.5, tell: false, legend: false),
  ))
  one(countries: countries.filter(n => n not in far), regions: regions.filter(n => n not in far),
    cities: cities.zip(homes).filter(((_, h)) => h == none).map(((c, _)) => c), width: width, height: height,
    locator: locator, scale: scale, north: north, grid: grid, rivers: in-place(rivers, river-homes, none),
    reliefs: in-place(reliefs, relief-homes, none), waters: in-place(waters, water-homes, none),
    zoom: zoom, far: far.map(far-inset), far-ice: elevation and far.any(n => ice-within(atlas().countries.at(country-code(n)).b)))
}
