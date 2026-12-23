// "steampunk": brass, steam and coal smoke. Soot-stained paper framed by a
// brass pipe with its flanges, a pressure gauge and a valve; meshing
// cogwheels; screwed plates, mahogany and verdigris.
//
// Fonts (free): Smythe (titles) and Alegreya (labels and body), both SIL Open
// Font License, and Special Elite (typewriter, Apache 2.0). When they are
// missing, Typst falls back to the embedded fonts.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet
#import "../../utils.typ": join-names
#import "../../i18n/i18n.typ": translate

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// The dark outline of the brass parts.
#let _outline(theme) = theme.colors.accent.darken(55%)

#let _gauge(theme, ..args) = ornament("gauge", theme.colors.accent, second: _outline(theme),
  paper: _paper(theme).lighten(50%), ..args)
#let _valve(theme, ..args) = ornament("valve", theme.colors.primary, second: _outline(theme), ..args)
#let _screw(theme, ..args) = ornament("screw", theme.colors.accent.lighten(20%), second: _outline(theme), ..args)

// Polished brass, across a pipe or a plate.
#let _brass(theme, dir: ttb) = {
  let c = theme.colors.accent
  gradient.linear(dir: dir, (c.darken(25%), 0%), (c.lighten(55%), 30%), (c, 60%), (c.darken(40%), 100%))
}

// A horizontal pipe as wide as its container, with a flange at each end.
#let _pipe(theme, height: 5pt, right-flange: true) = box(width: 100%, height: height * 1.8, {
  let edge = 0.4pt + _outline(theme)
  place(horizon, rect(width: 100%, height: height, fill: _brass(theme), stroke: edge))
  for side in if right-flange { (left, right) } else { (left,) } {
    place(side + horizon, rect(width: height * 0.7, height: height * 1.8, radius: 0.6pt, fill: _brass(theme), stroke: edge))
  }
})

// Page: paper darkened by smoke at the edges, meshing cogwheels in a corner.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(35%), paper, paper.darken(22%), center: (45%, 42%), radius: 88%)))
  place(bottom + right, dx: 1.2cm, dy: 0.6cm, box(width: 10cm,
    ornament("gears", colors.primary.transparentize(88%), width: 100%)))
  place(top + left, dx: -1.6cm, dy: -1.2cm, rotate(180deg, box(width: 6.5cm,
    ornament("gears", colors.primary.transparentize(91%), width: 100%))))
}

#let _edge = 0.85cm     // from the page edge to the axis of the pipe
#let _bend = 0.55cm     // radius of the elbows

// The frame of the page, drawn over the backdrop of gm-screen panels: a brass
// pipe, a valve on the left and a gauge on the right.
#let _page-border(theme) = {
  let c = theme.colors.accent
  let dark = _outline(theme)
  // The pipe: superimposed strokes, from the outline to the highlight.
  for (width, paint, shift) in (
    (6.4pt, dark, 0pt),
    (5.4pt, c.darken(15%), 0pt),
    (3.4pt, c, -0.4pt),
    (1.1pt, c.lighten(60%), -1pt),
  ) {
    place(top + left, dx: _edge + shift, dy: _edge + shift,
      rect(width: 100% - 2 * _edge, height: 100% - 2 * _edge, radius: _bend, stroke: width + paint))
  }
  // Flanges on both sides of each elbow.
  let (long, thick) = (10pt, 3.6pt)
  let offset = _edge + _bend + 2pt
  let flange(..size, dir: ttb) = rect(..size, radius: 0.8pt, fill: _brass(theme, dir: dir), stroke: 0.4pt + dark)
  for (v, sy) in ((top, 1), (bottom, -1)) {
    for (h, sx) in ((left, 1), (right, -1)) {
      place(v + h, dx: sx * offset, dy: sy * (_edge - long / 2), flange(width: thick, height: long))
      place(v + h, dx: sx * (_edge - long / 2), dy: sy * offset, flange(width: long, height: thick, dir: ltr))
    }
  }
  // Valve and gauge, screwed on the vertical pipes.
  let size = 1.35cm
  for (side, dx, part) in ((left, _edge - size / 2, _valve), (right, size / 2 - _edge, _gauge)) {
    for dy in (-size / 2 - 3pt, size / 2 + 3pt) {
      place(side + horizon, dx: if side == left { _edge - long / 2 } else { long / 2 - _edge }, dy: dy,
        flange(width: long, height: thick, dir: ltr))
    }
    place(side + horizon, dx: dx, box(width: size, height: size, part(theme, width: 100%)))
  }
}

// Separator: a valve on a pipe.
#let _separator(theme) = box(width: 50%, height: 1.5em, {
  place(horizon, _pipe(theme, height: 3.2pt))
  place(center + horizon, box(height: 1.5em, _valve(theme, height: 100%)))
})

// Headings: level 1 over a pipe that ends in a gauge, level 2 underlined.
#let _heading(theme, it) = {
  let colors = theme.colors
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 0.7em, sticky: true, inset: (bottom: 0.32em), {
      stack(spacing: 0.3em,
        pad(right: 1.5em, text(font: theme.fonts.display, size: 1.15em, weight: "regular", tracking: 0.02em, it.body)),
        _pipe(theme, height: 3.6pt, right-flange: false))
      place(bottom + right, dy: 0.32em, box(height: 1.25em, _gauge(theme, height: 100%)))
    })
  } else if it.level == 2 {
    block(above: 1.4em, below: 0.7em, sticky: true, stroke: (bottom: 0.7pt + colors.accent), inset: (bottom: 0.22em),
      text(font: theme.fonts.display, fill: colors.secondary, weight: "regular", it.body))
  } else {
    set text(font: theme.fonts.display, weight: "regular")
    it
  }
}

// Title page: the title engraved on a brass plate, in front of the cogwheels.
#let _title-page(theme, info) = {
  let colors = theme.colors
  let dark = _outline(theme)
  set par(justify: false)
  place(center + horizon, dy: -2.2cm, box(width: 115%,
    ornament("gears", colors.primary.transparentize(78%), width: 100%)))
  align(center + horizon, {
    box(height: 3cm, _gauge(theme, height: 100%))
    v(0.8em)
    if info.title != none {
      block(width: 100%, fill: gradient.linear(angle: 65deg, colors.accent.lighten(25%), colors.accent.lighten(65%), colors.accent.lighten(30%), colors.accent.lighten(55%), colors.accent.lighten(15%)),
        stroke: 2pt + dark, radius: 5pt, inset: 7pt,
        block(width: 100%, stroke: 0.7pt + dark, radius: 3pt, inset: (x: 1.2cm, y: 0.8cm), {
          for (corner, sx, sy) in ((top + left, -1, -1), (top + right, 1, -1), (bottom + left, -1, 1), (bottom + right, 1, 1)) {
            place(corner, dx: sx * 0.95cm, dy: sy * 0.55cm, box(width: 10pt, height: 10pt, _screw(theme, width: 100%)))
          }
          text(font: theme.fonts.display, size: theme.sizes.title * 1.2, fill: dark.darken(20%), info.title)
        }))
    }
    if info.subtitle != none {
      v(0.6em)
      text(font: theme.fonts.heading, size: theme.sizes.subtitle, style: "italic", fill: colors.secondary, info.subtitle)
    }
    if info.authors.len() > 0 {
      v(2.5em)
      context text(font: theme.fonts.heading, size: theme.sizes.subtitle * 0.9, fill: colors.ink,
        join-names(info.authors, translate("author-and")))
    }
    if info.date != none {
      v(0.6em)
      text(fill: colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date })
    }
  })
}

#let steampunk = (
  name: "steampunk",
  fonts: (
    body: ("Alegreya", "Libertinus Serif"),
    heading: ("Alegreya", "Libertinus Serif"),   // bold: Smythe is too thin for small labels
    display: ("Smythe", "Libertinus Serif"),
    mono: ("Special Elite", "DejaVu Sans Mono"),
  ),
  sizes: (
    body: 10pt,
    title: 38pt,
    subtitle: 16pt,
    h1: 21pt,
    h2: 15pt,
    h3: 13pt,
  ),
  colors: (
    ink: rgb("#261c14"),
    paper: rgb("#e8dabd"),       // smoke-stained paper
    primary: rgb("#74301a"),     // mahogany and red copper
    on-primary: rgb("#f7ecd4"),
    secondary: rgb("#28594f"),   // verdigris
    accent: rgb("#99691d"),      // brass
    muted: rgb("#6f6150"),
    table-stripe: rgb("#d8c59d"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(_edge, radius: _bend),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.1cm, top: 2.5cm, bottom: 2.5cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.75cm,   // gm-screen: clear of the valve and the gauge
  ),
  frames: (
    // A screwed plate.
    callout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: 1.4pt + _outline(theme),
      radius: 3pt,
      inset: (x: 14pt, y: 7pt),
      corners: pad(1.5pt, _screw(theme, width: 100%)),
      corner-size: 9.5pt,
      title-fill: accent,
      title-font: theme.fonts.display,
      title-size: 1.3em,
      title-align: center,
    ),
    // A page of the engineer's notebook, stained with verdigris.
    sidebar: (theme, accent) => (
      fill: theme.colors.secondary.transparentize(88%),
      stroke: 1.2pt + theme.colors.secondary,
      inner-stroke: 0.4pt + theme.colors.secondary,
      inner-gap: 2.5pt,
      radius: 3pt,
      inset: (x: 11pt, y: 9pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
      title-font: theme.fonts.display,
      title-size: 1.3em,
      title-align: center,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.accent.transparentize(86%),
      stroke: (left: 3.5pt + theme.colors.accent),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(40%),
      stroke: (y: 2.6pt + theme.colors.accent),
      inner-stroke: (y: 0.5pt + theme.colors.primary),
      inner-gap: 2pt,
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.secondary.transparentize(90%),
      stroke: (paint: theme.colors.secondary, thickness: 1.4pt, dash: "densely-dotted"),
      radius: 3pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
      title-font: theme.fonts.display,
      title-size: 1.3em,
    ),
    // A pneumatic-tube message: pale paper, typewriter title.
    handout: (theme, accent) => (
      fill: rgb("#f7efdc"),
      stroke: (paint: theme.colors.muted, thickness: 0.8pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 13pt, y: 11pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-font: theme.fonts.mono,
      title-align: center,
    ),
  ),
  ornaments: (
    // Legs of the Smythe letters, drawn beyond their width (in em).
    drop-cap-overhang: (K: 0.09, R: 0.054),
    heading-rule: false,
    separator: _separator,
    // Bullets per nesting level: gauges, then screws, then a dash.
    list-markers: theme => (
      bullet(ornament("dial", theme.colors.primary, paper: _paper(theme).lighten(40%), height: 100%), height: 0.6em),
      bullet(_screw(theme, height: 100%), height: 0.5em, raise: 0.05em),
      text(fill: theme.colors.primary, [–]),
    ),
    enum-numbering: theme => n => text(font: theme.fonts.display, size: 1.1em, fill: theme.colors.primary, [#n.]),
    // Term lists: the term in verdigris, then a small spanner.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "bold", fill: theme.colors.secondary, t),
      separator: [~#box(height: 0.42em, baseline: -0.1em, ornament("wrench", theme.colors.accent, height: 100%))~],
    ),
  ),
  components: (
    heading: _heading,
    title-page: _title-page,
  ),
)
