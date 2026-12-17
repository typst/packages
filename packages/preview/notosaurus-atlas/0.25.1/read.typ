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
#let palette = ("#e69f00", "#0072b2", "#009e73", "#cc79a7", "#d55e00", "#f0e442", "#56b4e9", "#a6761d").map(rgb)

// Their names, in its order: a group's, a zone's, a route's or a flow's `colour` (the lesson's
// own: the British Empire in pink), never another colour (a name always read on it, every
// colour told apart)
#let colour-names = ("orange", "blue", "green", "pink", "red", "yellow", "sky blue", "brown")

// A colour asked by its name (any case): its place in the palette; none when none asked;
// another refused, said
#let colour-of(c, what) = {
  if c == none { return none }
  let i = if type(c) == str { colour-names.position(n => n == lower(c.trim())) } else { none }
  if i == none {
    panic(what + "'s colour is one of the map's " + str(colour-names.len()) + ", " + colour-names.map(repr).join(", ") + ", not " + repr(c))
  }
  i
}

// The colours of marks drawn together (groups and zones; routes and kinds of flows), each
// `(asked, what, order)`: those asked theirs (one each: asked twice refused, said), then each
// other the first left in its order
#let colours-for(marks) = {
  let taken = (:)
  for (asked, what, _) in marks.filter(m => m.at(0) != none) {
    let k = str(asked)
    if k in taken {
      panic(taken.at(k) + " and " + what + " are both " + repr(colour-names.at(asked)) + ": one colour each, another for one of them")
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
  )
  tiling(size: (s, s), {
    if background != none { place(rect(width: s, height: s, fill: background)) }
    marks.at(i)()
  })
}

// Groups as asked, checked: (name: its legend, countries: their codes, names: as written,
// regions: their names, colour: its place in the palette when asked); a past
// year's `empire`: a state and every land it ruled then (its colonies, protectorates)
#let read-groups(groups, all: atlas.countries, year: none, history: none) = {
  if type(groups) == dictionary { groups = (groups,) }  // a single group without its comma
  if groups.len() > palette.len() {
    panic("at most " + str(palette.len()) + " groups on a map, one colour each: join some")
  }
  let seen = (:)
  let out = ()
  for g in groups {
    if type(g) != dictionary or "legend" not in g {
      panic("a group is (legend: \"…\", countries: (…), regions: (…), colour: \"…\"): what the legend says of it, what it holds, its colour if the lesson says one")
    }
    for key in g.keys() {
      if key not in ("legend", "countries", "regions", "empire", "colour") {
        panic("a group holds a legend, countries, regions and a colour, not \"" + key + "\"")
      }
    }
    let g = g + (name: g.legend)
    let listed(key) = {
      let v = g.at(key, default: ())
      if type(v) == str { (v,) } else { v }
    }
    // (a part of the world: its countries, today's; each once)
    let wanted = listed("countries").map(n => {
      let part = if year == none and country-code(n, all: all) == none { area-codes(n) } else { none }
      if part == none { ((n, find-country(n, all: all, year: year, history: history)),) } else { part.map(c => (name-in(all.at(c), "en"), c)) }
    }).join(default: ())
    let wanted = wanted.enumerate().filter(((i, (_, c))) => wanted.slice(0, i).all(((_, d)) => d != c)).map(((_, w)) => w)
    let codes = wanted.map(((_, c)) => c)
    let names = wanted.map(((n, _)) => n)
    let ruled = ()  // (an empire's lands: never circled, too many small ones on a world map)
    if "empire" in g {
      if year == none { panic("an empire is a past year's (year: 1914): today's countries rule no colonies in the atlas") }
      let ruler = find-country(g.empire, all: all, year: year, history: history)
      let lands = all.pairs().filter(((_, c)) => c.at("o", default: none) == ruler).map(((code, _)) => code)
      for code in (ruler, ..lands).filter(c => c not in codes) {
        codes.push(code)
        names.push(all.at(code).n.first(default: code))  // (a land of no name: its code)
        if code != ruler { ruled.push(code) }
      }
    }
    if codes.len() + listed("regions").len() == 0 {
      panic("the group \"" + g.name + "\" holds no country nor region")
    }
    for (code, name) in codes.zip(names) {
      if code in seen {
        panic("\"" + name + "\" is in two groups (\"" + seen.at(code) + "\" and \"" + g.name + "\"): one group each")
      }
      seen.insert(code, g.name)
    }
    out.push((name: g.name, countries: codes, names: names, regions: listed("regions"), ruled: ruled,
      colour: colour-of(g.at("colour", default: none), "the group \"" + g.name + "\"")))
  }
  out
}

// Routes as asked, checked, their ways found: (name: its legend, by, stops: the places, way: its
// points)
#let read-routes(routes, shown, ways, waters-all, reliefs-all, all: none, history: none) = {
  if type(routes) == dictionary { routes = (routes,) }
  let names = routes.filter(r => type(r) == dictionary).map(r => r.at("places", default: ())).map(p => if type(p) == str { (p,) } else { p })
  all-said(names.join(default: ()), shown, ways, waters-all, reliefs-all, all: all, history: history)
  routes.map(r => {
    if type(r) != dictionary or "legend" not in r or "places" not in r {
      panic("a route is (legend: \"…\", places: (…), by: \"sea\" or \"land\", colour: \"…\"): what the legend says of it, the places it passes in their order, its colour if the lesson says one")
    }
    for key in r.keys() {
      if key not in ("legend", "places", "by", "colour") { panic("a route holds a legend, places, by and a colour, not \"" + key + "\"") }
    }
    let r = r + (name: r.legend)
    let colour = colour-of(r.at("colour", default: none), "the route \"" + r.legend + "\"")
    let by = r.at("by", default: "sea")
    if by not in ("sea", "land") { panic("a route goes by \"sea\" or by \"land\", not \"" + str(by) + "\"") }
    let names = if type(r.places) == str { (r.places,) } else { r.places }
    if names.len() < 2 {
      panic("the route \"" + r.name + "\" passes fewer than two places: its start and its end at least, in their order")
    }
    let stops = names.map(n => place-or-said(n, shown, ways, waters-all, reliefs-all, all: all, history: history))
    // A city whose name others share: the one nearest the places before and after it on the
    // route (Tripoli after Beirut, Lebanon's; after Tunis, Libya's)
    stops = stops.enumerate().map(((i, p)) => {
      if p.kind != "city" or p.others.len() == 0 { return p }
      let near = stops.enumerate().filter(((j, _)) => j == i - 1 or j == i + 1).map(((_, q)) => q.xy)
      let best = (p.index,) + p.others
      let best = best.sorted(key: j => near.map(q => far((atlas.cities.at(j).x, atlas.cities.at(j).y), q)).sum()).first()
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
    let node-xy(u) = (ways.p.at(u).at(0), ways.p.at(u).at(1))
    let port-ways(port) = {
      let at = (port.at(0), port.at(1))
      port.slice(2).map(u => (u, far(at, node-xy(u))))
    }
    // A port at a canal's mouth (Suez, Colón): the canal open from it, its other mouth a way
    // in and out too
    let mouth(p) = if p.kind != "city" { none } else {
      let found = ways.canals.find(c => c.xy.contains(p.xy))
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
  })
}

// A flow's end as asked: a place, several, or several and the region they make, (places: (…),
// name: "…"): (names, name)
#let flow-end(end) = {
  if type(end) == str { return ((end,), none) }
  if type(end) == dictionary {
    for key in end.keys() {
      if key not in ("places", "name") { panic("a flow's end is a place, several, or (places: (…), name: \"…\"): the region they make, written on the map; not \"" + key + "\"") }
    }
    let places = end.at("places", default: ())
    return (if type(places) == str { (places,) } else { places }, end.at("name", default: none))
  }
  (end, none)
}

// Flows as asked, checked: (from, to: each its places, its middle `xy`, the point the arrow
// leaves or reaches `at`, its name when several places make it; kind: its legend, value, label)
#let read-flows(flows, shown, ways, waters-all, reliefs-all, all: none, history: none) = {
  if type(flows) == dictionary { flows = (flows,) }
  let ends = flows.filter(f => type(f) == dictionary).map(f => (f.at("from", default: ()), f.at("to", default: ())))
  all-said(ends.join(default: ()).map(e => flow-end(e).at(0)).join(default: ()), shown, ways, waters-all, reliefs-all, all: all, history: history)
  flows.map(f => {
    if type(f) != dictionary or "from" not in f or "to" not in f {
      panic("a flow is (from: …, to: …, legend: \"…\", value: …, label: \"…\", colour: \"…\"): where it leaves and where it goes, a place or several, what the legend says of its kind (one colour each), its size, what is written on it, its kind's colour if the lesson says one")
    }
    for key in f.keys() {
      if key not in ("from", "to", "legend", "value", "label", "colour") {
        panic("a flow holds from, to, legend, value, label and a colour, not \"" + key + "\"")
      }
    }
    let value = f.at("value", default: none)
    if value != none and type(value) not in (int, float) {
      panic("a flow's value is a number (its size, the arrow's width), not \"" + repr(value) + "\"")
    }
    let side(end) = {
      let (names, name) = flow-end(f.at(end))
      if names.len() == 0 { panic("a flow leaves from a place and goes to a place: none given") }
      // A part of the world the atlas has no place for (East Asia, Latin America): its
      // countries, the region they make named as it was
      let part = if all == none and names.len() == 1 and type(names.first()) == str and area-codes(names.first()) != none and find-place(names.first(), shown, ways, waters-all, reliefs-all, history: history) == none { area-codes(names.first()) } else { none }
      if part != none {
        if name == none { name = names.first() }
        names = part.map(c => name-in(atlas.countries.at(c), "en"))
      }
      if names.len() > 1 and name == none {
        panic("a flow's " + end + " is several places (" + names.map(repr).join(", ") + "): name the region they make, " + end + ": (places: (…), name: \"…\"), written on the map")
      }
      // Several places making a region: a name that is a country's too is the country (Kuwait,
      // Singapore), not its city
      let places = names.map(n => {
        let code = if names.len() > 1 { country-code(n, all: if all == none { atlas.countries } else { all }) } else { none }
        if code != none { country-place(code, n, ways, all: all) } else { place-or-said(n, shown, ways, waters-all, reliefs-all, all: all, history: history) }
      })
      // Several: their middle, each on the side of the first
      let points = unwrapped(places.map(p => p.xy))
      let xy = (points.map(p => p.at(0)).sum() / points.len(), points.map(p => p.at(1)).sum() / points.len())
      (places: places, xy: xy, name: if places.len() > 1 { name } else { none })
    }
    let (from, to) = (side("from"), side("to"))
    // A region's arrow leaves from (reaches) its place nearest the other end: Mexico's for
    // Latin America toward the United States, the arrow from the region's edge; a continent's
    // or a sea's, its spot nearest (Europe toward West Africa: its south-west, not the middle
    // of Russia its name is written on)
    let nearest(s, other) = s.places.map(p => p.at("spots", default: (p.xy,))).join().sorted(key: q => far(q, other)).first()
    let from-at = nearest(from, to.xy)
    let to-at = nearest(to, from-at)
    let from-at = nearest(from, to-at)
    (from: from + (at: from-at), to: to + (at: to-at),
     kind: f.at("legend", default: none), value: value, label: f.at("label", default: none),
     colour: colour-of(f.at("colour", default: none), "a flow of \"" + str(f.at("legend", default: "no legend")) + "\""))
  })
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

// The way from a point of the page to another: (x, y) a unit long, and its length in points
#let unit-of(a, b) = {
  let (dx, dy) = (b.at(0) - a.at(0), b.at(1) - a.at(1))
  let length = calc.sqrt(calc.pow(dx / 1pt, 2) + calc.pow(dy / 1pt, 2))
  if length == 0 { (1, 0, 0) } else { (dx / 1pt / length, dy / 1pt / length, length) }
}

// The countries shown (a part of the world: its countries), the regions asked that are countries
// of the atlas, the groups: (shown-by: each name's codes, shown, as-country, regions: the others,
// sets: the groups, grouped: their countries)
#let read-shown(m, countries, regions, groups) = {
  let (past, year, shades, hatch, ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
  // (a part of the world: its countries, today's)
  let shown-by = countries.map(n => {
    let part = if not past and country-code(n) == none { area-codes(n) } else { none }
    if part == none { (find-country(n, all: all, year: if past { year }, history: history),) } else { part }
  })
  let shown = shown-by.join(default: ()).dedup()
  // A region that is no region of the countries shown but a country of the atlas, shown as
  // one (Greenland among Denmark's regions: its own country in the atlas)
  let as-country = if past { () } else {
    regions.filter(n => type(n) == str and region-of(n, shown) == none and country-code(n) != none)
  }
  shown += as-country.map(n => country-code(n)).filter(c => c not in shown)
  let regions = regions.filter(n => n not in as-country)
  let sets = read-groups(groups, all: all, year: if past { year }, history: history)
  // Shades (a choropleth: values by country or region, map's checked them, their classes'
  // bounds): each class drawn as a group of its own, after the groups, in its shade (light to
  // dark; greys in black and white), never one of the groups' colours
  let groups-n = sets.len()
  let shade-written(v) = {
    let t = if type(v) == float and v == calc.round(v) { str(int(v)) } else { str(v) }
    if text.lang in comma-languages { t.replace(".", ",") } else { t }
  }
  if shades != none {
    let b = shades.breaks
    let k = b.len() + 1
    let members = range(k).map(_ => (countries: (), names: (), regions: ()))
    let held = sets.map(g => g.countries).join(default: ())
    for (name, v) in shades.values {
      let j = b.filter(x => v >= x).len()
      let code = country-code(name, all: all)
      if code == none and past { code = find-country(name, all: all, year: year, history: history) }
      if code != none {
        if code in held { panic("\"" + name + "\" is in a group and has a shade: one or the other") }
        members.at(j).countries.push(code)
        members.at(j).names.push(name)
      } else if region-of(name, shown) != none {
        members.at(j).regions.push(name)
      } else {
        // (neither: the country's refusal, saying what it has nearest; a region, its country shown)
        let _ = find-country(name, all: all, year: if past { year }, history: history)
      }
    }
    let label(j) = if k == 1 { shade-written(shades.values.values().first()) } else if j == 0 { "< " + shade-written(b.first()) } else if j == k - 1 {
      "≥ " + shade-written(b.last())
    } else { shade-written(b.at(j - 1)) + " – " + shade-written(b.at(j)) }
    let shade-of(j) = {
      let t = j / calc.max(1, k - 1) * 100%
      if hatch { luma(int(235 - 170 * j / calc.max(1, k - 1))) } else {
        rgb(color.mix((rgb("#fde9c4"), 100% - t), (rgb("#9a2418"), t), space: oklab))
      }
    }
    sets += members.enumerate().map(((j, m)) => (name: label(j), countries: m.countries, names: m.names,
      regions: m.regions, ruled: (), colour: none, shade: shade-of(j)))
  }
  let grouped = sets.map(g => g.countries).join(default: ())
  (shown-by: shown-by, shown: shown, as-country: as-country, regions: regions, sets: sets, grouped: grouped, groups-n: groups-n)
}

// Zones: an area that is no country nor region of the atlas (a country's emptiest part, a
// megalopolis, a basin), made of the countries or regions it covers, or spanning a few
// cities; outlined and tinted over the map, its name in the legend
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
  } else {
    panic(form + "; not a " + repr(g.type))
  }
}

// A GeoJSON position (longitude, latitude) as the atlas keeps points
#let geojson-point(q, what) = {
  if type(q) != array or q.len() < 2 { panic(what + ": a GeoJSON position is (longitude, latitude), not " + repr(q)) }
  geo((q.at(1), q.at(0)), what)
}

// A shape's polygons: each its rings, the outer first then its holes, the atlas's points
#let geojson-polygons(g, what) = geojson-parts(g, what, ("Polygon", "MultiPolygon")).map(((kind, c)) =>
  if kind == "Polygon" { (c,) } else { c }).join(default: ()).map(polygon => polygon.map(ring =>
    unwrapped(ring.map(q => geojson-point(q, what))))).filter(polygon => polygon.len() > 0 and polygon.first().len() >= 3)

// A shape's lines: each its points
#let geojson-lines(g, what) = geojson-parts(g, what, ("LineString", "MultiLineString")).map(((kind, c)) =>
  if kind == "LineString" { (c,) } else { c }).join(default: ()).map(line =>
    unwrapped(line.map(q => geojson-point(q, what)))).filter(line => line.len() >= 2)

#let read-zones(m, zones) = {
  let (past, year, ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
  let zones = if type(zones) == dictionary { (zones,) } else { zones }
  let zone-sets = zones.map(z => {
    if type(z) != dictionary or "legend" not in z {
      panic("a zone is (legend: \"…\", regions: (…), countries: (…), places: (…), around: (…), shape: json(\"….geojson\"), colour: \"…\"): what the legend says of it, what it covers, its colour if the lesson says one")
    }
    for key in z.keys() {
      if key not in ("legend", "countries", "regions", "places", "around", "shape", "colour") {
        panic("a zone holds a legend, countries, regions, places, around, a shape and a colour, not \"" + key + "\"")
      }
    }
    let z = z + (name: z.legend)
    let listed(key) = { let v = z.at(key, default: ()); if type(v) == str { (v,) } else { v } }
    // (around: its outline, by points of latitude and longitude, when no region nor city makes it)
    let around = z.at("around", default: ())
    if type(around) != array or (around.len() > 0 and around.len() < 3) {
      panic("the zone \"" + z.name + "\": around is its outline, three points (latitude, longitude) at least")
    }
    // (shape: its own outline, GeoJSON's polygons, holes and all)
    let shape = if "shape" in z { geojson-polygons(z.shape, "the zone \"" + z.name + "\"") } else { () }
    if listed("countries").len() + listed("regions").len() + listed("places").len() + around.len() + shape.len() == 0 {
      panic("the zone \"" + z.name + "\" covers nothing: the regions or countries it covers, the cities it spans, or its outline (around, or a shape of polygons)")
    }
    (name: z.name, countries: listed("countries").map(n => find-country(n, all: all, year: if past { year }, history: history)),
      regions: listed("regions"), places: listed("places"), around: unwrapped(around.map(q => geo(q, "the zone \"" + z.name + "\""))),
      shape: shape, colour: colour-of(z.at("colour", default: none), "the zone \"" + z.name + "\""))
  })
  zone-sets
}

// The groups' and zones' colours, one each: (area-colours: theirs in the palette, groups' then
// zones', group-colours: the groups')
#let area-colours(m) = {
  let (sets, zone-sets, past, groups-n, ..) = m
  if groups-n + zone-sets.len() > palette.len() {
    panic("at most " + str(palette.len()) + " groups and zones on a map, one colour each: join some")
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

// The towns drawn and the points asked: (about: the countries the map is about, among: their
// frames, valued: the cities valued, towns, town-icons: each town's icon, if any)
#let read-towns(m, cities, values, asked-points) = {
  let (shown, grouped, zone-sets, value-unit, draw-icon, ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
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
  let among = about.map(code => (code, all.at(code).f))
  let asked-towns = cities.map(name => (name: name, city: find-city(name, about, history: history, among: among)))
  let valued = values.pairs().map(((n, v)) => (name: n, city: find-city(n, about, history: history, among: among), value: v))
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
  let asked-points = if type(asked-points) == dictionary { (asked-points,) } else { asked-points }
  let point-form = "a point is (at: \"Rouen\" or (latitude, longitude), name: \"…\", icon: \"harbor\", legend: \"…\"): where (a place of the atlas, or coordinates and the name written), its icon, what the legend says of it"
  for p in asked-points {
    if type(p) != dictionary or "at" not in p { panic(point-form) }
    for key in p.keys() {
      if key not in ("at", "name", "icon", "legend") { panic("a point holds at, a name, an icon and a legend, not \"" + key + "\"") }
    }
    let icon = p.at("icon", default: none)
    let legend = p.at("legend", default: none)
    if legend != none and icon == none { panic("a point's legend says what its icon stands for: (at: …, icon: \"harbor\", legend: \"" + str(legend) + "\")") }
    if icon != none and draw-icon == none { panic("icon-set: none draws no icon: icon-set: auto (the map's own) or a function drawing them") }
    let spec = if icon == none { none } else { (word: icon, label: legend) }
    if type(p.at) == str {
      if "name" in p { panic("a point at a place of the atlas (\"" + p.at + "\") is named as the atlas names it: a name only for one by its coordinates") }
      let city = find-city(p.at, about, history: history, among: among)
      let i = towns.position(t => t.city == city)
      if i == none {
        towns.push((name: p.at, city: city))
        town-icons.push(spec)
      } else if spec != none { town-icons.at(i) = spec }
    } else {
      let name = p.at("name", default: none)
      if name == none and icon == none { panic("a point by its coordinates has a name, or an icon: what it shows") }
      let (x, y) = geo(p.at, "the point " + repr(if name != none { name } else { icon }))
      towns.push((name: name, city: (x: x, y: y, cap: false)))
      town-icons.push(spec)
    }
  }
  (about: about, among: among, valued: valued, towns: towns, town-icons: town-icons)
}

// Lines as asked, checked: (name, style, at: their points)
#let read-lines(asked-lines) = {
  let asked-lines = if type(asked-lines) == dictionary { (asked-lines,) } else { asked-lines }
  let traced = asked-lines.map(l => {
    if type(l) != dictionary or ("through" not in l and "shape" not in l) {
      panic("a line is (name: \"…\", through: ((latitude, longitude), …), style: \"wall\"): its name, its points in their order, its style; or its shape, json(\"….geojson\"), in place of through")
    }
    for key in l.keys() {
      if key not in ("name", "through", "shape", "style") { panic("a line holds a name, through or a shape, and a style, not \"" + key + "\"") }
    }
    if "through" in l and "shape" in l { panic("a line goes through its points or has a shape, not both") }
    let style = l.at("style", default: "line")
    if style not in line-styles {
      panic("a line's style is " + line-styles.keys().map(repr).join(", ") + ", not " + repr(style))
    }
    let name = l.at("name", default: none)
    // (a shape: GeoJSON's lines, each a line of that style, the legend naming the first)
    if "shape" in l {
      let parts = geojson-lines(l.shape, "the line " + repr(name))
      if parts.len() == 0 { panic("the line " + repr(name) + "'s shape holds no line of two points") }
      return parts.enumerate().map(((i, at)) => (name: if i == 0 { name }, style: style, at: at))
    }
    if type(l.through) != array or l.through.len() < 2 { panic("a line goes through two points (latitude, longitude) at least") }
    // (each point on the side of the 180th meridian nearest the one before: a line across the
    // Pacific the short way, as a way is)
    ((name: name, style: style, at: unwrapped(l.through.map(q => geo(q, "the line " + repr(name))))),)
  }).join(default: ())
  traced
}

// Routes and flows: the places they pass, a sea route's way over the sea, the cities they pass
// among the towns: (moving: any of them, trips: the routes, arrows: the flows, towns)
#let read-moving(m, routes, flows) = {
  let (past, about, towns, ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
  let moving = routes.len() + flows.len() > 0
  let (trips, arrows) = ((), ())
  if moving {
    let ways = cbor("ways.cbor")
    let (waters-all, reliefs-all) = (places-file("waters.cbor"), places-file("reliefs.cbor"))
    // (a past year's states the places they pass, by their names then)
    let then = if past { all } else { none }
    if routes.len() > 0 { trips = read-routes(routes, about, ways, waters-all, reliefs-all, all: then, history: history) }
    if flows.len() > 0 { arrows = read-flows(flows, about, ways, waters-all, reliefs-all, all: then, history: history) }
    // The cities they pass, a red dot each (once)
    let passed = trips.map(t => t.stops).join(default: ()) + arrows.map(f => f.from.places + f.to.places).join(default: ())
    for p in passed.filter(p => p.kind == "city") {
      if towns.all(t => t.city != p.city) { towns.push((name: p.name, city: p.city)) }
    }
  }
  (moving: moving, trips: trips, arrows: arrows, towns: towns)
}

// The routes' and flows' colours, one a route and one a kind of flow, in their order: (kinds,
// line-colours, ink: a route's or a kind's colour by its place among them)
#let route-colours(m) = {
  let (trips, arrows, ..) = m
  let kinds = arrows.map(f => f.kind).dedup()
  if trips.len() + kinds.len() > palette.len() {
    panic("at most " + str(palette.len()) + " routes and kinds of flows on a map, one colour each: join some")
  }
  // (each route's and kind's asked, a kind's by any of its flows, one: two refused, said)
  let kind-colour(k) = {
    let asked = arrows.filter(f => f.kind == k).map(f => f.colour).filter(c => c != none).dedup()
    if asked.len() > 1 {
      panic("the flows of " + repr(k) + " are " + asked.map(i => repr(colour-names.at(i))).join(" and ") + ": a kind of flow is one colour")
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
