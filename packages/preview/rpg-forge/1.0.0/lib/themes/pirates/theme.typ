// "pirates": an old sea chart (parchment, rhumb lines, compass rose, chequered
// border), navy ink, blood red and gold, rope frames, and doubloons as bullets.
//
// Fonts (free, SIL Open Font License): Pirata One (titles), IM Fell English SC
// (headings), Alegreya (body). When they are missing, Typst falls back to the
// embedded fonts.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// Hemp colour of the ropes.
#let _hemp = rgb("#a9824a")

// A paint that looks like twisted rope: use it as a stroke or a fill.
//   stroke: 3pt + rope-paint(_hemp)
#let rope-paint(color, size: 3.2pt) = tiling(size: (size, size), {
  place(rect(width: size, height: size, fill: color, stroke: none))
  place(line(start: (0pt, size), end: (size, 0pt), stroke: 0.8pt + color.darken(45%)))
  place(line(start: (-size / 2, size / 2), end: (size / 2, -size / 2), stroke: 0.8pt + color.darken(45%)))
  place(line(start: (size / 2, size * 1.5), end: (size * 1.5, size / 2), stroke: 0.8pt + color.darken(45%)))
})

// A horizontal rope of the given thickness.
#let rope(height: 3.5pt, color: _hemp) = rect(width: 100%, height: height, stroke: none, fill: rope-paint(color))

// Page: parchment darkening at the edges, rhumb lines radiating from a compass
// rose, and a chequered border like the latitude scale of a chart.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(25%), paper, paper.darken(20%), center: (50%, 45%), radius: 85%)))
  // Rhumb lines from the compass rose.
  let (cx, cy) = (74%, 76%)
  for i in range(32) {
    let strong = calc.rem(i, 4) == 0
    place(top + left, dx: cx, dy: cy, line(angle: i * 11.25deg, length: 40cm,
      stroke: (if strong { 0.5pt } else { 0.3pt }) + colors.primary.transparentize(if strong { 82% } else { 90% })))
  }
  let rose = 5.2cm
  place(top + left, dx: cx - rose / 2, dy: cy - rose / 2, box(width: rose, height: rose,
    ornament("compass", colors.primary.transparentize(65%), paper: paper.lighten(20%), width: 100%)))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  // Chequered border between two thin rules.
  let edge = 0.85cm
  let cell = 9pt
  let checks = tiling(size: (2 * cell, 2 * cell), {
    place(rect(width: 2 * cell, height: 2 * cell, fill: paper, stroke: none))
    place(rect(width: cell, height: cell, fill: colors.primary, stroke: none))
    place(dx: cell, dy: cell, rect(width: cell, height: cell, fill: colors.primary, stroke: none))
  })
  place(top + left, dx: edge, dy: edge,
    rect(width: 100% - 2 * edge, height: 100% - 2 * edge, stroke: 3pt + checks))
  for (d, w) in ((edge - 2.2pt, 0.5pt), (edge + 2.2pt, 0.5pt)) {
    place(top + left, dx: d, dy: d,
      rect(width: 100% - 2 * d, height: 100% - 2 * d, stroke: w + colors.primary))
  }
}

// Separator: an anchor between two ropes.
#let _separator(theme) = box(width: 55%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.5em, align: horizon,
  rope(height: 3pt),
  box(height: 1.3em, ornament("anchor", theme.colors.primary, height: 100%)),
  rope(height: 3pt)))

// Headings: level 1 in the display font over a rope.
#let _heading(theme, it) = {
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1em, sticky: true, {
      text(font: theme.fonts.display, size: 1.25em, weight: "regular", it.body)
      v(0.2em, weak: true)
      rope()
    })
  } else {
    it
  }
}

#let pirates = (
  name: "pirates",
  fonts: (
    body: ("Alegreya", "Libertinus Serif"),
    heading: ("IM FELL English SC", "Libertinus Serif"),
    display: ("Pirata One", "Libertinus Serif"),
    mono: ("DejaVu Sans Mono",),
  ),
  sizes: (
    body: 10.5pt,
    title: 40pt,
    subtitle: 14pt,
    h1: 18pt,
    h2: 13.5pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#241a10"),
    paper: rgb("#ecdcb3"),
    primary: rgb("#1f2d3d"),     // navy ink
    on-primary: rgb("#f3e7c9"),
    secondary: rgb("#8e1b1b"),   // blood red
    accent: rgb("#b8892b"),      // doubloon gold
    muted: rgb("#6e5d47"),
    table-stripe: rgb("#e0cb9f"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(0.85cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.2cm, top: 2.5cm, bottom: 2.5cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.6cm,   // gm-screen: inside the chequered border
  ),
  frames: (
    // A box tied with rope, title on a coloured band.
    callout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(35%),
      stroke: 3pt + rope-paint(_hemp),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-fill: accent,
      title-align: center,
    ),
    sidebar: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(30%),
      stroke: 0.9pt + theme.colors.primary,
      inner-stroke: 0.4pt + theme.colors.primary,
      radius: 0pt,
      inset: (x: 12pt, y: 9pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
      title-align: center,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: (y: 2.5pt + rope-paint(_hemp, size: 2.6pt)),
      radius: 0pt,
      inset: (x: 10pt, y: 9pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(50%),
      stroke: (y: 2.5pt + theme.colors.primary),
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.secondary.transparentize(92%),
      stroke: (left: 3pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
    ),
    // A scrap of treasure map: pale paper, dashed border, title in the display font.
    handout: (theme, accent) => (
      fill: rgb("#f6ead0"),
      stroke: (paint: theme.colors.muted, thickness: 0.8pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 13pt, y: 11pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
      title-font: theme.fonts.display,
      title-align: center,
    ),
  ),
  ornaments: (
    heading-rule: false,
    separator: _separator,
    // Bullets per nesting level: gold doubloons, then small coins, then a dash.
    list-markers: theme => (
      bullet(ornament("doubloon", theme.colors.accent, second: theme.colors.accent.darken(40%), paper: white, height: 100%), height: 0.75em, raise: -0.06em),
      bullet(ornament("coin", theme.colors.accent, second: theme.colors.accent.darken(40%), height: 100%), height: 0.5em),
      text(fill: theme.colors.muted, [–]),
    ),
    enum-numbering: theme => n => text(font: theme.fonts.display, fill: theme.colors.secondary, size: 1.1em, [#n.]),
    // Term lists: the term in IM Fell small capitals, blood red, then a small anchor.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "regular", fill: theme.colors.secondary, t),
      separator: [~#box(height: 0.8em, baseline: 0.1em, ornament("anchor", theme.colors.primary, height: 100%))~],
    ),
  ),
  components: (
    heading: _heading,
  ),
)
