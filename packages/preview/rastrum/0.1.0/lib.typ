// Rastrum — music engraving for Typst.
//
// Quick start:
//
//   #import "@preview/rastrum:0.1.0": score
//   #score(```rastrum
//     #key(G)
//     #time(3/4)
//     #part(violin)[ d4 g,8 a b c | d4 g, g | ]
//   ```)
//
// The engraver runs as a WebAssembly plugin and returns one SVG per system.
// Text (lyrics, chord symbols, names, tempo marks…) is typeset by Typst,
// in the document's font. The score (`text.font` and the like) and the
// `font:` argument choose another.
//
// Every engraving setting can be changed with `style:` — a dictionary with
// dotted keys (`("beams.thickness": 0.6)`) or nested groups
// (`(beams: (thickness: 0.6))`). See the style reference in the documentation.

// The plugin is loaded on first use (Typst caches it), so modules that only
// need `render-systems` work without the WebAssembly file.
#let _plugin() = plugin("rastrum.wasm")

/// Extra `text()` arguments per text role. Roles: lyric, chord, name, tempo,
/// expression (staff text), system-text, measure-number, rehearsal, tuplet, ottava, volta, label, tab (fret numbers), tuning (tuning and capo labels), fingering, pluck (right-hand fingers), string-number, position, barre, sul, line (text on lines), hand (r.h. / l.h.), harp-pedals (harp pedal changes), registration, manual and stops (organ marks), drawbars (drawbar registration numbers).
#let default-styles = (
  lyric: (:),
  chord: (weight: "regular"),
  name: (:),
  tempo: (:),
  expression: (:),
  system-text: (:),
  measure-number: (:),
  rehearsal: (:),
  ottava: (:),
  volta: (:),
  label: (:),
  tab: (:),
  tuning: (:),
  fingering: (:),
  pluck: (:),
  string-number: (:),
  position: (:),
  barre: (:),
  sul: (:),
  line: (:),
  hand: (:),
  harp-pedals: (:),
  registration: (:),
  manual: (:),
  stops: (:),
  drawbars: (:),
)

#let _to-string(source) = {
  if type(source) == str { source }
  else if type(source) == content and source.has("text") { source.text }
  else if type(source) == bytes { str(source) }
  else { panic("rastrum: expected a string or raw block, got " + str(type(source))) }
}

#let _mm(len) = if type(len) == length { str(len / 1mm) + "mm" } else { str(len) }

/// Gather every file the score includes. Typst plugins cannot read files, so
/// `loader` (usually `path => read(path)`, written in *your* file so paths
/// resolve next to it) is called for each missing include until none remain.
#let load-includes(source, loader: none, files: (:)) = {
  let src = _to-string(source)
  let files = files
  for _ in range(64) {
    let missing = json(_plugin().missing(bytes(src), bytes(json.encode(files))))
    if missing.len() == 0 { break }
    if loader == none {
      panic("rastrum: this score includes " + missing.map(m => "\"" + m + "\"").join(", ") + "; pass `loader: path => read(path)`")
    }
    for p in missing { files.insert(p, loader(p)) }
  }
  files
}

/// Run the engraver and return its raw output as a dictionary:
/// `(width, systems: ((width, height, svg, texts, staves, measures, dynamics, glyphs), ..),
///   header, parts, page, style, diagnostics)`.
///
/// - width: system width in staff spaces (overrides everything else).
/// - line-width: system width as a length; the staff size comes from the style.
/// - style: style overrides (dotted keys or nested dictionaries).
/// - transpose: "written" or "concert".
/// - parts: only engrave these parts, as a smaller full score (labels, indices or names).
/// - part: engrave the part score of the part with this label (`"violin1"`):
///   the score's `#parts[ … ]` settings apply and its cues are drawn.
/// - template: "parts" engraves the whole source with the part-score template,
///   as for a file that holds or includes the parts several players share;
///   "lead-sheet" with the lead-sheet template (concert pitch, four bars a
///   system, no instrument names); "blank" with empty staves filling the page; "score" with the score template. `none`
///   (the default): the score's own `#set layout(template: …)`, else "score".
/// - movements: in a work with movements, engrave only these, by handle
///   (`"adagio"`) or number from 1: `movements: ("adagio", 3)`.
/// - loader / files: for scores that `include` other files.
/// - name: the file name errors show for the score (`"song.ras"`); errors
///   are drawn as rustc draws them, with the line of the score and help.
/// - music-font: a SMuFL music font to draw the music in, as the font file's
///   bytes: `read("fonts/Leland.otf", encoding: none)`. `none`: Bravura. (A
///   score that names another font with `#set music(font: …)` gets a W0013
///   warning without it: see `music-font-request`.)
/// - music-font-metadata: the font's SMuFL metadata
///   (`read("fonts/leland_metadata.json")`), or `none`.
#let engrave(
  source,
  width: none,
  line-width: none,
  style: (:),
  transpose: none,
  parts: none,
  part: none,
  template: none,
  movements: none,
  loader: none,
  files: (:),
  name: none,
  music-font: none,
  music-font-metadata: none,
) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let opts = (style: style)
  if name != none { opts.insert("name", str(name)) }
  if width != none { opts.insert("width", float(width)) }
  if line-width != none { opts.insert("line-width-mm", line-width / 1mm) }
  if transpose != none { opts.insert("transpose", transpose) }
  if parts != none { opts.insert("parts", parts.map(str)) }
  if part != none { opts.insert("part", str(part)) }
  if template != none { opts.insert("template", str(template)) }
  if movements != none { opts.insert("movements", movements.map(str)) }
  if music-font != none and type(music-font) != bytes {
    panic("rastrum: `music-font` is the font file's bytes: `music-font: read(\"Leland.otf\", encoding: none)`")
  }
  let as-bytes(x) = if x == none { bytes(()) } else if type(x) == bytes { x } else { bytes(x) }
  json(_plugin().render(bytes(src), bytes(json.encode(opts)), bytes(json.encode(files)), as-bytes(music-font), as-bytes(music-font-metadata)))
}

/// The music font a score names with `#set music(font: …, metadata: …)`:
/// `(font: "fonts/Leland.otf", metadata: "")`, empty strings for Bravura.
/// Typst plugins cannot read files, so read the font yourself and pass it as
/// `music-font:`.
#let music-font-request(source, style: (:), loader: none, files: (:)) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  json(_plugin().music_font(bytes(src), bytes(json.encode((style: style))), bytes(json.encode(files))))
}

/// Diagnostics (errors and warnings) for a score, without engraving it.
#let check(source, loader: none, files: (:)) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  json(_plugin().check(bytes(src), bytes(json.encode(files))))
}

/// Labels of the parts that get a part score, in score order: every part, or
/// those named by the score's `#parts(@a, @b)[…]` blocks.
#let part-labels(source, loader: none, files: (:)) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  json(_plugin().part_scores(bytes(src), bytes(json.encode(files))))
}

/// Titles of the movements of a work, in order (`none` for a movement without
/// a name). Empty for a work without `movement` blocks.
#let movement-titles(source, loader: none, files: (:)) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  json(_plugin().movement_titles(bytes(src), bytes(json.encode(files))))
}

/// The explanation of a diagnostic code (`"E0006"`): `(code, title,
/// explanation)`; with no code, every code.
#let explain(code: "") = json(_plugin().explain(bytes(code)))

/// Every style setting with its type, default and description.
#let style-docs() = json(_plugin().style_docs())

/// Every music command with its arguments, category and description.
#let commands() = json(_plugin().commands())

/// Every element that set and show rules name, with its text roles, style
/// group, settings and default rules.
#let elements() = json(_plugin().elements())

/// Every built-in instrument.
#let instruments() = json(_plugin().instruments())

/// The font list for a text role: the fonts the score sets, or `none` for the
/// document's own font. Role `display` is the title, subtitle and movement
/// headings: `text.display-font`, or the text font when that is empty.
#let _fonts(st, role) = {
  let t = if st == none { (:) } else { st.at("text", default: (:)) }
  // The engraver's defaults, which only the `rastrum` command has with it,
  // stand for the document's font.
  let set-to(key, default) = { let f = t.at(key, default: default); if f == default { "" } else { f } }
  let special = if role == "tab" { set-to("tab-font", "Noto Sans") } else if role in ("lyric", "chord", "display") { t.at(role + "-font", default: "") } else { "" }
  let fonts = (special, set-to("font", "Noto Serif")).filter(f => f != "")
  if fonts.len() > 0 { fonts }
}

/// The `font` argument of `text()` for a role: `font` if given, else what the
/// score sets, else none, which leaves the document's font.
#let _font-args(font, st, role) = {
  let f = if font != auto { font } else { _fonts(st, role) }
  if f == none { (:) } else { (font: f) }
}

/// Music symbols in text at a size that matches the text. Noto Music draws
/// the note signs ♩ ♪ ♫ ♬ at little more than x-height, and its accidentals
/// a little short of cap height; the Musical Symbols block (𝄞, 𝅘𝅥, …) is
/// drawn on a staff one em high, the convention chord-symbol glyphs follow
/// too. So: the note signs at the size of 𝅘𝅥 (a quarter note about an em tall,
/// like a metronome mark's), and every accidental with a flat as tall as a
/// chord symbol's (its top just over cap height).
#let _music-symbols(body) = {
  // One rule for both: a second regex show rule does not reach text that
  // the first has already split.
  show regex("[\u{2669}-\u{266F}\u{1D12A}-\u{1D133}]"): it => text(size: if it.text.match(regex("[\u{2669}-\u{266C}]")) != none { 1.8em } else { 1.2em }, it)
  body
}

/// A dynamic for markup text (`#p`), from the system's `dynamics`, at the
/// score's staff space so it matches the dynamics on the staves.
#let _inline-dynamic(g, sp) = {
  // The ink may hang past the origin and the advance (the tail of a `p`):
  // place it there and keep the advance for the text after it.
  h(g.left * sp)
  // A zero-height box on the baseline, so the glyph does not change the
  // line's height (text items are placed by their baseline).
  box(width: g.ink * sp, height: 0pt, place(top + left, dy: -g.ascent * sp,
    image(bytes(g.svg), format: "svg", width: g.ink * sp, height: (g.ascent + g.descent) * sp)))
  h((g.width - g.left - g.ink) * sp)
}

// ── chord symbols ──
// A chord symbol's text is markup that calls these helpers (the engraver
// writes it). Lengths are in em of the chord symbol's size.

/// A music font glyph from the system's `glyphs`, at the size of the text
/// around it: a SMuFL font's em is four staff spaces.
#let _cs-glyph(g) = context {
  let u = text.size / 4
  h(g.left * u)
  box(width: g.ink * u, height: 0pt, place(top + left, dy: -g.ascent * u,
    image(bytes(g.svg), format: "svg", width: g.ink * u, height: (g.ascent + g.descent) * u)))
  h((g.width - g.left - g.ink) * u)
}

/// `body` at `scale`, its baseline raised by `dy` (negative: lowered).
#let _cs-raise(dy, scale, body) = context {
  let size = text.size
  box(baseline: -dy * size, text(size: scale * size, body))
}

/// Lines stacked from the top down at `scale`, `gap` apart, the lowest
/// baseline at `bottom`; aligned `left` or `center`.
#let _cs-stack(bottom, gap, scale, x-align, ..lines) = context {
  let size = text.size
  let ls = lines.pos().map(l => text(size: scale * size, l))
  let w = calc.max(..ls.map(l => measure(l).width))
  box(baseline: -bottom * size, stack(dir: ttb, spacing: gap * size, ..ls.map(l => box(width: w, align(x-align, l)))))
}

/// A parenthesis or slash stretched from `bottom` to `top`.
#let _cs-tall(c, bottom, top) = context {
  let size = text.size
  let g = text(top-edge: "bounds", bottom-edge: "bounds", c)
  let h0 = measure(g).height
  let target = (top - bottom) * size
  let f = if h0 > 0pt { target / h0 } else { 1 }
  box(baseline: -bottom * size, scale(y: f * 100%, reflow: true, g))
}

/// One part over the other, centred, with a rule of thickness `rule`
/// (none for 0), the lower part's baseline at `base`.
#let _cs-frac(rule, gap, base, upper, lower) = context {
  let size = text.size
  let w = calc.max(measure(upper).width, measure(lower).width)
  let parts = (box(width: w, align(center, upper)),)
  if rule > 0 { parts.push(line(length: w + 0.1 * size, stroke: rule * size + text.fill)) }
  parts.push(box(width: w, align(center, lower)))
  box(baseline: -base * size, stack(dir: ttb, spacing: gap * size, ..parts))
}

/// The names chord symbol markup uses, with the system's `glyphs`.
#let _chord-scope(glyphs) = (
  "cs-glyph": name => _cs-glyph(glyphs.at(name)),
  "cs-raise": _cs-raise,
  "cs-stack": _cs-stack,
  "cs-tall": _cs-tall,
  "cs-frac": _cs-frac,
)

/// Typst code for the rules a text of `role` is under: `set text(…)` for
/// each set rule on it, and each show rule on it or on text in general.
#let _rule-lines(rules, role) = {
  let lines = ()
  for r in rules {
    if r.kind == "set" {
      if "*" in r.roles or role in r.roles { lines.push("set text(" + r.body + ")") }
    } else if r.roles.len() == 0 {
      lines.push(if r.selector == "" { "show: " + r.body } else { "show " + r.selector + ": " + r.body })
    } else if role in r.roles {
      lines.push("show <rastrum-" + role + ">: " + r.body)
    }
  }
  lines
}

/// A function that shows a text of `role` under `rules` (the score's set and
/// show rules, see `scopes` in the engraving). The text is a box labelled
/// `<rastrum-ROLE>`, which the element's show rules select. Typst caches the
/// function, so it is evaluated once per scope and role.
#let _rule-fn(rules, role, scope: (:)) = {
  let lines = _rule-lines(rules, role)
  if lines.len() == 0 { return body => body }
  eval("(__body) => {\n" + lines.join("\n") + "\n[#box(__body)<rastrum-" + role + ">]\n}", scope: scope)
}

/// Show `body` as text of `role` under `rules`.
#let styled(role, body, rules, scope: (:)) = _rule-fn(rules, role, scope: scope)(body)

/// The rules of scope `i` in an engraving (none for older engravings).
#let _scope-rules(data, i) = {
  let scopes = data.at("scopes", default: ())
  if i < scopes.len() { scopes.at(i) } else { () }
}

/// Place `body` with its baseline at `y` (and its start, middle or end at
/// `x`), whatever show rules made of it: its height above the baseline is
/// measured next to a strut that hangs below it.
#let _place-baseline(x, y, anchor, body) = context {
  let deep = 1000pt
  let strut = box(width: 0pt, height: deep, baseline: deep)
  let line(b) = align(left, text(top-edge: "baseline", bottom-edge: "baseline", b))
  let above = measure(line([#body#strut])).height - deep
  let w = measure(body).width
  let dx = if anchor == "start" { x } else if anchor == "middle" { x - w / 2 } else { x - w }
  place(top + left, dx: dx, dy: y - above, line(body))
}

/// `body` in the frame `enc` (an engraving's `enclosure`): a box, or an
/// ellipse centred on the text. The stroke takes the text's colour.
#let _enclose(body, enc, sp) = context {
  let p = enc.pad.map(v => v * sp)
  let paint = text.fill
  let inset = (left: p.at(0), top: p.at(1), right: p.at(2), bottom: p.at(3))
  if enc.shape == "circle" {
    let w = measure(body).width
    box(inset: inset, {
      place(top + left, dx: w / 2 - enc.rx * sp, dy: -p.at(1), ellipse(width: 2 * enc.rx * sp, height: 2 * enc.ry * sp, stroke: enc.stroke * sp + paint))
      body
    })
  } else {
    box(inset: inset, stroke: enc.stroke * sp + paint, body)
  }
}

#let _text-item(t, sp, styles, font, st, rule-fn, dynamics: (:), glyphs: (:)) = {
  let style = if t.style == "italic" or t.style == "bold-italic" { "italic" } else { "normal" }
  let weight = if t.style == "bold" or t.style == "bold-italic" { "bold" } else { "regular" }
  let extra = styles.at(t.role, default: (:))
  let args = (size: t.size * sp, style: style, weight: weight, top-edge: "cap-height", bottom-edge: "baseline")
  args += _font-args(font, st, t.role)
  for (k, v) in extra { args.insert(k, v) }
  // Staff and system text is Typst markup, with its own `text()` arguments,
  // which win over set rules as explicit arguments do in Typst.
  let markup = t.at("markup", default: false)
  let own = t.at("args", default: "")
  let own-args = if own != "" { eval("(" + own + ",)") } else { (:) }
  let scope = (:)
  for (name, g) in dynamics { scope.insert(name, _inline-dynamic(g, sp)) }
  if t.role == "chord" { scope += _chord-scope(glyphs) }
  let inner = _music-symbols(text(..own-args, if markup { eval(t.text, mode: "markup", scope: scope) } else { t.text }))
  // A frame round the text (rehearsal marks, bar numbers) is part of it, so
  // that the element's show rules reach it.
  let enc = t.at("enclosure", default: none)
  if enc != none { inner = _enclose(inner, enc, sp) }
  // Defaults first; then the score's rules, innermost last.
  let body = text(..args, rule-fn(t.role)(inner))
  // The frame sits round the text, so the text itself stays where the
  // engraver put it.
  let shift = if enc == none { 0pt } else if t.anchor == "start" { -enc.pad.at(0) * sp } else if t.anchor == "end" { enc.pad.at(2) * sp } else { 0pt }
  _place-baseline(t.x * sp + shift, t.y * sp, t.anchor, body)
}

/// Render one engraved system as a block. `style` is the engraving's `style`
/// entry (used for fonts); `scopes` its `scopes` (the set and show rules);
/// `scope` holds Typst names the rules may use.
#let render-system(sys, staff-space: 1.75mm, styles: default-styles, font: auto, style: none, scopes: (), scope: (:)) = {
  let sp = staff-space
  let fns = (:)
  box(width: sys.width * sp, height: sys.height * sp, {
    place(top + left, image(bytes(sys.svg), format: "svg", width: sys.width * sp, height: sys.height * sp))
    for t in sys.texts {
      let i = t.at("scope", default: 0)
      let rules = if i < scopes.len() { scopes.at(i) } else { () }
      _text-item(t, sp, styles, font, style, role => _rule-fn(rules, role, scope: scope), dynamics: sys.at("dynamics", default: (:)), glyphs: sys.at("glyphs", default: (:)))
    }
  })
}

/// The staff space an engraving was made for.
#let staff-space-of(data) = data.page.staff_space_mm * 1mm

/// A header field's value as content: Typst markup.
#let _field(v, scope: (:)) = if type(v) == str { eval(v, mode: "markup", scope: scope) } else { v }

/// The heading of a movement: number and name, its own header fields, and
/// for a tacet movement the word *tacet*. `rules`: the movement's set and
/// show rules.
#let movement-heading(m, style: none, font: auto, rules: (), scope: (:)) = {
  let f = _font-args(font, style, "title")
  set text(..f)
  show: _music-symbols
  let al = if m.heading_align == "center" { center } else { left }
  let size = m.heading_size * 1pt
  let hd = m.header
  let display = _font-args(font, style, "display")
  let show-as(role, body, size) = text(size: size, ..if role in ("movement-heading", "subtitle") { display } else { f }, styled(role, body, rules, scope: scope))
  let field(k) = _field(hd.at(k), scope: scope)
  block(above: 0pt, below: 0.8em, {
    if m.tacet {
      align(al, [#show-as("movement-heading", m.heading, size) #h(0.6em) #show-as("tacet", m.tacet_text, size * 0.9)])
    } else if m.heading != "" {
      align(al, show-as("movement-heading", m.heading, size))
    }
    if "subtitle" in hd { align(al, show-as("subtitle", field("subtitle"), size * 0.8)) }
    let l = ("poet", "lyricist").filter(k => k in hd).map(k => show-as(k, field(k), size * 0.7))
    let r = ("composer", "arranger").filter(k => k in hd).map(k => show-as(k, field(k), size * 0.7))
    if l.len() + r.len() > 0 {
      grid(columns: (1fr, 1fr), align(left, l.join(linebreak())), align(right, r.join(linebreak())))
    }
    if m.tacet_list != none { align(al, show-as("tacet", m.tacet_list, size * 0.7)) }
  })
}

/// Render the systems of an engraving (as returned by `engrave`).
/// `staff-space` and `system-gap` default to the engraving's style.
///
/// In a work with movements, each movement starts with its heading
/// (`headings: false` leaves them out) and, with `page-breaks: true`, on a new
/// page where its `movements.start` setting says so.
#let render-systems(data, staff-space: auto, system-gap: auto, styles: default-styles, font: auto, page-breaks: false, headings: true, scope: (:)) = {
  let scopes = data.at("scopes", default: ())
  let sp = if staff-space == auto { staff-space-of(data) } else { staff-space }
  let gap = if system-gap == auto { data.style.page.at("system-gap") * sp } else { system-gap }
  let mvs = data.at("movements", default: ())
  let n = data.systems.len()
  let lay = data.style.at("layout", default: (:))
  if lay.at("template", default: "score") == "blank" and n >= 2 {
    // (A third system, if any, only carries the end barline: it is not shown.)
    // Empty staves: the first system, then the second repeated to fill
    // `blank-pages` pages, or `blank-systems` systems in all.
    let first = data.systems.at(0)
    let next = data.systems.at(1)
    let show-sys(sys, above) = block(breakable: false, above: above, below: 0pt,
      render-system(sys, staff-space: sp, styles: styles, font: font, style: data.style, scopes: scopes, scope: scope))
    show-sys(first, 0pt)
    let fixed = lay.at("blank-systems", default: "auto")
    context {
      let h = next.height * sp + gap
      let count = if fixed != "auto" { int(fixed) - 1 } else if page.height == auto {
        7
      } else {
        let mt = data.page.margin_top_mm * 1mm
        let mb = data.page.margin_bottom_mm * 1mm
        let here-y = here().position().y
        let on-this = calc.max(0, calc.floor((page.height - mb - here-y) / h))
        let per-page = calc.max(1, calc.floor((page.height - mt - mb + gap) / h))
        on-this + (calc.max(1, lay.at("blank-pages", default: 1)) - 1) * per-page
      }
      for _ in range(calc.max(0, count)) { show-sys(next, gap) }
    }
    return
  }
  for i in range(n + 1) {
    let starting = mvs.filter(m => m.first_system == i)
    let lead = none
    for m in starting {
      if page-breaks and m.start == "page" { pagebreak(weak: true) }
      else if page-breaks and m.start == "odd-page" { pagebreak(weak: true, to: "odd") }
      else if m.start != "none" { v(m.gap * sp, weak: true) }
      if m.systems == 0 {
        if headings { movement-heading(m, style: data.style, font: font, rules: _scope-rules(data, m.at("scope", default: 0)), scope: scope) }
      } else {
        lead = m
      }
    }
    if i < n {
      let sys = data.systems.at(i)
      block(breakable: false, above: if i == 0 or lead != none { 0pt } else { gap }, below: 0pt, {
        if lead != none and headings { movement-heading(lead, style: data.style, font: font, rules: _scope-rules(data, lead.at("scope", default: 0)), scope: scope) }
        render-system(sys, staff-space: sp, styles: styles, font: font, style: data.style, scopes: scopes, scope: scope)
      })
      for m in mvs.filter(m => m.systems > 0 and m.first_system + m.systems - 1 == i and m.attacca != none) {
        block(width: sys.width * sp, above: 0.4em, below: 0pt, align(right, text(size: 10pt, styled("tacet", m.attacca, _scope-rules(data, m.at("scope", default: 0)), scope: scope))))
      }
    }
  }
}

/// The part's name (the `instrument` header field) as a part score prints it
/// at the top left of its first page: framed, when `border` is true.
#let part-name(header, style: none, font: auto, rules: (), scope: (:), size: auto, border: true) = {
  let v = header.at("instrument", default: none)
  if v == none or v == "" { return none }
  let ts = if style == none { (:) } else { style.text }
  let size = if size == auto { ts.at("header-size", default: 11) * 1.2pt } else { size }
  let f = _font-args(font, style, "title")
  let body = text(size: size, ..f, top-edge: "cap-height", bottom-edge: "baseline", styled("part-name", _field(v, scope: scope), rules, scope: scope))
  if border { box(stroke: 0.6pt, inset: (x: 0.4em, y: 0.45em), body) } else { body }
}

#let _part-name-box(header, style, font, rules, scope, border) = part-name(header, style: style, font: font, rules: rules, scope: scope, border: border)

/// A title page: the title, subtitle and part name in the upper third, the
/// composer and the other credits under them, the copyright at the foot.
#let title-page(header, style: none, font: auto, rules: (), scope: (:), border: true) = {
  let ts = if style == none { (:) } else { style.text }
  let size(k, d) = ts.at(k, default: d) * 1pt
  let f = _font-args(font, style, "title")
  let display = _font-args(font, style, "display")
  set text(..f, top-edge: "cap-height", bottom-edge: "baseline")
  show: _music-symbols
  let get(k) = { let v = header.at(k, default: none); if v == none or v == "" { none } else { _field(v, scope: scope) } }
  let show-as(role, size) = text(size: size, ..if role in ("title", "subtitle") { display } else { f }, styled(role, get(role), rules, scope: scope))
  // Groups of lines, with the space above each group.
  let groups = ()
  if get("dedication") != none { groups.push((0pt, show-as("dedication", size("header-size", 11)))) }
  if get("title") != none { groups.push((size("title-size", 22) * 0.8, show-as("title", size("title-size", 22) * 1.4))) }
  if get("subtitle") != none { groups.push((size("subtitle-size", 14) * 0.9, show-as("subtitle", size("subtitle-size", 14) * 1.2))) }
  if get("instrument") != none { groups.push((size("title-size", 22) * 1.6, part-name(header, style: style, font: font, rules: rules, scope: scope, size: size("title-size", 22) * 0.8, border: border))) }
  let credits = ("composer", "lyricist", "poet", "arranger", "opus").filter(k => get(k) != none)
  for (i, k) in credits.enumerate() {
    groups.push((if i == 0 { size("title-size", 22) * 1.6 } else { size("header-size", 11) * 0.8 }, show-as(k, size("header-size", 11) * 1.2)))
  }
  let items = ()
  for (i, g) in groups.enumerate() {
    if i > 0 { items.push(g.at(0)) }
    items.push(g.at(1))
  }
  v(1fr)
  align(center, stack(dir: ttb, ..items))
  v(2fr)
  let c = get("copyright")
  if c != none { align(center, text(size: 8pt, styled("copyright", c, rules, scope: scope))) }
}

/// Typeset a title block from the score's header fields. Sizes come from the
/// style (`text.title-size`, `text.subtitle-size`, `text.header-size`, in pt).
/// Each field is Typst markup, shown under `rules` (the score's set and show
/// rules: `#show title: set text(…)`, `#show composer: …`).
///
/// With `part-name: true` (a part score), the `instrument` field goes at the
/// top left, level with the title, as in Dorico's part layouts; `border`
/// frames it.
#let title-block(header, style: none, font: auto, rules: (), scope: (:), part-name: false, border: true) = {
  let ts = if style == none { (:) } else { style.text }
  let size(k, d) = ts.at(k, default: d) * 1pt
  let f = _font-args(font, style, "title")
  set text(..f)
  show: _music-symbols
  let get(k) = { let v = header.at(k, default: none); if v == none or v == "" { none } else { _field(v, scope: scope) } }
  let display = _font-args(font, style, "display")
  let show-as(role, size) = text(size: size, ..if role in ("title", "subtitle") { display } else { f }, styled(role, get(role), rules, scope: scope))
  if header.keys().filter(k => k in ("title", "subtitle", "composer", "lyricist", "poet", "arranger", "opus", "dedication", "instrument")).len() == 0 { return }
  // Lines are measured from cap height to baseline, so each gap is the
  // visible space between two lines, with no paragraph spacing added.
  let items = ()
  if get("dedication") != none {
    items.push(show-as("dedication", size("header-size", 11) * 0.85))
  }
  if get("title") != none {
    if items.len() > 0 { items.push(size("title-size", 22) * 0.55) }
    items.push(show-as("title", size("title-size", 22)))
  }
  if get("subtitle") != none {
    if items.len() > 0 { items.push(size("subtitle-size", 14) * 0.85) }
    items.push(show-as("subtitle", size("subtitle-size", 14)))
  }
  let corner = if part-name and get("instrument") != none {
    _part-name-box(header, style, font, rules, scope, border)
  } else { none }
  if items.len() > 0 or corner != none {
    set text(top-edge: "cap-height", bottom-edge: "baseline")
    let middle = if items.len() > 0 { stack(dir: ttb, ..items) } else { [] }
    if corner == none {
      align(center, middle)
    } else {
      // As wide again on the right, to keep the title in the middle; on a
      // page too narrow for both, the part's name goes above the title.
      layout(size => {
        let w = measure(corner).width + 1pt
        let gap = 0.8em.to-absolute()
        if measure(middle).width + 2 * (w + gap) <= size.width {
          grid(columns: (w, 1fr, w), column-gutter: gap, align(left + top, corner), align(center, middle), [])
        } else {
          stack(dir: ttb, spacing: gap, align(left, corner), align(center, middle))
        }
      })
    }
  }
  let hs = size("header-size", 11)
  let left-col = ("lyricist", "poet").filter(k => get(k) != none).map(k => show-as(k, hs))
  if get("instrument") != none and not part-name { left-col.push(text(size: hs, style: "italic", styled("part-name", get("instrument"), rules, scope: scope))) }
  let right-col = ("composer", "arranger", "opus").filter(k => get(k) != none).map(k => show-as(k, hs))
  if left-col.len() + right-col.len() > 0 {
    v(0.4em)
    grid(columns: (1fr, 1fr),
      align(left, left-col.join(linebreak())),
      align(right, right-col.join(linebreak())),
    )
  }
  v(1.2em)
}

/// Engrave and place a score in the document, filling the available width.
///
/// - source: Rastrum source (string, raw block, or `read("file.ras")`).
/// - staff-space: distance between staff lines (rastral size); `auto` follows
///   the style (`page.staff-space`, by default chosen from the staff count).
/// - width: total width of systems; `auto` uses the available width.
/// - header: also typeset title/composer from the source's header fields.
/// - style: style overrides, e.g. `("bar-numbers.show": "all")`.
/// - loader: `path => read(path)` for scores that include other files.
/// - scope: Typst names (your own functions) that the score's show rules
///   and markup may use: `scope: (frame: frame)`.
#let score(
  source,
  staff-space: auto,
  width: auto,
  header: false,
  system-gap: auto,
  style: (:),
  styles: default-styles,
  font: auto,
  loader: none,
  files: (:),
  scope: (:),
  ..options,
) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let st = style
  if staff-space != auto { st.insert("page.staff-space", _mm(staff-space)) }
  let draw(w) = {
    let data = engrave(src, line-width: w, style: st, files: files, ..options)
    if header { title-block(data.header, style: data.style, font: font, rules: _scope-rules(data, 0), scope: scope) }
    // A single movement shows its heading only with `header: true`.
    let headings = header or data.at("movements", default: ()).len() > 1
    render-systems(data, system-gap: system-gap, styles: styles, font: font, headings: headings, scope: scope)
  }
  if width != auto {
    draw(width)
  } else {
    layout(size => {
      let w = if size.width == float.inf * 1pt { 160mm } else { size.width }
      draw(w)
    })
  }
}

/// Render ```rastrum raw blocks as scores. Use with `#show: rastrum-blocks`.
#let rastrum-blocks(body, ..args) = context {
  // Raw blocks switch to a monospace font at a smaller size; scores should use
  // the surrounding document's text style instead.
  let (size, font) = (text.size, text.font)
  let render(it) = {
    set text(size: size, font: font)
    score(it.text, ..args)
  }
  show raw.where(lang: "rastrum"): render
  show raw.where(lang: "ras"): render
  body
}

/// A paper name as Typst knows it.
#let _paper-name(p) = {
  let aliases = (letter: "us-letter", legal: "us-legal", tabloid: "us-tabloid", executive: "us-executive", b4: "iso-b4", b5: "iso-b5", a4: "a4", a3: "a3", a5: "a5")
  aliases.at(lower(p), default: lower(p))
}

/// Page setup for an engraving: paper size, margins and orientation from
/// `data.page` (which the style's `page.*` settings produce).
#let _page-args(data) = {
  let p = data.page
  (
    width: if p.width_mm == none { auto } else { p.width_mm * 1mm },
    height: if p.height_mm == none { auto } else { p.height_mm * 1mm },
    margin: (top: p.margin_top_mm * 1mm, bottom: p.margin_bottom_mm * 1mm, left: p.margin_left_mm * 1mm, right: p.margin_right_mm * 1mm),
  )
}

/// Where the music of an engraved document starts and ends, and how its
/// pages are laid out, in `context`: the page numbers (from the page
/// counter) of its first and last pages, the side its first page is on, and
/// the pages before it (a title page, or a blank page).
#let _music-pages(id, st) = {
  let marks(kind) = query(metadata).filter(m => type(m.value) == dictionary and m.value.at("rastrum-music", default: none) == (id, kind))
  let at(kind, default) = { let m = marks(kind); if m.len() == 0 { default } else { counter(page).at(m.first().location()).first() } }
  let first = at("start", 1)
  let last = at("end", first)
  let n = last - first + 1
  let p = st.page
  let side = p.at("first-side", default: "auto")
  let side = if side == "auto" { if n >= 2 and calc.even(n) { "left" } else { "right" } } else { side }
  let binding = p.at("binding", default: "none")
  let tp = p.at("title-page", default: "auto")
  let title = tp == "on" or (tp == "auto" and binding != "none" and side == "left")
  // Bound pages: odd pages are right-hand pages, so music on the left
  // follows one page (the title page, or a blank one) and music on the
  // right after a title page follows two.
  let lead = if binding == "none" { if title { 1 } else { 0 } } else if side == "left" { 1 } else if title { 2 } else { 0 }
  (first: first, last: last, side: side, binding: binding, title: title, lead: lead)
}

/// The side of page `n` (from the page counter): `"right"` or `"left"`.
#let _side(n, m) = {
  if m.binding != "none" { if calc.odd(n) { "right" } else { "left" } }
  else if calc.even(n - m.first) { m.side } else if m.side == "left" { "right" } else { "left" }
}

/// Typeset precomputed engraving data (from `engrave` or the `rastrum` CLI)
/// as a standalone document. The page comes from the engraving's style.
///
/// Part scores (`layout.template: "parts"`) follow Dorico's part layout: the
/// part's name framed at the top left of the first page and no names before
/// the systems; on the later pages a small running header with the part's
/// name and the title, and the page number in the outer top corner (the
/// right of a right-hand page, the left of a left-hand one). `page.first-side`,
/// `page.binding`, `page.title-page` and `page.gutter` say how the pages
/// face and are bound.
///
/// - id: tells the documents of one Typst file apart (see `part-scores`).
#let engraved-document(
  data,
  font: auto,
  styles: default-styles,
  system-gap: auto,
  scope: (:),
  id: 0,
) = {
  let st = data.style
  let p = st.page
  let numbers = p.at("page-numbers")
  let part = st.at("layout", default: (:)).at("template", default: "score") == "parts"
  let pos = p.at("number-position", default: "auto")
  let top-numbers = numbers and (pos == "top" or (pos == "auto" and part))
  let bottom-numbers = numbers and not top-numbers
  let rh = p.at("running-header", default: "auto")
  let running = rh == "on" or (rh == "auto" and part)
  let border = p.at("part-name-border", default: true)
  let rules = _scope-rules(data, 0)
  let field(k) = { let v = data.header.at(k, default: none); if v == none or v == "" { none } else { _field(v, scope: scope) } }
  let title = data.header.at("title", default: none)
  let hs = st.text.at("header-size", default: 11) * 1pt
  let binding = p.at("binding", default: "none")
  let gutter = data.page.at("gutter_mm", default: 0) * 1mm
  let args = _page-args(data)
  if binding != "none" {
    let m = args.margin
    args.margin = (top: m.top, bottom: m.bottom, inside: m.left + gutter, outside: m.right)
    args.insert("binding", left)
  }
  set document(title: if title == none { none } else { _field(title, scope: scope) })
  set page(
    ..args,
    header: context {
      let n = counter(page).get().first()
      let m = _music-pages(id, st)
      if n <= m.first or n > m.last { return }
      let side = _side(n, m)
      let num = if top-numbers { text(size: hs, styled("page-number", str(n), rules, scope: scope)) } else { [] }
      let words = (field("instrument"), field("title")).filter(x => x != none)
      let middle = if running and words.len() > 0 {
        text(size: hs * 0.8, styled("running-header", words.join([ – ]), rules, scope: scope))
      } else { [] }
      set text(top-edge: "cap-height", bottom-edge: "baseline")
      grid(columns: (1fr, auto, 1fr),
        align(left, if side == "left" { num }),
        align(center, middle),
        align(right, if side == "right" { num }))
    },
    footer: context {
      let n = counter(page).get().first()
      let m = _music-pages(id, st)
      if n == m.first {
        align(center, text(size: 8pt, styled("copyright", _field(data.header.at("copyright", default: ""), scope: scope), rules, scope: scope)))
      } else if bottom-numbers and n > m.first and n <= m.last {
        align(center, text(size: 9pt, styled("page-number", str(n), rules, scope: scope)))
      }
    },
  )
  set text(.._font-args(font, st, "body"), size: 10pt)
  // The pages before the music: a title page, and a blank page when the
  // music must start on a right-hand page of a bound document.
  context {
    let m = _music-pages(id, st)
    if m.lead >= 1 {
      if m.title { title-page(data.header, style: st, font: font, rules: rules, scope: scope, border: border) }
      pagebreak()
    }
    if m.lead >= 2 { pagebreak(to: "odd") }
  }
  [#metadata((rastrum-music: (id, "start")))]
  if p.at("title-block") { title-block(data.header, style: st, font: font, rules: rules, scope: scope, part-name: part, border: border) }
  render-systems(data, system-gap: system-gap, styles: styles, font: font, page-breaks: true, scope: scope)
  [#metadata((rastrum-music: (id, "end")))]
  // A booklet has a multiple of four pages; `rastrum compile` imposes them.
  if binding == "booklet" {
    context {
      let total = counter(page).get().first()
      let pad = calc.rem(4 - calc.rem(total, 4), 4)
      for _ in range(pad) { pagebreak(); box() }
    }
    // How many pages to impose, for `rastrum compile` with an installed
    // Typst, which reads it with `typst query`.
    context [#metadata(here().page()) <rastrum-booklet-pages>]
  }
}

/// A complete standalone score document: page setup, title block, systems.
/// Paper, margins and staff size follow the style (`page.size`: `"a4"` by
/// default, any paper name, `"auto"` to fit the music, or `"230mm x 305mm"`).
#let score-document(
  source,
  paper: none,
  landscape: none,
  style: (:),
  font: auto,
  loader: none,
  files: (:),
  scope: (:),
  ..options,
) = {
  let st = style
  if paper != none { st.insert("page.size", paper) }
  if landscape == true { st.insert("page.orientation", "landscape") }
  let data = engrave(source, style: st, loader: loader, files: files, ..options)
  engraved-document(data, font: font, scope: scope)
}

/// Every part score of a project in one document, each starting on a new page
/// with its own page setup, title block and page numbers.
///
/// - parts: the labels to typeset; `auto` for every part that gets a part score.
#let part-scores(
  source,
  parts: auto,
  paper: none,
  style: (:),
  font: auto,
  loader: none,
  files: (:),
  scope: (:),
  ..options,
) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let labels = if parts == auto { part-labels(src, files: files) } else { parts }
  let st = style
  if paper != none { st.insert("page.size", paper) }
  for (i, label) in labels.enumerate() {
    let data = engrave(src, part: label, style: st, files: files, ..options)
    // Each part of a bound set starts on a right-hand page of its own.
    if i > 0 and data.style.page.at("binding", default: "none") != "none" { pagebreak(weak: true, to: "odd") }
    counter(page).update(1)
    engraved-document(data, font: font, scope: scope, id: i)
  }
}

/// Impose a PDF as a saddle-stitched booklet: its pages, padded with blank
/// ones to a multiple of four, two to a sheet twice as wide, in the order
/// that folds into the book when the sheets are printed on both sides
/// (flipped on the short edge) and folded in the middle. `rastrum compile`
/// does this itself for a score with `page.binding: "booklet"` (with an
/// installed Typst, through this function); this is for a PDF written
/// another way.
///
/// - pdf: the PDF's bytes, `read("part.pdf", encoding: none)`.
/// - pages: how many pages it has.
#let booklet(pdf, pages: 1) = {
  let n = calc.ceil(pages / 4) * 4
  let pg(i) = if i < pages { image(pdf, format: "pdf", page: i + 1) } else { none }
  context {
    let size = measure(image(pdf, format: "pdf", page: 1))
    set page(width: size.width * 2, height: size.height, margin: 0pt, header: none, footer: none, numbering: none)
    for s in range(calc.quo(n, 4)) {
      for (l, r) in ((n - 1 - 2 * s, 2 * s), (2 * s + 1, n - 2 - 2 * s)) {
        if l != n - 1 or s > 0 { pagebreak(weak: true) }
        grid(columns: (size.width, size.width), rows: size.height, pg(l), pg(r))
      }
    }
  }
}
