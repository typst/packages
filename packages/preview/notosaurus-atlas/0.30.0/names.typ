// Names: as tools/atlas.py folded them, a country's code, a name qualified by its country, a
// place's name in the page's languages, the names nearest one the atlas lacks, the map's
// language.

#import "data.typ": *
#import "geometry.typ": *

#let fold(name) = {
  // (by a loop, never a function naming the letters, made at each call: data.typ's atlas)
  let plain = ""
  for c in lower(name).clusters() { plain += letters.at(c, default: c) }
  plain.replace(regex("[-'’.]"), " ").replace(regex("\s+"), " ").trim()
}

// The atlas's cities by their names as folded (each name its cities' places in atlas.cities, in
// the file's order): made once a document, at the first city asked (a function of nothing,
// Typst's memo), never the seven thousand cities gone through for each name
#let city-keys() = {
  let keys = (:)
  for (i, c) in atlas().cities.enumerate() {
    for k in c.k {
      let had = keys.at(k, default: ())
      if had.len() == 0 or had.last() != i { keys.insert(k, had + (i,)) }
    }
  }
  keys
}

#let country-code(name, states: none) = {
  let all = if states == none { atlas().countries } else { states() }
  let key = fold(name)
  for (code, country) in all {
    if key in country.k { return code }
  }
  none
}

// A part of the world (East Asia, Latin America, the Maghreb: tools/atlas.py's AREAS): its
// countries' codes; none when the name is no part's
#let area-codes(name) = {
  let key = fold(name)
  let found = atlas().at("areas", default: ()).find(a => key in a.k)
  if found == none { none } else { found.c }
}

// What a name the map refuses is when the atlas knows it otherwise, said in the refusal (the
// next try right): a country or a country's far part, a part of the world, a region of a
// country, a state of a past year, a city; none else. `asked`: what it was asked as
#let what-is(name, asked, history: none) = {
  let key = fold(name)
  let quoted = "\"" + name + "\""
  let code = if asked == "country" { none } else { country-code(name) }
  if code != none {
    let c = atlas().countries.at(code)
    if "t" in c {
      return quoted + " is a part of " + atlas().countries.at(c.o).n.first() + " the atlas draws as a country: in countries"
    }
    return quoted + " is a country: in countries"
  }
  if area-codes(name) != none {
    return quoted + " is a part of the world, its countries in the atlas: in countries (shown), a group's countries (colored) or a flow's from or to"
  }
  let names = cbor("names.cbor")
  let held = names.regions.at(key, default: ())
  if held.len() > 0 {
    let countries = held.map(code => atlas().countries.at(code, default: (n: (code,))).n.first())
    return quoted + " is a region of " + countries.join(", ") + ": that country in countries, it in regions"
  }
  let years = if history == none { () } else { (history.states)().at(key, default: ()) }
  // (a state of the map's own year: asked where a state is not taken, a point's at, a city)
  let drawn = if history == none or history.at("year", default: none) == none { none } else {
    history.years.find(((_, from, to)) => history.year >= from and history.year <= to)
  }
  if drawn != none and drawn.first() in years {
    return quoted + " is one of the states of " + str(history.year) + ", the map's year: in countries, a group's countries or a flow's from or to"
  }
  if years.len() > 0 {
    return quoted + " is a state of the past in the atlas: year: a year of its time (the atlas has it in " + years.map(str).join(", ") + "); before 1815, today's countries on its land"
  }
  if asked != "city" and key in city-keys() { return quoted + " is a city: in cities" }
  none
}

// A place's name and the country it was said in, when one follows it after a comma (a name
// several places share: "San Salvador, Bahamas"); none else
#let qualified(name) = {
  let parts = name.split(",")
  if parts.len() < 2 { return (name, none) }
  let code = country-code(parts.last().trim())
  if code == none { (name, none) } else { (parts.slice(0, -1).join(",").trim(), code) }
}

// The page's languages, in the order of a place's names in each ("ln": an index in its "n")
#let languages = ("fr", "en", "de", "es", "it", "pt")

// A code a place is asked by, not a name: a country's (ESP, FR), a region's (FR-BRE), a
// Wikidata item's (Q90)
#let is-code(name) = name.match(regex("^([A-Z]{2,3}|[A-Z]{2}-[A-Z0-9]{1,3}|Q[0-9]+)$")) != none

// A place's name in a language: that language's, else English's, else the first of French,
// German, Spanish, Italian and Portuguese that has one, else its source's own (the fallback a
// map writes when the atlas lacks the place's name in the page's language)
#let name-in(item, lang) = {
  if type(item) != dictionary or "n" not in item or item.n.len() == 0 { return none }
  if "ln" not in item { return item.n.first() }
  for l in (lang, "en", "fr", "de", "es", "it", "pt") {
    let j = languages.position(m => m == l)
    if j != none and item.ln.at(j) >= 0 { return item.n.at(item.ln.at(j)) }
  }
  item.n.first()
}

// The name a map writes for a place asked as `written`, in `lang` (one of the page's
// languages; none: as written): a name the place has in another of them, or a code, written
// in `lang`; a name in `lang` already, or one in none of them (a former name: Königsberg,
// Bombay; a variant), as written; the country after a comma left off ("Brest, FR": Brest)
#let label-of(written, item, lang) = {
  if lang == none or type(written) != str { return written }
  let bare = qualified(written).at(0)
  let i = languages.position(l => l == lang)
  if item == none or type(item) != dictionary or "n" not in item { return bare }
  let fallback = if is-code(bare) { name-in(item, lang) } else { bare }
  if "ln" not in item { return fallback }
  let target = item.ln.at(i)
  if target < 0 { return fallback }
  let key = fold(bare)
  let theirs = range(languages.len()).filter(j => item.ln.at(j) >= 0 and fold(item.n.at(item.ln.at(j))) == key)
  if is-code(bare) or (theirs.len() > 0 and i not in theirs) { item.n.at(target) } else { bare }
}

// A city's country as a name says it best: its two-letter code (ISO 3166-1), else its three
#let short-code(code) = {
  let two = atlas().countries.at(code, default: (k: ())).k.find(k => k.len() == 2 and k.match(regex("^[a-z]{2}$")) != none)
  if two == none { code } else { upper(two) }
}

// The places the atlas has nearest a name it lacks, each by its name nearest it: a letter or
// two apart, or its own words (but "détroit", "golfe", "de") a letter or two from theirs
// ("Hormuz", "Ormuz"); at most three, the nearest first. Every key measured by the plugin, at
// once (its `nearest`): each place near, its least distance and its keys at it
#let nearest-names(items, key) = {
  let near = plugin-nearest(key: key, places: items.map(item => item.k))
  let found = ()
  for (i, d, at) in near {
    let item = items.at(i)
    let best = at.map(j => item.k.at(j))
    // the first of its names (the page's languages first) folded to one of the nearest keys;
    // else its first
    let name = item.n.find(n => fold(n) in best)
    let name = if name == none { item.n.first() } else { name }
    if found.all(((_, m)) => m != name) { found.push((d, name)) }
  }
  found.sorted(key: ((d, _)) => d).slice(0, calc.min(3, found.len())).map(((_, n)) => n)
}

// The languages whose numbers take a decimal comma (CLDR's decimal symbol, by language; a
// region writing a point, Mexico's Spanish, Switzerland's German, not told apart): the
// legend's numbers written so in a document of that language (text.lang)
#let comma-languages = ("af", "az", "be", "bg", "bs", "ca", "cs", "da", "de", "el", "es", "et", "eu", "fi", "fo",
  "fr", "gl", "hr", "hu", "hy", "id", "is", "it", "ka", "kk", "ky", "lb", "lt", "lv", "mk", "mn", "nb", "nl", "nn",
  "no", "pl", "pt", "ro", "ru", "sk", "sl", "sq", "sr", "sv", "tr", "uk", "uz", "vi")

// A grid's line written in degrees (grid: its labels on the map's edges): a latitude ("lat") or
// a longitude ("lon", -180 to 180 whatever turn it is drawn at), its hemisphere's letter in the
// map's language (French O for west, German O for east, Portuguese L for leste; English for
// another), none at 0° nor at 180°; a decimal comma in a language that writes one
#let GRID-LETTERS = (fr: "NSEO", en: "NSEW", de: "NSOW", es: "NSEO", it: "NSEO", pt: "NSLO")
#let degrees(v, axis, lang) = {
  let v = if axis == "lon" { v - calc.round(v / 360) * 360 } else { v }
  let v = calc.round(v, digits: 4)
  let a = calc.abs(v)
  let t = if a == calc.round(a) { str(int(a)) } else { str(a) }
  let t = if (if lang == none { text.lang } else { lang }) in comma-languages { t.replace(".", ",") } else { t }
  let letters = GRID-LETTERS.at(if lang == none { "en" } else { lang }).clusters()
  let letter = if a == 0 or (axis == "lon" and a == 180) { none } else if axis == "lat" {
    letters.at(if v > 0 { 0 } else { 1 })
  } else { letters.at(if v > 0 { 2 } else { 3 }) }
  if letter == none { t + "°" } else { t + "°" + sym.space.nobreak + letter }
}

// A grid's label: its text; the tick before it on the frame, the gap between them
#let grid-label(body) = text(7pt, fill: luma(30), body)
#let GRID-TICK = 3pt
#let GRID-GAP = 1.5pt

// The language a map's names are written in, the document's (text.lang) when one of the page's
// languages, or the one asked; another, or none: as written
#let map-language(lang) = {
  let lang = if lang == auto { text.lang } else { lang }
  if lang != none and type(lang) != str { panic("lang is auto, none or a language's code (\"fr\"), not " + repr(lang)) }
  let lang = if lang in languages { lang } else { none }
  lang
}
