// Names: as tools/atlas.py folded them, a country's code, a name qualified by its country, a
// place's name in the page's languages, the names nearest one the atlas lacks, the map's
// language.

#import "data.typ": *
#import "geometry.typ": *

#let fold(name) = {
  let plain = lower(name).clusters().map(c => letters.at(c, default: c)).join(default: "")
  plain.replace(regex("[-'’.]"), " ").replace(regex("\s+"), " ").trim()
}

#let country-code(name, all: atlas.countries) = {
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
  let found = atlas.at("areas", default: ()).find(a => key in a.k)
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
    let c = atlas.countries.at(code)
    if "t" in c {
      return quoted + " is a part of " + atlas.countries.at(c.o).n.first() + " the atlas draws as a country: in countries"
    }
    return quoted + " is a country: in countries"
  }
  if area-codes(name) != none {
    return quoted + " is a part of the world, its countries in the atlas: in countries (shown), a group's countries (coloured) or a flow's from or to"
  }
  let names = cbor("names.cbor")
  let held = names.regions.at(key, default: ())
  if held.len() > 0 {
    let countries = held.map(code => atlas.countries.at(code, default: (n: (code,))).n.first())
    return quoted + " is a region of " + countries.join(", ") + ": that country in countries, it in regions"
  }
  let years = if history == none { () } else { history.states.at(key, default: ()) }
  if years.len() > 0 {
    return quoted + " is a state of the past in the atlas: year: a year of its time (the atlas has it in " + years.map(str).join(", ") + "); before 1815, today's countries on its land"
  }
  if asked != "city" and atlas.cities.any(c => key in c.k) { return quoted + " is a city: in cities" }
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

// The name a map writes for a place asked as `written`, in `lang` (one of the page's
// languages; none: as written): a name the place has in another of them, or a code, written
// in `lang`; a name in `lang` already, or one in none of them (a former name: Königsberg,
// Bombay; a variant), as written; the country after a comma left off ("Brest, FR": Brest)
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
  let two = atlas.countries.at(code, default: (k: ())).k.find(k => k.len() == 2 and k.match(regex("^[a-z]{2}$")) != none)
  if two == none { code } else { upper(two) }
}

// The words a name of a place shares with others of its kind ("détroit", "strait", "mer",
// "golfe", "de"): what is left is its own ("ormuz" of "détroit d'Ormuz")
#let common-words = ("detroit", "detroits", "strait", "straits", "channel", "passage", "pas", "canal", "canale",
  "canals", "kanal", "strasse", "stretto", "estrecho", "estreito", "golfe", "gulf", "golfo", "baie", "bay", "bahia",
  "bucht", "mer", "sea", "mar", "mare", "meer", "see", "ocean", "oceano", "lac", "lake", "lago", "fleuve", "river",
  "riviere", "rio", "fluss", "fiume", "mont", "monts", "mount", "mountains", "montagne", "montagnes", "massif",
  "monte", "montes", "monti", "gebirge", "desert", "deserto", "desierto", "wuste", "plaine", "plain", "ile", "iles",
  "island", "islands", "isla", "isola", "insel", "ilha", "peninsule", "peninsula", "of", "the", "de", "du", "des",
  "d", "la", "le", "les", "l", "di", "del", "della", "dei", "do", "da", "dos", "das", "von", "der", "die")

#let own-words(key) = key.split(" ").filter(w => w not in common-words).join(" ", default: "")

// The places the atlas has nearest a name it lacks, each by its name nearest it: a letter or
// two apart, or its own words a letter or two from theirs ("Hormuz", "Ormuz"); at most three,
// the nearest first
#let nearest-names(items, key) = {
  let own = own-words(key)
  let (whole, part) = (calc.max(1, calc.div-euclid(key.len(), 6)), calc.max(1, calc.div-euclid(own.len(), 4)))
  let found = ()
  for item in items {
    // (its keys, folded already: a name folded again only when it is kept; a key too long or
    // too short to be near never measured)
    let best = none
    for k in item.k {
      let d = if calc.abs(k.len() - key.len()) > whole { none } else { distance(key, k, whole) }
      if d == none and own.len() >= 4 and k.len() + part >= own.len() {
        let o = own-words(k)
        if o.len() > 0 and calc.abs(o.len() - own.len()) <= part { d = distance(own, o, part) }
      }
      if d != none and (best == none or d < best.at(0)) { best = (d, (k,)) } else if d != none and d == best.at(0) {
        best.at(1).push(k)
      }
    }
    if best != none {
      // the first of its names (the page's languages first) folded to one of the nearest
      // keys; else its first
      let name = item.n.find(n => fold(n) in best.at(1))
      let name = if name == none { item.n.first() } else { name }
      if found.all(((_, m)) => m != name) { found.push((best.at(0), name)) }
    }
  }
  found.sorted(key: ((d, _)) => d).slice(0, calc.min(3, found.len())).map(((_, n)) => n)
}

// The languages whose numbers take a decimal comma (CLDR's decimal symbol, by language; a
// region writing a point, Mexico's Spanish, Switzerland's German, not told apart): the
// legend's numbers written so in a document of that language (text.lang)
#let comma-languages = ("af", "az", "be", "bg", "bs", "ca", "cs", "da", "de", "el", "es", "et", "eu", "fi", "fo",
  "fr", "gl", "hr", "hu", "hy", "id", "is", "it", "ka", "kk", "ky", "lb", "lt", "lv", "mk", "mn", "nb", "nl", "nn",
  "no", "pl", "pt", "ro", "ru", "sk", "sl", "sq", "sr", "sv", "tr", "uk", "uz", "vi")

// The map's parameters checked (locator, scale, parallels, lang, pole): the language its names
// are written in, the document's (text.lang) when one of the page's languages, or the one
// asked; another, or none: as written
#let map-language(lang, locator, scale, parallels, pole) = {
  if type(locator) != bool { panic("locator is true (a small map of where the map lies, in a corner) or false, not " + repr(locator)) }
  if type(scale) != bool { panic("scale is true (a scale bar in kilometres under the map) or false, not " + repr(scale)) }
  if type(parallels) != bool { panic("parallels is true (the equator, the tropics and the polar circles the map crosses) or false, not " + repr(parallels)) }
  let lang = if lang == auto { text.lang } else { lang }
  if lang != none and type(lang) != str { panic("lang is auto, none or a language's code (\"fr\"), not " + repr(lang)) }
  let lang = if lang in languages { lang } else { none }
  if pole not in (none, "north", "south") { panic("pole is \"north\" or \"south\" (a map centred on it), not " + repr(pole)) }
  lang
}
