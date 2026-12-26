// Die Arten eines Kastens: Farbe, Titel und Symbol.
//
// Namen, Farben und deutsche Titel sind die des Pakets `arbeitsblatt`
// (`callout-style-table`, `callout-titles`), damit Blatt und Folie dieselbe
// Sprache sprechen. `auto` heißt: die Akzentfarbe des Themes.

#import "internal.typ": plain-text

/// Die beiden Kästen, die in `side-by-side(equal: true)` ihre Zeile füllen.
#let kasten-marken = selector(label("ts-card")).or(label("ts-callout"))

/// Ist eine Spalte genau eine Karte oder ein `callout`?
///
/// Beide sind ein `context` und verraten sich sonst nicht; darum tragen sie die
/// Marke `typstage-kasten` (oder `-still`, siehe `undurchsichtig` in `notes.typ`).
#let nur-kasten(spalte) = {
  let flach(c) = {
    if type(c) != content { return (c,) }
    let art = repr(c.func())
    if art == "sequence" { c.children.map(flach).join(default: ()) }
    else if art == "styled" { flach(c.child) }
    else if art in ("space", "parbreak", "metadata") { () }
    else { (c,) }
  }
  let stuecke = flach(spalte)
  (stuecke.len() == 1 and type(stuecke.first()) == content
    and stuecke.first().at("label", default: none) in (<typstage-kasten>, <typstage-kasten-still>))
}

#let callout-colors = (
  info: auto,
  memo: auto,
  abstract: auto,
  conclusion: auto,
  goal: auto,
  notify: auto,
  tip: rgb("#a36a00"),
  idea: rgb("#a36a00"),
  success: rgb("#2b9348"),
  example: rgb("#6c4fb0"),
  question: rgb("#e3752a"),
  warning: rgb("#e3752a"),
  danger: rgb("#c62e3a"),
  error: rgb("#c62e3a"),
  experiment: rgb("#0e8a8a"),
)

#let callout-kinds = callout-colors.keys()

#let callout-titles = (
  de: (info: [Info], memo: [Merke], abstract: [Einführung], conclusion: [Zusammenfassung],
       goal: [Ziel], notify: [Mitteilung], tip: [Tipp], idea: [Idee], success: [Erledigt],
       example: [Beispiel], question: [Frage], warning: [Achtung], danger: [Gefahr],
       error: [Fehler], experiment: [Experiment]),
  en: (info: [Info], memo: [Remember], abstract: [Introduction], conclusion: [Summary],
       goal: [Goal], notify: [Notice], tip: [Tip], idea: [Idea], success: [Done],
       example: [Example], question: [Question], warning: [Caution], danger: [Danger],
       error: [Mistake], experiment: [Experiment]),
  fr: (info: [Info], memo: [À retenir], abstract: [Introduction], conclusion: [Résumé],
       goal: [Objectif], notify: [Avis], tip: [Astuce], idea: [Idée], success: [Terminé],
       example: [Exemple], question: [Question], warning: [Attention], danger: [Danger],
       error: [Erreur], experiment: [Expérience]),
)

/// Der Titel einer Art in der Sprache des Dokuments. Nur im Kontext.
#let callout-title(kind) = callout-titles.at(text.lang, default: callout-titles.en).at(kind)

/// Die Wörter, an denen ein Titel seine Bedeutung verrät.
#let bedeutungs-woerter = (
  memo: ("merke", "merksatz", "merksätze", "definition", "satz", "regel", "regeln", "formel",
         "remember", "rule", "theorem", "key idea"),
  example: ("beispiel", "beispiele", "musterlösung", "example", "examples", "worked example"),
  task: ("aufgabe", "aufgaben", "übung", "übungen", "auftrag", "arbeitsauftrag", "du bist dran",
         "task", "tasks", "exercise", "exercises", "your turn"),
  warning: ("achtung", "vorsicht", "warnung", "typischer fehler", "typische fehler",
            "warning", "caution", "careful", "common mistake"),
  tip: ("hinweis", "tipp", "tipps", "note", "tip", "hint"),
)

/// Die Bedeutung eines Titels, oder `none`. Es zählt der Anfang: „Aufgabe 3“
/// ist eine Aufgabe, „Aufgabenstellung lesen“ nicht. Bis auf `"task"` sind die
/// Antworten Arten aus `callout-kinds`.
#let bedeutung(titel) = {
  if titel == none or titel == auto { return none }
  let klar = lower(if type(titel) == str { titel } else { plain-text(titel) }).trim()
  for (art, woerter) in bedeutungs-woerter {
    if woerter.any(w => klar == w or klar.starts-with(regex(w + "[^\\p{L}]"))) { return art }
  }
  none
}

// Die Symbole, eigene Zeichnungen auf einem Raster von 24 mal 24. Als SVG und
// nicht als Symbolschrift: die müsste auf jedem Rechner liegen, der das Deck
// baut. `f` ist gefüllt, `l` wird herausgeschnitten.
#let symbol-kreis = "<circle cx='12' cy='12' r='11'/>"
#let symbol-birne = (
  f: "<circle cx='12' cy='8.8' r='7.6'/><path d='M8.3 13h7.4v4.2H8.3z'/><rect x='8.3' y='18.3' width='7.4' height='2' rx='1'/><rect x='9.6' y='21.4' width='4.8' height='1.9' rx='.9'/>",
  l: "<path d='M8 9a4 4 0 0 1 4-4' stroke='#000' stroke-width='1.5' fill='none' stroke-linecap='round'/>")
#let symbole = (
  info: (f: symbol-kreis, l: "<circle cx='12' cy='6.6' r='1.7'/><path d='M9.2 10.2h4.3v6h1.5v2.1H9v-2.1h1.8v-3.9H9.2z'/>"),
  memo: (f: "<path d='M6.8 1.2h10.4v2.6h-1.4l.7 6.4c2.1 1 3.3 2.6 3.3 4.8h-6.7v5.6L12 23l-1.1-2.4V15H4.2c0-2.2 1.2-3.8 3.3-4.8l.7-6.4H6.8z'/>", l: ""),
  abstract: (f: "<rect x='2' y='3' width='20' height='3' rx='1'/><rect x='2' y='8.2' width='13' height='3' rx='1'/><rect x='2' y='13.4' width='20' height='3' rx='1'/><rect x='2' y='18.6' width='13' height='3' rx='1'/>", l: ""),
  conclusion: (f: "<path d='M3.5 1.5H6V3h15l-3.4 5L21 13H6v9.5H3.5z'/>", l: ""),
  goal: (f: symbol-kreis, l: "<circle cx='12' cy='12' r='6.6' fill='none' stroke='#000' stroke-width='2.6'/>"),
  notify: (f: "<path d='M12 1a1.6 1.6 0 0 1 1.6 1.6v.7c3.1.7 5 3.3 5 6.4v4.6L21 18H3l2.400-3.700V9.700c0-3.100 1.900-5.700 5-6.400v-.700A1.600 1.600 0 0 1 12 1zM9 19.600h6a3 3 0 0 1-6 0z'/>", l: ""),
  tip: symbol-birne,
  idea: symbol-birne,
  success: (f: symbol-kreis, l: "<path d='M6.800 12.400l3.600 3.600 6.900-7.400' fill='none' stroke='#000' stroke-width='2.600'/>"),
  example: (f: "<path d='M2 22l1.300-6L14.800 4.500l4.700 4.700L8 20.700zM16.200 3.100l1.500-1.500a2 2 0 0 1 2.800 0l1.900 1.900a2 2 0 0 1 0 2.800l-1.500 1.500z'/>", l: ""),
  question: (f: symbol-kreis, l: "<path d='M8.700 9.300a3.400 3.400 0 1 1 5.100 3c-1.200.700-1.700 1.200-1.700 2.400' fill='none' stroke='#000' stroke-width='2.300'/><circle cx='12.100' cy='17.900' r='1.500'/>"),
  warning: (f: "<path d='M12 3L22 21H2z' stroke='#fff' stroke-width='2.600' stroke-linejoin='round'/>", l: "<path d='M10.600 8.600h2.800l-.500 6.200h-1.800z'/><circle cx='12' cy='17.700' r='1.500'/>"),
  danger: (f: "<path d='M14.500 1L3.500 13.600h6.700L8.500 23l12-13.600h-7.300z'/>", l: ""),
  error: (f: symbol-kreis, l: "<path d='M8 8l8 8M16 8l-8 8' fill='none' stroke='#000' stroke-width='2.600'/>"),
  experiment: (f: "<path d='M7.500 1h9v2.400h-1.300v6l6.100 10.200c1 1.700 0 3.400-1.900 3.400H4.600c-1.900 0-2.900-1.700-1.900-3.400L8.800 9.400v-6H7.500z'/>", l: "<path d='M9.600 12.800h4.800l2.200 3.700H7.400z'/>"),
)

/// Das Symbol einer Art in `farbe`, ein Quadrat von `size`. Der Ausschnitt
/// ist durchsichtig, es passt also auf jeden Grund.
#let callout-symbol(kind, farbe, size: 1em) = {
  let s = symbole.at(kind)
  image(bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'>"
    + "<mask id='m' maskUnits='userSpaceOnUse' x='0' y='0' width='24' height='24'>"
    + "<g fill='#fff'>" + s.f + "</g><g fill='#000'>" + s.l + "</g></mask>"
    + "<rect width='24' height='24' fill='" + rgb(farbe).to-hex() + "' mask='url(#m)'/></svg>"),
    format: "svg", width: size, height: size)
}

/// Zwei Spalten ohne eigenes `align` beginnen oben statt mittig zueinander:
/// `show <ts-side-by-side>: spalten-oben`.
#let spalten-oben(it) = {
  let f = it.fields()
  let zellen = f.remove("children")
  let _ = f.remove("label", default: none)
  let _ = f.remove("align", default: none)
  grid(..f, align: top, ..zellen)
}

/// Karten in einem gewöhnlichen Raster werden gleich hoch, wie bei
/// `side-by-side`: `show grid: gleiche-kaesten`. Nur ein Raster aus einer
/// Zeile, in dem jede Zelle genau ein Kasten ist; jedes andere bleibt.
#let gleiche-kaesten(it) = {
  let zellen = it.children.filter(c => c.func() == grid.cell)
  if (type(it.columns) != array or zellen.len() < 2 or zellen.len() != it.children.len()
      or zellen.len() != it.columns.len() or it.rows not in ((), (auto,), auto)
      or not zellen.all(c => nur-kasten(c.body))) { return it }
  layout(platz => context {
    let h = measure(it, width: platz.width).height
    let f = it.fields()
    let _ = f.remove("children")
    let _ = f.remove("label", default: none)
    grid(..f, rows: (h,), ..zellen.map(c => {
      show kasten-marken: set block(height: h)
      c.body
    }))
  })
}

/// Trägt eine Spalte auf ihrer obersten Ebene Listenpunkte? Durch Folgen und
/// `set`-Regeln hindurch; in einen Verschluss sieht der Gang nicht hinein.
#let hat-punkte(c) = {
  if type(c) != content { return false }
  let art = repr(c.func())
  if art == "sequence" { c.children.any(hat-punkte) }
  else if art == "styled" { hat-punkte(c.child) }
  else { c.func() in (list, enum, list.item, enum.item) }
}

/// Die Raster eines Themes mit `setup`: Kästen in einer Zeile werden gleich
/// hoch, und Listen neben Listen beginnen auf derselben Zeile. `present.typ`
/// legt das um den Rumpf, unter die Regeln des Themes.
#let raster-regeln(body) = {
  show grid: gleiche-kaesten
  show <ts-side-by-side>: it => {
    let zellen = it.children.map(c => if c.func() == grid.cell { c.body } else { c })
    if it.align == horizon and zellen.all(hat-punkte) { spalten-oben(it) } else { it }
  }
  body
}
