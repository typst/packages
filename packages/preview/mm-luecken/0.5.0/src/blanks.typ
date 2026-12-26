// Aussehen von Lücken und Wortkästen.
#import "internal.typ": palette, blank-stroke, solution-fill

/// Standardfarbe von `accent` je Theme.
#let default-accent = (mono: rgb("#3B7DB5"), outline: luma(40))

/// Gibt den reinen Text eines Inhalts zurück oder `none`, wenn er mehr als
/// Text enthält (Formel, Bild, …). Grundlage für `blank-style: "letters"` und
/// für die Hinweise von `iaword`.
///
/// - body (content, str): Inhalt
/// -> str, none
#let plain-text(body) = {
  if type(body) == str { return body }
  if type(body) != content { return none }
  if body.has("text") { return body.text }
  if body.func() == [ ].func() { return " " }
  // Gerade Anführungszeichen und Apostrophe sind in Inhalten eigene Elemente
  if body.func() == smartquote { return if body.at("double", default: true) { "\"" } else { "’" } }
  if body.has("children") {
    let parts = body.children.map(plain-text)
    if none in parts { return none }
    return parts.join()
  }
  if body.func() in (strong, emph) { return plain-text(body.body) }
  none
}

/// Anzahl der Zeichen ohne Leerzeichen.
#let letter-count(text-of) = text-of.clusters().filter(c => c != " ").len()

/// Aussehen der Lücken: aus Stil, Theme, Farbe und Nummerierung.
///
/// - style (str): Lückenform
/// - theme (str): Farbthema
/// - accent (color, auto): Farbe für `mono` und `outline`
/// - numbered (bool): Lücken nummerieren
/// -> dictionary
#let look-of(style, theme, accent, numbered) = {
  let base = (style: style, numbered: numbered)
  if theme == "mono" {
    let color = if accent == auto { default-accent.mono } else { accent }
    base + (stroke: 0.5pt + color, solution: color.darken(25%), solution-bold: false, number: color)
  } else if theme == "gray" {
    base + (stroke: 0.6pt + luma(60), solution: black, solution-bold: true, number: luma(60))
  } else if theme == "outline" {
    let color = if accent == auto { default-accent.outline } else { accent }
    base + (stroke: 0.5pt + color, solution: color, solution-bold: true, number: color)
  } else {
    base + (stroke: blank-stroke, solution: solution-fill, solution-bold: false, number: luma(110))
  }
}

/// Füllungen der Wortkästen (je Theme) und Rahmen. Liefert ein Dictionary mit
/// `fills` (Array, reihum vergeben, oder `none`) und `stroke`.
///
/// - theme (str): Farbthema
/// - accent (color, auto): Farbe für `mono` und `outline`
/// -> dictionary
#let chip-look(theme, accent) = {
  if theme == "mono" {
    let color = if accent == auto { default-accent.mono } else { accent }
    (fills: (color.lighten(78%),), stroke: none)
  } else if theme == "gray" {
    (fills: (luma(238), luma(224), luma(210)), stroke: 0.5pt + luma(120))
  } else if theme == "outline" {
    let color = if accent == auto { default-accent.outline } else { accent }
    (fills: (none,), stroke: 1pt + color)
  } else {
    (fills: palette, stroke: none)
  }
}
