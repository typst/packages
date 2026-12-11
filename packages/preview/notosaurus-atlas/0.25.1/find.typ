// Places found by their names: cities, countries (today's or a past year's), regions, rivers,
// reliefs and waters, a route's or a flow's places, a country's largest cities; one the atlas
// lacks refused, said.

#import "data.typ": *
#import "geometry.typ": *
#import "names.typ": *

// The cities of a name, the likeliest first: in the country said after a comma; among those
// of the countries shown first, else a place of history lessons (h: Cordoue, Spain's, not
// Argentina's), else the most populated of that name
#let city-indices(name, shown) = {
  let (bare, code) = qualified(name)
  let key = fold(bare)
  let found = atlas.cities.enumerate().filter(((_, c)) => key in c.k and (code == none or c.c == code))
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
#let find-city(name, shown, history: none, among: none) = {
  let i = city-index(name, shown)
  if i != none and among != none and among.len() > 0 and qualified(name).at(1) == none {
    let c = atlas.cities.at(i)
    let fs = among.map(((_, f)) => f)
    let (x0, y0) = (calc.min(..fs.map(f => f.at(0))), calc.min(..fs.map(f => f.at(1))))
    let (x1, y1) = (calc.max(..fs.map(f => f.at(2))), calc.max(..fs.map(f => f.at(3))))
    let (dx, dy) = ((x1 - x0) / 2 + atlas.scale, (y1 - y0) / 2 + atlas.scale)
    let near = c.x >= x0 - dx and c.x <= x1 + dx and c.y >= y0 - dy and c.y <= y1 + dy
    if not near and among.all(((code, _)) => code != c.c) {
      let there = atlas.countries.at(c.c, default: (n: (c.c,))).n.first()
      panic("no city called \"" + name + "\" in the map's countries (" + among.map(((code, _)) => code).join(", ") + ") in the atlas; it has one in " + there + ": \"" + qualified(name).at(0) + ", " + short-code(c.c) + "\" if that one is meant, else leave it out")
    }
  }
  if i == none {
    let said = what-is(name, "city", history: history)
    if said != none { panic("no city called \"" + name + "\" in the atlas: " + said) }
    panic("no city called \"" + name + "\" in the atlas (a country's capital, its regions' capitals, its largest cities, the places of history lessons): leave it out")
  }
  atlas.cities.at(i)
}

#let find-in(items, name, what, near, history: none) = {
  let key = fold(name)
  let found = items.filter(i => key in i.k)
  if found.len() == 0 {
    let said = what-is(name, what, history: history)
    if said != none { panic("no " + what + " called \"" + name + "\" in the atlas: " + said) }
    let close = nearest-names(items, key)
    if close.len() == 0 { panic("no " + what + " called \"" + name + "\" in the atlas: leave it out") }
    panic("no " + what + " called \"" + name + "\" in the atlas; it has " + close.map(n => "\"" + n + "\"").join(", ")
      + ": one of them when it is that place written otherwise, else leave it out")
  }
  let theirs = if near == none { () } else { found.filter(i => touches(i.b, near)) }
  let top = (if theirs.len() > 0 { theirs } else { found }).sorted(key: i => -size(i.b)).first()
  if what != "water" { return top }
  let all = range(items.len()).filter(i => key in items.at(i).k)
  joined(items, all, all.find(i => items.at(i) == top)).item
}

// Whether a point is within rings (an even number of their sides crossed on its left: out)
#let within-rings((x, y), rings) = rings.any(r => {
  let crossed = false
  for (i, (bx, by)) in r.enumerate() {
    let (ax, ay) = r.at(i - 1)
    if (ay > y) != (by > y) and x < ax + (bx - ax) * (y - ay) / (by - ay) { crossed = not crossed }
  }
  crossed
})

// A year's states on a country of today's land, the most of it first (Poland in 1942: the
// Reich's): its frame's points within it, each in the state it is in
#let states-on(code, all) = {
  let today = atlas.countries.at(code)
  let (x0, y0, x1, y1) = today.f
  let points = range(1, 8).map(i => range(1, 8).map(j => (x0 + (x1 - x0) * i / 8, y0 + (y1 - y0) * j / 8))).join()
    .filter(q => within-rings(q, today.r))
  let near = all.pairs().filter(((_, c)) => c.n.len() > 0 and touches(c.b, today.f))
  let counts = near.map(((k, c)) => (c.n.first(), points.filter(q => within-rings(q, c.r)).len())).filter(((_, n)) => n > 0)
  counts.sorted(key: ((_, n)) => -n).map(((name, _)) => name)
}

#let find-country(name, all: atlas.countries, year: none, history: none) = {
  let code = country-code(name, all: all)
  if code == none and year != none {
    // A country of today: the year's states on its land, said
    let today = country-code(name)
    if today != none and "t" not in atlas.countries.at(today) {
      let on = states-on(today, all)
      if on.len() > 0 {
        panic("no state called \"" + name + "\" in " + str(year) + " in the atlas: its land was then " + on.slice(0, calc.min(4, on.len())).map(n => "\"" + n + "\"").join(", ") + "; those, as they were named")
      }
    }
    // (the year's states sharing a word with it: the name to write, said)
    let words = fold(name).split(" ").filter(w => w.len() > 3)
    let near = all.values().filter(c => c.n.len() > 0 and words.any(w => c.k.any(k => w in k.split(" ")))).map(c => c.n.first())
    let hint = if near.len() > 0 { ": maybe " + near.slice(0, calc.min(5, near.len())).map(n => "\"" + n + "\"").join(", ") } else {
      ": its name then (\"Autriche-Hongrie\", \"URSS\", \"Afrique-Occidentale française\")"
    }
    panic("no state called \"" + name + "\" in " + str(year) + " in the atlas" + hint)
  }
  if code == none {
    let said = what-is(name, "country", history: history)
    if said != none { panic("no country called \"" + name + "\" in the atlas: " + said) }
    let close = nearest-names(all.values(), fold(name))
    if close.len() > 0 {
      panic("no country called \"" + name + "\" in the atlas; it has " + close.map(n => "\"" + n + "\"").join(", ") + ": one of them when it is that place written otherwise, else its usual name or its three-letter code (\"ESP\")")
    }
    panic("no country called \"" + name + "\" in the atlas: its usual name, or its three-letter code (\"ESP\")")
  }
  code
}

// A region of a country shown: its first-level divisions (a state, a département) or their
// groups (a région); `level` which of the two it is
#let region-of(name, shown) = {
  let key = fold(name)
  // (a loop, not a filter: a function naming `atlas`, made at each call, is hashed with it)
  for code in shown {
    if "t" in atlas.countries.at(code, default: (:)) { continue }
    let file = regions-file(code)
    for level in ("groups", "units") {
      for (i, r) in file.at(level).enumerate() {
        if key in r.k { return (code: code, level: level, index: i) }
      }
    }
  }
  none
}

#let find-region(name, shown, history: none) = {
  let found = region-of(name, shown)
  if found != none { return found }
  if shown.len() == 0 { panic("a region (\"" + name + "\") is shown with its country: put it in countries") }
  let said = what-is(name, "region", history: history)
  if said != none { panic("no region called \"" + name + "\" in the atlas for " + shown.join(", ") + ": " + said) }
  panic("no region called \"" + name + "\" in the atlas for " + shown.join(", ") + ": leave it out")
}

// A place a route or a flow passes, by any of its names: a city (those of the countries
// shown first), a cape, a canal, a sea or strait, a country, a part of the world (a
// continent, an island, a peninsula, a coast); none when the atlas has none. With a country
// after a comma, a city, cape or part of the world in it, else that country (the place the
// atlas lacks there: said, its country offered instead, never guessed). A city's `others`:
// the other cities of its name
#let city-place(i, name, ways, others) = {
  let c = atlas.cities.at(i)
  (kind: "city", name: name, xy: (c.x, c.y), port: ways.cities.at(i), nodes: (), city: c, index: i, others: others, item: c)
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

#let country-place(code, name, ways, all: none) = {
  if all != none and code not in ways.countries {
    // A past year's state: from its inmost point, by land; by sea, from the nodes off its
    // coast (its layer's, as a country's: none, a state with no coast, or a layer made before)
    let c = all.at(code)
    return (kind: "country", name: name, code: code, xy: c.at, port: c.at("p", default: none), nodes: coast-nodes(c.at("s", default: ())), rings: c.r, f: c.f, item: c)
  }
  let place = ways.countries.at(code)
  let c = atlas.countries.at(code)
  // (an island in the open sea: a port off its coast, as a city's, the way going to it)
  (kind: "country", name: name, code: code, xy: place.at, port: place.at("p", default: none), nodes: place.s, rings: c.r, f: c.f, item: c)
}

#let relief-place(i, name, ways, reliefs-all) = {
  let r = reliefs-all.at(i)
  (kind: "relief", name: name, xy: r.at.first(), port: none, nodes: ways.reliefs.at(i), rings: r.r, spots: r.at, item: r)
}

#let find-place(name, shown, ways, waters-all, reliefs-all, all: none, history: none) = {
  let (bare, code) = qualified(name)
  let cities = city-indices(name, shown)
  if cities.len() > 0 { return city-place(cities.first(), bare, ways, cities.slice(1)) }
  let key = fold(bare)
  if code != none {
    // In the country said: a cape or a part of the world on it
    let b = atlas.countries.at(code).b
    let within((x, y)) = x >= b.at(0) and x <= b.at(2) and y >= b.at(1) and y <= b.at(3)
    for c in ways.capes {
      if key in c.k and within((c.x, c.y)) { return (kind: "cape", name: bare, xy: (c.x, c.y), port: c.s, nodes: (), item: c) }
    }
    let found = reliefs-all.enumerate().filter(((_, r)) => key in r.k and touches(r.b, b))
    if found.len() > 0 { return relief-place(found.sorted(key: ((_, r)) => -size(r.b)).first().at(0), bare, ways, reliefs-all) }
    let country = name.split(",").last().trim()
    panic("no place called \"" + bare + "\" in " + country + " in the atlas: name the country (\"" + country + "\") or another place the route or flow passes, or leave it out")
  }
  for c in ways.capes {
    if key in c.k { return (kind: "cape", name: name, xy: (c.x, c.y), port: c.s, nodes: (), item: c) }
  }
  for c in ways.canals {
    if key in c.k {
      let ((ax, ay), (bx, by)) = c.xy
      return (kind: "canal", name: name, xy: ((ax + bx) / 2, (ay + by) / 2), ends: c.ends, ends-xy: c.xy, port: none, nodes: (), item: c)
    }
  }
  let found = range(waters-all.len()).filter(i => key in waters-all.at(i).k and not waters-all.at(i).lake)
  if found.len() > 0 {
    let top = found.sorted(key: i => -size(waters-all.at(i).b)).first()
    let (item, parts) = joined(waters-all, found, top)
    // (an ocean's parts: its ways in all of them)
    return (kind: "water", name: name, xy: item.at.first(), port: none, nodes: parts.map(i => ways.waters.at(i)).join(), rings: item.r, spots: item.at, item: item)
  }
  for (code, c) in (if all == none { atlas.countries } else { all }) {
    if key in c.k { return country-place(code, name, ways, all: all) }
  }
  let found = reliefs-all.enumerate().filter(((_, r)) => key in r.k)
  if found.len() > 0 {
    return relief-place(found.sorted(key: ((_, r)) => -size(r.b)).first().at(0), name, ways, reliefs-all)
  }
  none
}

#let place-or-said(name, shown, ways, waters-all, reliefs-all, all: none, history: none) = {
  if type(name) != str { panic("a place is its name, a string: \"" + repr(name) + "\" is not") }
  let place = find-place(name, shown, ways, waters-all, reliefs-all, all: all, history: history)
  if place == none {
    let said = what-is(name, "place", history: history)
    if said != none and said.contains("region of") { panic("no place called \"" + name + "\" in the atlas: " + said.replace(": that country in countries, it in regions", ": that country instead")) }
    panic("no place called \"" + name + "\" in the atlas (a city, a cape, a canal, a sea or strait, a country, a continent or a part of one): name another the route or flow passes, or leave it out")
  }
  place
}

// Every place of routes or flows the atlas lacks, said at once (the AI's next try fixes them
// all, not one a try)
#let all-said(names, shown, ways, waters-all, reliefs-all, all: none, history: none) = {
  let missing = names.filter(n => type(n) == str and not n.contains(",")).dedup()
    .filter(n => (all != none or area-codes(n) == none) and find-place(n, shown, ways, waters-all, reliefs-all, all: all, history: history) == none)
  if missing.len() > 1 {
    panic("no places called " + missing.map(n => "\"" + n + "\"").join(", ") + " in the atlas (a city, a cape, a canal, a sea or strait, a country, a continent or a part of one): name others the routes or flows pass, or leave them out")
  }
}

// The regions asked (by themselves, in a group, in a zone), the zones' cities, the rivers,
// reliefs and waters found: (areas, group-areas, zone-areas, zone-towns, lines: the rivers,
// lands: the reliefs, seas: the waters)
#let find-places(m, rivers, reliefs, waters) = {
  let (past, regions, sets, shown, about, zone-sets, among, ..) = m
  let (all, history) = ((m.states)(), (m.borders)())
  if past and (regions.len() > 0 or sets.any(g => g.regions.len() > 0)) {
    panic("no regions on a map of a past year: the atlas's regions are today's; its states only")
  }
  let areas = regions.map(name => (name: name, at: find-region(name, shown, history: history)))
  let group-areas = sets.enumerate().map(((i, g)) => g.regions.map(name => (name: name, at: find-region(name, about, history: history), group: i))).join(default: ())
  let zone-areas = zone-sets.map(z => z.regions.map(name => (name: name, at: find-region(name, about, history: history)))) 
  let zone-towns = zone-sets.map(z => z.places.map(name => find-city(name, about, history: history, among: among)))
  let near = if about.len() == 0 { none } else {
    let bs = about.map(code => all.at(code).b)
    (calc.min(..bs.map(b => b.at(0))), calc.min(..bs.map(b => b.at(1))),
     calc.max(..bs.map(b => b.at(2))), calc.max(..bs.map(b => b.at(3))))
  }
  let lines = if rivers.len() == 0 { () } else {
    let all = places-file("rivers.cbor")
    rivers.map(name => (name: name, item: find-in(all, name, "river", near, history: history)))
  }
  let lands = if reliefs.len() == 0 { () } else {
    let all = places-file("reliefs.cbor")
    reliefs.map(name => (name: name, item: find-in(all, name, "relief", near, history: history)))
  }
  let seas = if waters.len() == 0 { () } else {
    let all = places-file("waters.cbor")
    waters.map(name => (name: name, item: find-in(all, name, "water", near, history: history)))
  }
  (areas: areas, group-areas: group-areas, zone-areas: zone-areas, zone-towns: zone-towns, lines: lines,
    lands: lands, seas: seas)
}

// A country with its far parts or lands (its overseas departments, its archipelagos across
// the sea, Greenland beside Denmark): the country's map, each far one in an inset under it,
// named, at its own scale (an island seen, half a degree around it at least), its cities in it;
// a far part like its main land (Alaska, Hawaii: "w") whenever the country is shown. `insets:
// false` draws them where they are (the world). Else, and with routes, flows, groups, zones, values, a frame, a year or a pole, one map.
// `borders`: the past's, given by notosaurus-atlas-history's map (a past year drawn only with them)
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
  let theirs = atlas.cities.filter(c => c.c in codes).sorted(key: c => -c.p)
  let first(cs) = cs.slice(0, calc.min(n, cs.len()))
  let picked = if each { codes.map(code => first(theirs.filter(c => c.c == code))).join(default: ()) } else { first(theirs) }
  // (its English name, one of its six the map writes in the document's language; else its first)
  picked.map(c => {
    let en = c.ln.at(languages.position(l => l == "en"), default: -1)
    c.n.at(if en >= 0 { en } else { 0 }) + ", " + short-code(c.c)
  })
}
