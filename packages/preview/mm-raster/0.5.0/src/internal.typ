// Interne Helfer von mm-raster. Keine zugesicherte Schnittstelle: Namen und
// Signaturen dürfen sich in jeder Version ändern.

// CeTZ wird nur in den Funktionsrümpfen importiert: So landet kein Name aus
// CeTZ in `mm-raster.internal`.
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

/// Ergänzt die Namen des Sinks um die neuen Namen, die der Aufruf sichtbar
/// gesetzt hat (Wert weicht von der Vorgabe ab). So meldet `check-named`
/// „alt und neu zugleich", obwohl der neue Name ein deklarierter Parameter
/// ist und nicht im Sink landet.
///
/// - named (dictionary): die benannten Argumente des Sinks
/// - renamed (dictionary): alter Name → neuer Name
/// - values (dictionary): neuer Name → übergebener Wert
/// - defaults (dictionary): neuer Name → Vorgabe
/// -> dictionary
#let with-changed-names(named, renamed, values, defaults) = {
  for (old, new) in renamed {
    if old in named and new in values and values.at(new) != defaults.at(new) {
      named.insert(new, values.at(new))
    }
  }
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
  let total-height = if items.len() != 0 and rows == 1 {
    (items.len() * item-rows) * grid-size
  } else if height != auto {
    height
  } else {
    rows * grid-size
  }
  let right = if breadth != auto { breadth } else { calc.round(size.width / grid-size) }
  canvas(
    length: grid-size,
    {
      draw.set-style(stroke: stroke)

      draw.rect((0, 0), (right, total-height), ..if fill != none { (fill: fill) })
      draw.grid((0, 0), (right, total-height))

      for (index, item) in items.enumerate() {
        draw.content(
          (0.75, total-height - (index * item-rows + 1) * grid-size),
          [#box(fill: white, inset: 4pt)[#item]],
          anchor: "west",
        )
      }
      if overlay != none {
        let overlay-width = if type(breadth) == length {
          breadth
        } else if breadth != auto {
          breadth * grid-size
        } else {
          right * grid-size - 2 * grid-size
        }
        draw.content(
          (grid-size, total-height),
          [#box(inset: (y: 2 / 3 * grid-size), width: overlay-width, overlay)],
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
  // Mit Beschriftungen ergibt sich die Zeilenzahl aus ihnen.
  let rows = if items.len() != 0 { items.len() * item-rows } else { rows }
  // Breite des linken Streifens für Rand und Nummern
  let band = if margin != none { margin } else if numbered { 0.8cm } else { 0pt }
  let item-x = band / line-height + 0.1

  move(dy: line-height * 0.5)[
    #layout(size => {
      let right = if width != auto { width } else { size.width }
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
          for (index, item) in items.enumerate() {
            draw.content(
              (item-x, (rows - 1) - index * item-rows),
              [#item],
              anchor: "south-west",
            )
          }
        },
      )
    })
  ]

  // Abstand unter den Zeilen
  v(1em * (line-height / 1cm))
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
/// - breadth (int, length, auto): Breite in Kästchen, als Länge oder die verfügbare Breite
/// - grid-size (length): Kantenlänge eines Kästchens
/// - items (array): Beschriftungen
/// - item-rows (int): Kästchen je Beschriftung
/// - overlay (content, str, none): Inhalt über dem Raster
/// -> array
#let draw-extras(right, total-height, breadth, grid-size, items, item-rows, overlay) = {
  import "@preview/cetz:0.4.2": draw
  let elements = ()
  for (index, item) in items.enumerate() {
    elements += draw.content(
      (0.75, total-height - (index * item-rows + 1) * grid-size),
      [#box(fill: white, inset: 4pt)[#item]],
      anchor: "west",
    )
  }
  if overlay != none {
    let overlay-width = if type(breadth) == length {
      breadth
    } else if breadth != auto {
      breadth * grid-size
    } else {
      right * grid-size - 2 * grid-size
    }
    elements += draw.content(
      (grid-size, total-height),
      [#box(inset: (y: 2 / 3 * grid-size), width: overlay-width, overlay)],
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
  let total-height = if items.len() != 0 and rows == 1 {
    (items.len() * item-rows) * grid-size
  } else if height != auto {
    height
  } else {
    rows * grid-size
  }
  let right = if breadth != auto { breadth } else { calc.round(size.width / grid-size) }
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
      draw-extras(right, total-height, breadth, grid-size, items, item-rows, overlay)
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
  let (x-min, x-top) = if x-range == auto { (-5, if width == auto { 5 } else { auto }) } else { x-range }
  let (y-min, y-top) = if y-range == auto {
    (-5, if height == auto and available == none { 5 } else { auto })
  } else {
    y-range
  }
  let x-max = if x-top != auto { x-top } else {
    let room = if width != auto { width } else { size.width }
    x-min + calc.max(1, calc.floor((room - pad-x) / unit-size))
  }
  let y-max = if y-top != auto { y-top } else {
    let room = if available != none { available } else if height != auto { height } else { 5cm }
    y-min + calc.max(1, calc.floor((room - pad-y) / unit-size))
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
        for k in range(first(x-min, grid-step), last(x-max, grid-step) + 1) {
          draw.line((k * grid-step, y-min), (k * grid-step, y-max), stroke: style)
        }
        for k in range(first(y-min, grid-step), last(y-max, grid-step) + 1) {
          draw.line((x-min, k * grid-step), (x-max, k * grid-step), stroke: style)
        }
        draw.rect((x-min, y-min), (x-max, y-max), stroke: style)
      }

      let axis = if axis-stroke == auto { (paint: black, thickness: 0.8pt) } else { axis-stroke }
      let mark = if arrows { (mark: (end: "stealth", fill: black, scale: 0.7)) } else { (:) }
      draw.line((x-min, y0), (x-max + ext, y0), stroke: axis, ..mark)
      draw.line((x0, y-min), (x0, y-max + ext), stroke: axis, ..mark)

      if ticks {
        let cover = if grid { white } else { none }
        for k in range(first(x-min, tick-step), last(x-max, tick-step) + 1) {
          let value = k * tick-step
          draw.line((value, y0 - tick-length), (value, y0 + tick-length), stroke: axis)
          if not (origin and k == 0) {
            draw.content(
              (value, y0 - tick-length),
              box(fill: cover, inset: 1pt, text(size: 0.8em, tick-text(value))),
              anchor: "north",
              padding: 0.05cm,
            )
          }
        }
        for k in range(first(y-min, tick-step), last(y-max, tick-step) + 1) {
          let value = k * tick-step
          draw.line((x0 - tick-length, value), (x0 + tick-length, value), stroke: axis)
          if not (origin and k == 0) {
            draw.content(
              (x0 - tick-length, value),
              box(fill: cover, inset: 1pt, text(size: 0.8em, tick-text(value))),
              anchor: "east",
              padding: 0.05cm,
            )
          }
        }
        if origin {
          draw.content(
            (0, 0),
            box(fill: cover, inset: 1pt, text(size: 0.8em)[0]),
            anchor: "north-east",
            padding: 0.05cm,
          )
        }
      }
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
