// "cthulhu": cosmic horror in the 1920s. Pale greenish paper darkening at the
// edges, abyssal greens, tentacles rising from the bottom of the page and
// curling in the corners of frames, eyes and suckers as ornaments.
//
// Fonts (free): Grenze Gotisch (titles), IM Fell English SC (headings),
// EB Garamond (body), all SIL Open Font License, and Special Elite
// (typewriter, Apache 2.0). When they are missing, Typst falls back to the
// embedded fonts.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet
#import "../../utils.typ": join-names
#import "../../i18n/i18n.typ": translate

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// Page: stained paper darkening at the edges, two faint water stains, and
// tentacles rising from the bottom corners.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(20%), paper, paper.darken(18%), colors.primary.darken(20%).transparentize(40%),
      center: (50%, 42%), radius: 100%)))
  // Water stains: uneven double rings.
  for (x, y, r) in ((78%, 14%, 2.4cm), (16%, 47%, 1.5cm)) {
    place(top + left, dx: x - r, dy: y - r, circle(radius: r, fill: none,
      stroke: 1.4pt + colors.secondary.transparentize(86%)))
    place(top + left, dx: x - r * 0.95 + 2pt, dy: y - r * 0.95 + 3pt, circle(radius: r * 0.95, fill: none,
      stroke: 0.6pt + colors.secondary.transparentize(90%)))
  }
  // Tentacles from below.
  let tentacle(width) = box(width: width,
    ornament("tentacle", colors.primary.transparentize(87%), paper: paper.transparentize(40%), width: 100%))
  place(bottom + left, dx: -0.6cm, dy: 0.4cm, tentacle(7cm))
  place(bottom + right, dx: 0.8cm, dy: 0.6cm, scale(x: -100%, reflow: true, tentacle(5.5cm)))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  // Thin border.
  let edge = 0.9cm
  place(top + left, dx: edge, dy: edge,
    rect(width: 100% - 2 * edge, height: 100% - 2 * edge, stroke: 0.6pt + colors.primary.transparentize(30%)))
}

// A rule ending with a small tentacle curl rising on the right.
#let _tentacle-rule(theme, thickness: 0.9pt) = box(width: 100%, {
  line(length: 100%, stroke: thickness + theme.colors.primary)
  place(bottom + right, dx: 0.3em, dy: 0.06em, box(height: 0.8em,
    scale(x: -100%, reflow: true, ornament("curl", theme.colors.primary, paper: _paper(theme), height: 100%))))
})

// Separator: an unblinking eye between two thin rules.
#let _separator(theme) = {
  let rule = line(length: 100%, stroke: 0.6pt + theme.colors.primary)
  box(width: 50%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.5em, align: horizon,
    rule, box(height: 0.9em, ornament("eye", theme.colors.primary, second: theme.colors.accent, paper: _paper(theme).lighten(40%), height: 100%)), rule))
}

// Headings: level 1 in blackletter over a rule ending in a tentacle.
#let _heading(theme, it) = {
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1em, sticky: true, {
      stack(spacing: 0.3em,
        text(font: theme.fonts.display, size: 1.2em, weight: "semibold", it.body),
        _tentacle-rule(theme))
    })
  } else {
    it
  }
}

// Title page: the title in blackletter, an eye, and a tentacle reaching up
// from the bottom of the page.
#let _title-page(theme, info) = {
  let colors = theme.colors
  let paper = _paper(theme)
  set par(justify: false)
  place(bottom + center, dy: 1.2cm, box(width: 11cm,
    ornament("tentacle", colors.primary.transparentize(55%), paper: paper.transparentize(30%), width: 100%)))
  align(center, {
    v(4cm)
    if info.title != none {
      text(font: theme.fonts.display, size: theme.sizes.title * 1.2, weight: "semibold", fill: colors.primary, info.title)
    }
    block(above: 1em, below: 1em, box(height: 1.6em,
      ornament("eye", colors.primary, second: colors.accent, paper: paper.lighten(40%), height: 100%)))
    if info.subtitle != none {
      text(font: theme.fonts.heading, size: theme.sizes.subtitle, fill: colors.secondary, info.subtitle)
    }
    if info.authors.len() > 0 {
      v(2em)
      context text(size: theme.sizes.subtitle * 0.85, fill: colors.ink,
        join-names(info.authors, translate("author-and")))
    }
    if info.date != none {
      v(0.6em)
      text(fill: colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date })
    }
  })
}

#let cthulhu = (
  name: "cthulhu",
  fonts: (
    body: ("EB Garamond", "Libertinus Serif"),
    heading: ("IM FELL English SC", "Libertinus Serif"),
    display: ("Grenze Gotisch", "Libertinus Serif"),
    mono: ("Special Elite", "DejaVu Sans Mono"),
  ),
  sizes: (
    body: 10.5pt,
    title: 40pt,
    subtitle: 14pt,
    h1: 19pt,
    h2: 13.5pt,
    h3: 11.5pt,
  ),
  colors: (
    ink: rgb("#1d2219"),
    paper: rgb("#e2e1c9"),
    primary: rgb("#24402f"),     // abyssal green
    on-primary: rgb("#ecebd8"),
    secondary: rgb("#4f5a2c"),   // drowned olive
    accent: rgb("#8a9a3c"),      // lichen
    muted: rgb("#666b5a"),
    table-stripe: rgb("#d2d5b9"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(0.9cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.2cm, top: 2.5cm, bottom: 2.6cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.6cm,   // gm-screen: inside the border
  ),
  frames: (
    // Dark green title band, thin border.
    callout: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(35%),
      stroke: 0.9pt + theme.colors.primary,
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-fill: accent,
    ),
    // A page torn from an occult tome: double border, tentacles in the corners.
    sidebar: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(30%),
      stroke: 0.9pt + theme.colors.primary,
      inner-stroke: 0.4pt + theme.colors.primary,
      inner-gap: 3pt,
      radius: 0pt,
      inset: (x: 16pt, y: 12pt),
      corners: ornament("corner", theme.colors.primary, paper: theme.colors.table-stripe, width: 100%, height: 100%),
      corner-size: 17pt,
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-align: center,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.primary.transparentize(90%),
      stroke: (left: 3pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(50%),
      stroke: (y: 2pt + theme.colors.primary),
      inner-stroke: (y: 0.5pt + theme.colors.primary),
      inner-gap: 2pt,
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.accent.transparentize(85%),
      stroke: (left: 3pt + theme.colors.accent),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
    ),
    // A yellowed letter typed on an old machine.
    handout: (theme, accent) => (
      fill: rgb("#ece4c4"),
      stroke: (paint: theme.colors.muted, thickness: 0.7pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 13pt, y: 11pt),
      title-style: "inline",
      title-fill: theme.colors.ink,
      title-font: theme.fonts.mono,
      title-align: center,
    ),
  ),
  ornaments: (
    heading-rule: false,
    separator: _separator,
    // Bullets per nesting level: tentacle curls, then suckers, then a dash.
    list-markers: theme => (
      bullet(ornament("curl", theme.colors.primary, paper: _paper(theme), height: 100%), height: 0.72em, raise: -0.08em),
      bullet(ornament("sucker", theme.colors.secondary, paper: _paper(theme), height: 100%), height: 0.42em, raise: 0.08em),
      text(fill: theme.colors.muted, [–]),
    ),
    enum-numbering: theme => n => text(font: theme.fonts.display, weight: "semibold", fill: theme.colors.primary, [#n.]),
    // Term lists: the term in IM Fell small capitals, then a small eye.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, weight: "regular", fill: theme.colors.primary, t),
      separator: [~#box(height: 0.5em, baseline: -0.02em, ornament("eye", theme.colors.primary, second: theme.colors.accent, paper: _paper(theme).lighten(40%), height: 100%))~],
    ),
  ),
  components: (
    heading: _heading,
    title-page: _title-page,
  ),
)
