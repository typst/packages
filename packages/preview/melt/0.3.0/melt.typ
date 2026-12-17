#import "plugin.typ": melt
#import "styles.typ": _into-styles-applier
#import "util.typ": _assert-codepoints, _assert-index, _is-valid-unicode
#import "@preview/oxifmt:1.0.0": strfmt

/// Return the names of every loaded font, sorted.
///
/// - fonts (dictionary): the handle returned by `load-fonts`
/// -> array
#let font-names(fonts) = cbor(fonts.module.font_names())

/// Load font files into the plugin's persistent linear memory and return a
/// handle to the named container of loaded fonts.
///
/// This function is impure: it performs exactly one call through typst's
/// `plugin.transition` (requires typst >= 0.13), after which typst
/// snapshots the plugin's linear memory and every function taking the
/// returned handle observes the loaded fonts. In exchange, the query
/// functions only pass small arguments instead of the whole font data on
/// every call.
///
/// Like `fonts-collection-info`, every face of a font file is loaded (the
/// bytes of a file are parsed once and shared by all of its faces), so
/// callers don't have to know the faces upfront; the query functions
/// address a face through its collection `index`. The names of the loaded
/// fonts can be queried through `font-names`.
///
/// The container can be extended by passing a handle returned by an
/// earlier call as `previous`: the new entries are appended to the
/// existing container without rebuilding it, and the returned handle
/// observes both the old and the new fonts. Nothing else can be done to
/// the container, and fonts are never compared: loading the same bytes
/// under different names is the caller's responsibility.
///
/// - fonts (dictionary): a dictionary mapping a name to the font file
///   bytes; a name must not already exist in the container (collisions are
///   reported here)
/// - previous (none, dictionary): a handle returned by an earlier call of
///   `load-fonts`, to extend its container
/// -> dictionary: a handle with the following keys:
///   - `fonts-count` (int): number of loaded font files
///   - `face-counts` (dictionary): the number of faces of every loaded font, by name
///   - `module` (module): the derived plugin module, for direct access
///
/// _NOTICE_: each distinct container keeps the loaded fonts roughly
/// twice over in typst's process: the linear-memory snapshot plus a pooled
/// warm instance, on top of the font file bytes held by the file cache. In
/// watch mode, unchanged containers and queries are served from
/// memoization and do not re-run the plugin at all.
#let load-fonts(fonts, previous: none) = {
  assert(
    type(fonts) == dictionary,
    message: "`fonts` shall be a dictionary of font name to font data.",
  )
  let existing = if previous == none {
    ()
  } else {
    assert(
      type(previous) == dictionary and previous.keys().contains("module"),
      message: "`previous` shall be a handle returned by `load-fonts`.",
    )
    font-names(previous)
  }
  let files = ()
  for name in fonts.keys() {
    if existing.contains(name) {
      panic(strfmt("a font named {:?} already exists in the container", name))
    }
    let data = fonts.at(name)
    assert(
      type(data) == bytes,
      message: "each font shall be `bytes`, find "
        + repr(data)
        + " of "
        + repr(name),
    )
    files.push((name, data))
  }

  // Chained transitions append to the container without rebuilding it.
  let base = if previous == none {
    melt
  } else {
    previous.module
  }
  let module = plugin.transition(base.load_fonts, cbor.encode(files))
  (
    fonts-count: existing.len() + fonts.len(),
    face-counts: cbor(module.face_counts()),
    module: module,
  )
}

#let _assert-name(fonts, name) = {
  assert(
    type(fonts) == dictionary and fonts.keys().contains("module"),
    message: "`fonts` shall be a handle returned by `load-fonts`.",
  )
  assert(type(name) == str, message: "`name` shall be a `str`.")
  assert(
    font-names(fonts).contains(name),
    message: strfmt("no font named {:?} in the container", name),
  )
}

/// Return a bool indicating if the font contains the given codepoint.
/// Notice that we'll not check whether provided `parsed-data` is valid.
///
/// - parsed-data (dictionary): font information from `font-info-at`
/// - codepoint (int): a valid Unicode point of character
/// -> bool
#let contains(parsed-data, codepoint) = {
  assert(
    _is-valid-unicode(codepoint),
    message: "codepoint must be a valid Unicode codepoint.",
  )
  let inside = false
  let cursor = 0
  let coverage = parsed-data.typst.info.coverage

  for run in coverage {
    if cursor <= codepoint and codepoint < cursor + run {
      return inside
    }
    cursor += run
    inside = not inside
  }
  false
}

/// Return a dictionary of information of the face at the given collection
/// `index` of the named font. Same structure as the stateless `font-info`.
///
/// - fonts (dictionary): the handle returned by `load-fonts`
/// - name (str): the name the font was loaded with
/// - index (int): the collection index of the face
/// -> dictionary
#let font-info-at(fonts, name, index: 0) = {
  _assert-index(index)
  _assert-name(fonts, name)
  cbor(fonts.module.font_info_at(
    cbor.encode(name),
    cbor.encode(index),
  ))
}

/// Return the faces of the loaded fonts whose information satisfies
/// `filter`, ordered by name and then by collection index.
///
/// Each match is a dictionary with the keys `name` (the name the font was
/// loaded with), `index` (the collection index of the face) and `info`
/// (the same dictionary as `font-info-at` returns), so the `name` and
/// `index` of a match can be passed back to the other query functions.
///
/// The `filter` shall be a pure function taking a font information
/// dictionary and returning a bool, e.g.
/// `query-fonts(fonts, info => info.typst.info.is_monospace)` or
/// `query-fonts(fonts, info => info.typst.info.family == "Monaco")`.
///
/// - fonts (dictionary): the handle returned by `load-fonts`
/// - filter (function): a pure function `info -> bool`
/// -> array
#let query-fonts(fonts, filter) = {
  assert(
    type(fonts) == dictionary and fonts.keys().contains("module"),
    message: "`fonts` shall be a handle returned by `load-fonts`.",
  )
  assert(
    type(filter) == function,
    message: "`filter` shall be a function taking a font information dictionary and returning a bool.",
  )
  let matches = ()
  for name in font-names(fonts) {
    for index in range(fonts.face-counts.at(name)) {
      let info = font-info-at(fonts, name, index: index)
      if filter(info) {
        matches.push((name: name, index: index, info: info))
      }
    }
  }
  matches
}

/// Return an array of glyph information for the given codepoints of the
/// face at the given collection `index` of the named font. Same structure
/// as the stateless `glyphs-info`.
///
/// - fonts (dictionary): the handle returned by `load-fonts`
/// - name (str): the name the font was loaded with
/// - codepoints (array): array of valid Unicode codepoints
/// - index (int): the collection index of the face
/// -> array
#let glyphs-info-at(fonts, name, codepoints, index: 0) = {
  _assert-index(index)
  _assert-codepoints(codepoints)
  _assert-name(fonts, name)
  cbor(fonts.module.glyphs_info_at(
    cbor.encode(name),
    cbor.encode(index),
    cbor.encode(codepoints),
  ))
}

/// Return an array of glyph shapes for the given codepoints of the face
/// at the given collection `index` of the named font. Same structure as
/// the stateless `glyphs-shapes`.
///
/// - fonts (dictionary): the handle returned by `load-fonts`
/// - name (str): the name the font was loaded with
/// - codepoints (array): array of valid Unicode codepoints
/// - index (int): the collection index of the face
/// - styles (auto, dictionary, function): styles to be applied to SVG template
/// -> array
#let glyphs-shapes-at(fonts, name, codepoints, index: 0, styles: auto) = {
  let styles-applier = _into-styles-applier(styles)
  _assert-index(index)
  _assert-codepoints(codepoints)
  _assert-name(fonts, name)
  cbor(fonts.module.glyphs_shapes_at(
    cbor.encode(name),
    cbor.encode(index),
    cbor.encode(codepoints),
  )).map(shape => {
    if shape == none {
      none
    } else {
      styles-applier(shape.template, shape.metrics)
    }
  })
}
