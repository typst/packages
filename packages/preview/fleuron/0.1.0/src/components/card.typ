#import "../theme.typ": theme-state, tint, cell-height, fill-height
#import "../look.typ": is-editorial

/// A bordered surface with an optional header and footer.
#let card(title: none, description: none, footer: none, width: 100%, body) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  block(
    width: width, height: fill-height(), breakable: false, clip: true,
    fill: t.card, stroke: (paint: t.border, thickness: 0.6pt, dash: if ed { (3pt, 2pt) } else { none }), radius: t.radius * 1.5,
    stack(
      block(width: 100%, inset: 14pt, {
        if title != none { text(weight: 650, size: 1.08em, if ed and type(title) == str { lower(title) } else { title }); v(0.3em, weak: true) }
        if description != none { text(size: 0.9em, fill: t.muted-foreground, description); v(0.8em, weak: true) }
        cell-height.update(none)  // a grid nested in this card starts fresh
        body
      }),
      // In a stretched card-grid row the footer sits on the bottom edge.
      if footer != none and fill-height() != auto { 1fr },
      if footer != none {
        block(width: 100%, fill: if ed { none } else { t.muted }, stroke: (top: (paint: t.border, thickness: 0.6pt, dash: if ed { (3pt, 2pt) } else { none })), inset: (x: 14pt, y: 9pt),
          text(size: 0.9em, fill: t.muted-foreground, footer))
      },
    ),
  )
}

/// Lay cards (or anything) out on an even grid. Card and stat tiles in one row
/// stretch to the tallest tile in it.
#let card-grid(columns: 2, gutter: 12pt, ..items) = layout(size => {
  let items = items.pos()
  let w = (size.width - gutter * (columns - 1)) / columns
  let heights = items.map(it => measure(block(width: w, it)).height)
  let row-height(i) = {
    let start = calc.floor(i / columns) * columns
    calc.max(..heights.slice(start, calc.min(items.len(), start + columns)))
  }
  grid(columns: (1fr,) * columns, gutter: gutter,
    ..items.enumerate().map(((i, it)) => { cell-height.update(row-height(i)); it; cell-height.update(none) }))
})
