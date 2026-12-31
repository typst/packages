// =============================================================================
// kitPoster — sciposter.typ (Single Source of Truth for Typst + Quarto)
//
// Complete Public API:
//   1. `sciposter(...)`     — Main A0/A1/A2/A3/90x120 poster show rule (2-col / 3-col)
//   2. `poster-box(...)`    — Unified Brite card for text, figures, APA 7th tables, equations, steps
//   3. `step-row(...)`      — Horizontal multi-step columns inside `poster-box` (zero nested boxes)
//   4. `references[...]`    — APA 7th hanging-indent reference list
//   5. `sig(val, stars)`    — Vertical decimal & significance-star alignment in APA tables
//   6. `metric[...]`        — Soft accent highlighter wash for key numbers or key phrases
//   7. Logo helpers         — `circle-badge`, `demo-lab-logo`, `demo-univ-logo`,
//                             `kit-bird-emblem`, `ntnu-logo`, `kit-sprout-logo`
// =============================================================================

#import "@preview/cades:0.3.1": qr-code

#let paper-sizes = (
  "a0": (839.6mm, 1188.2mm),
  "a1": (594.0mm, 839.6mm),
  "a2": (419.8mm, 594.0mm),
  "a3": (297.0mm, 419.8mm),
  "90x120": (900.0mm, 1200.0mm),
)

#let poster-presets = (
  "kit":     (bg: rgb("#faf7f0"), primary: rgb("#006835"), accent: rgb("#C4D032"), metric-hl: rgb("#eef4a6"), tint: rgb("#eaf4ec"), radius: 5pt),
  "navy":    (bg: rgb("#faf7f0"), primary: rgb("#234072"), accent: rgb("#E0B43C"), metric-hl: rgb("#f8ecc4"), tint: rgb("#eaf0f8"), radius: 5pt),
  "crimson": (bg: white,          primary: rgb("#8E1919"), accent: rgb("#E0B873"), metric-hl: rgb("#f6e7c6"), tint: rgb("#f7ecec"), radius: 0pt),
  "sienna":  (bg: white,          primary: rgb("#9E4A24"), accent: rgb("#DFB565"), metric-hl: rgb("#f6e8c0"), tint: rgb("#f8f0ea"), radius: 0pt),
)

// Bootswatch Brite / Neo-Brutalist Ink & Shadow Tokens (2-Color Discipline)
#let ink-color = rgb("#141414")
#let shadow-color = rgb("#141414")
#let line-color = rgb("#c9c5b8")
#let muted-color = rgb("#4a524d")
// Static Google Fonts (fetch via tools/fetch_fonts.ps1 or .sh); Typst auto-falls back to OS fonts if absent
#let default-fonts = ("Roboto", "Noto Sans CJK TC")
#let default-mono = ("Noto Sans Mono", "Noto Sans CJK TC")

#let poster-ctx = state("sciposter-ctx", (
  lang: "zh",
  scale: 1.0,
  primary: rgb("#006835"),
  accent: rgb("#C4D032"),
  metric-hl: rgb("#eef4a6"),
  tint: rgb("#eaf4ec"),
  radius: 5pt,
  fonts: default-fonts,
))

/// Highlight key numbers OR key phrases with soft accent highlighter wash + bold primary ink
#let metric(body) = context {
  let c = poster-ctx.get()
  box(
    fill: c.metric-hl,
    outset: (x: 0.16em, y: 0.08em),
    radius: 3pt * c.scale,
  )[#text(font: c.fonts, size: 1.06em, weight: "bold", fill: c.primary)[#body]]
}

/// Align regression decimals & significance stars vertically in APA tables
/// Accepts either single-arg `sig("0.28***")` or two-arg `sig("0.28", "***")`
#let sig(val, ..rest) = {
  let (num, st) = if rest.pos().len() > 0 {
    (val, rest.pos().first())
  } else {
    let s = str(val)
    let m = s.match(regex("^(.*?)(\\*+)$"))
    if m != none { (m.captures.at(0), m.captures.at(1)) } else { (s, "") }
  }
  [#num#st#hide("*" * calc.max(0, 3 - st.len()))]
}

/// Align APA table column header directly above `sig(...)` numeric columns
#let sig-head(body) = [#body#hide("***")]

/// Generic Brite circular badge wrapper — auto-scales with paper size (A0–A3) when `height: auto`
#let circle-badge(height: auto, body) = context {
  let s = poster-ctx.get().scale
  let h = if height == auto { 44mm * s } else { height }
  let sh = 3.0pt * s
  block(breakable: false, inset: (left: sh, top: sh))[
    #box(width: h, height: h, radius: 50%, fill: shadow-color)[
      #move(dx: -sh, dy: -sh)[
        #box(
          width: h,
          height: h,
          radius: 50%,
          fill: white,
          stroke: 2.2pt * s + ink-color,
          clip: true,
        )[#std.align(center + horizon)[#body]]
      ]
    ]
  ]
}

#let img-badge(height: auto, rel-path) = context {
  let s = poster-ctx.get().scale
  let h = if height == auto { 44mm * s } else { height }
  circle-badge(height: h)[#image(rel-path, height: h * 0.96)]
}

#let logo-or-badge(height: auto, badge: true, badge-path, raw-path) = context {
  let s = poster-ctx.get().scale
  let h = if height == auto { 44mm * s } else { height }
  if badge { img-badge(height: h, badge-path) }
  else { block(breakable: false)[#image(raw-path, height: h)] }
}

// --- Generic Open-Source Demo Logos (bundled in assets/demo/) ---
#let demo-lab-logo(height: auto, badge: true) = logo-or-badge(height: height, badge: badge, "/assets/demo/lab-badge.svg", "/assets/demo/lab-badge.svg")
#let demo-univ-logo(height: auto, badge: true) = logo-or-badge(height: height, badge: badge, "/assets/demo/univ-badge.svg", "/assets/demo/univ-badge.svg")

// --- Optional KIT Asset Pack Logos (bundled in assets/kit/) ---
#let kit-bird-emblem(height: auto, badge: true) = logo-or-badge(height: height, badge: badge, "/assets/demo/lab-badge.svg", "/assets/demo/lab-badge.svg")
#let kit-sprout-logo(height: auto) = context {
  let h = if height == auto { 44mm * poster-ctx.get().scale } else { height }
  block(breakable: false)[#image("/assets/demo/lab-badge.svg", height: h)]
}

/// NTNU University Seal (bundled in assets/kit/; `color`: "red" | "blue" | "classic")
#let ntnu-logo(height: auto, color: "red", badge: true) = {
  let f = if color == "blue" { "/assets/demo/univ-badge.svg" } else if color == "classic" { "/assets/demo/univ-badge.svg" } else { "/assets/demo/univ-badge.svg" }
  logo-or-badge(height: height, badge: badge, f, "/assets/demo/univ-badge.svg")
}

// Unified Brite Box Engine — ONE single rule across ALL cards
#let brite-card(
  s: 1.0,
  tint: rgb("#eaf4ec"),
  rad: 5pt,
  header: none,
  height: auto,
  center-body: false,
  shadow: true,
  above: 0pt,
  below: 0pt,
  body,
) = {
  let card-rad = rad * s
  let head-in = (x: 0.85em, y: 0.44em)
  let body-in = (x: 0.85em, y: 0.66em)
  let sh = 4.4pt * s

  let body-cell = block(
    width: 100%,
    height: if height == auto { auto } else { 100% },
    inset: body-in,
    above: 0pt,
    below: 0pt,
  )[#if center-body { std.align(left + horizon)[#body] } else { body }]

  let card = block(
    width: 100%,
    height: height,
    breakable: false,
    fill: white,
    stroke: 2.3pt * s + ink-color,
    radius: card-rad,
    clip: true,
    inset: 0pt,
  )[
    #set par(spacing: 0pt, first-line-indent: 0pt, justify: false)
    #if header != none {
      grid(
        rows: if height == auto { (auto, auto) } else { (auto, 1fr) },
        block(width: 100%, fill: tint, stroke: (bottom: 1.8pt * s + ink-color), inset: head-in, above: 0pt, below: 0pt)[#header],
        body-cell,
      )
    } else {
      body-cell
    }
  ]

  if shadow {
    block(width: 100%, breakable: false, above: above, below: below, inset: (left: sh, top: sh))[
      #block(width: 100%, height: height, fill: shadow-color, radius: card-rad)[#move(dx: -sh, dy: -sh)[#card]]
    ]
  } else {
    block(width: 100%, breakable: false, above: above, below: below)[#card]
  }
}

/// THE ONE unified Brite poster card (body text matches main poster body size 1.0em unless overridden via `size:`)
#let poster-box(
  title: none,
  note: none,
  size: auto,
  shadow: true,
  body,
) = context {
  let c = poster-ctx.get()
  let is-zh = c.lang == "zh"
  let hdr = if title != none [
    #set par(leading: 0.44em, spacing: 0pt, first-line-indent: 0pt, justify: false)
    #text(font: c.fonts, size: 0.86em, weight: "bold", fill: ink-color)[#title]
  ] else { none }

  brite-card(
    s: c.scale,
    tint: c.tint,
    rad: c.radius,
    header: hdr,
    shadow: shadow,
    above: 0.85em,
    below: 0.92em,
  )[
    #set par(leading: if is-zh { 0.78em } else { 0.58em }, spacing: if is-zh { 0.54em } else { 0.42em }, first-line-indent: 0pt, justify: false)
    #set list(spacing: if is-zh { 1.02em } else { 0.78em })
    #set enum(spacing: if is-zh { 1.02em } else { 0.78em })
    #set text(size: if size != auto { size } else { 1em })
    #show math.equation.where(block: true): set text(size: 0.82em)
    #show math.equation.where(block: true): set block(above: 0.54em, below: 0.54em)
    #show image: it => std.align(center, it)
    #set table(
      inset: (x: 0.34em, y: 0.32em),
      stroke: (x, y) => (
        top: if y == 0 { 1.8pt + ink-color } else if y == 1 { 1.0pt + ink-color } else { none },
        bottom: 0pt,
      ),
      fill: none,
    )
    #show table: it => std.align(center)[
      #set text(size: 0.76em)
      #set par(leading: 0.50em, spacing: 0pt, first-line-indent: 0pt, justify: false)
      #block(width: 100%, stroke: (bottom: 1.8pt + ink-color), it)
    ]
    #body
    #if note != none [
      #v(0.36em)
      #set par(leading: if is-zh { 0.68em } else { 0.48em }, spacing: 0pt, first-line-indent: 0pt, justify: false)
      #text(size: 0.72em, fill: muted-color)[#note]
    ]
  ]
}

/// Clean horizontal step columns inside `poster-box` (zero nested boxes)
#let step-row(..steps) = context {
  let c = poster-ctx.get()
  let s = c.scale
  let items = steps.pos()
  let n = items.len()
  grid(
    columns: (1fr,) * n,
    gutter: 0pt,
    ..items.enumerate().map(((i, it)) => {
      let (num, head, desc) = it
      block(
        width: 100%,
        stroke: if i > 0 { (left: 0.9pt * s + line-color) } else { none },
        inset: (left: if i > 0 { 0.42em } else { 0pt }, right: if i < n - 1 { 0.40em } else { 0pt }),
      )[
        #set par(leading: if c.lang == "zh" { 0.64em } else { 0.46em }, spacing: 0.16em, first-line-indent: 0pt, justify: false)
        #text(font: c.fonts, size: 0.70em, weight: "bold", fill: c.primary)[#box[#num. #head#if i < n - 1 [ →]]]
        #v(0.18em)
        #text(size: 0.68em, fill: muted-color)[#desc]
      ]
    }),
  )
}

/// APA 7th References section (unnumbered alphabetical entries with automatic hanging indent)
#let references(title: auto, body) = context {
  let c = poster-ctx.get()
  let s = c.scale
  let resolved-title = if title == auto {
    if c.lang == "zh" { [參考文獻] } else { [References] }
  } else {
    title
  }
  block(width: 100%, sticky: true, above: 0.65em, below: 0.34em)[
    #line(length: 100%, stroke: 1.4pt * s + line-color)
    #v(0.28em)
    #text(font: c.fonts, size: 0.90em, weight: "bold", fill: rgb("#3a3a36"))[#resolved-title]
  ]
  set text(size: 0.60em, fill: rgb("#3a3a36"))
  set par(leading: if c.lang == "zh" { 0.66em } else { 0.52em }, spacing: 0.34em, hanging-indent: 1.5em, first-line-indent: 0pt, justify: false)
  body
}

/// Main Poster Show Rule
#let sciposter(
  title: [Poster Title],
  authors: [Author Name],
  institute: none,
  email: none,
  left-logo: none,
  right-logo: none,
  takeaways: (),
  takeaways-label: auto,
  author-qr-url: none,
  author-qr-label: none,
  author-qrs: (),
  conference: none,
  foot-logo: none,
  qr-url: none,
  qr-label: none,
  paper: "a0",
  orientation: "portrait",
  columns: 3,
  lang: "zh",
  body-size: auto,
  font-scale: 1.0,
  font: auto,                 // Optional custom font family or tuple (e.g. `("Inter", "PingFang TC")`)
  mono-font: auto,            // Optional custom monospace font family
  preset: "kit",
  bg-theme: auto,             // Unified background theme: "clean" (default) | "wave" | "grid" | "split" | "kit"
  background: none,           // Optional full custom background override
  kit-bg: false,              // Silent legacy alias for `bg-theme: "kit"`
  body,
) = {
  // Input validation with clear, self-documenting messages
  let preset-key = lower(preset)
  assert(preset-key in poster-presets, message: "kitPoster: unknown preset `" + preset + "`. Choose one of: kit, navy, crimson, sienna.")
  let effective-bg = if bg-theme != auto { lower(bg-theme) } else if kit-bg { "kit" } else { "clean" }
  assert(effective-bg in ("clean", "wave", "grid", "split", "kit"), message: "kitPoster: unknown bg-theme `" + effective-bg + "`. Choose one of: clean, wave, grid, split, kit.")
  assert(columns in (2, 3), message: "kitPoster: `columns` must be 2 or 3 (got " + str(columns) + ").")
  if type(paper) == str {
    assert(lower(paper) in paper-sizes, message: "kitPoster: unknown paper `" + paper + "`. Choose one of: a0, a1, a2, a3, 90x120 (or pass `(width, height)`).")
  }

  let active-fonts = if font != auto { font } else { default-fonts }
  let active-mono = if mono-font != auto { mono-font } else { default-mono }
  let effective-bg = if effective-bg == "kit" { "wave" } else { effective-bg }
  let is-kit-bg = false
  let is-zh = lang == "zh"

  // Accept either plain string/content arrays or pre-formatted content for `authors` & `institute`
  let resolved-authors = if type(authors) == array {
    authors.map(a => box[#a]).join(if is-zh { [、] } else { [, ] })
  } else {
    authors
  }
  let resolved-institute = if type(institute) == array {
    institute.map(i => [#i]).join(linebreak())
  } else {
    institute
  }
  let sup-regex = regex("[⁰¹²³⁴⁵⁶⁷⁸⁹]+")

  // 1. Theme & Paper Geometry
  let pal = poster-presets.at(preset-key)
  let (bw, bh) = if type(paper) == str { paper-sizes.at(lower(paper)) } else { paper }
  let is-land = lower(orientation) == "landscape"
  let page-w = if is-land { calc.max(bw, bh) } else { calc.min(bw, bh) }
  let page-h = if is-land { calc.min(bw, bh) } else { calc.max(bw, bh) }
  let s = float(calc.min(page-w, page-h) / 839.6mm)

  let margin = 0.046 * calc.min(page-w, page-h)
  let text-w = page-w - 2 * margin
  let col-sep = 0.032 * text-w

  let resolved-author-qrs = if author-qrs.len() > 0 {
    author-qrs
  } else if author-qr-url != none and author-qr-url != "" {
    ((url: author-qr-url, label: author-qr-label),)
  } else {
    ()
  }
  let has-author-qr = resolved-author-qrs.len() > 0
  let has-footer-qr = qr-url != none and qr-url != ""
  let qr-sz = 34mm * s
  let foot-dy = 14mm * s
  let foot-h = if has-footer-qr { qr-sz + 10mm * s } else if conference != none or foot-logo != none { 22mm * s } else { 0mm }
  let banner-h = if is-kit-bg { page-w * (248.0 / 2400.0) } else { 0mm }
  let bottom-m = if is-kit-bg {
    calc.max(margin, 110mm * s)
  } else if foot-h > 0mm {
    calc.max(margin, foot-dy + foot-h + 11mm * s)
  } else {
    margin
  }

  let base-pt = (if body-size == auto { 32pt * s } else { body-size }) * font-scale
  let fs-title = (if is-land { 2.24 } else { 2.38 }) * base-pt

  // Dual-color vertical accent bar beside conference name
  let conf-block(max-w) = {
    let bar-w = 4.5mm * s
    grid(
      columns: (bar-w, 1fr),
      align: (left + horizon, left + horizon),
      gutter: 4.5mm * s,
      block(width: bar-w, height: 22mm * s, stroke: 1.5pt * s + ink-color, radius: 2pt * s, clip: true)[
        #grid(
          rows: (65%, 35%),
          block(width: 100%, height: 100%, fill: pal.primary),
          block(width: 100%, height: 100%, fill: pal.accent, stroke: (top: 1.2pt * s + ink-color)),
        )
      ],
      block(width: max-w - bar-w - 4.5mm * s, breakable: false)[
        #set par(leading: 0.48em, spacing: 0pt, first-line-indent: 0pt, justify: false)
        #text(font: active-fonts, size: 1.0 * base-pt, weight: "bold", fill: ink-color)[#conference]
      ],
    )
  }

  // 2. Unified Brite Footline (2.5pt #141414 top rule in BOTH Blank & Decorative modes)
  let foot-right = ()
  if foot-logo != none { foot-right.push(foot-logo) }
  if has-footer-qr {
    let qsh = 3.6pt * s
    foot-right.push(block(breakable: false)[
      #grid(
        columns: if qr-label != none { (auto, auto) } else { (auto,) },
        align: right + horizon,
        gutter: 5mm * s,
        ..if qr-label != none {
          (std.align(right)[
            #text(font: active-fonts, size: 1.0 * base-pt, weight: "medium", fill: ink-color)[
              #par(leading: 0.44em, spacing: 0pt, first-line-indent: 0pt, justify: false)[#qr-label]
            ]
          ],)
        } else { () },
        block(inset: (left: qsh, top: qsh))[
          #box(fill: shadow-color, radius: 4pt * s)[
            #move(dx: -qsh, dy: -qsh)[
              #box(fill: white, stroke: 2.0pt * s + ink-color, radius: 4pt * s, inset: 2.2mm * s)[#qr-code(qr-url, width: qr-sz)]
            ]
          ]
        ],
      )
    ])
  }
  let footline = if conference != none or foot-right.len() > 0 {
    let f-dy = if is-kit-bg { 51mm * s } else { foot-dy }
    let conf-max-w = if is-kit-bg { 232mm * s } else { 460mm * s }
    place(
      bottom + left,
      dx: margin,
      dy: -f-dy,
      block(width: text-w, stroke: (top: 2.5pt * s + ink-color), inset: (top: 4.5mm * s))[
        #grid(
          columns: (1fr, auto),
          align: (left + horizon, right + horizon),
          gutter: 10mm * s,
          [#if conference != none { conf-block(conf-max-w) }],
          [#if foot-right.len() > 0 { grid(columns: (auto,) * foot-right.len(), align: right + horizon, gutter: 12mm * s, ..foot-right) }],
        )
      ],
    )
  } else {
    none
  }

  // 3. Page Setup & Background Themes ("clean" | "wave" | "grid" | "split" | "kit" | custom `background`)
  let resolved-bg = if background != none {
    background
  } else {
    if effective-bg == "wave" {
      let wh = page-h * 0.24
      place(top + left, curve(
        fill: pal.primary.transparentize(88%),
        curve.move((0mm, 0mm)),
        curve.line((page-w, 0mm)),
        curve.line((page-w, wh * 0.72)),
        curve.cubic((page-w * 0.72, wh * 1.08), (page-w * 0.34, wh * 0.42), (0mm, wh * 0.86)),
        curve.close(),
      ))
      place(top + left, curve(
        fill: pal.accent.transparentize(82%),
        curve.move((0mm, 0mm)),
        curve.line((page-w, 0mm)),
        curve.line((page-w, wh * 0.48)),
        curve.cubic((page-w * 0.62, wh * 0.16), (page-w * 0.26, wh * 0.88), (0mm, wh * 0.56)),
        curve.close(),
      ))
      let bwh = page-h * 0.055
      place(bottom + left, curve(
        fill: pal.primary.transparentize(90%),
        curve.move((0mm, bwh)),
        curve.line((page-w, bwh)),
        curve.line((page-w, bwh * 0.22)),
        curve.cubic((page-w * 0.68, bwh * 0.78), (page-w * 0.32, 0mm), (0mm, bwh * 0.42)),
        curve.close(),
      ))
    } else if effective-bg == "grid" {
      let gstep = 18mm * s
      let grid-pat = tiling(size: (gstep, gstep))[
        #place(top + left, line(length: gstep, stroke: 0.55pt * s + pal.primary.transparentize(88%)))
        #place(top + left, line(angle: 90deg, length: gstep, stroke: 0.55pt * s + pal.primary.transparentize(88%)))
      ]
      place(top + left, rect(width: page-w, height: page-h, fill: grid-pat, stroke: none))
      place(top + left, rect(width: page-w, height: page-h * 0.14, fill: pal.tint.transparentize(35%), stroke: none))
    } else if effective-bg == "split" {
      place(top + left, rect(width: page-w, height: page-h * 0.105, fill: pal.tint, stroke: (bottom: 1.6pt * s + ink-color)))
    } else if is-kit-bg {
      place(top + left, [])
      place(center + horizon, dy: -(banner-h * 0.75), [])
      place(bottom + left, [])
    }
    // Signature 5.5mm Dual-Color Top Edge Trim
    place(
      top + left,
      block(width: page-w, height: 5.5mm * s, stroke: (bottom: 2.0pt * s + ink-color))[
        #grid(
          columns: (82%, 18%),
          block(width: 100%, height: 100%, fill: pal.primary),
          block(width: 100%, height: 100%, fill: pal.accent, stroke: (left: 1.8pt * s + ink-color)),
        )
      ],
    )
  }

  let cjk-regex = regex("[\u{3000}-\u{303F}\u{3400}-\u{4DBF}\u{4E00}-\u{9FFF}\u{F900}-\u{FAFF}\u{FF00}-\u{FFEF}]+")

  set page(
    width: page-w,
    height: page-h,
    fill: pal.bg,
    margin: (left: margin, right: margin, top: margin * 0.78, bottom: bottom-m),
    background: {
      if resolved-bg != none { resolved-bg }
      if footline != none {
        show cjk-regex: set text(size: 0.92em)
        footline
      }
    },
  )

  poster-ctx.update((lang: lang, scale: s, primary: pal.primary, accent: pal.accent, metric-hl: pal.metric-hl, tint: pal.tint, radius: pal.radius, fonts: active-fonts))

  // 4. Global Typography & APA 7th Defaults
  set text(
    font: active-fonts,
    size: base-pt,
    fill: ink-color,
    lang: lang,
    region: if lang == "zh" { "tw" } else { none },
    cjk-latin-spacing: auto,
    hyphenate: false,
  )
  set par(leading: if is-zh { 0.84em } else { 0.62em }, spacing: if is-zh { 1.04em } else { 0.88em }, first-line-indent: 0pt, justify: false)
  show "）。": [）#h(-0.32em)。]
  show "），": [）#h(-0.32em)，]
  show "）、": [）#h(-0.32em)、]
  show "）；": [）#h(-0.32em)；]
  show "）：": [）#h(-0.32em)：]
  show cjk-regex: set text(size: 0.92em)
  show strong: set text(weight: "bold")
  show raw: set text(font: active-mono, size: 0.90em)
  show math.equation: set text(font: ("Noto Sans Math", "New Computer Modern Math"))
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 0.60em, below: 0.60em)
  set bibliography(style: "apa")
  set list(indent: 0.35em, body-indent: 0.45em, spacing: if is-zh { 1.12em } else { 0.84em }, marker: text(fill: pal.primary, weight: "bold")[•])
  set enum(indent: 0.35em, body-indent: 0.45em, spacing: if is-zh { 1.12em } else { 0.84em })

  // 5. Section Headings: Split-Badge [1..6] section bar; clean unnumbered bold subheadings
  set heading(numbering: (..nums) => if nums.pos().len() == 1 { str(nums.pos().first()) } else { none })
  let h-rad = pal.radius * s

  show heading.where(level: 1): it => {
    let sh = 5.4pt * s
    let h1-lead = if is-zh { 0.48em } else { 0.36em }
    v(1.35em, weak: true)
    block(width: 100%, sticky: true, above: 1.35em, below: 0.95em, inset: (left: sh, top: sh))[
      #block(width: 100%, fill: shadow-color, radius: h-rad)[
        #move(dx: -sh, dy: -sh)[
          #context {
            let n-val = counter(heading).get().first()
            let num-str = str(n-val)
            block(width: 100%, stroke: 2.4pt * s + ink-color, radius: h-rad, clip: true, inset: 0pt)[
              #if it.numbering != none {
                grid(
                  columns: (1.70em, 1fr),
                  align: (center + horizon, left + horizon),
                  grid.cell(
                    fill: pal.accent,
                    stroke: (right: 2.4pt * s + ink-color),
                    inset: (y: 0.36em),
                  )[#text(font: active-fonts, size: 1.08 * base-pt, weight: "bold", fill: ink-color)[#num-str]],
                  grid.cell(
                    fill: pal.primary,
                    inset: (left: 0.62em, right: 0.55em, y: 0.36em),
                  )[
                    #set par(leading: h1-lead, spacing: 0pt, first-line-indent: 0pt, justify: false)
                    #text(font: active-fonts, size: 1.12 * base-pt, weight: "bold", fill: white)[#it.body]
                  ],
                )
              } else {
                block(width: 100%, fill: pal.primary, inset: (x: 0.75em, y: 0.36em))[
                  #set par(leading: h1-lead, spacing: 0pt, first-line-indent: 0pt, justify: false)
                  #text(font: active-fonts, size: 1.12 * base-pt, weight: "bold", fill: white)[#it.body]
                ]
              }
            ]
          }
        ]
      ]
    ]
  }
  show heading.where(level: 2): it => {
    let h2-lead = if is-zh { 0.56em } else { 0.42em }
    block(width: 100%, sticky: true, above: 0.72em, below: 0.34em)[
      #set par(leading: h2-lead, spacing: 0pt, first-line-indent: 0pt, justify: false)
      #text(font: active-fonts, size: 1.04 * base-pt, weight: "bold", fill: ink-color)[#it.body]
    ]
  }
  show heading.where(level: 3): it => {
    let h3-lead = if is-zh { 0.54em } else { 0.40em }
    block(width: 100%, sticky: true, above: 0.52em, below: 0.24em)[
      #set par(leading: h3-lead, spacing: 0pt, first-line-indent: 0pt, justify: false)
      #text(font: active-fonts, size: 1.0 * base-pt, weight: "bold", fill: ink-color)[#it.body]
    ]
  }

  // 6. Tier 1: Centered Display Title + Symmetric Circular Badges
  let title-el = layout(avail => {
    let probe(sz) = measure(width: avail.width, text(font: active-fonts, size: sz, weight: "bold")[
      #par(leading: 0.44em, spacing: 0pt)[#title]
    ]).height
    let h1 = probe(fs-title)
    let tfs = if h1 > fs-title * 3.6 { fs-title * 0.74 } else if h1 > fs-title * 2.5 { fs-title * 0.84 } else { fs-title }
    std.align(center + horizon)[#text(font: active-fonts, size: tfs, weight: "bold", fill: ink-color)[#par(leading: 0.44em, spacing: 0pt)[#title]]]
  })

  let has-any-logo = left-logo != none or right-logo != none
  let slot-w = 54mm * s
  block(width: 100%, above: 0pt, below: 0pt)[
    #if has-any-logo {
      grid(
        columns: (slot-w, 1fr, slot-w),
        align: (left + horizon, center + horizon, right + horizon),
        gutter: 8mm * s,
        if left-logo != none { left-logo } else { [] },
        title-el,
        if right-logo != none { right-logo } else { [] },
      )
    } else {
      title-el
    }
  ]
  v(21mm * s)

  // 7. Tier 2 & Multi-Column Body
  let col-w = (text-w - (columns - 1) * col-sep) / columns
  let right-w = if columns >= 3 { col-w } else { text-w * 0.36 }
  let left-w = text-w - right-w - col-sep

  let flatten-seq(c) = {
    if c.func() == [].func() { c.children.map(flatten-seq).flatten() } else { (c,) }
  }
  let split-col3(content) = {
    let kids = flatten-seq(content)
    let breaks = 0
    let cut = none
    for (i, ch) in kids.enumerate() {
      if ch.func() == colbreak {
        breaks += 1
        if breaks == 2 {
          cut = i
          break
        }
      }
    }
    if cut == none { return none }
    (kids.slice(0, cut).join(), kids.slice(cut + 1).join())
  }

  if takeaways.len() > 0 {
    let t-lbl = if takeaways-label != auto { takeaways-label } else if lang == "zh" { [核心發現 · KEY TAKEAWAYS] } else { [KEY TAKEAWAYS] }

    let left-hdr = [
      #set par(leading: 0.44em, spacing: 0pt, first-line-indent: 0pt, justify: false)
      #grid(
        columns: (auto, 1fr),
        align: (left + horizon, left + horizon),
        gutter: 0.45em,
        box(width: 0.48em, height: 0.48em, radius: 50%, fill: pal.accent, stroke: 1.4pt * s + ink-color),
        text(font: active-fonts, size: 0.86em, weight: "bold", fill: white, tracking: 0.04em)[#t-lbl],
      )
    ]
    let left-body = [
      #show super: set text(size: 0.64em)
      #for (i, pt) in takeaways.enumerate() [
        #block(width: 100%, above: 0pt, below: if i < takeaways.len() - 1 { 3.8mm * s } else { 0pt })[
          #grid(
            columns: (auto, 1fr),
            align: (left + top, left + top),
            gutter: 4.4mm * s,
            move(dy: 0.08em)[
              #box(width: 1.08em, height: 1.08em, radius: 50%, fill: pal.accent, stroke: 1.7pt * s + ink-color)[
                #std.align(center + horizon)[#text(font: active-fonts, size: 0.66 * base-pt, weight: "bold", fill: ink-color)[#(i + 1)]]
              ]
            ],
            [
              #set text(size: 1.05 * base-pt)
              #set par(leading: if is-zh { 0.72em } else { 0.50em }, spacing: 0pt)
              #pt
            ],
          )
        ]
      ]
    ]

    let author-fs = if is-zh { 1.34 * base-pt } else { 1.02 * base-pt }
    let right-hdr = [
      #show super: set text(fill: pal.primary, weight: "bold")
      #show sup-regex: set text(fill: pal.primary, weight: "bold")
      #set par(leading: if is-zh { 0.42em } else { 0.54em }, spacing: 0pt, first-line-indent: 0pt, justify: false)
      #text(font: active-fonts, size: author-fs, weight: "bold", fill: ink-color)[#resolved-authors]
    ]
    let right-body = [
      #show super: set text(fill: pal.primary, weight: "bold")
      #show sup-regex: set text(fill: pal.primary, weight: "bold")
      #let n-aqr = resolved-author-qrs.len()
      #let aqr-sz = if n-aqr >= 2 { 17.5mm * s } else { 21mm * s }
      #if resolved-institute != none [
        #text(size: 0.68 * base-pt, fill: ink-color)[#par(leading: if is-zh { 0.56em } else { 0.44em }, spacing: 0pt)[#resolved-institute]]
      ]
      #if email != none or has-author-qr [
        #if resolved-institute != none [
          #v(2.0mm * s)
          #line(length: 100%, stroke: 0.8pt * s + line-color)
          #v(2.0mm * s)
        ]
        #grid(
          columns: if has-author-qr { (1fr, auto) } else { (1fr,) },
          align: (left + horizon, right + horizon),
          gutter: 4.5mm * s,
          [
            #if email != none [
              #text(font: active-mono, size: 0.62 * base-pt, weight: "bold", fill: pal.primary)[#email]
            ]
          ],
          ..if has-author-qr {
            (
              grid(
                columns: (auto,) * n-aqr,
                align: center + top,
                gutter: 5.0mm * s,
                ..resolved-author-qrs.map(q => std.align(center)[
                  #qr-code(q.url, width: aqr-sz)
                  #if q.at("label", default: none) != none [
                    #v(0.8mm * s)
                    #text(font: active-fonts, size: 0.46 * base-pt, weight: "bold", fill: muted-color)[#par(leading: 0.34em, spacing: 0pt)[#q.label]]
                  ]
                ]),
              ),
            )
          } else { () },
        )
      ]
    ]

    let split = if columns == 3 { split-col3(body) } else { none }
    if split != none {
      let (col12, col3) = split
      grid(
        columns: (left-w, right-w),
        gutter: col-sep,
        align: (left + top, left + top),
        [
          #brite-card(s: s, tint: pal.primary, rad: pal.radius, header: left-hdr, above: 0pt, below: 8.5mm * s)[#left-body]
          #std.columns(2, gutter: col-sep)[#col12]
        ],
        [
          #brite-card(s: s, tint: pal.tint, rad: pal.radius, header: right-hdr, above: 0pt, below: 8.5mm * s)[#right-body]
          #col3
        ],
      )
    } else {
      context {
        let sh = 4.4pt * s
        let probe-l = brite-card(s: s, tint: pal.primary, rad: pal.radius, header: left-hdr, shadow: false)[#left-body]
        let probe-r = brite-card(s: s, tint: pal.tint, rad: pal.radius, header: right-hdr, shadow: false)[#right-body]
        let row-h = calc.max(measure(width: left-w - sh, probe-l).height, measure(width: right-w - sh, probe-r).height)
        block(width: 100%, above: 0pt, below: 9.5mm * s)[
          #grid(
            columns: (left-w, right-w),
            gutter: col-sep,
            brite-card(s: s, tint: pal.primary, rad: pal.radius, header: left-hdr, height: row-h, center-body: true)[#left-body],
            brite-card(s: s, tint: pal.tint, rad: pal.radius, header: right-hdr, height: row-h, center-body: true)[#right-body],
          )
        ]
      }
      std.columns(columns, gutter: col-sep)[#body]
    }
  } else {
    block(width: 100%, fill: rgb("#f3f2eb"), stroke: (bottom: 1pt * s + line-color), inset: (x: 8mm * s, y: 4.5mm * s), below: 8.5mm * s)[
      #show super: set text(fill: pal.primary, weight: "bold")
      #show sup-regex: set text(fill: pal.primary, weight: "bold")
      #text(font: active-fonts, size: 1.32 * base-pt, weight: "bold")[#resolved-authors]
      #if resolved-institute != none { v(2.4mm * s); text(size: 0.74 * base-pt, fill: rgb("#42423d"))[#resolved-institute] }
      #if email != none { h(0.8em); text(font: active-mono, size: 0.68 * base-pt, weight: "bold", fill: pal.primary)[#email] }
    ]
    std.columns(columns, gutter: col-sep)[#body]
  }
}
