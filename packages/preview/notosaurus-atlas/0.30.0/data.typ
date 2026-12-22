// The atlas's files read back (tools/atlas.py made them): outlines stored by delta or in arcs,
// the files of places, the atlas itself, a past year's borders (the history package's), the
// map's own icons. Read by the other files (internal.typ: in what order).

#import "plugin.typ": *

// A degree of latitude in kilometres (the Earth's mean, a meridian's degree): the scale bar's,
// the zoom insets' finest scale
#let KM-PER-DEGREE = 111.2

// Every outline is stored by delta (tools/atlas.py's delta: a ring or a line flat, its first
// point, then each point's difference to the one before), and kept so: the geometry plugin reads
// it back itself, as it draws it (plugin/src/cbor.rs's points); Typst only where it reads the
// points itself (a box, a locator, a zone's sides), each ring once (Typst's memo). A ring of
// points (one's own shapes, a zone's) as it is
#let points-of(ring) = if ring.len() == 0 or type(ring.first()) == array { ring } else {
  let (x, y) = (0, 0)
  let out = ()
  for p in ring.chunks(2) {
    x += p.at(0)
    y += p.at(1)
    out.push((x, y))
  }
  out
}

// A file of places (rivers.cbor, reliefs.cbor, waters.cbor), each its place in it (`index`); its
// rings ("r") and lines ("l"), a river's course through its reservoirs ("h": each a year and its
// lines) by delta, as stored (by a loop, never a function given each place: `atlas` says why)
#let places-file(name) = {
  let out = ()
  for (i, item) in cbor(name).enumerate() { out.push(item + (index: i)) }
  out
}

// A file of places' lines and rings for a regional map (fine/rivers.cbor…: tools/atlas.py's):
// each place's, by its place in its own file (`index`), empty when it has none finer
#let fine-places-file(name) = cbor("fine/" + name)

// Places whose rings are stored in arcs (tools/atlas.py's arced: a border two rings share, one
// arc, stored once), read back by the geometry plugin (plugin/src/arcs.rs): each ring ("r": its
// arcs, ~i arc i backwards) its arcs' points, each arc's first (the one before's last) once, its
// last (its first again) left out, then stored by delta as the atlas's other rings; only the
// arcs up to the last one the items name read, so that a file's first rings come back alone
// (fine-outline: a country's own, its regions' after). Their lines ("l", a past state's) by
// delta, as stored
#let arced(items, flat) = {
  let rings = plugin-arced(arcs: flat, items: items.map(item => item.at("r", default: ())))
  items.zip(rings).map(((item, r)) => if "r" in item { item + (r: r) } else { item })
}

// A country's regions (regions/<code>.cbor), read back; its outline as they draw it (their
// union's outer rings: "outline"), none in a file made before it
#let regions-file(code) = {
  let file = cbor("regions/" + code + ".cbor")
  let flat = file.remove("arcs")
  let (outline, ..all) = arced((file.at("outline", default: (r: ())), ..file.units, ..file.groups), flat)
  file.outline = outline.r
  file.units = all.slice(0, file.units.len())
  file.groups = all.slice(file.units.len())
  file
}

// The atlas: its countries as stored, their rings ("r") by delta; the lakes, a thousand, drawn
// only those a map's frame meets (draw.typ's). Read once and handed out by a function,
// `atlas()`, never named as a value: Typst hashes a function once, with what it names, but a
// dictionary each time anew, whole (the atlas some 6 ms). Named as a value, the atlas was
// hashed again for each function naming it (some fifty at a map's first call: 0.15 s a map);
// named as `atlas()`, a function, it is hashed once. The same for what is big besides: a
// function's argument is hashed at each call (the states, the sea ways, a file's places: given
// by a function too, `states()`, `ways()`), a value a function names each time that function
// is made (`atlas()` in it), a list's items each given to a function (gone through by a loop)
#let atlas = {
  let read = cbor("atlas.cbor")
  () => read
}

// A country's outlines for a regional map (fine/<code>.cbor, tools/atlas.py's: simplified
// finer, a border two share one line as ever): its own rings (`r`); its regions' units' and
// groups' rings in regions/<code>.cbor's order (`u`, `g`), the outline they make (`o`) and the
// waters it closes (`h`), read by fine-regions; all in arcs (`arcs`, a border stored once:
// `arced`), its own rings' first. Its own alone, the regions' left packed: a map drawing the
// country, not its regions, reads only their arcs (Canada's file some 21,000 points of regions
// besides)
#let fine-outline(code) = {
  let file = cbor("fine/" + code + ".cbor")
  if "r" not in file { return () }
  arced(((r: file.r),), file.arcs).first().r
}

// A country's regions as a regional map draws them: regions-file's, each its fine rings (the
// same places, names and boxes); a country without fine ones, as they are. `near`: the map's
// frame (west, south, east, north), only the regions it meets read fine (their arcs and those
// before them), the others as they are (Canada's thirteen at 0.01° unpacked, for a map of Nova
// Scotia, took 0.7 s)
#let fine-regions(code, near: none) = {
  let file = regions-file(code)
  if code not in atlas().at("fine", default: ()) { return file }
  let raw = cbor("fine/" + code + ".cbor")
  let meets(b) = near == none or (b.at(2) >= near.at(0) and b.at(0) <= near.at(2) and b.at(3) >= near.at(1) and b.at(1) <= near.at(3))
  // (the places found by their place in regions/<code>.cbor, when the fine file has as many)
  let met(found, own) = if own.len() != found.len() { () } else { range(found.len()).filter(i => meets(found.at(i).b)) }
  let (units, groups) = (raw.at("u", default: ()), raw.at("g", default: ()))
  let (in-units, in-groups) = (met(file.units, units), met(file.groups, groups))
  let empty = (r: ())
  let (outline, holes, ..fine) = arced(
    (raw.at("o", default: empty), raw.at("h", default: empty), ..in-units.map(i => units.at(i)), ..in-groups.map(i => groups.at(i))),
    raw.arcs,
  )
  for (k, i) in in-units.enumerate() { file.units.at(i).r = fine.at(k).r }
  for (k, i) in in-groups.enumerate() { file.groups.at(i).r = fine.at(in-units.len() + k).r }
  if outline.r.len() > 0 { file.outline = outline.r }
  file.holes = holes.r
  file
}

// A name as tools/atlas.py folded it (the same): lower case, its marked letters plain, its
// hyphens, apostrophes and dots spaces, its spaces single
// (the letters' table by itself, a few hundred letters: hashed with each function naming it)
#let letters = atlas().letters

// The past: a map of a past year is notosaurus-atlas-history's, whose map gives this one the
// borders of then (`borders`: its years, (year, from, to) each, a layer's states and coarse
// outlines by its year, the past states' names by their keys, `states`, by a function as the
// atlas); this package alone draws today's
#let today-from = 1992

#let history-package = "notosaurus-atlas-history"

// The layer a year draws: the first year of the one whose time it falls in (1914's from 1914
// to 1918, 1960's from 1949 to 1991); none for today's, from 1992; another year refused, said
// (never a past map drawn with the wrong borders)
#let year-layer(year, history) = {
  if year == none or year >= today-from { return none }
  if history == none {
    panic("a map of " + str(year) + " needs the borders of then, which this package lacks: draw it with the map of the package " + history-package + " (its version this one's), the same map with year")
  }
  let found = history.years.find(((_, from, to)) => year >= from and year <= to)
  if found == none {
    let spans = history.years.map(((_, from, to)) => str(from) + "–" + str(to)).join(", ")
    panic("no borders of " + str(year) + " in the atlas: it has those of " + spans + " and today's (from " + str(today-from) + "); no year for another time")
  }
  found.first()
}

// The states of a year (year-layer's): today's countries, or those of a past layer, their rings
// ("r") by delta both, as stored (points-of where Typst reads their points)
#let year-borders(year, history) = {
  let layer = year-layer(year, history)
  if layer == none { return atlas().countries }
  // (its states' rings stored in arcs, the period's: the history's layer gives them so)
  let layer = (history.layer)(layer)
  layer.countries.keys().zip(arced(layer.countries.values(), layer.arcs)).to-dict()
}

// The countries' coarse outlines (tools/atlas.py's coarsen), for a wide frame: today's, or
// those of the layer a year draws (year-layer's); read only by a map that draws them
#let coarse-outlines(year, history) = {
  let layer = year-layer(year, history)
  if layer == none { cbor("coarse.cbor") } else { (history.coarse)(layer) }
}

// A state's rings as a wide frame draws them (`coarse`: a continent's or the world's, a
// locator's, the land a corner of the map keeps clear): its coarse outline, else (none for a
// land too small for one) its own; its own when not `coarse`. The states of `year` (none:
// today's) and `history` (year-borders'), by its code: never given a state, a dictionary (a
// call hashes its arguments, the state's rings), nor the outlines
#let country-outline(code, year, history, coarse: true) = {
  if coarse {
    let outlines = coarse-outlines(year, history)
    if code in outlines { return outlines.at(code) }
  }
  year-borders(year, history).at(code).r
}

// The map's own icons (`icon-set: auto`): Maki's (Mapbox, CC0 1.0; tools/icons.py), each by the
// English words a lesson names it by ("harbor", "port"); `map-icons.words` lists them all
#let map-icons = json("icons.json")

// The atlas's unit
#let atlas-scale = atlas().scale
