/// Default pixel density (dots per inch) used to derive the map's pixel size
/// for `center`/`zoom` overlays (the SVG's viewBox is resolution-independent,
/// but the viewport extent at a given zoom is not).
#let default-density = 192

/// Default pixel size for maps whose resolution is not otherwise determined.
#let default-pixel-size = (1000, 700)

// ---- Web-Mercator geometry ----

#let _lon-to-world-x(lon, world) = (lon + 180) / 360 * world

#let _lat-to-world-y(lat, world) = {
  let r = lat * calc.pi / 180
  let merc = calc.ln(calc.tan(calc.pi / 4 + r / 2))
  (1 - merc / calc.pi) / 2 * world
}

#let _max(a, b) = if a > b { a } else { b }
#let _min(a, b) = if a < b { a } else { b }
#let _abs(x) = if x < 0 { -x } else { x }

// ---- Pixel resolution (mirrors the CLI's --size / --size-pt / --dpi) ----

/// Compute the render resolution in pixels for a map.
///
/// Resolution is taken from, in priority order:
///
/// - explicit `pixel-width` and `pixel-height`,
/// - one explicit dimension, with the other derived from a 10:7 aspect,
/// - the physical `width`/`height` (absolute lengths) at `pixel-density`,
/// - the default pixel size scaled by `pixel-density`.
///
/// Returns a dictionary with `width-px` and `height-px` keys.
#let pixel-size(
  width: none,
  height: none,
  pixel-density: auto,
  pixel-width: auto,
  pixel-height: auto,
  .._rest,
) = {
  let density = if pixel-density == auto { default-density } else { pixel-density }

  let length-pt = x => {
    if type(x) == type(1pt) {
      x / 1pt
    } else {
      none
    }
  }

  let base = default-pixel-size
  let base-w = calc.round(base.at(0) * density / 192)
  let base-h = calc.round(base.at(1) * density / 192)

  let from-width = if width != none and length-pt(width) != none {
    calc.round(length-pt(width) * density / 72)
  } else {
    none
  }
  let from-height = if height != none and length-pt(height) != none {
    calc.round(length-pt(height) * density / 72)
  } else {
    none
  }

  let pw = if pixel-width != auto {
    pixel-width
  } else if pixel-height != auto {
    calc.round(pixel-height * 10 / 7)
  } else if from-width != none {
    from-width
  } else {
    base-w
  }

  let ph = if pixel-height != auto {
    pixel-height
  } else if pixel-width != auto {
    calc.round(pixel-width * 7 / 10)
  } else if from-height != none {
    from-height
  } else {
    base-h
  }

  (width-px: pw, height-px: ph)
}

// ---- GeoJSON (RFC 7946) ----

/// Default stroke color and width for GeoJSON lines and polygon outlines.
#let default-geojson-stroke = rgb("#2660a4")
#let default-geojson-stroke-width = 1pt

/// Decode the `geojson` map input: raw bytes (e.g.
/// `read("data.geojson", encoding: none)`) or already decoded GeoJSON data.
/// A string is rejected because Typst resolves paths inside package code
/// against the package, not the document.
#let _geojson-decode(data) = {
  assert(
    type(data) == type(bytes(())) or type(data) == type((a: 1)) or type(data) == type(()),
    message: "map: `geojson` must be bytes (e.g. read(\"data.geojson\", encoding: none)) or decoded GeoJSON data",
  )
  if type(data) == type(bytes(())) { json(data) } else { data }
}

/// Flatten a GeoJSON object into `(geometry, properties)` pairs (RFC 7946
/// §3.2 Features, §3.3 FeatureCollections, §3.1.8 GeometryCollections).
/// Foreign members (§6.1) and `bbox` (§5) are ignored. GeometryCollection
/// parts inherit the wrapping Feature's properties.
#let _geojson-geometries(node, props: none) = {
  if type(node) == type((a: 1)) {
    let t = node.at("type", default: "")
    if t == "FeatureCollection" {
      let out = ()
      for f in node.at("features", default: ()) { out += _geojson-geometries(f) }
      out
    } else if t == "Feature" {
      let geometry = node.at("geometry", default: none)
      if geometry == none {
        // Unlocated feature (§3.2).
        ()
      } else {
        _geojson-geometries(geometry, props: node.at("properties", default: none))
      }
    } else if t == "GeometryCollection" {
      let out = ()
      for g in node.at("geometries", default: ()) { out += _geojson-geometries(g, props: props) }
      out
    } else {
      // A geometry object; properties may come from the wrapping Feature.
      ((node, props),)
    }
  } else if type(node) == type(()) {
    // Also accept bare arrays of features (GeoJSON text sequences).
    let out = ()
    for n in node { out += _geojson-geometries(n) }
    out
  } else {
    ()
  }
}

/// Unwrap longitudes along a line or ring so consecutive positions never jump
/// by ±180° (RFC 7946 §3.1.9 antimeridian cutting): already-cut data passes
/// through unchanged, uncut data keeps flowing across the edge. The result
/// may lie outside ±180°; the world-copy shifts re-cover the wrapped side.
#let _geojson-unwrap(positions) = {
  let out = ()
  let prev = none
  for p in positions {
    let lon = p.at(0)
    let lat = p.at(1)
    if prev != none {
      while lon - prev > 180 { lon -= 360 }
      while lon - prev < -180 { lon += 360 }
    }
    out.push((lon, lat))
    prev = lon
  }
  out
}

/// The `[min-lon, max-lon]` span of unwrapped positions.
#let _geojson-bounds(positions) = {
  let min-lon = positions.at(0).at(0)
  let max-lon = min-lon
  for p in positions {
    if p.at(0) < min-lon { min-lon = p.at(0) }
    if p.at(0) > max-lon { max-lon = p.at(0) }
  }
  (min-lon, max-lon)
}

/// The `[min-lon, max-lon]` span over several unwrapped lines/rings.
#let _geojson-union-bounds(parts) = {
  let (min-lon, max-lon) = _geojson-bounds(parts.at(0))
  for part in parts {
    let (mn, mx) = _geojson-bounds(part)
    if mn < min-lon { min-lon = mn }
    if mx > max-lon { max-lon = mx }
  }
  (min-lon, max-lon)
}

/// The ±360° world copies (k * 360° for integer k) of a geometry spanning
/// `[min-lon, max-lon]` that can intersect the viewport's longitude window
/// `[v-west, v-east]`. Antimeridian data is therefore drawn on both sides of
/// the edge.
#let _geojson-shifts(min-lon, max-lon, v-west, v-east) = {
  let k-min = calc.ceil((v-west - max-lon) / 360)
  let k-max = calc.floor((v-east - min-lon) / 360)
  let out = ()
  for k in range(k-min, k-max + 1) { out.push(k * 360) }
  out
}

// ---- simplestyle properties ----

/// Parse a hex color string (`#rgb`, `#rrggbb`, `#rrggbbaa`) into a Typst
/// color, applying an optional opacity (simplestyle `*-opacity`, 0..1).
#let _hex-color(value, opacity: none) = {
  assert(
    type(value) == type(""),
    message: "map: GeoJSON color properties must be strings like \"#ff0000\"",
  )
  let hex = if value.starts-with("#") { value.slice(1) } else { value }
  assert(
    hex.len() == 3 or hex.len() == 6 or hex.len() == 8,
    message: "map: invalid GeoJSON color \"" + value + "\"",
  )
  let expand = c => int(c, base: 16) * 17
  let (r, g, b, a) = if hex.len() == 3 {
    (expand(hex.slice(0, 1)), expand(hex.slice(1, 2)), expand(hex.slice(2, 3)), 255)
  } else {
    let p = i => int(hex.slice(i, i + 2), base: 16)
    (p(0), p(2), p(4), if hex.len() == 8 { p(6) } else { 255 })
  }
  let a = if opacity != none { int(calc.round(opacity * 255)) } else { a }
  rgb(r, g, b, a)
}

/// Apply an opacity (0..1 or none) to an existing color.
#let _with-opacity(c, opacity) = {
  if opacity == none {
    c
  } else {
    let comps = c.components()
    rgb(
      int(calc.round(comps.at(0) / 1% * 2.55)),
      int(calc.round(comps.at(1) / 1% * 2.55)),
      int(calc.round(comps.at(2) / 1% * 2.55)),
      int(calc.round(opacity * 255)),
    )
  }
}

/// A JSON number may arrive as integer or float; both count as numbers.
#let _is-number(v) = {
  let t = type(v)
  t == type(0.5) or t == type(1)
}

/// Resolve one feature's style: simplestyle properties (`stroke`,
/// `stroke-width`, `fill`, `stroke-opacity`, `fill-opacity`, `marker-color`,
/// `marker-size`) falling back to the global `geojson-*` defaults. `d` is a
/// dictionary with `stroke` (color), `stroke-width` (length), `fill` (color
/// or none), `point-color` (color) and `point-size` (length).
#let _feature-style(props, d) = {
  let get = key => if props == none { none } else { props.at(key, default: none) }
  let stroke-op = get("stroke-opacity")
  let fill-op = get("fill-opacity")
  assert(
    stroke-op == none or (_is-number(stroke-op) and stroke-op >= 0 and stroke-op <= 1),
    message: "map: GeoJSON stroke-opacity must be a number in [0, 1]",
  )
  assert(
    fill-op == none or (_is-number(fill-op) and fill-op >= 0 and fill-op <= 1),
    message: "map: GeoJSON fill-opacity must be a number in [0, 1]",
  )
  let stroke = if get("stroke") != none {
    _hex-color(get("stroke"), opacity: stroke-op)
  } else {
    _with-opacity(d.stroke, stroke-op)
  }
  let stroke-width = if get("stroke-width") != none {
    assert(
      _is-number(get("stroke-width")) and get("stroke-width") > 0,
      message: "map: GeoJSON stroke-width must be a number > 0",
    )
    get("stroke-width") * 1pt
  } else {
    d.stroke-width
  }
  let fill = if get("fill") != none {
    _hex-color(get("fill"), opacity: fill-op)
  } else if d.fill != none {
    _with-opacity(d.fill, fill-op)
  } else {
    none
  }
  let point-color = if get("marker-color") != none {
    _hex-color(get("marker-color"))
  } else {
    d.point-color
  }
  let point-size = if get("marker-size") != none {
    assert(
      _is-number(get("marker-size")) and get("marker-size") > 0,
      message: "map: GeoJSON marker-size must be a number > 0",
    )
    get("marker-size") * 1pt
  } else {
    d.point-size
  }
  (stroke: stroke, stroke-width: stroke-width, fill: fill, point-color: point-color, point-size: point-size)
}

// ---- Overlay drawing ----

#let _rings(coords) = {
  let out = ()
  for ring in coords {
    if ring.len() >= 3 {
      out.push(_geojson-unwrap(ring))
    }
  }
  out
}

/// Build the curve components of one polyline; `locate` maps `(lat, lon)`
/// (shifted) to fractions.
#let _curve-components(positions, shift, locate, box-w, box-h) = {
  let comps = ()
  for (i, p) in positions.enumerate() {
    let (fx, fy) = locate(p.at(1), p.at(0) + shift)
    let pt = (fx * box-w, fy * box-h)
    comps.push(if i == 0 { curve.move(pt) } else { curve.line(pt) })
  }
  comps
}

#let _curve-line(positions, shift, locate, box-w, box-h, s) = {
  curve(stroke: s.stroke-width + s.stroke, fill: none, .._curve-components(positions, shift, locate, box-w, box-h))
}

/// All rings in a single curve, filled with the even-odd rule so interior
/// rings (holes, RFC 7946 §3.1.6) cut out regardless of ring winding.
#let _curve-polygon(rings, shift, locate, box-w, box-h, s) = {
  let comps = ()
  for ring in rings {
    if ring.len() >= 3 {
      // A linear ring's first and last positions are equivalent (§3.1.6);
      // drop a duplicated closing position, `curve.close` closes the ring.
      let ring = if ring.len() >= 2 and ring.at(0) == ring.at(ring.len() - 1) {
        ring.slice(0, ring.len() - 1)
      } else {
        ring
      }
      if ring.len() >= 3 {
        for (i, p) in ring.enumerate() {
          let (fx, fy) = locate(p.at(1), p.at(0) + shift)
          let pt = (fx * box-w, fy * box-h)
          comps.push(if i == 0 { curve.move(pt) } else { curve.line(pt) })
        }
        comps.push(curve.close(mode: "straight"))
      }
    }
  }
  curve(fill: s.fill, fill-rule: "even-odd", stroke: s.stroke-width + s.stroke, ..comps)
}



/// The point marker: a plain circle centered on the coordinate.
#let _marker(color, size) = {
  circle(width: size, height: size, fill: color, stroke: 1.5pt + white)
}

/// Fractional (0..1) position of a coordinate within the rendered canvas,
/// `center`/`zoom` mode: Web-Mercator projection with pixel resolution.
#let _frac-center(lat, lon, center-lat, center-lon, zoom, width-px, height-px, tile-size: 256) = {
  let world = tile-size * calc.pow(2, zoom)
  let cx = _lon-to-world-x(center-lon, world)
  let cy = _lat-to-world-y(center-lat, world)
  let px = _lon-to-world-x(lon, world)
  let py = _lat-to-world-y(lat, world)
  ((px - cx + width-px / 2) / width-px, (py - cy + height-px / 2) / height-px)
}

/// Fractional (0..1) position of a coordinate within the rendered canvas,
/// `bbox` mode: linear in longitude, Web-Mercator-normalized in latitude.
#let _frac-bbox(lat, lon, west, south, east, north) = {
  let y-north = _lat-to-world-y(north, 1.0)
  let y-south = _lat-to-world-y(south, 1.0)
  let y = _lat-to-world-y(lat, 1.0)
  ((lon - west) / (east - west), (y-north - y) / (y-north - y-south))
}

/// Draw every geometry of a GeoJSON object onto the map overlay. Points
/// become circle markers, lines and polygons become stroked/filled curves;
/// polygon interior rings cut holes (even-odd fill), and antimeridian
/// geometries are drawn on both sides of the edge.
///
/// `locate` resolves a `(lon, lat)` pair (possibly unwrapped/shifted) to the
/// fractional canvas position `(fx, fy)`.
#let _overlay(
  data,
  locate,
  v-west,
  v-east,
  box-w,
  box-h,
  override-properties,
  stroke,
  stroke-width,
  fill,
  point-color,
  point-size,
) = context {
  let defaults = (
    stroke: stroke,
    stroke-width: stroke-width,
    fill: fill,
    point-color: point-color,
    point-size: point-size,
  )
  // Per-feature properties win over the geojson-* defaults — unless the
  // caller asked for a global restyle.
  for (geom, props) in _geojson-geometries(_geojson-decode(data)) {
    let props = if override-properties { none } else { props }
    let t = geom.at("type", default: "")
    let c = geom.at("coordinates", default: none)
    if c == none or c.len() == 0 {
      continue
    }
    let s = _feature-style(props, defaults)
    if t == "Point" {
      let (fx, fy) = locate(c.at(1), c.at(0))
      place(dx: fx * box-w - s.point-size / 2, dy: fy * box-h - s.point-size / 2, _marker(s.point-color, s.point-size))
    } else if t == "MultiPoint" {
      for p in c {
        let (fx, fy) = locate(p.at(1), p.at(0))
        place(dx: fx * box-w - s.point-size / 2, dy: fy * box-h - s.point-size / 2, _marker(s.point-color, s.point-size))
      }
    } else if t == "LineString" {
      let positions = _geojson-unwrap(c)
      if positions.len() >= 2 {
        let (min-lon, max-lon) = _geojson-bounds(positions)
        for shift in _geojson-shifts(min-lon, max-lon, v-west, v-east) {
          place(_curve-line(positions, shift, locate, box-w, box-h, s))
        }
      }
    } else if t == "MultiLineString" {
      let positions = c.map(_geojson-unwrap)
      if positions.len() > 0 {
        let (min-lon, max-lon) = _geojson-union-bounds(positions)
        for shift in _geojson-shifts(min-lon, max-lon, v-west, v-east) {
          for line in positions {
            if line.len() >= 2 {
              place(_curve-line(line, shift, locate, box-w, box-h, s))
            }
          }
        }
      }
    } else if t == "Polygon" {
      let rings = _rings(c)
      if rings.len() > 0 {
        let (min-lon, max-lon) = _geojson-union-bounds(rings)
        for shift in _geojson-shifts(min-lon, max-lon, v-west, v-east) {
          place(_curve-polygon(rings, shift, locate, box-w, box-h, s))
        }
      }
    } else if t == "MultiPolygon" {
      let polys = ()
      for poly in c {
        let rings = _rings(poly)
        if rings.len() > 0 {
          polys.push(rings)
        }
      }
      if polys.len() > 0 {
        let flat = ()
        for rings in polys { flat += rings }
        let (min-lon, max-lon) = _geojson-union-bounds(flat)
        for shift in _geojson-shifts(min-lon, max-lon, v-west, v-east) {
          for rings in polys {
            place(_curve-polygon(rings, shift, locate, box-w, box-h, s))
          }
        }
      }
    }
  }
}

/// Normalize polygon coordinate arrays into a list of rings (unwrapping the
/// exterior ring for bounds computation happens per ring).
// ---- Overlay box sizing ----

/// Resolve the overlay box size to lengths. Overlays require an absolute
/// `width`; an `auto` height is derived from the map image's own aspect ratio.
#let _resolve-box-size(width, height, file, fit, alt) = {
  assert(
    type(width) == type(1pt),
    message: "map: `geojson` requires `width` to be an absolute length (e.g. 17cm)",
  )
  if height == auto {
    // The image lays out at its intrinsic aspect ratio; measure it so the
    // overlay box matches exactly (no pixel-density bookkeeping needed).
    let placed = image(file, width: width, height: auto, fit: fit, alt: alt)
    let size = measure(placed)
    (width, size.height)
  } else {
    assert(
      type(height) == type(1pt),
      message: "map: `geojson` requires `height` to be an absolute length or `auto`",
    )
    (width, height)
  }
}

/// Length of the leading run of number characters ("-.0123456789").
#let _number-end(s) = {
  let digits = "-.0123456789eE"
  let n = 0
  for ch in s.clusters() {
    if digits.position(ch) == none {
      break
    }
    n += 1
  }
  n
}


// ---- Viewport metadata ----

/// The CLI embeds the resolved viewport (after aspect padding and margin)
/// into every rendered SVG as a comment:
/// `<!-- mappa-mundi viewport west=… south=… east=… north=… -->`.
/// This reads it back so `#map` can place overlays without the caller
/// repeating padded coordinates by hand.
#let _viewport-from-svg(file) = {
  if type(file) == type(bytes(())) {
    let text = str(file)
    let marker = "mappa-mundi viewport "
    let pos = text.position(marker)
    if pos != none {
      let rest = text.slice(pos + marker.len())
      let end = rest.position("-->")
      let body = if end == none { rest } else { rest.slice(0, end) }
      let value = key => {
        let k = key + "="
        let p = body.position(k)
        if p != none {
          let tail = body.slice(p + k.len())
          let e = _number-end(tail)
          float(tail.slice(0, e))
        } else {
          none
        }
      }
      let (west, south, east, north) = (
        value("west"), value("south"), value("east"), value("north"),
      )
      if west != none and south != none and east != none and north != none {
        (west, south, east, north)
      } else {
        none
      }
    } else {
      none
    }
  } else {
    none
  }
}

/// Render a basemap at compile time via the bundled WASM plugin: the
/// extract is a local file read by the document, the result is an SVG with
/// its resolved viewport embedded (which the overlay machinery reads back).
/// Requires `width` to be an absolute length (or falls back to a 10 cm
/// reference for stroke proportions when it is relative); `height: auto`
/// lets the renderer derive the height from the viewport's own aspect.
#let _render-wasm(source, center, zoom, bbox, width, height, pixel-density, style-toml, attribution, label-font) = {
  let h-pt = if height == auto { none } else { height / 1pt }
  let (w-pt, h-pt) = if type(width) == type(1pt) {
    (width / 1pt, h-pt)
  } else {
    // Relative display width: render at a 10 cm reference; the SVG scales
    // to the box losslessly, only the stroke proportions are fixed here.
    (283.46, h-pt)
  }
  let density = if pixel-density == auto { default-density } else { pixel-density }
  assert(
    density != none and type(density) == type(1) and density > 0,
    message: "map: `pixel-density` must be a positive number",
  )
  let cfg = (
    width_pt: w-pt,
    height_pt: h-pt,
    bbox: bbox,
    center: center,
    zoom: zoom,
    density: density,
    style_toml: if style-toml == none { none } else { str(style-toml) },
    attribution: attribution,
  )
  // The label font ships as a TTF next to this file and is passed to the
  // plugin per render — the WASM itself carries no font, so any TTF works.
  let font = if label-font == none {
    read("DejaVuSansMono.ttf", encoding: none)
  } else {
    label-font
  }
  // The plugin path resolves against the package, so the .wasm ships with
  // it (typst/mappa.wasm).
  let p = plugin("mappa.wasm")
  p.render(source, font, bytes(json.encode(cfg)))
}

/// Embed a map rendered by the `mappa-mundi` CLI **or rendered at compile
/// time by the bundled WASM plugin**.
///
/// The map is rendered ahead of time as a standalone SVG (vector basemap
/// from a PMTiles extract, optionally with baked-in GeoJSON overlays):
///
/// ```sh
/// mappa-mundi render --pmtiles region.pmtiles --bbox 13.35,52.49,13.45,52.53 -o map.svg
/// ```
///
/// Alternatively, pass `source` instead of `file` and the bundled WASM
/// plugin renders the basemap **at compile time** — no CLI run needed:
///
/// ```typst
/// #map(
///   source: read("region.pmtiles", encoding: none),
///   bbox: (13.35, 52.49, 13.45, 52.53),
///   width: 10cm,
///   geojson: read("overlay.geojson", encoding: none),
/// )
/// ```
///
/// `source` mode re-renders on every compile (deterministic and offline);
/// the extract should be a reasonably small cut (a city, a district). The
/// overlays are always drawn as vector curves by this package in that mode.
/// `style-toml` (raw bytes of a theme file, or a string), `attribution` and
/// `label-font` control the basemap rendering.
///
/// Parameters:
///
/// - `file`: the rendered SVG, as a path or raw bytes. When using the
///   package (e.g. `@local/mappa-mundi`), pass bytes read from your own
///   document so the path resolves against your file, not the package:
///   `read("map.svg", encoding: none)`.
/// - `center`, `zoom` | `bbox`: locate the map for `source` rendering — the
///   area the plugin renders (resolved exactly like the CLI: aspect padding
///   plus margin). For overlays the viewport *embedded in the SVG* is
///   always authoritative, so overlays line up regardless of padding.
/// - `width`, `height`: display size. An absolute `width` is required for
///   `geojson`; an `auto` height is derived from the map's aspect ratio.
/// - `fit`: how the image fills the box — `"contain"` (default), `"cover"`,
///   or `"stretch"`.
/// - `alt`: alternative description for assistive technology; only embedded
///   in PDF output.
/// - `pixel-density` (or `pixel-width`/`pixel-height`): the render resolution
///   in dpi — only needed for `geojson` overlays in explicit `center`/`zoom`
///   mode, and only there: it must match the `--dpi` the CLI rendered with.
///   When the viewport is read from the SVG (the default), it is not used.
/// - `geojson`: GeoJSON data drawn on the tiles (RFC 7946). Pass raw bytes
///   read from your own document — `read("data.geojson", encoding: none)` —
///   or already decoded data. Every geometry type is supported (Point,
///   MultiPoint, LineString, MultiLineString, Polygon, MultiPolygon,
///   GeometryCollection) as well as Feature and FeatureCollection wrappers;
///   positions are `[lon, lat]`, `bbox` is ignored.
/// - Per-feature styling comes from each Feature's `properties`
///   (simplestyle-compatible): `stroke`, `stroke-width`, `fill`,
///   `stroke-opacity`, `fill-opacity`, `marker-color`, `marker-size`, falling
///   back to the global `geojson-*` settings below. Per-feature properties
///   win over the global defaults; set `geojson-override-properties: true`
///   to flip that and restyle every feature through the `geojson-*`
///   parameters (e.g. for third-party GeoJSON you cannot edit).
/// - `geojson-stroke` (color), `geojson-stroke-width` (length), `geojson-fill`:
///   default stroke color/width for GeoJSON lines and polygon outlines, and
///   default fill for polygon interiors (`none` by default, so the map stays
///   visible).
/// - `geojson-point-color`, `geojson-point-size`: default fill color and size
///   of GeoJSON point markers.
/// - `label-font`: raw bytes of a TTF/OTF file for the basemap's feature
///   labels (street and place names, scale bar, attribution) in `source`
///   mode — `read("myfont.ttf", encoding: none)`. Defaults to the DejaVu
///   Sans Mono TTF bundled with this package (the WASM plugin itself
///   carries no font). Ignored with `file`, whose labels are already baked
///   into the SVG.
///
/// To add a caption (e.g. the OSM attribution), wrap the map in a `figure`
/// yourself — the `mappa-mundi render --snippet` output does exactly this:
///
/// ```typst
/// #figure(
///   map(bbox: (13.35, 52.49, 13.45, 52.53), file: "map.svg", width: 17cm),
///   caption: [© OpenStreetMap contributors, ODbL],
/// )
/// ```
///
/// This function only lays the resulting image out; it does not render.
#let map(
  file: none,
  source: none,
  center: none,
  zoom: 14,
  bbox: none,
  width: 100%,
  height: auto,
  fit: "contain",
  alt: none,
  pixel-density: auto,
  pixel-width: auto,
  pixel-height: auto,
  geojson: none,
  geojson-override-properties: false,
  geojson-stroke: default-geojson-stroke,
  geojson-stroke-width: default-geojson-stroke-width,
  geojson-fill: none,
  geojson-point-color: red,
  geojson-point-size: 12pt,
  style-toml: none,
  attribution: "© OpenStreetMap contributors, ODbL",
  label-font: none,
) = {
  assert(
    file != none or source != none,
    message: "map: `file` (rendered SVG) or `source` (.pmtiles bytes for compile-time rendering) is required",
  )
  assert(
    file == none or source == none,
    message: "map: `file` and `source` are mutually exclusive",
  )
  let data = if source != none {
    _render-wasm(source, center, zoom, bbox, width, height, pixel-density, style-toml, attribution, label-font)
  } else {
    file
  }

  if geojson == none {
    image(data, width: width, height: height, fit: fit, alt: alt)
  } else {
    // The whole branch runs in a context: with `height: auto` the overlay
    // box height is measured from the map image itself.
    context {
      let (box-w, box-h) = _resolve-box-size(width, height, data, fit, alt)
      // The viewport longitude window the map image shows, plus a locate
      // function mapping (lat, lon) to fractional canvas coordinates.
      // The viewport embedded in the SVG is authoritative: it is the
      // *resolved* one (aspect padding and margin included), so overlays
      // line up exactly. An explicit `center`/`bbox` is only honored for
      // SVGs without the embedded comment (e.g. from other tools) — for
      // mappa-mundi SVGs a raw `bbox` would never match the padded
      // viewport and would misplace every overlay.
      let embedded = _viewport-from-svg(data)
      let (v-west, v-east, locate) = if embedded != none {
        let (west, south, east, north) = embedded
        (
          west,
          east,
          (lat, lon) => _frac-bbox(lat, lon, west, south, east, north),
        )
      } else if center != none {
        let (clat, clon) = center
        // In center/zoom mode the viewport extent depends on the pixel size
        // the CLI assumed (viewBox pt at dpi) — hence pixel-size here.
        let res = pixel-size(
          width: box-w,
          height: box-h,
          pixel-density: pixel-density,
          pixel-width: pixel-width,
          pixel-height: pixel-height,
        )
        let world = 256 * calc.pow(2, zoom)
        let cx = _lon-to-world-x(clon, world)
        let half = res.width-px / 2 / world
        let half-deg = half * 360
        (
          clon - half-deg,
          clon + half-deg,
          (lat, lon) => _frac-center(lat, lon, clat, clon, zoom, res.width-px, res.height-px),
        )
      } else if bbox != none {
        let (west, south, east, north) = bbox
        (
          west,
          east,
          (lat, lon) => _frac-bbox(lat, lon, west, south, east, north),
        )
      } else {
        (none, none, none)
      }
      assert(
        locate != none,
        message: "map: `geojson` requires `center` (with `zoom`) or `bbox`",
      )
      // Placed content is drawn beneath flow content in this Typst build, so
      // the image must share the placed layer with the overlays; clipping
      // keeps out-of-viewport GeoJSON copies from spilling outside the map.
      box(width: box-w, height: box-h, clip: true)[
        #place(
          dx: 0%,
          dy: 0%,
          image(data, width: box-w, height: box-h, fit: fit, alt: alt),
        )
        #_overlay(
          geojson,
          locate,
          v-west,
          v-east,
          box-w,
          box-h,
          geojson-override-properties,
          geojson-stroke,
          geojson-stroke-width,
          geojson-fill,
          geojson-point-color,
          geojson-point-size,
        )
      ]
    }
  }
}
