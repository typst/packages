// mm-raster – karierte, linierte, punktierte Felder, Millimeterpapier, Koordinatensysteme, flexible Felder

#import "internal/check.typ": check-named, check-not-empty, check-positional, check-type, check-value, fail
#import "internal.typ": (
  check-positive-count, check-positive-length, check-range, draw-axes, draw-dots, draw-flex-lines, draw-lines,
  draw-millimeter, draw-squares, leading-rows, named-except-rows,
)

/// Ein Feld, das sich wie `v(1fr)` den freien Platz der Seite mit anderen
/// flexiblen Feldern teilt (`1fr`, `2fr` …). `body` bekommt die tatsächliche
/// Höhe und zeichnet das Feld. In `teilaufgabe(workspace: …)` holt das
/// Aufgabenpaket solche Felder aus der Teilaufgabe heraus, damit sie
/// mitteilen können.
///
/// ```typ
/// #flex-area(1fr, height => rect(width: 100%, height: height))
/// ```
///
/// - height (fraction): Anteil am freien Platz, zum Beispiel `1fr`
/// - body (function): Zeichenfunktion `length => content`; bekommt die tatsächliche Höhe
/// -> content
#let flex-area(height, body) = {
  check-type("mm-raster", "flex-area", "height", height, fraction)
  check-type("mm-raster", "flex-area", "body", body, function, example: "height => rect(height: height)")
  block(
    height: height,
    width: 100%,
    breakable: false,
    // Beim Ausmessen (unbegrenzte Höhe) erst einmal klein zeichnen
    layout(size => body(if size.height.pt() > 100000 { 1cm } else { size.height })),
  )
}

/// Ist `body` ein flexibles Feld (ein Block, dessen Höhe ein Anteil wie `1fr` ist)?
///
/// ```typ
/// #is-flex-area(kariert(1fr))  // true
/// #is-flex-area(kariert(4))    // false
/// ```
///
/// - body (any): der zu prüfende Wert
/// -> bool
#let is-flex-area(body) = (
  type(body) == content and body.func() == block and type(body.at("height", default: auto)) == fraction
)

/// Erstellt ein kariertes Schreibfeld.
///
/// Die Zeilenzahl steht vorn ohne Namen; ohne Angabe ist es eine Zeile. Statt
/// der Zeilenzahl kann `height` eine feste Höhe geben. Ein Anteil wie `1fr`
/// macht das Feld flexibel: Es teilt sich den freien Platz der Seite mit
/// anderen flexiblen Feldern.
///
/// ```typ
/// #kariert(10)
/// #kariert(4, grid-size: 1cm, columns: 8)
/// #kariert(height: 3cm)
/// #kariert(1fr)   // teilt sich den freien Platz der Seite
/// ```
///
/// - columns (int, auto): Breite in Kästchen. `auto`: die verfügbare Breite. Nicht zusammen mit `width`.
/// - width (length, auto): Breite als Länge. `auto`: die verfügbare Breite. Nicht zusammen mit `columns`.
/// - height (length, auto): Feste Höhe statt der Zeilenzahl; beides zugleich ist ein Fehler.
/// - grid-size (length): Kantenlänge eines Kästchens.
/// - items (array): Beschriftungen, die im Raster untereinander stehen. Ohne Zeilenzahl und ohne `height` ergibt sich die Höhe des Felds aus ihnen.
/// - item-rows (int): Kästchen je Beschriftung. Eine zu lange Beschriftung bricht um und bekommt entsprechend mehr.
/// - annotations (array, none): CeTZ-Elemente, die über dem Raster gezeichnet werden; die Einheit ist ein Kästchen. Ein Zeichenblock ohne Elemente (`none`) zeichnet nichts.
/// - overlay (content, str, none): Inhalt, der oben links über dem Raster steht. `none`: kein Inhalt.
/// - stroke (stroke, auto): Stil der Gitterlinien. `auto`: die Vorgabe von CeTZ.
/// - fill (color, gradient, tiling, none): Hintergrund des Felds.
/// - ..args (arguments): Die Zeilenzahl als einziges Positionsargument: eine ganze Zahl oder ein Anteil wie `1fr`, Vorgabe `1`.
/// -> content
#let kariert(
  columns: auto,
  width: auto,
  height: auto,
  grid-size: 0.5cm,
  items: (),
  item-rows: 2,
  annotations: (),
  overlay: none,
  stroke: (paint: rgb("#AAAAAA").lighten(10%), thickness: 0.5pt),
  fill: white,
  ..args,
) = {
  // 1. Unbekannte Namen, dann die Zeilenzahl vorn
  check-named(
    "mm-raster",
    "kariert",
    named-except-rows(args),
    allowed: (
      "columns",
      "width",
      "height",
      "grid-size",
      "items",
      "item-rows",
      "annotations",
      "overlay",
      "stroke",
      "fill",
    ),
  )
  let leading = leading-rows(
    "kariert",
    args,
    "die Breite steht in `columns:` (Kästchen) oder `width:` (Länge)",
  )
  // 2. Typen der deklarierten Parameter prüfen
  check-type("mm-raster", "kariert", "columns", columns, (int, auto))
  check-type("mm-raster", "kariert", "grid-size", grid-size, length)
  if type(width) == int {
    fail(
      "mm-raster",
      "kariert",
      "`width` erwartet eine Länge, bekam `" + repr(width) + "` (int) – die Kästchenzahl steht in `columns:`",
    )
  }
  if type(width) == float {
    // Wohl eine Kästchenzahl; `columns` nimmt aber nur ganze Zahlen.
    fail(
      "mm-raster",
      "kariert",
      "`width` erwartet eine Länge, bekam `"
        + repr(width)
        + "` (float) – Kästchenzahl mal Kästchengröße schreiben, hier `width: "
        + str(calc.round((width * grid-size).cm(), digits: 2))
        + "cm"
        + "`",
    )
  }
  check-type("mm-raster", "kariert", "width", width, (length, auto))
  if height == none {
    fail("mm-raster", "kariert", "`height: none` – weglassen, die Vorgabe ist `auto`")
  }
  check-type("mm-raster", "kariert", "height", height, (length, auto))
  check-type("mm-raster", "kariert", "items", items, array)
  check-type("mm-raster", "kariert", "item-rows", item-rows, int)
  // Ein Zeichenblock ohne Elemente wertet zu `none` aus und zeichnet nichts.
  check-type(
    "mm-raster",
    "kariert",
    "annotations",
    annotations,
    (array, none),
    example: "{ draw.line((0, 0), (4, 2)) }",
  )
  check-not-empty("mm-raster", "kariert", "overlay", overlay, "kein Inhalt")
  if overlay == [] {
    fail("mm-raster", "kariert", "`overlay: []` – für „kein Inhalt\" `none` schreiben oder weglassen")
  }
  check-type("mm-raster", "kariert", "overlay", overlay, (content, str, none))
  check-type(
    "mm-raster",
    "kariert",
    "stroke",
    stroke,
    (std.stroke, length, color, gradient, tiling, dictionary, none, auto),
  )
  check-type("mm-raster", "kariert", "fill", fill, (color, gradient, tiling, none))
  // 3. Unzulässige Kombinationen
  if columns != auto and width != auto {
    fail("mm-raster", "kariert", "`columns` und `width` zugleich – nur eines von beiden schreiben")
  }
  if leading.given and height != auto {
    fail("mm-raster", "kariert", "Zeilenzahl und `height` zugleich – nur eines von beiden schreiben")
  }
  check-positive-count("kariert", "die Zeilenzahl vorn", leading.rows)
  check-positive-count("kariert", "`columns`", columns)
  check-positive-count("kariert", "`item-rows`", item-rows)
  for (name, value) in ("grid-size": grid-size, "width": width, "height": height) {
    check-positive-length("kariert", name, value)
  }
  // Die Mitte der letzten Beschriftung liegt sonst unter dem Feld.
  let needed-rows = (items.len() - 1) * item-rows + 1
  if type(leading.rows) == int and leading.rows > 1 and items.len() > 0 and needed-rows > leading.rows {
    fail(
      "mm-raster",
      "kariert",
      str(items.len()) + " Beschriftungen passen nicht in " + str(leading.rows)
        + " Zeilen – die Zeilenzahl weglassen, mindestens " + str(items.len() * item-rows)
        + " schreiben oder `item-rows` verkleinern",
    )
  }

  let rows = leading.rows
  let breadth = if columns != auto { columns } else { width }

  if type(rows) == fraction {
    return flex-area(rows, available => draw-squares(
      calc.max(1, calc.floor(available / grid-size)),
      breadth,
      auto,
      grid-size,
      items,
      item-rows,
      annotations,
      overlay,
      stroke,
      fill,
    ))
  }

  draw-squares(rows, breadth, height, grid-size, items, item-rows, annotations, overlay, stroke, fill)
}

/// Erstellt ein liniertes Schreibfeld.
///
/// Die Zeilenzahl steht vorn ohne Namen; ohne Angabe ist es eine Zeile. Ein
/// Anteil wie `1fr` macht das Feld flexibel (siehe `kariert`); die Linien
/// verteilen sich dann gleichmäßig über die ganze Höhe.
///
/// ```typ
/// #liniert(5)
/// #liniert(3, line-height: 1.5cm, width: 8cm)
/// #liniert(2fr)   // teilt sich den freien Platz der Seite
/// #liniert(4, margin: true, numbered: true)
/// #liniert(3, style: "schreiblinien", line-height: 1.2cm)
/// ```
///
/// - width (length, auto): Breite des Felds. `auto`: die verfügbare Breite.
/// - line-height (length): Höhe einer Zeile.
/// - items (array): Beschriftungen auf den Linien. Mit Beschriftungen ergibt sich die Zeilenzahl aus ihnen, eine ganze Zahl vorn zählt dann nicht; ein Anteil wie `1fr` ist mit ihnen nicht erlaubt.
/// - item-rows (int): Zeilen je Beschriftung. Eine zu lange Beschriftung bricht um und bekommt entsprechend mehr.
/// - stroke (stroke, auto): Stil der Linien (bei `"schreiblinien"` der Grundlinien). `auto`: die Vorgabe von CeTZ und Typst.
/// - style (str): `"plain"` (einfache Linien) oder `"schreiblinien"` (Lineatur mit Grundlinie, gestrichelter Mittellinie und heller Oberlinie).
/// - margin (bool, length): Senkrechte Randlinie links. `true`: 2 cm vom Rand, eine Länge setzt den Abstand, `false`: kein Rand.
/// - numbered (bool): Zeilennummern am linken Rand (von oben gezählt).
/// - ..args (arguments): Die Zeilenzahl als einziges Positionsargument: eine ganze Zahl oder ein Anteil wie `1fr`, Vorgabe `1`.
/// -> content
#let liniert(
  width: auto,
  line-height: 1cm,
  items: (),
  item-rows: 1,
  stroke: (paint: black.lighten(50%), thickness: 0.5pt),
  style: "plain",
  margin: false,
  numbered: false,
  ..args,
) = {
  // 1. Unbekannte Namen, dann die Zeilenzahl vorn
  check-named(
    "mm-raster",
    "liniert",
    named-except-rows(args),
    allowed: ("width", "line-height", "items", "item-rows", "stroke", "style", "margin", "numbered"),
  )
  let leading = leading-rows("liniert", args, "die Breite steht in `width:` (Länge)")
  // 2. Typen der deklarierten Parameter prüfen
  check-type("mm-raster", "liniert", "line-height", line-height, length)
  check-type(
    "mm-raster",
    "liniert",
    "width",
    width,
    (length, auto),
    example: if type(width) in (int, float) { str(calc.round((width * line-height).cm(), digits: 2)) + "cm" } else { "8cm" },
  )
  check-type("mm-raster", "liniert", "items", items, array)
  check-type("mm-raster", "liniert", "item-rows", item-rows, int)
  check-type(
    "mm-raster",
    "liniert",
    "stroke",
    stroke,
    (std.stroke, length, color, gradient, tiling, dictionary, none, auto),
  )

  check-value("mm-raster", "liniert", "style", style, ("plain", "schreiblinien"))
  check-type("mm-raster", "liniert", "margin", margin, (bool, length), example: "2cm")
  check-type("mm-raster", "liniert", "numbered", numbered, bool)
  if type(margin) == length and margin <= 0pt {
    fail("mm-raster", "liniert", "`margin` muss größer als 0 sein, bekam `" + repr(margin) + "` – `false` schreiben für „kein Rand\"")
  }
  if numbered and type(margin) == length and margin < 0.7cm {
    fail("mm-raster", "liniert", "`margin: " + repr(margin) + "` ist zu schmal für Zeilennummern – mindestens `0.7cm` wählen")
  }
  check-positive-count("liniert", "die Zeilenzahl vorn", leading.rows)
  check-positive-count("liniert", "`item-rows`", item-rows)
  check-positive-length("liniert", "line-height", line-height)
  check-positive-length("liniert", "width", width)
  if type(leading.rows) == fraction and items.len() > 0 {
    fail(
      "mm-raster",
      "liniert",
      "`items` und ein Anteil wie `1fr` zugleich – mit Beschriftungen ergibt sich die Höhe aus ihnen, den Anteil weglassen",
    )
  }
  let margin = if margin == true { 2cm } else if margin == false { none } else { margin }
  if margin != none and width != auto and margin.em == 0 and width.em == 0 and margin >= width {
    fail(
      "mm-raster",
      "liniert",
      "der Rand (`" + repr(margin) + "`) ist so breit wie das Feld (`width: " + repr(width) + "`) – `margin` kleiner oder `width` größer wählen",
    )
  }

  let rows = leading.rows

  if type(rows) == fraction {
    return flex-area(rows, available => draw-flex-lines(
      available,
      width,
      line-height,
      stroke,
      style: style,
      margin: margin,
      numbered: numbered,
    ))
  }

  draw-lines(rows, width, line-height, items, item-rows, stroke, style: style, margin: margin, numbered: numbered)
}

/// Erstellt ein punktiertes Schreibfeld: Punkte im Abstand `grid-size`
/// statt Linien, passend zum Schreiben und Skizzieren ohne Kästchen.
///
/// Die Zeilenzahl steht vorn ohne Namen; ohne Angabe ist es eine Zeile. Statt
/// der Zeilenzahl kann `height` eine feste Höhe geben. Ein Anteil wie `1fr`
/// macht das Feld flexibel (siehe `kariert`).
///
/// ```typ
/// #punktiert(6)
/// #punktiert(4, grid-size: 1cm, columns: 8)
/// #punktiert(1fr)   // teilt sich den freien Platz der Seite
/// ```
///
/// - columns (int, auto): Breite in Punktabständen. `auto`: die verfügbare Breite. Nicht zusammen mit `width`.
/// - width (length, auto): Breite als Länge. `auto`: die verfügbare Breite. Nicht zusammen mit `columns`.
/// - height (length, auto): Feste Höhe statt der Zeilenzahl; beides zugleich ist ein Fehler.
/// - grid-size (length): Abstand zwischen zwei Punkten.
/// - dot-size (length): Durchmesser eines Punkts.
/// - items (array): Beschriftungen, die im Raster untereinander stehen.
/// - item-rows (int): Zeilen je Beschriftung. Eine zu lange Beschriftung bricht um und bekommt entsprechend mehr.
/// - annotations (array, none): CeTZ-Elemente, die über dem Raster gezeichnet werden; die Einheit ist ein Punktabstand.
/// - overlay (content, str, none): Inhalt, der oben links über dem Raster steht.
/// - stroke (color, stroke): Farbe der Punkte.
/// - fill (color, gradient, tiling, none): Hintergrund des Felds.
/// - ..args (arguments): Die Zeilenzahl als einziges Positionsargument: eine ganze Zahl oder ein Anteil wie `1fr`, Vorgabe `1`.
/// -> content
#let punktiert(
  columns: auto,
  width: auto,
  height: auto,
  grid-size: 0.5cm,
  dot-size: 1.2pt,
  items: (),
  item-rows: 2,
  annotations: (),
  overlay: none,
  stroke: black.lighten(35%),
  fill: white,
  ..args,
) = {
  check-named(
    "mm-raster",
    "punktiert",
    named-except-rows(args),
    allowed: (
      "columns",
      "width",
      "height",
      "grid-size",
      "dot-size",
      "items",
      "item-rows",
      "annotations",
      "overlay",
      "stroke",
      "fill",
    ),
  )
  let leading = leading-rows(
    "punktiert",
    args,
    "die Breite steht in `columns:` (Punktabstände) oder `width:` (Länge)",
  )
  check-type("mm-raster", "punktiert", "columns", columns, (int, auto))
  check-type("mm-raster", "punktiert", "grid-size", grid-size, length)
  check-type("mm-raster", "punktiert", "dot-size", dot-size, length)
  check-type("mm-raster", "punktiert", "width", width, (length, auto), example: "8cm")
  if height == none {
    fail("mm-raster", "punktiert", "`height: none` – weglassen, die Vorgabe ist `auto`")
  }
  check-type("mm-raster", "punktiert", "height", height, (length, auto))
  check-type("mm-raster", "punktiert", "items", items, array)
  check-type("mm-raster", "punktiert", "item-rows", item-rows, int)
  check-type(
    "mm-raster",
    "punktiert",
    "annotations",
    annotations,
    (array, none),
    example: "{ draw.line((0, 0), (4, 2)) }",
  )
  check-not-empty("mm-raster", "punktiert", "overlay", overlay, "kein Inhalt")
  if overlay == [] {
    fail("mm-raster", "punktiert", "`overlay: []` – für „kein Inhalt\" `none` schreiben oder weglassen")
  }
  check-type("mm-raster", "punktiert", "overlay", overlay, (content, str, none))
  check-type("mm-raster", "punktiert", "stroke", stroke, (color, std.stroke))
  check-type("mm-raster", "punktiert", "fill", fill, (color, gradient, tiling, none))
  if columns != auto and width != auto {
    fail("mm-raster", "punktiert", "`columns` und `width` zugleich – nur eines von beiden schreiben")
  }
  if leading.given and height != auto {
    fail("mm-raster", "punktiert", "Zeilenzahl und `height` zugleich – nur eines von beiden schreiben")
  }
  check-positive-count("punktiert", "die Zeilenzahl vorn", leading.rows)
  check-positive-count("punktiert", "`columns`", columns)
  check-positive-count("punktiert", "`item-rows`", item-rows)
  for (name, value) in ("grid-size": grid-size, "dot-size": dot-size, "width": width, "height": height) {
    check-positive-length("punktiert", name, value)
  }
  // Die Mitte der letzten Beschriftung liegt sonst unter dem Feld.
  let needed-rows = (items.len() - 1) * item-rows + 1
  if type(leading.rows) == int and leading.rows > 1 and items.len() > 0 and needed-rows > leading.rows {
    fail(
      "mm-raster",
      "punktiert",
      str(items.len()) + " Beschriftungen passen nicht in " + str(leading.rows)
        + " Zeilen – die Zeilenzahl weglassen, mindestens " + str(items.len() * item-rows)
        + " schreiben oder `item-rows` verkleinern",
    )
  }

  let rows = leading.rows
  let breadth = if columns != auto { columns } else { width }
  let paint = if type(stroke) == std.stroke { stroke.paint } else { stroke }
  let paint = if paint == auto { black.lighten(35%) } else { paint }

  if type(rows) == fraction {
    return flex-area(rows, available => draw-dots(
      calc.max(1, calc.floor(available / grid-size)),
      breadth,
      auto,
      grid-size,
      dot-size,
      items,
      item-rows,
      annotations,
      overlay,
      paint,
      fill,
    ))
  }

  draw-dots(rows, breadth, height, grid-size, dot-size, items, item-rows, annotations, overlay, paint, fill)
}

/// Erstellt Millimeterpapier: feine Linien im Millimeterabstand, kräftigere
/// bei 5 mm und 1 cm.
///
/// Die Höhe steht vorn ohne Namen in Zentimetern; ohne Angabe sind es 5 cm.
/// Statt dessen kann `height` eine Länge geben. Ein Anteil wie `1fr` macht das
/// Papier flexibel (siehe `kariert`).
///
/// ```typ
/// #millimeter(8)
/// #millimeter(height: 6.5cm, width: 10cm)
/// #millimeter(1fr)   // teilt sich den freien Platz der Seite
/// ```
///
/// - width (length, auto): Breite des Papiers. `auto`: die verfügbare Breite.
/// - height (length, auto): Feste Höhe statt der Zentimeterzahl; beides zugleich ist ein Fehler.
/// - annotations (array, none): CeTZ-Elemente, die über dem Papier gezeichnet werden; die Einheit ist ein Zentimeter.
/// - overlay (content, str, none): Inhalt, der oben links über dem Papier steht.
/// - stroke (color): Farbe der Linien; die feinen Linien sind heller.
/// - fill (color, gradient, tiling, none): Hintergrund des Papiers.
/// - ..args (arguments): Die Höhe in Zentimetern als einziges Positionsargument: eine ganze Zahl oder ein Anteil wie `1fr`, Vorgabe `5`.
/// -> content
#let millimeter(
  width: auto,
  height: auto,
  annotations: (),
  overlay: none,
  stroke: rgb("#E0875F"),
  fill: white,
  ..args,
) = {
  check-named(
    "mm-raster",
    "millimeter",
    named-except-rows(args),
    allowed: ("width", "height", "annotations", "overlay", "stroke", "fill"),
  )
  let leading = leading-rows("millimeter", args, "die Breite steht in `width:` (Länge)")
  check-type("mm-raster", "millimeter", "width", width, (length, auto), example: "10cm")
  if height == none {
    fail("mm-raster", "millimeter", "`height: none` – weglassen, die Vorgabe ist `auto`")
  }
  check-type("mm-raster", "millimeter", "height", height, (length, auto))
  check-type(
    "mm-raster",
    "millimeter",
    "annotations",
    annotations,
    (array, none),
    example: "{ draw.line((0, 0), (4, 2)) }",
  )
  check-not-empty("mm-raster", "millimeter", "overlay", overlay, "kein Inhalt")
  if overlay == [] {
    fail("mm-raster", "millimeter", "`overlay: []` – für „kein Inhalt\" `none` schreiben oder weglassen")
  }
  check-type("mm-raster", "millimeter", "overlay", overlay, (content, str, none))
  check-type("mm-raster", "millimeter", "stroke", stroke, color, example: "rgb(\"#E0875F\")")
  check-type("mm-raster", "millimeter", "fill", fill, (color, gradient, tiling, none))
  if leading.given and height != auto {
    fail("mm-raster", "millimeter", "Zentimeterzahl und `height` zugleich – nur eines von beiden schreiben")
  }
  check-positive-length("millimeter", "width", width)
  check-positive-length("millimeter", "height", height)
  if type(leading.rows) == int and leading.rows < 1 {
    fail("mm-raster", "millimeter", "die Höhe vorn erwartet mindestens 1 (cm), bekam `" + repr(leading.rows) + "`")
  }

  let rows = if leading.given { leading.rows } else if height != auto { height } else { 5 }

  if type(rows) == fraction {
    return flex-area(rows, available => draw-millimeter(width, available, stroke, annotations, overlay, fill))
  }
  draw-millimeter(width, if type(rows) == int { rows * 1cm } else { rows }, stroke, annotations, overlay, fill)
}

/// Erstellt ein Koordinatensystem wie auf einem Arbeitsblatt: Gitter, Achsen
/// mit Pfeilen, Zahlen und Achsenbeschriftungen.
///
/// Die Achsen kreuzen sich im Nullpunkt; liegt er nicht im Bereich, am Rand.
/// Mit `width` oder `height` bestimmt der Platz den Bereich: Fehlt der Bereich,
/// liegt 0 möglichst in der Mitte; mit `auto` als zweitem Wert, zum Beispiel
/// `x-range: (0, auto)`, reicht er vom kleinsten Wert so weit, wie Platz ist.
/// Mit `annotations` zeichnest du in Einheiten der Achsen, zum Beispiel
/// einen Funktionsgraphen.
///
/// ```typ
/// #koordinatensystem()
/// #koordinatensystem(x-range: (-2, 8), y-range: (0, 6), unit-size: 0.8cm)
/// #koordinatensystem(x-range: (0, auto), y-range: (0, auto), height: 1fr)
/// ```
///
/// - x-range (array, auto): Bereich der x-Achse als `(min, max)`; `max` darf `auto` sein. `auto`: `(-5, 5)`, mit `width` so viele Einheiten um 0, wie passen.
/// - y-range (array, auto): Bereich der y-Achse als `(min, max)`; `max` darf `auto` sein. `auto`: `(-5, 5)`, mit `height` so viele Einheiten um 0, wie passen.
/// - unit-size (length): Länge einer Einheit, also eines Gitterkästchens.
/// - width (length, auto): Breite des Felds; bestimmt den Bereich der x-Achse. `auto`: der Bereich steht in `x-range`.
/// - height (length, fraction, auto): Höhe des Felds; bestimmt den Bereich der y-Achse. Ein Anteil wie `1fr` macht das Feld flexibel. `auto`: der Bereich steht in `y-range`.
/// - x-label (content, str, none): Beschriftung am Ende der x-Achse.
/// - y-label (content, str, none): Beschriftung am Ende der y-Achse.
/// - ticks (bool): Zahlen und Teilstriche an den Achsen.
/// - tick-step (int, float): Abstand der Zahlen in Einheiten.
/// - grid (bool): Gitter hinter den Achsen.
/// - grid-step (int, float): Abstand der Gitterlinien in Einheiten.
/// - arrows (bool): Pfeilspitzen an den Achsen.
/// - annotations (array, none): CeTZ-Elemente, die über dem Koordinatensystem gezeichnet werden; die Einheit ist eine Einheit der Achsen.
/// - stroke (stroke, auto): Stil der Gitterlinien. `auto`: helles Grau.
/// - axis-stroke (stroke, auto): Stil der Achsen. `auto`: schwarz, 0,8 pt.
/// - fill (color, gradient, tiling, none): Hintergrund des Gitters.
/// -> content
#let koordinatensystem(
  x-range: auto,
  y-range: auto,
  unit-size: 1cm,
  width: auto,
  height: auto,
  x-label: $x$,
  y-label: $y$,
  ticks: true,
  tick-step: 1,
  grid: true,
  grid-step: 1,
  arrows: true,
  annotations: (),
  stroke: auto,
  axis-stroke: auto,
  fill: none,
  ..args,
) = {
  let function = "koordinatensystem"
  check-positional("mm-raster", function, args, hint: "alle Angaben benannt schreiben, zum Beispiel `x-range: (-5, 5)`")
  check-named(
    "mm-raster",
    function,
    args.named(),
    allowed: (
      "x-range",
      "y-range",
      "unit-size",
      "width",
      "height",
      "x-label",
      "y-label",
      "ticks",
      "tick-step",
      "grid",
      "grid-step",
      "arrows",
      "annotations",
      "stroke",
      "axis-stroke",
      "fill",
    ),
  )
  check-range("x-range", x-range)
  check-range("y-range", y-range)
  check-type("mm-raster", function, "unit-size", unit-size, length)
  check-type("mm-raster", function, "width", width, (length, auto), example: "12cm")
  if height == none {
    fail("mm-raster", function, "`height: none` – weglassen, die Vorgabe ist `auto`")
  }
  check-type("mm-raster", function, "height", height, (length, fraction, auto))
  check-type("mm-raster", function, "x-label", x-label, (content, str, none))
  check-type("mm-raster", function, "y-label", y-label, (content, str, none))
  check-type("mm-raster", function, "ticks", ticks, bool)
  check-type("mm-raster", function, "tick-step", tick-step, (int, float))
  check-type("mm-raster", function, "grid", grid, bool)
  check-type("mm-raster", function, "grid-step", grid-step, (int, float))
  check-type("mm-raster", function, "arrows", arrows, bool)
  check-type("mm-raster", function, "annotations", annotations, (array, none), example: "{ draw.line((0, 0), (4, 2)) }")
  check-type("mm-raster", function, "stroke", stroke, (std.stroke, length, color, gradient, tiling, dictionary, auto))
  check-type(
    "mm-raster",
    function,
    "axis-stroke",
    axis-stroke,
    (std.stroke, length, color, gradient, tiling, dictionary, auto),
  )
  check-type("mm-raster", function, "fill", fill, (color, gradient, tiling, none))
  check-positive-length(function, "unit-size", unit-size)
  check-positive-length(function, "width", width)
  if type(height) == length { check-positive-length(function, "height", height) }
  if tick-step <= 0 or grid-step <= 0 {
    fail("mm-raster", function, "`tick-step` und `grid-step` müssen größer als 0 sein")
  }
  if width != auto and type(x-range) == array and x-range.last() != auto {
    fail("mm-raster", function, "`width` und ein fester größter Wert in `x-range` zugleich – `x-range: (" + repr(x-range.first()) + ", auto)` schreiben oder `width` weglassen")
  }
  if height != auto and type(y-range) == array and y-range.last() != auto {
    fail("mm-raster", function, "`height` und ein fester größter Wert in `y-range` zugleich – `y-range: (" + repr(y-range.first()) + ", auto)` schreiben oder `height` weglassen")
  }

  let annotations = if annotations == none { () } else { annotations }
  if type(height) == fraction {
    return flex-area(height, available => draw-axes(
      x-range, y-range, available, width, auto, unit-size, grid-step, tick-step,
      x-label, y-label, ticks, grid, arrows, annotations, stroke, axis-stroke, fill,
    ))
  }
  draw-axes(
    x-range, y-range, none, width, height, unit-size, grid-step, tick-step,
    x-label, y-label, ticks, grid, arrows, annotations, stroke, axis-stroke, fill,
  )
}
