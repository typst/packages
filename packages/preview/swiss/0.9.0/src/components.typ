// Shared building blocks used by all templates. Every component reads the
// active tokens from `theme`, so it matches the surrounding document.

#import "tokens.typ": theme, pitch, leading, u, line-gap
#import "grid.typ": span-row-with, preview-grid
#import "i18n.typ": str-for

// ---- Checks for settings ---------------------------------------------------

/// Stop with a clear message when a choice setting has an unknown value:
/// `one-of("thesis", "footnotes", footnotes, ("margin", "page"))`.
#let one-of(who, name, value, allowed) = {
  if value not in allowed {
    let names = allowed.map(repr)
    let list = if names.len() > 1 { names.slice(0, -1).join(", ") + " or " + names.last() } else { names.first() }
    panic(who + ": " + name + " must be " + list + ", got " + repr(value))
  }
}

/// Stop unless each setting is true or false:
/// `check-flags("report", (toc: toc, two-sided: two-sided))`.
#let check-flags(who, flags) = for (name, value) in flags { one-of(who, name, value, (true, false)) }

/// The colour a `fill` or `color` setting names: a token colour ("accent",
/// "ink", "gray", "rule", "tint"), a name from the palette, or one of those
/// colours as a value (t.accent). Any other colour only with strict: false.
#let colour-of(t, who, name, value) = {
  let named = (accent: t.accent, ink: t.ink, gray: t.gray, rule: t.rule, tint: t.tint) + t.palette
  let names = named.keys().map(repr)
  let list = names.slice(0, -1).join(", ") + " or " + names.last()
  if type(value) == str {
    if value not in named { panic(who + ": " + name + " must be " + list + ", got " + repr(value)) }
    named.at(value)
  } else if type(value) == color {
    if value not in named.values() and t.strict {
      panic(who + ": " + name + " must be a colour of the tokens, " + list + ", got " + repr(value)
        + "; add more colours with tokens: (strict: false, palette: (name: rgb(..)))")
    }
    value
  } else {
    panic(who + ": " + name + " must be " + list + ", got " + repr(value))
  }
}

/// A list setting as an array: none gives (), one name or text gives
/// (it,), an array stays; anything else stops with an example.
#let as-list(who, name, value) = {
  if value == none { () }
  else if type(value) == array { value }
  else if type(value) in (str, content) { (value,) }
  else { panic(who + ": " + name + " must be a list, e.g. (\"one\", \"two\"), got " + repr(value)) }
}

// ---- Typography -----------------------------------------------------------

/// Text in one of the four token sizes, with matching leading.
///   #type-size("small")[Caption text]
#let type-size-with(t, key, weight: "regular", fill: auto, body) = {
  set text(
    size: t.size.at(key),
    weight: weight,
    fill: if fill == auto { t.ink } else { fill },
  )
  set par(leading: leading(t, key))
  body
}

/// Text in one of the four token sizes, with matching leading.
/// - key: "small" | "body" | "large" | "display"
/// - weight: "regular" (default) | "bold"
/// - fill: auto (default, ink) | "accent" | "gray" | … a colour name of the
///   tokens or the palette
/// Example: #type-size("large")[Larger text]
#let type-size(key, weight: "regular", fill: auto, body) = context {
  let t = theme.get()
  let c = if fill == auto { auto } else { colour-of(t, "type-size", "fill", fill) }
  type-size-with(t, key, weight: weight, fill: c, body)
}

/// Small grey text, e.g. for meta labels.
/// Example: #muted[A small grey note]
#let muted(body) = context {
  let t = theme.get()
  text(fill: t.gray, body)
}

/// Text in the accent colour.
/// Example: #accent[a word in the accent colour]
#let accent(body) = context text(fill: theme.get().accent, body)

/// Vertical space of `n` units.
/// - weak: false (default) | true. true: the space falls away at the top of a page, as v(.., weak: true)
/// Example: #vu(2)
#let vu(n, weak: false) = context v(theme.get().unit * n, weak: weak)

// ---- Rules ----------------------------------------------------------------

/// Full-width horizontal rule.
///   strength: "hair" (grey) | "regular" | "heavy", weights from tokens.stroke
#let hrule-with(t, strength: "regular", color: auto, above: 0pt, below: 0pt) = {
  one-of("hrule", "strength", strength, ("hair", "regular", "heavy"))
  let (w, c) = if strength == "hair" {
    (t.stroke.hair, t.rule)
  } else if strength == "heavy" {
    (t.stroke.heavy, t.ink)
  } else {
    (t.stroke.regular, t.ink)
  }
  if color != auto { c = color }
  block(above: above, below: below, width: 100%, line(length: 100%, stroke: w + c))
}

/// Full-width horizontal rule, in a weight from the tokens.
/// - strength: "regular" (default) | "hair" | "heavy". hair is grey
/// - color: auto (default: rule for hair, ink otherwise) | "accent" | … a
///   colour name of the tokens or the palette
/// - above, below: space around the rule
/// Example: #hrule()
#let hrule(strength: "regular", color: auto, above: 0pt, below: 0pt) = context {
  let t = theme.get()
  let c = if color == auto { auto } else { colour-of(t, "hrule", "color", color) }
  hrule-with(t, strength: strength, color: c, above: above, below: below)
}

// ---- Label / content rows -------------------------------------------------

/// Label in columns 1–`split`, content in the remaining columns.
/// The label is set bold by default and aligns on the content's first
/// baseline (both use cap-height top edges).
#let label-row-with(t, label, body, split: 3, label-style: "bold", gap: auto, breakable: true) = {
  one-of("label-row", "label-style", label-style, ("bold", "muted", "accent", "plain"))
  let lab = if label-style == "bold" {
    text(weight: "bold", label)
  } else if label-style == "muted" {
    text(fill: t.gray, label)
  } else if label-style == "accent" {
    text(weight: "bold", fill: t.accent, label)
  } else {
    label
  }
  let below = if gap == auto { u(t, 1) } else { gap }
  // After body text the row reads as the next line; between rows the gap
  // below the previous row wins.
  block(
    below: below,
    above: calc.min(below, leading(t, "body")),
    span-row-with(t, (split, lab), (t.columns - split, body), breakable: breakable),
  )
}

/// Label in the first grid columns, content in the rest, on one baseline.
/// - split: grid columns of the label (default 3)
/// - label-style: "bold" (default) | "muted" | "accent" | "plain"
/// - gap: auto (default) | length. Space below the row; auto: one unit
/// Example: #label-row[Label][Content in the remaining columns.]
#let label-row(label, body, split: 3, label-style: "bold", gap: auto) = context {
  label-row-with(theme.get(), label, body, split: split, label-style: label-style, gap: gap)
}

/// Key/value list laid out as label rows: `#meta-list(("City", [Zurich]), ...)`.
/// - split: grid columns of the labels (default 3)
/// - label-style: "muted" (default) | "bold" | "accent" | "plain"
/// Example: #meta-list(("City", [Zurich]), ("Date", [12 March 2027]))
#let meta-list(..pairs, split: 3, label-style: "muted") = context {
  let t = theme.get()
  for (k, v) in pairs.pos() {
    label-row-with(t, k, v, split: split, label-style: label-style, gap: u(t, 0.25))
  }
}

// ---- Small elements -------------------------------------------------------

/// A filled accent square — the Swiss "bullet".
/// - size: auto (default) | length. auto: the cap height of body text
/// Example: #marker()
#let marker(size: auto) = context {
  let t = theme.get()
  let s = if size == auto { t.size.body * t.cap } else { size }
  box(width: s, height: s, fill: t.accent)
}

/// Inline tags separated by a middle dot.
/// - sep: the separator between the tags, a middle dot by default
/// Example: #tag-line(("Typst", "Grid", "Type"))
#let tag-line(tags, sep: [ · ]) = context {
  let t = theme.get()
  text(fill: t.gray, tags.map(x => [#x]).join(sep))
}

/// Label and value pairs from a dictionary (label: value, ..), a list of
/// (label:, value:) entries or a list of (label, value) pairs.
#let pairs-of(who, name, value) = {
  if value == none { return () }
  if type(value) == dictionary { return value.pairs() }
  if type(value) != array {
    panic(who + ": " + name + " must be (label: value, ..) or a list of (label:, value:), got " + repr(value))
  }
  value.map(c => {
    if type(c) == dictionary and "label" in c and "value" in c { (c.label, c.value) }
    else if type(c) == array and c.len() == 2 { c }
    else { panic(who + ": each entry of " + name + " needs a label and a value, got " + repr(c)) }
  })
}

/// Stop at a setting given under the name it had before 0.4.0, with its
/// new name: `old-name("swiss", "author", author, "authors")`.
#let old-name(who, old, value, new) = if value != auto {
  panic(who + ": " + old + " is now " + new + " (renamed in 0.4.0)")
}

/// Fill colour by name: "ink", "accent", "tint" or none (also "none").
#let fill-of(t, name) = if name == "ink" { t.ink } else if name == "accent" { t.accent } else if name == "tint" { t.tint } else { none }

/// Turn a markup string from YAML into content. Content passes through;
/// a number (a year in the data) becomes text.
#let md(value) = {
  if value == none { none }
  else if type(value) in (int, float) { [#value] }
  // An @ after another character (max@uni.ch, anywhere in the text) would
  // read as a reference: keep it text. "@key" after a space still cites.
  else if type(value) == str { eval(value.replace(regex("([^\\s\\\\])@"), m => m.captures.at(0) + "\\@"), mode: "markup") }
  else { value }
}

/// Make e-mail addresses and URLs clickable.
#let auto-link(value) = {
  if type(value) != str { return value }
  if value.contains("@") and not value.contains(" ") {
    link("mailto:" + value, value)
  } else if value.starts-with("http://") or value.starts-with("https://") {
    // Shown without protocol, "www." and trailing slash.
    link(value, value.trim("https://", at: start).trim("http://", at: start).trim("www.", at: start).trim("/", at: end))
  } else if value.starts-with("+") {
    link("tel:" + value.replace(" ", ""), value)
  } else {
    value
  }
}

// ---- Code -------------------------------------------------------------------

/// Syntax highlighting from the tokens, instead of Typst's coloured default:
/// comments grey; keywords and headings bold; strings, numbers and
/// constants in the accent colour; everything else ink. Never italic.
#let code-theme(t) = {
  let rule(scope, colour: none, bold: false) = (
    "<dict><key>scope</key><string>" + scope + "</string><key>settings</key><dict>"
      + if colour != none { "<key>foreground</key><string>" + colour.to-hex() + "</string>" } else { "" }
      + "<key>fontStyle</key><string>" + if bold { "bold" } else { "" } + "</string>"
      + "</dict></dict>"
  )
  let rules = (
    rule("comment, punctuation.definition.comment", colour: t.gray),
    rule("keyword, storage, keyword.control, keyword.operator.word", bold: true),
    rule("markup.heading, markup.bold, entity.name.section", bold: true),
    rule("string, constant.character, constant.numeric, constant.language, constant.other, support.constant, markup.raw", colour: t.accent),
    rule("invalid", colour: t.accent, bold: true),
  )
  bytes(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict>"
      + "<key>name</key><string>swiss</string><key>settings</key><array>"
      + "<dict><key>settings</key><dict><key>foreground</key><string>" + t.ink.to-hex() + "</string></dict></dict>"
      + rules.join()
      + "</array></dict></plist>",
  )
}

// ---- Base document setup --------------------------------------------------

/// Authors on one line: a string, content or an array, joined with commas.
#let names(value) = if value == none { none } else if type(value) == array {
  let parts = value.map(md)
  if parts.len() == 0 { none } else { parts.join(", ") }
} else { md(value) }

/// The authors for the PDF metadata: the plain strings among them.
#let author-meta(value) = if type(value) == str { value } else if type(value) == array { value.filter(v => type(v) == str) } else { () }

/// Common set rules: page, text, paragraphs, links, lists, emphasis.
// ---- Counting text (swiss count) ---------------------------------------------

// The text of `it` as a string: text, spaces, headings, lists, tables,
// captions, footnotes and links. Left out: code, equations, pictures, and
// what only shows in a context (todos, comments, sidenotes); text marked
// with `added` counts.
// The figure kinds of the numbered study blocks (study.typ).
#let study-kinds = ("swiss-theorem", "swiss-definition", "swiss-lemma", "swiss-example")

#let _space = [ ].func()
#let plain-text(it) = {
  if type(it) == str { return it }
  if type(it) != content { return "" }
  let f = it.func()
  if f == raw or f == math.equation or f == image { return "" }
  if f == metadata {
    return if it.at("label", default: none) == <swiss-added> { plain-text(it.value) } else { "" }
  }
  if f in (_space, linebreak, parbreak) { return " " }
  if f == smartquote { return if it.double { "\"" } else { "'" } }
  let out = ""
  for key in ("text", "term", "description", "body", "child", "caption") {
    if key in it.fields() {
      let v = it.at(key)
      out += if key == "caption" and type(v) == content and v.func() == figure.caption { plain-text(v.body) } else { plain-text(v) }
      // a block of its own: a space so its words do not run into the next
      if key in ("term", "description", "caption") { out += " " }
    }
  }
  if "children" in it.fields() {
    for c in it.children {
      out += plain-text(c)
      // cells, items and grid children: one word never runs into the next
      if c.func() not in (text, _space, smartquote, strong, emph, link) { out += " " }
    }
  }
  out
}

/// What `swiss count` reports for `body`: words, characters with and
/// without spaces. `scope` says what was counted ("main": the main text of
/// a report or thesis, "text": everything after the #show line).
#let text-count(body, scope) = {
  let s = plain-text(body).replace(regex("\\s+"), " ").trim()
  let words = s.split(" ").filter(w => w.match(regex("[\\p{L}\\p{N}]")) != none)
  (scope: scope, words: words.len(), chars: s.clusters().len(),
    letters: s.replace(" ", "").clusters().len())
}

/// The count of `body` as metadata, when `swiss count` asks for it.
#let count-mark(body, scope) = if sys.inputs.at("swiss-count", default: none) == "true" {
  [#metadata(text-count(body, scope))<swiss-count>]
}

#let base(t, body) = {
  theme.update(t)
  count-mark(body, "text")
  set page(paper: t.paper, margin: t.margin)
  // Grid overlay for previews only (swiss ui); PDFs are unchanged.
  set page(foreground: preview-grid(t)) if sys.inputs.at("swiss-grid", default: "") == "true"
  set text(
    font: t.font,
    size: t.size.body,
    fill: t.ink,
    lang: t.lang,
    region: t.region,
    hyphenate: t.hyphenate,
    number-width: t.figures,
    top-edge: "cap-height",
    bottom-edge: "baseline",
  )
  // Ragged right, never justified, never centred.
  set par(
    justify: false,
    leading: leading(t, "body"),
    spacing: leading(t, "body") + pitch(t, "body"),
  )
  set align(start)
  // Regular + Bold only: emphasis becomes the accent colour or bold, never italic.
  show emph: it => if t.emphasis == "bold" { text(weight: "bold", it.body) } else { text(fill: t.accent, it.body) }
  show strong: set text(weight: "bold")
  // Neutralise Typst's default heading sizes: templates pick from tokens.
  show heading: set text(size: t.size.body, weight: "bold")
  // References to list entries (abbr, term) stay like the text around them.
  show link: it => if it.has("label") and it.label == <swiss-quiet-link> { it } else if t.links == "accent" {
    text(fill: t.accent, it)
  } else if t.links == "underline" {
    underline(stroke: t.stroke.hair + t.ink, offset: 0.2em, text(fill: t.ink, it))
  } else {
    text(fill: t.ink, it)
  }
  set list(marker: text(fill: t.accent, t.marker), indent: 0pt, body-indent: 0.6em, spacing: leading(t, "body"))
  set enum(indent: 0pt, body-indent: 0.6em, spacing: leading(t, "body"))
  show raw: set text(font: t.mono, size: t.size.small * 1.05, top-edge: "cap-height", bottom-edge: "baseline")
  set raw(theme: code-theme(t))
  body
}

/// Shared rules for "content-heavy" documents: tables, code, equations,
/// footnotes. `equations`: "all" | "labelled" (only equations with a
/// label get a number) | none.
#let content-rules(t, body, equations: "all") = {
  set table(
    inset: (left: 0pt, right: t.gutter, y: u(t, 0.5)),
    stroke: (x, y) => (
      top: if y == 0 { t.stroke.regular + t.ink } else if y == 1 { t.stroke.regular + t.ink } else { t.stroke.hair + t.rule },
      bottom: t.stroke.regular + t.ink,
    ),
    align: start,
  )
  show table.cell.where(y: 0): set text(weight: "bold", hyphenate: false)
  show raw.where(block: true): it => block(
    width: 100%,
    fill: t.tint,
    inset: (x: u(t, 1), y: u(t, 1)),
    {
      set par(leading: leading(t, "small"))  // the pitch of small text in this template
      it
    },
  )
  show raw.where(block: false): box.with(fill: t.tint, inset: (x: 2pt), outset: (y: 2pt))

  // Equations: left-aligned, numbered at the right edge.
  set math.equation(numbering: if equations == none { none } else { "(1)" })
  // "labelled": an equation without a label is set again without a number,
  // and the counter steps back, so the labelled ones count 1, 2, 3.
  show math.equation.where(block: true): it => {
    if equations != "labelled" or it.numbering == none { return it }
    if it.has("label") and it.label != <swiss-unnumbered> { return it }
    counter(math.equation).update(n => n - 1)
    [#math.equation(it.body, block: true, numbering: none)<swiss-unnumbered>]
  }
  show math.equation.where(block: true): set align(start)
  show math.equation.where(block: true): set block(above: line-gap(t, 0.5), below: line-gap(t, 0.5))
  show math.equation: set text(font: t.math)

  // Footnotes
  set footnote.entry(
    separator: line(length: 25%, stroke: t.stroke.hair + t.rule),
    clearance: u(t, 1),
    gap: u(t, 0.5),
    indent: 0pt,
  )
  show footnote.entry: set text(size: t.size.small)
  show footnote.entry: set par(leading: leading(t, "small"))

  // Captions, the same in every template: "Figure 1" in bold, the text in
  // grey, small, flush left.
  show figure: set align(start)
  show figure.caption: it => block(above: u(t, 0.75), {
    set text(size: t.size.small, fill: t.gray, hyphenate: false)
    set par(leading: leading(t, "small"))
    let number = if it.kind == "subfigure" { "(" + it.counter.display(it.numbering) + ")" } else {
      it.supplement + " " + it.counter.display(it.numbering)
    }
    text(weight: "bold", fill: t.ink, number)
    [ ]
    it.body
  })
  // Subfigures: centred by default in Typst, flush left here; a reference
  // names the figure around them: "Figure 2a".
  show figure.where(kind: "subfigure"): set figure(gap: 0pt)
  // Study blocks: spaced like a paragraph, and they may break
  show selector.or(..study-kinds.map(k => figure.where(kind: k))): it => context block(
    above: par.spacing, below: par.spacing, breakable: true, width: 100%, it.body)
  show ref: it => {
    let el = it.element
    if el == none or el.func() != figure or el.kind != "subfigure" { return it }
    let parents = query(figure.where(kind: image).before(el.location()))
    if parents.len() == 0 { return it }
    let p = parents.last()
    let n = numbering(p.numbering, ..p.counter.at(p.location()))
    link(el.location(), [#p.supplement~#n#numbering(el.numbering, ..el.counter.at(el.location()))])
  }
  body
}

/// Highlighted box with an accent bar, e.g. for definitions or key facts.
///   #callout(title: "Definition")[...]
///   #callout(type: "warning", title: "Back up first")[...]
/// - type: none (default) | "note" | "tip" | "warning" | "important" | "example"
///   A bold label in the accent colour, in the document
///   language; note, tip and example take the regular bar, important and
///   warning the heavy one. No icons, no colour per type
/// - fill: auto (default, tint) | none | "accent" | … a colour name of the
///   tokens or the palette; on a dark fill (accent, ink, gray) the text is
///   white
/// - title: none (default) | content. A bold line at the top; with a type it follows the label
/// Example: #callout(type: "note")[The text of the note.]
#let callout(title: none, type: none, fill: auto, body) = context {
  let t = theme.get()
  one-of("callout", "type", type, (none, "note", "tip", "warning", "important", "example"))
  let fill = if fill in (auto, none) { fill } else { colour-of(t, "callout", "fill", fill) }
  let bar = if type in ("note", "tip", "example") { t.stroke.regular } else { t.stroke.heavy }
  // White text on a dark fill, as on the one-pager's coloured head: black
  // on accent, ink or a dark palette colour cannot be read.
  let dark = fill not in (auto, none) and luma(fill).components().first() < 50%
  let label = if type != none { text(weight: "bold", fill: if dark { white } else { t.accent }, str-for(t, "callout-" + type)) }
  let head = (label, if title != none { text(weight: "bold", title) }).filter(x => x != none)
  block(
    width: 100%,
    breakable: false,
    fill: if fill == auto { t.tint } else { fill },
    stroke: (left: bar + t.accent),
    inset: (left: u(t, 1), right: u(t, 1), y: u(t, 1)),
    {
      set par(spacing: leading(t, "body") + u(t, 0.5))
      set text(fill: white) if dark
      if head.len() > 0 { head.join([ · ]); linebreak() }
      body
    },
  )
}

/// Key figure: a large number with a short label underneath.
///   #stat("87 %", [of readers preferred the grid layout])
/// - fill: auto (default, accent) | "ink" | … a colour name of the tokens or
///   the palette
/// Example: #stat("87 %", [of readers preferred the grid])
#let stat(value, label, fill: auto) = context {
  let t = theme.get()
  let fill = if fill == auto { auto } else { colour-of(t, "stat", "fill", fill) }
  block(breakable: false, below: u(t, 2), {
    set text(hyphenate: false)
    stack(spacing: u(t, 0.75),
      text(size: t.size.display, weight: "bold", fill: if fill == auto { t.accent } else { fill }, top-edge: "cap-height", bottom-edge: "baseline", value),
      type-size-with(t, "small", label),
    )
  })
}

/// Two columns on the grid: `left` columns for the first part, the rest
/// for the second. `#split(5)[Text][Image]`
/// Example: #split(6)[The first part][The second part]
#let split(left, a, b) = context {
  let t = theme.get()
  span-row-with(t, (left, a), (t.columns - left, b))
}
