// Places found by their names: cities, countries (today's or a past year's), regions, rivers,
// reliefs and waters, a route's or a flow's places, a country's largest cities; one the atlas
// lacks refused, said. Each looked up (…-lookup: what it finds, or its refusal, never a panic),
// the lenient map leaving out what the lookup refuses (sifted, left-if-refused), the strict one
// stopping on it (sure): one acceptance for both.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *

// A lookup's "not found": (refused: what the map says of it), never a place's dictionary
#let refusal(said) = (refused: said)
#let refused(x) = type(x) == dictionary and "refused" in x
// (what was found; a refusal stopping the map, said)
#let sure(x) = if refused(x) { panic(x.refused) } else { x }

// What a lenient map left out (map's `lenient`, its metadata <notosaurus-atlas-left-out>): its
// kind ("country", "city", "color", "key"…), its name as given, what the map would have said
#let left-out(kind, name, said) = (kind: kind, name: name, said: said)

// Each of `names` looked up (`lookup`, a function of one name): those found, (name, found) each,
// and those refused, left out (lenient: `kind` each) or, else, the first stopping the map, said,
// in their order as ever
#let sifted(names, lookup, kind, lenient) = {
  let (kept, left) = ((), ())
  for n in names {
    let f = lookup(n)
    if not refused(f) { kept.push((n, f)) } else if lenient { left.push(left-out(kind, n, f.refused)) } else { panic(f.refused) }
  }
  (kept, left)
}

// One thing looked up (`found`): what a lenient map leaves out of it, (left-out,) when refused,
// else (); refused, a strict map stops on it, said
#let left-if-refused(found, kind, name, lenient) = if not refused(found) { () } else if lenient {
  (left-out(kind, name, found.refused),)
} else { panic(found.refused) }

// An item's keys checked (a group's, a zone's, a route's, a flow's, a point's, a line's): one not
// `allowed` stops the map, said (`holds`, what it holds), or, lenient, is left out:
// (item, left)
#let known-keys(item, allowed, holds, lenient) = {
  let left = ()
  for key in item.keys() {
    if key not in allowed {
      let said = holds + ", not \"" + key + "\""
      if not lenient { panic(said) }
      let _ = item.remove(key)
      left.push(left-out("key", key, said))
    }
  }
  (item, left)
}

// A name the atlas lacks, refused: "no <what> called "<name>" in the atlas" (`where`: for which
// countries), then what what-is says the name is when it knows it (a river asked as a city),
// else `otherwise()` (said only then: its nearest names sought only when needed)
#let not-found(name, what, otherwise, where: "", history: none) = {
  let said = what-is(name, what, history: history)
  refusal("no " + what + " called \"" + name + "\" in the atlas" + where + if said != none { ": " + said } else { otherwise() })
}

// The cities of a name, the likeliest first: in the country said after a comma; among those
// of the countries shown first, else a place of history lessons (h: Cordoue, Spain's, not
// Argentina's), else the most populated of that name
#let city-indices(name, shown) = {
  let (bare, code) = qualified(name)
  let key = fold(bare)
  let found = ()
  for i in city-keys().at(key, default: ()) {
    let c = atlas().cities.at(i)
    if code == none or c.c == code { found.push((i, c)) }
  }
  let theirs = found.filter(((_, c)) => c.c in shown)
  (if theirs.len() > 0 { theirs } else { found }).sorted(key: ((_, c)) => (-c.at("h", default: 0), -c.p)).map(((i, _)) => i)
}

#let city-index(name, shown) = {
  let found = city-indices(name, shown)
  if found.len() == 0 { none } else { found.first() }
}

// `among`: the map's countries ((code, frame) each: today's or a past year's); a city of that
// name in none of them and away from them (beyond their frame grown by half its size: not a
// neighbour's, London or Geneva beside France) refused, said, unless its country follows the
// name after a comma ("Brest, BY"): never a homonym afar taken for the one the map is about
#let city-lookup(name, shown, history: none, among: none) = {
  let i = city-index(name, shown)
  if i != none and among != none and among.len() > 0 and qualified(name).at(1) == none {
    let c = atlas().cities.at(i)
    let fs = among.map(((_, f)) => f)
    let (x0, y0, x1, y1) = union(fs)
    let (dx, dy) = ((x1 - x0) / 2 + atlas-scale, (y1 - y0) / 2 + atlas-scale)
    let near = within((c.x, c.y), (x0, y0, x1, y1), dx: dx, dy: dy)
    if not near and among.all(((code, _)) => code != c.c) {
      let there = atlas().countries.at(c.c, default: (n: (c.c,))).n.first()
      return refusal("no city called \"" + name + "\" in the map's countries (" + among.map(((code, _)) => code).join(", ") + ") in the atlas; it has one in " + there + ": \"" + qualified(name).at(0) + ", " + short-code(c.c) + "\" if that one is meant, else leave it out")
    }
  }
  if i == none {
    return not-found(name, "city", () => " (Natural Earth's populated places, the places of history lessons): leave it out", history: history)
  }
  atlas().cities.at(i)
}

// (a city found, or the document stopped: population's)
#let find-city(name, shown, history: none, among: none) = sure(city-lookup(name, shown, history: history, among: among))

// A river, relief or water: of that name, those on the countries shown first (`near`, their
// box), the largest of them. `items`: their file's places, by a function (data.typ's atlas)
#let in-lookup(items, name, what, near, history: none) = {
  let key = fold(name)
  // (by a loop, never a function given each place: data.typ's atlas)
  let (found, indices) = ((), ())
  for (i, item) in items().enumerate() {
    if key in item.k {
      found.push(item)
      indices.push(i)
    }
  }
  if found.len() == 0 {
    return not-found(name, what, () => {
      let close = nearest-names(items(), key)
      if close.len() == 0 { ": leave it out" } else {
        "; it has " + close.map(n => "\"" + n + "\"").join(", ") + ": one of them when it is that place written otherwise, else leave it out"
      }
    }, history: history)
  }
  let theirs = if near == none { () } else { found.filter(i => touches(i.b, near)) }
  // (the largest; of places at a point, a peak's, the highest: Guadeloupe's Soufrière, not
  // Montserrat's, Greece's Olympus, not Washington's, the file's order deciding no more)
  let top = (if theirs.len() > 0 { theirs } else { found }).sorted(key: i => (-size(i.b), -i.at("e", default: 0))).first()
  if what != "water" { return top }
  joined(items(), indices, indices.find(i => items().at(i) == top)).item
}

// A year's states on a country of today's land, the most of it first (Poland in 1942: the
// Reich's): its frame's points within it, each in the state it is in
#let states-on(code, all) = {
  let today = atlas().countries.at(code)
  let (x0, y0, x1, y1) = today.f
  let grid = range(1, 8).map(i => range(1, 8).map(j => (x0 + (x1 - x0) * i / 8, y0 + (y1 - y0) * j / 8))).join()
  let points = grid.zip(within-rings(today.r, grid)).filter(((_, on)) => on).map(((q, _)) => q)
  let near = all.pairs().filter(((_, c)) => c.n.len() > 0 and touches(c.b, today.f))
  let counts = near.map(((k, c)) => (c.n.first(), within-rings(c.r, points).filter(on => on).len())).filter(((_, n)) => n > 0)
  counts.sorted(key: ((_, n)) => -n).map(((name, _)) => name)
}

#let country-lookup(name, states: none, year: none, history: none) = {
  let code = country-code(name, states: states)
  if code == none and year != none {
    let all = states()
    // A country of today: the year's states on its land, said
    let today = country-code(name)
    if today != none and "t" not in atlas().countries.at(today) {
      let on = states-on(today, all)
      if on.len() > 0 {
        return refusal("no state called \"" + name + "\" in " + str(year) + " in the atlas: its land was then " + on.slice(0, calc.min(4, on.len())).map(n => "\"" + n + "\"").join(", ") + "; those, as they were named")
      }
    }
    // (the year's states sharing a word with it: the name to write, said)
    let words = fold(name).split(" ").filter(w => w.len() > 3)
    let near = all.values().filter(c => c.n.len() > 0 and words.any(w => c.k.any(k => w in k.split(" ")))).map(c => c.n.first())
    let hint = if near.len() > 0 { ": maybe " + near.slice(0, calc.min(5, near.len())).map(n => "\"" + n + "\"").join(", ") } else {
      ": its name then (\"Autriche-Hongrie\", \"URSS\", \"Afrique-Occidentale française\")"
    }
    return refusal("no state called \"" + name + "\" in " + str(year) + " in the atlas" + hint)
  }
  if code == none {
    return not-found(name, "country", () => {
      let close = nearest-names((if states == none { atlas().countries } else { states() }).values(), fold(name))
      if close.len() == 0 { ": its usual name, or its three-letter code (\"ESP\")" } else {
        "; it has " + close.map(n => "\"" + n + "\"").join(", ") + ": one of them when it is that place written otherwise, else its usual name or its three-letter code (\"ESP\")"
      }
    }, history: history)
  }
  code
}

// (a country found, or the map stopped: the tests')
#let find-country(name, states: none, year: none, history: none) = sure(country-lookup(name, states: states, year: year, history: history))

// A region of a country shown: its first-level divisions (a state, a département) or their
// groups (a région); `level` which of the two it is
#let region-of(name, shown) = {
  let key = fold(name)
  for code in shown {
    if "t" in atlas().countries.at(code, default: (:)) { continue }
    let file = regions-file(code)
    for level in ("groups", "units") {
      for (i, r) in file.at(level).enumerate() {
        if key in r.k { return (code: code, level: level, index: i) }
      }
    }
  }
  none
}

#let region-lookup(name, shown, history: none) = {
  let found = region-of(name, shown)
  if found != none { return found }
  if shown.len() == 0 { return refusal("a region (\"" + name + "\") is shown with its country: put it in countries") }
  not-found(name, "region", () => ": leave it out", where: " for " + shown.join(", "), history: history)
}

// A city as a place passed: its `others`, the other cities of its name. (The places' files,
// `ways` (ways.cbor), `waters` and `reliefs` (places-file's), given by functions, as data.typ's
// atlas; a past map's states too, `states`, none today's)
#let city-place(i, name, ways, others) = {
  let c = atlas().cities.at(i)
  (kind: "city", name: name, xy: (c.x, c.y), port: ways().cities.at(i), nodes: (), city: c, index: i, others: others, item: c)
}

// A past state's nodes off its coast, read back (tools/atlas.py's with_ways: the first, then
// each one's difference to the one before)
#let coast-nodes(steps) = {
  let (out, u) = ((), 0)
  for d in steps {
    u += d
    out.push(u)
  }
  out
}

#let country-place(code, name, ways, states: none) = {
  if states != none and code not in ways().countries {
    // A past year's state: from its inmost point, by land; by sea, from the nodes off its
    // coast (its layer's, as a country's: none, a state with no coast, or a layer made before)
    let c = states().at(code)
    return (kind: "country", name: name, code: code, xy: c.at, port: c.at("p", default: none), nodes: coast-nodes(c.at("s", default: ())), rings: c.r, f: c.f, item: c)
  }
  let place = ways().countries.at(code)
  let c = atlas().countries.at(code)
  // (an island in the open sea: a port off its coast, as a city's, the way going to it)
  (kind: "country", name: name, code: code, xy: place.at, port: place.at("p", default: none), nodes: place.s, rings: c.r, f: c.f, item: c)
}

#let relief-place(i, name, ways, reliefs) = {
  let r = reliefs().at(i)
  (kind: "relief", name: name, xy: r.at.first(), port: none, nodes: ways().reliefs.at(i), rings: r.r, spots: r.at, item: r)
}

// A place a route or a flow passes, by any of its names: a city (those of the countries
// shown first), a cape, a canal, a sea or strait, a country, a part of the world (a
// continent, an island, a peninsula, a coast); none when the atlas has none. With a country
// after a comma, a city, cape or part of the world in it, else that country (the place the
// atlas lacks there: refused, its country offered instead, never guessed; place-found says it,
// place-lookup refuses it)
#let place-found(name, shown, ways, waters, reliefs, states: none, history: none) = {
  let (bare, code) = qualified(name)
  let cities = city-indices(name, shown)
  if cities.len() > 0 { return city-place(cities.first(), bare, ways, cities.slice(1)) }
  let key = fold(bare)
  if code != none {
    // In the country said: a cape or a part of the world on it
    let b = atlas().countries.at(code).b
    for c in ways().capes {
      if key in c.k and within((c.x, c.y), b) { return (kind: "cape", name: bare, xy: (c.x, c.y), port: c.s, nodes: (), item: c) }
    }
    // (by loops, never a function given each place: data.typ's atlas)
    let found = ()
    for (i, r) in reliefs().enumerate() {
      if key in r.k and touches(r.b, b) { found.push((i, r)) }
    }
    if found.len() > 0 { return relief-place(found.sorted(key: ((_, r)) => -size(r.b)).first().at(0), bare, ways, reliefs) }
    let country = name.split(",").last().trim()
    return refusal("no place called \"" + bare + "\" in " + country + " in the atlas: name the country (\"" + country + "\") or another place the route or flow passes, or leave it out")
  }
  for c in ways().capes {
    if key in c.k { return (kind: "cape", name: name, xy: (c.x, c.y), port: c.s, nodes: (), item: c) }
  }
  for c in ways().canals {
    if key in c.k {
      let ((ax, ay), (bx, by)) = c.xy
      return (kind: "canal", name: name, xy: ((ax + bx) / 2, (ay + by) / 2), ends: c.ends, ends-xy: c.xy, port: none, nodes: (), item: c)
    }
  }
  let found = ()
  for (i, w) in waters().enumerate() {
    if key in w.k and not w.lake { found.push(i) }
  }
  if found.len() > 0 {
    let top = found.sorted(key: i => -size(waters().at(i).b)).first()
    let (item, parts) = joined(waters(), found, top)
    // (an ocean's parts: its ways in all of them)
    return (kind: "water", name: name, xy: item.at.first(), port: none, nodes: parts.map(i => ways().waters.at(i)).join(), rings: item.r, spots: item.at, item: item)
  }
  for (code, c) in (if states == none { atlas().countries } else { states() }) {
    if key in c.k { return country-place(code, name, ways, states: states) }
  }
  let found = ()
  for (i, r) in reliefs().enumerate() {
    if key in r.k { found.push((i, r)) }
  }
  if found.len() > 0 {
    return relief-place(found.sorted(key: ((_, r)) => -size(r.b)).first().at(0), name, ways, reliefs)
  }
  none
}

#let place-lookup(name, shown, ways, waters, reliefs, states: none, history: none) = {
  if type(name) != str { panic("a place is its name, a string: \"" + repr(name) + "\" is not") }
  let place = place-found(name, shown, ways, waters, reliefs, states: states, history: history)
  if place == none {
    let said = what-is(name, "place", history: history)
    if said != none and said.contains("region of") { return refusal("no place called \"" + name + "\" in the atlas: " + said.replace(": that country in countries, it in regions", ": that country instead")) }
    return refusal("no place called \"" + name + "\" in the atlas (a city, a cape, a canal, a sea or strait, a country, a continent or a part of one): name another the route or flow passes, or leave it out")
  }
  place
}

// Every place of routes or flows the atlas lacks, said at once (the AI's next try fixes them
// all, not one a try)
#let all-said(names, shown, ways, waters, reliefs, states: none, history: none) = {
  let missing = names.filter(n => type(n) == str and not n.contains(",")).dedup()
    .filter(n => (states != none or area-codes(n) == none) and place-found(n, shown, ways, waters, reliefs, states: states, history: history) == none)
  if missing.len() > 1 {
    panic("no places called " + missing.map(n => "\"" + n + "\"").join(", ") + " in the atlas (a city, a cape, a canal, a sea or strait, a country, a continent or a part of one): name others the routes or flows pass, or leave them out")
  }
}

// The regions asked (by themselves, in a group, in a zone), the zones' cities, the rivers,
// reliefs and waters found: (areas, group-areas, zone-areas, zone-towns, lines: the rivers,
// lands: the reliefs, seas: the waters, left-out: what a lenient map left out of them)
#let find-places(m, rivers, reliefs, waters) = {
  let (past, regions, sets, shown, about, zone-sets, among, lenient, ..) = m
  let (states, history) = (m.states, (m.borders)())
  if past and (regions.len() > 0 or sets.any(g => g.regions.len() > 0)) {
    panic("no regions on a map of a past year: the atlas's regions are today's; its states only")
  }
  let left = ()
  let (kept, l) = sifted(regions, name => region-lookup(name, shown, history: history), "region", lenient)
  let areas = kept.map(((name, at)) => (name: name, at: at))
  left += l
  let group-areas = ()
  for (i, g) in sets.enumerate() {
    let (kept, l) = sifted(g.regions, name => region-lookup(name, about, history: history), "region", lenient)
    group-areas += kept.map(((name, at)) => (name: name, at: at, group: i))
    left += l
  }
  let zone-areas = ()
  for z in zone-sets {
    let (kept, l) = sifted(z.regions, name => region-lookup(name, about, history: history), "region", lenient)
    zone-areas.push(kept.map(((name, at)) => (name: name, at: at)))
    left += l
  }
  let zone-towns = ()
  for z in zone-sets {
    let (kept, l) = sifted(z.places, name => city-lookup(name, about, history: history, among: among), "city", lenient)
    zone-towns.push(kept.map(((_, c)) => c))
    left += l
  }
  let near = if about.len() == 0 { none } else { union(about.map(code => states().at(code).b)) }
  // (each kind's file read only when one of it is asked)
  let found(names, file, what) = if names.len() == 0 { ((), ()) } else {
    let file-places = { let read = places-file(file); () => read }
    let (kept, l) = sifted(names, name => in-lookup(file-places, name, what, near, history: history), what, lenient)
    (kept.map(((name, item)) => (name: name, item: item)), l)
  }
  let (lines, l) = found(rivers, "rivers.cbor", "river")
  left += l
  let (lands, l) = found(reliefs, "reliefs.cbor", "relief")
  left += l
  let (seas, l) = found(waters, "waters.cbor", "water")
  left += l
  (areas: areas, group-areas: group-areas, zone-areas: zone-areas, zone-towns: zone-towns, lines: lines,
    lands: lands, seas: seas, left-out: m.left-out + left)
}

// The largest cities of the map's countries, asked among its cities ((largest: 5), or
// (largest: 3, each: true) each country's): the atlas's most populated (Natural Earth's
// POP_MAX), by their names with their country ("Lyon, FR": never a homonym), in their order
#let largest-cities(asked, codes) = {
  let form = "the largest cities are (largest: 5), or (largest: 3, each: true) each country's: how many of the map's countries'"
  for key in asked.keys() {
    if key not in ("largest", "each") { panic(form + ", not " + repr(key)) }
  }
  let n = asked.largest
  let each = asked.at("each", default: false)
  if type(n) != int or n < 1 or type(each) != bool { panic(form + ", not " + repr(asked)) }
  if codes.len() == 0 {
    panic("the largest cities are the map's countries': name them (countries, groups or zones), or name the cities")
  }
  let theirs = atlas().cities.filter(c => c.c in codes).sorted(key: c => -c.p)
  let first(cs) = cs.slice(0, calc.min(n, cs.len()))
  let picked = if each { codes.map(code => first(theirs.filter(c => c.c == code))).join(default: ()) } else { first(theirs) }
  // (its English name, one of its six the map writes in the document's language; else its first)
  picked.map(c => {
    let en = c.ln.at(languages.position(l => l == "en"), default: -1)
    c.n.at(if en >= 0 { en } else { 0 }) + ", " + short-code(c.c)
  })
}
