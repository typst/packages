// mm-spickzettel – die Teile des Aufbaus: Titel des Blatts, Titel und Rahmen der
// Themenbox, Zellüberschriften und freie Trennlinien, je Wert aus `style` eine
// Gestalt. Die Karten (`box: "cards"`) stehen in cards.typ.
#import "internal.typ": current-accent, header-font-of, scope-here, seam-state, section-counter, title-font-of, topic-counter
#import "hand.typ": hand-line, hand-title, highlighter-stroke, tape-strip
#import "parts.typ": extra-height, ragged
#import "cards.typ"

// -----------------------------------------------------------------------------
// Farben und Text
// -----------------------------------------------------------------------------

#let is-light(color) = color.luma().components(alpha: false).first() > 62%

// Helle Farben bekommen dunkle Schrift, dunkle helle.
#let on-color(color) = if is-light(color) { black } else { white }

// Linienfarbe einer Box: ohne Akzent die Randfarbe des Themas. Mit Akzent bei
// Leisten (`header: "bar"`) und hellen Farben ein dunkler Ton davon, sonst die
// Akzentfarbe selbst.
#let line-color-of(theme, accent) = if accent == auto {
  theme.colors.border
} else if theme.style.header == "bar" or is-light(accent) {
  accent.darken(45%)
} else {
  accent
}

// Farbe der Trennlinien: neben Leisten und bei Freihandlinien immer die Randfarbe
#let divider-color-of(theme, accent) = if theme.style.header == "bar" or theme.style.dividers == "hand" {
  theme.colors.border
} else {
  line-color-of(theme, accent)
}

// Stärke der Trennlinien zwischen Zellen (`0pt` ohne Linien)
#let divider-width(theme) = if theme.style.dividers == "none" { 0pt } else if theme.sizes.divider == auto {
  theme.sizes.border
} else {
  theme.sizes.divider
}

// Text, dessen Versalien die ganze Höhe einnehmen: so sitzt er in seiner Fläche
// optisch mittig.
#let caps(body, ..style) = text(top-edge: "cap-height", bottom-edge: "baseline", number-type: "lining", ..style, body)

// Text in der Titelschrift. In Kalam bekommen römische Zahlen Querstriche (siehe
// `hand-title`); fehlt Kalam, springt die nächste Schrift ein und braucht keine.
// Nur in einem `context` aufrufen.
#let titled(theme, body, ..style) = {
  let font = title-font-of(theme)
  let first = if type(font) == array { font.first() } else { font }
  let width(f) = measure(text(20pt, font: f, "Hamburg")).width
  let by-hand = first == "Kalam" and width(font) != width(theme.typography.font)
  caps(font: font, weight: theme.typography.weights.title, ..style, if by-hand { hand-title(body) } else { body })
}

// -----------------------------------------------------------------------------
// Titel des Blatts (`style.title`)
// -----------------------------------------------------------------------------

// Baut den Titel des Blatts für Boxen der Breite `width`. Ergebnis: `extra` ist
// die Höhe, um die ein mehrzeiliger Titel die Kopfzeile wachsen lässt, `body` der
// Inhalt der Kopfzeile. Nur in einem `context` aufrufen.
#let sheet-title(theme, title, width) = {
  if title == none { return (extra: 0pt, body: none) }
  let kind = theme.style.title
  let size = theme.sizes.headline
  let ink = if kind == "double" { theme.colors.primary } else { theme.colors.on-surface }
  let label = if kind == "center" {
    ragged(size, text(size, font: title-font-of(theme), weight: theme.typography.weights.title, title))
  } else {
    ragged(size, titled(theme, title, size: size, fill: ink))
  }
  let extra = extra-height(label, width, size)
  let body = if kind == "center" {
    align(center + horizon, label)
  } else if kind == "headline" {
    // groß und linksbündig mit den Boxen, Abstand nach unten wie zwischen ihnen
    align(left + bottom, pad(bottom: theme.spacing.topic, label))
  } else if kind == "double" {
    // wie der Kopf einer Buchseite: starke und feine Linie darunter
    let strong = 2 * theme.sizes.border
    align(left + bottom, pad(bottom: 2.4mm, block(width: 100%, spacing: 0pt, stack(
      dir: ttb,
      label,
      v(2.2mm),
      line(length: 100%, stroke: ink + strong),
      v(strong / 2 + 0.5mm),
      line(length: 100%, stroke: ink + 0.5 * theme.sizes.border),
    ))))
  } else {
    // Markerstrich hinter der unteren Hälfte jeder Zeile
    let text-width = measure(width: width, label).width
    let pitch = measure(ragged(size, titled(theme, [X\ X], size: size))).height - measure(titled(theme, [X], size: size)).height
    let lines = 1 + int(calc.round(extra / pitch))
    align(center + horizon, box(width: text-width, {
      for i in range(lines) {
        place(bottom + left, dx: -3mm, dy: 1.1mm - i * pitch,
          highlighter-stroke(text-width + 7mm, 4.4mm, theme.colors.surface, seed: 3 + i))
      }
      align(center, label)
    }))
  }
  (extra: extra, body: body)
}

// -----------------------------------------------------------------------------
// Freie Trennlinien (`dividers: "inset"`, `"hand"`)
// -----------------------------------------------------------------------------

#let has-free-dividers(theme) = theme.style.dividers in ("inset", "hand")

// Trennlinie, die keinen Platz einnimmt. Waagerecht lässt sie an beiden Enden den
// Innenabstand der Zellen frei; so gibt es keine Kreuzungen. Senkrecht reicht sie
// bei `"inset"` bis an Band und Schlusslinie, bei `"hand"` bleiben auch dort die
// Enden frei.
#let free-divider(theme, accent, vertical: false, shift: 0pt) = {
  let hand = theme.style.dividers == "hand"
  let gap = if vertical and not hand { 0pt } else { theme.spacing.cell }
  let width = divider-width(theme)
  let paint = divider-color-of(theme, accent)
  let draw(total) = {
    let length = total - 2 * gap
    if hand {
      hand-line(length, stroke(paint: paint, thickness: width, cap: "round"), vertical: vertical,
        seed: total / 7pt, wobble: if vertical { 0.1mm } else { 0.15mm })
    } else if vertical {
      // schmale Flächen statt Strichen: überall gleich dick dargestellt
      place(dx: -width / 2, rect(width: width, height: length, fill: paint))
    } else {
      place(dy: -width / 2, rect(width: length, height: width, fill: paint))
    }
  }
  if vertical {
    place(top + left, dx: shift, block(width: 0pt, height: 100%, above: 0pt, below: 0pt, layout(size => {
      if size.height < 100000pt { place(top + left, dy: gap, draw(size.height)) }
    })))
  } else {
    place(top + left, dy: shift, block(width: 100%, height: 0pt, above: 0pt, below: 0pt, layout(size => {
      place(top + left, dx: gap, draw(size.width))
    })))
  }
}

// Steht direkt darüber eine fertige Zelle, trennt eine freie Linie sie ab.
#let seam-line(theme) = if has-free-dividers(theme) {
  if seam-state.get() { free-divider(theme, current-accent()) }
  seam-state.update(false)
}

// Meldet dem nächsten Baustein: hier endet eine Zelle.
#let end-seam(theme) = if has-free-dividers(theme) { seam-state.update(true) }

// -----------------------------------------------------------------------------
// Nummernkästchen (`numbering: "decimal"`)
// -----------------------------------------------------------------------------

// Höhe, Breite (reicht für „10.12“) und Abstand zum Titel. Im Band der Themenbox
// steht die Nummer in einem gleich breiten Feld genau darüber.
#let chip-height(theme) = theme.sizes.header.height * 0.66
#let chip-width(theme) = theme.sizes.header.font-size * 2
#let chip-gap = 0.55em

// -----------------------------------------------------------------------------
// Titel der Themenbox (`style.tab`)
// -----------------------------------------------------------------------------

// Baut den Titel einer Themenbox der Breite `room`; lange Titel brechen um und
// machen ihre Fläche höher. Ergebnis: `above` ist die Höhe über dem Rahmen, `tab`
// steht dort, `inside` ist die Höhe im Rahmen, `row` steht dort, `overlay` liegt
// oben mittig über allem. Nur in einem `context` aufrufen.
#let topic-title(theme, title, room, fill: black, ink: white, stroke: none, radius: 0pt, numbered: false) = {
  let kind = theme.style.tab
  let height = theme.sizes.title.height
  let size = theme.sizes.title.font-size
  let none-of = (above: 0pt, tab: none, inside: 0pt, row: none, overlay: none)
  let row(height, body, ..style) = block(width: 100%, height: height, above: 0pt, below: 0pt, breakable: false, ..style, body)

  if title == none {
    none-of
  } else if kind == "tab" {
    // Reiter, lückenlos über dem Rahmen
    let label = ragged(size, text(fill: ink, size, font: title-font-of(theme), weight: theme.typography.weights.title, title))
    let height = height + extra-height(label, room - 6mm, size)
    (..none-of, above: height, tab: box(
      fill: fill,
      height: height,
      stroke: stroke,
      radius: (top-left: radius, top-right: radius),
      inset: (left: 3mm, right: 3mm, y: 1mm),
      align(left + horizon, label),
    ))
  } else if kind == "badge" {
    // kräftige Pille, bündig mit den Karten darunter
    let gap = theme.spacing.section
    let side = height * 0.55
    let label = ragged(size, titled(theme, title, fill: ink, size: size))
    let tall = height + extra-height(label, room - 2 * (gap + side), size)
    (..none-of, inside: tall + 2 * gap, row: row(tall + 2 * gap, inset: gap, box(
      height: tall,
      fill: fill,
      radius: height / 2,
      inset: (x: side),
      align(left + horizon, label),
    )))
  } else if kind == "band" {
    // Band über die volle Breite, die Nummer in einem hellen Feld
    let air = 0.32em // Rand des Bandes über und unter dem Feld
    let number = box(width: chip-width(theme), height: height - 2 * air, fill: ink, align(center + horizon,
      titled(theme, context topic-counter.display(), size: size,
        fill: if type(fill) == color { fill } else { theme.colors.primary })))
    let label = ragged(size, titled(theme, title, fill: ink, size: size))
    let side = theme.spacing.cell
    let before = if numbered { chip-width(theme) + chip-gap } else { 0pt }
    let height = height + extra-height(label, room - 2 * side - before, size)
    (..none-of, inside: height, row: row(height, fill: fill, pad(x: side, grid(
      columns: (auto, 1fr),
      rows: 100%,
      align: left + horizon,
      column-gutter: if numbered { chip-gap } else { 0pt },
      if numbered { number },
      label,
    ))))
  } else {
    // Klebestreifen: zwei Drittel über der Kante, ein Drittel auf der Box
    // und nie breiter als die Box
    let label = ragged(size, titled(theme, title, fill: ink, size: size))
    let room = room - 2mm
    let most = calc.max(room - 6mm, 5mm)
    let height = height.to-absolute() + extra-height(label, most, size)
    let text-width = calc.min(measure(width: most, label).width + 0.1pt, most)
    let width = text-width + calc.min(12mm, room - text-width)
    (..none-of, above: height * 2 / 3, inside: height / 3 + 0.4mm, overlay: box(width: width, height: height, {
      place(top + left, tape-strip(width, height, fill))
      place(center + horizon, box(width: text-width, align(center, label)))
    }))
  }
}

// -----------------------------------------------------------------------------
// Rahmen der Themenbox (`style.box`)
// -----------------------------------------------------------------------------

// Setzt den Inhalt einer Themenbox in ihren Rahmen. `corners` sind die Ecken,
// `stroke` ist `auto` oder die Linie, die der Aufruf verlangt.
#let topic-frame(theme, accent, width, height, corners, body, stroke: auto, titled: true) = {
  let kind = theme.style.box
  let line-color = line-color-of(theme, accent)
  if kind == "note" {
    // Aufgeklebter Zettel mit Schattenkante. Der Schatten nimmt keinen Platz ein,
    // er ragt in den Zwischenraum. Wenige Ebenen, denn Typst begrenzt die
    // Schachtelungstiefe des Inhalts.
    let shade = 1.1mm
    let outline = if stroke != auto { stroke } else { theme.colors.border + theme.sizes.border }
    let full(size) = if size == auto { auto } else { 100% }
    box(width: width, height: height, radius: corners, fill: theme.colors.shadow,
      outset: (left: -shade, top: -shade, right: shade, bottom: shade),
      box(width: full(width), height: full(height), radius: corners, fill: white, stroke: outline, clip: true, {
        body
        // Kontur noch einmal zuoberst: Grafiken, die bis an den Rand laufen,
        // sollen sie nicht halb überdecken
        if width != auto and height != auto {
          place(top + left, block(width: 100%, height: 100%, radius: corners, stroke: outline))
        }
      }))
  } else {
    let closing = rect(width: 100%, height: theme.sizes.border, fill: line-color)
    box(
      width: width,
      height: height,
      stroke: if stroke != auto { stroke } else if kind == "outline" { line-color + theme.sizes.border } else { none },
      fill: if kind == "cards" { cards.tones(theme, accent).box } else { none },
      radius: corners,
      clip: true,
      {
        body
        // Schlusslinie; ohne Titel begrenzt eine zweite die Box auch oben
        if kind == "closed" and stroke == auto {
          place(bottom + left, closing)
          if not titled { place(top + left, closing) }
        }
      },
    )
  }
}

// -----------------------------------------------------------------------------
// Zellüberschrift (`style.header`)
// -----------------------------------------------------------------------------

#let cell-header(theme, body, fill: auto, height: auto) = {
  let accent = current-accent()
  let kind = theme.style.header
  let side = theme.spacing.cell // die Beschriftung beginnt so weit links wie der Zelleninhalt
  let wanted = if height == auto { theme.sizes.header.height } else { height }
  let size = theme.sizes.header.font-size
  let type-style = (font: header-font-of(theme), weight: theme.typography.weights.header)
  let row(..style, body) = block(width: 100%, above: 0pt, below: 0pt, breakable: false, ..style, body)

  if kind == "label" {
    cards.label-box(theme, accent, body, fill: fill, height: height, free: true)
  } else if kind == "bar" {
    let line = line-color-of(theme, accent) + theme.sizes.border
    // Seitlich um die halbe Linienstärke eingerückt, damit die Leiste die
    // senkrechten Trennlinien und den Rahmen nicht halb überdeckt.
    let frame-width = if theme.style.box == "outline" { theme.sizes.border } else { 0pt }
    let inset = 2mm
    let label = ragged(size, text(
      fill: if fill == auto and accent != auto { black } else { theme.colors.on-surface },
      size: size,
      ..type-style,
      body,
    ))
    let bar(height) = row(
      height: height,
      fill: if fill != auto { fill } else if accent != auto { accent.lighten(80%) } else { theme.colors.surface },
      stroke: (top: line, bottom: line),
      inset: (x: inset),
      align(left + horizon, label),
    )
    // Lange Überschriften brechen um und machen die Leiste höher
    pad(x: calc.max(frame-width, divider-width(theme)) / 2, if type(wanted) == length and body != none {
      layout(area => bar(wanted + extra-height(label, area.width - 2 * inset, size)))
    } else {
      bar(wanted)
    })
  } else if kind == "chip" {
    // Nummernkästchen und Titel, beide nach Versalhöhe auf derselben Mitte. Lange
    // Titel brechen um und machen die Überschrift höher.
    let plate = if fill != auto { fill } else if accent != auto { accent } else { theme.colors.surface }
    let plate-ink = if fill == auto and accent == auto { theme.colors.on-surface } else if type(plate) == color { on-color(plate) } else { white }
    let ink = if accent == auto { theme.colors.primary } else { accent.darken(if is-light(accent) { 60% } else { 30% }) }
    let scope = scope-here()
    let numbered = body != none and scope != none and scope.number != none
    let words(..style, body) = caps(..type-style, ..style, body)
    let chip = chip-height(theme)
    let air = (chip.to-absolute() - measure(words(size: size)[X]).height) / 2
    if numbered { section-counter.step() }
    row(
      height: height,
      inset: (x: side, top: if type(wanted) == length { wanted - chip } else { 0pt }),
      grid(
        columns: (auto, 1fr),
        column-gutter: if numbered { chip-gap } else { 0pt },
        if numbered {
          box(width: chip-width(theme), height: chip, fill: plate, align(center + horizon,
            words(fill: plate-ink, size: size * 0.85, [#scope.number.#(section-counter.get().first() + 1)])))
        },
        pad(y: air, {
          ragged(size, words(fill: ink, size: size, body))
        }),
      ),
    )
  } else {
    // Textmarkerstrich, so lang wie der Text; er sitzt tief in seiner Zeile, näher
    // am eigenen Inhalt. Lange Überschriften brechen um und machen sie höher.
    layout(area => {
      let bleed = side * 0.6 // so weit ragt der Strich über den Text hinaus
      let words(body) = caps(fill: theme.colors.on-surface, size: size, ..type-style, body)
      let one-line = measure(words[X]).height
      let label = block(width: calc.min(measure(width: area.width - 2 * side, ragged(size, words(body))).width + 0.1pt, area.width - 2 * side), {
        ragged(size, words(body))
      })
      let (width, height: tall) = measure(label)
      let extra = tall - one-line
      let long = width + 2 * bleed + 1mm
      let thick = measure(text(size)[Hg]).height + 1.6mm + extra
      let paint = if fill != auto { fill } else if accent != auto { accent.lighten(62%) } else { theme.colors.surface }
      row(height: if type(wanted) == length { wanted + extra } else { wanted }, if body != none {
        place(bottom + left, dx: side - bleed, box(width: long, height: thick, {
          place(top + left, highlighter-stroke(long, thick, paint, seed: width / 3pt))
          place(horizon + left, dx: bleed, label)
        }))
      })
    })
  }
}
