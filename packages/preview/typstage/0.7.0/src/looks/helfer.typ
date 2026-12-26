// Helfer für die allgemeinen Themes (`default`, `lesson`, `editorial`, `stage`).
//
// Reicht `gemein.typ` ganz weiter, sodass eine Datei in `looks/` nur diese eine
// importiert. Was hier steht, brauchen mehrere von ihnen; was nur eines braucht,
// gehört in dessen Datei.
//
// Nichts importieren, was zu `zustand.typ` führt (`layout`, `elements`,
// `slides`, `theme`, `gap`, `surface` ..): `zustand.typ` liest das Theme
// `default`, und der Kreis schlösse sich.

#import "gemein.typ": *
#import "../callouts.typ": (bedeutung, callout-colors, callout-symbol, callout-title, gleiche-kaesten,
                            kasten-marken, nur-kasten, spalten-oben)
#import "../internal.typ": deck-info, listennummern, plain-text, umgebungs-block
#import "../palettes.typ": contrast
#import "../richtung.typ": von-rechts

// ═══════════════════════════════════════════════════════════════════════════
//  Farben
// ═══════════════════════════════════════════════════════════════════════════

/// Eine Farbe, so weit abgedunkelt (oder auf dunklem Grund aufgehellt), dass sie
/// auf `grund` den verlangten Kontrast hat. Eine, die schon reicht, kommt
/// unverändert zurück.
///
/// `ton` in `gemein.typ` mischt mit Schwarz oder Weiß und prüft gegen eine
/// feste Grenze; das hier behält den Farbton besser und nimmt jedes `ziel`.
#let kontrastfest(farbe, grund, ziel: 4.6) = {
  let dunkler = contrast(black, grund) > contrast(white, grund)
  let f = farbe
  let i = 0
  while contrast(f, grund) < ziel and i < 33 {
    i += 1
    f = if dunkler { farbe.darken(i * 3%) } else { farbe.lighten(i * 3%) }
  }
  f
}

/// Drei Töne aus einer Farbe, für Kasten, Marke und Tabelle.
///
/// `voll` ist die Fläche unter weißer Schrift, `flaeche` die getönte Unterlage
/// auf `papier`, `schrift` die Farbe als Text darauf.
#let toene(farbe, papier, anteil: 12%) = {
  let hell = contrast(papier, black) > contrast(papier, white)
  let anteil = if hell { anteil } else { calc.min(100%, anteil * 1.8) }
  let flaeche = color.mix((farbe, anteil), (papier, 100% - anteil), space: rgb)
  (voll: kontrastfest(farbe, white), flaeche: flaeche, schrift: kontrastfest(farbe, flaeche))
}

/// Farben für Code als tmTheme, für `set raw(theme: ..)`.
///
/// `regeln` sind Paare aus Bereichen und Farbe, wahlweise mit Schriftschnitt als
/// drittem: `("keyword, storage", blau, "bold")`. `schrift` gilt für alles übrige.
/// Die Farben sind vorher mit `kontrastfest` an der Fläche des Codes zu messen.
#let code-schema(schrift, ..regeln) = {
  let hex(f) = rgb(f).to-hex().slice(0, 7)
  let regel(ziel, farbe, stil: "") = (
    "<dict><key>scope</key><string>" + ziel + "</string><key>settings</key><dict><key>foreground</key><string>"
    + hex(farbe) + "</string><key>fontStyle</key><string>" + stil + "</string></dict></dict>")
  bytes("<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>name</key>"
    + "<string>typstage</string><key>settings</key><array><dict><key>settings</key><dict>"
    + "<key>foreground</key><string>" + hex(schrift) + "</string></dict></dict>"
    + regeln.pos().map(r => regel(r.at(0), r.at(1), stil: r.at(2, default: ""))).join(default: "")
    + "</array></dict></plist>")
}

// ═══════════════════════════════════════════════════════════════════════════
//  Satz
// ═══════════════════════════════════════════════════════════════════════════

/// Bricht einen Satz in möglichst gleich lange Zeilen: die schmalste Breite, bei
/// der er nicht höher wird. So bleibt kein Wort allein. Braucht einen Kontext.
///
/// Gesucht wird in Schritten von einem Fünfzigstel, mit `genau: true` durch
/// Halbieren. Das bricht einzelne Titel an anderer Stelle um; `leiste` und
/// `siegel` nehmen es, die allgemeinen Themes nicht.
#let ausgewogen(breite, satz, genau: false) = {
  let hoch(b) = measure(block(width: b, satz)).height
  // Ein Punkt Spiel: mischt eine Zeile zwei Schriften, ist sie um ein paar
  // Zehntel höher als eine andere, aber noch lange keine zweite.
  let ziel = hoch(breite) + 1pt
  let b = breite
  if genau {
    let unten = breite * 0.4
    for _ in range(8) {
      let mitte = (unten + b) / 2
      if hoch(mitte) <= ziel { b = mitte } else { unten = mitte }
    }
  } else {
    let schritt = breite * 0.02
    while b > breite * 0.4 and hoch(b - schritt) <= ziel { b -= schritt }
  }
  block(width: b, above: 0pt, below: 0pt, satz)
}

/// Text mit einer Marke davor, um `einzug` eingerückt.
///
/// Die Marke steht als `place` ohne eigene Höhe in der ersten Zeile des Textes
/// und nicht in einer Spalte daneben: so sitzt sie auf derselben Grundlinie,
/// auch wenn ein Bruch die Zeile höher macht, und schiebt keine auseinander.
/// Ihre Unterkante liegt auf der Grundlinie. Absätze und Listen rücken mit ein.
#let mit-marke(marke, einzug, body) = context {
  let r = von-rechts()
  std.block(width: 100%, above: 0pt, below: 0pt, breakable: false, fill: none, stroke: none,
    inset: if r { (right: einzug) } else { (left: einzug) }, {
      std.box(width: 0pt, height: 0pt, place(bottom + start, dx: if r { einzug } else { -einzug }, marke))
      body
    })
}

/// Eine Nummer als gefüllte Kachel, für `mit-marke`: mittig zur Versalhöhe der
/// Zeile, in der sie steht, die Ziffer nach ihren Umrissen zentriert.
/// `rund: true` macht einen Kreis daraus.
#let nummern-kachel(nummer, fill: black, schrift: white, seite: 1.32em, radius: 0.14em,
                    rund: false, weight: 700) = context {
  let h = measure(text(top-edge: "cap-height", bottom-edge: "baseline", "H")).height
  let s = seite.to-absolute()
  std.box(width: s, height: 0pt, place(top + left, dy: -(h + s) / 2,
    std.rect(width: s, height: s, fill: fill, stroke: none, inset: 0pt, outset: 0pt,
      radius: if rund { 50% } else { radius },
      align(center + horizon, text(size: 0.8em, weight: weight, fill: schrift, style: "normal",
        tracking: 0pt, top-edge: "bounds", bottom-edge: "bounds", nummer)))))
}

// ═══════════════════════════════════════════════════════════════════════════
//  Regeln für `setup`
// ═══════════════════════════════════════════════════════════════════════════

/// Eine nummerierte Liste mit eigenem Zeichen: `show enum: it =>
/// nummern-liste(it, z => nummern-kachel(z, fill: t.accent))`.
///
/// - `zeichen`: `z => Inhalt`, das Zeichen zur gesetzten Nummer, ohne Punkt und
///   Klammer.
/// - `zweite`: dasselbe für eine Aufzählung darin, die a, b, c zählt; `auto`
///   nimmt `zeichen`.
/// - `einzug`, `zweiter-einzug`: Abstand der Texte vom Rand.
/// - `abstand`: Luft zwischen den Punkten, wenn weder das Deck noch das Theme
///   mit `set enum(spacing: ..)` etwas sagt. Ein Theme setzt es besser dort,
///   dann hält sich auch `stagger` daran.
/// - `luft`: Luft über und unter der Liste, für Zeichen, die über ihre Zeile
///   hinausragen. Eine Liste aus einem Punkt bekommt keine: so eine setzt
///   `stagger` je Stück.
#let nummern-liste(it, zeichen, zweite: auto, einzug: 1.9em, zweiter-einzug: 1.65em,
                   abstand: 1.15em, luft: 0.3em, innen: false) = {
  let nummern = listennummern(it, it.children)
  let a = if it.spacing != auto { it.spacing } else { abstand }
  let muster = if innen and it.numbering == "1." { "a" } else { it.numbering }
  let malen = if innen and zweite != auto { zweite } else { zeichen }
  let rand = if it.children.len() > 1 and not innen { luft } else { 0pt }
  std.block(width: 100%, fill: none, stroke: none, inset: (y: rand), {
    for (i, punkt) in it.children.enumerate() {
      if i > 0 { v(a) }
      let z = numbering(muster, nummern.at(i).nr)
      if type(z) == str { z = z.trim(regex("[.)( ]")) }
      mit-marke(malen(z), if innen { zweiter-einzug } else { einzug }, {
        show enum: tief => nummern-liste(tief, zeichen, zweite: zweite, einzug: einzug,
          zweiter-einzug: zweiter-einzug, abstand: abstand, innen: true)
        punkt.body
      })
    }
  })
}
