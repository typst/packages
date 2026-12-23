// "fantasy": parchment, oxblood and gold, with ornamented frames.
//
// Fonts (free, SIL Open Font License): Cinzel, Cinzel Decorative, EB Garamond.
// When they are missing, Typst falls back to the embedded fonts.

#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet

// Loads an SVG ornament of this theme, recoloured with `color`.
#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// Page: parchment gradient and a thin gold border with corner flourishes.
#let _page-background(theme) = {
  let paper = _paper(theme)
  let accent = theme.colors.accent
  let edge = 1cm       // distance between the border and the page edge
  let corner = 1.3cm
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(35%), paper, paper.darken(8%), radius: 90%)))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let accent = theme.colors.accent
  let edge = 1cm       // distance between the border and the page edge
  let corner = 1.3cm
  place(top + left, dx: edge, dy: edge,
    rect(width: 100% - 2 * edge, height: 100% - 2 * edge, stroke: 0.6pt + accent))
  place(top + left, dx: edge + 2.5pt, dy: edge + 2.5pt,
    rect(width: 100% - 2 * edge - 5pt, height: 100% - 2 * edge - 5pt, stroke: 0.3pt + accent))
  for (alignment, sx, sy, dx, dy) in (
    (top + left, 100%, 100%, edge, edge),
    (top + right, -100%, 100%, -edge, edge),
    (bottom + left, 100%, -100%, edge, -edge),
    (bottom + right, -100%, -100%, -edge, -edge),
  ) {
    place(alignment, dx: dx, dy: dy, box(width: corner, height: corner,
      scale(x: sx, y: sy, ornament("corner", accent, width: 100%))))
  }
}

// Headings: level 1 centred in capitals with a flourish below.
#let _heading(theme, it) = {
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1.1em, sticky: true, align(center, {
      text(tracking: 0.06em, upper(it.body))
      v(0.1em, weak: true)
      box(width: 70%, ornament("divider", theme.colors.accent, paper: _paper(theme), width: 100%))
    }))
  } else {
    it
  }
}

#let fantasy = (
  name: "fantasy",
  fonts: (
    body: ("EB Garamond", "Libertinus Serif"),
    heading: ("Cinzel", "Libertinus Serif"),
    display: ("Cinzel Decorative", "Cinzel", "Libertinus Serif"),
    mono: ("DejaVu Sans Mono",),
  ),
  sizes: (
    body: 10.5pt,
    title: 32pt,
    subtitle: 14pt,
    h1: 17pt,
    h2: 13pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#2b1d12"),
    paper: rgb("#f3e6c8"),
    primary: rgb("#6e1d18"),     // oxblood
    on-primary: rgb("#f8efd9"),
    secondary: rgb("#5a4632"),   // brown
    accent: rgb("#a97c2a"),      // old gold
    muted: rgb("#7d6a55"),
    table-stripe: rgb("#e6d3a8"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(1cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.2cm, top: 2.6cm, bottom: 2.6cm),
    column-gutter: 0.9cm,
    screen-margin: 1.8cm,   // gm-screen: clear of the corner flourishes
    header-rule: false,
  ),
  frames: (
    callout: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(55%),
      stroke: 0.9pt + theme.colors.accent,
      inner-stroke: 0.4pt + theme.colors.accent,
      radius: 0pt,
      inset: (x: 11pt, y: 7pt),
      corners: ornament("corner", theme.colors.accent, width: 100%),
      corner-size: 15pt,
      title-fill: accent,
      title-align: center,
      title-case: "upper",
    ),
    sidebar: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(30%),
      stroke: 0.9pt + theme.colors.accent,
      radius: 0pt,
      inset: (x: 13pt, y: 10pt),
      corners: ornament("corner", theme.colors.accent, width: 100%),
      corner-size: 18pt,
      title-style: "inline",
      title-fill: accent,
      title-align: center,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: (y: 0.8pt + theme.colors.accent),
      inner-stroke: (y: 0.4pt + theme.colors.accent),
      inner-gap: 2pt,
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(55%),
      stroke: (y: 2.5pt + theme.colors.primary),
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(55%),
      stroke: (left: 3pt + accent),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: accent,
    ),
    // An old letter: lighter paper, dashed gold border to cut along.
    handout: (theme, accent) => (
      fill: theme.colors.on-primary,
      stroke: (paint: theme.colors.accent, thickness: 0.8pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 14pt, y: 12pt),
      corners: ornament("corner", theme.colors.accent, width: 100%),
      corner-size: 14pt,
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-align: center,
    ),
  ),
  ornaments: (
    // Swashes of Cinzel Decorative, drawn beyond the width of the letter
    // (xMax - advance width of the glyphs, in em).
    drop-cap-overhang: (
      A: 0.234, G: 0.271, K: 0.291, L: 0.526, M: 0.181, N: 0.213, Q: 0.636, R: 0.296,
      U: 0.121, V: 0.251, W: 0.251, X: 0.145, Y: 0.041, Z: 0.361,
      "À": 0.234, "Á": 0.234, "Â": 0.234, "Ã": 0.234, "Ä": 0.234, "Å": 0.234,
      "Ñ": 0.213, "Ù": 0.121, "Ú": 0.121, "Û": 0.121, "Ü": 0.121, "Ý": 0.041,
    ),
    heading-rule: false,
    separator: theme => box(width: 55%,
      ornament("divider", theme.colors.accent, paper: _paper(theme), width: 100%)),
    // Bullets per nesting level: gold lozenges, then a dash.
    list-markers: theme => (
      bullet(ornament("bullet", theme.colors.accent, paper: _paper(theme), height: 100%)),
      bullet(ornament("bullet-small", theme.colors.accent, height: 100%), height: 0.55em),
      text(fill: theme.colors.accent, [–]),
    ),
    // Numbers of numbered lists, in the heading font.
    enum-numbering: theme => n => text(font: theme.fonts.heading, weight: "bold", fill: theme.colors.primary, [#n.]),
    // Term lists: the term in bold Cinzel, then a small gold lozenge.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "bold", fill: theme.colors.primary, t),
      separator: [~#bullet(ornament("bullet-small", theme.colors.accent, height: 100%), height: 0.55em)~],
    ),
  ),
  components: (
    heading: _heading,
  ),
)
