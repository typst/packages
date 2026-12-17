#import "theme.typ": theme-state, resolve-theme, tint, bare-raw

/// Document-wide styling. Use as `#show: setup.with(theme: "zinc")`.
///
/// - theme: a theme name ("zinc", "stone", "midnight", "paper", "ink") or a dictionary of overrides.
/// - size: base text size (auto: the theme's, else 10.5pt).
/// - paper: page size passed to `page`.
#let setup(theme: "zinc", size: auto, paper: "a4", body) = {
  let t = resolve-theme(theme)
  let size = if size == auto { t.at("size", default: 10.5pt) } else { size }
  let ed = t.at("look", default: "clean") == "editorial"

  set page(paper: paper, fill: t.background, margin: (x: 2.2cm, y: 2.4cm))
  set text(font: t.font, size: size, fill: t.foreground, fallback: true)
  set par(leading: 0.72em, spacing: 1.15em, justify: false)

  // Headings: tight, heavy, a clear scale.
  set heading(numbering: none)
  show heading: it => {
    set text(weight: 650, tracking: -0.01em)
    block(above: 1.6em, below: 0.75em, it)
  }
  show heading.where(level: 1): set text(size: 1.9em, tracking: -0.02em)
  show heading.where(level: 2): it => {
    set text(size: 1.35em)
    block(above: 1.8em, below: 0.8em, width: 100%, stroke: (bottom: (paint: t.border, thickness: 0.5pt, dash: if ed { "dashed" } else { none })), inset: (bottom: 6pt), if ed { lower(it.body) } else { it.body })
  }
  show heading.where(level: 3): set text(size: 1.12em)

  // Links: underline with an offset, foreground colour.
  show link: it => underline(offset: 2pt, stroke: 0.5pt + t.muted-foreground, it)

  // Inline code.
  show raw.where(block: false): it => context if bare-raw.get() { it } else { box(
    fill: t.muted, inset: (x: 3pt), outset: (y: 2.5pt), radius: calc.min(t.radius, 3pt),
    text(font: t.mono, size: 0.9em, it),
  ) }
  // Code blocks.
  show raw.where(block: true): it => context if bare-raw.get() { it } else { block(
    width: 100%, fill: t.muted, stroke: 0.5pt + t.border, radius: t.radius,
    inset: (x: 12pt, y: 10pt),
    text(font: t.mono, size: 0.86em, it),
  ) }

  // Block quotes.
  show quote.where(block: true): it => block(
    stroke: (left: 2pt + t.border), inset: (left: 12pt, y: 2pt),
    text(style: "italic", fill: t.muted-foreground, it.body)
      + if it.attribution != none { linebreak() + text(size: 0.9em, style: "normal")[— #it.attribution] },
  )

  // Tables: hairline rows, quiet header.
  // Editorial: dashed rules, no header fill, lowercase muted header.
  let rule = (paint: t.border, thickness: 0.5pt, dash: if ed { (2pt, 2pt) } else { none })
  set table(
    stroke: (x, y) => (top: if y > 0 { rule }),
    fill: (x, y) => if y == 0 and not ed { t.muted },
    inset: (x: 10pt, y: 7pt),
  )
  show table.cell.where(y: 0): set text(weight: if ed { 400 } else { 600 }, size: 0.92em, fill: if ed { t.muted-foreground } else { t.foreground })
  show table.cell.where(y: 0): it => if ed { show regex("[A-Z]"): c => lower(c.text); it } else { it }
  show table: it => block(stroke: if ed { (paint: t.border, thickness: 0.6pt, dash: (3pt, 2pt)) } else { 0.5pt + t.border }, radius: t.radius, clip: true, it)

  // Lists.
  set list(marker: text(fill: t.muted-foreground)[•], indent: 2pt, body-indent: 8pt)
  set enum(indent: 2pt, body-indent: 8pt)

  theme-state.update(t)
  body
}
