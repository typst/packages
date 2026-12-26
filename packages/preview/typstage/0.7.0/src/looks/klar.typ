// Das Unterrichts-Theme `klar`.
//
// Gehört zum gleichnamigen Theme des Pakets `arbeitsblatt`; dessen Blatt ist
// der Maßstab. `looks.typ` liest hier zwei Namen: `thema` und `kopf-satz`.
// Gemeinsame Bausteine stehen in `gemein.typ`.

#import "../config.typ": margins
#import "../themes.typ": (contrast, datum, ebenen-groesse, eingepasst, font-args, grund, lesbar, stapel,
                       theme, titel-fuss)
#import "../richtung.typ": am-anfang, am-ende
#import "../richtung.typ": von-rechts
#import "helfer.typ": *

// ═══════════════════════════════════════════════════════════════════════════
//  klar: Linien statt Flächen, quadratische Marken, viel Weißraum
// ═══════════════════════════════════════════════════════════════════════════

/// `farbe` als Schrift auf `grund`. Eine helle Farbe (unter 3:1 gegen Weiß, etwa
/// ein gelbes `accent:`) würde beim Abdunkeln oliv; auf hellem Grund steht
/// dafür Tinte, und die Farbe bleibt in Marken, Linien und Flächen.
#let klar-ton(farbe, grund) = if contrast(farbe, white) < 3 and contrast(black, grund) > contrast(white, grund) {
  luma(30)
} else { ton(farbe, grund) }

/// Die quadratische Marke des Blatts, `size` ist ihre Kantenlänge.
#let klar-kachel(body, t, size: 1.3em) = kachel(body, t.accent, size: size, radius: 0.08em)

#let klar-kopf-oben = 26pt

#let klar-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: klar-kopf-oben * k, block(width: innen(geo), {
    block(below: 13pt * k, titel)
    line(length: 100%, stroke: 1.2pt * k + t.border)
  }))
}

#let klar-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -12pt * k,
    [#klar-kachel(str(d.slide.number), t, size: 25pt * k) <ts-slide-number>])
}

#let klar-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let zeile = subject-line(kuerzel(t))
  am-anfang(top, m, dy: geo.height * 0.25, block(width: innen(geo), eingepasst(
    geo.height - geo.height * 0.25 - titel-fuss(geo) - 16pt * k, innen(geo), f => {
    grid(columns: (1fr, auto), column-gutter: 24pt * k,
      align: (start + bottom, end + bottom),
      stack(spacing: 18pt * k,
        if zeile != none {
          text(17pt * k, weight: 600, tracking: 0.14em, fill: klar-ton(t.accent, t.paper), upper(zeile))
        },
        text(..font-args(t.title-font), 46pt * k * f, weight: 700, fill: t.ink,
             [#s.title <ts-title-slide-title>]),
      ),
      if kuerzel(t) != none {
        marke(kuerzel(t), fill: t.accent, text-fill: auf(t.accent), size: 21pt * k,
              radius: 2pt * k, inset: (x: 0.6em, y: 0.5em))
      },
    )
    v(22pt * k)
    line(length: 100%, stroke: 1.2pt * k + t.border)
    v(22pt * k)
    text(25pt * k, fill: t.muted, untertitel(s))
  })))
  am-anfang(bottom, m, dy: -m.bottom, text(18pt * k, fill: t.muted, unterzeile(s)))
}

#let klar-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "section")
  let n = abschnitt-nr(s)
  let zeichen = if n != none { klar-kachel(str(n), t, size: 58pt * k) } else {
    box(width: 58pt * k, height: 58pt * k, fill: t.accent, radius: 2pt * k)
  }
  am-anfang(horizon, m, block(width: innen(geo), {
    text(..font-args(t.title-font), ebenen-groesse(46pt, s.at("depth", default: 1), k),
         weight: 700, fill: t.ink,
         marken-zeile(zeichen, abstand: 24pt * k, [#s.title <ts-section-slide-title>]))
    v(34pt * k)
    line(length: 100%, stroke: 1.2pt * k + t.border)
  }))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Eine Kante an der Seite, an der die Schrift beginnt, als Strich und als
/// Innenabstand: `vorn` dort, `hinten` gegenüber.
#let klar-seiten(vorn, hinten, ..mehr) = {
  let (a, b) = if von-rechts() { ("right", "left") } else { ("left", "right") }
  ((a): vorn, (b): hinten, ..mehr.named())
}

/// Listen mit Quadraten, Aufzählungen mit Kacheln wie die Aufgaben des
/// Blatts, feine graue Tabellenlinien, Zwischenüberschriften mit Linie.
#let klar-rumpf(t, body) = {
  let farbe = klar-ton(t.accent, t.paper)
  let quadrat(g, ..a) = box(width: g, height: g, baseline: -(0.36em - g / 2), ..a)
  // Medium statt Buch: an der Wand trägt der dünne Schnitt nicht. `strong`
  // bleibt damit bei 700.
  set text(weight: 500)
  set strong(delta: 200)
  rumpf-regeln(t, body,
    marker: (quadrat(0.4em, fill: t.accent),
             quadrat(0.32em, stroke: 1.4pt + t.accent),
             quadrat(0.2em, fill: t.muted)),
    table-inset: (x: 0.7em, y: 0.62em),
    nummer: n => in-zeile(klar-kachel(str(n), t)),
    // Das feine Raster des Blatts; unter der Kopfzeile eine Linie in der
    // Fachfarbe, damit sie auch von hinten als Kopf zu erkennen ist.
    table-stroke: (x, y) => (
      rest: 1pt + color.mix((t.border, 50%), (t.muted, 50%)),
      ..if y == 0 { (bottom: 2.2pt + t.accent) },
      ..if y == 1 { (top: 2.2pt + t.accent) },
    ),
    // Kante und Tönung des Merksatzes, ohne dessen Rahmen.
    code: it => block(width: 100%, fill: hauch(t, t.accent, anteil: 6%), stroke: klar-seiten(6pt + t.accent, none),
                      inset: klar-seiten(22pt, 18pt, y: 18pt), text(1.12em, weight: 400, it)),
    heading: it => block(above: 1.3em, below: 0.8em, sticky: true, grid(
      columns: (auto, 1fr), column-gutter: 0.6em, align: horizon,
      text(1.05em, weight: 700, fill: farbe, it.body),
      line(length: 100%, stroke: 1.2pt + hauch(t, t.accent, anteil: 50%)))),
  )
}

/// Die Titelzeile eines Kastens: Symbol und Versalien in der Farbe der Art.
#let klar-kastentitel(titel, symbol, farbe) = {
  let inhalt = text(weight: 700, fill: farbe, tracking: 0.02em, upper(titel))
  block(above: 0pt, below: 0.75em, sticky: true, text(0.74em,
    if symbol == none { inhalt } else {
      marken-zeile(callout-symbol(symbol, farbe, size: 1.05em), inhalt, abstand: 0.4em)
    }))
}

/// Art, Symbol und Farbe eines Kastens. Nennt nur der Titel die Art
/// (`title: [Achtung]`), sieht er aus wie mit `kind:`.
/// Neben einer roten oder orangen Fachfarbe sind Warnungen gelb.
#let klar-art(t, k) = {
  let genannt = k.icon == none and k.meaning != none and k.meaning in callout-colors
  k + (color: kasten-farbe(t, k, farben: warn-farben(t))) + if genannt { (kind: k.meaning, icon: k.meaning) }
}

/// Merksatz mit Rahmen, Balken und leichter Fläche, Warnungen mit Rahmen und
/// Fläche ringsum; jede andere Art nur mit der Linie links, wie auf dem Blatt.
#let klar-callout(t, k) = {
  let k = klar-art(t, k)
  let memo = k.kind == "memo"
  // Eine dünne gelbe Linie auf Weiß ginge an der Wand unter, und mit ihr die
  // Warnung.
  let warnt = k.kind in ("warning", "danger", "error")
  let flaeche = if memo { hauch(t, k.color, anteil: 6%) }
    else if warnt { hauch(t, k.color, anteil: if k.color == warngelb { 24% } else { 10% }) }
  let farbe = klar-ton(k.color, if flaeche != none { flaeche } else { t.paper })
  let rahmen = 1pt + hauch(t, k.color, anteil: 70%)
  kasten("callout", width: k.width, radius: sonst(k.radius, 0pt),
    fill: sonst(k.fill, flaeche),
    stroke: sonst(k.stroke, if memo { klar-seiten(6pt + k.color, rahmen, y: rahmen) }
                            else if warnt { 2pt + k.color }
                            else { klar-seiten(3.5pt + k.color, none) }),
    // In `em`: mit kleinerer Schrift rückt auch der Rand zusammen.
    inset: sonst(k.inset, if memo { klar-seiten(0.96em, 0.78em, y: 0.7em) }
                          else if warnt { (x: 0.78em, y: 0.7em) }
                          else { klar-seiten(0.87em, 0pt, y: 0.22em) }),
    {
      if k.title != none { klar-kastentitel(k.title, k.icon, farbe) }
      k.body
    })
}

/// Eine Karte: feiner Rahmen, darin der Titel über einer Linie in der
/// Fachfarbe. Mit Nummer sieht sie aus wie die Aufgabe des Blatts.
#let klar-card(t, k) = {
  let grund = sonst(k.fill, t.surface)
  let zeichen = if k.number != none { klar-kachel(str(k.number), t + (accent: k.color)) }
  kasten("card", width: k.width, radius: sonst(k.radius, 2pt), fill: grund,
    stroke: sonst(k.stroke, 1pt + t.border),
    inset: sonst(k.inset, (x: 0.78em, top: 0.78em, bottom: 0.74em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body) }
    } else {
      let zeile = text(weight: 700,
        fill: if zeichen == none { klar-ton(k.color, if type(grund) == color { grund } else { t.paper }) }
              else { t.ink }, k.title)
      block(above: 0pt, below: 0.5em,
        if zeichen == none { zeile } else { marken-zeile(zeichen, zeile) })
      block(above: 0pt, below: 0.72em,
        line(length: 100%, stroke: 1.2pt + hauch(t, k.color, anteil: 50%)))
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b, titel)

// Sparsam und modern: Linien statt Flächen, viel Weißraum, quadratische Marken.
#let thema = schul-theme(
  paper: white, ink: luma(30), strong: luma(30), muted: luma(100),
  border: luma(205),
  font: ("Avenir Next",), size: 23pt, title-size: 33pt, weight: 700,
  // Die Kachel steht im Fuß; ein Kasten über die volle Breite endet darüber.
  foot-gap: 42pt,
  header: klar-kopf, band-height: klar-kopf-oben + 24pt + 13pt + 1pt + 21pt,
  title-fill: p => p.ink, back-fill: p => klar-ton(p.accent, p.paper), footer: klar-fuss, box: "bar",
  title-slide: klar-titel, section: klar-abschnitt,
  setup: klar-rumpf, card: klar-card, callout: klar-callout, body-position: 38%,
)
