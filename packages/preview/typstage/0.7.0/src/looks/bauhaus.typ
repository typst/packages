// Das Unterrichts-Theme `bauhaus`.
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
//  bauhaus: Kreis, Quadrat, Dreieck
// ═══════════════════════════════════════════════════════════════════════════

#let bauhaus-grau = luma(70)

/// Das Grau der Quadrate und feinen Linien; auf dunklem Papier heller.
#let grau(t) = if contrast(bauhaus-grau, t.paper) > 3 { bauhaus-grau } else {
  color.mix((t.ink, 55%), (t.paper, 45%), space: rgb)
}

/// `lesefarbe` mit etwas höherer Grenze, für das getönte Papier und die Fläche.
#let bauhaus-schrift = lesefarbe.with(grenze: 2.4)

/// Die Nummernmarke des Blatts. Die Form wechselt mit der Nummer: 1 Kreis,
/// 2 Quadrat, 3 Dreieck, 4 Kreis … `size` ist der Durchmesser des Kreises.
/// Die Ziffern stehen in Futura: die Eins der Gill Sans ist von einem I kaum
/// zu unterscheiden. Die Ziffer liegt auf halber Höhe der Marke; das Dreieck
/// ist um sie herum gelegt, schließt links mit den anderen Formen ab und ragt
/// oben und rechts weiter hinaus. `formen: 2` lässt es weg: im Fuß stehen
/// zweistellige Zahlen, für die ist in ihm kein Platz.
#let form(n, body, farbe, size: 1.45em, formen: 3) = context {
  let g = size.to-absolute()
  let f = calc.rem(calc.max(n, 1) - 1, formen)
  let lang = n > 9
  box(width: g, height: g, {
    if f == 0 { place(top + left, circle(radius: g / 2, fill: farbe, stroke: none)) }
    else if f == 1 {
      place(top + left, dx: g * 0.04, dy: g * 0.04,
            rect(width: g * 0.92, height: g * 0.92, fill: farbe, stroke: none, radius: 0pt))
    } else {
      place(top + left, polygon(fill: farbe, stroke: none,
        (g * 0.58, -g * 0.29), (g * 1.16, g * 0.85), (0pt, g * 0.85)))
    }
    place(center + horizon, dx: if f == 2 { g * 0.08 } else { 0pt }, dy: if f == 2 { g * 0.05 } else { 0pt },
      text(font: "Futura", size: g * if f == 2 { if lang { 0.42 } else { 0.55 } } else { if lang { 0.54 } else { 0.62 } },
      weight: 700, tracking: 0pt, fill: auf(farbe), top-edge: "cap-height", bottom-edge: "baseline", body))
  })
}

/// Das Signet: Kreis, Quadrat, Dreieck, angeordnet wie auf dem Blatt.
#let signet(t, g) = box(width: g, height: g, {
  place(top + left, circle(radius: g * 0.32, fill: t.accent, stroke: none))
  place(bottom + left, dx: g * 0.07, rect(width: g * 0.4, height: g * 0.4, fill: grau(t), stroke: none))
  place(bottom + right, polygon(fill: t.accent.lighten(45%), stroke: none,
    (g * 0.235, 0pt), (g * 0.47, g * 0.41), (0pt, g * 0.41)))
})

/// Ein Viertelkreis für die Ecke oben am Zeilenanfang. Braucht einen Kontext.
#let viertel(r, farbe) = box(width: r, height: r, clip: true,
  place(top + left, dx: if von-rechts() { 0pt } else { -r }, dy: -r, circle(radius: r, fill: farbe, stroke: none)))

/// Die Linie des Kopfs: ein Drittel kräftig in der Fachfarbe, der Rest fein.
#let bauhaus-linie(t, k, farbe: auto, dick: 5pt) = grid(columns: (35%, 1fr), align: horizon,
  line(length: 100%, stroke: dick * k + if farbe == auto { t.accent } else { farbe }),
  line(length: 100%, stroke: 1.2pt * k + grau(t)))

/// Das Signet und der Titel daneben.
/// Der Titel steht mit
/// der ersten Zeile auf der Grundlinie des Signets und wächst nach unten.
#let bauhaus-zeile(t, titel, k) = context {
  let g = 37pt * k
  let zeile = measure(text(..font-args(t.title-font), size: t.title-size * k, weight: t.weight, "H")).height
  grid(columns: (auto, 1fr), column-gutter: 13pt * k, align: left + top,
    signet(t, g), block(above: 0pt, below: 0pt, inset: (top: calc.max(g - zeile, 0pt)), titel))
}

#let bauhaus-kopf(t, titel, geo, s) = {
  let k = geo.scale
  let m = margins(geo)
  am-anfang(top, m, dy: 17pt * k, block(width: innen(geo), {
    block(below: 12pt * k, bauhaus-zeile(t, titel, k))
    bauhaus-linie(t, k)
  }))
}

#let bauhaus-fuss(t, d, geo) = {
  let k = geo.scale
  am-ende(bottom, margins(geo), dy: -12pt * k,
    [#form(d.slide.number, str(d.slide.number), t.accent, size: 28pt * k, formen: 2) <ts-slide-number>])
}

#let bauhaus-titel(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "title")
  // Am Zeilenende das Signet des Blatts, groß wie ein Plakat.
  let g = 290pt * k
  am-ende(top, m, dy: 50pt * k, signet(t, g))
  let zeile = subject-line(kuerzel(t))
  let b = innen(geo) - g - 34pt * k
  let oben = geo.height * 0.2
  am-anfang(top, m, dy: oben, block(width: b, eingepasst(
    geo.height - oben - titel-fuss(geo) - 10pt * k, b, f => {
    set par(leading: 0.38em, justify: false)
    if zeile != none {
      block(above: 0pt, below: 20pt * k,
        text(17pt * k, weight: 600, tracking: 0.16em, fill: bauhaus-schrift(t, t.accent, t.paper), upper(zeile)))
    }
    block(above: 0pt, below: 24pt * k,
      context ausgewogen(b, text(..font-args(t.title-font), 52pt * k * f, weight: 700, fill: t.ink,
           [#s.title <ts-title-slide-title>])))
    block(above: 0pt, below: 24pt * k, width: 100%, bauhaus-linie(t, k, dick: 6pt))
    set par(leading: 0.55em)
    block(above: 0pt, below: 0pt, text(25pt * k, fill: t.muted, untertitel(s)))
  })))
  if kuerzel(t) != none {
    am-ende(bottom, m, dy: -m.bottom, marke(kuerzel(t), fill: t.accent, text-fill: auf(t.accent),
      size: 21pt * k, radius: 0pt, inset: (x: 0.6em, y: 0.5em)))
  }
  am-anfang(bottom, m, dy: -m.bottom, text(19pt * k, fill: t.muted, unterzeile(s)))
}

#let bauhaus-abschnitt(t, s, geo) = {
  let k = geo.scale
  let m = margins(geo)
  grund(t.paper, "section")
  place(top + start, context viertel(230pt * k, t.accent))
  // Unten am Zeilenende Quadrat und Dreieck, wie sie im Signet nebeneinander stehen.
  // Trägt die Folie den Verweis zum Verzeichnis, sind sie kleiner und lassen
  // ihm darunter eine Zeile frei.
  context {
    let (e, unten) = if mit-rueckverweis(s) { (0.8 * k, m.bottom + 17pt * k) } else { (k, m.bottom) }
    am-ende(bottom, m, dy: -unten, polygon(fill: t.accent.lighten(45%), stroke: none,
      (47pt * e, 0pt), (94pt * e, 82pt * e), (0pt, 82pt * e)))
    am-ende(bottom, m, dx: 98pt * e, dy: -unten,
          rect(width: 80pt * e, height: 80pt * e, fill: grau(t), stroke: none))
  }
  let n = abschnitt-nr(s)
  let links = 236pt * k
  // Vom Anfang der Zeile eingerückt: der Titel steht neben dem Viertelkreis, die Nummer über ihm.
  am-anfang(horizon, m, dx: links - m.left, dy: -18pt * k, block(width: geo.width - links - m.right, {
    set par(leading: 0.42em, justify: false)
    if n != none { block(above: 0pt, below: 24pt * k, form(n, str(n), t.accent, size: 58pt * k)) }
    block(above: 0pt, below: 0pt,
      context ausgewogen(geo.width - links - m.right,
        text(..font-args(t.title-font), ebenen-groesse(48pt, s.at("depth", default: 1), k),
             weight: 700, fill: t.ink, [#s.title <ts-section-slide-title>])))
  }))
}

// ── Der Inhalt ───────────────────────────────────────────────────────────────

#let bauhaus-zelle = (x: 0.7em, y: 0.66em)

/// Listen mit Quadrat, Kreis und Dreieck je Ebene, Nummern in wechselnder
/// Form wie die Aufgaben des Blatts, Tabellen im grauen Raster unter einem
/// Balken, Zwischenüberschriften mit dem kurzen Balken.
#let bauhaus-rumpf(t, body) = {
  let g1 = grau(t)
  let zeichen(g, inhalt) = box(width: g, height: g, baseline: -(0.34em - g / 2), place(top + left, inhalt))
  rumpf-regeln(t, {
      // Gill Sans hat eine kleine x-Höhe; Fira Math passt dazu verkleinert.
      show math.equation.where(block: false): set text(size: 0.9em)
      // Der Balken über der Tabelle liegt an einem Kasten um sie und nicht in
      // ihren Linien: die liefen um die halbe Strichstärke seitlich hinaus.
      // Nur solange die Linien die des Themes sind.
      // Eine breite Tabelle baut `breite-tabelle` neu; dann kommt sie wieder.
      show table: it => if type(it.stroke) != function or enge-tabelle(it, bauhaus-zelle) { it } else {
        block(stroke: (top: 6pt + t.accent), inset: (x: 0.5pt), it)
      }
      body
    },
    marker: (
      zeichen(0.46em, rect(width: 0.46em, height: 0.46em, fill: t.accent, stroke: none)),
      zeichen(0.4em, circle(radius: 0.2em, fill: g1, stroke: none)),
      zeichen(0.42em, polygon(fill: t.accent.lighten(45%), stroke: none,
        (0.21em, 0.02em), (0.42em, 0.4em), (0em, 0.4em)))),
    nummer: n => in-zeile(form(n, str(n), t.accent)),
    buchstabe: n => text(weight: 700, fill: bauhaus-schrift(t, t.accent, t.paper), numbering("a)", n)),
    // Das Dreieck braucht über sich mehr Luft als Kreis und Quadrat.
    enum-spacing: 1.6em,
    table-stroke: (x, y) => 1pt + g1,
    table-inset: bauhaus-zelle,
    code: it => block(width: 100%, {
      block(above: 0pt, below: 18pt, bauhaus-linie(t, 1, farbe: g1))
      block(above: 0pt, below: 18pt, inset: (x: 4pt), text(1.15em, it))
      block(above: 0pt, below: 0pt, line(length: 100%, stroke: 1.2pt + g1))
    }),
    heading: it => block(above: 1.4em, below: 0.85em, sticky: true, {
      box(width: 1.1em, height: 0.32em, fill: t.accent, baseline: -0.18em)
      h(0.5em)
      text(1.1em, weight: 700, fill: t.ink, it.body)
    }),
  )
}

/// Der Kasten des Blatts: getönte Fläche, in der Ecke ein Viertelkreis mit
/// dem Symbol. Merke ist kräftiger getönt und steht auf einem Balken.
#let bauhaus-callout(t, k) = {
  // Was der Kasten ist, sagt die Art oder der Titel: `title: [Achtung]` sieht
  // aus wie `kind: "warning"`. Neben einer roten oder orangen Fachfarbe sind
  // Achtung, Gefahr und Fehler Warngelb, die Fläche dann kräftiger.
  let art = kasten-art(k)
  let farbe = kasten-farbe(t, k, farben: warn-farben(t))
  let gelb = farbe == warngelb
  let memo = k.kind == "memo" and art in (none, "memo", "task")
  let flaeche = hauch(t, farbe, anteil: if gelb { 24% } else if memo { 13% } else { 6% })
  // Ohne Symbol ist die Ecke kleiner, sonst sähe sie aus, als fehlte es.
  // In em, damit die Ecke mit kleiner gesetztem Text mitgeht.
  let r = if art == none { 0.95em } else { 1.8em }
  // Die Ecke liegt am Zeilenanfang, in einer Schrift von rechts also rechts.
  let ein = if art == none { 1.45em } else { 2.4em }
  let ecke = if von-rechts() { (right: ein, left: 0.75em) } else { (left: ein, right: 0.75em) }
  // Das Symbol ist keine Schrift: Weiß wie auf dem Blatt, solange es sich
  // mit etwa 3:1 abhebt.
  let zeichen = if contrast(white, farbe) >= 2.8 { white } else { auf(farbe) }
  kasten("callout", width: k.width, radius: sonst(k.radius, 0pt),
    fill: sonst(k.fill, flaeche),
    stroke: sonst(k.stroke, if memo { (bottom: 6pt + farbe) } else { none }),
    inset: sonst(k.inset, (..ecke, top: 0.5em, bottom: if memo { 0.78em } else { 0.6em })),
    // Mit eigenem Einzug ist links kein Platz für die Ecke.
    zier: if k.inset == auto {
      place(top + start, viertel(r, farbe))
      if art != none {
        place(top + start, dx: if von-rechts() { -0.33em } else { 0.33em }, dy: 0.29em, callout-symbol(art, zeichen, size: 0.75em))
      }
    },
    {
      if k.title != none {
        block(above: 0pt, below: 0.62em, sticky: true,
          text(0.8em, weight: 700, tracking: 0.03em, fill: bauhaus-schrift(t, farbe, flaeche), upper(k.title)))
      }
      k.body
    })
}

/// Eine Karte hängt an der Linie des Kopfs: links kräftig, rechts fein. Mit
/// Nummer steht davor deren Form wie bei der Aufgabe des Blatts.
#let bauhaus-card(t, k) = {
  let flaeche = hauch(t, k.color, anteil: 5%)
  let zeichen = if k.number != none {
    form(if type(k.number) == int { k.number } else { 1 }, str(k.number), k.color)
  }
  // Die Marke steht über der Zeile hinaus, das Dreieck am weitesten.
  // In em, damit die Luft mit kleiner gesetztem Text mitgeht.
  let oben = if zeichen == none { 0.98em } else if k.title == none { 1.53em } else { 1.32em }
  kasten("card", width: k.width, radius: sonst(k.radius, 0pt), fill: sonst(k.fill, flaeche),
    stroke: sonst(k.stroke, none),
    inset: sonst(k.inset, (x: 0.766em, top: oben, bottom: 0.766em)),
    zier: if k.stroke == auto {
      place(top + left, line(length: 100%, stroke: 1.2pt + grau(t)))
      place(top + start, rect(width: 35%, height: 6pt, fill: k.color, stroke: none, radius: 0pt))
    },
    if k.title == none {
      if zeichen == none { k.body } else { marken-rumpf(zeichen, k.body, abstand: 0.7em) }
    } else {
      let zeile = text(1.06em, weight: 700, fill: t.ink, k.title)
      block(above: 0pt, below: 0.9em, sticky: true,
        if zeichen == none { zeile } else { marken-zeile(zeichen, zeile, abstand: 0.7em) })
      k.body
    })
}

/// Die Titelzeile des Kopfs in der Breite `b`, messbar (siehe `kopf-satz` in
/// `looks.typ`).
#let kopf-satz(t, titel, k, b) = block(width: b, bauhaus-zeile(t, titel, k))

// Geometrisch: Kreis, Quadrat und Dreieck als Signet und Nummern, Viertelkreise
// in den Kastenecken.
#let thema = schul-theme(
  paper: white, ink: luma(25), strong: luma(25), muted: luma(90),
  border: luma(210),
  // Die Eins der Gill Sans ist ein bloßer Strich, „10“ liest sich als „I0“.
  // Ziffern stehen darum in Fira Sans, passend zu den Formeln in Fira Math.
  // Der Wortabstand und der Mittelpunkt auch: Gill Sans zieht ihn vor A, T, V, W und Y zu, und
  // „gemessen. Wir“ las sich wie ein Wort.
  font: ((name: "Fira Sans", covers: regex("[0-9 \u{a0}·]")), "Gill Sans"), size: 23.5pt, title-size: 35pt, weight: 700,
  // Das Dreieck im Fuß ragt über seine Marke hinaus.
  foot-gap: 46pt, foot-cover: true,
  header: bauhaus-kopf, band-height: 17pt + 37pt + 12pt + 5pt + 17pt,
  title-fill: p => p.ink, footer: bauhaus-fuss,
  title-slide: bauhaus-titel, section: bauhaus-abschnitt,
  back-fill: p => bauhaus-schrift(p, p.accent, p.paper),
  setup: bauhaus-rumpf, card: bauhaus-card, callout: bauhaus-callout, body-position: 38%,
)
