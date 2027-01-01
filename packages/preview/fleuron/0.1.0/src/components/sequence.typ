#import "../theme.typ": theme-state, tint
#import "../look.typ": is-editorial, ink

/// One item for `steps` or `timeline`: `step("Install")[Run the installer.]`
#let step(title, ..body) = (title: title, body: body.pos().at(0, default: none), _fleuron: "item")

#let normalize-item(it) = if type(it) == dictionary and it.at("_fleuron", default: none) == "item" {
  it
} else {
  (title: none, body: it)
}

// A rail item: marker sits on a vertical line that runs down to the next item.
#let rail-item(t, marker, marker-w, last, gap, content) = {
  let half = marker-w / 2
  block(above: 0pt, below: 0pt, inset: (left: half), block(
    width: 100%, breakable: true, above: 0pt, below: 0pt,
    stroke: if not last { (left: (paint: t.border, thickness: 0.8pt, dash: if is-editorial(t) { (2pt, 2pt) } else { none })) },
    inset: (left: half + 10pt, bottom: if last { 0pt } else { gap }),
    {
      place(top + left, dx: -(marker-w + 10pt), marker)
      content
    },
  ))
}

/// A numbered procedure.
///
/// ```typ
/// #steps(
///   step("Install")[`typst` 0.15 or newer.],
///   step("Import")[Add the import line.],
/// )
/// ```
#let steps(gap: 14pt, ..items) = context {
  let t = theme-state.get()
  let items = items.pos().map(normalize-item)
  let w = 20pt
  let ed = is-editorial(t)
  block(above: 1em, below: 1em, for (i, it) in items.enumerate() {
    // Editorial: a zero-padded number in a square, accent coloured.
    let marker = if ed {
      box(width: w, height: w, fill: t.background, stroke: 0.6pt + ink(t),
        align(center + horizon, text(font: t.mono, size: 0.78em, weight: 700, fill: ink(t), if i < 9 { "0" + str(i + 1) } else { str(i + 1) })))
    } else {
      box(width: w, height: w, circle(radius: w / 2, fill: t.muted, stroke: 0.6pt + t.border,
        align(center + horizon, text(size: 0.8em, weight: 650, str(i + 1)))))
    }
    rail-item(t, marker, w, i == items.len() - 1, gap, {
      v(2.5pt)
      if it.title != none { text(weight: 650, it.title); v(0.4em, weak: true) }
      if it.body != none { it.body }
    })
  })
}

/// Dated events on a line. Items are `step(date, ..)`-style: `event("2024")[Founded.]`
#let event(date, ..body) = step(date, ..body)

#let timeline(gap: 14pt, color: auto, ..items) = context {
  let t = theme-state.get()
  let c = if color == auto { ink(t) } else { color }
  let items = items.pos().map(normalize-item)
  let w = 9pt
  let ed = is-editorial(t)
  block(above: 1em, below: 1em, for (i, it) in items.enumerate() {
    let marker = box(width: w, height: w, move(dy: 3pt, if ed { square(size: w, fill: t.background, stroke: 1.4pt + c) } else { circle(radius: w / 2, fill: t.background, stroke: 1.6pt + c) }))
    rail-item(t, marker, w, i == items.len() - 1, gap, {
      if it.title != none { text(size: 0.82em, weight: 600, fill: t.muted-foreground, tracking: 0.03em, it.title); v(0.35em, weak: true) }
      if it.body != none { it.body }
    })
  })
}

/// A command-line session. Lines starting with `$ ` are commands.
#let terminal(title: "terminal", body) = context {
  let t = theme-state.get()
  let src = if type(body) == str { body } else if body.has("text") { body.text } else { panic("terminal: pass a string or raw block") }
  let dot(c) = box(circle(radius: 3.5pt, fill: c))
  let ed = is-editorial(t)
  // Editorial: no window chrome, just a dashed frame and a `$ title` label.
  if ed {
    return block(width: 100%, breakable: false, above: 1.6em, below: 1.2em, stroke: (paint: t.border, thickness: 0.6pt, dash: (3pt, 2pt)), inset: (x: 12pt, top: 12pt, bottom: 10pt), {
      place(top + left, dx: -4pt, dy: -12pt - 0.55em, box(fill: t.background, inset: (x: 4pt), text(font: t.mono, size: 0.78em, fill: t.muted-foreground, lower(title))))
      set text(font: t.mono, size: 0.85em)
      set par(leading: 0.6em)
      for line in src.trim().split("\n") {
        if line.starts-with("$ ") { text(fill: ink(t), weight: 700)[\$ ]; text(weight: 600, line.slice(2)) } else { text(fill: t.muted-foreground, line) }
        linebreak()
      }
    })
  }
  block(width: 100%, breakable: false, clip: true, radius: t.radius, stroke: 0.6pt + t.border, fill: t.muted, stack(
    block(width: 100%, inset: (x: 10pt, y: 7pt), stroke: (bottom: 0.6pt + t.border), grid(
      columns: (auto, 1fr), column-gutter: 10pt, align: horizon,
      stack(dir: ltr, spacing: 5pt, dot(rgb("#ff5f57")), dot(rgb("#febc2e")), dot(rgb("#28c840"))),
      align(center, text(size: 0.78em, fill: t.muted-foreground, font: t.mono, title)),
    )),
    block(width: 100%, inset: (x: 12pt, y: 10pt), {
      set text(font: t.mono, size: 0.85em)
      set par(leading: 0.6em)
      for line in src.trim().split("\n") {
        if line.starts-with("$ ") {
          text(fill: t.muted-foreground)[\$ ]; text(weight: 600, line.slice(2))
        } else {
          text(fill: t.muted-foreground, line)
        }
        linebreak()
      }
    }),
  ))
}
