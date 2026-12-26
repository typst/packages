// Interne Zustände und feste Werte von mm-luecken.

/// Stand aller Lückentexte des Dokuments:
/// - `count`: Zahl der bisher begonnenen Lückentexte
/// - `start`: Wert von `count` beim letzten `reset-iaword`. Die Mischung hängt
///   an der Nummer seit diesem Punkt, damit jede Fassung gleich mischt
/// - `open`: die gerade offenen Lückentexte, der innerste zuletzt. Jeder
///   Eintrag trägt `number`, `blanks` (Zahl der Lücken bisher), `uniform`,
///   `solutions` und `look` (siehe `look-of` in `blanks.typ`)
/// - `words`: alle markierten Wörter als `(block, body, number)`
#let blocks = state("mm-luecken/blocks", (count: 0, start: 0, open: (), words: ()))

/// Farben der Wortkästen; je Lückentext gemischt und reihum vergeben.
#let palette = (
  rgb("#B3D4EC"), // Hellblau
  rgb("#D5E3B5"), // Hellgrün
  rgb("#EEAA95"), // Hellrot/Orange
  rgb("#FAD3AD"), // Aprikose
  rgb("#CBADC8"), // Hellviolett
  rgb("#FFE3A8"), // Hellgelb
)

/// Breite einer Lücke über die Breite des Wortes hinaus.
#let blank-padding = 3em

/// Strich der Lücke.
#let blank-stroke = 0.5pt + luma(130)

/// Farbe des eingesetzten Lösungsworts.
#let solution-fill = red

/// Optionen des Schwesterpakets mm-aufgaben (`set-options`). Der Schlüssel muss
/// derselbe sein wie dort und darf sich nicht ändern: Schaltet
/// `set-options(solutions: …)` die Lösungen ein, folgen die Lücken. Dieses
/// Paket liest nur `solutions` und schreibt nie. Ohne mm-aufgaben im Dokument
/// gilt der Startwert, die Lücken bleiben leer.
#let options-state = state("schule/aufgaben/options@1", (solutions: none))

/// Ob in den Lücken die Lösung steht. Nur in einem `context` aufrufen.
///
/// - forced (auto, bool): Option `solutions` des Lückentextes; `auto` folgt dem
///   Dokument
/// -> bool
#let has-solutions(forced) = {
  if forced != auto { return forced }
  options-state.get().at("solutions", default: none) != none
}
