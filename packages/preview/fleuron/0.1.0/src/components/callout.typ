#import "../theme.typ": theme-state, tint
#import "../look.typ": is-editorial

#let kinds = (
  note: (color: "info", label: "Note", glyph: "i"),
  tip: (color: "success", label: "Tip", glyph: "+"),
  important: (color: "accent", label: "Important", glyph: "!"),
  warning: (color: "warning", label: "Warning", glyph: "!"),
  caution: (color: "danger", label: "Caution", glyph: "×"),
)

#let kind-icon(color, glyph, fg) = box(
  baseline: 2.5pt,
  circle(radius: 6.5pt, fill: color, stroke: none, inset: 0pt,
    align(center + horizon, text(size: 8pt, weight: 800, fill: fg, glyph))),
)

/// An aside for a note, tip or warning.
///
/// ```typ
/// #callout(kind: "warning")[Back up before migrating.]
/// ```
#let callout(kind: "note", title: auto, body) = context {
  let t = theme-state.get()
  assert(kind in kinds, message: "callout: kind must be one of " + kinds.keys().join(", "))
  let k = kinds.at(kind)
  let c = t.at(k.color)
  let title = if title == auto { k.label } else { title }
  // Editorial: no fill or icon, a coloured rule and a lowercase mono label.
  if is-editorial(t) {
    return block(width: 100%, breakable: true, stroke: (left: 1.5pt + c), inset: (left: 12pt, y: 3pt), {
      if title != none { text(font: t.mono, size: 0.86em, fill: c, if type(title) == str { lower(title) + ":" } else { title }); h(0.6em) }
      body
    })
  }
  block(
    width: 100%, breakable: true,
    fill: tint(t, c, amount: 7%),
    stroke: 0.6pt + tint(t, c, amount: 35%),
    radius: t.radius,
    inset: (x: 12pt, y: 10pt),
    grid(
      columns: (auto, 1fr), column-gutter: 9pt,
      kind-icon(c, k.glyph, t.background),
      {
        if title != none { text(weight: 650, fill: c, title); v(0.35em, weak: true) }
        body
      },
    ),
  )
}
