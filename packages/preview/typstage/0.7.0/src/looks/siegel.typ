// Das Unterrichts-Theme `siegel`.
//
// Gehört zum gleichnamigen Theme des Pakets `arbeitsblatt`; dessen Blatt ist
// der Maßstab. `looks.typ` liest hier zwei Namen: `thema` und `kopf-satz`.
// Gemeinsame Bausteine stehen in `gemein.typ`.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende, von-rechts
#import "gemein.typ": *
#import "helfer.typ": ausgewogen

// ═══════════════════════════════════════════════════════════════════════════
//  siegel: Pergament, Siegelrot, Chiffrierscheibe, Wachssiegel als Marken
// ═══════════════════════════════════════════════════════════════════════════

// Das Rot gehört zum Bild wie das Pergament: `siegel` nimmt die Fachfarbe aus
// `class` darum nicht. Ein ausdrückliches `accent:` färbt Siegel und Linien um.
#let siegel-rot = rgb("#8f1d1d")
#let siegel-tinte = rgb("#2b2017")
#let siegel-pergament = rgb("#f7f0e0")
#let siegel-schrift = "Big Caslon"
#let siegel-maschine = "American Typewriter"
#let siegel-abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

/// Ein Text in Caesar-Verschlüsselung: Großbuchstaben, um `n` verschoben.
/// Was kein Buchstabe von A bis Z ist (Umlaute, Ziffern, Zeichen), bleibt.
/// `none`, wo es nichts zu verschieben gibt, etwa bei arabischer Schrift.
#let caesar(s, n: 3) = if s != none and upper(s).contains(regex("[A-Z]")) {
  upper(s).clusters().map(c => {
    let i = siegel-abc.position(c)
    if i == none { c } else { siegel-abc.at(calc.rem(i + n, 26)) }
  }).join()
}

/// Ein Wachssiegel: unregelmäßiger Rand, eingeprägter Ring, die Beschriftung
/// in Pergament. Die Form ist fest (kein Zufall), damit jede Nummer gleich
/// aussieht und der Bau gleich bleibt.
/// Die Ziffern stehen in der Schreibmaschine: die Eins der Big Caslon ist
/// eine Mediävalziffer und von einem I kaum zu unterscheiden.
/// `schrift` ist ihre Größe im Verhältnis zu `size`, das Siegel misst 2,3 `size`,
/// `ring` ist der Halbmesser des eingeprägten Rings.
#let wachssiegel(body, t, size: 12pt, font: siegel-maschine, schrift: 0.9, weight: 400, ring: 0.8) = context {
  let e = size.to-absolute()
  let innen = t.accent.darken(10%)
  box(width: 2.3 * e, height: 2.3 * e, {
    let r = 1.04 * e
    let c = 1.15 * e
    place(top + left, polygon(fill: t.accent, stroke: none, ..range(40).map(i => {
      let w = i / 40 * 360deg
      let f = 1 + 0.05 * calc.sin(i * 2.7) + 0.03 * calc.sin(i * 5.3 + 1.2)
      (c + r * f * calc.cos(w), c + r * f * calc.sin(w))
    })))
    place(center + horizon, circle(radius: ring * e, fill: innen,
                                   stroke: 0.07 * e + t.accent.lighten(22%)))
    place(center + horizon, text(font: font, size: e * schrift, weight: weight, tracking: 0pt,
      fill: lesbar(innen, siegel-pergament, siegel-tinte),
      top-edge: "cap-height", bottom-edge: "baseline", body))
  })
}

/// Das Siegel als Nummer, in der Textzeile und im Fuß: große fette Ziffern,
/// der Ring dafür nah am Rand.
#let siegel-nummer(n, t, size: 0.72em) = wachssiegel(str(n), t, size: size, ring: 0.87,
  schrift: (1.3, 1.08, 0.78).at(calc.min(str(n).len(), 3) - 1), weight: 700)

/// Die Raute des Blatts, ein auf die Spitze gestelltes Quadrat.
#let raute(g, ..a) = box(width: g, height: g, place(center + horizon,
  rotate(45deg, rect(width: g * 0.71, height: g * 0.71, radius: 0pt, ..a))))

/// Eine Chiffrierscheibe nach Alberti: außen das Klartextalphabet, innen das
/// Geheimalphabet, um `v` Stellen gedreht (Caesar). `farbe` zeichnet Ringe
/// und äußere Buchstaben, `innen` die inneren.
#let chiffrierscheibe(r, k, farbe, innen, v: 3) = box(width: 2 * r, height: 2 * r, {
  let abc = siegel-abc.clusters()
  let ring(q, st) = place(center + horizon, circle(radius: r * q, stroke: st))
  ring(1, 1.1pt * k + farbe)
  ring(0.83, 0.6pt * k + farbe)
  ring(0.66, 1.1pt * k + farbe)
  ring(0.5, 0.6pt * k + farbe)
  let punkt(q, w) = (r + r * q * calc.cos(w), r + r * q * calc.sin(w))
  for (i, b) in abc.enumerate() {
    let w = i / 26 * 360deg - 90deg
    let g = w + 180deg / 26
    place(top + left, line(start: punkt(0.66, g), end: punkt(1, g), stroke: 0.5pt * k + farbe))
    for (q, z, f, s) in ((0.915, b, farbe, 0.115), (0.745, abc.at(calc.rem(i + v, 26)), innen, 0.1)) {
      let (x, y) = punkt(q, w)
      place(center + horizon, dx: x - r, dy: y - r, rotate(w + 90deg,
        text(font: siegel-maschine, r * s, fill: f, top-edge: "bounds", bottom-edge: "bounds", z)))
    }
  }
})

/// `lesefarbe` mit etwas höherer Grenze, für das getönte Papier und die Fläche.
#let siegel-schriftfarbe = lesefarbe.with(grenze: 2.4)

/// Farbe für Linien, Rauten und Rahmen: auf dunklem Papier heller, bis sie
/// sich mit 3:1 abhebt. Auf hellem bleibt sie, auch ein gelbes `accent:`.
#let sicht(farbe, t) = if contrast(white, t.paper) > contrast(black, t.paper) {
  ton(farbe, t.paper, ziel: 3.2)
} else { farbe }

/// Die Linie unter dem Titel: eine Raute in Siegelrot, darauf eine kräftige
/// und eine feine Linie wie im alten Buchdruck.
#let siegel-linie(t, k, farbe: auto) = grid(columns: (auto, 1fr), column-gutter: 6pt * k,
  align: horizon,
  rotate(45deg, rect(width: 5.5pt * k, height: 5.5pt * k, fill: sicht(t.accent, t))),
  stack(spacing: 2.2pt * k,
    line(length: 100%, stroke: 1.1pt * k + if farbe == auto { t.ink } else { farbe }),
    line(length: 100%, stroke: 0.4pt * k + if farbe == auto { t.ink } else { farbe })))

/// Big Caslon kennt nur Mediävalziffern, eine 1 sieht darin aus wie ein I und
/// eine 0 wie ein o. In Titeln stehen Zahlen darum in der Grundschrift.
#let siegel-ziffern(body) = {
  show regex("[0-9]+"): set text(font: "Iowan Old Style", size: 0.92em, weight: 400,
    // Nach Umriss: sonst höbe die Versalhöhe der Iowan die ganze Zeile an.
    top-edge: "bounds")
  // In einer Formel gilt deren Schrift.
  show math.equation: it => context {
    let schrift = text.font
    show regex("[0-9]+"): set text(font: schrift, size: 1em / 0.92, top-edge: "cap-height")
    it
  }
  body
}

#let siegel-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: 23pt * k, block(width: innen(geo), {
    block(below: 13pt * k, siegel-ziffern(titel))
    siegel-linie(t, k)
  }))
}

#let siegel-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -7pt * k,
    [#siegel-nummer(d.slide.number, t, size: 13.5pt * k) <ts-slide-number>])
}

/// Eine Zeile Geheimtext: so viele ganze Wörter, wie in `breite` passen. Er
/// ist Schmuck; über zwei Zeilen sähe er aus wie etwas, das man lesen soll.
#let geheimzeile(worte, breite, satz) = context {
  let w = worte.split(" ")
  while w.len() > 1 and measure(satz(w.join(" "))).width > breite { let _ = w.pop() }
  satz(w.join(" "))
}

#let siegel-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Am Zeilenende die Scheibe, in ihrer Mitte das Kürzel als Siegel.
  let r = 142pt * k
  am-ende(horizon, m, dx: -10pt * k, {
    chiffrierscheibe(r, k, t.ink.transparentize(62%), siegel-schriftfarbe(t, t.accent, t.paper).transparentize(25%))
    // Ins Siegel passt nur das Fach; die Klasse steht in der Zeile über dem Titel.
    let fach = parse-class(kuerzel(t)).subject
    let marke = if fach != none { fach } else { kuerzel(t) }
    if marke != none {
      place(center + horizon, wachssiegel(marke, t, size: 31pt * k, font: siegel-schrift))
    }
  })
  let zeile = subject-line(kuerzel(t))
  let geheim = caesar(klartext(s.title))
  let b = innen(geo) - 2 * r - 20pt * k
  let teile(f) = {
  let teile = ()
  if zeile != none {
    teile += (text(font: siegel-maschine, 16.5pt * k, tracking: 0.1em, fill: siegel-schriftfarbe(t, t.accent, t.paper),
                   upper(zeile)), 25pt * k)
  }
  teile += (
    { set par(leading: 0.4em)
      text(..font-args(t.title-font), 50pt * k * f, weight: 700, fill: t.ink,
           context ausgewogen(genau: true, b, siegel-ziffern[#s.title <ts-title-slide-title>])) }, 20pt * k,
    siegel-linie(t, k), 20pt * k,
    text(24pt * k, style: "italic", fill: t.muted, untertitel(s)),
  )
  if geheim != none {
    teile += (20pt * k, geheimzeile(geheim, b,
      w => text(font: siegel-maschine, 13pt * k, tracking: 0.3em, fill: t.muted, w)))
  }
  teile
  }
  am-anfang(horizon, m, dy: -14pt * k, block(width: b, eingepasst(
    geo.height - 2 * titel-fuss(geo), b, f => stapel(..teile(f)))))
  am-anfang(bottom, m, dy: -m.bottom,
    text(font: siegel-maschine, 17pt * k, fill: t.muted, unterzeile(s)))
}

/// Das Sandbraun der Tabellen und Zettelränder; folgt einer eigenen Palette.
#let siegel-sand(t) = color.mix((t.border, 70%), (t.muted, 30%), space: rgb)

/// Eine Marke am Zeilenanfang neben einem schon eingerückten Text, auf der Versalhöhe
/// seiner ersten Zeile.
#let marken-zeile-vorn(zeichen, ein, body) = context block(above: 0pt, below: 0pt, {
  let versal = measure({ set text(top-edge: "bounds", bottom-edge: "baseline"); body }).height
  place(top + start, dx: if von-rechts() { ein } else { -ein }, dy: (versal - measure(zeichen).height) / 2, zeichen)
  body
})

/// Grund und Schrift der Abschnittsfolie. Der dunkle Grund ist die Tinte des
/// Decks; auf dunklem Papier dessen eigene Farbe, einen Ton wärmer.
#let abschnitts-farben(t) = if contrast(white, t.paper) > contrast(black, t.paper) {
  (color.mix((t.paper, 84%), (t.accent, 16%), space: rgb), t.ink)
} else { (t.ink, t.paper) }

/// Der Akzent als kleine Schrift auf diesem Grund.
#let abschnitts-akzent(t) = ton(t.accent.lighten(45%), abschnitts-farben(t).first())

#let siegel-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let (flaeche, hell) = abschnitts-farben(t)
  grund(flaeche, "section")
  // Die Scheibe ganz leise, zum Teil über den Rand hinaus.
  let r = 210pt * k
  am-ende(horizon, none, dx: -r * 0.68,
    chiffrierscheibe(r, k, hell.transparentize(80%), t.accent.lighten(30%).transparentize(45%)))
  let n = abschnitt-nr(s)
  let geheim = caesar(klartext(s.title))
  let zeichen = if n != none { siegel-nummer(n, t, size: 33pt * k) } else {
    wachssiegel(raute(0.7em, fill: siegel-pergament), t, size: 33pt * k)
  }
  // Der Text rückt um Siegel und Abstand ein; auf der Mitte steht der Titel.
  let ein = 33pt * 2.3 * k + 26pt * k
  let seite = if von-rechts() { "right" } else { "left" }
  am-anfang(horizon, m, block(width: innen(geo) - 250pt * k, inset: ((seite): ein), {
    set par(leading: 0.42em, justify: false)
    marken-zeile-vorn(zeichen, ein,
      text(..font-args(t.title-font), ebenen-groesse(48pt, s.at("depth", default: 1), k),
           weight: 700, fill: hell, siegel-ziffern[#s.title <ts-section-slide-title>]))
    v(20pt * k, weak: true)
    siegel-linie(t + (paper: flaeche), k, farbe: hell.transparentize(45%))
    if geheim != none {
      v(17pt * k, weak: true)
      geheimzeile(geheim, innen(geo) - 250pt * k - ein, w => text(font: siegel-maschine, 14pt * k,
        tracking: 0.3em, fill: abschnitts-akzent(t), w))
    }
  }))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Das Papier der Kästen, Tabellenköpfe und Zettel.
#let zettel(t) = t.surface

/// Rauten als Listenzeichen, Wachssiegel als Nummern, Teilaufgaben in der
/// Schreibmaschine, Tabellen im sandfarbenen Raster.
#let siegel-rumpf(t, body) = {
  let farbe = siegel-schriftfarbe(t, t.accent, t.paper)
  let akzent = sicht(t.accent, t)
  let zeichen(g, ..a) = box(baseline: -(0.36em - g / 2), raute(g, ..a))
  rumpf-regeln(t, body,
    marker: (zeichen(0.5em, fill: akzent),
             zeichen(0.44em, stroke: 1.3pt + akzent),
             zeichen(0.26em, fill: t.muted)),
    nummer: n => in-zeile(siegel-nummer(n, t)),
    buchstabe: n => text(font: siegel-maschine, 0.95em, fill: farbe, numbering("a)", n)),
    leading: 0.62em, abstand: 0.82em, enum-spacing: 1.4em,
    // Wie im alten Buchdruck: oben und unten eine kräftige Linie, innen das
    // feine sandfarbene Raster des Blatts.
    table-stroke: (x, y) => (
      rest: 1pt + siegel-sand(t),
      ..if y == 0 { (top: 2pt + t.ink, bottom: 2pt + akzent) },
      ..if y == 1 { (top: 2pt + akzent) },
    ),
    table-fill: (x, y) => if y == 0 { zettel(t) },
    code: it => block(width: 100%, fill: zettel(t), stroke: 1pt + siegel-sand(t),
                      inset: (x: 22pt, y: 20pt), text(1.12em, it)),
    heading: it => block(above: 1.4em, below: 0.85em, sticky: true, grid(
      columns: (auto, auto, 1fr), column-gutter: 0.5em, align: horizon,
      raute(0.5em, fill: akzent),
      text(..font-args(t.title-font), 1.18em, weight: 700, fill: t.ink, siegel-ziffern(it.body)),
      line(length: 100%, stroke: 1pt + siegel-sand(t)))),
  )
}

/// Die Titelzeile eines Kastens in der Schreibmaschine, gesperrt.
#let siegel-kastentitel(titel, symbol, farbe) = {
  let inhalt = text(font: siegel-maschine, weight: 500, fill: farbe, tracking: 0.1em, upper(titel))
  block(above: 0pt, below: 0.75em, sticky: true, text(0.76em,
    if symbol == none { inhalt } else {
      marken-zeile(callout-symbol(symbol, farbe, size: 1.05em), inhalt, abstand: 0.5em,
                   schrift: (font: siegel-maschine))
    }))
}

/// Jede Art ist ein Blatt mit doppeltem Rahmen in ihrer Farbe, gleich ob
/// `kind:` oder der Titel sie nennt.
#let siegel-callout(t, k) = {
  // Was der Kasten ist, sagt die Art oder der Titel: auch `title: [Achtung]`
  // trägt Farbe und Symbol. Neben dem Siegelrot (und jedem roten oder orangen
  // `accent:`) sind Achtung, Gefahr und Fehler Warngelb auf gelbem Blatt.
  let art = kasten-art(k)
  let eigen = kasten-farbe(t, k, farben: warn-farben(t))
  let gelb = eigen == warngelb
  let flaeche = if gelb { color.mix((zettel(t), 76%), (eigen, 24%), space: rgb) } else { zettel(t) }
  let farbe = siegel-schriftfarbe(t, eigen, flaeche)
  let strich = sicht(eigen, t)
  let inset = sonst(k.inset, (x: 0.96em, top: 0.7em, bottom: 0.78em))
  let inhalt = {
    if k.title != none { siegel-kastentitel(k.title, art, farbe) }
    k.body
  }
  // Der innere Rahmen. Seine Höhe ist die des Kastens: gesetzt, wenn er in
  // gleich hohen Spalten steht, sonst die des Texts.
  let rahmen = if k.stroke == auto {
    place(top + left, layout(platz => context {
      let h = if block.height == auto {
        measure(width: platz.width, block(width: 100%, above: 0pt, below: 0pt, height: auto,
          fill: none, stroke: none, inset: inset, inhalt)).height
      } else { platz.height }
      let d = 5pt
      place(top + left, dx: d, dy: d, rect(width: platz.width - 2 * d, height: h - 2 * d,
        fill: none, stroke: 0.9pt + strich, radius: 0pt))
    }))
  }
  kasten("callout", width: k.width, radius: sonst(k.radius, 0pt),
    fill: sonst(k.fill, flaeche),
    stroke: sonst(k.stroke, 2.4pt + strich),
    inset: inset, zier: rahmen, inhalt)
}

/// Eine Karte: ein Zettel, darauf der Titel in Big Caslon über Raute und
/// gepunkteter Linie. Mit Nummer steht das Siegel davor wie bei der Aufgabe.
#let siegel-card(t, k) = {
  let grund = sonst(k.fill, zettel(t))
  let zeichen = if k.number != none { siegel-nummer(k.number, t + (accent: k.color)) }
  kasten("card", width: k.width, radius: sonst(k.radius, 0pt), fill: grund,
    stroke: sonst(k.stroke, 1pt + siegel-sand(t)),
    inset: sonst(k.inset, (x: 0.78em, top: 0.65em, bottom: 0.7em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body) }
    } else {
      let zeile = text(..font-args(t.title-font), 1.18em, weight: 700, fill: t.ink, siegel-ziffern(k.title))
      block(above: 0pt, below: 0.55em, sticky: true,
        if zeichen == none { zeile } else { marken-zeile(zeichen, zeile, schrift: (..font-args(t.title-font), size: 1.18em)) })
      block(above: 0pt, below: 0.55em, sticky: true, grid(
        columns: (auto, 1fr), column-gutter: 6pt, align: horizon,
        raute(9pt, fill: sicht(k.color, t)),
        line(length: 100%, stroke: (paint: t.muted, thickness: 1.1pt, dash: "dotted"))))
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b, siegel-ziffern(titel))

// Geheimnisvoll: Pergament, Siegelrot, Chiffrierscheibe, Wachssiegel als Nummern.
#let thema = schul-theme(
  paper: siegel-pergament, ink: siegel-tinte, strong: siegel-tinte,
  muted: rgb("#6e5d48"), surface: rgb("#fffdf8"), border: rgb("#cbb68f"),
  accent: siegel-rot, subject-accent: false,
  font: ("Iowan Old Style",), title-font: (siegel-schrift,), size: 23pt,
  title-size: 35pt, weight: 700,
  // Das Siegel im Fuß; ein Kasten über die volle Breite endet darüber.
  foot-gap: 48pt, foot-cover: true,
  header: siegel-kopf, band-height: 23pt + 25pt + 13pt + 5pt + 16pt,
  title-fill: p => p.ink, footer: siegel-fuss, box: "label",
  title-slide: siegel-titel, section: siegel-abschnitt,
  // Er steht auf der Chiffrierscheibe und braucht die volle Helligkeit.
  back-fill: p => abschnitts-farben(p).last(), back-paper: p => abschnitts-farben(p).first(),
  setup: siegel-rumpf, card: siegel-card, callout: siegel-callout, body-position: 38%,
)
