// Das Unterrichts-Theme `leiste`.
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
//  leiste: eine Leiste an der Außenkante trägt Kürzel und Nummer
// ═══════════════════════════════════════════════════════════════════════════

#let leiste-schrift = "Montserrat"

/// Die runde Marke des Blatts, `size` ist ihr Durchmesser.
#let rund(body, farbe, size: 1.4em, schrift: 0.52) = kachel(body, farbe, size: size, font: leiste-schrift,
  schrift: schrift,
  form: (kante, farbe) => circle(radius: kante / 2, fill: farbe, stroke: none))

/// Die Leiste an der rechten Kante, mit Kürzel oben und Nummer unten. `satt`
/// füllt sie mit der Fachfarbe, das Kürzel steht dann ohne Kachel darauf.
/// `unten` ist der Abstand zur unteren Kante.
#let randleiste(t, geo, nummer: none, breite: 28pt, rand: 4pt, schrift: 16pt, anteil: 20%, satt: false,
               unten: 12pt) = {
  let k = geo.scale
  place(top + right, dx: -rand * k, dy: 12pt * k, block(width: breite * k,
    height: geo.height - (12pt + unten) * k, fill: if satt { t.accent } else { hauch(t, t.accent, anteil: anteil) },
    // Liegt sie an der Folienkante, ist nur die freie Seite gerundet.
    radius: if rand == 0pt { (left: 3pt * k) } else { 3pt * k }, {
    if kuerzel(t) != none {
      place(top + center, dy: 9pt * k, box(fill: t.accent, radius: 2pt * k,
        inset: (x: 0.2em, y: 0.55em), rotate(-90deg, reflow: true,
          text(font: leiste-schrift, schrift * k, weight: 700, fill: auf(t.accent),
               top-edge: "cap-height", bottom-edge: "baseline", kuerzel(t)))))
    }
    if nummer != none {
      place(bottom + center, dy: -6pt * k, nummer)
    }
  }))
}

#let leiste-kopf-oben = 26pt

#let leiste-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: leiste-kopf-oben * k, block(width: innen(geo) - 4pt * k, {
    block(below: 12pt * k, titel)
    box(width: 92pt * k, height: 5pt * k, fill: t.accent, radius: 2.5pt * k)
  }))
}

/// Der Rand rechts: die Leiste und 20pt Luft zu den Kästen daneben.
#let leiste-rand = 44pt

/// Nennt das Deck rechts mehr Rand, steht die Leiste frei wie auf dem Blatt.
/// Sonst reicht sie bis an die Folienkante: so bleibt Luft zu den Kästen, und
/// schneidet ein Beamer etwas ab, fehlt nur ein Streifen Fläche.
#let leiste-fuss(t, d, geo) = {
  let frei = margins(geo).right >= 45pt * geo.scale
  let zahl = [#rund(str(d.slide.number), t.accent, size: if frei { 24pt } else { 22pt } * geo.scale,
    schrift: if d.slide.number > 99 { 0.44 } else { 0.6 }) <ts-slide-number>]
  randleiste(t, geo, breite: if frei { 28pt } else { 24pt }, rand: if frei { 6pt } else { 0pt },
             nummer: zahl)
}

/// Wie weit Titel und Abschnitt einrücken: in einer Schrift von rechts beginnen
/// sie an der Kante, an der die Leiste steht. Nur im Kontext.
#let leiste-einzug(breite) = if von-rechts() { breite } else { 0pt }

#let leiste-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  randleiste(t, geo, breite: 44pt, schrift: 23pt)
  let zeile = subject-line(kuerzel(t))
  let breite = innen(geo) - 36pt * k
  context am-anfang(top, m, dx: leiste-einzug(36pt * k), dy: geo.height * 0.25, block(width: breite, eingepasst(
    geo.height * 0.75 - titel-fuss(geo) - 14pt * k, breite, f => stack(
    spacing: 21pt * k,
    if zeile != none {
      text(font: leiste-schrift, 16pt * k, weight: 700, tracking: 0.16em,
           fill: lesefarbe(t, t.accent, t.paper), upper(zeile))
    },
    {
      set par(leading: 0.4em)
      text(..font-args(t.title-font), 48pt * k * f, weight: 700, fill: t.ink,
           context ausgewogen(genau: true, breite, [#s.title <ts-title-slide-title>]))
    },
    box(width: 140pt * k, height: 7pt * k, fill: t.accent, radius: 3.5pt * k),
    // Ein `v` ersetzt den Abstand des Stapels, es kommt nicht dazu.
    v(28pt * k),
    text(25pt * k, fill: t.muted, untertitel(s)),
  ))))
  context am-anfang(bottom, m, dx: leiste-einzug(36pt * k), dy: -m.bottom, text(18pt * k, fill: t.muted, unterzeile(s)))
}

#let leiste-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let flaeche = hauch(t, t.accent, anteil: 14%)
  grund(flaeche, "section")
  // Trägt die Folie den Verweis zum Verzeichnis, endet die Leiste darüber.
  context {
    randleiste(t, geo, breite: 84pt, schrift: 40pt, satt: true,
               unten: if mit-rueckverweis(s) { m.bottom / k + 25pt } else { 12pt })
  }
  let n = abschnitt-nr(s)
  let zeichen = if n != none { rund(str(n), t.accent, size: 66pt * k) } else {
    circle(radius: 17pt * k, fill: t.accent, stroke: none)
  }
  let breite = innen(geo) - 78pt * k
  context am-anfang(horizon, m, dx: leiste-einzug(78pt * k), block(width: breite,
    text(..font-args(t.title-font), ebenen-groesse(46pt, s.at("depth", default: 1), k),
         weight: 700, fill: t.ink, context ausgewogen(genau: true, breite,
           marken-zeile(zeichen, abstand: 26pt * k, [#s.title <ts-section-slide-title>])))))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Runde Punkte und Marken, Tabellen nur mit waagerechten Linien unter einem
/// Strich in der Fachfarbe, Zwischenüberschriften hinter einem Punkt.
#let leiste-rumpf(t, body) = {
  let farbe = lesefarbe(t, t.accent, t.paper)
  let punkt(g, ..a) = box(width: g, height: g, radius: 50%, baseline: -(0.36em - g / 2), ..a)
  rumpf-regeln(t, body,
    marker: (punkt(0.42em, fill: t.accent),
             punkt(0.36em, stroke: 1.6pt + t.accent),
             punkt(0.2em, fill: t.muted)),
    nummer: n => in-zeile(rund(str(n), t.accent)),
    buchstabe: n => text(font: leiste-schrift, 0.9em, weight: 700, fill: farbe, numbering("a)", n)),
    enum-spacing: 1.25em,
    table-stroke: (x, y) => (
      left: none, right: none,
      top: if y == 0 { 3.5pt + t.accent } else { 1pt + color.mix((t.border, 75%), (t.muted, 25%)) },
      bottom: 1pt + color.mix((t.border, 75%), (t.muted, 25%)),
    ),
    table-inset: (x: 0.7em, y: 0.72em),
    code: it => block(width: 100%, fill: hauch(t, t.accent, anteil: 7%),
                      inset: (x: 22pt, y: 18pt), radius: 3pt, text(1.12em, it)),
    heading: it => block(above: 1.35em, below: 0.85em, sticky: true,
      text(font: leiste-schrift, 1.05em, weight: 700, fill: t.ink,
        marken-zeile(circle(radius: 0.26em, fill: t.accent, stroke: none), it.body, abstand: 0.45em))),
  )
}

/// Fläche ohne Rahmen unter einem Strich in der Farbe der Art; beim Merksatz
/// sind beide kräftiger.
#let leiste-callout(t, k) = {
  // Die Art nennt `kind:` oder der Titel. Neben einer roten oder orangen
  // Fachfarbe sind Achtung, Gefahr und Fehler gelb.
  let art = kasten-art(k)
  let farbe = kasten-farbe(t, k, farben: warn-farben(t))
  let memo = art in (none, "memo")
  let flaeche = sonst(k.fill, hauch(t, farbe, anteil: if memo { 15% } else { 8% }))
  let strich = if memo { 8pt } else { 4.5pt }
  let schrift = lesefarbe(t, farbe, if type(flaeche) == color { flaeche } else { t.paper })
  kasten("callout", width: k.width, radius: sonst(k.radius, 0pt), fill: flaeche,
    stroke: sonst(k.stroke, (top: strich + farbe)),
    inset: sonst(k.inset, (x: 0.85em, top: 0.62em + strich / 2, bottom: 0.72em)),
    {
      if k.title != none {
        let inhalt = text(font: leiste-schrift, weight: 700, tracking: 0.1em, fill: schrift, upper(k.title))
        block(above: 0pt, below: 0.75em, sticky: true, text(0.7em,
          if art == none { inhalt } else {
            marken-zeile(callout-symbol(art, schrift, size: 1.15em), inhalt, abstand: 0.5em)
          }))
      }
      k.body
    })
}

/// Eine Karte: weiße Fläche mit feinem Rand unter dem Strich der Kästen,
/// darin der Kopf einer Aufgabe des Blatts.
#let leiste-card(t, k) = {
  let grund = sonst(k.fill, t.surface)
  let zeichen = if k.number != none { rund(str(k.number), k.color) }
  kasten("card", width: k.width, radius: sonst(k.radius, 0pt), fill: grund,
    stroke: sonst(k.stroke, 1pt + t.border),
    // Der Strich liegt als Fläche auf dem Rand: als dicke Oberkante liefe er
    // an den Ecken schräg in die dünnen Seiten.
    zier: if k.stroke == auto {
      place(top + left, dx: -0.5pt, dy: -0.5pt,
            rect(width: 100% + 1pt, height: 5pt, fill: k.color, stroke: none))
    },
    inset: sonst(k.inset, (x: 0.8em, top: 0.85em, bottom: 0.75em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body) }
    } else {
      let zeile = text(font: leiste-schrift, 0.98em, weight: 700,
        fill: if type(grund) == color { lesbar(grund, t.ink, white, black) } else { t.ink }, k.title)
      block(above: 0pt, below: 0.85em, sticky: true,
        if zeichen == none { zeile } else { marken-zeile(zeichen, zeile) })
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b - 4pt * k, titel)

// Kennung am Rand: eine Leiste an der Außenkante trägt Kürzel und Nummer.
#let thema = schul-theme(
  paper: white, ink: luma(30), strong: luma(30), muted: luma(95),
  border: luma(210),
  font: ("Lato",), title-font: (leiste-schrift,), size: 23.5pt, title-size: 31pt,
  weight: 700,
  // Die Nummer steht in der Leiste, unten braucht es nur den Rand.
  foot-gap: 30pt, margin: (right: leiste-rand),
  header: leiste-kopf, band-height: leiste-kopf-oben + 23pt + 12pt + 5pt + 20pt,
  title-fill: p => p.ink, footer: leiste-fuss,
  title-slide: leiste-titel, section: leiste-abschnitt,
  back-fill: p => lesefarbe(p, p.accent, hauch(p, p.accent, anteil: 14%)),
  setup: leiste-rumpf, card: leiste-card, callout: leiste-callout, body-position: 38%,
)
