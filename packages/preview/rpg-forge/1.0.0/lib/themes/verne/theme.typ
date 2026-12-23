// "verne": extraordinary voyages in the 19th century. Ivory paper, deep-sea
// blue, copper and brass, riveted plates, cogwheels and a faint globe.
//
// Fonts (free, SIL Open Font License): Abril Fatface (titles), Playfair
// Display (headings), Old Standard TT (body). When they are missing, Typst
// falls back to the embedded fonts.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet
#import "../../utils.typ": join-names
#import "../../i18n/i18n.typ": translate

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// A globe drawn with meridians and parallels, of radius `r`.
#let globe(r, stroke) = box(width: 2 * r, height: 2 * r, {
  place(circle(radius: r, stroke: (paint: stroke.paint, thickness: stroke.thickness * 2)))
  for k in (15deg, 35deg, 55deg, 75deg) {
    let w = 2 * r * calc.cos(k)
    place(dx: r - w / 2, ellipse(width: w, height: 2 * r, stroke: stroke))
  }
  place(dx: r, line(angle: 90deg, length: 2 * r, stroke: stroke))
  for lat in (-60deg, -30deg, 0deg, 30deg, 60deg) {
    let half = r * calc.cos(lat)
    place(dx: r - half, dy: r + r * calc.sin(lat), line(length: 2 * half, stroke: stroke))
  }
})

// A row of rivets as wide as its container.
#let _rivets(theme, size: 4pt, gap: 14pt) = layout(s => {
  let n = calc.max(2, calc.floor(s.width / gap))
  let rivet = box(width: size, height: size, ornament("rivet", theme.colors.accent,
    second: theme.colors.secondary, paper: white, width: 100%))
  grid(columns: (1fr,) * n, align: center, ..range(n).map(_ => rivet))
})

// Page: ivory paper, a faint globe, a riveted double border and cogwheels
// in the corners.
#let _page-background(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: gradient.radial(paper.lighten(30%), paper, paper.darken(12%), center: (50%, 40%), radius: 90%)))
  place(bottom + right, dx: 2.2cm, dy: 1.6cm, globe(5cm, 0.4pt + colors.primary.transparentize(85%)))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  let paper = _paper(theme)
  let edge = 0.85cm
  place(top + left, dx: edge, dy: edge,
    rect(width: 100% - 2 * edge, height: 100% - 2 * edge, stroke: 1.4pt + colors.primary))
  place(top + left, dx: edge + 5pt, dy: edge + 5pt,
    rect(width: 100% - 2 * edge - 10pt, height: 100% - 2 * edge - 10pt, stroke: 0.4pt + colors.primary))
  // Rivets between the two rules, along the top and bottom edges.
  for dy in (edge + 1.2pt, 100% - edge - 3.8pt) {
    place(top + left, dx: edge + 1.2cm, dy: dy, box(width: 100% - 2 * edge - 2.4cm, _rivets(theme, size: 2.6pt, gap: 12pt)))
  }
  let size = 1.3cm
  for (alignment, dx, dy) in (
    (top + left, edge - size / 2, edge - size / 2),
    (top + right, -edge + size / 2, edge - size / 2),
    (bottom + left, edge - size / 2, -edge + size / 2),
    (bottom + right, -edge + size / 2, -edge + size / 2),
  ) {
    place(alignment, dx: dx, dy: dy, box(width: size, height: size,
      ornament("gear", colors.secondary, paper: paper, width: 100%)))
  }
}

// Separator: a cogwheel between two double rules.
#let _separator(theme) = {
  let colors = theme.colors
  let rules = stack(spacing: 1.5pt, line(length: 100%, stroke: 0.4pt + colors.primary),
    line(length: 100%, stroke: 1.1pt + colors.primary))
  box(width: 50%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.4em, align: horizon,
    rules, box(height: 1.2em, ornament("gear", colors.secondary, paper: _paper(theme), height: 100%)), rules))
}

// Headings: level 1 centred over a riveted plate rule, level 2 in italics.
#let _heading(theme, it) = {
  let colors = theme.colors
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1.1em, sticky: true, align(center, stack(spacing: 0.35em,
      text(font: theme.fonts.display, weight: "regular", tracking: 0.02em, it.body),
      box(width: 100%, height: 6pt, {
        place(horizon, rect(width: 100%, height: 6pt, stroke: none, fill: colors.secondary))
        place(horizon, box(width: 100%, inset: (x: 4pt), _rivets(theme, size: 3pt, gap: 12pt)))
      }),
    )))
  } else if it.level == 2 {
    block(above: 1.4em, below: 0.7em, sticky: true, text(style: "italic", it.body))
  } else {
    it
  }
}

// Title page: a large globe behind the title, between cogwheels.
#let _title-page(theme, info) = {
  let colors = theme.colors
  let paper = _paper(theme)
  set par(justify: false)
  place(center + horizon, dy: -1.2cm, globe(7cm, 0.6pt + colors.primary.transparentize(80%)))
  align(center + horizon, {
    box(height: 2.2cm, ornament("gear", colors.secondary, paper: paper, height: 100%))
    v(1.2em)
    if info.title != none {
      text(font: theme.fonts.display, size: theme.sizes.title * 1.15, fill: colors.primary, info.title)
    }
    v(0.4em)
    box(width: 60%, _rivets(theme, size: 5pt, gap: 16pt))
    if info.subtitle != none {
      v(0.5em)
      text(font: theme.fonts.heading, size: theme.sizes.subtitle, style: "italic", fill: colors.secondary, info.subtitle)
    }
    if info.authors.len() > 0 {
      v(3em)
      context text(font: theme.fonts.heading, size: theme.sizes.subtitle * 0.9, fill: colors.ink,
        smallcaps(join-names(info.authors, translate("author-and"))))
    }
    if info.date != none {
      v(0.6em)
      text(fill: colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date })
    }
  })
}

#let verne = (
  name: "verne",
  fonts: (
    body: ("Old Standard TT", "Libertinus Serif"),
    heading: ("Playfair Display", "Libertinus Serif"),
    display: ("Abril Fatface", "Libertinus Serif"),
    mono: ("DejaVu Sans Mono",),
  ),
  sizes: (
    body: 10pt,
    title: 38pt,
    subtitle: 14pt,
    h1: 20pt,
    h2: 13.5pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#2a2118"),
    paper: rgb("#f0e8d6"),
    primary: rgb("#1e3a4f"),     // deep-sea blue
    on-primary: rgb("#f6f0e2"),
    secondary: rgb("#8f5426"),   // copper
    accent: rgb("#b8913a"),      // brass
    muted: rgb("#75695a"),
    table-stripe: rgb("#e2d8c0"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(0.85cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2.2cm, top: 2.6cm, bottom: 2.6cm),
    column-gutter: 0.9cm,
    header-rule: false,
    screen-margin: 1.7cm,   // gm-screen: clear of the corner cogwheels
  ),
  frames: (
    // A brass plate: copper border, rivets in the corners.
    callout: (theme, accent) => (
      fill: theme.colors.accent.transparentize(85%),
      stroke: 1.2pt + theme.colors.secondary,
      radius: 2pt,
      inset: (x: 12pt, y: 8pt),
      corners: ornament("rivet", theme.colors.accent, second: theme.colors.secondary, paper: white, width: 100%),
      corner-size: 5pt,
      title-fill: accent,
      title-align: center,
    ),
    // A page of the logbook: double blue rule, italic title.
    sidebar: (theme, accent) => (
      fill: theme.colors.on-primary.transparentize(30%),
      stroke: 1pt + theme.colors.primary,
      inner-stroke: 0.4pt + theme.colors.primary,
      inner-gap: 2.5pt,
      radius: 0pt,
      inset: (x: 12pt, y: 9pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-align: center,
    ),
    read-aloud: (theme, accent) => (
      fill: theme.colors.primary.transparentize(93%),
      stroke: (left: 3pt + theme.colors.primary),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: theme.colors.table-stripe.transparentize(45%),
      stroke: (y: 2.2pt + theme.colors.secondary),
      inner-stroke: (y: 0.5pt + theme.colors.secondary),
      inner-gap: 2pt,
      radius: 0pt,
      inset: (x: 8pt, y: 7pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: theme.colors.secondary.transparentize(90%),
      stroke: (left: 3pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 10pt, y: 7pt),
      title-style: "inline",
      title-fill: theme.colors.secondary,
    ),
    // A letter on fine paper, title in italics.
    handout: (theme, accent) => (
      fill: rgb("#faf5ea"),
      stroke: (paint: theme.colors.muted, thickness: 0.7pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 13pt, y: 11pt),
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-align: center,
    ),
  ),
  ornaments: (
    heading-rule: false,
    separator: _separator,
    // Bullets per nesting level: copper cogs, then brass rivets, then a dash.
    list-markers: theme => (
      bullet(ornament("gear-small", theme.colors.secondary, paper: _paper(theme), height: 100%), height: 0.6em),
      bullet(ornament("rivet", theme.colors.accent, second: theme.colors.secondary, paper: white, height: 100%), height: 0.45em, raise: 0.06em),
      text(fill: theme.colors.secondary, [–]),
    ),
    enum-numbering: theme => n => text(font: theme.fonts.heading, style: "italic", weight: "bold", fill: theme.colors.primary, [#n.]),
    // Term lists: the term in bold italics, then a copper dash.
    terms: theme => (
      term: t => text(font: theme.fonts.heading, style: "italic", weight: "bold", fill: theme.colors.primary, t),
      separator: text(fill: theme.colors.secondary, [ — ]),
    ),
  ),
  components: (
    heading: _heading,
    title-page: _title-page,
  ),
)
