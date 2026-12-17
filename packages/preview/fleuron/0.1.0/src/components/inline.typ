#import "../theme.typ": theme-state, tint
#import "../look.typ": is-editorial, ink

/// A small inline label.
/// variant: "default", "secondary", "outline", "info", "success", "warning", "danger", "accent"
#let badge(variant: "default", body) = context {
  let t = theme-state.get()
  let (fill, stroke, fg) = if variant == "default" {
    (t.primary, none, t.primary-foreground)
  } else if variant == "secondary" {
    (t.muted, none, t.foreground)
  } else if variant == "outline" {
    (none, 0.6pt + t.border, t.foreground)
  } else if variant in ("info", "success", "warning", "danger", "accent") {
    let c = t.at(variant)
    (tint(t, c, amount: 12%), 0.5pt + tint(t, c, amount: 35%), c)
  } else {
    panic("badge: unknown variant '" + variant + "'")
  }
  if is-editorial(t) {
    // Square, outlined, mono: `[stable]` rather than a pill.
    let c = if variant in ("info", "success", "warning", "danger", "accent") { t.at(variant) } else if variant == "default" { t.foreground } else { t.muted-foreground }
    return box(fill: if variant == "default" { t.foreground } else { none }, stroke: 0.5pt + if variant == "default" { t.foreground } else { tint(t, c, amount: 60%) },
      inset: (x: 4pt), outset: (y: 2.5pt),
      text(font: t.mono, size: 0.76em, fill: if variant == "default" { t.background } else { c }, if type(body) == str { lower(body) } else { body }))
  }
  box(fill: fill, stroke: stroke, radius: 999pt, inset: (x: 6pt, y: 0pt), outset: (y: 2.5pt),
    text(size: 0.78em, weight: 550, fill: fg, body))
}

/// A keycap. `#kbd("Ctrl")` or `#keys("Ctrl", "Shift", "P")`.
#let kbd(key) = context {
  let t = theme-state.get()
  box(fill: t.muted, stroke: (rest: 0.6pt + t.border, bottom: 1.4pt + t.border), radius: calc.min(t.radius, 3pt),
    inset: (x: 4pt), outset: (y: 2.5pt),
    text(font: t.mono, size: 0.8em, key))
}

#let keys(..ks) = context ks.pos().map(kbd).join(text(size: 0.8em, fill: theme-state.get().muted-foreground, " + "))

/// A horizontal rule, optionally with a centred label.
#let separator(label: none) = context {
  let t = theme-state.get()
  let ed = is-editorial(t)
  let st = (paint: t.border, thickness: 0.5pt, dash: if ed { (3pt, 2pt) } else { none })
  if label == none {
    block(above: 1.2em, below: 1.2em, line(length: 100%, stroke: st))
  } else {
    block(above: 1.2em, below: 1.2em, grid(
      columns: (1fr, auto, 1fr), column-gutter: 10pt, align: horizon,
      line(length: 100%, stroke: st),
      if ed { text(font: t.mono, size: 0.78em, fill: t.muted-foreground, lower(label)) } else { text(size: 0.78em, fill: t.muted-foreground, tracking: 0.08em, upper(label)) },
      line(length: 100%, stroke: st),
    ))
  }
}
