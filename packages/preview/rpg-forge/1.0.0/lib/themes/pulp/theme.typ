// "pulp": two-fisted adventure in the 1930s. Kraft paper, a travel map with a
// dotted flight route, poster titles with a drop shadow, fedora bullets and
// "X marks the spot" marks.
//
// Fonts (free): Alfa Slab One (titles), Oswald (headings), Libre Baskerville
// (body), all SIL Open Font License, and Special Elite (typewriter, Apache 2.0).
// When they are missing, Typst falls back to the embedded fonts.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet
#import "../../utils.typ": join-names
#import "../../i18n/i18n.typ": translate

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// A dashed travel route ending with an "X", as wide as its container.
#let _route(theme, thickness: 1.4pt) = grid(columns: (1fr, auto), column-gutter: 0.25em, align: horizon,
  line(length: 100%, stroke: (paint: theme.colors.primary, thickness: thickness, dash: (4pt, 3pt), cap: "round")),
  box(height: 0.75em, ornament("x-mark", theme.colors.primary, height: 100%)))

// Poster text: the text over an offset copy in the accent colour. Both copies
// are blocks of the same width and alignment, so that they break into lines
// the same way.
#let _shadowed(theme, offset: 0.06em, alignment: start, body) = block(width: 100%, {
  place(dx: offset, dy: offset, block(width: 100%, align(alignment, text(fill: theme.colors.accent, body))))
  align(alignment, body)
})

// Page: kraft paper, a faint map grid, a dotted flight route with a plane,
// and a double border.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(25%), paper, paper.darken(14%), center: (40%, 35%), radius: 90%)))
  // Map grid: meridians and parallels every 3 cm.
  for i in range(1, 20) {
    place(top + left, dx: i * 3cm, line(angle: 90deg, length: 100%, stroke: 0.3pt + colors.secondary.transparentize(88%)))
  }
  for i in range(1, 20) {
    place(top + left, dy: i * 3cm, line(length: 100%, stroke: 0.3pt + colors.secondary.transparentize(88%)))
  }
  // Flight route across the page, ending with a plane. Positions are relative,
  // measured on A4, so that the route fits any page.
  let x(l) = l / 21cm * 100%
  let y(l) = l / 29.7cm * 100%
  place(top + left, curve(
    stroke: (paint: colors.primary.transparentize(80%), thickness: 1.6pt, dash: (6pt, 5pt), cap: "round"),
    curve.move((x(2.2cm), y(26cm))),
    curve.cubic((x(6cm), y(20cm)), (x(3cm), y(13cm)), (x(10cm), y(11cm))),
    curve.cubic(none, (x(17cm), y(7cm)), (x(15.6cm), y(3.6cm))),
  ))
  place(top + left, dx: x(2.2cm) - 0.35cm, dy: y(26cm) - 0.35cm, box(width: 0.7cm,
    ornament("x-mark", colors.primary.transparentize(65%), width: 100%)))
  place(top + left, dx: x(15.6cm) - 0.7cm, dy: y(3.6cm) - 1.1cm, rotate(-80deg, box(width: 1.4cm,
    ornament("plane", colors.secondary.transparentize(70%), paper: paper, width: 100%))))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  // Double border.
  let edge = 0.8cm
  place(top + left, dx: edge, dy: edge,
    rect(width: 100% - 2 * edge, height: 100% - 2 * edge, stroke: 1.6pt + colors.secondary))
  place(top + left, dx: edge + 3pt, dy: edge + 3pt,
    rect(width: 100% - 2 * edge - 6pt, height: 100% - 2 * edge - 6pt, stroke: 0.4pt + colors.secondary))
}

// Separator: a dotted route with a plane in the middle.
#let _separator(theme) = {
  let dashes = line(length: 100%, stroke: (paint: theme.colors.primary, thickness: 1.2pt, dash: (3pt, 3pt), cap: "round"))
  box(width: 50%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.4em, align: horizon,
    dashes, box(height: 1.1em, ornament("plane", theme.colors.secondary, paper: _paper(theme), height: 100%)), dashes))
}

// Headings: level 1 as a poster title with a shadow over a dotted route,
// level 2 in spaced capitals.
#let _heading(theme, it) = {
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1em, sticky: true, {
      text(font: theme.fonts.display, weight: "regular", _shadowed(theme, upper(it.body)))
      v(0.25em, weak: true)
      _route(theme)
    })
  } else if it.level == 2 {
    block(above: 1.4em, below: 0.7em, sticky: true,
      text(tracking: 0.04em, weight: "semibold", upper(it.body)))
  } else {
    it
  }
}

// Title page: a movie poster, with sun rays behind the title.
#let _title-page(theme, info) = {
  let colors = theme.colors
  set par(justify: false)
  // Sun rays from behind the title: a conic gradient with hard stops.
  let rays = 36
  let stops = range(rays).map(i => {
    let c = if calc.even(i) { colors.accent.transparentize(78%) } else { colors.accent.transparentize(100%) }
    ((c, i / rays * 100%), (c, (i + 1) / rays * 100%))
  }).flatten().chunks(2)
  place(center + horizon, dy: -2.5cm, rect(width: 42cm, height: 42cm, stroke: none,
    fill: gradient.conic(..stops, center: (50%, 50%))))
  align(center + horizon, {
    v(1fr)
    if info.title != none {
      text(font: theme.fonts.display, size: theme.sizes.title * 1.25, fill: colors.primary,
        _shadowed(theme, offset: 0.05em, alignment: center, upper(info.title)))
    }
    if info.subtitle != none {
      v(1em)
      box(fill: colors.secondary, inset: (x: 1.2em, y: 0.5em),
        text(font: theme.fonts.heading, size: theme.sizes.subtitle, fill: colors.on-primary, tracking: 0.08em, upper(info.subtitle)))
    }
    v(1.5fr)
    if info.authors.len() > 0 {
      context text(font: theme.fonts.heading, size: theme.sizes.subtitle, fill: colors.ink, tracking: 0.05em,
        upper(join-names(info.authors, translate("author-and"))))
    }
    if info.date != none {
      linebreak()
      text(fill: colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date })
    }
    v(0.5fr)
  })
}

#let pulp = (
  name: "pulp",
  fonts: (
    body: ("Libre Baskerville", "Libertinus Serif"),
    heading: ("Oswald", "Libertinus Serif"),
    display: ("Alfa Slab One", "Libertinus Serif"),
    mono: ("Special Elite", "DejaVu Sans Mono"),
  ),
  sizes: (
    body: 9.5pt,
    title: 36pt,
    subtitle: 13pt,
    h1: 19pt,
    h2: 12.5pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#2b2118"),
    paper: rgb("#efe1c1"),
    primary: rgb("#a8321c"),     // adventure red
    on-primary: rgb("#f7edd5"),
    secondary: rgb("#4a3322"),   // fedora brown
    accent: rgb("#d4921f"),      // desert sun
    muted: rgb("#7d6a52"),
    table-stripe: rgb("#e3cfa4"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(0.8cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.1cm, top: 2.5cm, bottom: 2.5cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.5cm,   // gm-screen: inside the double border
  ),
  frames: (
    // A shipping-crate label: thick brown border, red title band.
    callout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: 1.8pt + theme.colors.secondary,
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-fill: accent,
      title-case: "upper",
    ),
    // A page of the field journal: ruled border, title in red.
    sidebar: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(25%),
      stroke: (left: 3pt + theme.colors.accent, rest: 0.6pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 12pt, y: 9pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-case: "upper",
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(25%),
      stroke: (left: 3pt + theme.colors.primary),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(45%),
      stroke: (y: 2.2pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.accent.transparentize(85%),
      stroke: (paint: theme.colors.primary, thickness: 1pt, dash: (4pt, 3pt)),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
    ),
    // A telegram: pale paper, typewriter title.
    handout: (theme, accent) => (
      fill: rgb("#f8f0dc"),
      stroke: 0.8pt + theme.colors.muted,
      radius: 0pt,
      inset: (x: 13pt, y: 11pt),
      title-style: "inline",
      title-fill: theme.colors.ink,
      title-font: theme.fonts.mono,
      title-case: "upper",
      title-align: center,
    ),
  ),
  ornaments: (
    heading-rule: false,
    separator: _separator,
    // Bullets per nesting level: fedoras, then red crosses, then a dash.
    list-markers: theme => (
      bullet(ornament("fedora", theme.colors.secondary, second: theme.colors.primary, paper: white, height: 100%), height: 0.55em, raise: 0.02em),
      bullet(ornament("x-mark", theme.colors.primary, height: 100%), height: 0.5em, raise: 0.05em),
      text(fill: theme.colors.secondary, [–]),
    ),
    enum-numbering: theme => n => text(font: theme.fonts.display, fill: theme.colors.primary, [#n.]),
    // Term lists: the term in Oswald capitals, then a small red cross.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "semibold", fill: theme.colors.secondary, tracking: 0.03em, upper(t)),
      separator: [~#box(height: 0.55em, baseline: -0.05em, ornament("x-mark", theme.colors.primary, height: 100%))~],
    ),
  ),
  components: (
    heading: _heading,
    title-page: _title-page,
  ),
)
