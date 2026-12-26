// Das allgemeine Theme `default`: nüchtern, Linien statt Flächen, Graustufen
// und eine Fachfarbe.
//
// Das eine Motiv ist die Linie mit kräftigem Anfang: dünn und grau über den
// ganzen Satzspiegel, die ersten Zentimeter stark in der Fachfarbe. Sie trägt
// auf jeder Folie den Fuß, auf der Titelfolie die Zeile mit Autor und Datum,
// und jede Karte beginnt mit ihr. Nur die Abschnittsfolie ist eine Fläche.
//
// `looks.typ` liest hier `thema`; der Kopf nennt ein `title-inset`, ein
// `kopf-satz` braucht es darum nicht. Gemeinsame Helfer stehen in `helfer.typ`.

#import "../config.typ": margins
#import "../themes.typ": (datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                          theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "helfer.typ": *

// ═══════════════════════════════════════════════════════════════════════════
//  Farben und die Linie
// ═══════════════════════════════════════════════════════════════════════════

/// Länge und Stärke des kräftigen Anfangs.
#let marke-b = 58pt
#let marke-h = 5pt

#let ist-hell(farbe) = contrast(farbe, black) > contrast(farbe, white)

/// Das Grau der dünnen Linien, auf jeder Palette noch zu sehen.
#let haarlinie(t) = kontrastfest(t.border, t.paper, ziel: 2.2)

/// `farbe` als Schrift auf `boden`. Eine, die auf hellem Grund kaum zu sehen
/// ist (Gelb), würde beim Abdunkeln oliv; dort steht die Schrift in Tinte, und
/// die Farbe bleibt den Linien.
#let als-schrift(t, farbe, boden) = {
  if ist-hell(boden) and contrast(farbe, boden) < 2.4 { t.ink } else { kontrastfest(farbe, boden) }
}

/// `farbe` als Linie oder Marke: auf dunklem Grund wird sie so hell, dass sie
/// zu sehen ist, auf hellem bleibt sie, wie das Deck sie nennt.
#let als-linie(t, farbe) = if ist-hell(t.paper) { farbe } else { kontrastfest(farbe, t.paper, ziel: 3) }

/// Grund und Schrift der Abschnittsfolie: Weiß auf der Fachfarbe, auf einer
/// hellen dunkle Schrift.
#let abschnitts-farben(p) = if contrast(p.accent, white) < 3 {
  (grund: p.accent, schrift: rgb("#15181c"))
} else { (grund: kontrastfest(p.accent, white), schrift: white) }

/// Die Linie mit kräftigem Anfang, `dy` über der unteren Kante der Folie. Der
/// Anfang sitzt auf der dünnen Linie, beide teilen die Unterkante.
/// `auf` legt die Marke der Folie an beide Stücke; ihre Farbe kommt aus einer
/// `set`-Regel, damit eine Regel des Decks auf die Marke sie erreicht.
#let linie(geo, dy, farbe, duenn, auf: it => it) = {
  let k = geo.scale
  let m = margins(geo)
  let strich(b, h, f) = am-anfang(bottom, m, dy: -dy * k, {
    set rect(fill: f, stroke: none, radius: 0pt, inset: 0pt, outset: 0pt)
    auf(rect(width: b, height: h * k))
  })
  strich(innen(geo), 1.2pt, duenn)
  strich(marke-b * k, marke-h, farbe)
}

// ═══════════════════════════════════════════════════════════════════════════
//  Der Rumpf
// ═══════════════════════════════════════════════════════════════════════════

/// Das Listenzeichen: ein kurzer Strich, auf der ersten Ebene kräftig in der
/// Fachfarbe, darunter dünner und grau, jede Ebene kürzer. Eine Versalhöhe hoch
/// wie die Zeile, die Tinte auf halber Höhe der Kleinbuchstaben.
#let strich(t, ebene) = {
  let (b, h, dy) = ((0.55em, 0.14em, -0.2em), (0.45em, 0.08em, -0.22em),
                    (0.3em, 0.08em, -0.22em)).at(calc.min(ebene, 2))
  box(width: 0.55em, height: 0.68em, place(bottom + start, dy: dy,
    std.block(width: b, height: h, inset: 0pt, stroke: none, radius: 0pt,
              fill: if ebene == 0 { t.accent } else { t.muted })))
}

/// Eine Nummer als kräftige Ziffer in der Fachfarbe.
#let ziffer(t, z) = text(weight: 700, fill: als-schrift(t, t.accent, t.paper), number-width: "tabular", z)

/// Punkte untereinander, jeder mit seiner Marke in der ersten Zeile.
#let punkte(kinder, einzug, luft, marke) = std.block(width: 100%, fill: none, stroke: none, inset: 0pt, {
  for (i, p) in kinder.enumerate() {
    if i > 0 { v(luft) }
    mit-marke(marke(i), einzug, p.body)
  }
})

/// Luft zwischen Punkten: was das Deck sagt, sonst außen die des Themes und
/// innen etwas weniger.
#let luft-liste = 0.95em
#let luft-nummern = 1.05em
#let punkt-luft(it, thema, ebene) = {
  if it.spacing not in (auto, thema) { it.spacing } else if ebene == 0 { thema } else { 0.85em }
}

/// Der Einzug ist fest, solange das Zeichen hineinpasst; ein breites des Decks
/// (ein Pfeil) macht ihn weiter.
#let liste(t, it, ebene) = context {
  let zeichen = if type(it.marker) == array { it.marker.at(calc.rem(ebene, it.marker.len())) }
                else if type(it.marker) == function { (it.marker)(ebene) } else { it.marker }
  show list: tief => liste(t, tief, ebene + 1)
  let einzug = calc.max((if ebene == 0 { 1.05em } else { 0.85em }).to-absolute(),
                        measure(zeichen).width + 0.3em.to-absolute())
  punkte(it.children, einzug, punkt-luft(it, luft-liste, ebene), _ => zeichen)
}

/// Die eigene Nummerierung nur, wo das Deck keine nennt (`"1."`): 1, 2, 3 ohne
/// Punkt, darunter a, b, c. Der Einzug richtet sich nach der breitesten Nummer.
#let nummern(t, it, ebene) = context {
  let nrn = listennummern(it, it.children)
  let muster = if it.numbering != "1." { it.numbering } else { ("1", "a", "i").at(calc.min(ebene, 2)) }
  let zeichen(i) = {
    let z = numbering(muster, nrn.at(i).nr)
    if type(z) == str { ziffer(t, z) } else { z }
  }
  let einzug = calc.max((if ebene == 0 { 1.35em } else { 1.15em }).to-absolute(),
    ..range(it.children.len()).map(i => measure(zeichen(i)).width + 0.6em.to-absolute()))
  show enum: tief => nummern(t, tief, ebene + 1)
  punkte(it.children, einzug, punkt-luft(it, luft-nummern, ebene), zeichen)
}

/// Die Farben für Code: die Fachfarbe für Schlüsselwörter und Zahlen, sonst Grau.
#let code-thema(t) = {
  let hell = als-schrift(t, t.accent, t.surface)
  code-schema(t.ink,
    ("comment", kontrastfest(t.muted, t.surface)),
    ("keyword, storage, constant.language", hell, "bold"),
    ("constant.numeric, constant.character", hell),
    ("string", kontrastfest(color.mix((hell, 55%), (t.ink, 45%)), t.surface)),
    ("entity.name", t.ink, "bold"))
}

/// Listen, Tabellen, Code und Zwischenüberschriften. Was das Deck vor
/// `presentation` selbst gesetzt hat (Zeichen, Tabellenlinien, Codefarben),
/// bleibt; der Kontext dafür ist da, `present.typ` ruft mit einem auf.
#let rumpf(t, inhalt) = {
  let eigene-zeichen = list.marker != ([•], [‣], [–])
  // Über `repr`: die Vorgabe ist von keinem hingeschriebenen Strich gleich.
  let eigene-linien = repr(table.stroke) != "1pt + black"
  let eigener-einzug = table.inset != 0% + 5pt
  let verweis = als-schrift(t, t.accent, t.paper)

  set par(leading: 0.62em, spacing: 0.98em)
  set strong(delta: 200)
  // Unterstrichen nur, wo die Farbe den Verweis nicht zeigen kann, und nicht im
  // Inhaltsverzeichnis.
  show link: it => {
    set text(fill: verweis)
    if verweis == t.ink and type(it.dest) == str { underline(stroke: 0.08em + t.accent, offset: 0.16em, it) } else { it }
  }

  set list(spacing: luft-liste)
  set list(marker: range(3).map(e => strich(t, e))) if not eigene-zeichen
  set enum(spacing: luft-nummern)
  show list: it => liste(t, it, 0)
  show enum: it => nummern(t, it, 0)
  show terms: set terms(separator: h(0.8em))

  // Tabellen: kräftige Linie oben, eine unter dem Kopf, Haarlinien zwischen
  // den Zeilen, keine Senkrechten.
  set table(inset: (x: 0.55em, y: 0.66em)) if not eigener-einzug
  set table(stroke: (_, y) => (
    top: if y == 0 { 0.11em + t.ink },
    bottom: if y == 0 { 0.055em + t.ink } else { 0.04em + haarlinie(t) },
  )) if not eigene-linien
  show table: it => {
    set text(number-width: "tabular")
    // `*Kopf*` und ein Kopf ohne Sternchen sehen gleich aus.
    show table.header: set text(weight: 600)
    show table.header: set strong(delta: 0)
    it
  }
  show <ts-side-by-side>: spalten-oben

  // Code: Fläche in Grau, Zeilennummern, sobald es mehr als eine Zeile ist.
  set raw(theme: code-thema(t)) if raw.theme == auto
  // Ohne die Ligaturen der Codeschrift: `==` und `=>` sind zwei Zeichen, und wer
  // abschreibt, muss sie so sehen.
  show raw: set text(font: ("Fira Code", "DejaVu Sans Mono"), size: 1.1em, features: (calt: 0))
  // `highlight` und kein Kasten: langer Code bricht mit der Zeile um.
  show raw.where(block: false): it => highlight(fill: t.surface, extent: 0.1em,
    top-edge: 0.92em, bottom-edge: -0.26em, it)
  show raw.where(block: true): it => {
    set par(leading: 0.75em)
    show raw.line: z => if z.count < 2 { z.body } else {
      box(width: 2em, text(fill: kontrastfest(t.muted, t.surface), number-width: "tabular", str(z.number)))
      z.body
    }
    std.block(width: 100%, fill: t.surface, inset: (x: 0.9em, y: 1.1em), it)
  }

  show std.heading: it => std.block(above: 1.35em, below: 0.7em, sticky: true,
    text(1.08em, weight: 700, fill: t.ink, it.body))
  show math.equation.where(block: true): set text(1.16em)
  show math.equation.where(block: true): set std.block(above: 1.1em, below: 1.1em)
  show figure.caption: set text(0.8em, fill: t.muted)
  show quote.where(block: true): set text(1.15em, weight: 500)
  mit-einheiten(inhalt)
}

/// Ein, zwei Sätze allein auf der Folie: groß.
#let vorspann(t, inhalt) = {
  set par(leading: 0.5em, spacing: 0.9em)
  text(1.55em, inhalt)
}

// ═══════════════════════════════════════════════════════════════════════════
//  Karte und Hinweis
// ═══════════════════════════════════════════════════════════════════════════

/// Die Farbe eines Kastens. Achtung ist rot. Was nur mitteilt, bleibt grau,
/// damit neben dem Merksatz nicht vier weitere Arten in der Fachfarbe stehen.
/// Neben einer roten oder orangen Fachfarbe ist Achtung Warngelb.
#let art-farbe(t, k) = kasten-farbe(t, k, farben: if nahe-rot(t.accent) {
  (warning: warngelb, danger: warngelb, error: warngelb)
} else { (warning: callout-colors.danger) } + (info: t.muted, notify: t.muted, abstract: t.muted))

#let kasten-luft = (x: 0.8em, top: 0.75em, bottom: 0.82em)

/// Eine Karte: dünner grauer Rahmen, oben links kräftig in der Farbe
/// angefangen, der Titel in Tinte. Die Nummer steht in der ersten Zeile, vor
/// dem Titel oder, wenn es keinen gibt, vor dem Text.
#let karte(t, k) = {
  let farbe = art-farbe(t, k)
  let flaeche = sonst(k.fill, t.paper)
  let boden = if type(flaeche) == color { flaeche } else { t.paper }
  let vorn(it) = if k.number == none { it } else {
    let nr = text(weight: 700, number-width: "tabular", fill: als-schrift(t, farbe, boden),
                  [#str(k.number) <ts-card-number>])
    context mit-marke([#nr <ts-card-disc>],
      calc.max(1.15em.to-absolute(), measure(nr).width + 0.5em.to-absolute()), it)
  }
  let ecke = if type(k.radius) == length { k.radius } else { 0pt }
  kasten("card", width: k.width, fill: flaeche, radius: sonst(k.radius, 0pt), rand: 0.45pt,
    stroke: sonst(k.stroke, 0.9pt + haarlinie(t)), inset: sonst(k.inset, kasten-luft),
    zier: place(top + start, pad(x: ecke, std.block(width: 2em, height: 0.22em, stroke: none,
                                                   radius: 0pt, fill: als-linie(t, farbe)))),
    if k.title == none { vorn(k.body) } else {
      block(above: 0pt, below: 0.72em, sticky: true, text(weight: 600, fill: t.ink, vorn(k.title)))
      k.body
    })
}

/// Ein Hinweis: kräftiger Rahmen ringsum, Zeichen und Titel in der Farbe der
/// Art. Das Zeichen kommt auch, wenn nur der Titel die Art nennt, damit
/// `title: [Achtung]` und `kind: "warning"` gleich aussehen und die Arten nicht
/// allein an der Farbe hängen.
#let hinweis(t, k) = {
  let farbe = art-farbe(t, k)
  let schrift = als-schrift(t, farbe, t.paper)
  let art = if k.icon != none { k.icon } else if k.meaning != none and k.meaning in callout-colors { k.meaning }
  // Ein gelber Rahmen allein ist auf Weiß zu schwach, darum dort mit Fläche.
  let grund = if farbe == warngelb and ist-hell(t.paper) {
    color.mix((farbe, 26%), (t.paper, 74%), space: rgb)
  } else { t.paper }
  kasten("callout", width: k.width, fill: sonst(k.fill, grund), radius: sonst(k.radius, 0pt),
    rand: 1.3pt, stroke: sonst(k.stroke, 2.6pt + als-linie(t, farbe)), inset: sonst(k.inset, kasten-luft),
    {
      if k.title != none {
        let titel = text(weight: 700, fill: schrift, k.title)
        block(above: 0pt, below: 0.72em, sticky: true, if art == none { titel } else {
          marken-zeile(callout-symbol(art, schrift, size: 0.92em), titel, abstand: 0.4em)
        })
      }
      k.body
    })
}

// ═══════════════════════════════════════════════════════════════════════════
//  Kopf und Fuß
// ═══════════════════════════════════════════════════════════════════════════

#let kopf-dy = 27pt
/// Höhe der Fußlinie über der Unterkante.
#let fuss-dy = 33pt

#let kopf(t, titel, geo, s) = am-anfang(top, margins(geo), dy: kopf-dy * geo.scale,
  block(width: innen(geo), {
    set par(leading: 0.42em)
    let zeile = mit-einheiten(titel)
    // Auf einem Bild bis an die Kante steht der Titel auf Papier: Der Kopf hat
    // keine Fläche, und dunkle Schrift läge sonst auf irgendeinem Grau.
    if s.at("bleed", default: none) == none { zeile } else {
      block(fill: t.paper, stroke: none, radius: 0pt, inset: 0pt,
            outset: (x: 9pt * geo.scale, y: 9pt * geo.scale), zeile)
    }
  }))

/// Eine Zeile im Fuß, nach Versalhöhe gesetzt.
#let fusszeile(groesse, body, ..stil) = text(size: groesse, ..stil,
  top-edge: "cap-height", bottom-edge: "baseline", body)

#let fuss(t, d, geo) = {
  let k = geo.scale
  let m = margins(geo)
  linie(geo, fuss-dy, als-linie(t, t.accent), haarlinie(t), auf: it => [#it <ts-slide-footer-rule>])
  let klasse = kuerzel(t)
  // Der Abschnitt weicht der Nummer: Was nicht in die Zeile passt, fällt weg.
  if d.section.title != none {
    am-anfang(bottom, m, dy: -12.5pt * k, context {
      let z = fusszeile(14.5pt * k, fill: t.muted, d.section.title)
      if measure(z).width < innen(geo) * 0.76 { z }
    })
  }
  am-ende(bottom, m, dy: -12.5pt * k, fusszeile(14.5pt * k, fill: t.muted, {
    if klasse != none { klasse; h(14pt * k) }
    text(18pt * k, weight: 700, fill: t.ink, number-width: "tabular", [#str(d.slide.number) <ts-slide-number>])
  }))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Titel und Abschnitt
// ═══════════════════════════════════════════════════════════════════════════

/// Höhe der Linie auf beiden Folien; darüber der Titel, darunter die Zeile.
#let titel-dy = 72pt

/// Ein großer Titel in ausgewogenen Zeilen. `satz(f)` setzt ihn in f-facher
/// Größe; ein einzelnes Wort, das breiter ist als der Satzspiegel, macht ihn
/// so viel kleiner, dass es hineinpasst.
#let grosser-titel(titel, breite, satz) = context {
  let wort = calc.max(0pt, ..plain-text(titel).split(regex("[\\s\\-–]+")).map(w => measure(satz(w, 1)).width))
  let f = if wort > breite { breite / wort * 0.99 } else { 1 }
  ausgewogen(breite, satz(titel, f))
}

#let titelfolie(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let klasse = kuerzel(t)
  let kopf-hoch = if klasse == none { 30pt } else { 74pt }
  if klasse != none {
    am-anfang(top, m, dy: 34pt * k, fusszeile(26pt * k, {
      text(weight: 700, fill: als-schrift(t, t.accent, t.paper), klasse)
      let zeile = subject-line(klasse)
      if zeile != none { h(16pt * k); text(17pt * k, fill: t.muted, zeile) }
    }))
  }
  am-anfang(bottom, m, dy: -(titel-dy + 34pt) * k, block(width: innen(geo), eingepasst(
    geo.height - (titel-dy + 34pt + kopf-hoch) * k, innen(geo), f => {
      set par(leading: 0.36em, spacing: 0pt)
      grosser-titel(s.title, innen(geo), (c, g) => text(..font-args(t.title-font), 74pt * k * f * g,
        weight: 700, fill: t.ink, tracking: -0.02em, hyphenate: false, bottom-edge: "baseline",
        [#c <ts-title-slide-title>]))
      if s.subtitle != none {
        block(above: 44pt * k * f, below: 0pt, {
          set par(leading: 0.5em)
          text(26pt * k, fill: t.muted, top-edge: "cap-height", bottom-edge: "baseline",
               [#s.subtitle <ts-title-slide-subtitle>])
        })
      }
    })))
  linie(geo, titel-dy, als-linie(t, t.accent), haarlinie(t), auf: it => [#it <ts-title-slide-rule>])
  // Die Marke sitzt innen, unter der Farbe: außen käme eine Regel des Decks
  // gegen sie nicht an.
  am-anfang(bottom, m, dy: -(titel-dy - 34pt) * k, fusszeile(18pt * k, {
    if s.author != none { text(weight: 600, fill: t.ink, [#s.author <ts-title-slide-byline>]) }
    if s.author != none and s.date != none { h(22pt * k) }
    if s.date != none { text(fill: t.muted, [#datum(s.date) <ts-title-slide-byline>]) }
  }))
}

/// Abschnitt: die eine Folie ganz in der Fachfarbe. Nummer so schwer und
/// größer als der Titel, darunter dieselbe Linie wie auf der Titelfolie.
#let abschnittsfolie(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let f = abschnitts-farben(t)
  grund(f.grund, "section")
  let d = s.at("depth", default: 1)
  let eltern = s.at("parents", default: ())
  // Eine Nummer nur, wenn der Titel nicht schon eine trägt.
  let n = if s.at("section-numbering", default: none) == none { abschnitt-nr(s) }
  linie(geo, titel-dy, f.schrift, color.mix((f.schrift, 50%), (f.grund, 50%)),
        auf: it => [#it <ts-section-slide-rule>])
  if eltern.len() > 0 {
    am-anfang(top, m, dy: 38pt * k, block(width: innen(geo),
      text(20pt * k, fill: f.schrift, [#eltern.join([ · ]) <ts-section-slide-parent>])))
  }
  am-anfang(bottom, m, dy: -(titel-dy + 34pt) * k, block(width: innen(geo), eingepasst(
    geo.height - (titel-dy + 34pt + if eltern.len() > 0 { 80pt } else { 30pt }) * k, innen(geo), g => {
      if n != none {
        block(above: 0pt, below: 40pt * k * g, text(..font-args(t.title-font),
          ebenen-groesse(112pt, d, k) * g, weight: 700, fill: f.schrift, top-edge: "cap-height",
          bottom-edge: "baseline", str(n)))
      }
      set par(leading: 0.38em)
      grosser-titel(s.title, innen(geo), (c, h) => text(..font-args(t.title-font),
        ebenen-groesse(60pt, d, k) * g * h, weight: 700, fill: f.schrift, tracking: -0.02em,
        hyphenate: false, top-edge: "cap-height", bottom-edge: "baseline",
        [#c <ts-section-slide-title>]))
    })))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Das Theme
// ═══════════════════════════════════════════════════════════════════════════

#let thema = theme(
  paper: white, ink: rgb("#15181c"), strong: rgb("#15181c"), muted: rgb("#565d66"),
  surface: rgb("#e9ecef"), border: rgb("#a3abb4"),
  // Petrol, solange keine Klasse eine Fachfarbe mitbringt.
  accent: rgb("#0b6478"), subject-accent: true,
  // Auf dunklem Grund (umgekehrte Folie, dunkle Palette) so hell, dass die
  // Farbe auch als Schrift zu lesen ist.
  derive: p => if ist-hell(p.paper) { (:) } else { (accent: kontrastfest(p.accent, p.paper)) },
  derive-inverted: true,
  font: ("Fira Sans", "Source Sans 3", "Noto Sans", "Arial", "Libertinus Serif"),
  math-font: ("Fira Math", "New Computer Modern Math"),
  size: 22pt, title-size: 38pt, weight: 700, tracking: -0.4pt, title-fill: p => p.ink,
  header: kopf, title-inset: 0pt, band-height: kopf-dy + 38pt * 0.72, head-gap: 15pt,
  footer: fuss, foot-gap: fuss-dy + 18pt, foot-cover: true, progress: "none",
  title-slide: titelfolie, section: abschnittsfolie, back-fill: p => abschnitts-farben(p).schrift,
  setup: rumpf, card: karte, callout: hinweis, body-position: 48pt, lead: vorspann,
)
