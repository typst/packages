// Design tokens — the single source of truth for every template.
//
// Every template accepts `tokens: (..)`, a (partial) dictionary that is
// deep-merged over these defaults, so a document can change e.g. only
// `size: (body: 10pt)` without touching the library.

#let defaults = (
  // Base unit. All vertical rhythm is expressed in multiples of it.
  unit: 4mm,

  // Paper size: "a4" | "a5" | "a3" | "us-letter" or any Typst paper name.
  paper: "a4",
  // Page margins, deliberately asymmetric (6u / 3u): left, right, top, bottom.
  margin: (left: 24mm, right: 12mm, top: 16mm, bottom: 24mm),
  // Columns of the grid: always 12.
  columns: 12,
  // Space between the grid columns.
  gutter: 4mm,

  // Typeface: one sans-serif family, Regular + Bold only. Inter ships in
  // fonts/; no fallbacks, so a missing Inter shows as a warning instead of
  // a silent switch to another face.
  font: ("Inter",),
  // Monospace font for code, the one exception to the one family.
  mono: ("DejaVu Sans Mono",),
  // Font for equations.
  math: ("New Computer Modern Math",),
  // Cap height of the main font in em, used to hang text on the
  // baseline grid (Inter: 0.727, Helvetica: 0.717).
  cap: 0.727,

  // Four sizes, no more.
  size: (small: 7.5pt, body: 9pt, large: 13pt, display: 28pt),
  // Line pitch (baseline-to-baseline) per size, in units.
  pitch: (small: 0.875, body: 1, large: 1.5, display: 2.75),

  // Colour: black, grey, one accent. Ink: the text.
  ink: rgb("#111111"),
  // Grey: secondary text (captions, dates, notes).
  gray: rgb("#6e6e6e"),
  // Light grey of thin rules.
  rule: rgb("#c4c4c4"),
  // Tint: the faint grey of fields and boxes.
  tint: rgb("#f2f2f2"),
  // The one accent colour: rules, labels, highlights.
  accent: rgb("#e2001a"),
  // More colours by name, e.g. (green: rgb("#007a5e")), for the `fill` and
  // `color` of callout, stat, hrule and type-size. Beyond the one accent,
  // so only with strict: false.
  palette: (:),

  // Rule weights: every line in the documents uses one of these three.
  stroke: (hair: 0.5pt, regular: 0.75pt, heavy: 2pt),

  // "proportional" | "tabular" figures (tabular lines up numbers in columns).
  figures: "proportional",
  // How _text_ is set: "accent" (colour) | "bold". Never italic.
  emphasis: "accent",
  // How links look: "plain" | "accent" | "underline".
  links: "plain",
  // Bullet of unnumbered lists, in the accent colour.
  marker: "–",

  // Language (affects hyphenation, quotes, auto-generated captions).
  lang: "en",
  // Country code, e.g. "ch": Swiss quotes and numbers (1’000.50).
  region: none,
  // Break long words at the end of a line.
  hyphenate: true,

  // Logo: none | path("logo.svg") | image(..). Every template shows it in
  // its own place (letterhead, title page, …); `logo` puts it in a header
  // or footer. A template's `logo:` argument sets it for one document.
  logo: none,

  // Check the tokens against the rules (four ascending sizes, asymmetric
  // margins, known values). false turns the check off.
  strict: true,
)

// The margin as four sides: a length, or x / y / rest (as in Typst's
// page margin) become left, right, top and bottom; inside / outside count
// as left / right (a two-sided thesis mirrors them itself).
#let _margin-sides(m) = {
  if type(m) == length { return (left: m, right: m, top: m, bottom: m) }
  if type(m) != dictionary {
    panic("tokens: margin must be a length or a dictionary (left, right, top, bottom), got " + repr(m))
  }
  let order = (
    ("rest", ("left", "right", "top", "bottom")), ("x", ("left", "right")), ("y", ("top", "bottom")),
    ("inside", ("left",)), ("outside", ("right",)),
    ("left", ("left",)), ("right", ("right",)), ("top", ("top",)), ("bottom", ("bottom",)),
  )
  for key in m.keys() {
    if key not in order.map(o => o.first()) {
      panic("tokens: margin has no side " + repr(key) + "; use left, right, top and bottom (or x, y, rest)")
    }
  }
  let out = (:)
  for (key, sides) in order {
    if key in m { for side in sides { out.insert(side, m.at(key)) } }
  }
  out
}

/// Recursively merge `over` into `base`. Nested dictionaries are merged
/// key by key, every other value replaces the default.
#let merge(base, over) = {
  let out = base
  for (key, value) in over {
    if key == "margin" and "unit" in base { value = _margin-sides(value) }
    if (
      key in out and type(out.at(key)) == dictionary and type(value) == dictionary
    ) {
      out.insert(key, merge(out.at(key), value))
    } else {
      out.insert(key, value)
    }
  }
  out
}

/// Build a complete token set: `make-tokens(accent: blue, size: (body: 10pt))`.
#let make-tokens(..over) = merge(defaults, over.named())

/// Check a token set against the rules of the style. Fails with a message
/// that says what to change; `strict: false` skips it.
#let check-tokens(t) = {
  if t.at("strict", default: true) == false { return t }
  let fail(msg) = panic("tokens: " + msg + " (set tokens: (strict: false) to allow it)")
  for key in t.keys() {
    if key not in defaults {
      let near = defaults.keys().filter(k => k.first() == key.first())
      panic("tokens: there is no token " + repr(key)
        + if near.len() > 0 { "; did you mean " + near.map(repr).join(" or ") + "?" } else { "" })
    }
  }
  let keys = ("small", "body", "large", "display")
  if t.size.keys().sorted() != keys.sorted() {
    fail("four type sizes only, small, body, large and display; got " + t.size.keys().join(", "))
  }
  let s = keys.map(k => t.size.at(k))
  if not (s.at(0) < s.at(1) and s.at(1) < s.at(2) and s.at(2) < s.at(3)) {
    fail("sizes must grow from small to display, got " + s.map(repr).join(" / "))
  }
  if t.margin.at("left", default: 0pt) == t.margin.at("right", default: 0pt) {
    let mm = calc.round(t.margin.at("left", default: 0pt) / 1mm, digits: 1)
    fail("margins are asymmetric: left and right must differ, both are " + str(mm) + "mm")
  }
  if t.columns != 12 { fail("the grid has 12 columns, got " + repr(t.columns)) }
  let st = t.stroke
  if not (st.hair <= st.regular and st.regular <= st.heavy) {
    fail("stroke must grow from hair to regular to heavy")
  }
  for (key, allowed) in (
    figures: ("proportional", "tabular"),
    emphasis: ("accent", "bold"),
    links: ("plain", "accent", "underline"),
  ) {
    if t.at(key) not in allowed {
      fail(key + " must be " + allowed.map(repr).join(" or ") + ", got " + repr(t.at(key)))
    }
  }
  if t.palette.len() > 0 {
    fail("one accent colour only; the palette adds " + t.palette.keys().map(repr).join(", "))
  }
  t
}

// The kind of value each token takes. Checked even with strict: false: a
// wrong kind would only fail later, deep inside a template.
#let _check-kinds(t) = {
  let kind(key, value, kinds, example) = {
    if type(value) not in kinds {
      panic("tokens: " + key + " must be " + example + ", got " + repr(value))
    }
  }
  for key in ("unit", "gutter") { kind(key, t.at(key), (length,), "a length, e.g. 4mm") }
  kind("columns", t.columns, (int,), "a whole number")
  kind("cap", t.cap, (int, float), "a number, e.g. 0.727")
  for key in ("ink", "gray", "rule", "tint", "accent") {
    kind(key, t.at(key), (color,), "a colour, e.g. rgb(\"#e2001a\")")
  }
  kind("palette", t.palette, (dictionary,), "a dictionary, e.g. (green: rgb(\"#007a5e\"))")
  for (k, v) in t.palette {
    kind("palette." + k, v, (color,), "a colour, e.g. rgb(\"#007a5e\")")
    if k in ("ink", "gray", "rule", "tint", "accent") {
      panic("tokens: palette." + k + " is a token colour already; give the colour another name")
    }
  }
  for key in ("font", "mono", "math") { kind(key, t.at(key), (str, array), "a font name, e.g. (\"Inter\",)") }
  for (key, kinds, example, whole) in (
    ("size", (length,), "a length, e.g. 9pt", "(body: 10pt)"),
    ("pitch", (int, float), "a number of units, e.g. 1", "(body: 1)"),
    ("stroke", (length,), "a length, e.g. 0.5pt", "(hair: 0.5pt)"),
    ("margin", (length,), "a length, e.g. 24mm", "(left: 24mm)"),
  ) {
    kind(key, t.at(key), (dictionary,), "a dictionary, e.g. " + whole)
    for (k, v) in t.at(key) { kind(key + "." + k, v, kinds, example) }
  }
  kind("marker", t.marker, (str, content), "text, e.g. \"–\"")
  kind("lang", t.lang, (str,), "a language code, e.g. \"de\"")
  kind("region", t.region, (str, type(none)), "none or a country code, e.g. \"ch\"")
  kind("hyphenate", t.hyphenate, (bool, type(auto)), "true or false")
  kind("strict", t.strict, (bool,), "true or false")
}

/// Resolve the `tokens`, `accent` and `logo` arguments of a template.
#let resolve(tokens, accent: auto, logo: none) = {
  if type(tokens) != dictionary {
    panic("tokens must be a dictionary, e.g. tokens: (accent: rgb(\"#007a5e\")), got " + repr(tokens))
  }
  let t = merge(defaults, tokens)
  if accent != auto { t.insert("accent", accent) }
  if logo != none { t.insert("logo", logo) }
  _check-kinds(t)
  check-tokens(t)
}

// The active token set, written by every template on entry so that
// components used inside a document pick up the document's tokens.
#let theme = state("swiss-theme", defaults)

// ---- Derived metrics ----------------------------------------------------

/// Baseline-to-baseline distance for a size key.
#let pitch(t, key) = t.unit * t.pitch.at(key)

/// `par.leading` that yields `pitch(t, key)` with cap-height top edges.
#let leading(t, key) = pitch(t, key) - t.cap * t.size.at(key)

/// Vertical space of `n` units.
#let u(t, n) = t.unit * n

/// Gap to put between two blocks of body text so that the baseline
/// distance is exactly `(n + 1)` units: `n = 0` reads as the next line,
/// `n = 1` as one empty line.
/// - key: "body" (default) | "small" | "large" | "display". The size whose line pitch counts
#let line-gap(t, n, key: "body") = leading(t, key) + t.unit * n

/// Scale every length token by `k` (unit, gutter, margins, type sizes).
/// Used for large formats: `scale-tokens(t, 2)` turns an A4 design into A2.
#let scale-tokens(t, k) = {
  let out = t
  out.insert("unit", t.unit * k)
  out.insert("gutter", t.gutter * k)
  let m = (:)
  for (key, value) in t.margin { m.insert(key, value * k) }
  out.insert("margin", m)
  let s = (:)
  for (key, value) in t.size { s.insert(key, value * k) }
  out.insert("size", s)
  let w = (:)
  for (key, value) in t.stroke { w.insert(key, value * k) }
  out.insert("stroke", w)
  out
}
