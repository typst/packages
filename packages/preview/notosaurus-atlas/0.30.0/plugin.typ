// The geometry plugin (plugin/: Rust, built to WebAssembly): the map's points through its
// projection and on its page, a layer at once (its rings, its lines, its shapes, its names'
// places), points on land, the names nearest one the atlas lacks, the rings stored in arcs read
// back. Called here alone, a function of Typst's for each of its own (`plugin-rings` …
// `plugin-nearest`), and told the map by its settings, built here too. Read by data.typ first.

#let geometry-plugin = plugin("geometry.wasm")

// (a length as Typst keeps it, its raw value: a point is 127 of them; the plugin's lengths in it,
// the page's points the same to the last digit)
#let RAW = 1pt / 127

// Its settings, each level built here alone, its keys those its reader reads and nothing else
// (plugin/src/map.rs: a key missing or unknown refused there, named): the projection
// (`project`'s), the page (`paged`'s and `inside`'s: the projection too), the clip (the other
// calls': the projection and the page too). An argument left out is sent as none: refused by its
// reader, named. Built by frame.typ (map-projection, map-clip), encoded once (cbor.encode) and
// handed to the calls below as `config`.

// The projection (map-projection's): its name (pick-projection's: "equirectangular",
// "equal-earth", "albers", "lambert", "azimuthal"), the pole's sign on a polar plane (1 north, -1
// south), the atlas's units a degree, its plane's constants (plane-of's `consts`)
#let projection-config(name, sign, s, consts) = (projection: (name: name, sign: sign, s: s, rad: consts.rad,
  deg: consts.deg, big: consts.big, n: consts.n, c: consts.c, r0: consts.r0, middle: consts.middle, lon0: consts.lon0,
  sin1: consts.sin1, cos1: consts.cos1, a1: consts.a1, a2: consts.a2, a3: consts.a3, a4: consts.a4, mm: consts.mm))

// The page (map-projection's), on a projection's config: a point's place on it (its px and py:
// `x-scale` the longitudes' on an equirectangular page, 1 on a plane; `x0`, `y0` the frame's top
// left; `unit` a length per atlas unit, raw), the frame's box (left, right, bottom, top), its
// middle and size (cx, cy, w, h), the moves a shape is seen at (`spans`: 0, a turn east and west
// on an equirectangular page across the 180th meridian or with routes; else 0 alone)
#let page-config(projection, x-scale: none, x0: none, y0: none, unit: none, left: none, right: none, bottom: none,
  top: none, cx: none, cy: none, w: none, h: none, spans: none) = projection + (page: (x-scale: x-scale, x0: x0, y0: y0,
  unit: unit, left: left, right: right, bottom: bottom, top: top, cx: cx, cy: cy, w: w, h: h, spans: spans))

// The clip (map-clip's), on a page's config: the page's cell (`step`, in points), the frame a
// little beyond (fx0, fx1, fy0, fy1), the world's width and its edge (`full`, `edge`: on Equal
// Earth, `world-edge`, its rings cut there), the atlas's grid a curved plane's rings are thinned on
// first (`before-cell`), the point opposite Lambert's middle (`antipode`: none on another plane),
// the plane curved (Equal Earth, Albers, Lambert: a point back through its inverse), centred on
// a pole
#let clip-config(page, step: none, fx0: none, fx1: none, fy0: none, fy1: none, full: none, edge: none,
  world-edge: none, before-cell: none, antipode: none, curved: none, pole: none) = page + (clip: (step: step, fx0: fx0,
  fx1: fx1, fy0: fy0, fy1: fy1, full: full, edge: edge, world-edge: world-edge, before-cell: before-cell,
  antipode: antipode, curved: curved, pole: pole))

// Its calls, each given Typst's values (one alone as it is, several by name) and the map's
// settings encoded, by name (`config`: one of the configs above, cbor.encode's, a call's
// partial application binding it: `plugin-rings.with(config: …)`), each encoding the rest
// (cbor.encode) and reading its answer back as it is written: Typst code of lengths raw (`v*r`, `r` RAW: `eval` with it in scope;
// rings, lines, ways, places, shapes, paged), Typst code of numbers or booleans (`eval`: inside,
// sizes, nearest), CBOR (`cbor`: project's floats, arced's rings by delta), a byte a point or a
// spot, 1 on land (`array`: on-land, spots-on-land). Nothing asked, nothing called: each answers
// at once for no item. A ring or a line as its points or by delta, as the atlas's files store it.

// A layer's rings (map-clip's `rings` and `ring-parts`), the clip's config: each item (p: its
// points, b: its box or none, g: its group or none, l: the least it is drawn from, raw); each
// ring's parts, each (drawn: ((d, its points on the page, its seams' sides as lines, its sides
// but the seams as lines), ...), seams: each seam's index)
#let plugin-rings(items, config: none) = if items.len() == 0 { () } else {
  eval(str(geometry-plugin.rings(config, cbor.encode(items))), scope: (r: RAW))
}

// Lines on the page, thinned (map-clip's `lines-of`), the clip's config: each group (kind: "runs",
// "cut" or "flat", l: its lines); each group's lines on the page
#let plugin-lines(groups, config: none) = if groups.len() == 0 { () } else {
  eval(str(geometry-plugin.lines(config, cbor.encode(groups))), scope: (r: RAW))
}

// Routes' ways (map-clip's `ways-of`), the clip's config: each (p: a way, on a plane a piece of
// it, shift: its move a turn east or west); each (its number of points through the plane, its
// points on the page, thinned, its end's place last; none when it misses the frame)
#let plugin-ways(items, config: none) = if items.len() == 0 { () } else {
  eval(str(geometry-plugin.ways(config, cbor.encode(items))), scope: (r: RAW))
}

// Where names go (map-page's `places-of`, `river-places`), the clip's config: each (at: its
// places) or (l: a river's lines); each its point, or none
#let plugin-places(items, config: none) = if items.len() == 0 { () } else {
  eval(str(geometry-plugin.places(config, cbor.encode(items))), scope: (r: RAW))
}

// Polygons with their holes (map-clip's `shape-paths`), the clip's config: each (b: its box or
// none, r: its rings, the outer one first); each its copies seen, each its rings on the page
#let plugin-shapes(items, config: none) = if items.len() == 0 { () } else {
  eval(str(geometry-plugin.shapes(config, cbor.encode(items))), scope: (r: RAW))
}

// Shapes' points on the page (map-page's `shape-pages`, map-projection's `plane-pages`), the
// page's config: each (p: its points, densify: each side cut every degree first, "ring" a ring's,
// "line" a line's, none not); each its points on the page, all on one side of the world
#let plugin-paged(items, config: none) = if items.len() == 0 { () } else {
  eval(str(geometry-plugin.paged(config, cbor.encode(items))), scope: (r: RAW))
}

// Points of the atlas within the frame or not (map-projection's `insides`), the page's config:
// for each, true or false
#let plugin-inside(points, config: none) = if points.len() == 0 { () } else {
  eval(str(geometry-plugin.inside(config, cbor.encode(points))))
}

// Points on the projection's plane (map-projection's `flats`), the projection's config: each
// point's (x, y) there
#let plugin-project(points, config: none) = if points.len() == 0 { () } else {
  cbor(geometry-plugin.project(config, cbor.encode(points)))
}

// A name's spots on a country's land (map-page's `spots-on-land`), the clip's config: `land` its
// rings, encoded (cbor.encode: once for all its names), `w` and `h` the name's size, `spots` each
// spot's top left (lengths); for each, whether its corners and its sides' middles are all on the
// land
#let plugin-spots-on-land(config: none, land: none, w: 0pt, h: 0pt, spots: ()) = if spots.len() == 0 { () } else {
  let asked = cbor.encode((w: w / RAW, h: h / RAW, at: spots.map(((x, y)) => (x / RAW, y / RAW))))
  array(geometry-plugin.spots_on_land(config, land, asked)).map(b => b == 1)
}

// Points within rings (geometry.typ's `within-rings`; the atlas's or the page's, as given;
// even-odd, each): for each point, whether it is within one
#let plugin-on-land(rings: (), points: ()) = if rings.len() == 0 or points.len() == 0 { points.map(_ => false) } else {
  array(geometry-plugin.on_land(cbor.encode(rings), cbor.encode(points))).map(b => b == 1)
}

// Rings' sizes, for the largest first (draw.typ's `largest-first`): for each ring, its box's
// area read on some 24 of its points, negated
#let plugin-sizes(rings) = if rings.len() == 0 { () } else {
  eval(str(geometry-plugin.sizes(cbor.encode(rings))))
}

// Places' rings stored in arcs put back (data.typ's `arced`): `arcs` their file's, `items` each
// place's rings, each its arcs (~i: arc i backwards); each place's rings, each by delta
#let plugin-arced(arcs: (), items: ()) = if items.len() == 0 { () } else {
  cbor(geometry-plugin.arced(cbor.encode(arcs), cbor.encode(items)))
}

// The places nearest a name the atlas lacks (names.typ's `nearest-names`): `key` the name folded,
// `places` each place's keys, folded; each place near it, in their order (its index, its least
// distance, its keys' indices at that distance)
#let plugin-nearest(key: "", places: ()) = if places.len() == 0 { () } else {
  eval(str(geometry-plugin.nearest(bytes(key), cbor.encode(places))))
}
