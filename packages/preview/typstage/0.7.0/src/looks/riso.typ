// Das Unterrichts-Theme `riso`.
//
// Gehört zum gleichnamigen Theme des Pakets `arbeitsblatt`; dessen Blatt ist
// der Maßstab. `looks.typ` liest hier zwei Namen: `thema` und `kopf-satz`.
// Gemeinsame Bausteine stehen in `gemein.typ`.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "gemein.typ": *
#import "helfer.typ": ausgewogen

// ═══════════════════════════════════════════════════════════════════════════
//  riso: Zweifarbdruck, Fachfarbe plus Pink, Rasterpunkte
// ═══════════════════════════════════════════════════════════════════════════

#let riso-pink = rgb("#ff4f9a")

/// Rasterpunkte als Füllung. `relative: "parent"` lässt zwei Flächen desselben
/// Kastens im gleichen Raster liegen.
#let raster(fill, abstand: 6pt, radius: 1.15pt, relative: auto) = tiling(
  size: (abstand, abstand), relative: relative,
  place(dx: abstand / 2 - radius, dy: abstand / 2 - radius, circle(radius: radius, fill: fill)))

/// `lesefarbe` mit etwas höherer Grenze, für das getönte Papier und die Fläche.
#let riso-schrift = lesefarbe.with(grenze: 2.4)

/// Die erste Druckfarbe als Schrift: der Fachton, auf dem Papier lesbar.
/// Auf dunklem Papier deutlich heller, denn dort steht der Titel sonst hinter
/// dem weißen Text zurück.
#let riso-druck(t) = if contrast(white, t.paper) > contrast(black, t.paper) {
  ton(t.accent, t.paper, ziel: 7.5)
} else if contrast(t.accent, t.paper) < 2.4 { t.ink } else { ton(t.accent.darken(8%), t.paper) }

/// Die helle Tönung der Kästen. Auf dem Cremeton des Papiers würde `hauch`
/// grau; hier druckt die Farbe wie auf weißem Papier.
#let riso-hell(t, farbe) = if contrast(t.paper, white) < 1.5 { farbe.lighten(92%) } else {
  hauch(t, farbe, anteil: 7%)
}

/// Zwei Druckfarben übereinander, die zweite leicht verrutscht. `zeichne`
/// bekommt eine Farbe und gibt den Inhalt in ihr zurück; die obere Lage ist
/// `oben` (mit der Marke), die untere entsteht aus `zeichne`.
/// Auf dunklem Papier ist die zweite Farbe nur angedeutet: dort überstrahlte
/// sie den Titel.
#let doppelt(t, oben, zeichne, k) = box({
  let dunkel = contrast(white, t.paper) > contrast(black, t.paper)
  place(top + left, dx: 2.6pt * k, dy: 2.2pt * k,
        zeichne(riso-pink.transparentize(if dunkel { 72% } else { 45% })))
  oben
})

/// Die Marke des Blatts: gerundete Kachel mit Rasterschatten in Pink. `size`
/// ist die Kantenlänge; der Schatten hängt darüber hinaus.
#let riso-marke(body, t, size: 1.3em, farbe: auto) = kachel(body,
  if farbe == auto { t.accent } else { farbe }, size: size, font: t.title-font, schrift: 0.6,
  form: (kante, farbe) => {
    let d = kante * 0.16
    // Fünfeinhalb Punkte auf die Kante, gleich in welcher Größe.
    place(top + left, dx: d, dy: d, rect(width: kante, height: kante, radius: kante * 0.17,
      stroke: none, fill: raster(riso-pink, abstand: kante / 10, radius: kante * 0.032)))
    place(top + left, rect(width: kante, height: kante, radius: kante * 0.17,
      stroke: none, fill: farbe))
  })

#let riso-kopf-oben = 22pt

#let riso-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  let unten(c) = text(..font-args(t.title-font), size: t.title-size * k,
                      weight: t.weight, fill: c, s.title)
  am-anfang(top, m, dy: riso-kopf-oben * k, block(width: innen(geo), {
    block(above: 0pt, below: 9pt * k, doppelt(t, titel, unten, k))
    // Die beiden Punktreihen unter dem Kopf des Blatts.
    rect(width: 100%, height: 14pt * k, stroke: none,
         fill: raster(riso-pink.transparentize(25%), abstand: 7pt * k, radius: 1.35pt * k))
  }))
}

#let riso-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dx: 4pt * k, dy: -15pt * k,
    [#riso-marke(str(d.slide.number), t, size: 27pt * k) <ts-slide-number>])
}

#let riso-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Ein Rasterkreis in Pink, ein voller in der Fachfarbe, leicht verrutscht.
  am-ende(top, none, dx: 34pt * k, dy: 30pt * k, {
    circle(radius: 104pt * k, stroke: none, fill: raster(riso-pink, abstand: 8pt * k, radius: 1.9pt * k))
    place(top + left, dx: 56pt * k, dy: 52pt * k,
          circle(radius: 76pt * k, stroke: none, fill: t.accent.transparentize(15%)))
  })
  let zeile = subject-line(kuerzel(t))
  let breite = innen(geo) * 0.72
  // Beide Farblagen brechen gleich um, sie messen dasselbe.
  let gross(c, f, body) = context ausgewogen(breite,
    text(..font-args(t.title-font), 54pt * k * f, weight: 700, fill: c, body))
  am-anfang(top, m, dy: geo.height * 0.23, block(width: breite, eingepasst(
    geo.height * 0.77 - titel-fuss(geo) - 14pt * k, breite, f => {
    if zeile != none {
      text(17pt * k, weight: 700, tracking: 0.14em,
           fill: ton(riso-pink.darken(25%), t.paper), upper(zeile))
      v(18pt * k)
    }
    set par(leading: 0.35em)
    doppelt(t, gross(riso-druck(t), f, [#s.title <ts-title-slide-title>]),
            c => gross(c, f, s.title), k)
    v(16pt * k)
    rect(width: 100%, height: 16pt * k, stroke: none,
         fill: raster(riso-pink.transparentize(25%), abstand: 8pt * k, radius: 1.5pt * k))
    v(18pt * k)
    text(25pt * k, fill: t.ink, untertitel(s))
  })))
  if kuerzel(t) != none {
    let d = 6pt * k
    let form(fill, tf) = marke(kuerzel(t), fill: fill, text-fill: tf, size: 24pt * k,
      radius: 0.3em, font: t.title-font, inset: (x: 0.6em, y: 0.5em))
    am-ende(bottom, m, dy: -m.bottom - d, box({
      place(top + left, dx: d, dy: d, form(raster(riso-pink, abstand: 4pt * k,
                                                   radius: 1.25pt * k), rgb(0, 0, 0, 0)))
      form(t.accent, auf(t.accent))
    }))
  }
  am-anfang(bottom, m, dy: -m.bottom, text(18pt * k, fill: t.muted, unterzeile(s)))
}

#let riso-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "section")
  place(top + left, rect(width: 100%, height: 100%, stroke: none,
    fill: raster(riso-pink.transparentize(55%), abstand: 11pt * k, radius: 2pt * k)))
  let n = abschnitt-nr(s)
  let breite = innen(geo) - 40pt * k - 68pt * k
  let gross(c, body) = context {
    let satz = text(..font-args(t.title-font),
      ebenen-groesse(50pt, s.at("depth", default: 1), k), weight: 700, fill: c, body)
    if measure(satz).width <= breite { satz } else { ausgewogen(breite, satz) }
  }
  // Der Block gibt nur die Grenze, an der ein langer Titel umbricht; die
  // Fläche bleibt so breit wie er.
  am-anfang(horizon, m, dx: 20pt * k, block(width: innen(geo) - 40pt * k, box(fill: t.paper,
    stroke: 2.4pt * k + t.accent, inset: (x: 34pt * k, y: 32pt * k), {
    set par(leading: 0.4em)
    if n != none {
      block(above: 0pt, below: 26pt * k, riso-marke(str(n), t, size: 52pt * k))
    }
    doppelt(t, gross(riso-druck(t), [#s.title <ts-section-slide-title>]),
            c => gross(c, s.title), k)
  })))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Quadrate abwechselnd in beiden Druckfarben, Tabellen im farbigen Raster mit
/// rosa Kopfzeile, Code neben einem Streifen Rasterpunkte.
#let riso-rumpf(t, body) = {
  let quadrat(g, ..a) = box(width: g, height: g, baseline: -(0.36em - g / 2), ..a)
  let linie = t.accent.lighten(20%)
  rumpf-regeln(t, body,
    marker: (quadrat(0.44em, fill: t.accent),
             quadrat(0.36em, fill: riso-pink),
             quadrat(0.28em, stroke: 1.4pt + t.accent)),
    nummer: n => in-zeile(riso-marke(str(n), t)),
    buchstabe: n => text(..font-args(t.title-font), weight: 700, fill: riso-druck(t), numbering("a)", n)),
    abstand: 0.95em,
    enum-spacing: 1.25em,
    table-stroke: 1.3pt + linie,
    table-inset: (x: 0.7em, y: 0.66em),
    table-fill: (x, y) => if y == 0 { hauch(t, riso-pink, anteil: 20%) },
    code: it => block(width: 100%, inset: (left: 14pt), stroke: none,
      fill: raster(riso-pink.transparentize(15%), abstand: 7pt, radius: 1.5pt),
      block(width: 100%, above: 0pt, below: 0pt, fill: riso-hell(t, t.accent),
            inset: (x: 20pt, y: 18pt), text(1.12em, it))),
    heading: it => block(above: 1.35em, below: 0.85em, sticky: true,
      text(..font-args(t.title-font), 1.12em, weight: 700, fill: t.ink,
        highlight(fill: hauch(t, riso-pink, anteil: 45%), top-edge: "x-height",
                  bottom-edge: -0.12em, extent: 0.15em, it.body))),
  )
}

/// Rahmen in der Farbe der Art, der Titel auf einem Papierstück im Rasterband
/// darüber. Beim Merksatz ist das Band rosa und der Rahmen dicker.
#let riso-callout(t, k) = {
  // Was der Kasten ist, sagt die Art oder der Titel: `title: [Achtung]` sieht
  // aus wie `kind: "warning"`. Neben einer roten oder orangen Fachfarbe sind
  // Achtung, Gefahr und Fehler Warngelb, die Fläche dann kräftiger.
  let art = kasten-art(k)
  let farbe = kasten-farbe(t, k, farben: warn-farben(t))
  let gelb = farbe == warngelb
  let memo = k.kind == "memo" and art in (none, "memo", "task")
  let dicke = if memo or gelb { 3pt } else { 1.8pt }
  let radius = sonst(k.radius, 0pt)
  let schrift = riso-schrift(t, farbe, t.paper)
  let punkte = if memo { riso-pink.transparentize(35%) } else if gelb { farbe } else { farbe.transparentize(50%) }
  kasten("callout", width: k.width, radius: radius,
    fill: sonst(k.fill, if gelb { hauch(t, farbe, anteil: 24%) } else { riso-hell(t, farbe) }),
    stroke: sonst(k.stroke, dicke + farbe),
    // Die Bänder liegen innerhalb des Rahmens, sonst deckten sie ihn zu.
    inset: dicke / 2,
    {
      if k.title != none {
        let zeile = text(..font-args(t.title-font), weight: 700, fill: schrift, k.title)
        block(width: 100%, above: 0pt, below: 0pt, sticky: true, fill: t.paper,
              radius: if type(radius) == dictionary { 0pt } else { (top: radius) },
          block(width: 100%, above: 0pt, below: 0pt, inset: (x: 0.2em, y: 0.27em),
                fill: raster(punkte, abstand: 7pt, radius: 1.4pt), text(0.86em,
            box(fill: t.paper, inset: (x: 0.6em, y: 0.16em), {
              set text(top-edge: "ascender", bottom-edge: "descender")
              if art == none { zeile } else {
                marken-zeile(callout-symbol(art, schrift, size: 1.05em), zeile, abstand: 0.45em)
              }
            }))))
      }
      block(width: 100%, above: 0pt, below: 0pt,
            inset: sonst(k.inset, (x: 0.8em, top: if k.title == none { 0.7em } else { 0.55em }, bottom: 0.62em)),
            k.body)
    })
}

/// Eine Karte: Papier mit Rasterschatten in Pink, wie die Marken, darin der
/// Kopf einer Aufgabe des Blatts.
#let riso-card(t, k) = {
  let grund = sonst(k.fill, t.surface)
  let zeichen = if k.number != none { riso-marke(str(k.number), t, farbe: k.color) }
  kasten("card", width: k.width, radius: sonst(k.radius, 0pt), fill: grund,
    stroke: sonst(k.stroke, 1.8pt + k.color),
    schatten: (8pt, raster(riso-pink, abstand: 4pt, radius: 1.2pt, relative: "parent")),
    inset: sonst(k.inset, (x: 0.75em, top: 0.78em, bottom: 0.7em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body, abstand: 0.7em) }
    } else {
      let zeile = text(..font-args(t.title-font), 0.94em, weight: 700,
        fill: if zeichen == none { riso-schrift(t, k.color, if type(grund) == color { grund } else { t.paper }) }
              else { t.ink }, k.title)
      block(above: 0pt, below: 0.82em, sticky: true,
        if zeichen == none { zeile } else { marken-zeile(zeichen, zeile, abstand: 0.7em) })
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b, titel)

// Wie im Zweifarbdruck: Fachfarbe plus Pink, Rasterpunkte, Slab-Schrift.
#let thema = schul-theme(
  paper: rgb("#fdfaf4"), ink: luma(25), strong: luma(25), muted: luma(95),
  surface: rgb("#fdfaf4"), border: luma(215),
  font: ("PT Sans",), title-font: ("Rockwell",), size: 23.5pt, title-size: 34pt,
  weight: 700,
  // Die Marke samt Schatten steht im Fuß; ein Kasten endet darüber.
  foot-gap: 46pt, foot-cover: true,
  header: riso-kopf, band-height: riso-kopf-oben + 25pt + 9pt + 14pt + 11pt,
  title-fill: riso-druck, footer: riso-fuss,
  title-slide: riso-titel, section: riso-abschnitt,
  // Auf den Rasterpunkten ist farbige Schrift in dieser Größe zu blass.
  back-fill: p => p.ink, back-paper: p => p.paper,
  setup: riso-rumpf, card: riso-card, callout: riso-callout, body-position: 38%,
)
