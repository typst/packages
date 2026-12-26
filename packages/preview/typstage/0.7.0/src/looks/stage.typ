// Die allgemeinen Themes `stage` (hell) und `night` (dunkel).
//
// Für große Räume und schwache Beamer: volle Flächen statt Linien und Rahmen.
// Was ein schwacher Beamer zuerst verliert, sind Haarlinien, Grautöne und dünne
// Schnitte; davon gibt es hier nichts. Der Titel steht groß in Schwarz auf dem
// Papier, ohne Balken: so bleibt die volle Farbe dem, worauf alle schauen sollen.
//
//   strong    der Akzent, tief genug für weiße Schrift: Titel- und
//             Abschnittsfolie, Merkkasten, Nummern und der Boden
//   tafel     fast schwarz (dunkel: angehoben): Tabellenkopf und Code
//   surface   der Akzent, stark aufgehellt (dunkel: abgedunkelt): Karte, Zeilen
//
// Der „Boden“, ein Streifen über die ganze Breite, trägt jede Folie: hoch auf
// der Titelfolie, schmal auf allen anderen, mit der Foliennummer darauf.
//
// `looks.typ` liest hier `thema` (stage) und `thema-dunkel` (night).

#import "../config.typ": margins
#import "../themes.typ": datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, theme
#import "../richtung.typ": am-anfang, am-ende
#import "helfer.typ": *

#let schwarz = rgb("#12151a")
#let dunkelblau = rgb("#1f3a68")
#let nacht = rgb("#14171c")
#let schrift = ("Fira Sans", "Inter", "Source Sans 3", "Libertinus Serif")
#let code-schrift = ("Fira Code", "DejaVu Sans Mono")

// ═══════════════════════════════════════════════════════════════════════════
//  Farben
// ═══════════════════════════════════════════════════════════════════════════

/// Eine Fläche, die dunkle Schrift trägt.
#let ist-hell(farbe) = contrast(white, farbe) < 2.2

/// Eine Farbe als Fläche: so weit abgedunkelt, dass weiße Schrift darauf steht.
/// Eine sehr helle wie Gelb würde dabei zu Braun; sie bleibt, wie sie ist, und
/// die Schrift darauf wird dunkel.
#let als-flaeche(farbe) = if ist-hell(farbe) { farbe } else {
  kontrastfest(farbe, white, ziel: 4.7)
}

/// Der Akzent auf dunklem Grund, hell genug für Schrift und Zeichen. Der Farbton
/// bleibt, nur die Helligkeit steigt; eine grelle Farbe wird dabei stiller.
#let als-licht(farbe, grund) = {
  if contrast(farbe, grund) >= 7 { return farbe }
  let (l, c, h, _) = oklch(farbe).components()
  let f = farbe
  let n = 0
  while contrast(f, grund) < 8 and n < 50 {
    n += 1
    f = rgb(oklch(calc.min(100%, l + n * 2%), calc.min(c, 0.095), h))
  }
  f
}

// Schrift auf einer vollen Fläche. Als HSL geschrieben, und das ist ihr
// Kennzeichen: an `text.fill` sehen Listenzeichen, Verweise, Code und Tabellen,
// dass sie auf Farbe stehen, und nehmen die Schriftfarbe statt des Akzents.
#let hell-auf-voll = color.hsl(white)
#let dunkel-auf-voll = color.hsl(schwarz)
#let schrift-auf(flaeche) = lesbar(flaeche, hell-auf-voll, dunkel-auf-voll)
#let steht-auf-voll() = type(text.fill) == color and text.fill.space() == color.hsl

/// Die dunkle Fläche für Tabellenkopf und Code.
#let tafel(t) = if t.inverted { color.mix((t.paper, 87%), (t.ink, 13%), space: rgb) } else { t.ink }

/// Der hohe Boden unter der Titelfolie.
#let boden(t) = t.strong.darken(if ist-hell(t.strong) { 14% } else { 38% })

/// Das Rot für „Achtung“, „Gefahr“ und „Fehler“. Ist die Grundfarbe selbst rot
/// oder orange, fiele es nicht auf; dann ist es ein Warngelb mit dunkler Schrift.
#let warnfarbe(t) = if nahe-rot(t.strong) { warngelb } else { callout-colors.danger }

/// Der Akzent als kleine Fläche: Boden, Nummern, Merkkasten. Auf dunklem Papier
/// wäre die tiefe Farbe kaum zu sehen und verschwände am schwachen Beamer; dort
/// wird sie heller, so weit weiße Schrift es zulässt.
#let kleine-flaeche(t) = {
  if not t.inverted or ist-hell(t.strong) { return t.strong }
  let (l, c, h, _) = oklch(t.strong).components()
  let f = t.strong
  let n = 0
  while contrast(f, t.paper) < 2.6 and n < 30 {
    n += 1
    let g = rgb(oklch(calc.min(100%, l + n * 1%), c, h))
    if contrast(white, g) < 4.7 { break }
    f = g
  }
  f
}

/// Aus der Akzentfarbe des Decks oder des Fachs entsteht alles andere.
///
/// Auf einer umgekehrten Folie läuft das ein zweites Mal (`derive-inverted`).
/// Dort ist der Akzent des dunklen Themes schon aufgehellt; an ihm ließe sich
/// die tiefe Fläche nicht mehr ablesen, darum bleibt sie dann stehen.
#let ableiten(p) = {
  let dunkler = if contrast(white, p.paper) > contrast(white, p.ink) { p.paper } else { p.ink }
  let strong = if p.accent == als-licht(p.strong, dunkler) { p.strong } else { als-flaeche(p.accent) }
  (
    strong: strong,
    accent: if p.inverted { als-licht(strong, p.paper) } else { strong },
    // Der Akzent mit der Schriftfarbe gebrochen: ein getöntes Grau.
    surface: if p.inverted {
      // Eine helle Farbe tönt kräftiger als eine tiefe.
      let a = if ist-hell(strong) { 10% } else { 26% }
      color.mix((strong, a), (p.ink, 9%), (p.paper, 91% - a), space: rgb)
    } else { color.mix((strong, 12%), (p.ink, 3%), (p.paper, 85%), space: rgb) },
  )
}

// ═══════════════════════════════════════════════════════════════════════════
//  Rumpf
// ═══════════════════════════════════════════════════════════════════════════

/// Listenzeichen: gefüllt, offen, klein. Die dritte Ebene wird leiser, statt
/// mit dem Zeichen der ersten von vorn zu beginnen.
#let punkt(t, ebene) = context {
  let farbe = if steht-auf-voll() { text.fill } else { kontrastfest(t.accent, t.paper, ziel: 3.2) }
  let g = if ebene == 2 { 0.24em } else { 0.42em }
  in-zeile(width: 0.5em, rect(width: g, height: g, inset: 0pt,
    fill: if ebene != 1 { farbe }, stroke: if ebene == 1 { 0.09em + farbe }))
}

#let ziffer(t, z) = context {
  let voll = steht-auf-voll()
  nummern-kachel(z, seite: 1.36em, radius: 0pt,
    fill: if voll { text.fill } else { kleine-flaeche(t) },
    schrift: if voll { lesbar(text.fill, t.strong, schwarz, white) } else { schrift-auf(kleine-flaeche(t)) })
}

#let polster = (x: 0.7em, y: 0.5em)
#let zeilen(t) = (_, y) => if y == 0 { tafel(t) } else if calc.even(y) { t.surface }

/// Die gefüllte Tabelle. Wer selbst füllt, behält seine Farben.
#let tabelle(t, it) = context {
  // Auf einer vollen Fläche tönen Kopf und Zeilen deren eigene Farbe.
  let voll = steht-auf-voll()
  let kopf-grund = if voll { text.fill.transparentize(72%) } else { tafel(t) }
  let zeilen-grund = if voll { text.fill.transparentize(88%) } else { t.surface }
  let kopf = it.children.any(c => c.func() == table.header)
  let f = it.fields()
  let kinder = f.remove("children")
  let _ = f.remove("label", default: none)
  let spalten = if type(it.columns) == array { it.columns.len() } else { 1 }
  let zellen = kinder.map(c => if c.has("children") { c.children.len() } else { 1 }).sum(default: 0)
  // Wenige Zeilen stehen höher, damit eine kleine Tabelle die Folie trägt.
  // `it.inset` kommt aufgelöst zurück, mit allen vier Seiten.
  if f.inset == (left: 0% + polster.x, top: 0% + polster.y, right: 0% + polster.x, bottom: 0% + polster.y) {
    f.inset = (x: if spalten > 5 { 0.5em } else { 0.7em },
               y: if zellen <= 5 * spalten { 0.72em } else { 0.5em })
  }
  let farbe(y) = if kopf and y == 0 { kopf-grund }
                 else if not kopf or calc.even(y) { zeilen-grund }
  f.fill = (_, y) => farbe(y)
  // Zwischen zwei Zellen gleicher Farbe zeigt der Browser sonst eine helle Fuge;
  // ein Strich in der Farbe der Zeile deckt sie zu.
  if f.stroke in (none, (:)) and not voll {
    f.stroke = (x, y) => if farbe(y) != none {
      let s = 0.8pt + farbe(y)
      // Oben und unten mit, sonst stünden die Enden der Striche vor.
      (top: s, bottom: s) + if x > 0 { (left: s) }
    }
  }
  // Ab sechs Spalten kleiner: Typst staucht zu breite Spalten unter ihr
  // längstes Wort, und die Köpfe liefen ineinander.
  set text(calc.max(0.68, 1 - 0.1 * calc.max(0, spalten - 5)) * 1em)
  set par(leading: 0.5em)
  if kopf {
    // `*Kopf*` soll nicht noch fetter werden als der Kopf selbst.
    show table.cell.where(y: 0): set strong(delta: 0)
    show table.cell.where(y: 0): set text(fill: if voll { text.fill } else { lesbar(tafel(t), white, schwarz) }, weight: 700)
    table(..f, ..kinder)
  } else { table(..f, ..kinder) }
}

/// Die Regeln um jeden Rumpf. Was das Deck vor `presentation` selbst gesetzt
/// hat (Listenzeichen, Farben im Code), bleibt.
#let rumpf(t, inhalt) = context {
  let eigene-zeichen = list.marker != ([•], [‣], [–])
  let eigener-code = raw.theme != auto
  let grund-code = tafel(t)
  let farben-code = code-schema(white,
    ("keyword, storage, entity.name.tag", kontrastfest(als-licht(t.strong, grund-code), grund-code, ziel: 6), "bold"),
    ("string, constant", kontrastfest(rgb("#e8c48a"), grund-code, ziel: 7)),
    ("comment", kontrastfest(rgb("#aab2bf"), grund-code, ziel: 6)))

  set par(leading: 0.62em, spacing: 1em)
  set block(spacing: 0.78em)
  set list(body-indent: 0.55em, spacing: 1em)
  set list(marker: (punkt(t, 0), punkt(t, 1), punkt(t, 2))) if not eigene-zeichen
  set enum(spacing: 1.15em)
  show enum: it => {
    // Buchstaben brauchen weniger Luft als Kacheln.
    set enum(spacing: 0.9em)
    nummern-liste(it, z => ziffer(t, z), zweite: z => strong(z),
      einzug: 2em, zweiter-einzug: 1.3em, luft: 0.22em)
  }
  show math.equation.where(block: true): set text(1.18em)
  show: mit-einheiten
  show <ts-side-by-side>: spalten-oben

  set table(stroke: none, inset: polster, fill: zeilen(t))
  show table: set text(number-width: "tabular")
  show table: it => if it.fill == zeilen(t) { tabelle(t, it) } else { it }

  // Nur Verweise nach außen. Ein Eintrag von `contents()` ist auch ein Link,
  // gehört aber dem Inhaltsverzeichnis. Gemessen wird an der getönten Karte,
  // damit der Verweis auch dort steht.
  show link: it => if type(it.dest) == str {
    let farbe = if steht-auf-voll() { text.fill } else { kontrastfest(t.accent, t.surface) }
    text(fill: farbe, underline(offset: 0.14em, stroke: 0.07em, it))
  } else { it }

  // Ohne die Ligaturen der Codeschrift: `==` und `=>` sind zwei Zeichen, und wer
  // abschreibt, muss sie so sehen.
  show raw: set text(font: code-schrift, weight: 500, features: (calt: 0))
  // Größe gegen die 0,8, mit denen Typst Code verkleinert.
  show raw.where(block: true): set text(size: 1.14em, fill: white)
  show raw.where(block: true): set par(leading: 0.72em)
  show raw.where(block: true): set raw(theme: farben-code) if not eigener-code
  show raw.where(block: true): block.with(width: 100%, fill: grund-code, inset: (x: 1em, y: 0.95em))
  // In der Zeile steht Code in der Farbe des Texts; Farbe hieße Verweis. Der
  // Grund ist durchscheinend, damit er sich auch von einer Karte abhebt.
  show raw.where(block: false): set text(size: 1.12em)
  show raw.where(block: false): set raw(theme: none) if not eigener-code
  show raw.where(block: false): it => context {
    let voll = steht-auf-voll()
    box(fill: if voll { text.fill.transparentize(82%) } else { t.ink.transparentize(89%) },
      inset: (x: 0.22em), outset: (y: 0.24em), it)
  }

  show std.heading: it => block(above: 1.3em, below: 0.65em, sticky: true, text(1.08em, weight: 700, it.body))
  show quote.where(block: true): set text(1.15em)
  inhalt
}

// ═══════════════════════════════════════════════════════════════════════════
//  Kästen
// ═══════════════════════════════════════════════════════════════════════════

/// Die Arten, die als volle Fläche stehen: worauf alle schauen sollen. Die
/// übrigen stehen auf getöntem Grund, mit Titel und Symbol in ihrer Farbe.
#let volle-arten = ("memo", "task", "goal", "conclusion", "warning", "danger", "error")

/// Karte und Kasten: eckig, ohne Rahmen. Die Karte ist immer getönt; ein
/// `callout` ist voll, wenn seine Art es verlangt oder es keine nennt.
#let zeichne(t, k) = {
  let ist-callout = "kind" in k
  let rot = warnfarbe(t)
  // `question` weiter ins Rote, damit es sich vom Ocker des Tipps trennt.
  let farbe = kasten-farbe(t, k, farben: (warning: rot, danger: rot, error: rot,
    question: rgb("#c4460c"), tip: rgb("#8f6a00"), idea: rgb("#8f6a00")))
  let voll = ist-callout and (k.own-color or k.meaning == none or k.meaning in volle-arten)
  // Ohne eigene Bedeutung trägt der Kasten die tiefe Fläche und nicht den auf
  // dunklem Grund aufgehellten Akzent.
  let farbe = if voll and farbe == t.accent { kleine-flaeche(t) } else { farbe }
  let fill = sonst(k.fill, if voll { als-flaeche(farbe) }
    else if farbe == t.accent { t.surface }
    else { color.mix((farbe, if t.inverted { 26% } else { 14% }), (t.paper, if t.inverted { 74% } else { 86% }), space: rgb) })
  let grund = if type(fill) == color { fill } else { t.paper }
  let satz = if voll { schrift-auf(grund) } else { lesbar(grund, t.ink, white, schwarz) }
  let titel-farbe = if voll { satz } else { kontrastfest(farbe, grund, ziel: 4.7) }
  // Das Symbol kommt auch, wenn nur der Titel die Art nennt: `title: [Achtung]`
  // und `kind: "warning"` sehen gleich aus.
  let symbol = if ist-callout {
    if k.icon != none { k.icon } else if k.meaning != none and k.meaning in callout-colors { k.meaning }
  }
  let nummer = k.at("number", default: none)
  // Dieselbe Kachel wie in einer Liste, solange die Karte keine eigene Farbe hat.
  let kachel = if nummer != none {
    let f = if farbe == t.accent { kleine-flaeche(t) } else { titel-farbe }
    nummern-kachel([#str(nummer) <ts-card-number>], seite: 1.36em, radius: 0pt, fill: f,
      schrift: lesbar(f, white, t.paper, schwarz))
  }
  let titel = if k.title != none {
    let zeile = text(weight: 700, fill: titel-farbe, k.title)
    // Die Nummer steht in der ersten Zeile des Kastens, hier also im Titel.
    if kachel != none { zeile = mit-marke(kachel, 1.95em, zeile) }
    block(above: 0pt, below: 0.75em, sticky: true, if symbol == none { zeile } else {
      marken-zeile(callout-symbol(symbol, titel-farbe, size: 1em), zeile, abstand: 0.45em)
    })
  }
  kasten(if ist-callout { "callout" } else { "card" }, {
    set text(fill: satz)
    // Unter einem Titel steht der Text auf der Kante des Kastens: eingerückt
    // blieben in drei Spalten nur zwei Wörter je Zeile.
    if kachel != none and titel == none { mit-marke(kachel, 1.95em, k.body) } else { titel; k.body }
  }, fill: fill, stroke: sonst(k.stroke, none), radius: sonst(k.radius, 0pt),
     inset: sonst(k.inset, (x: 0.7em, y: 0.62em)), width: k.width)
}

// ═══════════════════════════════════════════════════════════════════════════
//  Kopf und Fuß
// ═══════════════════════════════════════════════════════════════════════════

#let kopf-oben = 24pt
#let boden-hoehe = 12pt

#let kopf(t, titel, geo, s) = am-anfang(top, margins(geo), dy: kopf-oben * geo.scale,
  context ausgewogen(innen(geo), titel))

/// Der Boden über die ganze Breite, am Ende die Nummer auf einer Stufe.
#let fuss(t, d, geo) = {
  let k = geo.scale
  let h = 27pt * k
  let farbe = kleine-flaeche(t)
  am-anfang(bottom, none, block(width: geo.width, height: boden-hoehe * k, fill: farbe))
  set text(17pt * k, weight: 700, top-edge: "cap-height", bottom-edge: "baseline")
  am-ende(bottom, none, block(width: 60pt * k, height: h, fill: farbe,
    align(center + horizon, text(fill: lesbar(farbe, white, schwarz), [#d.slide.number <ts-slide-number>]))))
  if kuerzel(t) != none {
    // Mit Papier hinterlegt: auf einer überlangen Folie fährt der Inhalt
    // darunter durch.
    am-ende(bottom, none, dx: 60pt * k, dy: -boden-hoehe * k,
      block(height: h - boden-hoehe * k, inset: (x: 12pt * k), fill: t.paper,
        align(horizon, text(15pt * k, fill: t.muted, weight: 500, kuerzel(t)))))
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Titel und Abschnitt
// ═══════════════════════════════════════════════════════════════════════════

#let titelfolie(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let hell = lesbar(t.strong, white, schwarz)
  let tief = 76pt * k
  let b = innen(geo)
  grund(t.strong, "title")
  place(bottom + left, {
    set rect(fill: boden(t), stroke: none)
    [#rect(width: 100%, height: tief) <ts-title-slide-band>]
  })
  let zeile = subject-line(kuerzel(t))
  if zeile != none {
    am-anfang(top, m, dy: 40pt * k, text(22pt * k, weight: 600, fill: hell, zeile))
  }
  // Der Titel steht unten auf dem Boden und wächst nach oben.
  let platz = geo.height - tief - 40pt * k - (if zeile == none { 0pt } else { 66pt * k })
  am-anfang(bottom, m, dy: -tief - 34pt * k, block(width: b, eingepasst(
    platz - 34pt * k, b, f => {
      set par(leading: 0.42em)
      block(above: 0pt, below: 0pt, ausgewogen(b, text(..font-args(t.title-font), 74pt * k * f,
        weight: 700, tracking: -0.015em, fill: hell, hyphenate: false,
        [#s.title <ts-title-slide-title>])))
      if s.subtitle not in (none, [], "") {
        block(above: 42pt * k, below: 0pt, text(28pt * k, weight: 500, fill: hell,
          [#s.subtitle <ts-title-slide-subtitle>]))
      }
    })))
  am-anfang(bottom, m, block(width: b, height: tief, align(horizon,
    text(20pt * k, weight: 500, fill: lesbar(boden(t), white, schwarz),
      [#grid(columns: (1fr, auto), align: (start, end), s.author, datum(s.date)) <ts-title-slide-byline>]))))
}

/// Die große Ziffer, eine Stufe neben dem Grund: auf einer tiefen Farbe heller,
/// sonst dunkler.
#let ziffer-ton(t) = if contrast(white, t.strong) > 7 {
  color.mix((t.strong, 80%), (white, 20%), space: rgb)
} else { t.strong.darken(if ist-hell(t.strong) { 14% } else { 24% }) }

#let abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let hell = lesbar(t.strong, white, schwarz)
  let n = abschnitt-nr(s)
  let tiefe = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  grund(t.strong, "section")
  // Der Titel steht unten wie auf der Titelfolie, die Ziffer oben.
  let ziffer = if n != none {
    text(..font-args(t.title-font), 300pt * k, weight: 800, fill: ziffer-ton(t),
         top-edge: "bounds", bottom-edge: "bounds", str(n))
  }
  if n != none { am-ende(top, m, dy: 44pt * k, ziffer) }
  context {
  // Reicht der Titel bis auf die Höhe der Ziffer, bleibt er neben ihr.
  let g = ebenen-groesse(68pt, tiefe, k)
  let satz(f) = text(..font-args(t.title-font), g * f, weight: 700, tracking: -0.015em,
    fill: hell, hyphenate: false, [#s.title <ts-section-slide-title>])
  let breite = innen(geo) * 0.92
  if ziffer != none {
    let z = measure(ziffer)
    let platz = geo.height - (52pt + 44pt + 24pt) * k - z.height
    if measure({ set par(leading: 0.42em); satz(1) }, width: breite).height > platz {
      breite = innen(geo) - z.width - 36pt * k
    }
  }
  am-anfang(bottom, m, dy: -52pt * k, block(width: innen(geo), {
    set par(leading: 0.42em)
    if eltern.len() > 0 {
      block(above: 0pt, below: 18pt * k,
        text(20pt * k, weight: 600, fill: hell, [#eltern.join([ · ]) <ts-section-slide-parent>]))
    }
    // Ein sehr langer Titel wird kleiner, statt die Folie zuzustellen.
    eingepasst(geo.height * 0.62, breite, f => block(above: 0pt, below: 0pt,
      ausgewogen(breite, satz(f))))
  }))
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  Das Theme, hell und dunkel
// ═══════════════════════════════════════════════════════════════════════════

#let buehne(dunkel: false) = theme(
  paper: if dunkel { nacht } else { white },
  ink: if dunkel { rgb("#f5f6f8") } else { schwarz },
  muted: if dunkel { rgb("#b9c0ca") } else { rgb("#4b535e") },
  border: if dunkel { rgb("#4a525e") } else { rgb("#a9b0ba") },
  inverted: dunkel,
  ..ableiten((strong: dunkelblau, accent: dunkelblau, inverted: dunkel,
    paper: if dunkel { nacht } else { white }, ink: if dunkel { white } else { schwarz })),
  derive: ableiten, derive-inverted: true, subject-accent: true,
  font: schrift, title-font: schrift, math-font: ("Fira Math", "New Computer Modern Math"),
  size: 27pt, title-size: 44pt, title-size-long: 32pt, weight: 700, tracking: -0.4pt,
  header: kopf, title-inset: 0pt, band-height: 66pt, head-gap: 18pt, foot-gap: 36pt,
  title-fill: p => p.ink,
  back-fill: p => lesbar(p.strong, white, schwarz),
  footer: fuss, foot-cover: true, progress: "none",
  setup: rumpf, card: zeichne, callout: zeichne, body-position: 28pt,
  // Ein Satz allein ist die Aussage der Folie und trägt sie.
  lead: (t, body) => text(1.7em, body),
  title-slide: titelfolie, section: abschnitt,
)

#let thema = buehne()
#let thema-dunkel = buehne(dunkel: true)
