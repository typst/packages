// Das Unterrichts-Theme `atlas`.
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
//  atlas: Titelkarte in der Fachfarbe, Reiter, getönte Flächen, runde Ecken
// ═══════════════════════════════════════════════════════════════════════════

/// `farbe` als Schrift auf `grund`. Eine helle Farbe (unter 3:1 gegen Weiß, etwa
/// ein gelbes `accent:`) würde beim Abdunkeln oliv; auf hellem Grund steht
/// dafür Tinte, und die Farbe bleibt in Marken, Linien und Flächen.
#let atlas-ton(farbe, grund) = if contrast(farbe, white) < 3 and contrast(black, grund) > contrast(white, grund) {
  luma(30)
} else { ton(farbe, grund) }

/// Schriftfarbe auf der Titelkarte: Weiß, nur auf einem hellen `accent:` des
/// Decks (Gelb) nicht.
#let atlas-schrift(p) = if contrast(p.accent, white) < 3 { auf(p.accent) } else { white }

/// Die Kreise liegen als Schleier auf der Karte.
#let atlas-schleier = 11%

/// Die Fläche der Karte: die Fachfarbe, so weit abgedunkelt, dass die Schrift
/// auch dort 4,5:1 hat, wo sie über einen hellen Kreis läuft.
#let atlas-grund(p) = {
  if atlas-schrift(p) != white { return p.accent }
  let c = p.accent
  let i = 0
  while i < 40 and contrast(white, color.mix((c, 100% - atlas-schleier), (white, atlas-schleier), space: rgb)) < 4.5 {
    i += 1
    c = p.accent.darken(i * 1.5%)
  }
  c
}

/// Eine Farbe als gefüllter Reiter mit weißer Schrift; Helles bleibt hell und
/// bekommt über `auf` dunkle Schrift.
#let atlas-satt(farbe) = if contrast(farbe, white) < 3 { farbe } else { ton(farbe, white, ziel: 4.6) }

/// Die Kachel des Blatts, `size` ist ihre Kantenlänge.
#let atlas-kachel(body, farbe, size: 1.36em) = kachel(body, atlas-satt(farbe), size: size, radius: 22%, schrift: 0.64)

/// Der kurze runde Strich unter den Überschriften des Blatts.
#let atlas-strich(farbe, breite: 2.1em, dicke: 0.18em) = box(
  width: breite, height: dicke, fill: farbe, radius: dicke / 2)

/// Eine Tönung, die sich auch auf dunklem Papier noch abhebt.
#let atlas-hauch(t, farbe, anteil: 8%) = hauch(t, farbe, anteil: if t.inverted { anteil * 2.2 } else { anteil })

/// Die Fläche in der Fachfarbe mit den beiden hellen Kreisen. Auf der
/// Titelfolie steht der Titel unten: dort liegen die Kreise über ihm (`oben`).
#let atlas-karte(t, breite, hoehe, k, radius: 12pt, gross: 1, oben: false) = block(
  width: breite, height: hoehe, fill: atlas-grund(t), radius: radius * k, clip: true, {
    // Nebeneinander, nie übereinander: sonst wäre die Schnittfläche zu hell
    // für weiße Schrift.
    place(top + right, dx: 40pt * k * gross, dy: -60pt * k * gross,
          circle(radius: 80pt * k * gross, fill: white.transparentize(100% - atlas-schleier)))
    if oben {
      place(top + right, dx: -122pt * k * gross, dy: -44pt * k * gross,
            circle(radius: 34pt * k * gross, fill: white.transparentize(100% - atlas-schleier)))
    } else { place(bottom + right, dx: -124pt * k * gross, dy: 30pt * k * gross,
          circle(radius: 40pt * k * gross, fill: white.transparentize(100% - atlas-schleier))) }
  })

#let atlas-hoehe = 54pt

#let atlas-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  // Ein Titel über mehrere Zeilen macht die Karte höher (`titel-mehr`).
  let h = atlas-hoehe * k + s.at("title-extra", default: 0pt)
  am-anfang(top, m, dy: 14pt * k, {
    atlas-karte(t, innen(geo), h, k, radius: 11pt)
    place(top + left, block(width: innen(geo), height: h, inset: (x: 20pt * k),
                            align(start + horizon, titel)))
  })
}

#let atlas-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -12pt * k,
    [#atlas-kachel(str(d.slide.number), t.accent, size: 26pt * k) <ts-slide-number>])
}

#let atlas-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  let h = geo.height * 0.56
  let zeile = subject-line(kuerzel(t))
  let schrift = atlas-schrift(t)
  am-anfang(top, m, dy: m.top, {
    atlas-karte(t, innen(geo), h, k, radius: 16pt, gross: 1.4, oben: true)
    place(top + left, block(width: innen(geo), height: h,
                            inset: (x: 30pt * k, y: 30pt * k),
      // Unten bündig über `align`, nicht über `rows: 100%`: das Raster soll
      // seine eigene Höhe haben, sonst gäbe es nichts zu messen.
      align(bottom, eingepasst(h - 60pt * k, innen(geo) - 60pt * k, f => grid(columns: (1fr, auto), column-gutter: 24pt * k,
        align: (start + bottom, end + bottom),
        stack(spacing: 18pt * k,
          if zeile != none {
            text(17pt * k, weight: 600, tracking: 0.1em, fill: schrift, upper(zeile))
          },
          text(..font-args(t.title-font), 46pt * k * f, weight: 700, fill: schrift,
               [#s.title <ts-title-slide-title>]),
        ),
        if kuerzel(t) != none {
          box(fill: white, radius: 7pt * k, inset: (x: 14pt * k, y: 11pt * k),
              text(22pt * k, weight: 700, fill: atlas-ton(t.accent, white), top-edge: "cap-height",
                   bottom-edge: "baseline", kuerzel(t)))
        },
      )))))
  })
  am-anfang(top, m, dy: m.top + h + 28pt * k, dx: 30pt * k,
    block(width: innen(geo) - 60pt * k,
          text(26pt * k, weight: 600, fill: atlas-ton(t.accent, t.paper), untertitel(s))))
  am-anfang(bottom, m, dy: -m.bottom, dx: 30pt * k,
    text(18pt * k, fill: t.muted, unterzeile(s)))
}

#let atlas-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  let schrift = atlas-schrift(t)
  let schleier = white.transparentize(100% - atlas-schleier)
  grund(atlas-grund(t), "section")
  place(top + right, dx: 60pt * k, dy: -90pt * k, circle(radius: 170pt * k, fill: schleier))
  place(bottom + left, dx: 260pt * k, dy: 60pt * k, circle(radius: 90pt * k, fill: schleier))
  let n = abschnitt-nr(s)
  am-anfang(horizon, m, dx: 30pt * k, block(width: innen(geo) - 60pt * k, stack(
    spacing: 24pt * k,
    if n != none {
      kachel(str(n), white, size: 54pt * k, radius: 22%, schrift: 0.64, text-fill: atlas-ton(t.accent, white))
    },
    text(..font-args(t.title-font), ebenen-groesse(48pt, s.at("depth", default: 1), k),
         weight: 700, fill: schrift, [#s.title <ts-section-slide-title>]),
    atlas-strich(schrift, breite: 84pt * k, dicke: 7pt * k),
  )))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

/// Eine Überschrift in der Fachfarbe mit dem kurzen Strich darunter.
#let atlas-ueberschrift(farbe, strich, body, below: 0.75em, above: 0pt) = block(
  above: above, below: below, sticky: true, {
    block(above: 0pt, below: 0.42em, text(weight: 700, fill: farbe, body))
    block(above: 0pt, below: 0pt, atlas-strich(strich))
  })

/// Punkte und Kacheln in der Fachfarbe, Tabellen im blauen Raster des Blatts
/// mit getönter Kopfzeile, Code im
/// runden Rahmen auf Papier: auf einer Tönung verlören die Farben der Syntax
/// ihren Kontrast.
#let atlas-rumpf(t, body) = {
  let kopfgrund = hauch(t, t.accent, anteil: 16%)
  let punkt(g, ..a) = box(width: g, height: g, radius: 50%, baseline: -(0.36em - g / 2), ..a)
  rumpf-regeln(t, body,
    marker: (punkt(0.36em, fill: t.accent), punkt(0.32em, stroke: 1.4pt + t.accent),
             punkt(0.2em, fill: t.muted)),
    nummer: n => in-zeile(atlas-kachel(str(n), t.accent)),
    table-stroke: 1.1pt + hauch(t, t.accent, anteil: 45%),
    table-fill: (x, y) => if y == 0 { kopfgrund },
    table-inset: (x: 0.7em, y: 0.66em),
    table-head: it => { set text(weight: 700, fill: atlas-ton(t.accent, kopfgrund)); set strong(delta: 0); it },
    code: it => block(width: 100%, stroke: 1.6pt + hauch(t, t.accent, anteil: 45%), radius: 10pt,
                      inset: (x: 22pt, y: 20pt), text(1.12em, it)),
    heading: it => atlas-ueberschrift(atlas-ton(t.accent, t.paper), t.accent, text(1.12em, it.body),
                                      above: 1.3em, below: 0.85em),
  )
}

/// Art, Symbol und Farbe eines Kastens. Nennt nur der Titel die Art
/// (`title: [Achtung]`), sieht er aus wie mit `kind:`.
/// Neben einer roten oder orangen Fachfarbe sind Warnungen gelb.
#let atlas-art(t, k) = {
  let genannt = k.icon == none and k.meaning != none and k.meaning in callout-colors
  k + (color: kasten-farbe(t, k, farben: warn-farben(t))) + if genannt { (kind: k.meaning, icon: k.meaning) }
}

/// Ein Kasten mit Reiter: Symbol und Titel weiß auf der Farbe der Art, darunter
/// die getönte Fläche. Der Merksatz ist weiß und trägt den Rand des Reiters.
#let atlas-callout(t, k) = {
  let k = atlas-art(t, k)
  let memo = k.kind == "memo"
  let satt = atlas-satt(k.color)
  // Ein heller Akzent bleibt, wie er ist: dunkler würde Gelb oliv.
  let satt = if memo and not k.own-color and not t.inverted and contrast(satt, white) >= 3 { satt.darken(12%) } else { satt }
  let strich = if memo { 2.4pt } else { 0pt }
  let reiter = box(fill: satt, radius: (top: 8pt), inset: (x: 0.54em, top: 0.33em, bottom: 0.33em - strich / 2),
    outset: (left: strich / 2), text(0.8em, weight: 700, fill: auf(satt),
      top-edge: "cap-height", bottom-edge: "baseline", {
        if k.icon != none { in-zeile(callout-symbol(k.icon, auf(satt), size: 1em)); h(0.45em) }
        k.title
      }))
  let titel = k.title != none
  let hoehe = if titel { measure(reiter).height } else { 0pt }
  let rund = 10pt
  // In `em`: mit kleinerer Schrift rückt auch der Rand zusammen.
  let seite = 0.75em.to-absolute()
  // Der Reiter sitzt an der Seite, an der die Schrift beginnt.
  let ecke = if von-rechts() { "top-right" } else { "top-left" }
  kasten("callout", width: k.width,
    radius: sonst(k.radius, if titel { ((ecke): 0pt, rest: rund) } else { rund }),
    fill: sonst(k.fill, if memo { t.paper } else { atlas-hauch(t, k.color, anteil: 12%) }),
    stroke: sonst(k.stroke, if memo { strich + satt } else { none }),
    inset: sonst(k.inset, (x: seite, y: 0.58em)),
    rand: (top: hoehe),
    // Bricht ein langer Titel um, wächst der Reiter nach unten in den Kasten,
    // und der Text rückt um diese Zeilen nach (`mehr`).
    zier: if titel { place(top + start, reiter) },
    {
      if titel { block(above: 0pt, below: 0pt, layout(platz => {
        let mehr = measure(width: platz.width + 2 * seite, reiter).height - hoehe
        if mehr > 0.1pt { block(above: 0pt, below: 0pt, height: mehr) }
      })) }
      k.body
    })
}

/// Eine Karte: getönte Fläche ohne Rand, der Titel in der Fachfarbe über dem
/// kurzen Strich; mit Nummer wie die Aufgabe des Blatts.
#let atlas-card(t, k) = {
  let flaeche = sonst(k.fill, atlas-hauch(t, k.color))
  let grund = if type(flaeche) == color { flaeche } else { t.paper }
  let zeichen = if k.number != none { atlas-kachel(str(k.number), k.color) }
  kasten("card", width: k.width, radius: sonst(k.radius, 12pt), fill: flaeche,
    stroke: sonst(k.stroke, none), inset: sonst(k.inset, (x: 0.83em, top: 0.75em, bottom: 0.67em)),
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body) }
    } else {
      if zeichen == none {
        atlas-ueberschrift(atlas-ton(k.color, grund), atlas-satt(k.color), text(1.08em, k.title))
      } else {
        block(above: 0pt, below: 1em, text(1.08em, weight: 700, fill: t.ink, marken-zeile(zeichen, k.title)))
      }
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b - 40pt * k, titel)

// Farbig wie ein modernes Schulbuch: Titelkarte in der Fachfarbe, runde Ecken.
#let thema = schul-theme(
  paper: white, ink: luma(30), strong: luma(30), muted: luma(100),
  surface: luma(247), border: luma(222),
  font: ("Myriad Pro",), size: 24pt, title-size: 33pt, weight: 700,
  foot-gap: 42pt,
  header: atlas-kopf, band-height: 14pt + atlas-hoehe + 18pt,
  title-fill: p => atlas-schrift(p), back-fill: p => atlas-schrift(p), footer: atlas-fuss,
  title-slide: atlas-titel, section: atlas-abschnitt,
  setup: atlas-rumpf, card: atlas-card, callout: atlas-callout, body-position: 38%,
)
