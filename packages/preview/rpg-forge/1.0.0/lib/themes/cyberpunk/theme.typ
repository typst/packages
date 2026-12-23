// "cyberpunk": dark page, neon cyan and magenta, angular panels and HUD brackets.
//
// Fonts (free, SIL Open Font License): Orbitron (titles), Rajdhani (headings),
// IBM Plex Sans (body), Share Tech Mono (monospace).
// When they are missing, Typst falls back to other fonts.
//
// Printing: the dark page uses a lot of ink. `themes.cyberpunk-light` (light.typ)
// is the same theme on white paper.
#import "../../frames/backdrop.typ": page-backdrop-rect
#import "../ornament.typ": recolor-svg, bullet
#import "../../utils.typ": join-names
#import "../../i18n/i18n.typ": translate

#let ornament(name, color, ..args) = recolor-svg(read("assets/" + name + ".svg"), color, ..args)

#let _paper(theme) = if theme.colors.paper == none { white } else { theme.colors.paper }

// A panel with the top-right and bottom-left corners cut off, drawn to the
// size of its container. Used as a frame `background`.
#let chamfer(fill: none, stroke: none, cut: 9pt) = layout(size => {
  let (w, h) = (size.width, size.height)
  let m = 0.5pt // keeps the stroke inside the clipped frame
  polygon(fill: fill, stroke: stroke,
    (m, m), (w - cut, m), (w - m, cut), (w - m, h - m), (cut, h - m), (m, h - cut))
})

// Page: dark fill, faint grid, HUD marks in the corners and a side label.
#let _page-background(theme) = {
  let colors = theme.colors
  let line-color = colors.primary.transparentize(92%)
  let grid-cell = 18pt
  place(rect(width: 100%, height: 100%, stroke: none,
    fill: tiling(size: (grid-cell, grid-cell), {
      place(line(start: (0pt, 0pt), end: (grid-cell, 0pt), stroke: 0.4pt + line-color))
      place(line(start: (0pt, 0pt), end: (0pt, grid-cell), stroke: 0.4pt + line-color))
    })))
}

// The frame of the page, drawn over the backdrop of gm-screen panels.
#let _page-border(theme) = {
  let colors = theme.colors
  let edge = 0.9cm
  let size = 1.1cm
  for (alignment, sx, sy, dx, dy) in (
    (top + left, 100%, 100%, edge, edge),
    (top + right, -100%, 100%, -edge, edge),
    (bottom + left, 100%, -100%, edge, -edge),
    (bottom + right, -100%, -100%, -edge, -edge),
  ) {
    place(alignment, dx: dx, dy: dy, box(width: size, height: size,
      scale(x: sx, y: sy, ornament("bracket", colors.primary, width: 100%))))
  }
  // Vertical magenta bar with a technical label on the outer edge.
  place(left + horizon, dx: 0.45cm, rect(width: 2.5pt, height: 35%, fill: colors.secondary, stroke: none))
  place(left + horizon, dx: 0.62cm, rotate(-90deg, reflow: true,
    text(font: theme.fonts.mono, size: 6pt, fill: colors.muted, tracking: 0.2em, "SYS//DATA-LINK  ▮▮▮▯▯")))
}

// Headings: level 1 in capitals with a neon gradient rule, level 2 with a "> " prompt.
#let _heading(theme, it) = {
  let colors = theme.colors
  if it.level == 1 {
    block(width: 100%, above: 1.8em, below: 1em, sticky: true, {
      text(fill: colors.secondary, "▌")
      text(tracking: 0.08em, upper(it.body))
      v(0.15em, weak: true)
      rect(width: 100%, height: 1.5pt, stroke: none,
        fill: gradient.linear(colors.primary, colors.secondary))
    })
  } else if it.level == 2 {
    block(above: 1.4em, below: 0.7em, sticky: true, {
      text(fill: colors.secondary, font: theme.fonts.mono, "> ")
      it.body
    })
  } else {
    it
  }
}

// Separator: a neon gradient bar with an end-of-block marker.
#let _separator(theme) = box(width: 60%, grid(columns: (1fr, auto, 1fr), column-gutter: 0.6em, align: horizon,
  rect(width: 100%, height: 1pt, stroke: none, fill: gradient.linear(theme.colors.primary.transparentize(100%), theme.colors.primary)),
  text(font: theme.fonts.mono, size: 0.8em, fill: theme.colors.secondary, "//END"),
  rect(width: 100%, height: 1pt, stroke: none, fill: gradient.linear(theme.colors.secondary, theme.colors.secondary.transparentize(100%)))))

// Title page: left-aligned, low on the page, like a boot screen.
#let _title-page(theme, info) = {
  let colors = theme.colors
  set par(justify: false)
  v(1fr)
  text(font: theme.fonts.mono, size: 9pt, fill: colors.muted, tracking: 0.2em, "LOADING DATA-SHARD ▮▮▮▮▮▮▯▯")
  v(0.6em)
  if info.title != none {
    text(font: theme.fonts.display, size: theme.sizes.title * 1.2, weight: "bold", fill: colors.primary, upper(info.title))
  }
  v(0.6em, weak: true)
  rect(width: 100%, height: 3pt, stroke: none, fill: gradient.linear(colors.primary, colors.secondary))
  if info.subtitle != none {
    v(0.4em)
    text(font: theme.fonts.mono, size: theme.sizes.subtitle, fill: colors.secondary, [> #info.subtitle])
  }
  v(2fr)
  if info.authors.len() > 0 {
    context text(font: theme.fonts.mono, fill: colors.ink,
      upper(join-names(info.authors, translate("author-and"))))
  }
  if info.date != none {
    linebreak()
    text(font: theme.fonts.mono, fill: colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date })
  }
}

#let cyberpunk = (
  name: "cyberpunk",
  fonts: (
    body: ("IBM Plex Sans", "Libertinus Serif"),
    heading: ("Rajdhani", "Orbitron", "DejaVu Sans Mono"),
    display: ("Orbitron", "Rajdhani", "DejaVu Sans Mono"),
    mono: ("Share Tech Mono", "DejaVu Sans Mono"),
  ),
  sizes: (
    body: 9.5pt,
    title: 30pt,
    subtitle: 13pt,
    h1: 18pt,
    h2: 13pt,
    h3: 11pt,
  ),
  colors: (
    ink: rgb("#d6deef"),
    paper: rgb("#0b0e1a"),
    primary: rgb("#00e1ff"),     // neon cyan
    on-primary: rgb("#0b0e1a"),
    secondary: rgb("#ff2bd6"),   // neon magenta
    accent: rgb("#ffd400"),      // warning yellow
    muted: rgb("#7a86a8"),
    table-stripe: rgb("#151b31"),
  ),
  page: (
    background: _page-background,
    border: _page-border,
    backdrop-shape: page-backdrop-rect(0.9cm),   // gm-screen: the backdrop inside the frame
    margin: (x: 2cm, top: 2.4cm, bottom: 2.4cm),
    column-gutter: 0.8cm,
    screen-margin: 1.8cm,   // gm-screen: clear of the HUD brackets
    header-rule: true,
  ),
  frames: (
    callout: (theme, accent) => (
      fill: none,
      stroke: none,
      radius: 0pt,
      background: chamfer(fill: theme.colors.table-stripe, stroke: 0.9pt + accent),
      backdrop-shape: fill => chamfer(fill: fill),
      inset: (x: 10pt, y: 8pt),
      title-style: "inline",
      title-fill: accent,
      title-font: theme.fonts.mono,
      title-case: "upper",
      title-prefix: "// ",
    ),
    sidebar: (theme, accent) => (
      fill: theme.colors.primary.transparentize(94%),
      stroke: none,
      radius: 0pt,
      inset: (x: 12pt, y: 10pt),
      corners: ornament("bracket", theme.colors.primary, width: 100%),
      corner-size: 12pt,
      title-style: "inline",
      title-fill: theme.colors.primary,
      title-case: "upper",
    ),
    read-aloud: (theme, accent) => (
      fill: gradient.linear(theme.colors.secondary.transparentize(78%), theme.colors.secondary.transparentize(100%)),
      stroke: (left: 3pt + theme.colors.secondary),
      radius: 0pt,
      inset: (x: 10pt, y: 8pt),
    ),
    stat-block: (theme, accent) => (
      fill: none,
      stroke: none,
      radius: 0pt,
      background: chamfer(fill: theme.colors.table-stripe, stroke: 0.9pt + theme.colors.primary, cut: 12pt),
      backdrop-shape: fill => chamfer(fill: fill, cut: 12pt),
      inset: (x: 10pt, y: 8pt),
      breakable: false,
    ),
    clue: (theme, accent) => (
      fill: none,
      stroke: none,
      radius: 0pt,
      background: chamfer(fill: accent.transparentize(90%), stroke: 0.9pt + accent),
      backdrop-shape: fill => chamfer(fill: fill),
      inset: (x: 10pt, y: 8pt),
      title-style: "inline",
      title-fill: accent,
      title-font: theme.fonts.mono,
      title-case: "upper",
      title-prefix: "// ",
    ),
    handout: (theme, accent) => (
      fill: theme.colors.primary.transparentize(94%),
      stroke: (paint: theme.colors.primary, thickness: 0.8pt, dash: "dashed"),
      radius: 0pt,
      inset: (x: 12pt, y: 10pt),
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
    // Bullets per nesting level: cyan arrow heads, then magenta hollow squares.
    list-markers: theme => (
      bullet(ornament("bullet", theme.colors.primary, height: 100%)),
      bullet(ornament("bullet-small", theme.colors.secondary, height: 100%), height: 0.55em),
      text(fill: theme.colors.muted, font: theme.fonts.mono, [-]),
    ),
    // Numbers of numbered lists: "01", "02"… in the monospace font.
    enum-numbering: theme => n => text(font: theme.fonts.mono, fill: theme.colors.secondary,
      if n < 10 { "0" + str(n) } else { str(n) }),
    // Term lists: the term as an upper-case mono key, then " :: ".
    terms: theme => (
      term: t => text(font: theme.fonts.mono, weight: "regular", fill: theme.colors.primary, upper(t)),
      separator: text(font: theme.fonts.mono, fill: theme.colors.secondary, [ :: ]),
    ),
  ),
  components: (
    heading: _heading,
    title-page: _title-page,
  ),
)
