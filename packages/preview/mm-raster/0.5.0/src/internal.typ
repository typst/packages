// Interne Helfer von mm-raster, nicht Teil der Schnittstelle.

// CeTZ wird nur in den Funktionsrümpfen importiert, damit seine Namen (`draw`,
// `canvas`) hier nichts überdecken.
#import "internal/check.typ": fail

/// Die benannten Argumente des Sinks ohne `rows`: Die übrigen Namen prüft
/// `check-named`, `rows:` bekommt in `leading-rows` seine eigene Meldung.
///
/// - args (arguments): der Sink der Funktion
/// -> dictionary
#let named-except-rows(args) = {
  let named = args.named()
  if "rows" in named { let _ = named.remove("rows") }
  named
}

/// Liest das optionale führende Hauptargument `rows` aus dem Sink und lehnt
/// alles Weitere ab: `rows:` mit Namen und ein zweites Positionsargument.
///
/// - function (str): Funktionsname für die Meldung (`"kariert"`, `"liniert"`)
/// - args (arguments): der Sink der Funktion
/// - second (str): Abhilfe für ein zweites Positionsargument
/// -> dictionary
#let leading-rows(function, args, second) = {
  let named = args.named()
  if "rows" in named {
    fail("mm-raster", function, "`rows` steht vorn ohne Namen – `" + function + "(" + repr(named.rows) + ")` schreiben")
  }
  let positional = args.pos()
  if positional.len() > 1 {
    fail("mm-raster", function, "zweites Positionsargument – " + second)
  }
  let given = positional.len() == 1
  let rows = if given { positional.first() } else { 1 }
  if type(rows) != int and type(rows) != fraction {
    fail(
      "mm-raster",
      function,
      "die Zeilenzahl vorn erwartet eine ganze Zahl oder einen Anteil wie `1fr`, bekam `"
        + repr(rows)
        + "` ("
        + repr(type(rows))
        + ") – zum Beispiel `"
        + function
        + "(4)`",
    )
  }
  (rows: rows, given: given)
}

/// Lehnt Längen ab, die nicht größer als 0 sind. Anteile von `em` zählen mit;
/// Typst kann `1em` und `0pt` sonst nicht vergleichen.
///
/// - function (str): Funktionsname für die Meldung
/// - name (str): Name des Parameters
/// - value (length, auto): die Länge; `auto` wird übersprungen
/// -> none
#let check-positive-length(function, name, value) = {
  if value != auto and value.abs <= 0pt and value.em <= 0 {
    fail("mm-raster", function, "`" + name + "` muss größer als 0 sein, bekam `" + repr(value) + "`")
  }
}

/// Lehnt Anzahlen unter 1 ab (Zeilen, Kästchen, Zeilen je Beschriftung).
///
/// - function (str): Funktionsname für die Meldung
/// - name (str): Beschreibung des Werts, zum Beispiel "`columns`"
/// - value (int, any): die Anzahl; andere Typen werden übersprungen
/// -> none
#let check-positive-count(function, name, value) = {
  if type(value) == int and value < 1 {
    fail("mm-raster", function, name + " muss mindestens 1 sein, bekam `" + repr(value) + "`")
  }
}

/// Prüft, ob die verfügbare Breite begrenzt ist. Auf einer Seite mit
/// `width: auto` und in `measure` ohne Breite ist sie es nicht.
///
/// - function (str): Funktionsname für die Meldung
/// - available (length): verfügbare Breite aus `layout`
/// - remedy (str): Abhilfe
/// -> none
#let check-finite-width(function, available, remedy) = {
  if available.pt() > 100000 {
    fail(
      "mm-raster",
      function,
      "die verfügbare Breite ist unbegrenzt, zum Beispiel bei `#set page(width: auto)` – " + remedy,
    )
  }
}

/// Zahl der ganzen Kästchen, die in die verfügbare Breite passen, mindestens
/// eines. Die Toleranz fängt Rundungsreste ab (16 cm sind genau 32 Kästchen).
///
/// - available (length): verfügbare Breite
/// - grid-size (length): Kantenlänge eines Kästchens
/// -> int
#let fitting-columns(available, grid-size) = calc.max(1, calc.floor(available / grid-size + 0.0001))

/// Breite des Texts über dem Raster: links und rechts bleibt ein Kästchen frei.
///
/// - right (int, length): Breite des Felds in Kästchen oder als Länge
/// - grid-size (length): Kantenlänge eines Kästchens
/// -> length
#let overlay-width(right, grid-size) = {
  let total = if type(right) == length { right } else { right * grid-size }
  calc.max(grid-size, total - 2 * grid-size)
}

/// Hintergrund der kleinen Kästen hinter Beschriftungen und Zahlen: die Farbe
/// des Felds, sonst Weiß.
///
/// - fill (color, gradient, tiling, none): Hintergrund des Felds
/// -> color
#let label-fill(fill) = if type(fill) == color { fill } else { white }

/// Beschriftungen der Kästchen- und Punktfelder mit ihrer Lage. Passt eine nicht
/// bis zum rechten Feldrand, bricht sie um und wächst nach unten; die folgenden
/// rücken um ganze Kästchen nach. Nur innerhalb von `layout` aufrufen.
///
/// - items (array): Beschriftungen
/// - item-rows (int): Kästchen je Beschriftung
/// - width (length): Breite des Felds
/// - grid-size (length): Kantenlänge eines Kästchens
/// - fill (color, gradient, tiling, none): Hintergrund des Felds
/// -> dictionary
#let place-labels(items, item-rows, width, grid-size, fill) = {
  let label(body) = box(fill: label-fill(fill), inset: 4pt, body)
  let room = calc.max(grid-size, width - 0.75 * grid-size)
  let line = measure(label[X]).height
  let row = 0
  let labels = ()
  for item in items {
    let body = label[#item]
    if measure(body).width > room {
      body = box(width: room, fill: label-fill(fill), inset: 4pt)[#item]
      let extra = calc.max(0pt, measure(body).height - line)
      // Die erste Textzeile steht so hoch wie eine einzeilige Beschriftung.
      labels.push((body: body, row: row, shift: line / 2, anchor: "north-west"))
      row += item-rows + calc.ceil(extra / grid-size - 0.0001)
    } else {
      labels.push((body: body, row: row, shift: 0pt, anchor: "west"))
      row += item-rows
    }
  }
  (labels: labels, rows: row)
}

/// Zeichnet ein kariertes Feld mit fester Zeilenzahl oder fester Höhe.
///
/// - rows (int): Zeilenzahl
/// - breadth (int, length, auto): Breite in Kästchen, als Länge oder die verfügbare Breite
/// - height (length, auto): feste Höhe statt der Zeilenzahl
/// - grid-size (length): Kantenlänge eines Kästchens
/// - items (array): Beschriftungen
/// - item-rows (int): Kästchen je Beschriftung
/// - annotations (array, none): CeTZ-Elemente über dem Raster
/// - overlay (content, str, none): Inhalt über dem Raster
/// - stroke (stroke, auto): Linienstil
/// - fill (color, none): Hintergrund
/// -> content
#let draw-squares(rows, breadth, height, grid-size, items, item-rows, annotations, overlay, stroke, fill) = layout(size => {
  import "@preview/cetz:0.4.2": canvas, draw
  // `em` in feste Längen umrechnen, damit sich alle Längen teilen lassen
  let grid-size = grid-size.to-absolute()
  let height = if height != auto { height.to-absolute() } else { auto }
  let breadth = if type(breadth) == length { breadth.to-absolute() } else { breadth }
  let right = if breadth != auto { breadth } else {
    check-finite-width("kariert", size.width, "`columns` oder `width` angeben")
    fitting-columns(size.width, grid-size)
  }
  let field-width = if type(right) == length { right } else { right * grid-size }
  let (labels, rows: label-rows) = place-labels(items, item-rows, field-width, grid-size, fill)
  let total-height = if items.len() != 0 and rows == 1 and height == auto {
    label-rows * grid-size
  } else if height != auto {
    height
  } else {
    rows * grid-size
  }
  canvas(
    length: grid-size,
    {
      draw.set-style(stroke: stroke)

      draw.rect((0, 0), (right, total-height), ..if fill != none { (fill: fill) })
      draw.grid((0, 0), (right, total-height))

      for label in labels {
        draw.content(
          (0.75, total-height - (label.row + 1) * grid-size + label.shift),
          label.body,
          anchor: label.anchor,
        )
      }
      if overlay != none {
        draw.content(
          (grid-size, total-height),
          [#box(inset: (y: 2 / 3 * grid-size), width: overlay-width(right, grid-size), overlay)],
          anchor: "north-west",
        )
      }
      annotations
    },
  )
})

/// Linienstile der Schreiblinien: Mittellinie gestrichelt, Oberlinie hell.
#let middle-stroke = (paint: black.lighten(55%), thickness: 0.4pt, dash: "dashed")
#let upper-stroke = (paint: black.lighten(75%), thickness: 0.4pt)
/// Linienstil der Randlinie.
#let margin-stroke = (paint: rgb("#D9534F").lighten(20%), thickness: 0.8pt)
/// Lage von Mittel- und Oberlinie über der Grundlinie, in Zeilenhöhen.
#let middle-at = 0.3
#let upper-at = 0.6

/// Zeichnet ein liniertes Feld mit fester Zeilenzahl.
///
/// - rows (int): Zeilenzahl
/// - width (length, auto): Breite
/// - line-height (length): Zeilenhöhe
/// - items (array): Beschriftungen
/// - item-rows (int): Zeilen je Beschriftung
/// - stroke (stroke, auto): Linienstil
/// - style (str): `"plain"` oder `"schreiblinien"`
/// - margin (length, none): Abstand der Randlinie vom linken Rand
/// - numbered (bool): Zeilennummern am Rand
/// -> content
#let draw-lines(
  rows,
  width,
  line-height,
  items,
  item-rows,
  stroke,
  style: "plain",
  margin: none,
  numbered: false,
) = {
  import "@preview/cetz:0.4.2": canvas, draw
  // Breite des linken Streifens für Rand und Nummern
  let band = if margin != none { margin } else if numbered { 0.8cm } else { 0pt }
  let item-x = band / line-height + 0.1

  move(dy: line-height * 0.5)[
    #layout(size => {
      let right = if width != auto { width } else {
        check-finite-width("liniert", size.width, "`width` angeben")
        size.width
      }
      // Eine Beschriftung, die nicht in die Zeile passt, läuft auf den folgenden
      // Linien weiter. Mit Beschriftungen ergibt sich die Zeilenzahl aus ihnen.
      let room = calc.max(line-height, right - item-x * line-height)
      let labels = ()
      let label-rows = 0
      for item in items {
        let body = [#item]
        let needed = 1
        if measure(body).width > room {
          body = box(width: room, {
            set text(top-edge: "baseline", bottom-edge: "baseline")
            set par(leading: line-height, spacing: line-height, justify: false)
            [#item]
          })
          needed += int(calc.round(measure(body).height / line-height))
        }
        labels.push((body: body, row: label-rows, anchor: if needed > 1 { "north-west" } else { "south-west" }))
        label-rows += calc.max(item-rows, needed)
      }
      let rows = if items.len() != 0 { label-rows } else { rows }
      canvas(
        length: line-height,
        {
          draw.set-style(stroke: stroke)
          for row in range(rows) {
            if style == "schreiblinien" {
              draw.line((0, row + upper-at), (right, row + upper-at), stroke: upper-stroke)
              draw.line((0, row + middle-at), (right, row + middle-at), stroke: middle-stroke)
            }
            draw.line((0, row), (right, row))
          }
          if margin != none {
            let top = if style == "schreiblinien" { upper-at + 0.15 } else { 0.9 }
            draw.line((margin, -0.3), (margin, rows - 1 + top), stroke: margin-stroke)
          }
          if numbered {
            for row in range(rows) {
              let number = text(size: 0.7em, fill: black.lighten(40%))[#(rows - row)]
              if margin != none {
                draw.content((band / line-height - 0.15, row + 0.04), number, anchor: "south-east")
              } else {
                draw.content((0.1, row + 0.04), number, anchor: "south-west")
              }
            }
          }
          for label in labels {
            draw.content((item-x, (rows - 1) - label.row), label.body, anchor: label.anchor)
          }
        },
      )
    })
  ]

  // Abstand unter den Zeilen. `move` schiebt das Feld um eine halbe Zeile nach
  // unten; ab 1,5 cm Zeilenhöhe wächst der Abstand genau so mit, sonst liefe die
  // letzte Linie in den folgenden Text.
  let limit = 1.5cm
  v(1em * (calc.min(line-height, limit) / 1cm) + 0.5 * calc.max(0cm, line-height - limit))
}

/// Zeichnet die Linien eines flexiblen linierten Felds: Sie verteilen sich
/// gleichmäßig über die ganze Höhe, die letzte sitzt am unteren Rand.
///
/// - height (length): tatsächliche Höhe des Felds
/// - width (length, auto): Breite
/// - line-height (length): gewünschte Zeilenhöhe
/// - stroke (stroke, auto): Linienstil
/// - style (str): `"plain"` oder `"schreiblinien"`
/// - margin (length, none): Abstand der Randlinie vom linken Rand
/// - numbered (bool): Zeilennummern am Rand
/// -> content
#let draw-flex-lines(height, width, line-height, stroke, style: "plain", margin: none, numbered: false) = {
  let count = calc.max(1, int(calc.round(height / line-height)))
  let distance = height / count
  let band = if margin != none { margin } else if numbered { 0.8cm } else { 0pt }
  block(height: height, width: if width != auto { width } else { 100% }, {
    for index in range(count) {
      let y = distance * (index + 1)
      if style == "schreiblinien" {
        place(top + left, dy: y - distance * upper-at, line(length: 100%, stroke: upper-stroke))
        place(top + left, dy: y - distance * middle-at, line(length: 100%, stroke: middle-stroke))
      }
      // `auto`: Typsts eigene Vorgabe für Linien
      place(top + left, dy: y, line(length: 100%, ..if stroke != auto { (stroke: stroke) }))
      if numbered {
        let number = text(size: 0.7em, fill: black.lighten(40%))[#(index + 1)]
        place(
          top + left,
          dy: y - distance,
          box(
            height: distance,
            width: if margin != none { band - 0.15cm } else { band },
            inset: (bottom: 0.04 * distance),
            align(bottom + if margin != none { right } else { left }, number),
          ),
        )
      }
    }
    if margin != none {
      let gap = if style == "schreiblinien" { distance * (1 - upper-at - 0.15) } else { 0pt }
      place(top + left, dx: margin, dy: gap, line(angle: 90deg, length: height - gap, stroke: margin-stroke))
    }
  })
}

/// Gemeinsamer Zusatz der Punktfelder: Beschriftungen im Raster und der
/// Aufgabentext oben links. Die Einheit ist ein Kästchen.
///
/// - right (int, length): rechter Rand
/// - total-height (length): Höhe des Felds
/// - grid-size (length): Kantenlänge eines Kästchens
/// - labels (array): Beschriftungen mit Lage aus `place-labels`
/// - overlay (content, str, none): Inhalt über dem Raster
/// -> array
#let draw-extras(right, total-height, grid-size, labels, overlay) = {
  import "@preview/cetz:0.4.2": draw
  let elements = ()
  for label in labels {
    elements += draw.content(
      (0.75, total-height - (label.row + 1) * grid-size + label.shift),
      label.body,
      anchor: label.anchor,
    )
  }
  if overlay != none {
    elements += draw.content(
      (grid-size, total-height),
      [#box(inset: (y: 2 / 3 * grid-size), width: overlay-width(right, grid-size), overlay)],
      anchor: "north-west",
    )
  }
  elements
}

/// Zeichnet ein Punktraster mit fester Zeilenzahl oder fester Höhe.
///
/// - rows (int): Zeilenzahl
/// - breadth (int, length, auto): Breite in Kästchen, als Länge oder die verfügbare Breite
/// - height (length, auto): feste Höhe statt der Zeilenzahl
/// - grid-size (length): Abstand der Punkte
/// - dot-size (length): Durchmesser eines Punkts
/// - items (array): Beschriftungen
/// - item-rows (int): Zeilen je Beschriftung
/// - annotations (array, none): CeTZ-Elemente über dem Raster
/// - overlay (content, str, none): Inhalt über dem Raster
/// - paint (color): Farbe der Punkte
/// - fill (color, none): Hintergrund
/// -> content
#let draw-dots(
  rows,
  breadth,
  height,
  grid-size,
  dot-size,
  items,
  item-rows,
  annotations,
  overlay,
  paint,
  fill,
) = layout(size => {
  import "@preview/cetz:0.4.2": canvas, draw
  // `em` in feste Längen umrechnen, damit sich alle Längen teilen lassen
  let grid-size = grid-size.to-absolute()
  let height = if height != auto { height.to-absolute() } else { auto }
  let breadth = if type(breadth) == length { breadth.to-absolute() } else { breadth }
  let right = if breadth != auto { breadth } else {
    check-finite-width("punktiert", size.width, "`columns` oder `width` angeben")
    fitting-columns(size.width, grid-size)
  }
  let field-width = if type(right) == length { right } else { right * grid-size }
  let (labels, rows: label-rows) = place-labels(items, item-rows, field-width, grid-size, fill)
  let total-height = if items.len() != 0 and rows == 1 and height == auto {
    label-rows * grid-size
  } else if height != auto {
    height
  } else {
    rows * grid-size
  }
  let across = calc.floor((if type(right) == length { right / grid-size } else { right }) + 0.000001)
  let down = calc.floor(total-height / grid-size + 0.000001)
  canvas(
    length: grid-size,
    {
      if fill != none {
        draw.rect((0, 0), (right, total-height), fill: fill, stroke: none)
      }
      for column in range(across + 1) {
        for row in range(down + 1) {
          draw.circle((column * grid-size, row * grid-size), radius: dot-size / 2, fill: paint, stroke: none)
        }
      }
      draw-extras(right, total-height, grid-size, labels, overlay)
      annotations
    },
  )
})

/// Zeichnet Millimeterpapier. Die Einheit der Zeichnung ist ein Zentimeter.
///
/// - width (length, auto): Breite; `auto`: die verfügbare Breite
/// - height (length): Höhe
/// - paint (color): Farbe der Linien
/// - annotations (array, none): CeTZ-Elemente über dem Papier
/// - overlay (content, str, none): Inhalt über dem Papier
/// - fill (color, none): Hintergrund
/// -> content
#let draw-millimeter(width, height, paint, annotations, overlay, fill) = layout(size => {
  import "@preview/cetz:0.4.2": canvas, draw
  if width == auto { check-finite-width("millimeter", size.width, "`width` angeben") }
  let across = calc.floor((if width != auto { width } else { size.width }) / 1mm + 0.000001)
  let down = calc.floor(height / 1mm + 0.000001)
  let w = across / 10
  let h = down / 10
  let fine = (paint: paint.lighten(65%), thickness: 0.25pt)
  let half = (paint: paint.lighten(30%), thickness: 0.4pt)
  let full = (paint: paint, thickness: 0.6pt)
  let style(step) = if calc.rem(step, 10) == 0 { full } else if calc.rem(step, 5) == 0 { half } else { fine }
  canvas(
    length: 1cm,
    {
      if fill != none {
        draw.rect((0, 0), (w, h), fill: fill, stroke: none)
      }
      // erst die feinen, dann die kräftigeren Linien, damit diese oben liegen
      for kind in (fine, half, full) {
        for step in range(across + 1) {
          if style(step) == kind {
            draw.line((step / 10, 0), (step / 10, h), stroke: kind)
          }
        }
        for step in range(down + 1) {
          if style(step) == kind {
            draw.line((0, step / 10), (w, step / 10), stroke: kind)
          }
        }
      }
      if overlay != none {
        draw.content((0.3, h), [#box(inset: (y: 0.3cm), width: w * 1cm - 0.6cm, overlay)], anchor: "north-west")
      }
      annotations
    },
  )
})

/// Prüft eine Bereichsangabe `(min, max)` von `koordinatensystem`.
///
/// - name (str): Name des Parameters (`"x-range"`, `"y-range"`)
/// - value (array, auto): die Angabe
/// -> none
#let check-range(name, value) = {
  if value == auto { return }
  let expected = "ein Tupel `(min, max)`, zum Beispiel `(-5, 5)`; bis zum Rand: `(min, auto)`"
  let prefix = "`" + name + "`"
  if type(value) != array {
    fail("mm-raster", "koordinatensystem", prefix + " erwartet " + expected + ", bekam `" + repr(value) + "` (" + repr(type(value)) + ")")
  }
  if value.len() != 2 {
    fail("mm-raster", "koordinatensystem", prefix + " erwartet genau zwei Werte, bekam " + str(value.len()) + " – " + expected)
  }
  if type(value.first()) not in (int, float) {
    fail("mm-raster", "koordinatensystem", prefix + ": der kleinste Wert muss eine Zahl sein, bekam `" + repr(value.first()) + "` – " + expected)
  }
  if type(value.last()) not in (int, float, type(auto)) {
    fail("mm-raster", "koordinatensystem", prefix + ": der größte Wert muss eine Zahl oder `auto` sein, bekam `" + repr(value.last()) + "` – " + expected)
  }
  if value.last() != auto and value.last() <= value.first() {
    fail("mm-raster", "koordinatensystem", prefix + ": der größte Wert (" + repr(value.last()) + ") muss größer sein als der kleinste (" + repr(value.first()) + ")")
  }
}

/// Formatiert eine Zahl an einer Achse mit Dezimalkomma.
///
/// - value (int, float): die Zahl
/// -> str
#let tick-text(value) = {
  let rounded = calc.round(value, digits: 4)
  let text-value = str(if calc.fract(rounded) == 0 { int(rounded) } else { rounded })
  text-value.replace(".", ",")
}

/// Zeichnet ein Koordinatensystem; die Einheit der Zeichnung ist eine
/// Einheit der Achsen.
///
/// - x-range (array, auto): Bereich der x-Achse `(min, max)`; `max` darf `auto` sein
/// - y-range (array, auto): Bereich der y-Achse
/// - available (length, none): verfügbare Höhe bei flexibler Höhe
/// - width (length, auto): Breite der Zeichenfläche
/// - height (length, auto): Höhe der Zeichenfläche
/// - unit-size (length): Länge einer Einheit
/// - grid-step (int, float): Gitterabstand in Einheiten
/// - tick-step (int, float): Abstand der Zahlen an den Achsen
/// - x-label (content, str, none): Beschriftung der x-Achse
/// - y-label (content, str, none): Beschriftung der y-Achse
/// - ticks (bool): Zahlen an den Achsen
/// - grid (bool): Gitter
/// - arrows (bool): Pfeilspitzen
/// - annotations (array, none): CeTZ-Elemente, Einheit der Achsen
/// - stroke (stroke, auto): Stil der Gitterlinien
/// - axis-stroke (stroke, auto): Stil der Achsen
/// - fill (color, none): Hintergrund
/// -> content
#let draw-axes(
  x-range,
  y-range,
  available,
  width,
  height,
  unit-size,
  grid-step,
  tick-step,
  x-label,
  y-label,
  ticks,
  grid,
  arrows,
  annotations,
  stroke,
  axis-stroke,
  fill,
) = layout(size => {
  import "@preview/cetz:0.4.2": canvas, draw
  // Platz für Zahlen, Pfeile und Beschriftungen rund um das Gitter
  let pad-x = 1.7cm
  let pad-y = 1.6cm
  // Einheiten, die in einen Platz passen
  let units(room, pad) = calc.max(1, calc.floor((room - pad) / unit-size))
  // Ohne Bereich liegt 0 möglichst in der Mitte, bei ungerader Zahl ist die
  // positive Seite um eins größer.
  let around-zero(count) = {
    let negative = calc.floor(count / 2)
    (-negative, count - negative)
  }
  let (x-min, x-max) = if x-range == auto and width == auto { (-5, 5) } else if x-range == auto {
    around-zero(units(width, pad-x))
  } else if x-range.last() != auto { x-range } else {
    if width == auto {
      check-finite-width("koordinatensystem", size.width, "`width` oder einen festen größten Wert in `x-range` angeben")
    }
    (x-range.first(), x-range.first() + units(if width != auto { width } else { size.width }, pad-x))
  }
  let room-y = if available != none { available } else { height }
  let (y-min, y-max) = if y-range == auto and room-y == auto { (-5, 5) } else if y-range == auto {
    around-zero(units(room-y, pad-y))
  } else if y-range.last() != auto { y-range } else {
    (y-range.first(), y-range.first() + units(if room-y != auto { room-y } else { 5cm }, pad-y))
  }
  let x0 = calc.min(calc.max(0, x-min), x-max)
  let y0 = calc.min(calc.max(0, y-min), y-max)
  let ext = if arrows { 0.45cm / unit-size } else { 0 }
  let tick-length = 0.08cm / unit-size
  let eps = 0.000001
  let first(low, step) = calc.ceil(low / step - eps)
  let last(high, step) = calc.floor(high / step + eps)
  let origin = x0 == 0 and y0 == 0

  canvas(
    length: unit-size,
    {
      if fill != none {
        draw.rect((x-min, y-min), (x-max, y-max), fill: fill, stroke: none)
      }
      if grid {
        let style = if stroke == auto { (paint: rgb("#AAAAAA").lighten(10%), thickness: 0.5pt) } else { stroke }
        // Unter den Achsen liegt keine Gitterlinie: Manche PDF-Betrachter lassen
        // sie sonst neben der Achse grau durchscheinen.
        let under-axis(value, crossing) = calc.abs(value - crossing) < eps
        for k in range(first(x-min, grid-step), last(x-max, grid-step) + 1) {
          if not under-axis(k * grid-step, x0) {
            draw.line((k * grid-step, y-min), (k * grid-step, y-max), stroke: style)
          }
        }
        for k in range(first(y-min, grid-step), last(y-max, grid-step) + 1) {
          if not under-axis(k * grid-step, y0) {
            draw.line((x-min, k * grid-step), (x-max, k * grid-step), stroke: style)
          }
        }
        // Rahmen ohne die Seiten, auf denen eine Achse liegt. Die übrigen
        // Seiten (links, oben, rechts, unten) hängen immer zusammen.
        let corners = ((x-min, y-min), (x-min, y-max), (x-max, y-max), (x-max, y-min))
        let on-axis = (x0 == x-min, y0 == y-max, x0 == x-max, y0 == y-min)
        if true not in on-axis {
          draw.rect((x-min, y-min), (x-max, y-max), stroke: style)
        } else {
          let start = range(4).find(side => not on-axis.at(side) and on-axis.at(side - 1))
          let count = on-axis.filter(covered => not covered).len()
          draw.line(..range(count + 1).map(step => corners.at(calc.rem(start + step, 4))), stroke: style)
        }
      }

      let axis = if axis-stroke == auto { (paint: black, thickness: 0.8pt) } else { axis-stroke }
      let axis-paint = std.stroke(axis).paint
      let tip-fill = if axis-paint == auto { black } else { axis-paint }
      let mark = if arrows { (mark: (end: "stealth", fill: tip-fill, scale: 0.7)) } else { (:) }
      if ticks {
        // Hinter den Zahlen: die Farbe des Felds. Liegt die Achse am Rand,
        // stehen ihre Zahlen außerhalb des Felds auf Weiß.
        let cover(outside) = if not grid { none } else if outside { white } else { label-fill(fill) }
        let below = y0 == y-min
        let left-of = x0 == x-min
        // Läuft die andere Achse durch die Zahl am Schnittpunkt, rückt die Zahl
        // daneben: an der x-Achse nach links (am linken Rand nach rechts, dort
        // stehen schon die Zahlen der y-Achse), an der y-Achse nach oben.
        let at(value, crossing) = calc.abs(value - crossing) < eps
        for k in range(first(x-min, tick-step), last(x-max, tick-step) + 1) {
          let value = k * tick-step
          draw.line((value, y0 - tick-length), (value, y0 + tick-length), stroke: axis)
          if not (origin and k == 0) {
            let aside = at(value, x0) and not below
            draw.content(
              (value, if aside { y0 } else { y0 - tick-length }),
              box(fill: cover(below), inset: 1pt, text(size: 0.8em, tick-text(value))),
              anchor: if not aside { "north" } else if left-of { "north-west" } else { "north-east" },
              padding: 0.05cm,
            )
          }
        }
        for k in range(first(y-min, tick-step), last(y-max, tick-step) + 1) {
          let value = k * tick-step
          draw.line((x0 - tick-length, value), (x0 + tick-length, value), stroke: axis)
          if not (origin and k == 0) {
            let aside = at(value, y0) and not left-of
            draw.content(
              (if aside { x0 } else { x0 - tick-length }, value),
              box(fill: cover(left-of), inset: 1pt, text(size: 0.8em, tick-text(value))),
              anchor: if aside { "south-east" } else { "east" },
              padding: 0.05cm,
            )
          }
        }
        if origin {
          draw.content(
            (0, 0),
            box(fill: cover(below or left-of), inset: 1pt, text(size: 0.8em)[0]),
            anchor: "north-east",
            padding: 0.05cm,
          )
        }
      }
      // Nach den Zahlen, damit deren Kästen keine Achse unterbrechen
      draw.line((x-min, y0), (x-max + ext, y0), stroke: axis, ..mark)
      draw.line((x0, y-min), (x0, y-max + ext), stroke: axis, ..mark)

      if x-label != none {
        draw.content((x-max + ext, y0), x-label, anchor: "west", padding: 0.12cm)
      }
      if y-label != none {
        draw.content((x0, y-max + ext), y-label, anchor: "south", padding: 0.12cm)
      }
      annotations
    },
  )
})
