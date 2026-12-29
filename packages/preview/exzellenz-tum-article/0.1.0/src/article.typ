// exzellenz-tum-article — implementation of the template. The public names
// are exported by lib.typ; everything else in this file is internal.
//
// Rebuilds the layout of `tumarticle.cls` from the TUM templates bundle
// (https://gitlab.lrz.de/latex4ei/tum-templates): page geometry, TUM logo and
// three-line headline, title block with authors/affiliations/ORCID/e-mail,
// abstract, KOMA-style headings, captions, lists, footnotes and the TUM boxes.
// All measurements were calibrated against the PDF produced by pdflatex.
//
// Fonts: TeX Gyre Termes and TeX Gyre Heros (free, see README). Typst falls
// back to its built-in fonts if they are not installed.

// ---------------------------------------------------------------------------
// Colors (tumcolors.sty)
// ---------------------------------------------------------------------------

#let tum-blue = rgb(0, 101, 189)
#let tum-white = rgb(255, 255, 255)
#let tum-black = rgb(0, 0, 0)
#let tum-blue-dark = rgb(0, 82, 147)
#let tum-blue-darker = rgb(0, 51, 89)
#let tum-gray-dark = rgb(88, 88, 90)
#let tum-gray = rgb(156, 157, 159)
#let tum-gray-light = rgb(217, 218, 219)
#let tum-green = rgb(162, 173, 0)
#let tum-orange = rgb(227, 114, 34)
#let tum-ivory = rgb(218, 215, 203)
#let tum-blue-light = rgb(100, 160, 200)
#let tum-blue-lighter = rgb(152, 198, 234)
#let tum-ext-violet = rgb(105, 8, 90)
#let tum-ext-navy = rgb(15, 27, 95)
#let tum-ext-teal = rgb(0, 119, 138)
#let tum-ext-forest = rgb(0, 124, 48)
#let tum-ext-lime = rgb(103, 154, 29)
#let tum-ext-yellow = rgb(255, 220, 0)
#let tum-ext-goldenrod = rgb(249, 186, 0)
#let tum-ext-pumpkin = rgb(214, 76, 19)
#let tum-ext-red = rgb(196, 7, 27)
#let tum-ext-maroon = rgb(156, 13, 22)

// ---------------------------------------------------------------------------
// Internal constants
// ---------------------------------------------------------------------------

// 1 TeX point in PDF points (Typst `pt` = PDF big point).
#let tex-pt = 0.99626pt

// Paper presets of tumpage.sty: logo height, column gap, KOMA base font size.
#let paper-presets = (
  a5: (paper: "a5", logo: 7mm, colsep: 5mm, base: 9),
  a4: (paper: "a4", logo: 10mm, colsep: 5mm, base: 10.95),
  a3: (paper: "a3", logo: 18mm, colsep: 7mm, base: 16),
  a2: (paper: "a2", logo: 27mm, colsep: 10mm, base: 18),
  a1: (paper: "a1", logo: 35mm, colsep: 14mm, base: 22),
  a0: (paper: "a0", logo: 46mm, colsep: 18mm, base: 25),
)

// Font setups of tumfonts.sty.
//   serif: body font, sans: heading font, sans-scale: scaling of the sans font,
//   body-scale: scaling of the body font, phv-scale: scaling of plain Helvetica
//   (used for the headline and the "Abstract" label), math: math font.
#let font-sets = (
  times: (
    serif: "TeX Gyre Termes", sans: "TeX Gyre Heros", math: "TeX Gyre Termes Math",
    sans-scale: 0.94, body-scale: 1.0, phv-scale: 1.0, body-sans: false,
  ),
  palatino: (
    serif: "TeX Gyre Pagella", sans: "TeX Gyre Heros", math: "TeX Gyre Pagella Math",
    sans-scale: 0.94, body-scale: 1.0, phv-scale: 1.0, body-sans: false,
  ),
  libertine: (
    serif: "Libertinus Serif", sans: "TeX Gyre Heros", math: "Libertinus Math",
    sans-scale: 0.92, body-scale: 1.0, phv-scale: 0.92, body-sans: false,
  ),
  helvet: (
    serif: "TeX Gyre Heros", sans: "TeX Gyre Heros", math: "New Computer Modern Math",
    sans-scale: 0.95, body-scale: 0.95, phv-scale: 0.95, body-sans: true,
  ),
)

#let mono-font = "DejaVu Sans Mono"

// Language dependent names (tumlang.sty, babel).
#let lang-names = (
  en: (
    university: "Technical University of Munich",
    department: "Department of Electrical and Computer Engineering",
    chair: "Please set your chair with chair: [...].",
    abstract: "Abstract",
    and-word: "and",
    references: "References",
    months: ("January", "February", "March", "April", "May", "June", "July",
      "August", "September", "October", "November", "December"),
  ),
  de: (
    university: "Technische Universität München",
    department: "Fakultät für Elektrotechnik und Informationstechnik",
    chair: "Bitte Lehrstuhl mit chair: [...] setzen.",
    abstract: "Zusammenfassung",
    and-word: "und",
    references: "Literatur",
    months: ("Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
      "August", "September", "Oktober", "November", "Dezember"),
  ),
)

// Configuration shared with the helper functions (abstract, boxes, ...).
#let config-state = state("tum-article-config", (
  fonts: font-sets.times,
  unit: tex-pt,
  bp: 1pt,
  lang: "en",
))

// ---------------------------------------------------------------------------
// Graphics: TUM logo, ORCID icon, envelope symbol
// ---------------------------------------------------------------------------

/// The TUM logo (tumlogo.sty) drawn as a vector shape.
#let tum-logo(height: 10mm, fill: tum-blue) = {
  let u = height / 39
  let pts = (
    (0, 39), (0, 32), (7, 32), (7, 0), (14, 0), (14, 32), (22, 32), (22, 0),
    (44, 0), (44, 32), (52, 32), (52, 0), (59, 0), (59, 32), (67, 32), (67, 0),
    (74, 0), (74, 39), (37, 39), (37, 7), (29, 7), (29, 39),
  )
  box(width: 74 * u, height: height, polygon(
    fill: fill,
    stroke: none,
    ..pts.map(p => (p.at(0) * u, (39 - p.at(1)) * u)),
  ))
}

#let envelope-svg(color) = bytes(
  "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0.40625 -4.34375 6.5625 4.359375'>"
    + "<path fill='" + color.to-hex() + "' d='M 6.96875 0.015625 L 6.96875 -4.34375 L 0.40625 -4.34375 L 0.40625 0.015625 Z M 6.640625 -0.546875 L 4.46875 -2.265625 L 6.640625 -3.8125 Z M 6.421875 -4.0625 L 3.671875 -2.078125 L 1.046875 -4.0625 Z M 6.484375 -0.3125 L 0.921875 -0.3125 L 3.21875 -1.96875 L 3.671875 -1.640625 L 4.15625 -2.046875 Z M 0.8125 -3.859375 L 2.953125 -2.1875 L 0.8125 -0.546875 Z'/>"
    + "</svg>",
)

/// Envelope symbol (marvosym `\Letter`) with the given height.
#let envelope(height, color: tum-blue) = box(image(envelope-svg(color), format: "svg", height: height))

/// ORCID icon with the given height.
#let orcid-icon(height) = box(image("resources/orcid.svg", height: height))

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

// Inline content that does not influence the line height (like TeX boxes
// under \baselineskip): a zero-height box carrying the content at its baseline.
#let zero-height(body) = context box(width: measure(body).width, height: 0pt, place(bottom + left, body))

#let as-array(x) = if x == none { () } else if type(x) == array { x } else { (x,) }

#let join-authors(names, and-word) = {
  let n = names.len()
  if n == 0 { return [] }
  if n == 1 { return names.at(0) }
  if n == 2 { return [#names.at(0) #and-word #names.at(1)] }
  names.slice(0, n - 1).join([, ]) + [, #and-word ] + names.at(n - 1)
}

#let format-date(d, lang) = {
  if type(d) != datetime { return d }
  let m = lang-names.at(lang).months.at(d.month() - 1)
  if lang == "de" { [#d.day().~#m #d.year()] } else { [#m #d.day(), #d.year()] }
}

// ---------------------------------------------------------------------------
// Public helpers for the document body
// ---------------------------------------------------------------------------

/// Abstract in the style of tumarticle: a bold blue "Abstract" label, an em
/// dash and the text, set as a normal (unindented) paragraph.
#let abstract(body, title: auto) = context {
  let cfg = config-state.get()
  let label = if title == auto { lang-names.at(cfg.lang).abstract } else { title }
  let size = 10.95 * cfg.unit * cfg.fonts.phv-scale
  par(first-line-indent: 0pt)[#text(font: cfg.fonts.sans, size: size, weight: "bold", fill: tum-blue, label) --- #body]
}

/// Run-in paragraph heading (LaTeX `\paragraph{...}`). Write it at the start
/// of a paragraph: `#paragraph[Title] Text of the paragraph ...`
#let paragraph(title) = context {
  let cfg = config-state.get()
  let u = cfg.unit
  let size = 10.95 * u * cfg.fonts.body-scale
  // An empty block adds the extra space above (29.5pt between the baselines
  // instead of 13.6pt) and keeps the paragraph from being indented.
  block(height: 29.5 * cfg.bp - size, above: 0pt, below: 0pt, sticky: true)
  text(font: cfg.fonts.sans, weight: "bold", size: 10.95 * u * cfg.fonts.sans-scale, title)
  h(1em)
}

/// Inline highlight (tumboxes `\highlight`): light fill, colored rules on top
/// and bottom.
#let tum-highlight(color: tum-orange, body) = box(
  fill: color.lighten(80%),
  stroke: (top: 0.09em + color, bottom: 0.09em + color),
  inset: (x: 0.09em),
  outset: (top: 0.011em, bottom: 0.152em),
  body,
)

// Shared implementation of the tcolorbox based TUM boxes.
#let tum-box-impl(style, color, title, body) = context {
  let cfg = config-state.get()
  let u = cfg.unit
  let r = 1mm * (u / tex-pt) // rule width, scales with the base font
  let title-size = 12 * u * cfg.fonts.sans-scale
  // TeX boxes start/end at the glyph bounds of the first/last line, while
  // Typst lines span 0.8em/0.2em around the baseline; compensate.
  let body-inset = (x: 3 * r, top: 3 * r - 0.117em, bottom: 3 * r - 0.187em)
  let title-block(fg, bg, extra-top, extra-bottom) = text(size: title-size, font: cfg.fonts.sans, weight: "bold", fill: fg, block(
    width: 100%,
    fill: bg,
    inset: (x: 3 * r, top: 1 * r - 0.071em + extra-top, bottom: 1 * r - 0.2em + extra-bottom),
    below: 0pt,
    title,
  ))
  let outer = (breakable: true, width: 100%, above: 8.66 * cfg.bp, below: 7.53 * cfg.bp)
  if style == "box" {
    block(..outer, fill: color, inset: r, {
      if title != none { title-block(tum-white, color, 0pt, 0pt); v(r) }
      block(width: 100%, fill: tum-white, inset: body-inset, above: 0pt, body)
    })
  } else if style == "variant" {
    block(..outer, fill: color, inset: (x: r, bottom: r, top: 3 * r), {
      if title != none { title-block(color, color.lighten(80%), r, r) }
      block(width: 100%, fill: tum-white, inset: body-inset, above: 0pt, body)
    })
  } else if style == "fill" {
    block(..outer, fill: color.lighten(80%), inset: body-inset, {
      if title != none {
        text(font: cfg.fonts.sans, weight: "bold", fill: color, size: 10.95 * u * cfg.fonts.sans-scale, title + [:] + h(1em))
      }
      body
    })
  } else if style == "inverse" {
    block(..outer, fill: tum-white, inset: 0pt, {
      if title != none { title-block(color, tum-white, 2 * r, r) }
      block(width: 100%, fill: tum-white, inset: body-inset, above: 0pt, body)
    })
  }
}

/// Framed box with a colored title bar (tumboxes `TUMBox`).
#let tum-box(title: none, color: tum-blue, body) = tum-box-impl("box", color, title, body)
/// Box with thick top rule and light title bar (tumboxes `TUMBoxVariant`).
#let tum-box-variant(title: none, color: tum-blue, body) = tum-box-impl("variant", color, title, body)
/// Filled box with a run-in title (tumboxes `TUMBoxFill`).
#let tum-box-fill(title: none, color: tum-blue, body) = tum-box-impl("fill", color, title, body)
/// Unframed box with colored title (tumboxes `TUMBoxInverse`).
#let tum-box-inverse(title: none, color: tum-blue, body) = tum-box-impl("inverse", color, title, body)

// ---------------------------------------------------------------------------
// The template
// ---------------------------------------------------------------------------

/// Main template function. Apply with `#show: exzellenz-tum-article.with(...)`.
///
/// - lang: "en" or "de" (LaTeX option english / german)
/// - font: "times", "helvet", "palatino" or "libertine" (LaTeX option font=)
/// - columns: 1 or 2 (onecolumn / twocolumn)
/// - paper: "a4" (default), "a5", "a3", "a2", "a1", "a0"
/// - headline: "threeliner", "twoliner", "oneliner", "logothreeliner", "tumlogo"
/// - title, subtitle, date: content (date: auto = today, none = no date)
/// - authors: array of dictionaries with keys name, affil, orcid, email
/// - affiliations: array of content, or dictionaries with keys name and mark
/// - chair, department, university: names in the headline (auto = default)
/// - department-logo: content shown left of the headline with "logothreeliner"
/// - email-layout: "multiline" or "oneline" (LaTeX option printmail=)
#let exzellenz-tum-article(
  lang: "en",
  font: "times",
  columns: 2,
  paper: "a4",
  headline: "threeliner",
  title: none,
  subtitle: none,
  authors: (),
  affiliations: (),
  date: auto,
  chair: auto,
  department: auto,
  university: auto,
  department-logo: none,
  email-layout: "multiline",
  keywords: (),
  body,
) = {
  assert(lang in lang-names, message: "lang must be \"en\" or \"de\"")
  assert(font in font-sets, message: "font must be one of times, helvet, palatino, libertine")
  assert(paper in paper-presets, message: "paper must be one of a5, a4, a3, a2, a1, a0")

  let names = lang-names.at(lang)
  let fonts = font-sets.at(font)
  let pp = paper-presets.at(paper)
  let L = pp.logo
  let u = tex-pt * pp.base / 10.95 // one TeX point, scaled with the paper size
  let b = 1pt * pp.base / 10.95 // one PDF point (measured values), scaled

  let chair = if chair == auto { names.chair } else { chair }
  let department = if department == auto { names.department } else { department }
  let university = if university == auto { names.university } else { university }
  let date = if date == auto { format-date(datetime.today(), lang) } else { format-date(date, lang) }

  // KOMA-Script font sizes (11pt class) in Typst points.
  let fs-normal = 10.95 * u
  let fs-small = 10 * u
  let fs-footnote = 9 * u
  let fs-large = 12 * u
  let fs-xlarge = 14.4 * u
  let fs-xxlarge = 17.28 * u
  let ss = fonts.sans-scale
  let body-size = fs-normal * fonts.body-scale
  let body-font = if fonts.body-sans { fonts.sans } else { fonts.serif }

  // Baselineskips (TeX) for the sizes above.
  let bs-normal = 13.6 * u
  let bs-small = 12 * u
  let bs-footnote = 11 * u
  let bs-large = 14 * u
  let bs-xlarge = 18 * u
  let bs-xxlarge = 22 * u

  // Lines span from 0.8em above to 0.2em below the baseline, like TeX boxes.
  // First baseline of a page sits \topskip below the top margin.
  let topskip-fix = fs-normal - 0.8 * body-size

  // ----- Document metadata ------------------------------------------------
  let plain(x) = if x == none { "" } else if type(x) == str { x } else if x.has("text") { x.text } else if x.has("children") { x.children.map(plain).join() } else if x.has("body") { plain(x.body) } else { " " }
  set document(
    title: if title == none { none } else if subtitle == none { plain(title) } else { plain(title) + " - " + plain(subtitle) },
    author: authors.map(a => plain(a.name)),
    keywords: keywords,
  )

  // ----- Page layout (tumpage.sty, "insidepage" layout) ---------------------
  let headline-lines = if headline == "threeliner" or headline == "logothreeliner" {
    (chair, department, university)
  } else if headline == "twoliner" {
    ([], department, university)
  } else if headline == "oneliner" {
    ([], [], university)
  } else { none }

  let header() = {
    // TUM logo, top right, in the head area (L ... 2L from the top).
    place(top + right, dx: -2 * L, dy: L, tum-logo(height: L))
    if headline-lines != none {
      // The three-liner is a 0.5\textwidth parbox resized to the logo height.
      let s0 = fs-normal * fonts.phv-scale
      let k = L / (0.712 * s0 + 2 * bs-normal)
      let pitch = bs-normal * k
      let x0 = 2 * L
      if headline == "logothreeliner" and department-logo != none {
        place(top + left, dx: x0, dy: L, box(height: L, department-logo))
        x0 = x0 + 0.5 * L + measure(box(height: L, department-logo)).width
      }
      for (i, line) in headline-lines.enumerate() {
        place(top + left, dx: x0, dy: 2 * L - (2 - i) * pitch, text(
          font: fonts.sans, size: s0 * k, fill: tum-blue, top-edge: "baseline", bottom-edge: "baseline", line,
        ))
      }
    }
  }

  set page(
    paper: pp.paper,
    // The last baseline may sit on the bottom margin (plus a little tolerance,
    // standing in for the shrinkable glue TeX has around headings).
    margin: (top: 3 * L + topskip-fix, bottom: 2 * L - 0.2 * body-size - 1.5 * b, x: 2 * L),
    columns: columns,
    header: none,
    footer: none,
    background: context if here().page() == 1 { header() },
    foreground: context place(bottom + right, dx: -2 * L, dy: -L, text(
      font: fonts.sans, size: fs-small * ss, top-edge: "baseline", bottom-edge: "baseline",
      counter(page).display(),
    )),
  )
  set std.columns(gutter: pp.colsep)

  // ----- Text ---------------------------------------------------------------
  set text(
    font: body-font,
    size: body-size,
    lang: lang,
    top-edge: 0.8em,
    bottom-edge: -0.2em,
    hyphenate: true,
    costs: (widow: 100%, orphan: 100%),
  )
  set par(
    justify: true,
    leading: bs-normal - body-size,
    spacing: bs-normal - body-size,
    first-line-indent: 1em,
  )
  set super(typographic: false, size: 0.73em, baseline: -0.363em)
  set sub(typographic: false, size: 0.73em)
  show math.equation: set text(font: fonts.math)
  // newtxtt is not available as OpenType font; DejaVu Sans Mono scaled to
  // the same x-height (raw text is already scaled by 0.8 in Typst).
  show raw: set text(font: mono-font, size: 1.09em)
  set underline(offset: 0.15em, stroke: 0.04em)
  show link: it => it
  // English TeX typesetting puts extra space after sentence-ending
  // punctuation (\nonfrenchspacing); German uses \frenchspacing.
  show par: it => {
    if lang == "en" {
      show regex("[a-z0-9)\]][.?!:] "): m => m.text.trim() + " " + h(0.11em, weak: true)
      it
    } else { it }
  }

  // ----- Headings (KOMA-Script, sans serif bold) -----------------------------
  set heading(numbering: "1.1")
  show heading: it => {
    let lvl = it.level
    let (size, lead, above, below) = if lvl == 1 {
      (fs-xlarge * ss, bs-xlarge - fs-xlarge * ss, 22.14 * b, 13.41 * b)
    } else if lvl == 2 {
      (fs-large * ss, bs-large - fs-large * ss, 18.73 * b, 9.93 * b)
    } else {
      (fs-normal * ss, bs-normal - fs-normal * ss, 19.12 * b, 10.13 * b)
    }
    set text(font: fonts.sans, size: size, weight: "bold", hyphenate: false)
    set par(justify: false, first-line-indent: 0pt, leading: lead)
    let num = if it.numbering != none and lvl <= 3 {
      box(counter(heading).display(it.numbering) + h(0.5em))
    }
    block(above: above, below: below, sticky: true, {
      if num != none {
        context {
          let w = measure(num).width
          par(hanging-indent: w, num + it.body)
        }
      } else { par(it.body) }
    })
  }

  // ----- Lists (LaTeX itemize/enumerate) -------------------------------------
  let label-box(w, body) = box(width: w, align(right, body))
  set list(
    indent: 0pt,
    body-indent: 0.5em,
    spacing: bs-normal - body-size + 9 * u,
    marker: (
      label-box(1.5em, [•]),
      label-box(1.7em, text(weight: "bold", [–])),
      label-box(1.37em, [∗]),
      label-box(1.2em, [·]),
    ),
  )
  set enum(
    indent: 0pt,
    body-indent: 0.5em,
    spacing: bs-normal - body-size + 9 * u,
    full: true,
    numbering: (..n) => {
      let n = n.pos()
      let lvl = n.len()
      let k = n.last()
      if lvl == 1 { label-box(1.5em, numbering("1.", k)) }
      else if lvl == 2 { label-box(1.7em, numbering("(a)", k)) }
      else if lvl == 3 { label-box(1.37em, numbering("i.", k)) }
      else { label-box(1.2em, numbering("A.", k)) }
    },
  )
  show list: set block(above: bs-normal - body-size + 9 * u, below: bs-normal - body-size + 9 * u)
  show enum: set block(above: bs-normal - body-size + 9 * u, below: bs-normal - body-size + 9 * u)
  set terms(separator: h(0.5em), hanging-indent: 2em, spacing: bs-normal - body-size + 9 * u)
  show terms: set block(above: bs-normal - body-size + 9 * u, below: bs-normal - body-size + 9 * u)

  // ----- Math ---------------------------------------------------------------
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 11.2 * b, below: 11.5 * b)

  // ----- Figures, tables and captions (tumcaptions.sty) ----------------------
  set figure(placement: auto)
  set place(clearance: 22 * b)
  set figure.caption(separator: [ ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(gap: 11.76 * b)
  show figure.where(kind: image): set figure(gap: 10.36 * b)
  show figure.caption: it => {
    set text(size: fs-small * fonts.body-scale)
    set par(leading: bs-small - fs-small * fonts.body-scale, first-line-indent: 0pt, justify: true)
    let label = if it.numbering != none {
      text(weight: "bold", it.supplement + [ ] + context it.counter.display(it.numbering))
    } else { none }
    let content = if label != none { label + it.separator + it.body } else { it.body }
    // Captions that fit on one line are centered, longer ones are justified.
    layout(size => {
      if measure(content).width <= size.width { align(center, content) } else { align(left, par(content)) }
    })
  }
  set table(stroke: none, inset: (x: 6 * u, top: 0.76 * u, bottom: 1.88 * u))
  set table.hline(stroke: 0.4 * u)
  set table.vline(stroke: 0.4 * u)

  // ----- Footnotes ----------------------------------------------------------
  set footnote.entry(
    separator: block(inset: (bottom: 3.71 * b), line(length: 40%, stroke: 0.4 * u)),
    clearance: 10.8 * b,
    gap: bs-footnote - fs-footnote * fonts.body-scale - 1.92 * b,
    indent: 0pt,
  )
  show footnote.entry: it => {
    set text(size: fs-footnote * fonts.body-scale)
    set par(leading: bs-footnote - fs-footnote * fonts.body-scale, first-line-indent: 0pt, hanging-indent: 1em)
    let loc = it.note.location()
    let num = numbering(it.note.numbering, ..counter(footnote).at(loc))
    // The bottom inset lifts the last footnote onto the TeX text bottom.
    block(inset: (bottom: 1.92 * b), spacing: 0pt, par[#box(width: 1em, inset: (right: 0.05em), align(right, text(size: 0.81em, baseline: -0.363em, num)))#it.note.body])
  }

  // ----- Bibliography -------------------------------------------------------
  set bibliography(title: names.references, style: "ieee")
  show bibliography: set heading(numbering: none)

  config-state.update((fonts: fonts, unit: u, bp: b, lang: lang))

  // ----- Title block (\maketitle of tumarticle.cls) -------------------------
  if title != none or authors.len() > 0 {
    let affils = affiliations.enumerate().map(((i, a)) => {
      if type(a) == dictionary {
        (mark: a.at("mark", default: i + 1), name: a.name)
      } else { (mark: i + 1, name: a) }
    })
    let show-marks = affils.len() > 1
    let mark(m) = zero-height(super(baseline: -0.386em, text(weight: "regular", [#m])))

    let author-entry(a) = {
      let parts = (box(a.name),)
      if a.at("orcid", default: none) != none {
        parts.push(h(1em / 6))
        parts.push(zero-height(link("https://orcid.org/" + a.orcid, orcid-icon(0.728em))))
      }
      if show-marks and a.at("affil", default: none) != none {
        parts.push(mark(as-array(a.affil).map(x => [#x]).join([,])))
      }
      if a.at("email", default: none) != none {
        // \textsuperscript{\,\Letter} with the symbol resized to 1ex
        parts.push(zero-height(box(inset: (left: 0.217em, right: 0.09em), move(dy: -0.386em, link("mailto:" + a.email, envelope(0.4em))))))
      }
      parts.join()
    }

    let emails = authors.filter(a => a.at("email", default: none) != none).map(a => a.email)

    // Every line has zero height; v() below sets the exact baseline distance
    // as measured in the LaTeX output.
    let tb = {
      set text(top-edge: "baseline", bottom-edge: "baseline", font: fonts.sans, hyphenate: false)
      set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
      if title != none {
        text(size: fs-xxlarge * ss, weight: "bold", par(leading: bs-xxlarge, title))
      }
      if subtitle != none {
        v(18.31 * b)
        text(size: fs-large * ss, par(leading: bs-large, subtitle))
      }
      if authors.len() > 0 {
        v(30.31 * b)
        text(size: fs-large * ss, weight: "bold", fill: tum-blue, par(
          leading: bs-large,
          join-authors(authors.map(author-entry), names.and-word),
        ))
      }
      if affils.len() > 0 {
        v(16.32 * b)
        text(size: fs-small * ss, {
          set par(leading: bs-small)
          for (i, a) in affils.enumerate() {
            if i > 0 { v(bs-small) }
            par[#if show-marks { mark(a.mark) }#a.name]
          }
        })
      }
      if emails.len() > 0 {
        v(if affils.len() > 0 { 14.68 * b } else { 16.32 * b })
        text(size: fs-small * ss, {
          set par(leading: bs-small)
          let items = emails.map(e => [#h(0.06em)#zero-height(envelope(0.534em))#h(0.06em)~#link("mailto:" + e, e)])
          if email-layout == "oneline" { par(items.join(h(1em))) } else {
            for (i, it) in items.enumerate() {
              if i > 0 { v(bs-small) }
              par(it)
            }
          }
        })
      }
      if date != none {
        v(if emails.len() > 0 { 13.69 * b } else if affils.len() > 0 { 16.41 * b } else { 16.32 * b })
        text(size: fs-footnote * ss, par(date))
      }
    }
    // The first title baseline sits 11.77pt below the top margin.
    let title-block = block(width: 100%, inset: (top: 11.77 * b - topskip-fix), tb)
    place(top, float: true, scope: "parent", clearance: 29.16 * b - 0.8 * body-size, title-block)
  }

  body
}
