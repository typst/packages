// Amatl: academic poster template.

#let palettes = (
  navy: (
    primary: rgb("#1f3b63"),
    secondary: rgb("#3b6ea8"),
    light: rgb("#e9eff7"),
    accent: rgb("#d9822b"),
    muted: luma(95),
    rule: rgb("#c9d3e3"),
    on-primary: white,
    on-primary-muted: rgb("#c9d6ea"),
  ),
)

#let sizes = (
  a0: (841mm, 1189mm),
  a1: (594mm, 841mm),
)

#let palette-state = state("amatl-palette", palettes.navy)
#let section-counter = counter("amatl-section")

#let section(title, body, numbered: true) = context {
  let p = palette-state.get()
  block(width: 100%, breakable: true, below: 1.2em, {
    if numbered { section-counter.step() }
    block(
      width: 100%, fill: p.primary, radius: (top: 0.45em), inset: (x: 0.8em, y: 0.58em), below: 0.9em,
      text(fill: p.on-primary, weight: "bold", size: 1.47em, {
        if numbered [#context section-counter.display(). #h(0.3em)]
        title
      }),
    )
    block(inset: (x: 0.18em), body)
  })
}

#let callout(body) = context {
  let p = palette-state.get()
  block(
    width: 100%, fill: p.light, stroke: (left: 0.22em + p.secondary),
    inset: (x: 0.71em, y: 0.53em), radius: (right: 0.27em), body,
  )
}

#let badge(body, fill: auto) = context {
  let p = palette-state.get()
  box(
    fill: if fill == auto { p.accent } else { fill },
    radius: 0.22em, inset: (x: 0.31em, y: 0.13em), baseline: -0.1em,
    text(size: 0.76em, fill: white, weight: "bold", body),
  )
}

#let poster(
  title: [Poster title],
  subtitle: none,
  authors: (),
  affiliation: none,
  logo: none,
  header-right: none,
  size: "a0",
  flipped: false,
  palette: (:),
  font: "Inter",
  math-font: "New Computer Modern Math",
  mono-font: "DejaVu Sans Mono",
  lang: "en",
  columns: 3,
  footer: none,
  body,
) = {
  let p = palettes.navy + palette
  let (w, h) = if type(size) == str { sizes.at(size) } else { size }
  if flipped { (w, h) = (h, w) }
  let s = calc.sqrt((w / 841mm) * (h / 1189mm))
  let mx = 24mm * s

  set document(title: title)
  set page(width: w, height: h, margin: (x: mx, top: 0mm, bottom: 18mm * s), fill: white)
  set text(lang: lang, font: font, size: 22.5pt * s, fill: luma(20))
  set par(justify: true, leading: 0.55em, spacing: 0.85em)
  show math.equation: set text(font: math-font, size: 1.05em)
  show raw: set text(font: mono-font, size: 0.9em)
  show raw.where(block: false): it => box(fill: p.light, inset: (x: 0.18em), outset: (y: 0.18em), radius: 0.13em, it)
  set list(marker: text(fill: p.secondary)[▸], indent: 0.3em, body-indent: 0.5em, spacing: 0.6em)
  set enum(indent: 0.3em, body-indent: 0.5em, spacing: 0.6em)

  set table(
    inset: (x: 0.46em, y: 0.36em),
    fill: (x, y) => if y == 0 { p.primary } else if calc.even(y) { p.light } else { white },
    stroke: (x, y) => if y == 0 { none } else { (bottom: 0.04em + p.rule) },
  )
  show table.cell.where(y: 0): set text(fill: p.on-primary, weight: "bold")
  show table: set text(size: 0.87em)
  show table: set par(justify: false)

  show figure.caption: it => {
    set text(size: 0.8em, fill: p.muted)
    set par(justify: true)
    [#text(weight: "bold", fill: p.primary)[#it.supplement #context it.counter.display().] #it.body]
  }
  set figure(gap: 0.6em)
  show figure: set block(above: 0.7em, below: 0.9em)
  show figure.where(kind: table): set figure.caption(position: top)

  palette-state.update(p)
  section-counter.update(0)

  let names = if type(authors) == array { authors.join([, ]) } else { authors }
  let info = {
    set par(justify: false)
    text(fill: p.on-primary, size: 3.55em, weight: "bold", title)
    if subtitle != none {
      v(0.05em)
      text(fill: p.on-primary, size: 1.95em, weight: "medium", subtitle)
    }
    if names != none and names != () {
      v(0.6em)
      text(fill: p.on-primary, size: 1.42em, weight: "bold", names)
    }
    if affiliation != none {
      v(0.15em)
      text(fill: p.on-primary-muted, size: 1.16em, affiliation)
    }
  }
  let cells = ()
  let cols = ()
  let aligns = ()
  if logo != none { cells.push(logo); cols.push(auto); aligns.push(left + horizon) }
  cells.push(info); cols.push(1fr); aligns.push(left + horizon)
  if header-right != none { cells.push(header-right); cols.push(auto); aligns.push(right + horizon) }

  pad(x: -mx, block(
    width: 100%, inset: (x: mx, top: 18mm * s, bottom: 15mm * s), fill: p.primary,
    grid(columns: cols, gutter: 16mm * s, align: aligns, ..cells),
  ))
  v(11mm * s)

  if footer != none {
    place(bottom, float: true, clearance: 8mm * s, block(
      width: 100%, stroke: (top: 0.09em + p.primary), inset: (top: 5mm * s), footer,
    ))
  }

  if columns > 1 {
    std.columns(columns, gutter: 18mm * s, body)
  } else {
    body
  }
}
