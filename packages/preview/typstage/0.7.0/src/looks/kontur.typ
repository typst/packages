// Das Unterrichts-Theme `kontur`.
//
// Gehört zum gleichnamigen Theme des Pakets `arbeitsblatt`; dessen Blatt ist
// der Maßstab. `looks.typ` liest hier zwei Namen: `thema` und `kopf-satz`.
// Gemeinsame Bausteine stehen in `gemein.typ`.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "gemein.typ": *

// ═══════════════════════════════════════════════════════════════════════════
//  kontur: dicke Rahmen, harte Schatten, fette Versalien
// ═══════════════════════════════════════════════════════════════════════════

#let kontur-tinte = luma(15)

/// Versalien mit echtem ẞ.
///
/// Am Inhalt und nicht an seinem Klartext: der kennt keine Formel, kein
/// Anführungszeichen und keinen Umbruch, und was er nicht kennt, fiel ohne ein
/// Wort aus dem Titel heraus.
///
/// Wort für Wort, weil nicht alles Versalien verträgt: aus „100 ml“ würde
/// „100 ML“, aus „pH“ „PH“, aus „NaCl“ „NACL“. So stehen bleiben
/// - Einheiten hinter einer Zahl oder hinter „in“ (5 km/h, Länge in m), die
///   mehrbuchstabigen auch allein (von cm in mm),
/// - ein einzelner kleiner Mitlaut (m, x), er ist Einheit oder Variable,
/// - Wörter mit Großbuchstaben im Innern (pH, kWh, HCl, GeoGebra),
/// - jedes Wort mit einem `sym.wj` davor: `[Das Metall #sym.wj;Al]`.
#let versal-einheit = "(?:km|hm|dm|cm|mm|µm|nm|m|kg|mg|g|t|hl|dl|cl|ml|l|h|min|ms|s|d|ct)"
#let versal-muster = regex((
  "\u{2060}\S+",
  "\d[\d.,/]*[\s\u{202F}]?" + versal-einheit + "(?:[²³]?/" + versal-einheit + ")?\b",
  "\b[Ii]n " + versal-einheit + "\b",
  "\b(?:km|dm|cm|mm|nm|kg|mg|dl|cl|ml)\b",
  "\p{L}+\p{Lu}[\p{L}\d]*",
  "\p{L}\.",
  "[\p{L}\p{M}]+(?:['’][\p{L}\p{M}]+)?",
).join("|"))
#let versal(body) = {
  // Formeln bleiben, wie sie sind, auch der Text darin ($m_"Stoff"$). Eine
  // Regel auf Text sieht nicht, dass sie in einer Formel steht; `overhang`
  // bedeutet dort nichts und dient als Kennzeichen.
  show math.equation: set text(overhang: false)
  show versal-muster: it => context {
    if not text.overhang { return it }
    let s = it.text
    let gross(w) = upper(w.replace("ß", "ẞ"))
    if s.starts-with("\u{2060}") { s.slice(3) }
    else if s.starts-with(regex("\d")) { it }
    else if s.match(regex("^[Ii]n ")) != none { gross(s.slice(0, 3)) + s.slice(3) }
    else if s.match(regex("^(?:km|dm|cm|mm|nm|kg|mg|dl|cl|ml|[b-df-hj-np-tv-xz])$")) != none { it }
    // Ein Großbuchstabe hinter dem ersten Zeichen: Formel, Einheit, Name.
    else if s.match(regex("^\p{L}+\p{Lu}")) != none { it }
    else { gross(s) }
  }
  body
}

/// Die Marke des Blatts: ein Quadrat mit Tintenrand, dahinter hart versetzt
/// sein Schatten. `size` ist die Kantenlänge; der Schatten hängt darüber
/// hinaus, damit die Ziffer in der Mitte des Quadrats bleibt.
#let kontur-kachel(body, t, size: 1.3em, fill: auto) = {
  let fuellung = if fill == auto { t.accent } else { fill }
  kachel(body, fuellung, size: size, font: t.title-font, schrift: 0.6,
    form: (kante, farbe) => {
      let d = kante * 0.13
      place(top + left, dx: d, dy: d, rect(width: kante, height: kante, fill: t.ink,
                                           stroke: kante * 0.065 + t.ink))
      place(top + left, rect(width: kante, height: kante, fill: farbe,
                             stroke: kante * 0.065 + t.ink))
    })
}

#let kontur-kopf-oben = 22pt

#let kontur-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: kontur-kopf-oben * k, block(width: innen(geo), {
    block(below: 10pt * k, versal(titel))
    line(length: 100%, stroke: 4.5pt * k + t.ink)
  }))
}

#let kontur-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dx: 4pt * k, dy: -15pt * k,
    [#kontur-kachel(str(d.slide.number), t, size: 26pt * k) <ts-slide-number>])
}

#let kontur-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.19, block(width: innen(geo), eingepasst(
    geo.height - geo.height * 0.19 - titel-fuss(geo) - 14pt * k, innen(geo), f => {
    grid(columns: (1fr, auto), column-gutter: 24pt * k,
      align: (start + bottom, end + bottom),
      stack(spacing: 20pt * k,
        if zeile != none {
          box(fill: t.ink, inset: (x: 0.6em, y: 0.5em),
              text(17pt * k, weight: 700, tracking: 0.12em, fill: t.paper,
                   top-edge: "cap-height", bottom-edge: "baseline", upper(zeile)))
        },
        {
          set par(leading: 0.4em)
          text(..font-args(t.title-font), 56pt * k * f, weight: 700, fill: t.ink,
               [#versal(s.title) <ts-title-slide-title>])
        },
      ),
      if kuerzel(t) != none {
        schatten(marke(kuerzel(t), fill: t.accent, text-fill: auf(t.accent), size: 24pt * k,
                       radius: 0pt, font: t.title-font, stroke: 2.4pt * k + t.ink,
                       inset: (x: 0.6em, y: 0.5em)),
                 abstand: 6pt * k, fill: t.ink)
      },
    )
    // Schrumpft der Titel, schrumpft die Luft um den Strich mit.
    v(16pt * k * f)
    line(length: 100%, stroke: 6pt * k + t.ink)
    v(22pt * k * f)
    text(25pt * k, weight: 700, fill: t.ink, untertitel(s))
  })))
  am-anfang(bottom, m, dy: -m.bottom,
    text(17pt * k, weight: 700, tracking: 0.06em, fill: t.muted, upper(unterzeile(s))))
}

#let kontur-abschnitt(t, s, geo) = {
  let k = geo.scale
  grund(t.paper, "section")
  let n = abschnitt-nr(s)
  place(center + horizon, dx: -6pt * k, dy: -6pt * k, schatten(
    block(width: geo.width * 0.84, fill: t.accent, stroke: 4pt * k + t.ink,
          inset: (x: 44pt * k, y: 48pt * k), {
      if n != none {
        place(top + left, dx: -44pt * k - 24pt * k, dy: -48pt * k - 28pt * k,
          kontur-kachel(str(n), t, size: 58pt * k, fill: t.paper))
      }
      set par(leading: 0.42em)
      set align(start)
      text(..font-args(t.title-font), ebenen-groesse(48pt, s.at("depth", default: 1), k),
           weight: 700, fill: auf(t.accent), [#versal(s.title) <ts-section-slide-title>])
    }),
    abstand: 13pt * k, fill: t.ink))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Helvetica Neue nennt für Hoch- und Tiefgestelltes unlesbar kleine Maße, eine
/// Fußnotenziffer wäre ein Punkt. Gilt im Rumpf und in der Anmerkung am Fuß.
#let kontur-hochgestellt(body) = {
  set super(typographic: false, size: 0.62em, baseline: -0.42em)
  set sub(typographic: false, size: 0.62em, baseline: 0.16em)
  body
}

/// Quadrate und Kacheln in Tinte, ein kräftiges Raster mit getönter
/// Kopfzeile, Code im Rahmen, Zwischenüberschriften mit Textmarker.
#let kontur-rumpf(t, body) = {
  show: kontur-hochgestellt
  let quadrat(g, ..a) = box(width: g, height: g, baseline: -(0.36em - g / 2), ..a)
  rumpf-regeln(t, body,
    marker: (quadrat(0.46em, fill: t.ink),
             quadrat(0.38em, stroke: 2pt + t.ink),
             quadrat(0.24em, fill: t.muted)),
    nummer: n => in-zeile(kontur-kachel(str(n), t)),
    buchstabe: n => text(weight: 700, fill: lesefarbe(t, t.accent, t.paper), numbering("a)", n)),
    abstand: 0.95em,
    enum-spacing: 1.25em,
    table-stroke: 1.7pt + t.ink,
    table-inset: (x: 0.7em, y: 0.64em),
    table-fill: (x, y) => if y == 0 { hauch(t, t.accent, anteil: 24%) },
    // Schatten ohne Messen: der äußere Block malt ihn, um seinen Versatz
    // eingezogen, der innere liegt darauf.
    code: it => block(width: 100%, fill: t.ink, outset: (top: -7pt, left: -7pt),
      inset: (right: 7pt, bottom: 7pt),
      block(width: 100%, above: 0pt, below: 0pt, fill: t.surface, stroke: 2pt + t.ink,
            outset: 0pt, inset: (x: 18pt, y: 16pt), text(1.12em, it))),
    heading: it => block(above: 1.3em, below: 0.85em, sticky: true,
      text(..font-args(t.title-font), 1.08em, weight: 700, fill: t.ink, tracking: 0.02em,
        highlight(fill: hauch(t, t.accent, anteil: 38%), top-edge: "x-height",
                  bottom-edge: -0.12em, extent: 0.18em, versal(it.body)))),
  )
}

/// Die Farbe einer Art so weit abgedunkelt, dass Weiß darauf steht wie auf dem
/// Blatt. Ein helles `accent:` (Gelb) bleibt und trägt Tinte.
#let kontur-satt(farbe) = if contrast(white, farbe) < 2.2 { farbe } else { ton(farbe, white) }

/// Das Schild über dem Text eines Kastens: Symbol und Versalien auf der Farbe
/// der Art, mit Tintenrand.
#let kontur-schild(titel, symbol, farbe, t) = {
  let farbe = kontur-satt(farbe)
  block(above: 0pt, below: 0.72em, sticky: true,
  text(0.72em, box(fill: farbe, stroke: 1.8pt + t.ink, inset: (x: 0.6em, y: 0.46em), {
    set text(..font-args(t.title-font), weight: 700, tracking: 0.06em, fill: auf(farbe),
             top-edge: "cap-height", bottom-edge: "baseline")
    if symbol == none { versal(titel) } else {
      marken-zeile(callout-symbol(symbol, auf(farbe), size: 1.1em), versal(titel), abstand: 0.4em)
    }
  })))
}

/// Tintenrahmen mit Schild. Der Merksatz ist getönt und wirft einen Schatten
/// in Tinte, jede andere Art ihren in der eigenen Farbe.
#let kontur-callout(t, k) = {
  // Die Art nennt `kind:` oder der Titel. Neben einer roten oder orangen
  // Fachfarbe sind Achtung, Gefahr und Fehler gelb.
  let art = kasten-art(k)
  let farbe = kasten-farbe(t, k, farben: warn-farben(t))
  let memo = art in (none, "memo")
  kasten("callout", width: k.width, radius: sonst(k.radius, 0pt),
    fill: sonst(k.fill, if memo { hauch(t, farbe, anteil: 13%) } else { t.surface }),
    stroke: sonst(k.stroke, 2pt + t.ink),
    schatten: (7pt, if memo { t.ink } else { kontur-satt(farbe) }),
    inset: sonst(k.inset, (x: 0.75em, top: 0.62em, bottom: 0.76em)),
    {
      if k.title != none { kontur-schild(k.title, art, farbe, t) }
      k.body
    })
}

/// Eine Karte: der Kopf einer Aufgabe des Blatts, Futura in Versalien neben
/// der Kachel, im Tintenrahmen mit farbigem Schatten.
#let kontur-card(t, k) = {
  let grund = sonst(k.fill, t.surface)
  let zeichen = if k.number != none { kontur-kachel(str(k.number), t + (accent: k.color)) }
  kasten("card", width: k.width, radius: sonst(k.radius, 0pt), fill: grund,
    stroke: sonst(k.stroke, 2pt + t.ink),
    schatten: (7pt, k.color),
    inset: sonst(k.inset, (x: 0.72em, top: 0.85em, bottom: 0.88em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body, abstand: 0.65em) }
    } else {
      let zeile = text(..font-args(t.title-font), 1.02em, weight: 700, tracking: 0.02em,
                       fill: if type(grund) == color { lesbar(grund, t.ink, white, black) } else { t.ink },
                       versal(k.title))
      block(above: 0pt, below: 0.85em, sticky: true,
        knapp(if zeichen == none { zeile } else { marken-zeile(zeichen, zeile, abstand: 0.65em) }))
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b, versal(titel))

// Plakativ: dicke Rahmen, harte Schatten, fette Futura in Versalien.
#let thema = schul-theme(
  paper: white, ink: kontur-tinte, strong: kontur-tinte, muted: luma(90),
  border: kontur-tinte,
  font: ("Helvetica Neue",), title-font: ("Futura",), size: 22.5pt,
  title-size: 32pt, weight: 700, tracking: 0.3pt,
  // Die Kachel samt Schatten steht im Fuß; ein Kasten endet darüber.
  foot-gap: 45pt, foot-cover: true,
  header: kontur-kopf, band-height: kontur-kopf-oben + 32pt * 0.85 + 10pt + 4.5pt + 18pt,
  title-fill: p => p.ink, footer: kontur-fuss,
  // `strong` bleibt Tinte, nur die Fachfarbe wird lesbar gemacht.
  derive: p => (accent: fachton(p)),
  setup-notes: kontur-hochgestellt,
  title-slide: kontur-titel, section: kontur-abschnitt,
  back-fill: p => lesefarbe(p, p.accent, p.paper),
  setup: kontur-rumpf, card: kontur-card, callout: kontur-callout, body-position: 38%,
)
