// Das allgemeine Theme `editorial`: eine Zeitschriftenseite.
//
// Links eine Titelspalte, rechts der Inhalt, darüber eine Linie, die über der
// Titelspalte dick und in der Akzentfarbe steht. Dieselben zwei Spalten tragen
// auch Titelfolie und Abschnitt, nur mit mehr Farbe. `looks.typ` liest hier
// `thema` und `kopf-satz`.

#import "../config.typ": margins
#import "../themes.typ": (datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                          theme)
#import "../richtung.typ": am-anfang
#import "helfer.typ": *

#let spalte = 190pt      // Breite der Titelspalte
#let steg = 28pt         // Abstand zum Inhalt
#let linie-oben = 30pt   // Lage der Kopflinie
#let titel-oben = 51pt   // Oberkante des Titels
#let serife = ("Libertinus Serif",)
#let grotesk = ("Source Sans 3", "Source Sans Pro", "Libertinus Serif")

// ═══════════════════════════════════════════════════════════════════════════
//  Farben
// ═══════════════════════════════════════════════════════════════════════════

/// Die Akzentfarbe, so weit nachgezogen, dass sie auf dem Papier als Schrift
/// reicht. Eine helle auf hellem Papier (unter 3:1, etwa Gelb) bleibt, wie sie
/// ist, und trägt nur Linien und Flächen: abgedunkelt wäre sie eine andere
/// Farbe. Wo sie Schrift wäre, nimmt `schriftfarbe` sie zurück.
#let akzent(p) = {
  let hell = contrast(black, p.paper) > contrast(white, p.paper)
  if hell and contrast(p.accent, p.paper) < 3 { p.accent } else { kontrastfest(p.accent, p.paper) }
}

/// Der Akzent als Schrift auf `boden`, vorgegeben das Papier.
#let schriftfarbe(t, boden: auto) = kontrastfest(t.accent, if boden == auto { t.paper } else { boden })

/// Schrift auf einer Fläche in der Akzentfarbe.
#let auf-akzent(t) = lesbar(t.accent, white, t.paper, t.ink, black)

// ═══════════════════════════════════════════════════════════════════════════
//  Kopf und Fuß
// ═══════════════════════════════════════════════════════════════════════════

/// Die Kopflinie: dick über der Titelspalte, fein über dem Inhalt.
#let kopflinie(geo, dick, fein, auf: it => it) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: linie-oben * k, {
    set rect(fill: dick, stroke: none)
    auf(rect(width: spalte * k, height: 3pt * k))
  })
  am-anfang(top, m, dx: (spalte + steg) * k, dy: linie-oben * k, {
    set rect(fill: fein, stroke: none)
    auf(rect(width: innen(geo) - (spalte + steg) * k, height: 1pt * k))
  })
}

/// Der größte Faktor bis `f0` hinab, bei dem kein Wort breiter als `b` ist.
/// Erst darunter wird getrennt.
#let wortfaktor(titel, groesse, b, f0: 0.4) = {
  let woerter = plain-text(titel).split(regex("[\s\u{00AD}-]+")).filter(w => w != "")
  if woerter.len() == 0 { return 1.0 }
  let breit = calc.max(..woerter.map(w => measure(text(..font-args(serife), size: groesse, w)).width.pt()))
  calc.max(f0, calc.min(1.0, b.pt() / breit))
}

#let titel-zeilen(titel) = {
  set par(leading: 0.42em, justify: false)
  set text(hyphenate: false)
  titel
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b, titel-zeilen(titel))

/// Jeder Titel steht in derselben Größe am selben Ort. Was in die Spalte nicht
/// passt, bekommt vom Paket die volle Breite (`side` in `theme`).
#let kopf(t, titel, geo, s) = context {
  let k = geo.scale
  if type(t.footer) != function { kopflinie(geo, t.accent, t.ink, auf: it => [#it <ts-slide-title-rule>]) }
  am-anfang(top, margins(geo), dy: titel-oben * k,
    if s.side { block(width: spalte * k, titel-zeilen(titel)) }
    else { ausgewogen(innen(geo), titel-zeilen(titel)) })
}

/// Die Kopflinie gehört zur stehenden Zier: sie bleibt beim Blättern, und eine
/// Folie ohne Titel trägt sie auch. Nimmt das Deck einen der eingebauten Füße
/// (`footer: "none"`), zeichnet sie der Kopf; nimmt es einen eingebauten Kopf
/// (`header: "plain"`), entfällt sie, sonst liefe sie durch dessen Titel.
#let fuss(t, d, geo) = {
  let k = geo.scale
  if type(t.header) == function { kopflinie(geo, t.accent, t.ink, auf: it => [#it <ts-slide-title-rule>]) }
  am-anfang(bottom, margins(geo), dy: -20pt * k, block(width: innen(geo), {
    text(..font-args(serife), 21pt * k, fill: schriftfarbe(t), [#str(d.slide.number) <ts-slide-number>])
    if d.section.title != none {
      h(9pt * k)
      text(15pt * k, fill: t.muted, d.section.title)
    }
  }))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Titelfolie und Abschnitt
// ═══════════════════════════════════════════════════════════════════════════

/// Umschlag: volle Fläche in der Akzentfarbe, der Titel so groß es geht.
#let umschlag(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let hell = auf-akzent(t)
  let rechts = (spalte + steg) * k
  let b = innen(geo) - rechts
  let p = parse-class(kuerzel(t))
  grund(t.accent, "title")
  kopflinie(geo, hell, hell, auf: it => [#it <ts-title-slide-rule>])
  set text(fill: hell)
  am-anfang(top, m, dy: titel-oben * k, block(width: spalte * k, {
    if p.name != none {
      let jahr = if p.year >= 5 and p.year <= 13 {
        [#if p.year >= 11 [Jahrgang] else [Klasse] #p.year]
      }
      stapel(text(..font-args(serife), 25pt * k, p.name), 9pt * k, text(20pt * k, jahr))
    } else if kuerzel(t) != none { text(..font-args(serife), 25pt * k, kuerzel(t)) }
  }))
  am-anfang(bottom, m, dy: -44pt * k, block(width: spalte * k, text(20pt * k, [#{
    set par(leading: 0.5em)
    s.author
    if s.date != none { linebreak(); datum(s.date) }
  } <ts-title-slide-byline>])))
  am-anfang(bottom, m, dx: rechts, dy: -44pt * k, block(width: b,
    eingepasst(geo.height - 120pt * k, b, f => stapel({
      set par(leading: 0.34em, justify: false)
      let g = 72pt * k * f
      text(..font-args(t.title-font), size: g * wortfaktor(s.title, g, b), tracking: -0.012em,
           hyphenate: false, [#s.title <ts-title-slide-title>])
    }, 38pt * k, text(..font-args(serife), 25pt * k, style: "italic", untertitel(s))))))
}

/// Abschnitt: die Titelspalte wird zur Farbfläche und trägt die Nummer.
#let abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let dx = (spalte + steg) * k
  let b = innen(geo) - dx
  grund(t.paper, "section")
  am-anfang(top, none, rect(width: m.left + (spalte + steg / 2) * k, height: geo.height,
                            fill: t.accent, stroke: none))
  am-anfang(top, m, dx: dx, dy: linie-oben * k, {
    set rect(fill: t.ink, stroke: none)
    [#rect(width: b, height: 1pt * k) <ts-section-slide-rule>]
  })
  let n = abschnitt-nr(s)
  if n != none {
    // Zweistellig wird die Nummer kleiner, damit sie in ihrer Fläche bleibt.
    let nummer(g) = text(..font-args(serife), g, fill: auf-akzent(t), number-type: "lining",
                         top-edge: "cap-height", bottom-edge: "baseline", str(n))
    am-anfang(bottom, m, dy: -70pt * k, context {
      let breit = measure(nummer(210pt * k)).width
      nummer(210pt * k * calc.min(1, spalte * k / breit))
    })
  }
  let eltern = s.at("parents", default: ())
  am-anfang(bottom, m, dx: dx, dy: -70pt * k, block(width: b,
    eingepasst(geo.height - 150pt * k, b, f => {
      let g = ebenen-groesse(58pt, s.at("depth", default: 1), k) * f
      set par(leading: 0.36em, justify: false)
      let titel = ausgewogen(b, text(..font-args(t.title-font), g * wortfaktor(s.title, g, b),
        fill: t.title-fill, tracking: -0.01em, bottom-edge: "baseline", hyphenate: false,
        [#s.title <ts-section-slide-title>]))
      if eltern.len() == 0 { titel } else {
        stapel(text(16pt * k, fill: t.muted, [#eltern.join([ · ]) <ts-section-slide-parent>]),
               14pt * k, titel)
      }
    })))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Der Rumpf
// ═══════════════════════════════════════════════════════════════════════════

/// Listen mit Halbgeviertstrich, Ziffern in der Serife, Tabellen nur mit
/// waagrechten Linien, Formeln auf der Kante des Satzspiegels.
#let rumpf(t, inhalt) = {
  let farbe = schriftfarbe(t)
  set par(leading: 0.6em, spacing: 1.05em)
  set strong(delta: 200)
  set list(marker: n => if n == 0 { text(fill: farbe, weight: 600)[–] } else { text(fill: t.muted)[–] },
           body-indent: 0.6em, spacing: 0.85em)
  set enum(spacing: 0.95em)
  // Römische Zahlen brauchen mehr Platz als Ziffern und Buchstaben.
  let roemisch(it) = type(it.numbering) == str and lower(it.numbering).contains("i")
  show enum: it => nummern-liste(it, einzug: if roemisch(it) { 2em } else { 1.35em },
    zweiter-einzug: 1.35em, luft: 0pt,
    z => text(..font-args(serife), fill: farbe, weight: 600, number-type: "lining",
              bottom-edge: "baseline", z))
  show <ts-side-by-side>: spalten-oben
  // Außen bündig mit dem Satzspiegel, oben und unten eine kräftige Linie.
  let strich(x, y) = (top: if y == 0 { 1.6pt + t.ink } else if y == 1 { 1pt + t.ink } else { 1pt + t.border })
  let (vorn, hinten) = if von-rechts() { ("right", "left") } else { ("left", "right") }
  set table(stroke: strich, inset: (x, y) => (
    (vorn): if x == 0 { 0pt } else { 0.8em }, (hinten): 0pt, y: 0.64em))
  show table: set text(number-type: "lining", number-width: "tabular")
  show table: it => {
    let koepfe = it.children.any(c => c.func() == table.header)
    show table.cell.where(y: 0): set text(0.86em) if koepfe
    if it.stroke == strich { block(stroke: (bottom: 1.6pt + t.ink), it) } else { it }
  }
  show math.equation.where(block: true): set align(start)
  show math.equation.where(block: true): set text(1.15em)
  show math.equation.where(block: true): set block(above: 1.35em, below: 1.35em)
  show: mit-einheiten
  show link: it => if type(it.dest) == str {
    underline(stroke: 1.2pt + t.accent, offset: 0.18em, it)
  } else { it }
  show std.heading: it => block(above: 1.3em, below: 0.7em, sticky: true,
    text(..font-args(serife), 1.15em, weight: 700, it.body))
  set raw(theme: code-schema(t.ink, ("comment", kontrastfest(t.muted, t.paper), "italic"),
    ("keyword, storage, constant.language", farbe, "bold"),
    ("string, constant.numeric", farbe.mix((t.ink, 45%)))))
  // Ohne die Ligaturen der Codeschrift: `==` und `=>` sind zwei Zeichen, und wer
  // abschreibt, muss sie so sehen.
  show raw: set text(font: ("Fira Code", "DejaVu Sans Mono"), features: (calt: 0))
  show raw.where(block: true): set text(1em)
  show raw.where(block: true): set par(leading: 0.72em)
  show raw.where(block: true): it => block(width: 100%, inset: (y: 16pt),
    stroke: (top: 1pt + t.ink, bottom: 1pt + t.ink), it)
  inhalt
}

/// Ein oder zwei Sätze allein auf der Folie: groß, in der Titelschrift.
#let vorspann(t, inhalt) = {
  set par(leading: 0.5em, justify: false)
  layout(platz => ausgewogen(platz.width,
    text(..font-args(serife), size: 1.75em, hyphenate: false, inhalt)))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Kästen
// ═══════════════════════════════════════════════════════════════════════════

/// Die Farbe eines Kastens. Was mahnt, ist rot; was nur berichtet, steht in
/// neutralem Grau, damit der Akzent dem Merksatz und dem Ziel gehört.
#let art-farbe(t, k) = kasten-farbe(t, k, farben: (
  warning: callout-colors.danger,
  info: t.muted, notify: t.muted, abstract: t.muted, conclusion: t.muted,
))

/// Die Karte: keine Fläche, eine Linie oben, die Überschrift in der
/// Titelschrift. Ohne Fläche steht der Text auf der Kante des Satzspiegels.
/// Die Nummer steht in der Zeile der Überschrift, in deren Schrift und Größe.
#let karte(t, k) = {
  let farbe = art-farbe(t, k)
  let boden = if type(k.fill) == color { k.fill } else { t.paper }
  kasten("card", width: k.width, radius: sonst(k.radius, 0pt),
    fill: sonst(k.fill, none), stroke: sonst(k.stroke, (top: 1.6pt + farbe)),
    inset: sonst(k.inset, if k.fill in (auto, none) { (x: 0pt, top: 11pt, bottom: 4pt) }
                          else { (x: 16pt, y: 13pt) }),
    {
      if k.title != none or k.number != none {
        block(above: 0pt, below: 0.9em, sticky: true,
          text(1.3em, weight: t.weight, ..font-args(t.title-font), {
            set par(leading: 0.42em, justify: false)
            if k.number != none {
              text(fill: kontrastfest(farbe, boden), number-type: "lining", [#k.number <ts-card-number>])
              if k.title != none { h(0.35em) }
            }
            k.title
          }))
      }
      k.body
    })
}

/// Der Kasten: eine getönte Fläche ohne Rand, die Überschrift kursiv in der
/// Titelschrift und in der Farbe der Art, davor ihr Symbol. Was mahnt, hat dazu
/// einen feinen roten Rand: neben einer roten oder orangen Fachfarbe trennt der
/// Farbton allein es nicht vom Merksatz.
#let hinweis(t, k) = {
  let f = toene(art-farbe(t, k), t.paper, anteil: 10%)
  // Auch ein Titel wie „Achtung“ nennt die Art und bekommt ihr Zeichen.
  let art = if k.icon != none { k.icon } else { k.meaning }
  kasten("callout", width: k.width, radius: sonst(k.radius, 0pt),
    fill: sonst(k.fill, f.flaeche),
    stroke: sonst(k.stroke, if art in ("warning", "danger", "error") { 1.2pt + f.schrift }),
    inset: sonst(k.inset, (x: 18pt, y: 13pt)),
    {
      if k.title != none {
        block(above: 0pt, below: 0.7em, sticky: true,
          text(1.05em, style: "italic", fill: f.schrift, ..font-args(t.title-font),
            if art != none and art in callout-colors {
              marken-zeile(callout-symbol(art, f.schrift, size: 0.82em), k.title, abstand: 0.42em)
            } else { k.title }))
      }
      k.body
    })
}

#let thema = theme(
  paper: rgb("#fcfcfc"), ink: rgb("#17191c"), strong: rgb("#17191c"),
  accent: rgb("#0f6350"), muted: rgb("#5b6068"), surface: rgb("#f1f2f3"),
  border: rgb("#aeb3b9"),
  font: grotesk, title-font: serife, size: 24pt, title-size: 32pt,
  weight: "bold", tracking: -0.2pt,
  title-fill: p => p.ink, back-fill: p => kontrastfest(p.accent, p.paper),
  header: kopf, footer: fuss, progress: "none",
  band-height: titel-oben + 40pt, head-gap: 24pt, foot-gap: 50pt,
  side: (width: spalte, gap: steg), body-position: 40pt, lead: vorspann,
  foot-cover: true,
  title-slide: umschlag, section: abschnitt,
  setup: rumpf, card: karte, callout: hinweis,
  subject-accent: true, math-font: ("STIX Two Math", "New Computer Modern Math"),
  derive: p => (accent: akzent(p)), derive-inverted: true,
)
