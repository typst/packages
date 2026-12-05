// Web fonts as data: `@font-face` rules, metric-matched local fallbacks, preload links
// and CSS font stacks from plain dictionaries. No font is built in here; a preset
// brings its own list (`blog/theme.typ`).

#import "css.typ": css-string, css-value
#import "paths.typ": rel-href, unwrap-typ-path
#import "text.typ": short-hash

#let _face-keys = (
  "family",
  "file",
  "files",
  "cdn",
  "local",
  "weight",
  "style",
  "stretch",
  "display",
  "unicode-range",
  "preload",
  "size-adjust",
  "ascent-override",
  "descent-override",
  "line-gap-override",
  "fallback-for",
)

#let _is-absolute(url) = (
  url.starts-with("http://") or url.starts-with("https://") or url.starts-with("/") or url.starts-with("data:")
)

#let _basename(p) = str(p).split("/").last()

#let _format(url) = {
  let clean = url.split("?").first()
  if clean.ends-with(".woff2") { "woff2" } else if clean.ends-with(".woff") { "woff" } else if (
    clean.ends-with(".otf")
  ) { "opentype" } else if clean.ends-with(".ttf") { "truetype" } else { none }
}

/// The directory prefix self-hosted font files are served from, with one `/` at the end.
/// -> str | none
#let normalize-font-base(base) = {
  if base == none { return none }
  let s = str(base).trim()
  if s == "" {
    none
  } else if _is-absolute(s) {
    s.trim("/", at: end) + "/"
  } else {
    "/" + s.trim("/") + "/"
  }
}

/// Normalize a font list: every face gets `files` (an array) and all its defaults, and an
/// unknown key is an error.
/// -> array
#let normalize-faces(
  /// Face dictionaries: `family`, then `file`/`files` (`str` or `path(...)`) or `local`,
  /// and optionally `weight`, `style`, `stretch`, `display`, `unicode-range`, `preload`,
  /// `size-adjust`, `ascent-override`, `descent-override`, `line-gap-override`, `cdn` and
  /// `fallback-for`.
  /// -> array
  faces,
) = faces.map(f => {
  for k in f.keys() {
    if k not in _face-keys {
      panic("unknown font key `" + k + "`; a face takes " + _face-keys.join(", "))
    }
  }
  if "family" not in f {
    panic("a font face needs a `family`: " + repr(f))
  }
  let files = f.at("files", default: f.at("file", default: ()))
  let files = if type(files) == array { files } else { (files,) }
  let local = f.at("local", default: ())
  (
    family: f.family,
    files: files,
    cdn: f.at("cdn", default: none),
    local: if type(local) == array { local } else { (local,) },
    weight: f.at("weight", default: 400),
    style: f.at("style", default: "normal"),
    stretch: f.at("stretch", default: none),
    display: f.at("display", default: auto),
    unicode-range: f.at("unicode-range", default: none),
    preload: f.at("preload", default: false),
    size-adjust: f.at("size-adjust", default: none),
    ascent-override: f.at("ascent-override", default: none),
    descent-override: f.at("descent-override", default: none),
    line-gap-override: f.at("line-gap-override", default: none),
    fallback-for: f.at("fallback-for", default: none),
  )
})

// Where each file of a face lives. Every record is `(url, href, format, asset)`:
// `url` goes into the stylesheet, `href` into a `<link>` (relative to the bundle root
// unless absolute), `asset` is `(path, data)` for a file the bundle must emit.
#let _resolve-files(face, opts) = {
  let q(version) = if version != none and str(version) != "" { "?v=" + str(version) } else { "" }
  let base = normalize-font-base(opts.at("base", default: none))
  // A face with a `cdn` URL is one a preset brings. With neither a base nor the CDN
  // there is nowhere to load it from, so it has no source.
  let own-file = face.files.any(f => (
    type(f) == str
      and opts
        .at("files", default: ())
        .any(p => (
          _basename(unwrap-typ-path(p)) == f
        ))
  ))
  if face.cdn != none and base == none and not own-file {
    return if opts.at("cdn", default: false) {
      let url = face.cdn + q(opts.at("version", default: none))
      ((url: url, href: url, format: _format(face.cdn), asset: none),)
    } else { () }
  }
  // `font-files`: a `path(...)` whose name is that of a file of the face takes its place.
  let given = (:)
  for p in opts.at("files", default: ()) {
    if type(p) != path { panic("`font-files` takes `path(...)` values, got " + repr(p)) }
    given.insert(_basename(unwrap-typ-path(p)), p)
  }
  let files = face.files.map(f => if type(f) == str and f in given { given.at(f) } else { f })
  if face.cdn != none and files.any(f => type(f) == path) {
    face.cdn = none
  }
  files.map(f => {
    if type(f) == path {
      let data = read(f, encoding: none)
      let out = opts.at("dir", default: "fonts") + "/" + _basename(unwrap-typ-path(f))
      let v = q(short-hash(data))
      let sheet = opts.at("sheet", default: "css/style.css")
      (url: rel-href(sheet, out) + v, href: out + v, format: _format(out), asset: (path: out, data: data))
    } else {
      let url = if _is-absolute(str(f)) {
        str(f)
      } else {
        (if base != none { base } else { "/fonts/" }) + str(f) + q(opts.at("version", default: none))
      }
      (url: url, href: url, format: _format(url), asset: none)
    }
  })
}

#let _display-of(face, display) = {
  if face.display != auto {
    face.display
  } else if type(display) == dictionary {
    display.at(face.family, default: display.at("default", default: "swap"))
  } else {
    display
  }
}

#let _face-rule(face, opts) = {
  let sources = face.local.map(n => "local(" + css-string(n) + ")")
  for f in _resolve-files(face, opts) {
    let fmt = if f.format != none { " format(\"" + f.format + "\")" } else { "" }
    sources.push("url(\"" + f.url + "\")" + fmt)
  }
  if sources.len() == 0 { return none }
  // `font-weight` and `font-style` are CSS keywords/numbers, not strings: quoting them
  // is an invalid declaration the browser discards.
  let decls = (
    ("font-family", css-string(face.family)),
    ("src", sources.join(", ")),
    ("font-weight", css-value(face.weight)),
    ("font-style", face.style),
    ("font-stretch", face.stretch),
    // A `local()` face never loads, so it has nothing to display late.
    ("font-display", if face.files.len() > 0 { _display-of(face, opts.at("display", default: "swap")) }),
    (
      "unicode-range",
      if type(face.unicode-range) == array { face.unicode-range.join(", ") } else {
        face.unicode-range
      },
    ),
    ("size-adjust", face.size-adjust),
    ("ascent-override", face.ascent-override),
    ("descent-override", face.descent-override),
    ("line-gap-override", face.line-gap-override),
  )
  (
    "@font-face {\n"
      + decls.filter(((_, v)) => v != none).map(((k, v)) => "  " + k + ": " + css-value(v) + ";").join("\n")
      + "\n}"
  )
}

/// Build the `@font-face` rules for a font list. No rule takes a `local(...)` source next
/// to a downloaded file, so a stripped copy of a family installed on the reader's system
/// (Google Fonts' _STIX Two Text_ without `smcp`) never shadows the pinned files.
/// -> str
#let font-face-css(
  /// Face dictionaries (see `normalize-faces`).
  /// -> array
  faces,
  /// `base`, `version`, `cdn`, `display`, `dir`, `sheet`.
  /// -> dictionary
  opts: (:),
) = normalize-faces(faces).map(f => _face-rule(f, opts)).filter(r => r != none).join("\n\n", default: "")

/// The fonts to preload, as `(href:, type:)` records.
/// -> array
#let font-preloads(faces, opts: (:)) = {
  let also = opts.at("preload", default: ())
  let out = ()
  for f in normalize-faces(faces) {
    if f.preload or f.files.any(x => type(x) == str and x in also) {
      // Only the first format: a preload is fetched whether or not the browser needs it.
      for r in _resolve-files(f, opts).slice(0, count: calc.min(1, _resolve-files(f, opts).len())) {
        out.push((href: r.href, type: if r.format != none { "font/" + r.format } else { none }))
      }
    }
  }
  out
}

/// The font files a bundle must emit (those given as `path(...)`), as `(path:, data:)`.
/// -> array
#let font-assets(faces, opts: (:)) = {
  let out = ()
  for f in normalize-faces(faces) {
    for r in _resolve-files(f, opts) {
      if r.asset != none and not out.any(a => a.path == r.asset.path) { out.push(r.asset) }
    }
  }
  out
}

#let _generic-families = (
  "serif",
  "sans-serif",
  "monospace",
  "cursive",
  "fantasy",
  "math",
  "emoji",
  "system-ui",
  "ui-serif",
  "ui-sans-serif",
  "ui-monospace",
  "ui-rounded",
)

/// A font list for paged output: the CSS generic families left out, since Typst knows no
/// font by those names.
/// -> array
#let paged-fonts(fonts) = {
  let list = if type(fonts) == array { fonts } else { (fonts,) }
  list.filter(f => str(f) not in _generic-families)
}

/// Print a CSS font stack: the families, each followed by its metric-matched fallback, then
/// the tail. Generic families stay unquoted.
/// -> str
#let css-font-stack(
  /// Family name or names.
  /// -> str | array
  fonts,
  /// Families after the list, for HTML only.
  /// -> array
  tail: (),
  /// Faces whose `fallback-for` names a family in the list.
  /// -> array
  fallbacks: (),
) = {
  let as-list(x) = if type(x) == array { x.map(str) } else if type(x) == str { (x,) } else { () }
  let out = ()
  let push(acc, f) = if f in acc { acc } else { acc + (f,) }
  for f in as-list(fonts) {
    out = push(out, f)
    for fb in fallbacks {
      if fb.at("fallback-for", default: none) == f { out = push(out, fb.family) }
    }
  }
  for f in as-list(tail) { out = push(out, f) }
  out.map(f => if f in _generic-families { f } else { "\"" + f.replace("\"", "") + "\"" }).join(", ")
}
