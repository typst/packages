// Das Unterrichts-Theme `skizze`.
//
// Gehört zum gleichnamigen Theme des Pakets `arbeitsblatt`; dessen Blatt ist
// der Maßstab. `looks.typ` liest hier zwei Namen: `thema` und `kopf-satz`.
// Gemeinsame Bausteine stehen in `gemein.typ`.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "helfer.typ": *

// ═══════════════════════════════════════════════════════════════════════════
//  skizze: Handschrift, Titel auf Klebeband, Kürzel als schräger Zettel
// ═══════════════════════════════════════════════════════════════════════════

// Bewusst ohne Ersatzschrift: fehlt Playpen Sans, meldet Typst das als Warnung
// ("unknown font family"), statt eine andere Handschrift unterzuschieben, die
// niemand ausgesucht hat.
#let skizze-schrift = "Playpen Sans"
#let zettel-gelb = rgb("#ffe27a")

/// `farbe` als Schrift auf `grund`. Eine helle Farbe (unter 3:1 gegen Weiß, etwa
/// ein gelbes `accent:`) würde beim Abdunkeln oliv; auf hellem Grund steht
/// dafür Tinte, und die Farbe bleibt in Marken, Linien und Flächen.
#let skizze-ton(farbe, grund) = if contrast(farbe, white) < 3 and contrast(black, grund) > contrast(white, grund) {
  luma(30)
} else { ton(farbe, grund) }

/// Klebeband mit gezackten Enden, `z` Zacken hoch.
#let klebeband(breite, hoehe, fill, zacke: 3pt, z: 6) = {
  let dy = hoehe / z
  let links = range(z + 1).map(i => (if calc.even(i) { 0pt } else { zacke }, i * dy))
  let rechts = range(z + 1).rev().map(i => (breite - (if calc.even(i) { 0pt } else { zacke }), i * dy))
  polygon(fill: fill, stroke: none, ..links, ..rechts)
}

/// Schrift in der Handschrift des Themes.
#let hand(..a) = text(font: skizze-schrift, ..a)

/// Eine Farbe als Fläche mit weißer Schrift; Helles bleibt hell und bekommt
/// über `auf` dunkle Schrift.
#let skizze-satt(farbe) = if contrast(farbe, white) < 3 { farbe } else { ton(farbe, white, ziel: 4.6) }

/// Die Farbe von Klebeband und Textmarker.
#let band-farbe(t, farbe) = hauch(t, farbe, anteil: if t.inverted { 40% } else { 20% })

/// Das Gelb der Zettel; auf dunklem Grund nur ein Schimmer davon.
#let zettel-farbe(t) = hauch(t, zettel-gelb, anteil: if t.inverted { 18% } else { 52% })
#let zettel-rand(t) = if t.inverted { zettel-gelb.darken(40%) } else { zettel-gelb.darken(28%) }

/// Die Nummer als handgezeichnet wirkender Klecks, `size` ist sein Durchmesser.
#let klecks(body, farbe, size: 1.55em) = kachel(body, skizze-satt(farbe), size: size,
  font: skizze-schrift, schrift: 0.5, form: (g, c) => rotate(-6deg, box(width: g, height: g, fill: c,
    radius: (top-left: 55%, top-right: 45%, bottom-right: 60%, bottom-left: 40%))))

/// Der Stern der Listen, als Fläche gezeichnet: ein Schriftzeichen käme je
/// nach Rechner aus einer anderen Schrift.
#let stern(g, ..a) = box(width: g, height: g, baseline: -(0.36em - g / 2), {
  let ecke(i) = {
    let r = if calc.even(i) { 0.53 } else { 0.235 }
    let w = i * 36deg - 90deg
    (g * (0.5 + r * calc.cos(w)), g * (0.53 + r * calc.sin(w)))
  }
  place(top + left, polygon(..a, ..range(10).map(ecke)))
})

/// Mit dem Textmarker unterlegt, wie die Überschriften des Blatts.
#let marker-strich(t, farbe, body) = highlight(fill: band-farbe(t, farbe), top-edge: "x-height",
  bottom-edge: -0.16em, extent: 0.16em, body)

/// Ein Titel auf Klebeband, leicht schräg. `breite` ist der Platz, den er hat:
/// ohne sie misst `measure` den ungebrochenen Titel, und das Band wurde so
/// lang wie eine einzige Zeile und nur eine hoch.
///
/// Über mehrere Zeilen bekommt der Titel genau diese Breite: das Drehen reicht
/// ihm sonst ein paar Punkte mehr, er bricht anders um als gemessen, und das
/// Band passt wieder nicht.
#let auf-band(inhalt, fill, k, breite) = context {
  let g = measure(inhalt, width: breite)
  let zeilen = calc.max(1, int(calc.round(g.height / measure(inhalt).height)))
  box(rotate(-1deg, reflow: true, box({
    place(top + left, dx: -0.5em, dy: 0.3em,
          klebeband(g.width + 1em, g.height + 0.1em, fill, zacke: 4pt * k,
                    z: 6 * zeilen))
    if g.height > measure(inhalt).height + 0.5pt { box(width: breite, inhalt) } else { inhalt }
  })))
}

/// Wie viel der Titel auf Klebeband von der Satzbreite abgibt.
#let skizze-abzug = 4pt

#let skizze-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let b = innen(geo) - skizze-abzug * k
  am-anfang(top, m, dy: kopf-oben * k, dx: 8pt * k,
    block(width: b, auf-band(titel, band-farbe(t, t.accent), k, b)))
}

#let skizze-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -9pt * k,
    [#klecks(str(d.slide.number), t.accent, size: 31pt * k) <ts-slide-number>])
}

#let skizze-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  let satt = skizze-satt(t.accent)
  if kuerzel(t) != none {
    am-ende(top, m, dy: m.top + 4pt * k, rotate(4deg, reflow: true, box(
      fill: satt, inset: (x: 19pt * k, y: 17pt * k),
      hand(25pt * k, weight: 700, fill: auf(satt), top-edge: "cap-height",
           bottom-edge: "baseline", kuerzel(t)))))
  }
  let b = innen(geo) * 0.88
  am-anfang(top, m, dy: geo.height * 0.25, dx: 10pt * k, block(width: b, eingepasst(
    geo.height - geo.height * 0.25 - titel-fuss(geo) - 14pt * k, b, f => {
    if zeile != none {
      hand(20pt * k, weight: 500, fill: skizze-ton(t.accent, t.paper), zeile)
      v(20pt * k)
    }
    auf-band(hand(46pt * k * f, weight: 700, fill: t.ink,
                  [#s.title <ts-title-slide-title>]), band-farbe(t, t.accent), k, b)
    v(28pt * k)
    text(25pt * k, fill: t.muted, untertitel(s))
  })))
  am-anfang(bottom, m, dy: -m.bottom, dx: 10pt * k,
    hand(17pt * k, fill: t.muted, unterzeile(s)))
}

#let skizze-abschnitt(t, s, geo) = {
  let k = geo.scale
  grund(t.paper, "section")
  let n = abschnitt-nr(s)
  let gelb = zettel-farbe(t)
  // Nicht schräger: ab 2 Grad liest poppler (`pdftotext`, Suche im PDF) den
  // Titel rückwärts und in einzelnen Buchstaben.
  place(center + horizon, rotate(-1.75deg, box(width: geo.width * 0.76, {
    block(width: 100%, fill: gelb,
          stroke: 1.4pt * k + zettel-rand(t), radius: 2pt * k,
          inset: (x: 40pt * k, top: 62pt * k, bottom: 56pt * k), {
      let titel = hand(ebenen-groesse(40pt, s.at("depth", default: 1), k), weight: 700,
        fill: t.ink, [#s.title <ts-section-slide-title>])
      // Der Klecks steht auf halber Versalhöhe der ersten Zeile; der Block
      // aus beiden ist so breit wie sein Text und sitzt mittig auf dem Zettel.
      // Ein Titel über mehrere Zeilen bricht in gleich lange, ohne Wort allein.
      let satz = if n == none { titel } else {
        hand(ebenen-groesse(40pt, s.at("depth", default: 1), k), weight: 700,
             marken-zeile(klecks(str(n), t.accent, size: 56pt * k), titel, abstand: 20pt * k))
      }
      let breite = geo.width * 0.76 - 80pt * k
      align(center, box(align(start, context {
        if measure(satz).width <= breite { satz } else { ausgewogen(breite, satz) }
      })))
    })
    place(top + center, dy: -15pt * k,
          klebeband(140pt * k, 31pt * k, hauch(t, t.accent, anteil: if t.inverted { 60% } else { 42% }).transparentize(12%), zacke: 5pt * k))
  })))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Sterne, Kleckse und Handschrift; Tabellen im Raster der Fachfarbe mit
/// handgeschriebenem Kopf, Code auf gestricheltem Zettel.
#let skizze-rumpf(t, body) = {
  let farbe = skizze-ton(t.accent, t.paper)
  let kopfgrund = band-farbe(t, t.accent)
  let raster = 1.2pt + hauch(t, t.accent, anteil: 55%)
  let kringel(g, ..a) = box(width: g, height: g, radius: 50%, baseline: -(0.36em - g / 2), ..a)
  rumpf-regeln(t, { set list(body-indent: 0.75em); body },
    marker: (stern(0.86em, fill: t.accent), kringel(0.36em, stroke: 1.6pt + t.accent),
             kringel(0.22em, fill: t.muted)),
    nummer: n => in-zeile(klecks(str(n), t.accent)),
    buchstabe: n => hand(weight: 700, fill: farbe, numbering("a)", n)),
    enum-spacing: 1.45em,
    table-stroke: (x, y) => (
      rest: raster,
      ..if y == 0 { (bottom: 2.6pt + t.accent) },
      ..if y == 1 { (top: 2.6pt + t.accent) },
    ),
    table-fill: (x, y) => if y == 0 { kopfgrund },
    table-inset: (x: 0.7em, y: 0.64em),
    table-head: it => { set text(font: skizze-schrift, size: 0.92em, weight: 700); set strong(delta: 0); it },
    code: it => block(width: 100%, radius: 14pt,
      stroke: (paint: hauch(t, t.accent, anteil: 60%), thickness: 1.6pt, dash: "dashed"),
      inset: (x: 22pt, y: 20pt), text(1.12em, it)),
    heading: it => block(above: 1.4em, below: 0.9em, sticky: true,
      hand(1.1em, weight: 700, fill: skizze-ton(t.accent, band-farbe(t, t.accent)),
           marker-strich(t, t.accent, it.body))),
  )
}

/// Art, Symbol und Farbe eines Kastens. Nennt nur der Titel die Art
/// (`title: [Achtung]`), sieht er aus wie mit `kind:`.
/// Ein Warngelb neben Rot braucht es hier nicht: Merke ist schon gelb.
#let skizze-art(t, k) = {
  let genannt = k.icon == none and k.meaning != none and k.meaning in callout-colors
  k + (color: kasten-farbe(t, k)) + if genannt { (kind: k.meaning, icon: k.meaning) }
}

/// Merke ist ein gelber Zettel unter Klebeband, Warnungen haben einen
/// durchgezogenen Rand, alles andere einen gestrichelten.
#let skizze-callout(t, k) = {
  let k = skizze-art(t, k)
  let memo = k.kind == "memo"
  let warnt = k.kind in ("warning", "danger", "error")
  let flaeche = sonst(k.fill, if memo { zettel-farbe(t) } else { hauch(t, k.color, anteil: 7%) })
  let farbe = skizze-ton(k.color, if type(flaeche) == color { flaeche } else { t.paper })
  let oben = if memo { 10pt } else { 0pt }
  kasten("callout", width: k.width, radius: sonst(k.radius, if memo { 2pt } else { 14pt }),
    fill: flaeche,
    stroke: sonst(k.stroke, if memo { 1.3pt + zettel-rand(t) } else if warnt { 2.4pt + k.color }
                            else { (paint: k.color, thickness: 1.8pt, dash: "dashed") }),
    // In `em`: mit kleinerer Schrift rückt auch der Rand zusammen. Oben bleibt
    // Platz für das Klebeband.
    inset: sonst(k.inset, (x: 0.87em, top: if memo { calc.max(0.87em.to-absolute(), 17pt) } else { 0.7em }, bottom: 0.7em)),
    rand: (top: oben),
    // Kräftiger als das Titelband: es liegt halb auf dem Papier, halb auf Gelb.
    zier: if memo { place(top + center, dy: -1pt, rotate(-2.5deg,
      klebeband(96pt, 21pt, hauch(t, k.color, anteil: if t.inverted { 60% } else { 42% }).transparentize(12%),
                zacke: 5pt, z: 6))) },
    {
      if k.title != none {
        let titel = hand(weight: 700, fill: farbe, k.title)
        block(above: 0pt, below: 0.72em, sticky: true, text(0.92em,
          if k.icon == none { titel } else {
            marken-zeile(callout-symbol(k.icon, farbe, size: 1.05em), titel, abstand: 0.4em)
          }))
      }
      k.body
    })
}

/// Eine Karte: ein Kästchen wie von Hand gezogen, jede Ecke anders rund, der
/// Titel mit dem Textmarker; mit Nummer wie die Aufgabe des Blatts.
#let skizze-card(t, k) = {
  let flaeche = sonst(k.fill, t.surface)
  let zeichen = if k.number != none { klecks(str(k.number), k.color) }
  kasten("card", width: k.width, fill: flaeche,
    radius: sonst(k.radius, (top-left: 20pt, top-right: 7pt, bottom-right: 16pt, bottom-left: 9pt)),
    stroke: sonst(k.stroke, 2pt + hauch(t, k.color, anteil: 60%)),
    inset: sonst(k.inset, (x: 0.87em, top: 0.87em, bottom: 0.74em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body) }
    } else {
      block(above: 0pt, below: 1.05em, if zeichen == none {
        hand(weight: 700, fill: skizze-ton(k.color, band-farbe(t, k.color)),
             h(0.16em) + marker-strich(t, k.color, k.title))
      } else { hand(weight: 600, fill: t.ink, marken-zeile(zeichen, k.title)) })
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b - skizze-abzug * k, titel)

// Verspielt für die Unterstufe: Handschrift, Klebeband, Zettel.
#let thema = schul-theme(
  paper: rgb("#fffdf8"), ink: luma(35), strong: luma(35), muted: luma(95),
  surface: rgb("#fffdf8"), border: luma(215),
  // Fehlt SF Pro Rounded, setzt auch das Arbeitsblatt Fira Sans; ohne sie
  // fiele der Text auf die Serifenschrift von Typst zurück.
  font: ("SF Pro Rounded", "Fira Sans"), title-font: (skizze-schrift,), size: 23pt,
  title-size: 33pt, weight: 700, foot-gap: 51pt,
  header: skizze-kopf, band-height: 20pt + 33pt * 1.2 + 20pt,
  title-fill: p => p.ink, back-fill: p => skizze-ton(p.accent, p.paper), footer: skizze-fuss, box: "label",
  title-slide: skizze-titel, section: skizze-abschnitt,
  setup: skizze-rumpf, card: skizze-card, callout: skizze-callout, body-position: 38%,
)
