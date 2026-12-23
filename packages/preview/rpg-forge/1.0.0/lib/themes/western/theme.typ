// "western": dusty paper, barn red and leather brown, turquoise accents,
// a "wanted poster" page border with sheriff stars, and cartridges and bullet holes as bullets.
//
// Fonts (free, SIL Open Font License): Rye (titles), Old Standard TT (body).
// When they are missing, Typst falls back to the embedded fonts.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// Page: sun-faded paper and a thick-and-thin border with a sheriff star in each corner.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  let edge = 0.9cm
  let star = 1.15cm
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(30%), paper, paper.darken(10%), center: (45%, 40%), radius: 95%)))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  let edge = 0.9cm
  let star = 1.15cm
  place(top + left, dx: edge, dy: edge,
    rect(width: 100% - 2 * edge, height: 100% - 2 * edge, stroke: 2.2pt + colors.secondary))
  place(top + left, dx: edge + 4pt, dy: edge + 4pt,
    rect(width: 100% - 2 * edge - 8pt, height: 100% - 2 * edge - 8pt, stroke: 0.5pt + colors.secondary))
  for (alignment, dx, dy) in (
    (top + left, edge - star / 2, edge - star / 2),
    (top + right, -edge + star / 2, edge - star / 2),
    (bottom + left, edge - star / 2, -edge + star / 2),
    (bottom + right, -edge + star / 2, -edge + star / 2),
  ) {
    place(alignment, dx: dx, dy: dy, box(width: star, height: star,
      ornament("star", colors.secondary, paper: paper, width: 100%)))
  }
}

// Separator: two rules, a turquoise star, two rules.
#let _separator(theme) = {
  let colors = theme.colors
  box(width: 55%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.4em, align: horizon,
    stack(spacing: 1.6pt, line(length: 100%, stroke: 1.2pt + colors.secondary), line(length: 100%, stroke: 0.4pt + colors.secondary)),
    box(height: 0.9em, ornament("star-small", colors.accent, height: 100%)),
    stack(spacing: 1.6pt, line(length: 100%, stroke: 1.2pt + colors.secondary), line(length: 100%, stroke: 0.4pt + colors.secondary)),
  ))
}

// Headings: level 1 centred in capitals between thick-and-thin rules, like a poster.
#let _heading(theme, it) = {
  let colors = theme.colors
  if it.level == 1 {
    let rules(top) = stack(spacing: 1.8pt,
      line(length: 100%, stroke: (if top { 1.4pt } else { 0.4pt }) + colors.secondary),
      line(length: 100%, stroke: (if top { 0.4pt } else { 1.4pt }) + colors.secondary))
    block(width: 100%, above: 1.8em, below: 1.1em, sticky: true,
      stack(spacing: 0.35em, rules(true), align(center, text(tracking: 0.05em, upper(it.body))), rules(false)))
  } else {
    it
  }
}

#let western = (
  name: "western",
  fonts: (
    body: ("Old Standard TT", "Libertinus Serif"),
    heading: ("Rye", "Libertinus Serif"),
    display: ("Rye", "Libertinus Serif"),
    mono: ("DejaVu Sans Mono",),
    // Rye declares a wrong cap height: use the real glyph bounds instead.
    top-edge: (heading: "bounds", display: "bounds"),
  ),
  sizes: (
    body: 10.5pt,
    title: 34pt,
    subtitle: 14pt,
    h1: 18pt,
    h2: 13pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#2e1f14"),
    paper: rgb("#f1e4c8"),
    primary: rgb("#8b2a1a"),     // barn red
    on-primary: rgb("#f8eedb"),
    secondary: rgb("#5b3a22"),   // saddle leather
    accent: rgb("#2a7f86"),      // turquoise
    muted: rgb("#7b6650"),
    table-stripe: rgb("#e6d3ad"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(0.9cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.2cm, top: 2.6cm, bottom: 2.6cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.8cm,   // gm-screen: clear of the corner stars
  ),
  frames: (
    // A small "wanted" poster: thick-and-thin border, red title band.
    callout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(35%),
      stroke: 1.8pt + theme.colors.secondary,
      inner-stroke: 0.5pt + theme.colors.secondary,
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-fill: accent,
      title-align: center,
      title-case: "upper",
    ),
    // A leather patch with stitching.
    sidebar: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(20%),
      stroke: 1pt + theme.colors.secondary,
      inner-stroke: (paint: theme.colors.secondary, thickness: 0.7pt, dash: "dashed"),
      inner-gap: 3pt,
      radius: 3pt,
      inset: (x: 11pt, y: 9pt),
      title-style: "inline",
      title-fill: accent,
      title-align: center,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: (left: 3pt + theme.colors.primary),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(50%),
      stroke: (y: 2.5pt + theme.colors.secondary),
      inner-stroke: (y: 0.5pt + theme.colors.secondary),
      inner-gap: 2pt,
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.accent.transparentize(90%),
      stroke: (left: 3pt + theme.colors.accent),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: theme.colors.accent,
    ),
    // A telegram: pale paper, typewriter title, dashed border to cut along.
    handout: (theme, accent) => (
      fill: rgb("#fbf6e8"),
      stroke: (paint: theme.colors.secondary, thickness: 0.8pt, dash: "dashed"),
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
    // Bullets per nesting level: cartridges lying down, then bullet holes, then a dash.
    list-markers: theme => (
      bullet(ornament("bullet", theme.colors.secondary, paper: _paper(theme).lighten(60%), height: 100%), height: 0.45em, raise: 0.08em),
      bullet(ornament("bullet-hole", theme.colors.secondary, paper: _paper(theme).lighten(50%), height: 100%), height: 0.8em, raise: -0.1em),
      text(fill: theme.colors.secondary, [–]),
    ),
    enum-numbering: theme => n => text(font: theme.fonts.heading, fill: theme.colors.primary, [#n.]),
    // Term lists: the term in Rye, barn red, then a small turquoise star.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "regular", fill: theme.colors.primary, t),
      separator: [~#box(height: 0.7em, baseline: 0.05em, ornament("star-small", theme.colors.accent, height: 100%))~],
    ),
  ),
  components: (
    heading: _heading,
  ),
)
