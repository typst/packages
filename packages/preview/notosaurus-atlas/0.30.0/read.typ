// The map's parameters read and checked: colours, groups, routes and flows, what is shown,
// zones and points of one's own (GeoJSON), towns, lines, labels; each a dictionary the
// stages after use, a mistake refused, said.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *
#import "find.typ": *
#import "ways.typ": *

// The groups' colours, one each in their order: Okabe and Ito's, told apart by those who see
// colours differently, light enough for a name on them; the sky blue, nearest the sea's, last
// of theirs; then a purple, bluer and darker than their pink (the lessons' Ottoman Empire, a
// bloc), and a gray, a little blue, darker than the countries around: after the others, so
// that a map of eight or fewer keeps its colours
#let palette = ("#e69f00", "#0072b2", "#009e73", "#cc79a7", "#d55e00", "#f0e442", "#56b4e9", "#a6761d",
  "#6a3d9a", "#5f6368").map(rgb)

// Their names, in its order: a group's, a zone's, a route's or a flow's `colour` (the lesson's
// own: the British Empire in pink), never another colour (a name always read on it, every
// colour told apart); "grey" is "gray"
#let colour-names = ("orange", "blue", "green", "pink", "red", "yellow", "sky blue", "brown", "purple", "gray")

// A colour asked by its name (any case): its place in the palette; none when none asked;
// another refused, said (colour-lookup)
#let colour-lookup(c, what) = {
  if c == none { return none }
  let name = if type(c) == str { lower(c.trim()).replace("grey", "gray") } else { none }
  let i = if name != none { colour-names.position(n => n == name) } else { none }
  if i == none {
    return refusal(what + "'s color is one of the map's " + str(colour-names.len()) + ", " + colour-names.map(repr).join(", ") + ", not " + repr(c))
  }
  i
}

// (lenient: a colour refused left out, the atlas choosing one: (colour, left))
#let colour-or-left(c, what, lenient) = {
  let found = colour-lookup(c, what)
  if not refused(found) { return (found, ()) }
  if not lenient { panic(found.refused) }
  (none, (left-out("color", if type(c) == str { c } else { repr(c) }, found.refused),))
}

// The colours of marks drawn together (groups and zones; routes and kinds of flows), each
// `(asked, what, order)`: those asked theirs (one each: asked twice refused, said), then each
// other the first left in its order
#let colours-for(marks) = {
  let taken = (:)
  for (asked, what, _) in marks.filter(m => m.at(0) != none) {
    let k = str(asked)
    if k in taken {
      panic(taken.at(k) + " and " + what + " are both " + repr(colour-names.at(asked)) + ": one color each, another for one of them")
    }
    taken.insert(k, what)
  }
  let out = ()
  for (asked, what, order) in marks {
    if asked == none {
      asked = order.find(j => str(j) not in taken)
      taken.insert(str(asked), what)
    }
    out.push(asked)
  }
  out
}

// Shades' colours: `t` (0 to 1) along a ramp of colours, mixed in oklab between its two nearest
// stops. One ramp from light to dark, its hue turning from yellow to red to brown as it darkens
// (nine classes told apart by both hue and lightness, not lightness alone); diverging, the same
// pale at the centre, red under it and blue over it (ColorBrewer's RdBu), each darker further
// from it
#let ramp-at(stops, t) = {
  let at = calc.min(1, calc.max(0, t)) * (stops.len() - 1)
  let i = calc.min(calc.floor(at), stops.len() - 2)
  rgb(color.mix((stops.at(i), (1 - (at - i)) * 100%), (stops.at(i + 1), (at - i) * 100%), space: oklab))
}
#let shade-ramp = (rgb("#fff3c4"), rgb("#f9b552"), rgb("#e0582a"), rgb("#a51f22"), rgb("#4a0d12"))
#let shade-under = (rgb("#f7f7f7"), rgb("#fddbc7"), rgb("#f4a582"), rgb("#d6604d"), rgb("#b2182b"), rgb("#67001f"))
#let shade-over = (rgb("#f7f7f7"), rgb("#d1e5f0"), rgb("#92c5de"), rgb("#4393c3"), rgb("#2166ac"), rgb("#053061"))

// The map's options checked, each refused with its form, in the order a map reads them (the
// year and the pole first: what reads the others compares them), by name, map's: (print:
// "colour" or "bw", projection: as asked, "equirectangular" when a zoom is asked by its places)
#let read-options(year: none, pole: none, north: false, locator: false, scale: false, parallels: false,
  print: "color", detail: 1pt, lenient: false, grid: false, projection: auto, insets: true, zoom: auto, routes: (),
  flows: (), circles: none, elevation: false, groups: (), shades: none, width: 8cm, height: 7cm) = {
  if year != none and type(year) != int {
    panic("year is a whole number, year: 1914, not " + repr(year))
  }
  if pole not in (none, "north", "south") { panic("pole is \"north\" or \"south\" (a map centered on it), not " + repr(pole)) }
  if type(north) != bool { panic("north is true (a north arrow under the map) or false, not " + repr(north)) }
  if north and pole != none {
    panic("a map centered on a pole has no one north (it lies toward the pole, or away from it): north: false")
  }
  if type(locator) != bool { panic("locator is true (a small map of where the map lies, in a corner) or false, not " + repr(locator)) }
  if type(scale) != bool { panic("scale is true (a scale bar in kilometres under the map) or false, not " + repr(scale)) }
  if type(parallels) != bool { panic("parallels is true (the equator, the tropics and the polar circles the map crosses) or false, not " + repr(parallels)) }
  let print = if print == "color" { "colour" } else { print }
  // (the least distance between two points of an outline on the page: finer, heavier)
  if type(detail) != length or detail.em != 0 or detail.abs <= 0pt {
    panic("detail is a length on the page, the least between two points of an outline: 1pt by default, 2pt lighter (coasts a little smoother), not " + repr(detail))
  }
  // (the most the map takes: a length on the page, more than 0pt; one-map refuses one its grid's
  // labels or its insets' frames leave no room within)
  for (key, way, most, default) in (("width", "across", width, "8cm"), ("height", "down", height, "7cm")) {
    if type(most) != length or most.em != 0 or most.abs <= 0pt {
      panic(key + " is a length on the page, the most the map takes " + way + ", more than 0pt: " + default + " by default, not " + repr(most))
    }
  }
  if print not in ("colour", "bw") {
    panic("print is \"color\" (or \"colour\") or \"bw\" (a page printed in black and white: each group and zone a black pattern), not " + repr(print))
  }
  if type(lenient) != bool {
    panic("lenient is true (a name or a small option the atlas lacks left out, the rest drawn, each said in the map's metadata <notosaurus-atlas-left-out>) or false (refused, said), not " + repr(lenient))
  }
  // (a grid: its step in degrees, or true, chosen for the map)
  if type(grid) != bool and (type(grid) not in (int, float) or grid <= 0 or grid > 90) {
    panic("grid is true (meridians and parallels at a step chosen for the map, each labelled in degrees on its edges), a step in degrees, more than 0 and 90 at most (grid: 10), or false, not " + repr(grid))
  }
  // (the projection: auto, the map's choice, an Albers conic on a large frame of the middle
  // latitudes, Lambert's azimuthal equal-area on another continent, Equal Earth on the world;
  // "equirectangular", as every map was before; "albers", "lambert" or "equal-earth" asked on
  // any frame)
  if projection not in (auto, "equirectangular", "albers", "equal-earth", "lambert") {
    panic("projection is auto (the map's choice: an Albers conic on a large frame of the middle latitudes, Lambert's azimuthal equal-area on another continent, Equal Earth on the world, else equirectangular), \"equirectangular\", \"albers\", \"lambert\" or \"equal-earth\", not " + repr(projection))
  }
  if projection in ("albers", "equal-earth", "lambert") and pole != none { panic("a map centered on a pole is azimuthal: projection: auto") }
  // (a zoom asked: an equirectangular map, its insets' rectangles drawn on it)
  let projection = if projection == auto and type(zoom) in (str, array) { "equirectangular" } else { projection }
  if type(insets) != bool { panic("insets is true (far lands each in an inset under the map) or false (where they lie), not " + repr(insets)) }
  // (a zoom: auto, the map's choice; false, none; a place's name or several, one asked)
  if zoom != auto and zoom != false and type(zoom) != str and not (type(zoom) == array and zoom.len() > 0 and zoom.all(z => type(z) == str)) {
    panic("zoom is auto (marks too close to be told apart enlarged in an inset under the map), false (none) or the places of one, by their names: zoom: (\"Paris\", \"La Défense\"); not " + repr(zoom))
  }
  if type(zoom) in (str, array) and (routes.len() + flows.len() > 0 or circles != none or pole != none) {
    panic("a zoom inset enlarges a map's cities, points and peaks: none on a map with routes, flows or circles, nor centered on a pole (zoom: auto or false)")
  }
  // (a zoom asked on a projection asked: refused, said, as with a pole, never left out unsaid)
  if type(zoom) in (str, array) and projection in ("albers", "equal-earth", "lambert") {
    panic("a zoom asked by its places is drawn on an equirectangular map: projection: auto or \"equirectangular\", or zoom: auto")
  }
  // (the elevation: the land in tints of its altitude; what colours the land by its own meaning,
  // groups and shades, refused beside it, said: a tint read as one or the other)
  if type(elevation) != bool {
    panic("elevation is true (the land in tints of its altitude, a legend of them under the map) or false, not " + repr(elevation))
  }
  if elevation and groups.len() > 0 {
    panic("elevation colours the land by its altitude, groups by group: a tint would read as either; one or the other (a zone's dashed line, or a region's outline, beside the elevation)")
  }
  if elevation and shades != none {
    panic("elevation colours the land by its altitude, shades by their values: a tint would read as either; one or the other (circles, proportional, beside the elevation)")
  }
  (print, projection)
}

// Names asked (countries, regions, cities, rivers…): a list, one given alone (its name, or its
// dictionary: countries: (name: "France", label: 1)) without its comma; else refused, said
// (`kind`, the names')
#let named-items(x, kind) = if type(x) in (str, dictionary) { (x,) } else if type(x) == array { x } else {
  panic(kind + " is a name, a list of them, or (name: \"…\", label: false), not " + repr(x))
}

// A list asked (groups, routes, flows, zones, lines, points), or one item of it given without
// its comma; else refused with `form`, the item's
#let items(x, form) = if type(x) == dictionary { (x,) } else if type(x) == array { x } else {
  panic(form + "; or a list of them, not " + repr(x))
}

// An item of a list asked: a dictionary holding every key of `required` and one of `any-of` at
// least, else refused with its `form`; its keys none but `allowed`, a lenient map leaving out the
// others, said with what it `holds` (known-keys): (item, left)
#let item-read(item, allowed, lenient, form: none, holds: none, required: (), any-of: ()) = {
  if type(item) != dictionary or required.any(k => k not in item) or (any-of.len() > 0 and any-of.all(k => k not in item)) {
    panic(form)
  }
  known-keys(item, allowed, holds, lenient)
}

// An item's names under `key` (countries, regions, places): a list, one given alone without its
// comma, none when not asked; else refused with `form`, the item's
#let listed-in(item, key, form) = {
  let v = item.at(key, default: ())
  if type(v) == str { (v,) } else if type(v) == array { v } else { panic(form + "; " + key + " not " + repr(v)) }
}

// The forms of the items of a list asked, said when one is refused (the map reads each list
// first, the largest cities the groups' and zones' countries)
#let group-form = "a group is (legend: \"…\", countries: (…), regions: (…), color: \"…\"): what the legend says of it, what it holds, its color if the lesson says one"
#let route-form = "a route is (legend: \"…\", places: (…), by: \"sea\" or \"land\", color: \"…\"): what the legend says of it, the places it passes in their order, its color if the lesson says one"
#let flow-form = "a flow is (from: …, to: …, legend: \"…\", value: …, label: \"…\", color: \"…\"): where it leaves and where it goes, a place or several, what the legend says of its kind (one color each), its size, what is written on it, its kind's color if the lesson says one"
#let line-form = "a line is (name: \"…\", through: ((latitude, longitude), …), style: \"wall\"): its name, its points in their order, its style; or its shape, json(\"….geojson\"), in place of through"
#let point-form = "a point is (at: \"Rouen\" or (latitude, longitude), name: \"…\", icon: \"harbor\", legend: \"…\"): where (a place of the atlas, or coordinates and the name written), its icon, what the legend says of it; or (shape: json(\"….geojson\"), key: \"name\", icon: …, legend: …): a point each of its Points, named by its features' property"
#let zone-form = "a zone is (legend: \"…\", regions: (…), countries: (…), places: (…), around: (…), shape: json(\"….geojson\"), color: \"…\"): what the legend says of it, what it covers, its color if the lesson says one; or (shape: json(\"….geojson\"), key: \"name\"): a zone each value of its features' property"

// Groups as asked, checked: (name: its legend, countries: their codes, names: as written,
// regions: their names, colour: its place in the palette when asked); a past
// year's `empire`: a state and every land it ruled then (its colonies, protectorates); with
// what a lenient map left out of them, (groups, left)
#let read-groups(groups, states: none, year: none, history: none, lenient: false) = {
  let groups = items(groups, group-form)
  if groups.len() > palette.len() {
    panic("at most " + str(palette.len()) + " groups on a map, one color each: join some")
  }
  let seen = (:)
  let out = ()
  let left = ()  // (what a lenient map leaves out)
  for g in groups {
    let (g, l) = item-read(g, ("legend", "countries", "regions", "empire", "colour"), lenient, required: ("legend",),
      form: group-form, holds: "a group holds a legend, countries, regions and a color")
    left += l
    let before = left.len()
    let g = g + (name: g.legend)
    let listed(key) = listed-in(g, key, group-form)
    // (a part of the world: its countries, today's; each once)
    let wanted = ()
    for n in listed("countries") {
      let part = if year == none and country-code(n, states: states) == none { area-codes(n) } else { none }
      if part != none { wanted += part.map(c => (name-in(atlas().countries.at(c), "en"), c)); continue }
      let code = country-lookup(n, states: states, year: year, history: history)
      left += left-if-refused(code, "country", n, lenient)
      if not refused(code) { wanted.push((n, code)) }
    }
    let wanted = wanted.enumerate().filter(((i, (_, c))) => wanted.slice(0, i).all(((_, d)) => d != c)).map(((_, w)) => w)
    let codes = wanted.map(((_, c)) => c)
    let names = wanted.map(((n, _)) => n)
    let ruled = ()  // (an empire's lands: never circled, too many small ones on a world map)
    if "empire" in g {
      if year == none { panic("an empire is a past year's (year: 1914): today's countries rule no colonies in the atlas") }
      let ruler = country-lookup(g.empire, states: states, year: year, history: history)
      left += left-if-refused(ruler, "country", g.empire, lenient)
      let ruler = if refused(ruler) { none } else { ruler }
      let lands = states().pairs().filter(((_, c)) => ruler != none and c.at("o", default: none) == ruler).map(((code, _)) => code)
      for code in (ruler, ..lands).filter(c => c != none and c not in codes) {
        codes.push(code)
        names.push(states().at(code).n.first(default: code))  // (a land of no name: its code)
        if code != ruler { ruled.push(code) }
      }
    }
    if codes.len() + listed("regions").len() == 0 {
      // (lenient: a group whose every place was left out, left out with them, said as a route
      // or a flow is)
      if lenient and left.len() > before {
        left.push(left-out("group", g.name, "the group \"" + g.name + "\" holds no country nor region the atlas has"))
        continue
      }
      panic("the group \"" + g.name + "\" holds no country nor region")
    }
    for (code, name) in codes.zip(names) {
      if code in seen {
        panic("\"" + name + "\" is in two groups (\"" + seen.at(code) + "\" and \"" + g.name + "\"): one group each")
      }
      seen.insert(code, g.name)
    }
    let (colour, l) = colour-or-left(g.at("colour", default: none), "the group \"" + g.name + "\"", lenient)
    left += l
    out.push((name: g.name, countries: codes, names: names, regions: listed("regions"), ruled: ruled, colour: colour))
  }
  (out, left)
}

// Routes as asked, checked, their ways found: (name: its legend, by, stops: the places, way: its
// points), and what a lenient map left out of them (its places the atlas lacks, a route left
// fewer than two: (routes, left))
#let read-routes(routes, shown, ways, waters, reliefs, states: none, history: none, lenient: false) = {
  let routes = items(routes, route-form)
  let names = routes.filter(r => type(r) == dictionary).map(r => listed-in(r, "places", route-form))
  if not lenient { all-said(names.join(default: ()), shown, ways, waters, reliefs, states: states, history: history) }
  // (a route's way: by land, from place to place; by sea, over the sea)
  let way-of(r, colour, by, stops) = {
    // A city whose name others share: the one nearest the places before and after it on the
    // route (Tripoli after Beirut, Lebanon's; after Tunis, Libya's); by sea, among those by the
    // sea when one is (San Francisco after the Panama Canal, the port, not Argentina's town)
    stops = stops.enumerate().map(((i, p)) => {
      if p.kind != "city" or p.others.len() == 0 { return p }
      let near = stops.enumerate().filter(((j, _)) => j == i - 1 or j == i + 1).map(((_, q)) => q.xy)
      let best = (p.index,) + p.others
      let by-sea = best.filter(j => ways().cities.at(j) != none)
      let best = if by == "sea" and by-sea.len() > 0 { by-sea } else { best }
      let best = best.sorted(key: j => near.map(q => far((atlas().cities.at(j).x, atlas().cities.at(j).y), q)).sum()).first()
      if best == p.index { p } else { city-place(best, p.name, ways, ()) }
    })
    if by == "land" { return (name: r.name, by: by, stops: stops, way: unwrapped(stops.map(p => p.xy)), at: stops.map(p => p.xy), colour: colour) }
    // By sea: each place's way in and out (a port and the nodes it sees, or the nodes off a
    // coast, in a sea), the shortest way from one to the next
    let icy = stops.any(p => calc.abs(p.xy.at(1)) > polar)
    for p in stops {
      if p.kind == "water" and p.nodes.len() == 0 {
        panic("no way by sea to \"" + p.name + "\": a sea apart from the oceans (a lake, an inland sea)")
      }
      if p.kind != "canal" and p.port == none and p.nodes.len() == 0 {
        panic("\"" + p.name + "\" is not by the sea: a sea route passes ports, capes, canals, seas and straits, countries or islands by the sea")
      }
    }
    let node-xy(u) = (ways().p.at(u).at(0), ways().p.at(u).at(1))
    let port-ways(port) = {
      let at = (port.at(0), port.at(1))
      port.slice(2).map(u => (u, far(at, node-xy(u))))
    }
    // A port at a canal's mouth (Suez, Colón): the canal open from it, its other mouth a way
    // in and out too
    let mouth(p) = if p.kind != "city" { none } else {
      let found = ways().canals.find(c => c.xy.contains(p.xy))
      if found == none { none } else {
        let j = found.xy.position(e => e == p.xy)
        (other: found.ends.at(1 - j), xy: (found.xy.at(j), found.xy.at(1 - j)))
      }
    }
    let way = ()
    let at = ()  // where the way meets each place
    let from = none  // the nodes the next leg leaves from, with their cost
    let beyond = none  // the canal the last place opens: its other mouth, the leg's own nodes
    for (i, p) in stops.enumerate() {
      let ends = if p.kind == "canal" { p.ends } else if p.port != none { (p.port,) } else { none }
      let m = mouth(p)
      if i > 0 {
        let targets = (:)
        if ends != none {
          for port in ends {
            for (u, c) in port-ways(port) { targets.insert(str(u), c) }
          }
        } else {
          for u in p.nodes { targets.insert(str(u), 0) }
        }
        if m != none {
          for (u, c) in port-ways(m.other) {
            if str(u) not in targets { targets.insert(str(u), c) }
          }
        }
        let goal = if m == none and ends != none and ends.len() == 1 { (ends.first().at(0), ends.first().at(1)) } else { none }
        let nodes = sea-way(ways, from, targets, goal, icy)
        if nodes == none {
          panic("no way by sea from \"" + stops.at(i - 1).name + "\" to \"" + p.name + "\": they are on seas the sea doesn't join")
        }
        // Left by the canal the place before opens: through it first
        if beyond != none and beyond.other.slice(2).contains(nodes.first()) and not beyond.own.contains(nodes.first()) {
          way += (beyond.xy.at(0), beyond.xy.at(1), (beyond.other.at(0), beyond.other.at(1)))
        }
        beyond = none
        way += nodes.map(node-xy)
        if ends == none {
          at.push(node-xy(nodes.last()))
          from = ((nodes.last(), 0),)
          continue
        }
        // Come to the canal's other mouth: through it to the place
        if m != none and m.other.slice(2).contains(nodes.last()) and not ends.first().slice(2).contains(nodes.last()) {
          way.push((m.other.at(0), m.other.at(1)))
          way += (m.xy.at(1), m.xy.at(0))
        }
        if p.kind == "canal" {
          // The end it came to (the nearest), then through the canal to the other
          let reached = ends.enumerate().find(((_, port)) => port.slice(2).contains(nodes.last())).at(0)
          let (into, out) = (ends.at(reached), ends.at(1 - reached))
          way.push((into.at(0), into.at(1)))
          way += (p.ends-xy.at(reached), p.ends-xy.at(1 - reached)).map(((x, y)) => (x, y))
          way.push((out.at(0), out.at(1)))
          at.push(p.xy)
          from = port-ways(out)
          continue
        }
      }
      // A port: in from the sea to the place, out again
      if ends != none {
        let port = ends.first()
        if i > 0 { way.push((port.at(0), port.at(1))) }
        if p.kind == "city" { way.push(p.xy) }
        at.push(if p.kind in ("city", "cape") { p.xy } else { (port.at(0), port.at(1)) })
        if i < stops.len() - 1 {
          way.push((port.at(0), port.at(1)))
          from = port-ways(port)
          if m != none {
            from += port-ways(m.other)
            beyond = (other: m.other, own: port.slice(2), xy: m.xy)
          }
        }
      } else {
        // a first place that is a coast or a sea: the leg leaves from the nearest of its nodes
        from = p.nodes.map(u => (u, 0))
        at.push(none)
      }
    }
    // A first place met where its leg left it (a country's coast, a sea)
    if at.first() == none { at.at(0) = way.first() }
    (name: r.name, by: by, stops: stops, way: unwrapped(way), at: at, colour: colour)
  }
  let left = ()
  let trips = ()
  for r in routes {
    let (r, l) = item-read(r, ("legend", "places", "by", "colour"), lenient, required: ("legend", "places"),
      form: route-form, holds: "a route holds a legend, places, by and a color")
    left += l
    let r = r + (name: r.legend)
    let (colour, l) = colour-or-left(r.at("colour", default: none), "the route \"" + r.legend + "\"", lenient)
    left += l
    let by = r.at("by", default: "sea")
    if by not in ("sea", "land") { panic("a route goes by \"sea\" or by \"land\", not \"" + str(by) + "\"") }
    let names = listed-in(r, "places", route-form)
    if names.len() < 2 {
      panic("the route \"" + r.name + "\" passes fewer than two places: its start and its end at least, in their order")
    }
    let (kept, l) = sifted(names, n => place-lookup(n, shown, ways, waters, reliefs, states: states, history: history), "place", lenient)
    left += l
    // (lenient: a route left fewer than two places, left out)
    if kept.len() < 2 {
      left.push(left-out("route", r.name, "the route \"" + r.name + "\" passes fewer than two places the atlas has"))
      continue
    }
    trips.push(way-of(r, colour, by, kept.map(((_, p)) => p)))
  }
  (trips, left)
}

// A flow's end as asked: a place, several, or several and the region they make, (places: (…),
// name: "…"): (names, name)
#let flow-end(end) = {
  let form = "a flow's end is a place, several, or (places: (…), name: \"…\"): the region they make, written on the map"
  if type(end) == str { return ((end,), none) }
  if type(end) == dictionary {
    for key in end.keys() {
      if key not in ("places", "name") { panic(form + "; not \"" + key + "\"") }
    }
    return (listed-in(end, "places", form), end.at("name", default: none))
  }
  if type(end) != array { panic(form + "; not " + repr(end)) }
  (end, none)
}

// Flows as asked, checked: (from, to: each its places, its middle `xy`, the point the arrow
// leaves or reaches `at`, its name when several places make it; kind: its legend, value, label),
// and what a lenient map left out of them (its places the atlas lacks, a flow left without an
// end: (flows, left))
#let read-flows(flows, shown, ways, waters, reliefs, states: none, history: none, lenient: false) = {
  let flows = items(flows, flow-form)
  let ends = flows.filter(f => type(f) == dictionary).map(f => (f.at("from", default: ()), f.at("to", default: ())))
  if not lenient {
    all-said(ends.join(default: ()).map(e => flow-end(e).at(0)).join(default: ()), shown, ways, waters, reliefs, states: states, history: history)
  }
  let left = ()
  let arrows = ()
  for f in flows {
    let (f, l) = item-read(f, ("from", "to", "legend", "value", "label", "colour"), lenient, required: ("from", "to"),
      form: flow-form, holds: "a flow holds from, to, legend, value, label and a color")
    left += l
    let value = f.at("value", default: none)
    if value != none and type(value) not in (int, float) {
      panic("a flow's value is a number (its size, the arrow's width), not \"" + repr(value) + "\"")
    }
    let side(end) = {
      let (names, name) = flow-end(f.at(end))
      if names.len() == 0 { panic("a flow leaves from a place and goes to a place: none given") }
      // A part of the world the atlas has no place for (East Asia, Latin America): its
      // countries, the region they make named as it was
      let part = if states == none and names.len() == 1 and type(names.first()) == str and area-codes(names.first()) != none and place-found(names.first(), shown, ways, waters, reliefs, history: history) == none { area-codes(names.first()) } else { none }
      if part != none {
        if name == none { name = names.first() }
        names = part.map(c => name-in(atlas().countries.at(c), "en"))
      }
      if names.len() > 1 and name == none {
        panic("a flow's " + end + " is several places (" + names.map(repr).join(", ") + "): name the region they make, " + end + ": (places: (…), name: \"…\"), written on the map")
      }
      // Several places making a region: a name that is a country's too is the country (Kuwait,
      // Singapore), not its city
      let (kept, l) = sifted(names, n => {
        let code = if names.len() > 1 { country-code(n, states: states) } else { none }
        if code != none { country-place(code, n, ways, states: states) } else { place-lookup(n, shown, ways, waters, reliefs, states: states, history: history) }
      }, "place", lenient)
      let places = kept.map(((_, p)) => p)
      // (lenient: an end whose every place was left out, its flow with it)
      if places.len() == 0 { return (none, l) }
      // Several: their middle, each on the side of the first
      let points = unwrapped(places.map(p => p.xy))
      let xy = (points.map(p => p.at(0)).sum() / points.len(), points.map(p => p.at(1)).sum() / points.len())
      ((places: places, xy: xy, name: if places.len() > 1 { name } else { none }), l)
    }
    let ((from, l-from), (to, l-to)) = (side("from"), side("to"))
    left += l-from + l-to
    if from == none or to == none {
      left.push(left-out("flow", f.at("legend", default: none), "a flow leaves from a place and goes to a place the atlas has"))
      continue
    }
    // A region's arrow leaves from (reaches) its place nearest the other end: Mexico's for
    // Latin America toward the United States, the arrow from the region's edge; a continent's
    // or a sea's, its spot nearest (Europe toward West Africa: its south-west, not the middle
    // of Russia its name is written on)
    let nearest(s, other) = s.places.map(p => p.at("spots", default: (p.xy,))).join().sorted(key: q => far(q, other)).first()
    let from-at = nearest(from, to.xy)
    let to-at = nearest(to, from-at)
    let from-at = nearest(from, to-at)
    let (colour, l) = colour-or-left(f.at("colour", default: none), "a flow of \"" + f.at("legend", default: "no legend") + "\"", lenient)
    left += l
    arrows.push((from: from + (at: from-at), to: to + (at: to-at),
     kind: f.at("legend", default: none), value: value, label: f.at("label", default: none), colour: colour))
  }
  (arrows, left)
}

// Lines by their points (a wall, a road, a railway, a front, a border of one's own): their style
#let line-styles = (
  wall: (paint: rgb("#5b3a1e"), thickness: 2.2pt, cap: "round", join: "round"),
  road: (paint: rgb("#c2410c"), thickness: 1.5pt, cap: "round", join: "round"),
  rail: (paint: luma(25), thickness: 1.2pt, dash: (4pt, 1.5pt), join: "round"),
  front: (paint: rgb("#b91c1c"), thickness: 1.8pt, dash: (5pt, 2pt), join: "round"),
  border: (paint: luma(40), thickness: 1pt, dash: "dash-dotted", join: "round"),
  line: (paint: rgb("#1d4ed8"), thickness: 1.4pt, join: "round"),
)

// GeoJSON's geometries
#let geojson-kinds = ("Point", "MultiPoint", "LineString", "MultiLineString", "Polygon", "MultiPolygon")

// A shape of one's own (a range, a site, a zone of the lesson), as GeoJSON gives it (the
// document reads its file: json("range.geojson")): a FeatureCollection, a Feature or a
// geometry, its parts of the kinds `kinds` asked ("Polygon"…): (kind, coordinates) each
#let geojson-parts(g, what, kinds) = {
  let form = (what + ": a shape is GeoJSON, json(\"….geojson\"): a FeatureCollection, a Feature or a geometry ("
    + kinds.join(", ") + "), longitudes then latitudes in degrees")
  if type(g) != dictionary or "type" not in g { panic(form + "; not " + repr(g).slice(0, calc.min(80, repr(g).len()))) }
  if g.type == "FeatureCollection" {
    g.at("features", default: ()).map(f => geojson-parts(f, what, kinds)).join(default: ())
  } else if g.type == "Feature" {
    let geometry = g.at("geometry", default: none)
    if geometry == none { () } else { geojson-parts(geometry, what, kinds) }
  } else if g.type == "GeometryCollection" {
    g.at("geometries", default: ()).map(x => geojson-parts(x, what, kinds)).join(default: ())
  } else if g.type in kinds {
    ((g.type, g.coordinates),)
  } else if g.type in geojson-kinds {
    // (a geometry of another kind, as an OpenStreetMap or a QGIS export mixes them: left out,
    // geojson-none saying so when none of those asked is left)
    ()
  } else {
    panic(form + "; not a " + repr(g.type))
  }
}

// A shape holding none of the kinds asked, refused: what it holds instead (its parts of every
// kind, through the same walk), that it holds no geometry at all (an empty FeatureCollection, its
// features' geometries null), or, holding lines or polygons, that none is long enough (a
// LineString of one point, a ring of fewer than three)
#let geojson-none(g, what, kinds) = {
  if geojson-parts(g, what, kinds).len() > 0 {
    if "LineString" in kinds {
      panic(what + ": its shape's lines are empty or go through one point each: a line goes through two at least")
    }
    if "Polygon" in kinds {
      panic(what + ": its shape's polygons are empty or their outer rings go round fewer than three points: a ring goes round three at least")
    }
  }
  let held = geojson-parts(g, what, geojson-kinds).map(((kind, _)) => kind).dedup()
  panic(what + ": its shape holds no " + kinds.join(" nor ") + if held.len() == 0 { ", no geometry at all" } else {
    "; it holds " + held.map(repr).join(", ") + " only"
  })
}

// What a GeoJSON says of its coordinates' reference system (`crs`, GeoJSON's of 2008, as QGIS
// writes it): longitudes and latitudes (CRS84, EPSG:4326) taken, any other refused, said
#let projected-form = "a GeoJSON's positions are longitudes and latitudes in degrees (WGS 84, EPSG:4326), not a projection's meters (Lambert-93, Web Mercator): export it in WGS 84 (QGIS: Export, CRS EPSG:4326; ogr2ogr -t_srs EPSG:4326)"
#let geojson-crs(g, what) = {
  let crs = if type(g) == dictionary { g.at("crs", default: none) } else { none }
  if type(crs) != dictionary { return }
  let name = crs.at("properties", default: (:))
  let name = if type(name) == dictionary { name.at("name", default: none) } else { none }
  if type(name) == str and not (name.ends-with("CRS84") or name.ends-with(":4326") or name.ends-with("::4326")) {
    panic(what + ": its crs is " + repr(name) + "; " + projected-form)
  }
}

// A shape's features, each its properties (a dictionary, empty when it has none) and its
// parts of the kinds asked: (properties, parts) each; a geometry alone one feature
#let geojson-features(g, what, kinds) = {
  geojson-crs(g, what)
  if type(g) == dictionary and g.at("type", default: none) == "FeatureCollection" {
    g.at("features", default: ()).map(f => geojson-features(f, what, kinds)).join(default: ())
  } else {
    let properties = if type(g) == dictionary and g.at("type", default: none) == "Feature" { g.at("properties", default: none) }
    ((properties: if type(properties) == dictionary { properties } else { (:) }, parts: geojson-parts(g, what, kinds)),)
  }
}

// A GeoJSON position (longitude, latitude) as the atlas keeps points; a projection's meters
// (hundreds of thousands, millions) said as such
#let geojson-point(q, what) = {
  if type(q) != array or q.len() < 2 { panic(what + ": a GeoJSON position is (longitude, latitude), not " + repr(q)) }
  let (lon, lat) = (q.at(0), q.at(1))
  if type(lon) in (int, float) and type(lat) in (int, float) and (calc.abs(lon) > 360 or calc.abs(lat) > 360) {
    panic(what + ": " + repr(q) + " is no longitude and latitude; " + projected-form)
  }
  geo((lat, lon), what)
}

// Parts' geometries, each kind's Multi… flattened: a polygon each (its rings), a line each, a
// position each
#let flat-parts(parts) = parts.map(((kind, c)) => if kind.starts-with("Multi") { c } else { (c,) }).join(default: ())

// Parts' polygons: each its rings, the outer first then its holes, the atlas's points
#let polygons-of(parts, what) = flat-parts(parts).map(polygon => polygon.map(ring =>
    unwrapped(ring.map(q => geojson-point(q, what))))).filter(polygon => polygon.len() > 0 and polygon.first().len() >= 3)

// A shape's polygons
#let geojson-polygons(g, what) = { geojson-crs(g, what); polygons-of(geojson-parts(g, what, ("Polygon", "MultiPolygon")), what) }

// A shape's lines: each its points
#let geojson-lines(g, what) = { geojson-crs(g, what); flat-parts(geojson-parts(g, what, ("LineString", "MultiLineString"))).map(line =>
    unwrapped(line.map(q => geojson-point(q, what)))).filter(line => line.len() >= 2) }

// A feature's property, as the map writes it (a name, a legend): text, a number written
#let property-text(v) = if type(v) == str { v } else if type(v) in (int, float) { str(v) } else { none }

// A feature without `key`, said: its place in its file and the properties it has
#let no-key(what, i, f, key, to: "") = (what + ": its feature " + str(i + 1) + " has no property " + repr(key)
  + " (text or a number)" + to + ", " + if f.properties.len() == 0 { "none at all" } else { "only " + f.properties.keys().map(repr).join(", ") })

// A shape's features by `key`, one of their properties: (value written, its features'
// properties, their parts) each, in the order they first come; with what a lenient map left out,
// (found, left). A feature with no geometry of the kinds asked (null, as GeoJSON allows, or
// another kind) draws nothing: never asked its key; one with geometry but without it said
// (lenient: left out, a "feature")
#let geojson-by(g, what, kinds, key, lenient: false) = {
  // (each value's place among them by a dictionary: a file of thousands of features read once)
  let (found, at, left) = ((), (:), ())
  for (i, f) in geojson-features(g, what, kinds).enumerate() {
    if f.parts.len() == 0 { continue }
    let v = property-text(f.properties.at(key, default: none))
    if v == none {
      let said = no-key(what, i, f, key)
      if not lenient { panic(said) }
      left.push(left-out("feature", str(i + 1), said))
      continue
    }
    if v in at { found.at(at.at(v)).parts += f.parts } else {
      at.insert(v, found.len())
      found.push((value: v, properties: f.properties, parts: f.parts))
    }
  }
  (found, left)
}

// The countries shown (a part of the world: its countries), the regions asked that are countries
// of the atlas, the groups: (countries-kept: the names found, shown-by: each one's codes, shown,
// as-country, regions: the others, sets: the groups, grouped: their countries, left-out: what a
// lenient map left out of them)
#let read-shown(m, countries, regions, groups) = {
  let (past, year, shades, hatch, lenient, ..) = m
  let (states, history) = (m.states, (m.borders)())
  // (a part of the world: its countries, today's)
  let (kept, shown-by, left) = ((), (), ())
  for n in countries {
    let part = if not past and country-code(n) == none { area-codes(n) } else { none }
    let found = if part == none { country-lookup(n, states: states, year: if past { year }, history: history) }
    left += left-if-refused(found, "country", n, lenient)
    if refused(found) { continue }
    kept.push(n)
    shown-by.push(if part == none { (found,) } else { part })
  }
  let shown = shown-by.join(default: ()).dedup()
  // A region that is no region of the countries shown but a country of the atlas, shown as
  // one (Greenland among Denmark's regions: its own country in the atlas)
  let as-country = if past { () } else {
    regions.filter(n => type(n) == str and region-of(n, shown) == none and country-code(n) != none)
  }
  shown += as-country.map(n => country-code(n)).filter(c => c not in shown)
  let regions = regions.filter(n => n not in as-country)
  let (sets, l) = read-groups(groups, states: states, year: if past { year }, history: history, lenient: lenient)
  left += l
  // Shades (a choropleth: values by country or region, read-shades checked them, their classes'
  // bounds): each class drawn as a group of its own, after the groups, in its shade (light to
  // dark; greys in black and white), never one of the groups' colours
  let groups-n = sets.len()
  let shade-written(v) = {
    let t = if type(v) == float and v == calc.round(v) { str(int(v)) } else { str(v) }
    if text.lang in comma-languages { t.replace(".", ",") } else { t }
  }
  if shades != none {
    // (its shape's features a lenient map left out: lacking their name or their value)
    if lenient { left += shades.at("skipped", default: ()) }
    let b = shades.breaks
    let k = b.len() + 1
    let members = range(k).map(_ => (countries: (), names: (), regions: (), shapes: ()))
    let held = sets.map(g => g.countries).join(default: ())
    for (name, v) in shades.values {
      let j = b.filter(x => v >= x).len()
      // (a feature of a shape of one's own: its polygons; a name no feature has said, or left out)
      if shades.shapes != none {
        if name not in shades.shapes {
          let theirs = shades.shapes.keys()
          let listed = if theirs.len() == 0 { "it has none" } else {
            "theirs are " + theirs.slice(0, calc.min(8, theirs.len())).map(repr).join(", ") + if theirs.len() > 8 { "…" }
          }
          left += left-if-refused(refusal("the shades' shape: no feature's " + repr(shades.key) + " is " + repr(name) + "; " + listed), "feature", name, lenient)
          continue
        }
        members.at(j).shapes += polygons-of(shades.shapes.at(name), "the shades' feature " + repr(name))
        continue
      }
      let code = country-code(name, states: states)
      if code == none and past {
        code = country-lookup(name, states: states, year: year, history: history)
        left += left-if-refused(code, "country", name, lenient)
        if refused(code) { continue }
      }
      if code != none {
        if code in held { panic("\"" + name + "\" is in a group and has a shade: one or the other") }
        members.at(j).countries.push(code)
        members.at(j).names.push(name)
      } else if region-of(name, shown) != none {
        members.at(j).regions.push(name)
      } else {
        // (neither: the country's refusal, saying what it has nearest; a region, its country shown)
        left += left-if-refused(country-lookup(name, states: states, year: if past { year }, history: history), "country", name, lenient)
      }
    }
    let label(j) = if k == 1 { shade-written(shades.values.values().first()) } else if j == 0 { "< " + shade-written(b.first()) } else if j == k - 1 {
      "≥ " + shade-written(b.last())
    } else { shade-written(b.at(j - 1)) + " – " + shade-written(b.at(j)) }
    // (a grey for a page in black and white, light to dark as `t`, 0 to 1)
    let grey(t) = luma(int(235 - 170 * t))
    let c = shades.centre
    let shade-of(j) = if c == none {
      let t = j / calc.max(1, k - 1)
      if hatch { grey(t) } else { ramp-at(shade-ramp, t) }
    } else {
      // Diverging: a class wholly under the centre, wholly over it, or holding it (the pale
      // between); each side as many steps as the longer has, so that one step is as dark on both
      let under = range(k).filter(i => i < k - 1 and b.at(i) <= c).len()
      let over = range(k).filter(i => i > 0 and b.at(i - 1) >= c).len()
      let steps = calc.max(1, under, over)
      // (in black and white, the step nearest the centre the lightest grey, the furthest the darkest)
      let grey-step(d) = grey((d - 1) / calc.max(1, steps - 1))
      if j < under {
        let d = under - j
        if hatch { grey-step(d) } else { ramp-at(shade-under, d / steps) }
      } else if j >= k - over {
        let d = j - (k - over) + 1
        let t = (d - 1) / calc.max(1, steps - 1)
        // (over the centre, in black and white: the same greys, lined, told from those under it)
        if hatch {
          let s = 4pt
          tiling(size: (s, s), {
            place(rect(width: s, height: s, fill: grey-step(d)))
            place(line(start: (0pt, s), end: (s, 0pt), stroke: 0.5pt + if t > 0.5 { white } else { black }))
          })
        } else { ramp-at(shade-over, d / steps) }
      } else if hatch { white } else { shade-under.first() }
    }
    sets += members.enumerate().map(((j, m)) => (name: label(j), countries: m.countries, names: m.names,
      regions: m.regions, shapes: m.shapes, ruled: (), colour: none, shade: shade-of(j)))
  }
  let grouped = sets.map(g => g.countries).join(default: ())
  (countries-kept: kept, shown-by: shown-by, shown: shown, as-country: as-country, regions: regions, sets: sets, grouped: grouped,
    groups-n: groups-n, left-out: m.left-out + left)
}

// Proportional circles: (values: a city's name and its value each, unit: as the legend writes it)
#let read-circles(circles) = {
  let circle-form = "circles is (values: (\"Tokyo\": 37.4, \"Delhi\": 32.9), unit: \"million people\"): each city's value, or population(\"Tokyo\", \"Delhi\"), and its unit as the legend writes it"
  if circles == none { return ((:), none) }
  if type(circles) != dictionary or "values" not in circles or "unit" not in circles { panic(circle-form) }
  let _ = known-keys(circles, ("values", "unit"), "circles holds values and a unit", false)
  if type(circles.values) != dictionary { panic(circle-form + "; values not " + repr(circles.values)) }
  (circles.values, circles.unit)
}

// Shades (a choropleth): each country's or region's value, their unit as the legend writes
// it, in classes: `breaks` their bounds (the lesson's: 50, 100, 200), else `classes` (4 by
// default) of about as many places each, their bounds rounded to two figures; `centre`, a
// value the classes diverge from (an average, zero, a threshold): those under it in one
// colour, those over it in another, each darker the further it lies; with `classes`, a bound
// itself, the classes shared between its two sides by how many places each has. Nine
// classes at most, six in black and white (greys further apart than that are not told apart)
#let read-shades(shades, print, lenient) = {
  let most = if print == "bw" { 6 } else { 9 }
  let shade-form = ("shades is (values: (\"France\": 120, \"Spain\": 94), unit: \"inhabitants per km²\"): each country's or region's value, and their unit as the legend writes it; classes: 2 to "
    + str(most) + " (4 by default" + if print == "bw" { "; 6 at most in black and white: grays further apart are not told apart" } else { "" }
    + "), or breaks: (50, 100, 200), the classes' bounds; center: a value the classes diverge from (an average, 0); or a GeoJSON's features, shape: json(\"….geojson\"), their values by their name or value: \"density\", the property holding them")
  if shades == none { return none }
  if type(shades) != dictionary or "unit" not in shades or ("values" not in shades and "value" not in shades) { panic(shade-form) }
  let _ = known-keys(shades, ("values", "unit", "classes", "breaks", "centre", "shape", "key", "value"),
    "shades holds values, a unit, classes or breaks, a center, and a shape, its key and its value", false)
  let vals = shades.at("values", default: none)
  // (a shape of one's own: its features shaded, each its parts; its value by its name in
  // `values`, the property `key`'s ("name" by default), or its own, the property `value` names)
  let shapes = none
  let key = none
  // (its features a lenient map left out, read-shown listing them: a name, or a value, lacking)
  let skipped = ()
  if "shape" in shades {
    let what = "the shades' shape"
    if "value" in shades and "values" in shades { panic(what + ": values (each feature's, by its name) or value (the property holding them), not both") }
    if type(vals) == str { panic(what + ": values are each feature's, by its name, (\"Lot\": 25); the property holding them is value: " + repr(vals)) }
    key = shades.at("key", default: if "value" in shades { none } else { "name" })
    if key != none and type(key) != str { panic(what + ": key is the name of the property naming its features, not " + repr(key)) }
    // (a feature with no polygon draws nothing: left out before its name is asked)
    let features = if key == none {
      geojson-features(shades.shape, what, ("Polygon", "MultiPolygon")).enumerate().map(((i, f)) => (value: str(i + 1)) + f)
        .filter(f => f.parts.len() > 0)
    } else {
      let (found, l) = geojson-by(shades.shape, what, ("Polygon", "MultiPolygon"), key, lenient: lenient)
      skipped += l
      found
    }
    if features.len() == 0 and skipped.len() == 0 { geojson-none(shades.shape, what, ("Polygon", "MultiPolygon")) }
    if "value" in shades {
      // (a feature without that property, or none a number, left out: no value, no shade;
      // lenient, said. A number written as text, "12.5", as a file made from a table gives it, taken)
      let property = shades.value
      if type(property) != str { panic(what + ": value is the name of the property holding each feature's value, not " + repr(property)) }
      let number(v) = if type(v) in (int, float) { v } else if type(v) == str and v.trim().match(regex("^-?[0-9]+(\.[0-9]+)?$")) != none {
        float(v.trim())
      } else { none }
      let valued = features.filter(f => number(f.properties.at(property, default: none)) != none)
      skipped += features.filter(f => number(f.properties.at(property, default: none)) == none).map(f => left-out("feature", f.value,
        what + ": its feature " + repr(f.value) + " has no number as its property " + repr(property) + ", " + repr(f.properties.at(property, default: none))))
      features = valued
      if features.len() == 0 { panic(what + ": no feature has a number as its property " + repr(property)) }
      vals = features.map(f => (f.value, number(f.properties.at(property)))).to-dict()
    }
    // (each feature's parts by its name: a name in values no feature has said, or left out, as the map reads them)
    shapes = features.map(f => (f.value, f.parts)).to-dict()
  } else if "key" in shades or "value" in shades {
    panic("shades' key and value name properties of its shape's features: shape: json(\"….geojson\"), value: \"density\"")
  }
  if type(vals) != dictionary or vals.len() == 0 or vals.values().any(v => type(v) not in (int, float)) {
    panic(shade-form + "; values not " + repr(vals))
  }
  if type(shades.unit) not in (str, content) { panic(shade-form + "; unit not " + repr(shades.unit)) }
  let centre = shades.at("centre", default: none)
  if centre != none and type(centre) not in (int, float) { panic(shade-form + "; center not " + repr(centre)) }
  let breaks = shades.at("breaks", default: none)
  if breaks == none {
    let k = shades.at("classes", default: 4)
    if type(k) != int or k < 2 or k > most { panic(shade-form + "; classes not " + repr(k)) }
    // (a bound rounded to two figures: 1234 → 1200, 0.0456 → 0.046)
    let nice(x) = if x == 0 { 0 } else {
      let d = calc.floor(calc.log(calc.abs(x)))
      calc.round(x / calc.pow(10.0, d - 1)) * calc.pow(10.0, d - 1)
    }
    // (the bounds of `k` classes of about as many of `sorted` each)
    let quantiles(sorted, k) = range(1, k).map(j => nice(sorted.at(calc.min(sorted.len() - 1, calc.floor(j * sorted.len() / k)))))
    let sorted = vals.values().sorted()
    let n = sorted.len()
    let under = sorted.filter(v => centre != none and v < centre)
    breaks = if under.len() == 0 or under.len() == n {
      quantiles(sorted, k)
    } else {
      // (each side its share of the classes, one at least: its bounds among its own places)
      let k-under = calc.max(1, calc.min(k - 1, int(calc.round(k * under.len() / n))))
      let over = sorted.slice(under.len())
      (quantiles(under, k-under).filter(x => x < centre) + (centre,)
        + quantiles(over, k - k-under).filter(x => x > centre))
    }
    // (the lowest class never empty, a bound never twice)
    breaks = breaks.dedup().filter(x => x > sorted.first())
  } else {
    if "classes" in shades { panic("shades takes classes or breaks, not both") }
    if (type(breaks) != array or breaks.len() < 1 or breaks.len() > most - 1 or breaks.any(x => type(x) not in (int, float))
      or range(1, breaks.len()).any(j => breaks.at(j) <= breaks.at(j - 1))) {
      panic(shade-form + "; breaks (one to " + str(most - 1) + " numbers, rising) not " + repr(breaks))
    }
  }
  (values: vals, unit: shades.unit, breaks: breaks, centre: centre, shapes: shapes, key: key, skipped: skipped)
}

// Zones: an area that is no country nor region of the atlas (a country's emptiest part, a
// megalopolis, a basin), made of the countries or regions it covers, or spanning a few
// cities; outlined and tinted over the map, its name in the legend
#let read-zones(m, zones) = {
  let (past, year, lenient, ..) = m
  let (states, history) = (m.states, (m.borders)())
  let zones = items(zones, zone-form)
  // (a shape by `key`, one of its features' properties: a zone each value, its legend)
  // (an unknown key left out by a lenient map, said; a legend or a color refused: each zone's own)
  let (by-key, left) = ((), ())
  for z in zones {
    if type(z) != dictionary or "key" not in z { by-key.push(z); continue }
    let what = "the zones by " + repr(z.key)
    if "shape" not in z { panic(what + ": key names a property of a shape's features, zones: ((shape: json(\"….geojson\"), key: \"name\"),)") }
    if type(z.key) != str { panic(what + ": key is the name of a property, text") }
    for k in ("legend", "colour").filter(k => k in z) {
      panic(what + ": a zone each value of " + repr(z.key) + ", its legend and color their own; no " + repr(if k == "colour" { "color" } else { k }))
    }
    let (z, l) = known-keys(z, ("shape", "key"), "zones by a key hold a shape and its key", lenient)
    left += l
    let (found, l) = geojson-by(z.shape, what, ("Polygon", "MultiPolygon"), z.key, lenient: lenient)
    left += l
    if found.len() == 0 and l.len() > 0 { continue }
    if found.len() == 0 { geojson-none(z.shape, what, ("Polygon", "MultiPolygon")) }
    by-key += found.map(f => (legend: f.value, shape: (type: "own", polygons: polygons-of(f.parts, "the zone " + repr(f.value)))))
  }
  let zones = by-key
  let zone-sets = ()
  for z in zones {
    let (z, l) = item-read(z, ("legend", "countries", "regions", "places", "around", "shape", "colour"), lenient, required: ("legend",),
      form: zone-form, holds: "a zone holds a legend, countries, regions, places, around, a shape and a color")
    left += l
    let z = z + (name: z.legend)
    let listed(key) = listed-in(z, key, zone-form)
    // (around: its outline, by points of latitude and longitude, when no region nor city makes it)
    let around = z.at("around", default: ())
    if type(around) != array or (around.len() > 0 and around.len() < 3) {
      panic("the zone \"" + z.name + "\": around is its outline, three points (latitude, longitude) at least")
    }
    // (shape: its own outline, GeoJSON's polygons, holes and all)
    let shape = if "shape" not in z { () } else if type(z.shape) == dictionary and z.shape.at("type", default: none) == "own" {
      z.shape.polygons
    } else {
      let found = geojson-polygons(z.shape, "the zone \"" + z.name + "\"")
      if found.len() == 0 { geojson-none(z.shape, "the zone \"" + z.name + "\"", ("Polygon", "MultiPolygon")) }
      found
    }
    if listed("countries").len() + listed("regions").len() + listed("places").len() + around.len() + shape.len() == 0 {
      panic("the zone \"" + z.name + "\" covers nothing: the regions or countries it covers, the cities it spans, or its outline (around, or a shape of polygons)")
    }
    let (kept, l) = sifted(listed("countries"), n => country-lookup(n, states: states, year: if past { year }, history: history), "country", lenient)
    left += l
    // (lenient: a zone whose every country was left out, and nothing else making it, left out with
    // them, said as a route or a flow is)
    if l.len() > 0 and kept.len() + listed("regions").len() + listed("places").len() + around.len() + shape.len() == 0 {
      left.push(left-out("zone", z.name, "the zone \"" + z.name + "\" covers nothing the atlas has"))
      continue
    }
    let around = unwrapped(around.map(q => geo(q, "the zone \"" + z.name + "\"")))
    let (colour, l) = colour-or-left(z.at("colour", default: none), "the zone \"" + z.name + "\"", lenient)
    left += l
    zone-sets.push((name: z.name, countries: kept.map(((_, c)) => c), regions: listed("regions"), places: listed("places"),
      around: around, shape: shape, colour: colour))
  }
  (zone-sets: zone-sets, left-out: m.left-out + left)
}

// The groups' and zones' colours, one each: (area-colours: theirs in the palette, groups' then
// zones', group-colours: the groups')
#let area-colours(m) = {
  let (sets, zone-sets, past, groups-n, ..) = m
  if groups-n + zone-sets.len() > palette.len() {
    panic("at most " + str(palette.len()) + " groups and zones on a map, one color each: join some")
  }
  // Their colours: each group's and zone's asked, then the groups' others in the palette's
  // order, the zones' others the blues and purple first (an orange zone over an orange group
  // is never told apart)
  let area-colours = colours-for(
    sets.slice(0, groups-n).map(g => (g.colour, "the group \"" + g.name + "\"", range(palette.len())))
      + zone-sets.map(z => (z.colour, "the zone \"" + z.name + "\"", (1, 3, 2, 4, 0, 5, 6, 7))))
  let group-colours = area-colours.slice(0, groups-n)
  if past and zone-sets.any(z => z.regions.len() > 0) {
    panic("no regions on a map of a past year: the atlas's regions are today's; its states only")
  }
  (area-colours: area-colours, group-colours: group-colours)
}

// An icon of the map's own by a word naming it (atlas-icon's: any case, hyphens as spaces): its
// name among Maki's; a word naming none refused, said
#let icon-lookup(word) = {
  let key = if type(word) == str { fold(word) } else { none }
  let name = map-icons.words.at(key, default: none)
  if name != none { return name }
  let known = map-icons.words.keys().sorted().map(w => "\"" + w + "\"").join(", ")
  refusal("no icon called " + repr(word) + " among the map's " + str(map-icons.icons.len()) + " (Maki's), named " + known + "; or icon-set: a function of your own")
}

// The towns drawn and the points asked: (about: the countries the map is about, among: their
// frames, valued: the cities valued, values: their values, towns, town-icons: each town's icon,
// if any, left-out: what a lenient map left out of them)
#let read-towns(m, cities, values, asked-points) = {
  let (shown, grouped, zone-sets, value-unit, draw-icon, own-icons, lenient, ..) = m
  let (states, history) = (m.states, (m.borders)())
  // The countries the map is about: those shown, grouped or in a zone
  let about = shown + grouped.filter(code => code not in shown)
  about += zone-sets.map(z => z.countries).join(default: ()).filter(code => code not in about).dedup()
  // Values: a city's circle, its area as its value (proportional circles: the largest cities'
  // population, given with their source); the cities valued are shown. The atlas's own
  // populations are population()'s, asked by name: never taken for numbers of the map's own
  if values != (:) and value-unit == none {
    panic("circles need their unit, as the legend writes it: (values: …, unit: \"millions d'habitants\")")
  }
  for (name, v) in values {
    if type(v) not in (int, float) or v <= 0 { panic("a value is a number above 0: \"" + name + "\": " + repr(v)) }
  }
  // (the map's countries, by their frames: a city on none of them said, its homonym never taken)
  let among = about.map(code => (code, states().at(code).f))
  let lookup = name => city-lookup(name, about, history: history, among: among)
  let (kept, left) = sifted(cities, lookup, "city", lenient)
  let asked-towns = kept.map(((name, city)) => (name: name, city: city))
  let (kept, l) = sifted(values.keys(), lookup, "city", lenient)
  left += l
  let valued = kept.map(((n, city)) => (name: n, city: city, value: values.at(n)))
  let values = if l.len() == 0 { values } else { values.pairs().filter(((n, _)) => l.all(x => x.name != n)).to-dict() }
  // The towns drawn, each city of the atlas once, by the city found, not the name asked: a
  // city asked twice, by one name or two ("Séville" and "Seville"), in cities, values, points
  // or the places routes and flows pass, is one dot and one name, its first asking's
  let towns = ()
  for t in asked-towns + valued.map(c => (name: c.name, city: c.city)) {
    if towns.all(u => u.city != t.city) { towns.push(t) }
  }
  // Points: at a place of the atlas (a city: its dot and name) or by their coordinates (a site,
  // a camp, a town the atlas lacks: a dot and its name); with an icon instead of the dot, the
  // legend saying what it stands for. Each town's icon, if any: (word, label: its legend)
  let town-icons = towns.map(_ => none)
  let asked-points = items(asked-points, point-form)
  // (a shape: a point by its coordinates each of its Points, named by `key`, its features'
  // property ("name" by default; none, unnamed: their icon alone), their icon and legend the same)
  let points-asked = ()
  for p in asked-points {
    if type(p) != dictionary or "shape" not in p { points-asked.push(p); continue }
    if "at" in p or "name" in p { panic("a point is at a place or coordinates, or a shape's Points named by key; not both") }
    let (p, l) = known-keys(p, ("shape", "key", "icon", "legend"), "points of a shape hold a shape, a key, an icon and a legend", lenient)
    left += l
    let key = p.at("key", default: "name")
    if key != none and type(key) != str { panic("the points of a shape: key is the name of their features' property naming them, or none, not " + repr(key)) }
    let what = "the points of a shape"
    if key == none and "icon" not in p { panic(what + ": key: none leaves them unnamed, an icon shows them") }
    let own = ("icon", "legend").filter(k => k in p).map(k => (k, p.at(k))).to-dict()
    // (a feature with no Point draws nothing, its key never asked; one without its name, said,
    // lenient left out; a shape holding none, said)
    let (drawn, l) = (0, ())
    for (i, f) in geojson-features(p.shape, what, ("Point", "MultiPoint")).enumerate() {
      if f.parts.len() == 0 { continue }
      let name = if key == none { none } else { property-text(f.properties.at(key, default: none)) }
      if key != none and name == none and "icon" not in p {
        let said = no-key(what, i, f, key, to: " to name it")
        if not lenient { panic(said) }
        l.push(left-out("feature", str(i + 1), said))
        continue
      }
      for q in flat-parts(f.parts) {
        let _ = geojson-point(q, what)
        points-asked.push((at: (q.at(1), q.at(0))) + own + if name != none { (name: name) } else { (:) })
        drawn += 1
      }
    }
    left += l
    if drawn == 0 and l.len() == 0 { geojson-none(p.shape, what, ("Point", "MultiPoint")) }
  }
  for p in points-asked {
    let (p, l) = item-read(p, ("at", "name", "icon", "legend"), lenient, required: ("at",), form: point-form,
      holds: "a point holds at, a name, an icon and a legend")
    left += l
    let icon = p.at("icon", default: none)
    let legend = p.at("legend", default: none)
    // (a country, a name no city has: its icon where the atlas writes its name, a flag on it)
    let country = if type(p.at) == str and city-index(p.at, about) == none { country-code(p.at) } else { none }
    // (lenient: an icon the map's own lack left out, the point its dot; one only its icon shows, a
    // country's or one by its coordinates unnamed, left out with it)
    if lenient and own-icons and type(icon) == str and refused(icon-lookup(icon)) {
      left.push(left-out("icon", icon, icon-lookup(icon).refused))
      (icon, legend) = (none, none)
      if (country != none and "at" in atlas().countries.at(country)) or (type(p.at) != str and "name" not in p) { continue }
    }
    if legend != none and icon == none { panic("a point's legend says what its icon stands for: (at: …, icon: \"harbor\", legend: \"" + str(legend) + "\")") }
    if icon != none and draw-icon == none { panic("icon-set: none draws no icon: icon-set: auto (the map's own) or a function drawing them") }
    let spec = if icon == none { none } else { (word: icon, label: legend) }
    if country != none and "at" in atlas().countries.at(country) {
      if "name" in p or icon == none {
        panic("a point at a country (\"" + p.at + "\") is its icon where the map names it: (at: \"" + p.at + "\", icon: \"…\"), no name")
      }
      let (x, y) = atlas().countries.at(country).at
      towns.push((name: none, city: (x: x, y: y, cap: false)))
      town-icons.push(spec)
    } else if type(p.at) == str {
      if "name" in p { panic("a point at a place of the atlas (\"" + p.at + "\") is named as the atlas names it: a name only for one by its coordinates") }
      let city = lookup(p.at)
      left += left-if-refused(city, "city", p.at, lenient)
      if refused(city) { continue }
      let i = towns.position(t => t.city == city)
      if i == none {
        towns.push((name: p.at, city: city))
        town-icons.push(spec)
      } else if spec != none { town-icons.at(i) = spec }
    } else {
      let name = p.at("name", default: none)
      if name == none and icon == none { panic("a point by its coordinates has a name, or an icon: what it shows") }
      let (x, y) = geo(p.at, "the point " + repr(if name != none { name } else { icon }))
      // (a point of one's own, never a town's suburb: zoom-areas joins none into an agglomeration)
      towns.push((name: name, city: (x: x, y: y, cap: false), own: true))
      town-icons.push(spec)
    }
  }
  (about: about, among: among, valued: valued, values: values, towns: towns, town-icons: town-icons, left-out: m.left-out + left)
}

// Lines as asked, checked: (name, style, at: their points); with what a lenient map left out of
// them (their keys unknown), (lines, left)
#let read-lines(asked-lines, lenient: false) = {
  let asked-lines = items(asked-lines, line-form)
  let left = ()
  let traced = ()
  for l in asked-lines {
    let (l, unknown) = item-read(l, ("name", "through", "shape", "style"), lenient, any-of: ("through", "shape"),
      form: line-form, holds: "a line holds a name, through or a shape, and a style")
    left += unknown
    if "through" in l and "shape" in l { panic("a line goes through its points or has a shape, not both") }
    let style = l.at("style", default: "line")
    if style not in line-styles {
      panic("a line's style is " + line-styles.keys().map(repr).join(", ") + ", not " + repr(style))
    }
    let name = l.at("name", default: none)
    // (a shape: GeoJSON's lines, each a line of that style, the legend naming the first)
    if "shape" in l {
      let parts = geojson-lines(l.shape, "the line " + repr(name))
      if parts.len() == 0 { geojson-none(l.shape, "the line " + repr(name), ("LineString", "MultiLineString")) }
      traced += parts.enumerate().map(((i, at)) => (name: if i == 0 { name }, style: style, at: at))
      continue
    }
    if type(l.through) != array or l.through.len() < 2 { panic("a line goes through two points (latitude, longitude) at least") }
    // (each point on the side of the 180th meridian nearest the one before: a line across the
    // Pacific the short way, as a way is)
    traced.push((name: name, style: style, at: unwrapped(l.through.map(q => geo(q, "the line " + repr(name))))))
  }
  (traced, left)
}

// Routes and flows: the places they pass, a sea route's way over the sea, the cities they pass
// among the towns: (moving: any of them, trips: the routes, arrows: the flows, towns, left-out:
// what a lenient map left out of them)
#let read-moving(m, routes, flows) = {
  let (past, about, towns, lenient, ..) = m
  let history = (m.borders)()
  let (trips, arrows, left) = ((), (), ())
  if routes.len() + flows.len() > 0 {
    // (the files by functions, as data.typ's atlas)
    let ways = { let read = cbor("ways.cbor"); () => read }
    let waters = { let read = places-file("waters.cbor"); () => read }
    let reliefs = { let read = places-file("reliefs.cbor"); () => read }
    // (a past year's states the places they pass, by their names then)
    let then = if past { m.states } else { none }
    if routes.len() > 0 {
      (trips, left) = read-routes(routes, about, ways, waters, reliefs, states: then, history: history, lenient: lenient)
    }
    if flows.len() > 0 {
      let (found, l) = read-flows(flows, about, ways, waters, reliefs, states: then, history: history, lenient: lenient)
      (arrows, left) = (found, left + l)
    }
    // The cities they pass, a red dot each (once)
    let passed = trips.map(t => t.stops).join(default: ()) + arrows.map(f => f.from.places + f.to.places).join(default: ())
    for p in passed.filter(p => p.kind == "city") {
      if towns.all(t => t.city != p.city) { towns.push((name: p.name, city: p.city)) }
    }
  }
  // (any drawn: a lenient map's every route and flow left out, none)
  (moving: trips.len() + arrows.len() > 0, trips: trips, arrows: arrows, towns: towns, left-out: m.left-out + left)
}

// The routes' and flows' colours, one a route and one a kind of flow, in their order: (kinds,
// line-colours, ink: a route's or a kind's colour by its place among them)
#let route-colours(m) = {
  let (trips, arrows, ..) = m
  let kinds = arrows.map(f => f.kind).dedup()
  if trips.len() + kinds.len() > palette.len() {
    panic("at most " + str(palette.len()) + " routes and kinds of flows on a map, one color each: join some")
  }
  // (each route's and kind's asked, a kind's by any of its flows, one: two refused, said)
  let kind-colour(k) = {
    let asked = arrows.filter(f => f.kind == k).map(f => f.colour).filter(c => c != none).dedup()
    if asked.len() > 1 {
      panic("the flows of " + repr(k) + " are " + asked.map(i => repr(colour-names.at(i))).join(" and ") + ": a kind of flow is one color")
    }
    asked.at(0, default: none)
  }
  let line-colours = colours-for(
    trips.map(t => (t.colour, "the route \"" + t.name + "\"", range(palette.len())))
      + kinds.map(k => (kind-colour(k), "the flows of " + repr(k), range(palette.len()))))
  let ink(i) = palette.at(line-colours.at(i)).darken(15%)
  (kinds: kinds, line-colours: line-colours, ink: ink)
}

// The kinds of places asked by their names, each name written on the map unless `labels` says
// otherwise: `labels` auto (the map's choice: every name, the countries' when two or more are
// shown), true (every name, the grouped countries' too), false (none), or each kind's, auto,
// true or false, (countries: true, reliefs: false); a place asked as (name: "…", label: false)
// drawn, its name not written (a map to fill in: the place asked unnamed, the others named).
// Each kind's names as the map finds them, those not written ("silent", by kind), those marked
// by a number or a letter instead of their name (`numbers`, by kind: an exercise's map, "what
// is river 2?"), whether any is written (`on`) and the countries' names' choice (`countries`:
// auto, true, false). "numbers": a kind's places (or every kind's) each the next number, in
// the kinds' order then the places', after those asked theirs (label: 2)
#let label-kinds = ("countries", "cities", "regions", "rivers", "reliefs", "waters")

#let read-labels(labels, places) = {
  let form = "labels is auto, true, false, \"numbers\", or each kind's, (countries: true, rivers: \"numbers\"): a kind is " + label-kinds.join(", ") + ", each auto, true, false or \"numbers\""
  let choice(v) = v == auto or type(v) == bool or v == "numbers"
  if type(labels) == dictionary {
    for (kind, v) in labels {
      if kind not in label-kinds or not choice(v) { panic(form + ", not " + repr(kind) + ": " + repr(v)) }
    }
  } else if not choice(labels) {
    panic(form + ", not " + repr(labels))
  }
  let of(kind) = if type(labels) == dictionary { labels.at(kind, default: auto) } else { labels }
  let names = (:)
  let silent = (:)
  let numbers = (:)
  let mark(v) = (type(v) == int and v > 0) or (type(v) == str and v.len() > 0 and v.clusters().len() <= 3)
  for (kind, items) in places {
    let written = of(kind) != false
    let all = ()
    let quiet = ()
    let marked = (:)
    for item in items {
      if type(item) == dictionary {
        let keys = item.keys().filter(k => k not in ("name", "label"))
        let label = item.at("label", default: true)
        if type(item.at("name", default: none)) != str or keys.len() > 0 or not (type(label) == bool or mark(label)) {
          panic("a place of " + kind + " is its name, or (name: \"…\", label: false): drawn, its name not written, or (name: \"…\", label: 2): a number or a letter in its place; not " + repr(item))
        }
        all.push(item.name)
        if label == false { quiet.push(item.name) } else if label != true { marked.insert(item.name, label) }
      } else {
        all.push(item)  // (its name, checked as ever further on)
      }
    }
    names.insert(kind, all)
    silent.insert(kind, if written { quiet } else { all })
    numbers.insert(kind, marked)
  }
  // (the kinds numbered: each place not asked its own mark nor silent the next number left)
  let used = numbers.values().map(m => m.values()).join(default: ()).filter(v => type(v) == int)
  let next = 1
  for kind in label-kinds.filter(k => of(k) == "numbers" and k in names) {
    for name in names.at(kind).filter(n => n not in silent.at(kind) and n not in numbers.at(kind)) {
      while next in used { next += 1 }
      numbers.at(kind).insert(name, next)
      used.push(next)
    }
  }
  // (numbered countries: those asked, each its mark; a grouped one's or a frame's never named)
  (names: names, silent: silent, numbers: numbers, on: labels != false,
    countries: if of("countries") == "numbers" { auto } else { of("countries") })
}
