// mm-spickzettel – Schwarz-Weiß-Modus (`summify(monochrome: true)`).
//
// Zwei Teile: `gray-theme` macht aus den Farben eines Themas Grautöne, und
// `monochrome-rules` färbt um, was im Inhalt farbig ist (Wörter, Formeln,
// Zeichnungen, Flächen). Ein Bogen braucht dafür keine Änderung.

/// Ist das eine bunte Farbe? Grautöne aus `luma` gelten als fertig; so läuft
/// keine Regel zweimal.
#let is-colored(value) = type(value) == color and value.space() != luma

/// Grauton zu einer Farbe. Kräftige Farben bekommen feste, gut trennbare Töne:
/// Rot fast schwarz, Violett dunkel, Blau mittel, Grün heller. Helle Flächen
/// bleiben hell.
///
/// - value (any): eine Farbe; alles andere kommt unverändert zurück
/// - area (bool): Fläche statt Schrift oder Linie: deutlich hellere Töne
/// -> any
#let to-gray(value, area: false) = {
  if not is-colored(value) { return value }
  let (lightness, chroma, hue, alpha) = oklch(value).components()
  let levels = if area { (62%, 84%, 91%, 76%, 55%) } else { (10%, 45%, 56%, 38%, 25%) }
  let level = if chroma < 0.03 or lightness > 80% {
    // blasse Töne und Flächen behalten ihre Helligkeit
    value.luma().components().first()
  } else if hue < 60deg or hue > 340deg { levels.at(0) } // Rot
    else if hue < 110deg { levels.at(1) } // Orange, Gelb
    else if hue < 180deg { levels.at(2) } // Grün
    else if hue < 280deg { levels.at(3) } // Blau
    else { levels.at(4) } // Violett
  luma(level).transparentize(100% - alpha)
}

/// Linie mit grauer Farbe; ohne bunte Farbe kommt sie unverändert zurück.
#let gray-stroke(value) = {
  if value == none or value == auto { return value }
  if type(value) == array { return value.map(gray-stroke) }
  // Linien einer Tabelle als Funktion von Spalte und Zeile
  if type(value) == function { return (x, y) => gray-stroke(value(x, y)) }
  if type(value) == dictionary {
    return value.pairs().map(((side, line)) => (side, gray-stroke(line))).to-dict()
  }
  let line = stroke(value)
  if not is-colored(line.paint) { return value }
  stroke(paint: to-gray(line.paint), thickness: line.thickness, cap: line.cap, join: line.join,
    dash: line.dash, miter-limit: line.miter-limit)
}

/// Grauton für Titel, Rahmen und Akzente: höchstens so hell, dass weiße Schrift
/// darauf lesbar bleibt.
#let dark-gray(value) = {
  if type(value) != color { return value }
  luma(calc.min(value.luma().components().first(), 34%))
}

/// Ein Thema in Grautönen. Der Schlüssel `monochrome` merkt sich das, damit auch
/// ein späteres `set-theme` grau bleibt.
#let gray-theme(theme) = {
  let result = theme
  let colors = theme.colors
  let light(value, floor) = if type(value) == color { luma(calc.max(value.luma().components().first(), floor)) } else { value }
  result.colors += (
    primary: dark-gray(colors.primary),
    on-primary: white,
    surface: light(colors.surface, 84%),
    on-surface: black,
    border: if type(colors.border) == color { luma(calc.min(colors.border.luma().components().first(), 45%)) } else { colors.border },
    palette: (),
    grid: light(colors.grid, 87%),
    shadow: light(colors.shadow, 65%),
  )
  result.insert("monochrome", true)
  result
}

/// Übernimmt den Schwarz-Weiß-Modus des alten Themas für das neue.
#let keep-gray(old, new) = if old.at("monochrome", default: false) { gray-theme(new) } else { new }

/// Akzent oder Füllung in einem Thema: im Schwarz-Weiß-Modus grau.
#let shade(theme, value) = if theme.at("monochrome", default: false) { dark-gray(value) } else { value }

/// Füllung einer Überschrift: im Schwarz-Weiß-Modus der Grauton zur Farbe.
#let to-gray-if(theme, value) = if theme.at("monochrome", default: false) { to-gray(value, area: true) } else { value }

// Einzeln gefärbte Zellen einer Tabelle, auch in Kopf- und Fußzeile. Eine Regel
// für `table.cell` genügt nicht: Die Tabelle malt die Füllung selbst.
#let gray-cell(child) = {
  let kind = child.func()
  if kind in (table.header, table.footer, grid.header, grid.footer) {
    let fields = child.fields()
    let inner = fields.remove("children")
    let _ = fields.remove("label", default: none)
    return kind(..fields, ..inner.map(gray-cell))
  }
  if kind not in (table.cell, grid.cell) { return child }
  let fill = child.at("fill", default: auto)
  let line = child.at("stroke", default: (:))
  if not is-colored(fill) and gray-stroke(line) == line { return child }
  let fields = child.fields()
  let inner = fields.remove("body")
  let _ = fields.remove("label", default: none)
  if "fill" in fields { fields.fill = to-gray(fill, area: true) }
  if "stroke" in fields { fields.stroke = gray-stroke(line) }
  kind(..fields, inner)
}

// Setzt ein Element mit grauen Farben neu, wenn es bunt ist
#let repaint(element, it, body: "body") = {
  let fill = it.at("fill", default: none)
  let line = it.at("stroke", default: none)
  let gray-line = gray-stroke(line)
  // Gilt `test` für mindestens eine Zelle einer Tabelle?
  let any-cell(test) = {
    let columns = it.at("columns", default: 1)
    let count = if type(columns) == array { calc.max(columns.len(), 1) } else if type(columns) == int { columns } else { 1 }
    let rows = calc.ceil(it.children.len() / count) + 1
    range(count).any(x => range(rows).any(y => test(x, y)))
  }
  if type(line) == function and not any-cell((x, y) => gray-stroke(line(x, y)) != line(x, y)) { gray-line = line }
  // Tabellen: Farbe je Spalte oder als Funktion von Spalte und Zeile
  let varied = false
  if type(fill) == array {
    varied = fill.any(is-colored)
  } else if type(fill) == function {
    varied = any-cell((x, y) => is-colored(fill(x, y)))
  }
  let cells = if element in (table, grid) { it.children.map(gray-cell) }
  if not is-colored(fill) and not varied and gray-line == line and (cells == none or cells == it.children) { return it }
  let fields = it.fields()
  let inner = fields.remove(body, default: none)
  if cells != none { inner = cells }
  let _ = fields.remove("label", default: none)
  // Pfeilspitzen: Füllung und Linie in derselben Farbe bleiben gleich dunkel
  let same = element == curve and line not in (none, auto) and stroke(line).paint == fill
  let shaded(value) = to-gray(value, area: not same)
  if type(fill) == function {
    fields.fill = (x, y) => shaded(fill(x, y))
  } else if type(fill) == array {
    fields.fill = fill.map(shaded)
  } else if "fill" in fields { fields.fill = shaded(fill) }
  if "stroke" in fields { fields.stroke = gray-line }
  if type(inner) == array { element(..fields, ..inner) } else if inner == none { element(..fields) } else { element(..fields, inner) }
}

// Buchstaben, Ziffern und Rechenzeichen einer Formel. Klammern, Betragsstriche,
// Wurzeln und Summenzeichen fehlen mit Absicht: Sie verlören sonst ihre Größe.
#let math-glyphs = regex("[\\p{L}\\p{N}+−=·⋅<>≤≥≠≈∈∩∪⊥∥]")

/// Färbt bunten Inhalt in Grautöne um. Bilder bleiben, wie sie sind.
///
/// - body (content): der Inhalt
/// -> content
#let monochrome-rules(body) = {
  let recolor(it) = context {
    if is-colored(text.fill) { set text(fill: to-gray(text.fill)); it } else { it }
  }
  show text: recolor
  show math.equation: it => {
    // nur Formeln, in denen etwas eigens gestaltet ist
    if repr(it.body).contains("styled(") { show math-glyphs: recolor; recolor(it) } else { recolor(it) }
  }
  show curve: repaint.with(curve, body: "components")
  show line: repaint.with(line)
  show rect: repaint.with(rect)
  show square: repaint.with(square)
  show circle: repaint.with(circle)
  show ellipse: repaint.with(ellipse)
  show polygon: repaint.with(polygon, body: "vertices")
  show box: repaint.with(box)
  show block: repaint.with(block)
  show table: repaint.with(table, body: "children")
  show grid: repaint.with(grid, body: "children")
  show highlight: set highlight(fill: luma(86%))
  body
}
