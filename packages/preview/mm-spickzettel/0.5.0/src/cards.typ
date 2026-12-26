// mm-spickzettel – Karten: der Bau des Aufbaus `style.box: "cards"`.
//
// Eine Themenbox ist eine getönte Fläche, jede Zelle darin eine eigene weiße
// Karte. Zwischen den Karten und am Rand der Box liegt überall dieselbe Fuge
// (`spacing.section`). Überschriften sitzen als Etikett in der Ecke der Karte.
#import "internal.typ": header-font-of
#import "parts.typ": cell-inset, is-bare, is-prose, overflow-check, parts, ragged

// -----------------------------------------------------------------------------
// Farbtöne
// -----------------------------------------------------------------------------

// Ton einer Farbe mit fester Helligkeit: so wirken Flächen aller Farben gleich
// schwer, auch in Graustufen. `chroma` begrenzt die Buntheit.
#let tone(color, lightness, chroma) = {
  let (_, c, h, ..) = oklch(color).components()
  oklch(lightness, calc.min(c, chroma), h)
}

// Alle Töne einer Themenbox aus ihrer Farbe
#let tones(theme, accent) = {
  let base = if accent == auto { theme.colors.primary } else { accent }
  if type(base) != color { base = theme.colors.border }
  (
    base: base,
    box: tone(base, 88.5%, 0.04), // Fläche der Themenbox
    label: tone(base, 82%, 0.075), // Etikett der Zellüberschrift
    line: tone(base, 66%, 0.085), // Rand der Karten
    ink: tone(base, 27%, 0.09), // Schrift auf dem Etikett
  )
}

// -----------------------------------------------------------------------------
// Karte und Etikett
// -----------------------------------------------------------------------------

// Eckenradius der Karten: parallel zur Ecke der Box
#let card-radius(theme) = calc.max(theme.sizes.radius.to-absolute() - theme.spacing.section.to-absolute(), 0.6mm.to-absolute())

// Füllt ein Inhalt die Höhe, wird er mit `true` gesetzt; beim Messen (Höhe ohne
// Grenze) mit `false`, sonst hätte er keine natürliche Höhe.
#let when-filling(fills, make) = if fills {
  layout(size => make(size.height < 100000pt))
} else {
  make(false)
}

// Weiße Karte. `joined`: oben offen, weil dort das Etikett anschließt. `bleed`:
// Flächen im Inhalt dürfen bis an den Rand reichen, ohne ihn zu überdecken.
#let card(theme, accent, body, fills: false, joined: false, bleed: false) = {
  let r = card-radius(theme)
  let line = tones(theme, accent).line + theme.sizes.border
  let outline = (
    radius: if joined { (bottom: r) } else { r },
    stroke: if joined { (x: line, bottom: line) } else { line },
  )
  block(
    width: 100%,
    height: if fills { 100% } else { auto },
    fill: white,
    ..outline,
    above: theme.spacing.section,
    below: theme.spacing.section,
    breakable: false,
    clip: bleed,
    {
      body
      if bleed and fills { place(top + left, block(width: 100%, height: 100%, ..outline)) }
    },
  )
}

// Etikett mit der Überschrift. In der Karte schließt es bündig an deren Ecke an,
// `free` steht es allein auf der getönten Fläche.
#let label-box(theme, accent, body, fill: auto, height: auto, free: false) = {
  let tone = tones(theme, accent)
  let r = card-radius(theme)
  let wanted = if height == auto { theme.sizes.header.height } else { height }
  let words(body) = text(
    fill: tone.ink,
    font: header-font-of(theme),
    size: theme.sizes.header.font-size,
    weight: theme.typography.weights.header,
    top-edge: "cap-height",
    bottom-edge: "baseline",
    body,
  )
  let content = ragged(theme.sizes.header.font-size, words(body))
  // Die Versalien stehen genau in der Mitte; eine zweite Zeile macht es höher
  let caps = measure(words[H]).height
  let measured = type(wanted) == length
  // in der Karte an die Innenkante des Rands, damit die Linie überall gleich dick bleibt
  let edge = if free { 0pt } else { theme.sizes.border / 2 }
  pad(left: edge, top: edge, block(
    height: if measured { auto } else { wanted },
    fill: if fill == auto { tone.label } else { fill },
    radius: if free { r } else { (top-left: calc.max(r - edge * 1.7, 0pt), bottom-right: r) },
    inset: (left: theme.spacing.cell - edge, right: theme.spacing.cell, y: if measured { calc.max((wanted.to-absolute() - caps) / 2, 0pt) } else { 0pt }),
    above: theme.spacing.section,
    below: theme.spacing.section * 0.6,
    breakable: false,
    if measured { content } else { align(horizon, content) },
  ))
}

// Kopf einer Karte, an den der Inhalt darunter ohne Fuge anschließt
#let cap(theme, accent, label) = {
  let r = card-radius(theme)
  let line = tones(theme, accent).line + theme.sizes.border
  block(
    width: 100%,
    fill: white,
    radius: (top: r),
    stroke: (x: line, top: line),
    outset: (bottom: 1pt), // keine Haarfuge zum Inhalt
    above: 0pt,
    below: 0pt,
    label,
  )
}

// Überschrift über einem Baustein. Trägt er selbst keine Überschriften, schließt
// er an sie an (`joined`), sonst steht sie als eigenes Etikett darüber.
#let headed(theme, accent, title, part, fills: false, shown: true, fill: auto, height: auto) = {
  let joined = part.plain
  grid(
    columns: (1fr,),
    rows: (auto, if fills { 1fr } else { auto }),
    row-gutter: if joined { 0pt } else { theme.spacing.section * 0.6 },
    if joined {
      cap(theme, accent, label-box(theme, accent, title, fill: fill, height: height))
    } else {
      label-box(theme, accent, title, fill: fill, height: height, free: true)
    },
    (part.make)(fills, (joined: joined, shown: shown)),
  )
}

// Bausteine untereinander, mit Fugen. Der letzte füllt den Rest der Höhe.
#let arrange(theme, accent, parts, fills: false) = {
  let gap = theme.spacing.section
  let rows = ()
  let i = 0
  while i < parts.len() {
    let part = parts.at(i)
    let next = parts.at(i + 1, default: none)
    let step = 1
    if part.kind == "section" and next != none and next.kind in ("cell", "grid") and next.plain {
      step = 2
    }
    let last = i + step >= parts.len()
    let fill-row = fills and last and part.kind != none and (part.kind != "section" or step == 2)
    rows.push((
      size: if fill-row { 1fr } else { auto },
      gap: if part.kind == "section" and step == 1 { gap * 0.6 } else { gap },
      body: if step == 2 {
        headed(theme, accent, part.title, next, fills: fill-row, fill: part.fill, height: part.height)
      } else if part.kind in ("cell", "grid") {
        (part.make)(fill-row, none)
      } else {
        part.body
      },
    ))
    i += step
  }
  if rows.len() == 1 and rows.first().size == auto { return rows.first().body }
  grid(
    columns: (1fr,),
    rows: rows.map(row => row.size),
    row-gutter: rows.slice(0, calc.max(rows.len() - 1, 0)).map(row => row.gap),
    ..rows.map(row => row.body),
  )
}

// Ein Platz in einer Anordnung mit Trennung: Zellen bringen ihre Karte mit,
// anderer Inhalt bekommt eine.
#let slot(theme, accent, item, fills: false, group: none) = {
  let found = parts(item)
  let joined = group != none and group.joined
  if is-bare(item) {
    let shown = group == none or group.shown
    // loser Text bekommt den Innenabstand einer Zelle, eine Fläche reicht bis an den Rand
    let prose = is-prose(item)
    let item = if prose { pad(..cell-inset(theme, none), item) } else { item }
    let body = if shown { item } else { hide(item) }
    when-filling(fills, fills => card(theme, accent, fills: fills, joined: joined, bleed: not prose, {
      if fills { overflow-check(item, slack: if prose { 0pt } else { theme.spacing.cell * 1.5 }) }
      if fills { align(horizon, body) } else { body }
    }))
  } else if found.len() == 1 and found.first().kind in ("cell", "grid") {
    (found.first().make)(fills, group)
  } else {
    if group != none and not group.shown {
      found = found.map(part => if part.kind == none { (..part, body: hide(part.body)) } else { part })
    }
    arrange(theme, accent, found, fills: fills)
  }
}

// Spaltenbreiten in Längen, sofern sie sich ohne den Inhalt bestimmen lassen
#let column-widths(columns, count, total, gutter) = {
  let list = if type(columns) == array { columns } else { count * (1fr,) }
  if type(gutter) != length or list.any(entry => type(entry) not in (length, ratio, relative, fraction)) { return none }
  let room = total - gutter.to-absolute() * (count - 1)
  let fixed(entry) = if type(entry) == length { entry.to-absolute() } else {
    let r = entry + 0pt
    r.length.to-absolute() + r.ratio * total
  }
  let rest = room - list.filter(entry => type(entry) != fraction).map(fixed).sum(default: 0pt)
  let shares = list.filter(entry => type(entry) == fraction).sum(default: 0fr)
  list.map(entry => if type(entry) == fraction { rest * (entry / shares) } else { fixed(entry) })
}

// Anordnung mit Fugen: jeder Platz eine Karte
#let card-grid(theme, accent, items, direction, columns, rows, gutter, group: none) = {
  let across = direction == "horizontal"
  let track(i) = if across { rows } else if type(rows) == array { rows.at(calc.min(i, rows.len() - 1)) } else { rows }
  let fills(i) = track(i) != auto and type(track(i)) != int
  let slots(filled) = items.enumerate().map(((i, item)) => {
    let joined = group != none and group.joined and i == 0
    slot(theme, accent, item, fills: filled(i), group: if group == none { none } else { (..group, joined: joined) })
  })
  let build(rows, filled) = grid(
    columns: columns,
    rows: rows,
    align: top,
    column-gutter: if across { gutter } else { 0pt },
    row-gutter: if across { 0pt } else { gutter },
    ..slots(filled)
  )
  if across and rows == auto {
    // Karten einer Reihe sind gleich hoch, so hoch wie die höchste
    layout(size => {
      let widths = column-widths(columns, items.len(), size.width, gutter)
      if widths == none { return build(rows, _ => false) }
      let height = calc.max(0pt, ..slots(_ => false).zip(widths).map(((it, w)) => measure(block(width: w, it)).height))
      build((height,), _ => true)
    })
  } else {
    build(rows, fills)
  }
}
