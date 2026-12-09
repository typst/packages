// The atlas's files read back (tools/atlas.py made them): outlines stored by delta or in arcs,
// the files of places, the atlas itself, a past year's borders (the history package's), the
// map's own icons. Read by the other files (internal.typ: in what order).

// Every outline is stored by delta (tools/atlas.py's delta: a ring or a line flat, its first
// point, then each point's difference to the one before): read back once, as its file is read
// (each function below called again with the same file: Typst's memo, no second reading)
#let unring(flat) = {
  let (x, y) = (0, 0)
  let out = ()
  for p in flat.chunks(2) {
    x += p.at(0)
    y += p.at(1)
    out.push((x, y))
  }
  out
}

// A place with its rings ("r") and lines ("l") read back; a river's course through its
// reservoirs ("h": each a year and its lines) too
#let unpack(item) = {
  if "r" in item { item.r = item.r.map(unring) }
  if "l" in item { item.l = item.l.map(unring) }
  if "h" in item { item.h = item.h.map(under => (y: under.y, l: under.l.map(unring))) }
  item
}

// A file of places (rivers.cbor, reliefs.cbor, waters.cbor), read back
#let places-file(name) = cbor(name).map(unpack)

// Places whose rings are stored in arcs (tools/atlas.py's arced: a border two rings share, one
// arc, stored once), read back: the arcs' points (each by delta from the one before, the arcs
// one after the other), then each ring ("r": its arcs, ~i arc i backwards) its arcs' points,
// each arc's first (the one before's last) once, its last (its first again) left out; their
// lines ("l", a past state's) by delta, as unpack reads them
// (one call for a file's places, loops within: a function called for each ring, or a closure,
// given the arcs, would have Typst hash them all at each call)
#let arced(items, flat) = {
  let arcs = ()
  let (x, y) = (0, 0)
  for arc in flat {
    let points = ()
    for p in arc.chunks(2) {
      x += p.at(0)
      y += p.at(1)
      points.push((x, y))
    }
    arcs.push(points)
  }
  let out = ()
  for item in items {
    if "r" in item {
      let rings = ()
      for refs in item.r {
        let points = ()
        for i in refs {
          let arc = if i >= 0 { arcs.at(i) } else { arcs.at(-1 - i).rev() }
          points += if points.len() == 0 { arc } else { arc.slice(1) }
        }
        rings.push(points.slice(0, -1))
      }
      item.r = rings
    }
    if "l" in item { item.l = item.l.map(unring) }
    out.push(item)
  }
  out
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

// Outlines by code (coarse.cbor, a past layer's coarse), read back
#let unpacked-outlines(data) = data.pairs().map(((code, rings)) => (code, rings.map(unring))).to-dict()

// A layer's states or today's countries, by code, read back
#let unpacked-states(data) = data.pairs().map(((code, state)) => (code, unpack(state))).to-dict()

#let atlas = {
  let data = cbor("atlas.cbor")
  data.countries = unpacked-states(data.countries)
  // (the lakes, a thousand, read back only those a map's frame meets: lib.typ's drawing)
  data
}

// A name as tools/atlas.py folded it (the same): lower case, its marked letters plain, its
// hyphens, apostrophes and dots spaces, its spaces single
// (the letters' table by itself: a function that names `atlas` carries the whole atlas with it,
// hashed at each call; this one only its few hundred letters)
#let letters = atlas.letters

// The past: a map of a past year is notosaurus-atlas-history's, whose map gives this one the
// borders of then (`borders`: its years, (year, from, to) each, a layer's states and coarse
// outlines by its year, the past states' names by their keys); this package alone draws today's
#let today-from = 1992

#let history-package = "notosaurus-atlas-history"

// The states of a year: those of the layer whose time it falls in (1914's from 1914 to 1918,
// 1960's from 1949 to 1991), today's from 1992; another year refused, said (never a past map
// drawn with the wrong borders)
#let year-borders(year, history) = {
  if year == none or year >= today-from { return atlas.countries }
  if history == none {
    panic("a map of " + str(year) + " needs the borders of then, which this package lacks: draw it with the map of the package " + history-package + " (its version this one's), the same map with year")
  }
  let found = history.years.find(((_, from, to)) => year >= from and year <= to)
  if found == none {
    let spans = history.years.map(((_, from, to)) => str(from) + "–" + str(to)).join(", ")
    panic("no borders of " + str(year) + " in the atlas: it has those of " + spans + " and today's (from " + str(today-from) + "); no year for another time")
  }
  // (its states' rings stored in arcs, the period's: the history's layer gives them so)
  let layer = (history.layer)(found.first())
  layer.countries.keys().zip(arced(layer.countries.values(), layer.arcs)).to-dict()
}

// The countries' coarse outlines (tools/atlas.py's coarsen), for a wide frame: today's, or
// those of the layer a year draws; read only by a map that draws them
#let coarse-outlines(year, history) = {
  if year == none or year >= today-from { return unpacked-outlines(cbor("coarse.cbor")) }
  let found = history.years.find(((_, from, to)) => year >= from and year <= to)
  unpacked-outlines((history.coarse)(found.first()))
}

// The map's own icons (`icon-set: auto`): Maki's (Mapbox, CC0 1.0; tools/icons.py), each by the
// English words a lesson names it by ("harbor", "port"); `map-icons.words` lists them all
#let map-icons = json("icons.json")

// The atlas's unit, and the atlas by a function, for one-map's stages: a function naming `atlas`
// carries the whole atlas with it, hashed once a function (a few more a compilation); these
// two carry it for them all
#let atlas-scale = atlas.scale

#let atlas-of() = atlas
