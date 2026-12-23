// "dark-sf": armoured knights of high technology against the darkness that
// fell upon the Earth. Concrete-grey paper, the ruins of a drowned city,
// tendrils of darkness creeping from the corners, and luminous cyan HUD lines.
//
// Fonts (free, SIL Open Font License): Oxanium (titles and headings), Exo 2
// (body), Share Tech Mono (data). When they are missing, Typst falls back to
// the embedded fonts.
#import "../ornament.typ": recolor-svg, bullet
#import "../cyberpunk/theme.typ": chamfer
#import "../../utils.typ": join-names
#import "../../i18n/i18n.typ": translate

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// Glowing text: the text over a wide, pale stroke of `color`. Both copies are
// blocks of the same width and alignment, so they break into lines the same way.
#let _glow(color, alignment: start, width: 0.12em, body) = block(width: 100%, {
  place(block(width: 100%, align(alignment,
    text(fill: color.transparentize(60%), stroke: width + color.transparentize(70%), body))))
  align(alignment, body)
})

// A luminous bar: a bright core inside a soft halo, fading to the right.
#let _light-bar(theme, height: 2pt) = {
  let c = theme.colors.accent
  box(width: 100%, height: height * 3.5, {
    place(horizon, rect(width: 100%, height: height * 3.5, stroke: none,
      fill: gradient.linear(c.transparentize(70%), c.transparentize(100%))))
    place(horizon, rect(width: 100%, height: height, stroke: none,
      fill: gradient.linear(c, theme.colors.primary, c.transparentize(100%))))
  })
}

// Tendrils of darkness in an opaque `color`, drawn at `opacity` as a whole
// (so that overlapping strokes do not make darker beads).
#let _tendrils(color, opacity, ..args) = image(bytes(read("assets/tendrils.svg")
  .replace("#COLOR", color.to-hex()).replace("opacity=\"0.75\"", "opacity=\"" + str(opacity) + "\"")),
  format: "svg", ..args)

// Darkness spilling from a corner: a dark halo and tendrils.
#let _darkness(theme, size, strength: 1, mirror: false) = {
  let dark = theme.colors.secondary
  let body = box(width: size, height: size, {
    place(rect(width: 100%, height: 100%, stroke: none,
      fill: gradient.radial(dark.transparentize(100% - 85% * strength), dark.transparentize(100% - 30% * strength),
        dark.transparentize(100%), center: (0%, 0%), radius: 70%)))
    place(_tendrils(dark, 0.7 * strength, width: 100%))
  })
  if mirror { scale(x: -100%, reflow: true, body) } else { body }
}

// Page: concrete grey, darkness in the top corners, the ruined city at the
// bottom, and a HUD border with cut corners.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(35%), paper, paper.darken(18%), center: (55%, 45%), radius: 95%)))
  place(bottom + left, box(width: 100%,
    ornament("skyline", colors.ink.transparentize(88%), paper: paper.transparentize(40%), width: 100%)))
  place(top + left, _darkness(theme, 5.5cm, strength: 0.6))
  place(top + right, _darkness(theme, 4.5cm, strength: 0.6, mirror: true))
}

// The corners of the HUD border, `e` from the page edges, two corners cut.
#let _hud-points(e: 0.8cm, cut: 0.9cm) = ((e + cut, e), (100% - e, e), (100% - e, 100% - e - cut),
  (100% - e - cut, 100% - e), (e, 100% - e), (e, e + cut))

// gm-screen: the backdrop fills the HUD border, cut corners included.
#let _page-backdrop(theme, fill) = place(polygon(fill: fill, stroke: none, .._hud-points()))

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  // HUD border: a halo under a thin bright line.
  let e = 0.8cm
  let pts = _hud-points(e: e)
  place(polygon(stroke: 3pt + colors.accent.transparentize(82%), ..pts))
  place(polygon(stroke: 0.6pt + colors.primary, ..pts))
  // Bright segments near two corners.
  place(line(start: (100% - e - 3cm, e), end: (100% - e, e), stroke: 1.8pt + colors.accent))
  place(line(start: (e, 100% - e), end: (e + 3cm, 100% - e), stroke: 1.8pt + colors.accent))
}

// Separator: a luminous line fading at both ends, with a hexagon.
#let _separator(theme) = {
  let c = theme.colors.accent
  let side(dir) = box(width: 100%, height: 5pt, {
    place(horizon, rect(width: 100%, height: 5pt, stroke: none, fill: gradient.linear(dir: dir, c.transparentize(75%), c.transparentize(100%))))
    place(horizon, rect(width: 100%, height: 1.2pt, stroke: none, fill: gradient.linear(dir: dir, theme.colors.primary, c.transparentize(100%))))
  })
  box(width: 55%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.3em, align: horizon,
    side(rtl), box(height: 1em, ornament("hex", c, paper: white, height: 100%)), side(ltr)))
}

// Headings: level 1 in dark capitals over a luminous bar, level 2 in blue capitals.
#let _heading(theme, it) = {
  let colors = theme.colors
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1em, sticky: true, stack(spacing: 0.3em,
      text(font: theme.fonts.display, weight: "bold", fill: colors.secondary, tracking: 0.04em, upper(it.body)),
      _light-bar(theme)))
  } else if it.level == 2 {
    block(above: 1.4em, below: 0.7em, sticky: true,
      text(weight: "semibold", tracking: 0.03em, upper(it.body)))
  } else {
    it
  }
}

// Title page: darkness pouring from above, the ruined city below, and the
// title lit from behind.
#let _title-page(theme, info) = {
  let colors = theme.colors
  set par(justify: false)
  place(top + left, dx: -2.2cm, dy: -2.6cm, _darkness(theme, 16cm))
  place(top + right, dx: 2.2cm, dy: -2.6cm, _darkness(theme, 12cm, mirror: true))
  // The skyline spans the page, side margins included.
  let margin = theme.page.margin
  let side = if type(margin) == dictionary { margin.at("x", default: 2.1cm) } else { margin }
  place(bottom + center, dy: 2.6cm, box(width: 100% + 2 * side,
    ornament("skyline", colors.ink.transparentize(70%), paper: _paper(theme).transparentize(30%), width: 100%)))
  align(horizon, {
    if info.title != none {
      text(font: theme.fonts.display, size: theme.sizes.title * 1.2, weight: "bold", fill: colors.secondary, tracking: 0.03em,
        _glow(colors.accent, alignment: center, width: 0.1em, upper(info.title)))
    }
    v(0.5em)
    align(center, box(width: 70%, _light-bar(theme, height: 2.5pt)))
    if info.subtitle != none {
      v(0.6em)
      align(center, text(font: theme.fonts.mono, size: theme.sizes.subtitle, fill: colors.primary, [> #info.subtitle]))
    }
    if info.authors.len() > 0 {
      v(3em)
      align(center, context text(font: theme.fonts.heading, size: theme.sizes.subtitle * 0.85, fill: colors.ink, tracking: 0.08em,
        upper(join-names(info.authors, translate("author-and")))))
    }
    if info.date != none {
      v(0.6em)
      align(center, text(font: theme.fonts.mono, fill: colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date }))
    }
  })
}

#let dark-sf = (
  name: "dark-sf",
  fonts: (
    body: ("Exo 2", "Libertinus Serif"),
    heading: ("Oxanium", "DejaVu Sans Mono"),
    display: ("Oxanium", "DejaVu Sans Mono"),
    mono: ("Share Tech Mono", "DejaVu Sans Mono"),
  ),
  sizes: (
    body: 9.5pt,
    title: 34pt,
    subtitle: 13pt,
    h1: 18pt,
    h2: 12.5pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#15171c"),
    paper: rgb("#d5d7da"),       // concrete grey
    primary: rgb("#0a7fb2"),     // armour light, readable on grey
    on-primary: rgb("#eef5f9"),
    secondary: rgb("#22172a"),   // the darkness
    accent: rgb("#1cc2f0"),      // luminous cyan
    muted: rgb("#5d626b"),
    table-stripe: rgb("#c5c8cd"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: _page-backdrop,   // gm-screen: the backdrop inside the frame
    margin: (x: 2.1cm, top: 2.5cm, bottom: 2.6cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.5cm,   // gm-screen: inside the HUD border
  ),
  frames: (
    // An armour plate: dark title band with a luminous title, coloured left edge.
    callout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(40%),
      stroke: (left: 3pt + accent, rest: 0.5pt + theme.colors.secondary.transparentize(40%)),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-fill: theme.colors.secondary,
      // Dark accents (e.g. optional rules) would vanish on the band: use the cyan light.
      title-ink: if accent.oklch().components().first() < 45% { theme.colors.accent } else { accent.lighten(35%) },
      title-case: "upper",
    ),
    // A report on the darkness: dark tint, black edge.
    sidebar: (theme, accent) => (
      fill: theme.colors.secondary.transparentize(90%),
      stroke: (left: 4pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 12pt, y: 9pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
      title-case: "upper",
    ),
    read-aloud: (theme, accent) => (
      fill: gradient.linear(theme.colors.accent.transparentize(80%), theme.colors.accent.transparentize(100%)),
      stroke: (left: 3pt + theme.colors.accent),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    // Creatures of the darkness: a chamfered dark-edged plate.
    stat-block: (theme, accent) => (
      fill: none,
      stroke: none,
      radius: 0pt,
      background: chamfer(fill: theme.colors.table-stripe.transparentize(30%), stroke: 1pt + theme.colors.secondary, cut: 12pt),
      backdrop-shape: fill => chamfer(fill: fill, cut: 12pt),
      inset: (x: 10pt, y: 8pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: none,
      stroke: none,
      radius: 0pt,
      background: chamfer(fill: theme.colors.accent.transparentize(85%), stroke: 0.9pt + theme.colors.primary),
      backdrop-shape: fill => chamfer(fill: fill),
      inset: (x: 10pt, y: 8pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-font: theme.fonts.mono,
      title-case: "upper",
      title-prefix: "// ",
    ),
    // A data log.
    handout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: (paint: theme.colors.primary, thickness: 0.8pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 13pt, y: 11pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-font: theme.fonts.mono,
      title-case: "upper",
      title-prefix: "> ",
    ),
  ),
  ornaments: (
    heading-rule: false,
    separator: _separator,
    // Bullets per nesting level: luminous hexagons, then shards of darkness, then a dash.
    list-markers: theme => (
      bullet(ornament("hex", theme.colors.primary, paper: white, height: 100%), height: 0.62em),
      bullet(ornament("shard", theme.colors.secondary, height: 100%), height: 0.6em, raise: 0em),
      text(fill: theme.colors.muted, [–]),
    ),
    // Numbers of numbered lists: "01", "02"… in the heading font.
    enum-numbering: theme => n => text(font: theme.fonts.heading, weight: "bold", fill: theme.colors.primary,
      if n < 10 { "0" + str(n) } else { str(n) }),
    // Term lists: the term in capitals, then a luminous double chevron.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "bold", fill: theme.colors.secondary, tracking: 0.03em, upper(t)),
      separator: [~#box(height: 0.6em, baseline: -0.02em, ornament("chevron", theme.colors.primary, height: 100%))~],
    ),
  ),
  components: (
    heading: _heading,
    title-page: _title-page,
  ),
)
