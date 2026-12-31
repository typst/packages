// Rastrum — music engraving for Typst.
//
// Quick start:
//
//   #import "@preview/rastrum:0.2.0": score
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
/// expression (staff text), system-text, measure-number, rehearsal, tuplet, ottava, volta, label, tab (fret numbers), palm-mute, let-ring, harmonic, bend and slide (playing techniques), slur-letter (H and P over tab slurs), tuning (tuning and capo labels), fingering, pluck (right-hand fingers), string-number, position, barre, sul, line (text on lines), hand (r.h. / l.h.), harp-pedals (harp pedal changes), levers (lever harp settings), registration, manual, stops and stop-jamb (organ marks), drawbars (drawbar registration numbers).
#let default-styles = (
  lyric: (:),
  chord: (weight: "regular"),
  name: (:),
  tempo: (:),
  expression: (:),
  system-text: (:),
  measure-number: (:),
  rehearsal: (:),
  tuplet: (:),
  ottava: (:),
  volta: (:),
  label: (:),
  tab: (:),
  palm-mute: (:),
  let-ring: (:),
  harmonic: (:),
  bend: (:),
  slide: (:),
  slur-letter: (:),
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
  levers: (:),
  registration: (:),
  manual: (:),
  stops: (:),
  stop-jamb: (:),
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

#let _std-names = dictionary(std).keys()

/// What the plugin needs to know of this Typst to find mistakes in a score's
/// markup, `text()` arguments and show rules, and report them where they are
/// written: a package cannot catch the errors of `eval`. `scope`: the names
/// rules and header fields may use (`none`: not known); `header`: whether the
/// header fields are typeset.
#let _typst-host(scope: none, header: true) = {
  let v = sys.version
  (version: (v.major, v.minor, v.patch), names: _std-names, scope: if scope != none { scope.keys() }, header: header)
}

/// The plugin's arguments for `engrave`, whose options these are.
/// `text-extents`: the room texts take as Typst measured it, by key;
/// `measure-all`: ask for every text to measure (see `engrave-measured`);
/// `typst-host`: see `_typst-host`;
/// `document-fonts`: leave the fonts the score does not set empty, for the
/// document's own (see `_fonts`).
#let _engrave-args(  source,
  width: none,
  line-width: none,
  style: (:),
  transpose: none,
  parts: none,
  part: none,
  template: none,
  layout: none,
  movements: none,
  loader: none,
  files: (:),
  name: none,
  music-font: none,
  music-font-metadata: none,
  text-extents: (:),
  measure-all: false,
  typst-host: _typst-host(),
  document-fonts: false,
) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let opts = (style: style, typst: typst-host)
  if name != none { opts.insert("name", str(name)) }
  if width != none { opts.insert("width", float(width)) }
  if line-width != none { opts.insert("line-width-mm", line-width / 1mm) }
  if transpose != none { opts.insert("transpose", transpose) }
  if parts != none { opts.insert("parts", parts.map(str)) }
  if part != none { opts.insert("part", str(part)) }
  if template != none { opts.insert("template", str(template)) }
  if layout != none { opts.insert("layout", layout) }
  if movements != none { opts.insert("movements", movements.map(str)) }
  if text-extents.len() > 0 { opts.insert("text-extents", text-extents) }
  if document-fonts { opts.insert("document-fonts", true) }
  if measure-all { opts.insert("measure-all", true) }
  if music-font != none and type(music-font) != bytes {
    panic("rastrum: `music-font` is the font file's bytes: `music-font: read(\"Leland.otf\", encoding: none)`")
  }
  let as-bytes(x) = if x == none { bytes(()) } else if type(x) == bytes { x } else { bytes(x) }
  (bytes(src), bytes(json.encode(opts)), bytes(json.encode(files)), as-bytes(music-font), as-bytes(music-font-metadata))
}

/// Notes in an engraving's style whether its fonts are the document's, for
/// `_fonts`.
#let _mark-fonts(data, document-fonts) = {
  data.style.text.insert("document-fonts", document-fonts)
  data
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
///   the score's `#set part(…)` settings apply and its cues are drawn.
/// - template: "parts" engraves the whole source with the part-score template,
///   as for a file that holds or includes the parts several players share;
///   "lead-sheet" with the lead-sheet template (concert pitch, four bars a
///   system, no instrument names); "blank" with empty staves filling the page; "score" with the score template. `none`
///   (the default): the score's own `#set layout(template: …)`, else "score".
/// - layout: a layout of the project's `rastrum.toml`:
///   `toml("rastrum.toml").layouts.flutes`. It says which parts to engrave and
///   how, so leave out `parts`, `part` and `template`. Its cues read any part of
///   the score, shown or not.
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
///
/// The engraver estimates how large texts are; `engrave-measured` engraves with
/// their real widths and heights.
#let engrave(source, document-fonts: true, ..options) = {
  _mark-fonts(json(_plugin().render(.._engrave-args(source, document-fonts: document-fonts, ..options))), document-fonts)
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
/// `scope` as `score` takes it, for a score whose Typst code uses names of
/// yours.
#let check(source, scope: none, loader: none, files: (:)) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  json(_plugin().check(bytes(src), bytes(json.encode(files)), bytes(json.encode((typst: _typst-host(scope: scope))))))
}

/// Engrave as `engrave` does, but report instead of failing: `(ok, text)`,
/// whether the score engraved and its errors or warnings drawn as the
/// command line draws them (`""` when there are none). Takes `engrave`'s
/// options, and `scope` as `check` does.
#let diagnose(source, scope: none, style: (:), part: none, template: none, layout: none, loader: none, files: (:), name: none) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let opts = (style: style, typst: _typst-host(scope: scope))
  if name != none { opts.insert("name", str(name)) }
  if part != none { opts.insert("part", str(part)) }
  if template != none { opts.insert("template", str(template)) }
  if layout != none { opts.insert("layout", layout) }
  json(_plugin().diagnose(bytes(src), bytes(json.encode(opts)), bytes(json.encode(files))))
}

/// The score as MusicXML 4.0, for notation programs and players: a list of
/// `(movement, handle, title, xml)`, one entry for each movement, or a single
/// one for a work without movements (its `movement`, `handle` and `title` are
/// `none`). `xml` is the text of the file. Takes `engrave`'s options: `part`
/// for a part score, `transpose: "concert"`, …
#let musicxml(source, ..options) = json(_plugin().musicxml(.._engrave-args(source, ..options))).files

/// The score as MIDI files, as it sounds: a list of `(movement, handle,
/// title, bytes)`, with entries as `musicxml` has them. `bytes` is the
/// content of the file. Takes `engrave`'s options.
#let midi(source, ..options) = json(_plugin().midi(.._engrave-args(source, ..options))).files.map(f => f + (bytes: bytes(f.bytes)))

/// A MusicXML (plain or compressed) or MIDI file as Rastrum source: `(source,
/// notes)`, `notes` a list of what of the file the source does not have.
/// `data` is the file's content: `read("song.mxl", encoding: none)`.
#let import-score(data) = json(_plugin().import_score(bytes(data)))

/// Labels of the parts that get a part score, in score order: every part, or
/// those named by the score's `#set part(@a, @b, …)` rules.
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

/// Every built-in instrument, with its transposition as a table shows it
/// (`transposition`: `"—"`, `"− M2"`, `"+ 8ve"`).
#let instruments() = json(_plugin().instruments())

/// The header fields `#set info(…)` takes (`title`, `composer`, …).
#let info-fields() = json(_plugin().info_fields())

/// Every paper size `page.size` names: `(name, width, height)`, in mm.
#let papers() = json(_plugin().papers())

/// Every built-in tuning preset: `(family, name, strings, instruments)`.
#let tunings() = json(_plugin().tunings())

/// The engraver's version, as a string.
#let version() = str(_plugin().version())

/// The font list for a text role, from the engraved style, or `none` for the
/// document's own font. Role `display` is the title, subtitle and movement
/// headings: `text.display-font`, or the text font when that is empty.
///
/// Engravings of the `rastrum` command always name a font, and end the list
/// with the Noto fonts it has with it: Noto Music comes last, for the music
/// symbols of Unicode (♩ ♪ ♭ ♮ ♯, 𝄞, …) that the text fonts lack. A document
/// may not have them, and Typst warns of fonts it cannot find.
#let _fonts(st, role) = {
  let t = if st == none { (:) } else { st.at("text", default: (:)) }
  let base = t.at("font", default: "")
  let special = if role in ("lyric", "chord", "numeral", "tab", "display") { t.at(role + "-font", default: "") } else { "" }
  if t.at("document-fonts", default: st == none) {
    let fonts = (special, base).filter(f => f != "")
    return if fonts.len() > 0 { fonts }
  }
  let first = if special != "" { special } else { base }
  if role == "tab" {
    (first, "Noto Sans", base, "Noto Serif", "Noto Music")
  } else {
    (first, base, "Noto Serif", "Noto Sans", "Noto Music")
  }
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
/// around it, and in its colour: a SMuFL font's em is four staff spaces.
#let _cs-glyph(g) = context {
  let u = text.size / 4
  let svg = if type(text.fill) == std.color {
    g.svg.replace("fill=\"#000\"", "fill=\"" + text.fill.to-hex() + "\"", count: 1)
  } else { g.svg }
  h(g.left * u)
  box(width: g.ink * u, height: 0pt, place(top + left, dy: -g.ascent * u,
    image(bytes(svg), format: "svg", width: g.ink * u, height: (g.ascent + g.descent) * u)))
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

#let _evaluate(code, ..args) = eval(code, ..args)

/// What evaluates the code of a block of Typst written in folder `dir` of the
/// score. Paths in code that `eval` runs are relative to the file that calls
/// `eval`, so a document hands in its own, `(code, ..args) => eval(code, ..args)`;
/// `rastrum` hands in one for each folder, by name.
#let _evaluator(evaluate, dir) = {
  if evaluate == none { _evaluate } else if type(evaluate) == dictionary { evaluate.at(dir, default: _evaluate) } else { evaluate }
}

/// `scope` with what the score's ```` ```typst ```` blocks define (`#let` and
/// `#import`), for the score's markup, header fields and rules. `data` is an
/// engraving.
#let typst-scope(data, scope: (:), evaluate: none) = {
  for b in data.at("typst", default: ()) {
    if "defs" in b { scope += _evaluator(evaluate, b.dir)(b.defs, scope: scope) }
  }
  scope
}

/// Whether content breaks pages, outside `context` and `layout`.
#let _breaks-pages(it) = {
  if type(it) != content { return false }
  if it.func() in (pagebreak, page) { return true }
  if it.has("children") { it.children.any(_breaks-pages) } else if it.has("child") { _breaks-pages(it.child) } else { false }
}

/// The content of the score's ```` ```typst ```` blocks, in order: `place`
/// (`"before"` the heading of `movement`, at its `"start"` or its `"end"`; a
/// score without movements has `none`), the `body`, and whether it breaks
/// `pages`. Unless the score is on pages of its own (`paged`), none does.
#let _typst-blocks(data, scope, evaluate, paged: true) = {
  let sp = data.page.staff_space_mm * 1mm
  let out = ()
  for b in data.at("typst", default: ()) {
    let run = _evaluator(evaluate, b.dir)
    if "place" in b {
      let names = (:)
      for (name, g) in b.at("dynamics", default: (:)) { names.insert(name, _inline-dynamic(g, sp)) }
      if not paged {
        names.insert("page", (..args) => args.pos().at(0, default: none))
        names.insert("pagebreak", (..args) => parbreak())
      }
      let body = run(if paged { b.code } else { b.at("flow", default: b.code) }, mode: "markup", scope: names + scope)
      out.push((place: b.place, movement: b.at("movement", default: none), pages: paged and (b.pages or _breaks-pages(body)), body: { show: _music-symbols; body }))
    }
    if "defs" in b { scope += run(b.defs, scope: scope) }
  }
  out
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

/// `body` on a line that adds no height of its own.
#let _on-baseline(body) = align(left, text(top-edge: "baseline", bottom-edge: "baseline", body))

/// How far `body` reaches "above" or "below" its baseline: measured next to a
/// strut that hangs below the baseline, or stands on it. Call in `context`.
#let _reach(body, side) = {
  let far = 1000pt
  let strut = box(width: 0pt, height: far, baseline: if side == "above" { far } else { 0pt })
  measure(_on-baseline([#body#strut])).height - far
}

/// Place `body` with its baseline at `y` (and its start, middle or end at
/// `x`), whatever show rules made of it: its height above the baseline is
/// measured next to a strut that hangs below it.
#let _place-baseline(x, y, anchor, body) = context {
  let line(b) = _on-baseline(b)
  let above = _reach(body, "above")
  let w = measure(body).width
  let dx = if anchor == "start" { x } else if anchor == "middle" { x - w / 2 } else { x - w }
  place(top + left, dx: dx, dy: y - above, line(body))
}

/// `body` drawn from here with its baseline `dy` lower, taking no room.
#let _cs-under(dy, body) = context box(width: 0pt, height: 0pt, _place-baseline(0pt, dy * text.size, "start", box(width: measure(body).width + 1pt, body)))

/// The names chord symbol markup uses, with the system's `glyphs`.
#let _chord-scope(glyphs) = (
  "cs-glyph": name => _cs-glyph(glyphs.at(name)),
  "cs-raise": _cs-raise,
  "cs-stack": _cs-stack,
  "cs-tall": _cs-tall,
  "cs-frac": _cs-frac,
  "cs-under": _cs-under,
)

/// `body` in the frame `enc` (an engraving's `enclosure`): a box, or an
/// ellipse centred on the text, enlarged for letters that a rule made larger.
/// The stroke takes the text's colour.
#let _enclose(body, enc, sp) = context {
  let p = enc.pad.map(v => v * sp)
  let paint = text.fill
  if enc.shape == "circle" {
    let (width: w, height: cap) = measure(body)
    // The cap height the engraver drew the circle for; fonts differ a little.
    let k = cap / ((enc.cy + enc.ry - enc.pad.at(1)) * sp)
    if k < 1.1 { k = 1 }
    let (ry, cy) = (enc.ry * k * sp, enc.cy * k * sp)
    let rx = calc.max(ry, w / 2 + p.at(0))
    let top-pad = cy + ry - cap
    box(inset: (x: rx - w / 2, top: top-pad, bottom: ry - cy), {
      place(top + left, dx: w / 2 - rx, dy: -top-pad, ellipse(width: 2 * rx, height: 2 * ry, stroke: enc.stroke * sp + paint))
      body
    })
  } else {
    let inset = (left: p.at(0), top: p.at(1), right: p.at(2), bottom: p.at(3))
    box(inset: inset, stroke: enc.stroke * sp + paint, body)
  }
}

/// `body` in the colour and opacity that the text `t` is adjusted to
/// (`#text(color: red, opacity: 50%)[dolce]`), which win over the rules.
#let _tinted(body, t) = {
  let color = t.at("color", default: none)
  let opacity = t.at("opacity", default: none)
  if color == none and opacity == none { return body }
  context {
    let fill = if color != none { rgb(color) } else { text.fill }
    if opacity != none and type(fill) == std.color { fill = fill.transparentize((1 - opacity) * 100%) }
    text(fill: fill, body)
  }
}

/// Place what `f(x, y)` places at (`x`, `y`), transformed about that point by
/// the matrix `m`, `(a, b, c, d)` as in SVG.
#let _place-transformed(x, y, m, f) = {
  let (a, b, c, d) = m
  // As a slant after a scaling, then a turn.
  let sx = calc.sqrt(a * a + b * b)
  let sy = (a * d - b * c) / sx
  let slant = calc.atan((a * c + b * d) / (sx * sy))
  // The box is only a corner to transform about, wide enough for any text.
  let body = box(width: 5000pt, height: 5000pt, f(0pt, 0pt))
  let at = (origin: top + left)
  place(top + left, dx: x, dy: y, rotate(calc.atan2(a, b), ..at, skew(ax: slant, ..at, scale(x: sx * 100%, y: sy * 100%, ..at, body))))
}

/// A line of text set flush right, adjusted by `fx` about the end of its
/// baseline. It keeps its place.
#let _adjusted-line(line, fx, sp) = {
  hide(line)
  if fx.at("opacity", default: 1) > 0 {
    let put(x, y) = _place-baseline(x, y, "end", _tinted(line, fx))
    place(bottom + right, box(width: 0pt, height: 0pt, _place-transformed(fx.dx * sp, fx.dy * sp, fx.at("transform", default: (1, 0, 0, 1)), put)))
  }
}

/// A text of an engraving as it is typeset: its font and style, the score's
/// rules, and its frame. `bottom-edge` is that of `text()`, for measuring.
#let _text-body(t, sp, styles, font, st, rule-fn, dynamics: (:), glyphs: (:), scope: (:), bottom-edge: "baseline") = {
  let style = if t.style == "italic" or t.style == "bold-italic" { "italic" } else { "normal" }
  let weight = if t.style == "bold" or t.style == "bold-italic" { "bold" } else { "regular" }
  let extra = styles.at(t.role, default: (:))
  let args = (size: t.size * sp, style: style, weight: weight, top-edge: "cap-height", bottom-edge: bottom-edge)
  args += _font-args(font, st, t.role)
  for (k, v) in extra { args.insert(k, v) }
  // Staff and system text is Typst markup, with its own `text()` arguments,
  // which win over set rules as explicit arguments do in Typst.
  let markup = t.at("markup", default: false)
  let own = t.at("args", default: "")
  let own-args = if own != "" { eval("(" + own + ",)", scope: scope) } else { (:) }
  let names = (:)
  for (name, g) in dynamics { names.insert(name, _inline-dynamic(g, sp)) }
  names += scope
  if t.role in ("chord", "numeral", "figured-bass") { names += _chord-scope(glyphs) }
  let inner = _music-symbols(text(..own-args, if markup { eval(t.text, mode: "markup", scope: names) } else { t.text }))
  // A frame round the text (rehearsal marks, bar numbers) is part of it, so
  // that the element's show rules reach it.
  let enc = t.at("enclosure", default: none)
  if enc != none { inner = _enclose(inner, enc, sp) }
  inner = _tinted(inner, t)
  // Defaults first; then the score's rules, innermost last.
  let body = text(..args, rule-fn(t.role)(inner))
  // The lines of a registration, which rules can set apart. In a box, since
  // paragraph settings would part it from the text it is measured next to.
  if t.role == "registration" { box({ set par(leading: 0.5em); body }) } else { body }
}

#let _text-item(t, sp, ..options) = {
  let body = _text-body(t, sp, ..options)
  let enc = t.at("enclosure", default: none)
  // The frame sits round the text, so the text itself stays where the
  // engraver put it.
  let shift = if enc == none { 0pt } else if t.anchor == "start" { -enc.pad.at(0) * sp } else if t.anchor == "end" { enc.pad.at(2) * sp } else { 0pt }
  let put(x, y) = _place-baseline(x + shift, y, t.anchor, body)
  let m = t.at("transform", default: none)
  if m == none { put(t.x * sp, t.y * sp) } else { _place-transformed(t.x * sp, t.y * sp, m, put) }
}

/// The system `sys` with its staves `by` staff spaces farther apart, or closer
/// where `by` is negative (-1: as close as they may be): the numbers that its
/// `spread` entry lists change in the SVG, and the texts move with their staves.
#let _spread-system(sys, by) = {
  let old = bytes(sys.svg)
  let pieces = ()
  let at = 0
  let (weight, rise) = if by < 0 { (sys.spread.close, "close") } else { (sys.spread.weight, "rise") }
  for (from, to, v, ..rates) in sys.spread.edits {
    let rate = rates.at(if by < 0 { 1 } else { 0 })
    pieces.push(str(old.slice(at, from)))
    // (Typst writes a minus sign, SVG reads a hyphen.)
    pieces.push(str(calc.round(v + rate * by, digits: 3)).replace("\u{2212}", "-"))
    at = to
  }
  pieces.push(str(old.slice(at)))
  sys + (
    height: sys.height + weight * by,
    svg: pieces.join(),
    texts: sys.texts.map(t => t + (y: t.y + t.at(rise, default: 0) * by)),
  )
}

/// Render one engraved system as a block. `style` is the engraving's `style`
/// entry (used for fonts); `scopes` its `scopes` (the set and show rules);
/// `scope` holds Typst names the rules may use.
///
/// `spread` moves the staves of a system that has a `spread` entry apart, by
/// that many staff spaces between two parts; below 0 it closes them up, at -1
/// as far as they may.
#let render-system(sys, staff-space: 1.75mm, styles: default-styles, font: auto, style: none, scopes: (), scope: (:), spread: 0) = {
  let sp = staff-space
  if spread != 0 and "spread" in sys { sys = _spread-system(sys, spread) }
  let fns = (:)
  box(width: sys.width * sp, height: sys.height * sp, {
    place(top + left, image(bytes(sys.svg), format: "svg", width: sys.width * sp, height: sys.height * sp))
    for t in sys.texts {
      let i = t.at("scope", default: 0)
      let rules = if i < scopes.len() { scopes.at(i) } else { () }
      _text-item(t, sp, styles, font, style, role => _rule-fn(rules, role, scope: scope), dynamics: sys.at("dynamics", default: (:)), glyphs: sys.at("glyphs", default: (:)), scope: scope)
    }
  })
}

/// Whether a block of Typst comes before the title: it is above all the music
/// and has pages of its own.
#let _is-front(b) = b.pages and b.place != "end" and (b.movement == none or (b.place == "before" and b.movement == 1))

/// The room that the texts the engraver asks for take, by key: `(width, above,
/// below)` in staff spaces, the last two from the baseline. `req` is what the
/// plugin's `texts` returns. They are typeset just as `render-system` does.
/// Call in `context`.
#let measure-texts(req, styles: default-styles, font: auto, scope: (:), evaluate: none) = {
  let scope = typst-scope(req, scope: scope, evaluate: evaluate)
  let sp = req.staff_space_mm * 1mm
  let extents = (:)
  for t in req.texts {
    let rules = req.scopes.at(t.scope, default: ())
    let typeset(edge) = _text-body(t, sp, styles, font, req.style, role => _rule-fn(rules, role, scope: scope), dynamics: req.dynamics, scope: scope, bottom-edge: edge)
    let body = typeset("baseline")
    // The engraver counts 0.75 em above the baseline and 0.25 em below it for
    // a line of text, a little more than Noto Serif's capitals (0.714 em) and
    // less than its descenders (0.293 em).
    let above = _reach(body, "above") / sp + 0.036 * t.size
    // What hangs below the baseline (a frame's inset, more lines), and what
    // the descenders add to it.
    let low = _reach(body, "below") / sp
    let descent = _reach(typeset("descender"), "below") / sp - low - 0.043 * t.size
    // Descenders fit in a frame's inset, but hang below a last line. (In an
    // enclosure of the engraver's they are inside it.)
    let below = if low > t.size or t.at("framed", default: false) { low + 0.25 * t.size } else { calc.max(low, descent) }
    extents.insert(t.key, (measure(body).width / sp, above, below))
  }
  extents
}

/// Engrave as `engrave` does, with the real widths and heights of staff and
/// system text: Typst measures them under the score's rules, so they neither
/// collide nor leave gaps, whatever the font, size, frame or markup. Takes
/// `engrave`'s options, and the `styles`, `font` and `scope` the engraving
/// will be rendered with. With `header: false`, mistakes in the header fields
/// are no errors, for a layout that leaves them out. Call in `context`.
#let engrave-measured(source, styles: default-styles, font: auto, scope: (:), evaluate: none, loader: none, files: (:), header: true, document-fonts: true, ..options) = {
  let src = _to-string(source)
  let host = _typst-host(scope: scope, header: header)
  let files = load-includes(src, loader: loader, files: files)
  // With fonts or styles of the document's own, no estimate holds.
  let all = font != auto or styles != default-styles
  let req = _mark-fonts(json(_plugin().texts(.._engrave-args(src, files: files, measure-all: all, typst-host: host, document-fonts: document-fonts, ..options))), document-fonts)
  let extents = measure-texts(req, styles: styles, font: font, scope: scope, evaluate: evaluate)
  engrave(src, files: files, text-extents: extents, typst-host: host, document-fonts: document-fonts, ..options)
}

/// The staff space an engraving was made for.
#let staff-space-of(data) = data.page.staff_space_mm * 1mm

/// A header field's value as content: Typst markup.
#let _field(v, scope: (:)) = if type(v) == str { eval(v, mode: "markup", scope: scope) } else { v }

/// The texts of a movement's heading: its `lines`, from top to bottom, the
/// credits at its left and right, which go before line `credits-at`.
#let _heading-parts(m, style, font, rules, scope) = {
  let f = _font-args(font, style, "title")
  let display = _font-args(font, style, "display")
  let size = m.heading_size * 1pt
  let hd = m.header
  let show-as(role, body, size) = {
    show: _music-symbols
    text(size: size, ..if role in ("movement-heading", "subtitle") { display } else { f }, styled(role, body, rules, scope: scope))
  }
  let field(k) = _field(hd.at(k), scope: scope)
  let side(..keys) = keys.pos().filter(k => k in hd).map(k => show-as(k, field(k), size * 0.7))
  let lines = ()
  if m.tacet {
    lines.push([#show-as("movement-heading", m.heading, size) #h(0.6em) #show-as("tacet", m.tacet_text, size * 0.9)])
  } else if m.heading != "" {
    lines.push(show-as("movement-heading", m.heading, size))
  }
  if "subtitle" in hd { lines.push(show-as("subtitle", field("subtitle"), size * 0.8)) }
  let credits-at = lines.len()
  if m.tacet_list != none { lines.push(show-as("tacet", m.tacet_list, size * 0.7)) }
  (lines: lines, credits-at: credits-at, left: side("poet", "lyricist"), right: side("composer", "arranger"))
}

/// The width a heading's texts need to stay on their lines. Call in `context`.
#let _heading-width(parts) = {
  let wide(it) = measure(it).width
  let sides = (parts.left, parts.right).filter(c => c.len() > 0).map(c => wide(c.join(linebreak())))
  let row = if sides.len() == 2 { 2 * calc.max(..sides) + 1em.to-absolute() } else { sides.at(0, default: 0pt) }
  // (A hair more than measured, so that nothing wraps by rounding.)
  calc.max(row, ..parts.lines.map(wide)) + 0.1pt
}

/// The heading of a movement: number and name, its own header fields, and
/// for a tacet movement the word *tacet*. `rules`: the movement's set and
/// show rules.
///
/// The heading fills the width it is given. Where there is none, on a page
/// with `width: auto`, `fit` is a function that returns its width; by default
/// it is as wide as its text.
#let movement-heading(m, style: none, font: auto, rules: (), scope: (:), fit: none) = {
  let al = if m.heading_align == "center" { center } else { left }
  let parts = _heading-parts(m, style, font, rules, scope)
  block(above: 0pt, below: 0.8em, layout(size => {
    let width = if size.width != float.inf * 1pt { size.width } else if fit != none { fit() } else { _heading-width(parts) }
    block(width: width, {
      let credits = (
        ..if parts.left.len() > 0 { (align(left, parts.left.join(linebreak())),) },
        ..if parts.right.len() > 0 { (align(right, parts.right.join(linebreak())),) },
      )
      for l in parts.lines.slice(0, parts.credits-at) { align(al, l) }
      // One side alone has the whole width.
      if credits.len() > 0 { grid(columns: credits.map(_ => 1fr), ..credits) }
      for l in parts.lines.slice(parts.credits-at) { align(al, l) }
    })
  }))
}

/// What `_page-fit` reads of an engraving, to use in content that is laid out
/// again when anything it uses changes: of the systems, only their widths.
#let _sizes-only(data) = (
  page: data.page,
  style: data.style,
  scopes: data.at("scopes", default: ()),
  movements: data.at("movements", default: ()),
  systems: data.systems.map(s => (width: s.width)),
  texts: data.at("texts", default: ()),
)

/// The widths of the contents of a page that fits the music, for the page
/// with the heading of movement `m` (by default the first page): at least
/// `min`, the widest system's or heading's, and at most `max`, the longest
/// line's. Call in `context`.
#let _page-fit(data, m: none, page-breaks: true, headings: true, font: auto, scope: (:)) = {
  let sp = staff-space-of(data)
  let mvs = data.at("movements", default: ())
  let new-page(m) = page-breaks and m.start in ("page", "odd-page")
  // The movements on the page, and the systems from its start to the next's.
  let at = if m == none { 0 } else { mvs.position(x => x.number == m.number) }
  let from = at
  while from > 0 and not new-page(mvs.at(from)) { from -= 1 }
  let to = at + 1
  while to < mvs.len() and not new-page(mvs.at(to)) { to += 1 }
  let first = if from == 0 { 0 } else { mvs.at(from).first_system }
  let last = if to < mvs.len() { mvs.at(to).first_system } else { data.systems.len() }
  let widest = calc.max(0pt, ..data.systems.slice(first, last).map(s => s.width * sp))
  // The blocks of Typst on it.
  let numbers = mvs.slice(calc.min(from, mvs.len()), calc.min(to, mvs.len())).map(m => m.number)
  let texts = data.at("texts", default: ()).filter(b => b.movement == none or b.movement in numbers)
  let own = if headings {
    mvs.slice(from, calc.min(to, mvs.len())).map(m => _heading-width(_heading-parts(m, data.style, font, _scope-rules(data, m.at("scope", default: 0)), scope)))
  } else { () }
  let max = calc.max(widest, calc.min(170mm, data.page.line_width * sp))
  let texts = texts.map(b => measure(b.body).width + 0.1pt)
  (min: calc.min(calc.max(widest, ..own, ..texts), max), max: max, first: from == 0)
}

/// A system divider, midway in the space `above` the system it is placed in.
/// Left out when the system above is on another page or in another column.
#let _system-divider(d, sp, above, width, side, outset) = place(top + left, context {
  let last = query(selector(<rastrum-system>).before(here())).at(-1, default: none)
  if last != none {
    let (a, b) = (last.location().position(), here().position())
    if a.page != b.page or a.x != b.x { return }
  }
  let above = if type(above) == function { above() } else { above }
  let h = (d.ascent + d.descent) * sp
  let w = d.ink * sp
  let mark(x) = place(top + left, dx: x, dy: -(above + h) / 2, image(bytes(d.svg), format: "svg", width: w, height: h))
  if side != "right" { mark(-outset) }
  if side != "left" { mark(width + outset - w) }
})

/// Where the systems of an engraving go on pages `avail` high: for each slot
/// (a system, with its heading if it has one, or a heading alone) whether it
/// starts a page, the space above it, and how far its staves move apart (`by`,
/// between two parts).
///
/// Pages are filled from the top with the least space between systems. If the
/// last one would then hold next to nothing, the systems before it move a
/// little closer to take it in, where that is enough. And if a page that
/// another follows would be less than `sparse` full, the systems are shared out
/// anew, so that all pages are about as full: some get fewer, and on others
/// the staves close up to take in one more (`by` is then below 0, the share of
/// the room they can give up, `close`). A page at least `fill`
/// full is then spread out to the bottom margin (Gould, p. 488; Ross,
/// p. A-5), and so is any page before the last. The room goes between the
/// staves of its systems, up to `spread`, and more of it between the systems,
/// first where they seem closest: what counts
/// is the white between the music, not between the farthest notes. A page
/// less full keeps the spacing of the page before it, if that is wider. The
/// white grows to `most`; what is left then stays at the bottom.
///
/// Lengths are in pt. A slot has its height `h`, the least `gap` above it and
/// the `floor` that may not go below, `more` room it should have than other
/// slots, the `weight` of the gaps between its staves (0 for one staff), how
/// much lower it is with them closed up (`close`), the
/// `air` inside its edges, whether it starts a `new-page`, and
/// whether it stays with the `next`.
#let _page-plan(slots, avail, fill: 0.6, sparse: 0.6, most: float.inf, spread: 0) = {
  // Fill the pages of slots `a` to `b`, with the gaps `k` times as large.
  let pages(a, b, k) = {
    let least(i) = calc.max(slots.at(i).floor, slots.at(i).gap * k)
    let out = ()
    let from = a
    while from < b {
      let y = slots.at(from).h
      let to = from + 1
      while to < b {
        let more = least(to) + slots.at(to).h
        if y + more > avail + 0.01 { break }
        y += more
        to += 1
      }
      if to < b {
        let end = to
        while end > from + 1 and slots.at(end - 1).next { end -= 1 }
        // (All of them kept together: too much for a page.)
        if not slots.at(end - 1).next {
          while to > end { to -= 1; y -= least(to) + slots.at(to).h }
        }
      }
      out.push((from: from, to: to, used: y, closer: 0, gaps: range(from + 1, to).map(least)))
      from = to
    }
    out
  }
  // The pages of slots `a` to `b` that leave the least room, where a page left
  // half empty is worse than several a little emptier than they need to be.
  let shared(a, b) = {
    let least(i) = calc.max(slots.at(i).floor, slots.at(i).gap)
    // The best way to put the slots from each one on, from the last back.
    let best = ((cost: 0, pages: ()),)
    for from in range(a, b).rev() {
      let found = none
      let y = 0
      let room = 0
      for to in range(from + 1, b + 1) {
        let s = slots.at(to - 1)
        y += s.h + if to > from + 1 { least(to - 1) } else { 0 }
        room += s.close
        // (A little less than the page, so that rounding never moves a system
        // to the next.)
        let over = if y <= avail + 0.01 { 0 } else { y - avail + 0.05 }
        if over > room and to > from + 1 { break }
        let closer = if over > 0 and over <= room { over / room } else { 0 }
        let left = calc.max(0, 1 - y / avail)
        let cost = calc.pow(left, 3) + 0.05 * calc.pow(closer, 2) + if s.next and to < b { 10 } else { 0 }
        let rest = best.at(b - to)
        if found == none or cost + rest.cost < found.cost {
          let page = (from: from, to: to, used: calc.min(y, y - over), closer: closer, gaps: range(from + 1, to).map(least))
          found = (cost: cost + rest.cost, pages: (page,) + rest.pages)
        }
      }
      best.push(found)
    }
    best.last().pages
  }
  let plan = ()
  let before = none
  let a = 0
  while a < slots.len() {
    let b = a + 1
    while b < slots.len() and not slots.at(b).new-page { b += 1 }
    let ps = pages(a, b, 1)
    if ps.len() > 1 and ps.last().used < avail * 0.25 {
      for k in (0.9, 0.8, 0.7) {
        let closer = pages(a, b, k)
        if closer.len() < ps.len() { ps = closer; break }
      }
    }
    if ps.slice(0, -1).any(p => p.used < avail * sparse) {
      let even = shared(a, b)
      if even.len() <= ps.len() { ps = even }
    }
    for (k, p) in ps.enumerate() {
      if p.closer > 0 {
        plan.push((new-page: p.from > 0, gap: 0, fills: false, by: -p.closer))
        for g in p.gaps { plan.push((new-page: false, gap: g, fills: false, by: -p.closer)) }
        continue
      }
      let left = avail - p.used
      // The white between slots i - 1 and i, beyond the gap itself.
      let white = range(p.from + 1, p.to).map(i => slots.at(i - 1).air.at(1) + slots.at(i).air.at(0) - slots.at(i).more)
      let gaps = p.gaps.zip(white)
      let weight = slots.slice(p.from, p.to).map(s => s.weight).sum()
      // Staves move apart by `by`, the systems by more: by 2.5 times that,
      // from where the closest two seem to be.
      let least = calc.min(..gaps.map(((g, w)) => g + w), float.inf)
      let level-of(by) = if gaps.len() == 0 { 0 } else { least + 2.5 * by }
      let at(level) = gaps.map(((g, w)) => calc.max(g, level - w))
      let taken(by) = at(calc.min(level-of(by), most)).sum(default: 0) + weight * calc.min(by, spread)
      let room = p.gaps.sum(default: 0) + left - if weight > 0 { 0.05 } else { 0 }
      let hi = 2 * calc.max(left, 0) + calc.max(0, ..gaps.map(((g, w)) => g + w))
      // A page that another follows is as full as it gets.
      let full = left > 0 and (k + 1 < ps.len() or p.used >= avail * fill)
      let fills = full and taken(hi) > room
      let lo = 0
      if left > 0 {
        for _ in range(40) {
          let mid = (lo + hi) / 2
          if taken(mid) > room { hi = mid } else { lo = mid }
        }
      }
      // (No more room between the staves where that would not fill the page.)
      let (level, by) = if left <= 0 { (least, 0) } else if fills { (level-of(lo), lo) } else if full {
        (most, if before == none { 0 } else { before.at(1) })
      } else if before == none { (least, 0) } else { before }
      let (level, by) = (calc.min(level, most, level-of(lo)), calc.min(by, spread, lo))
      plan.push((new-page: p.from > 0, gap: 0, fills: false, by: by))
      for g in if gaps.len() == 0 { () } else { at(level) } { plan.push((new-page: false, gap: g, fills: fills, by: by)) }
      if fills or (full and gaps.len() > 0) { before = (level, by) }
    }
    a = b
  }
  plan
}

/// Render the systems of an engraving (as returned by `engrave`).
/// `staff-space` and `system-gap` default to the engraving's style.
///
/// In a work with movements, each movement starts with its heading
/// (`headings: false` leaves them out) and, with `page-breaks: true`, on a new
/// page where its `movements.start` setting says so.
///
/// `page-breaks: true`, for an engraving that has pages of its own, also moves
/// the systems of each page apart to fill it (`page.justify`). With `split: true`
/// too, on a page of fixed height, it returns the music of each page in an
/// array, for a host that makes the pages itself; call it in `context`. `id`
/// tells the engravings of one file apart.
///
/// Between two systems on a page goes a divider, where the score's
/// `system-dividers` settings ask for one; `divider-outset` is how far it
/// reaches out from the systems into the margins.
///
/// On a page with `width: auto`, headings are as wide as the page's music, or
/// as `title`, the title block above the music, if that is wider.
#let render-systems(data, staff-space: auto, system-gap: auto, styles: default-styles, font: auto, page-breaks: false, headings: true, scope: (:), evaluate: none, divider-outset: 0pt, title: none, split: false, id: 0) = {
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
  // The score's blocks of Typst. Those that break pages can do so only in a
  // document of the score's own, on pages of a given width.
  let paged = page-breaks and not split and data.page.width_mm != none
  let texts = _typst-blocks(data, scope, evaluate, paged: paged).map(b => {
    // (Those of a function it calls.)
    if not paged { b.body = { show pagebreak: none; b.body } }
    b
  })
  // (`engraved-document` puts these before the title.)
  if paged { texts = texts.filter(b => not _is-front(b)) }
  let scope = typst-scope(data, scope: scope, evaluate: evaluate)
  let texts-at(place, m) = texts.filter(b => b.place == place and b.movement == if m == none { none } else { m.number })
  let sizes = _sizes-only(data + (texts: texts))
  // A block of Typst, as wide as the page or, on one that fits its contents, as
  // the music and the headings.
  let text-block(b) = if b.pages { b.body } else if data.page.width_mm != none or not page-breaks {
    block(width: 100%, above: 0pt, below: 0pt, b.body)
  } else {
    let m = mvs.find(m => m.number == b.movement)
    context {
      let sizes = sizes + (page: sizes.page + (staff_space_mm: sp.to-absolute() / 1mm))
      let fit = _page-fit(sizes, m: m, page-breaks: page-breaks, font: font, scope: scope)
      let width = if fit.first and title != none { calc.max(fit.min, measure(title).width) } else { fit.min }
      block(width: width, above: 0pt, below: 0pt, b.body)
    }
  }
  let heading(m) = movement-heading(m, style: data.style, font: font, rules: _scope-rules(data, m.at("scope", default: 0)), scope: scope, fit: () => {
    let sizes = sizes + (page: sizes.page + (staff_space_mm: sp.to-absolute() / 1mm))
    let page = _page-fit(sizes, m: m, page-breaks: page-breaks, font: font, scope: scope)
    if page.first and title != none { calc.max(page.min, measure(title).width) } else { page.min }
  })
  let marked = data.systems.any(s => "divider" in s)
  let attacca(m) = {
    let line = styled("tacet", m.attacca, _scope-rules(data, m.at("scope", default: 0)), scope: scope)
    let fx = m.at("attacca_fx", default: none)
    block(width: data.systems.at(m.first_system + m.systems - 1).width * sp, above: 0.4em, below: 0pt, align(right, text(size: 10pt, if fx == none { line } else { _adjusted-line(line, fx, sp) })))
  }
  let ends(i) = mvs.filter(m => m.systems > 0 and m.first_system + m.systems - 1 == i and m.attacca != none)
  // Room for the divider's strokes between the systems.
  let divider-room(d) = if d != none and system-gap == auto { (d.ascent + d.descent + 1) * sp } else { 0pt }
  let system(i, above, lead, divider, slot: none, by: 0) = {
    let sys = data.systems.at(i)
    // A system that ends inside a bar stays on the page of the next (parts).
    block(breakable: false, sticky: sys.at("keep_with_next", default: false), above: if type(above) == function { 0pt } else { above }, below: 0pt, {
      slot
      if divider != none { _system-divider(divider, sp, above, sys.width * sp, data.style.system-dividers.side, divider-outset) }
      if marked { place(top + left, [#metadata(none) <rastrum-system>]) }
      if lead != none and headings { heading(lead) }
      let draw(by) = render-system(sys, staff-space: sp, styles: styles, font: font, style: data.style, scopes: scopes, scope: scope, spread: by)
      if type(by) == function { context draw(by()) } else { draw(by) }
    })
    for m in ends(i) { attacca(m) }
  }
  let justify = data.style.page.at("justify", default: "none")
  if page-breaks and justify != "none" and data.page.height_mm != none {
    // What goes on the pages, in order, and the space each takes.
    let items = ()
    let texted(b, new, space) = {
      let last = items.at(-1, default: none)
      let after-pages = last != none and last.text != none and last.text.pages
      (system: none, lead: none, text: b, new: if new == none and (b.pages or after-pages) { "page" } else { new }, gap: space, divider: none)
    }
    for i in range(n + 1) {
      let new = none
      let space = gap
      let lead = none
      // What ends here.
      for b in mvs.filter(m => m.systems > 0 and m.first_system + m.systems == i).map(m => texts-at("end", m)).flatten() { items.push(texted(b, none, gap)) }
      if mvs.len() == 0 and i in (0, n) {
        for b in texts-at(if i == 0 { "start" } else { "end" }, none) { items.push(texted(b, none, gap)) }
      }
      for m in mvs.filter(m => m.first_system == i) {
        if m.start in ("page", "odd-page") { new = m.start } else { space = if m.start == "none" { 0pt } else { m.gap * sp } }
        for b in texts-at("before", m) {
          items.push(texted(b, new, space))
          new = none
          space = m.gap * sp
        }
        let under = texts-at("start", m)
        if m.systems != 0 and under.len() == 0 { lead = m } else {
          if headings {
            items.push((system: none, lead: m, text: none, new: new, gap: space, divider: none))
            new = none
            space = gap
          }
          for b in under + if m.systems == 0 { texts-at("end", m) } else { () } {
            items.push(texted(b, new, space))
            new = none
            space = gap
          }
        }
      }
      if i < n {
        let after-text = items.len() > 0 and items.last().system == none
        let divider = if i == 0 or lead != none or after-text { none } else { data.systems.at(i).at("divider", default: none) }
        items.push((system: i, lead: lead, text: none, new: new, gap: space, divider: divider))
      }
    }
    // Pages of Typst that follow each other are one item: nothing may stand
    // between them, not even a mark, or it would get a page.
    items = items.fold((), (out, it) => {
      let last = out.at(-1, default: none)
      if last != none and last.text != none and last.text.pages and it.text != none and it.text.pages {
        let (a, b) = (last.text.body, it.text.body)
        out.last().text.body = { a; pagebreak(weak: true); b }
        out
      } else { (..out, it) }
    })
    // What follows pages of Typst starts a new one.
    for i in range(1, items.len()) {
      if items.at(i).new == none and items.at(i - 1).text != none and items.at(i - 1).text.pages { items.at(i).new = "page" }
    }
    let p = data.page
    let width = (p.width_mm - p.margin_left_mm - p.margin_right_mm - p.at("gutter_mm", default: 0)) * 1mm
    let pt(l) = l.to-absolute() / 1pt
    // The space item `i` takes, for `_page-plan`, but for what has to be
    // measured: that is content, in `parts` (and `tails`, set 0.4em apart).
    let unmeasured(i, it) = {
      let sys = if it.system == none { none } else { data.systems.at(it.system) }
      let head = it.lead != none and headings
      let tail = if sys == none { () } else { ends(it.system) }
      let high = if sys == none { 0 } else { sys.height }
      let air = if sys == none { (0, 0) } else { sys.at("air", default: (0, 0)) }
      (
        parts: (
          ..if i == 0 and title != none { (title,) },
          ..if it.text != none and not it.text.pages { (text-block(it.text),) },
          ..if head { ({ heading(it.lead); if sys != none { box(width: 1pt, height: high * sp) } },) },
        ),
        tails: tail.map(attacca),
        h: if head { 0pt } else { high * sp },
        weight: if sys != none and "spread" in sys { sys.spread.weight } else { 0 },
        close: if sys != none and "spread" in sys { sys.spread.close * sp } else { 0pt },
        gap: it.gap,
        floor: divider-room(it.divider),
        more: if it.lead != none { it.gap - gap } else { 0pt },
        air: (if head { 0pt } else { air.at(0) * sp }, if tail.len() > 0 { 0pt } else { air.at(1) * sp }),
        new-page: it.new != none,
        next: if sys == none { head and not it.lead.tacet } else { sys.at("keep_with_next", default: false) },
        text: it.text != none,
      )
    }
    // Call in `context`.
    let measured(u) = {
      let high(it) = pt(measure(it, width: width).height)
      (
        h: pt(u.h) + u.parts.map(high).sum(default: 0) + u.tails.map(t => high(t) + pt(0.4em)).sum(default: 0),
        weight: u.weight,
        close: pt(u.close),
        gap: calc.max(pt(u.gap), pt(u.floor)),
        floor: pt(u.floor),
        more: calc.max(0, pt(u.more)),
        air: u.air.map(pt),
        new-page: u.new-page,
        next: u.next,
        text: u.text,
      )
    }
    let avail = (p.height_mm - p.margin_top_mm - p.margin_bottom_mm) * 1mm / 1pt
    let fill = if justify == "all" { 0 } else { data.style.page.at("justify-fill") }
    let sparse = data.style.page.at("justify-fill")
    let most = data.style.page.at("max-system-gap") * sp
    let spread = data.style.page.at("max-staff-spread") * sp
    let plan(slots) = {
      // A text longer than a page runs over the pages from a new one on, and
      // so does what follows it.
      for i in range(slots.len()) {
        if slots.at(i).text and slots.at(i).h > avail {
          slots.at(i).h = avail
          slots.at(i).new-page = i > 0
          if i + 1 < slots.len() { slots.at(i + 1).new-page = true }
        }
      }
      let (most, spread) = if justify == "all" { (float.inf, float.inf) } else { (pt(most), pt(spread)) }
      _page-plan(slots, avail, fill: fill, sparse: sparse, most: most, spread: spread)
    }
    // How far the staves of a system move, for `render-system`.
    let staves(place) = if place.by < 0 { place.by } else { place.by * 1pt / sp.to-absolute() }
    let space(place) = if place.fills {
      // Most of it is a fraction of what is left, so that rounding never
      // moves a system to the next page.
      v(place.gap * 0.5pt)
      v(place.gap * 1fr)
    } else if place.gap > 0 { v(place.gap * 1pt) }
    let music(it, above, slot: none, by: 0) = if it.text != none {
      slot
      text-block(it.text)
    } else if it.system == none {
      block(above: 0pt, below: 0pt, { slot; heading(it.lead) })
    } else { system(it.system, above, it.lead, it.divider, slot: slot, by: by) }
    if split {
      let out = ([],)
      for (i, (it, place)) in items.zip(plan(items.enumerate().map(((i, it)) => measured(unmeasured(i, it))))).enumerate() {
        if place.new-page { out.push([]) }
        out.last() += space(place) + music(it, place.gap * 1pt, by: staves(place))
      }
      return out
    }
    // Typst keeps what it calls back (`context`) on the page it is written on.
    // So that an edit leaves the other pages as they were, none of it may hold
    // the whole engraving, or even the whole plan: each item leaves its own
    // measure where it stands, and the space above each is worked out from
    // what all of them left.
    for (i, it) in items.enumerate() {
      let u = unmeasured(i, it)
      let first = (new-page: u.new-page, gap: u.gap)
      let new = it.new
      let here-plan() = {
        // This engraving's: from the last first item before here to the next.
        let of(q) = query(q).map(m => m.value).filter(v => v.id == id)
        let start = of(selector(<rastrum-slot>).before(here())).rev().position(v => v.i == 0)
        let slots = if start == none { () } else {
          let all = of(<rastrum-slot>)
          let from = of(selector(<rastrum-slot>).before(here())).len() - 1 - start
          let len = all.slice(from + 1).position(v => v.i == 0)
          all.slice(from, if len == none { none } else { from + 1 + len }).map(v => v.slot)
        }
        // (Nothing is known yet the first time Typst lays the document out.)
        if i < slots.len() { plan(slots).at(i) } else { (new-page: first.new-page, gap: pt(first.gap), fills: false, by: 0) }
      }
      let slot = place(top + left, context [#metadata((id: id, i: i, slot: measured(u))) <rastrum-slot>])
      // (On the page before pages of Typst.)
      let ahead = i > 0 and it.text != none and it.text.pages
      if ahead { slot }
      if i > 0 { context {
        let place = here-plan()
        if place.new-page { if new == "odd-page" { pagebreak(weak: true, to: "odd") } else { pagebreak(weak: true) } } else { space(place) }
      } }
      let by = if u.weight > 0 { () => staves(here-plan()) } else { 0 }
      music(it, () => here-plan().gap * 1pt, by: by, slot: if not ahead { slot })
    }
    return
  }
  // Blocks of Typst, with a gap round them.
  let show-texts(bs, before: gap, after: gap) = for (k, b) in bs.enumerate() {
    if b.pages { pagebreak(weak: true) } else { v(if k == 0 { before } else { gap }, weak: true) }
    text-block(b)
    if b.pages { pagebreak(weak: true) } else { v(if k + 1 == bs.len() { after } else { gap }, weak: true) }
  }
  for i in range(n + 1) {
    let starting = mvs.filter(m => m.first_system == i)
    let lead = none
    let texted = false
    for m in mvs.filter(m => m.systems > 0 and m.first_system + m.systems == i) { show-texts(texts-at("end", m)) }
    if mvs.len() == 0 and i in (0, n) {
      let bs = texts-at(if i == 0 { "start" } else { "end" }, none)
      texted = bs.len() > 0
      show-texts(bs)
    }
    for m in starting {
      if page-breaks and m.start == "page" { pagebreak(weak: true) }
      else if page-breaks and m.start == "odd-page" { pagebreak(weak: true, to: "odd") }
      else if m.start != "none" { v(m.gap * sp, weak: true) }
      show-texts(texts-at("before", m), before: m.gap * sp, after: m.gap * sp)
      let under = texts-at("start", m)
      if m.systems == 0 or under.len() > 0 {
        if headings { heading(m) }
        show-texts(under + if m.systems == 0 { texts-at("end", m) } else { () })
        texted = under.len() > 0
      } else {
        lead = m
      }
    }
    if i < n {
      let divider = if i == 0 or lead != none or texted { none } else { data.systems.at(i).at("divider", default: none) }
      let above = if i == 0 or lead != none or texted { 0pt } else { calc.max(gap, divider-room(divider)) }
      system(i, above, lead, divider)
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
///
/// The block fills the width it is given. Where there is none, on a page with
/// `width: auto`, `fit: (min: 80mm, max: 170mm)` makes it as wide as its text
/// within those limits (or a function that returns them, called in `context`).
#let title-block(header, style: none, font: auto, rules: (), scope: (:), part-name: false, border: true, fit: none) = {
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
  let middle = if items.len() > 0 { stack(dir: ttb, ..items) } else { [] }
  let hs = size("header-size", 11)
  let left-col = ("lyricist", "poet").filter(k => get(k) != none).map(k => show-as(k, hs))
  if get("instrument") != none and not part-name { left-col.push(show-as("instrument", hs)) }
  let right-col = ("composer", "arranger", "opus").filter(k => get(k) != none).map(k => show-as(k, hs))
  let credits = (left-col, right-col).filter(c => c.len() > 0)

  let body = {
    if items.len() > 0 or corner != none {
      set text(top-edge: "cap-height", bottom-edge: "baseline")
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
    if credits.len() > 0 {
      v(0.4em)
      // One side alone has the whole width.
      grid(columns: credits.map(_ => 1fr),
        ..if left-col.len() > 0 { (align(left, left-col.join(linebreak())),) },
        ..if right-col.len() > 0 { (align(right, right-col.join(linebreak())),) },
      )
    }
    v(1.2em)
  }
  if fit == none { return body }
  // A page that fits the music has no width to align against: give the block
  // the width of the music, or its own if it is wider.
  context {
    let fit = if type(fit) == function { fit() } else { fit }
    let wide(it) = measure(it).width
    let sides = credits.map(c => wide(c.join(linebreak())))
    let row = if sides.len() == 2 { 2 * calc.max(..sides) + 1em.to-absolute() } else { sides.at(0, default: 0pt) }
    // (A hair more than measured, so that nothing wraps by rounding.)
    let own = calc.max(wide(middle), if corner == none { 0pt } else { wide(corner) }, row) + 0.1pt
    block(width: calc.min(calc.max(own, fit.min), fit.max), above: 0pt, below: 0pt, body)
  }
}

/// The widths a title block may take over an engraving on a page that fits
/// the music (`title-block`'s `fit`): at least the widest system's or that of
/// a heading on the first page, at most the longest line's. `none` when the
/// page has a width.
#let _title-fit(data, font: auto, scope: (:)) = {
  if data.page.width_mm != none { return none }
  let data = _sizes-only(data)
  () => {
    let all = _page-fit(data, page-breaks: false, headings: false)
    let first = _page-fit(data, font: font, scope: scope)
    (min: calc.max(all.min, first.min), max: all.max)
  }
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
/// - evaluate: `(code, ..args) => eval(code, ..args)`, for a score whose
///   ```` ```typst ```` blocks name files (`image("…")`, `#import "…"`): Typst
///   looks for them from the document this function is written in.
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
  evaluate: none,
  ..options,
) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let st = style
  if staff-space != auto { st.insert("page.staff-space", _mm(staff-space)) }
  let draw(w) = {
    let data = engrave-measured(src, line-width: w, style: st, files: files, styles: styles, font: font, scope: scope, evaluate: evaluate, header: header, ..options)
    let own = scope
    let scope = typst-scope(data, scope: scope, evaluate: evaluate)
    if header { title-block(data.header, style: data.style, font: font, rules: _scope-rules(data, 0), scope: scope) }
    // A single movement shows its heading only with `header: true`.
    let headings = header or data.at("movements", default: ()).len() > 1
    render-systems(data, system-gap: system-gap, styles: styles, font: font, headings: headings, scope: own, evaluate: evaluate)
  }
  if width != auto {
    context draw(width)
  } else {
    layout(size => {
      let w = if size.width == float.inf * 1pt { 160mm } else { size.width }
      draw(w)
    })
  }
}

/// Rastrum's grammar for Typst's syntax highlighting, as bytes:
/// `#set raw(syntaxes: rastrum.syntax())` highlights ```` ```ras ```` and
/// ```` ```rastrum ```` blocks shown as code. Generated from the editors'
/// TextMate grammar.
#let syntax() = read("rastrum.sublime-syntax", encoding: none)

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
  evaluate: none,
  id: 0,
) = {
  // The score's blocks of Typst: what they define, and their pages before the
  // title.
  let own = scope
  let texts = _typst-blocks(data, own, evaluate, paged: data.page.width_mm != none)
  let front = texts.filter(_is-front)
  let scope = typst-scope(data, scope: own, evaluate: evaluate)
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
  // Content that Typst calls back (`context`, `layout`) is laid out again
  // when anything it uses changes. So none here may use `data`, which holds
  // every system: least of all the header and footer, which go into the
  // page's styles and so into the layout of every block on every page.
  let fields = data.header
  let field(k) = { let v = fields.at(k, default: none); if v == none or v == "" { none } else { _field(v, scope: scope) } }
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
        align(center, text(size: 8pt, styled("copyright", _field(fields.at("copyright", default: ""), scope: scope), rules, scope: scope)))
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
      if m.title { title-page(fields, style: st, font: font, rules: rules, scope: scope, border: border) }
      pagebreak()
    }
    if front.len() > 0 { return }
    if m.lead >= 2 { pagebreak(to: "odd") }
  }
  if front.len() > 0 {
    for b in front {
      pagebreak(weak: true)
      b.body
    }
    // Bound music starts on the side it is laid out for.
    context {
      let m = _music-pages(id, st)
      pagebreak(weak: true, to: if m.binding == "none" { none } else if m.side == "left" { "even" } else { "odd" })
    }
  }
  [#metadata((rastrum-music: (id, "start")))]
  let title-block = if p.at("title-block") { title-block(fields, style: st, font: font, rules: rules, scope: scope, part-name: part, border: border, fit: _title-fit(data + (texts: if data.page.width_mm == none { texts } else { () }), font: font, scope: scope)) }
  title-block
  // Dividers reach halfway into the margin (Gould, p. 521).
  let side-margins = _page-args(data).margin
  let outset = calc.min(side-margins.left, side-margins.right) / 2
  render-systems(data, system-gap: system-gap, styles: styles, font: font, page-breaks: true, scope: own, evaluate: evaluate, divider-outset: outset, title: title-block, id: id)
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
/// Paper, margins and staff size follow the style (`page.size`: `"auto"` by
/// default, which fits the page to the music, with narrow margins; any paper
/// name; or `"230mm x 305mm"`).
#let score-document(
  source,
  paper: none,
  landscape: none,
  style: (:),
  font: auto,
  loader: none,
  files: (:),
  scope: (:),
  evaluate: none,
  ..options,
) = {
  let st = style
  if paper != none { st.insert("page.size", paper) }
  if landscape == true { st.insert("page.orientation", "landscape") }
  let files = load-includes(source, loader: loader, files: files)
  context engraved-document(engrave-measured(source, style: st, files: files, font: font, scope: scope, evaluate: evaluate, ..options), font: font, scope: scope, evaluate: evaluate)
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
  evaluate: none,
  ..options,
) = {
  let src = _to-string(source)
  let files = load-includes(src, loader: loader, files: files)
  let labels = if parts == auto { part-labels(src, files: files) } else { parts }
  let st = style
  if paper != none { st.insert("page.size", paper) }
  for (i, label) in labels.enumerate() {
    context {
      let data = engrave-measured(src, part: label, style: st, files: files, font: font, scope: scope, evaluate: evaluate, ..options)
      // Each part of a bound set starts on a right-hand page of its own.
      if i > 0 and data.style.page.at("binding", default: "none") != "none" { pagebreak(weak: true, to: "odd") }
      counter(page).update(1)
      engraved-document(data, font: font, scope: scope, evaluate: evaluate, id: i)
    }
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
