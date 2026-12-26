// mm-spickzettel – vordefinierte Themen.

// Schriftenfolgen: die erste vorhandene Schrift gewinnt; die jeweils letzte
// bringt Typst selbst mit.
#let sans = ("Source Sans 3", "Fira Sans", "PT Sans", "New Computer Modern Sans")
#let sans-math = ("Fira Math", "New Computer Modern Sans Math", "New Computer Modern Math")

/// Vordefinierte Themen.
///
/// Verfügbare Namen: `"classic"` (dunkle Reiter, helle Leisten, feine Linien,
/// Standard), `"classic-legacy"` (das frühere Classic mit schwarzen Linien) und
/// drei Themen mit eigenem Aufbau: `"kacheln"` (getönte Boxen, jede in
/// ihrer Farbe, jede Zelle eine weiße Karte), `"lehrbuch"` (Nachschlagewerk in
/// einer Farbe, Themen und Überschriften durchnummeriert) und `"heft"`
/// (Lernzettel auf Karopapier mit Klebestreifen und Textmarker).
///
/// Jedes Thema ist ein Dictionary mit den Gruppen `colors`, `spacing`, `sizes`,
/// `typography` und `style`. `style` legt den Aufbau fest, nicht nur die Farben:
///
/// - `title`: Titel in der Kopfzeile: `"center"` (mittig), `"headline"` (groß, linksbündig), `"double"` (linksbündig, darunter eine starke und eine feine Linie), `"hand"` (mittig auf einem Textmarkerstrich)
/// - `tab`: Titel der Themenbox: `"tab"` (Reiter über der Box), `"badge"` (große Pille in der Box), `"band"` (Band über die volle Breite), `"tape"` (Klebestreifen auf der oberen Kante)
/// - `header`: Zellüberschrift: `"bar"` (Leiste mit Linien), `"label"` (Etikett in der Ecke), `"chip"` (fett, mit `numbering` ein Nummernkästchen davor), `"highlighter"` (Textmarkerstrich hinter dem Text)
/// - `dividers`: Trennlinien zwischen Zellen: `"line"` (durchgehend), `"inset"` (waagerecht nur so breit wie der Text), `"hand"` (Freihandlinien mit freien Enden), `"none"`; ohne Wirkung bei `box: "cards"`, dort trennen Fugen
/// - `box`: Themenbox: `"outline"` (Linie ringsum), `"cards"` (getönte Fläche, jede Zelle eine weiße Karte, Fugen nach `spacing.section`), `"closed"` (nur eine Schlusslinie), `"note"` (weißer Zettel mit Kontur und Schattenkante)
/// - `numbering`: `"decimal"` zählt die Themenboxen (1, 2) bei `tab: "band"` und die Überschriften (1.1, 1.2) bei `header: "chip"`; `"none"` ohne
/// - `paper`: Seitengrund: `"plain"` (weiß) oder `"grid"` (Karos in `colors.grid`)
///
/// `colors.palette` ist eine Liste von Farben, die die Themenboxen mit Titel der
/// Reihe nach bekommen (`accent` an der Box geht vor); leer gilt `primary`.
///
/// In einem eigenen Thema dürfen `style`, einzelne Schlüssel daraus und alle
/// unten mit „darf fehlen“ markierten Schlüssel wegfallen; dann gelten die
/// Werte von `"classic"`.
///
/// ```typ
/// #show: summify.with(theme: "kacheln")
/// ```
///
/// -> dictionary
#let themes = (
  // Classic – dunkle Reiter, helle Leisten, feine graue Linien (Standard)
  "classic": (
    colors: (
      primary: rgb("#25303c"), // dunkler Reiter
      on-primary: white,
      surface: rgb("#e9edf1"), // hellgraue Überschriftenleiste
      on-surface: rgb("#1a232d"),
      border: rgb("#7d8894"),
      palette: (), // Farben der Themenboxen der Reihe nach; darf fehlen
      grid: rgb("#cfdde7"), // Karos bei `paper: "grid"`; darf fehlen
      shadow: rgb("#a9b6c1"), // Schattenkante bei `box: "note"`; darf fehlen
    ),
    spacing: (
      page: (x: 9mm, y: 6.5mm, top: 12.5mm),
      topic: 3mm,
      section: 0mm,
      cell: 2mm,
    ),
    sizes: (
      headline: 12pt + 1.15em, // Titel des Blatts; darf fehlen
      title: (height: 4.4mm + 0.6em, font-size: 5.5pt + 0.8em),
      header: (height: 3.6mm + 0.6em, font-size: 5pt + 0.52em),
      border: 0.7pt,
      divider: auto, // Trennlinien; `auto` = `border`; darf fehlen
      radius: 5pt,
    ),
    typography: (
      font: sans,
      title-font: auto, // Titel von Blatt und Themenbox; `auto` = `font`; darf fehlen
      header-font: auto, // Zellüberschriften; `auto` = `font`; darf fehlen
      math-font: sans-math,
      font-size: 9.5pt,
      leading: 0.5em,
      spacing: 0.6em,
      math-air: 0.25em, // Mindestluft über und unter hohen Formeln im Text (Bruch, Wurzel); darf fehlen
      tracking-limit: 0pt, // Spielraum der Laufweite im Blocksatz; darf fehlen
      weights: (title: "bold", header: "bold"),
    ),
    style: (title: "headline", tab: "tab", header: "bar", dividers: "line", box: "outline", numbering: "none", paper: "plain"),
  ),
  // Classic Legacy – das frühere Classic: schwarze Linien, graue Leisten, sehr dicht
  "classic-legacy": (
    colors: (
      primary: rgb("#4d4d4d"), // dunkelgrauer Reiter
      on-primary: white,
      surface: rgb("#d9d9d9"), // hellgraue Überschriftenleiste
      on-surface: black,
      border: black,
      palette: (), // Farben der Themenboxen der Reihe nach; darf fehlen
      grid: rgb("#cfdde7"), // Karos bei `paper: "grid"`; darf fehlen
      shadow: rgb("#a9b6c1"), // Schattenkante bei `box: "note"`; darf fehlen
    ),
    spacing: (
      page: (x: 10mm, y: 10mm, top: 10mm),
      topic: 3mm,
      section: 0mm,
      cell: 2mm,
    ),
    sizes: (
      headline: 20pt, // Titel des Blatts; darf fehlen
      title: (height: 6.5mm, font-size: 11pt),
      header: (height: 5.2mm, font-size: 8.5pt),
      border: 0.8pt,
      divider: auto, // Trennlinien; `auto` = `border`; darf fehlen
      radius: 9pt,
    ),
    typography: (
      font: sans,
      title-font: auto, // Titel von Blatt und Themenbox; `auto` = `font`; darf fehlen
      header-font: auto, // Zellüberschriften; `auto` = `font`; darf fehlen
      math-font: "New Computer Modern Math",
      font-size: 9.5pt,
      leading: 0.5em,
      spacing: 0.6em,
      math-air: 0pt, // Mindestluft über und unter hohen Formeln im Text (Bruch, Wurzel); darf fehlen
      tracking-limit: 0pt, // Spielraum der Laufweite im Blocksatz; darf fehlen
      weights: (title: "bold", header: "bold"),
    ),
    style: (title: "center", tab: "tab", header: "bar", dividers: "line", box: "outline", numbering: "none", paper: "plain"),
  ),
  // Die Maße der drei folgenden Themen stehen teils in `em`: Titel und
  // Überschriften wachsen gedämpft mit der Grundschrift, so bleiben die Stufen
  // bei 8,5 pt wie bei 11 pt erhalten.
  //
  // Kacheln – getönte Boxen, jede in ihrer Farbe; jede Zelle eine weiße Karte
  "kacheln": (
    colors: (
      primary: rgb("#334155"), // Boxen ohne Titel
      on-primary: white,
      surface: rgb("#e2e8f0"),
      on-surface: rgb("#1b2430"),
      border: rgb("#334155"),
      palette: (
        rgb("#0f6b64"), // Petrol
        rgb("#4338ca"), // Indigo
        rgb("#b03f12"), // Rostrot
        rgb("#4d6b10"), // Oliv
        rgb("#9d1f5c"), // Beere
        rgb("#15607f"), // Stahlblau
      ),
    ),
    spacing: (
      page: (x: 9mm, y: 6.5mm, top: 12.5mm),
      topic: 2.6mm,
      section: 1mm, // Fuge zwischen den Karten
      cell: 1.6mm,
    ),
    sizes: (
      headline: 12pt + 1.15em,
      title: (height: 4.6mm + 0.67em, font-size: 5.5pt + 1em),
      header: (height: 2.2mm + 0.85em, font-size: 1.5pt + 1em),
      border: 0.75pt,
      radius: 3mm,
    ),
    typography: (
      font: sans,
      math-font: sans-math,
      font-size: 9.5pt,
      leading: 0.47em,
      spacing: 0.55em,
      math-air: 0.27em,
      weights: (title: "bold", header: "bold"),
    ),
    style: (title: "headline", tab: "badge", header: "label", dividers: "none", box: "cards"),
  ),
  // Lehrbuch – Nachschlagewerk: eine Farbe, durchnummeriert,
  // dunkles Band je Thema, Nummernkästchen vor jeder Überschrift
  "lehrbuch": (
    colors: (
      primary: rgb("#16294d"), // Tiefblau, fast Schwarz: konkurriert nicht mit den Grafiken
      on-primary: white,
      surface: rgb("#16294d"), // Nummernkästchen
      on-surface: white,
      border: rgb("#16294d"),
    ),
    spacing: (
      page: (x: 7.5mm, y: 7mm, top: 13.5mm),
      topic: 3mm,
      section: 0mm,
      cell: 1.8mm,
    ),
    sizes: (
      headline: 19pt,
      title: (height: 15pt + 0.53em, font-size: 8.5pt + 0.55em),
      header: (height: 12pt + 0.44em, font-size: 5.6pt + 0.56em),
      border: 1.3pt, // eine Stärke für alle Linien
      radius: 0pt,
    ),
    typography: (
      font: sans,
      math-font: sans-math,
      font-size: 9.5pt,
      leading: 0.44em,
      spacing: 0.55em,
      math-air: 0.27em,
      tracking-limit: 0.01em,
      weights: (title: "bold", header: "bold"),
    ),
    style: (title: "double", tab: "band", header: "chip", dividers: "inset", box: "closed", numbering: "decimal"),
  ),
  // Heft – Lernzettel: Karopapier, aufgeklebte Zettel, Klebestreifen, Textmarker
  "heft": (
    colors: (
      primary: rgb("#24384a"), // Klebestreifen
      on-primary: white,
      surface: rgb("#ffb74d"), // Textmarker
      on-surface: rgb("#16222e"),
      border: rgb("#24384a"), // Tinte: Kontur und Trennlinien
    ),
    spacing: (
      page: (x: 9mm, y: 7mm, top: 12mm),
      topic: 4.4mm,
      section: 0mm,
      cell: 2mm,
    ),
    sizes: (
      headline: 26pt,
      title: (height: 5.7mm + 0.4em, font-size: 11.1pt + 0.4em),
      header: (height: 4.05mm + 0.48em, font-size: 4.9pt + 0.6em),
      border: 1.9pt,
      divider: 1pt,
      radius: 1.5pt,
    ),
    typography: (
      font: sans,
      title-font: ("Kalam", ..sans),
      header-font: ("Kalam", ..sans),
      math-font: sans-math,
      font-size: 9.5pt,
      leading: 0.5em,
      spacing: 0.6em,
      math-air: 0.27em,
      weights: (title: "bold", header: "bold"),
    ),
    style: (title: "hand", tab: "tape", header: "highlighter", dividers: "hand", box: "note", paper: "grid"),
  ),
)
