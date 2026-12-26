// Beispiel: Advanced Organizer „Analytische Geometrie – SEK II“ auf A3 quer,
// in drei Fassungen aus einer Quelle:
//
//   typst compile analytische-geometrie.typ                          voll
//   typst compile --input variante=luecken analytische-geometrie.typ  Lücken (blank)
//   typst compile --input variante=leer analytische-geometrie.typ     leer (visible: false)
//
// Fünf Stile, wie der freie Platz in den Zellen genutzt wird (`--input stil=…`):
//
//   a  Inhalt senkrecht mittig, ohne `spread`
//   b  wie a, dazu `spread`: Platz wird zwischen den Absätzen verteilt
//   c  eine zusätzliche Zelle füllt die Lücke (Punktprobe)
//   d  größere Grafiken (feste Skalierung) statt größerer Schrift
//   e  b + c + d zusammen (Vorgabe dieses Beispiels)
//
// Schrift und Zeilenabstand sind in allen Stilen überall gleich.
//
// Das Thema wählt `--input theme=…` (classic, classic-legacy, kacheln, lehrbuch,
// heft), `--input sw=ja` den Schwarz-Weiß-Modus.
//
// Die Grafiken zeichnet CeTZ.
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")
// Innenabstand der Zellen: für Zellen, die ihre Anordnung selbst mitbringen
#let rand = themes.at(thema).spacing.cell

#let stil = sys.inputs.at("stil", default: "e")
#let mit-spread = stil in ("b", "e")
#let mit-zellen = stil in ("c", "e")
// Faktor für Grafiken, die in ihrer Zelle Platz haben
// (die anderen Themen haben größere Titel als classic und brauchen etwas mehr davon)
#let classic = thema == "classic-legacy"
#let gs = if stil not in ("d", "e") { 1 } else if classic { 1.4 } else { 1.15 }

#set text(lang: "de")

// ============================================================================
// FARBEN UND ZEICHENHILFEN
// ============================================================================

// Jede Farbe hat auf dem ganzen Bogen dieselbe Bedeutung:
//   blau     Stütz- und Ortsvektoren
//   rot      Richtungs- und Spannvektoren
//   grün     Normalenvektoren
//   violett  das Gesuchte: allgemeiner Punkt X, Schnittmenge, Winkel, Abstand
//   gelb     Ebene E, hellblau: Ebene F, orange: zweite Gerade h
#let green = green.darken(25%)
#let zweite = orange.darken(12%)
#let e-farbe = rgb("#FBBF24")
#let f-farbe = rgb("#3B82F6")
#let e-rand = rgb("#92600A")
#let f-rand = rgb("#1D4ED8")
// Ein leichter Verlauf gibt den Ebenen Tiefe (`monochrome` rechnet Verläufe nicht um)
#let schimmer(farbe) = {
  let f = if "sw" in sys.inputs { luma(150) } else { farbe }
  gradient.linear(f.lighten(50%), f.lighten(85%), angle: 30deg)
}

#let klein(body) = text(8pt, body)
#let pfeil = (end: "straight")
#let punkt(ort, name, lage: "south-west", farbe: black) = {
  draw.circle(ort, radius: 0.65, fill: if "sw" in sys.inputs { black } else { farbe }, stroke: none)
  draw.content(ort, anchor: lage, padding: 0.9, klein(text(farbe, name)))
}
#let marke(ort, lage, body, farbe: black, abstand: 0.8, winkel: 0deg) = draw.content(ort, anchor: lage, padding: abstand, angle: winkel, klein(text(farbe, body)))
#let vektor(von, bis, farbe) = draw.line(von, bis, mark: pfeil, stroke: 1.2pt + farbe)

// Rechter Winkel bei `o` zwischen den Richtungen `a` und `b`, auch im Schrägbild
#let rechter(o, a, b, l: 2.6, farbe: black) = {
  let eins((x, y)) = { let n = calc.sqrt(x * x + y * y); (x / n, y / n) }
  let (a, b) = (eins(a), eins(b))
  let p(u, v) = (o.at(0) + l * (u * a.at(0) + v * b.at(0)), o.at(1) + l * (u * a.at(1) + v * b.at(1)))
  draw.line(..range(13).map(i => p(calc.cos(i * 7.5deg), calc.sin(i * 7.5deg))), stroke: 0.7pt + farbe)
  draw.circle(p(0.42, 0.42), radius: 0.22, fill: farbe, stroke: none)
}

// Waagerechte Ebene im Schrägbild: `s` läuft nach rechts, `t` nach hinten, `h` nach oben
#let lage(w, tx, ty) = (s, t, h: 0) => (s * w + t * tx, t * ty + h)
#let ebene(p, h: 0, farbe: e-farbe, rand: e-rand, name: none) = {
  draw.line(p(0, 0, h: h), p(1, 0, h: h), p(1, 1, h: h), p(0, 1, h: h), close: true, fill: schimmer(farbe), stroke: 0.6pt + rand)
  if name != none { marke(p(0.97, 0.03, h: h), "south-east", name, farbe: rand, abstand: 0.4) }
}

// ============================================================================
// INHALTE
// ============================================================================

#let vektoren-content = cell(title: "Vektoren")[
  #blank(block: true)[Ein Vektor $arrow(a)$ beschreibt eine *Verschiebung* im Raum und wird durch einen *Vektorpfeil* mit spezifischer *Länge und Richtung* dargestellt.
  Ein Vektor vom Ursprung $O$ zum Punkt $P$ ist ein *Ortsvektor* $arrow("OP") = arrow(p)$.]
  #align(
    center,
    // so groß wie möglich, aber nie breiter als die Zelle; die Zelle behält ihre
    // Höhe, auch wenn die Grafik (0,7 Einheiten hoch) kleiner ausfällt
    layout(size => {
      let einheit = calc.min(1cm * gs, size.width / 4.45)
      pad(y: 0.35 * (1cm * gs - einheit), canvas(length: 1mm, {
          import draw: *
          // Zwei gleich lange, gleich gerichtete Pfeile: derselbe Vektor
          vektor((0, 0), (13, 3), red)
          vektor((2, 5), (15, 8), red)
          marke((6.5, 1.5), "north", $arrow(a)$, farbe: red)
          marke((8.5, 6.5), "south", $arrow(a)$, farbe: red)
          vektor((25, 0), (39, 7), blue)
          marke((32, 3.5), "south-east", $arrow(p)$, farbe: blue, abstand: 0.5)
          line((24, 0), (26, 0), stroke: 0.8pt)
          line((25, -1), (25, 1), stroke: 0.8pt)
          marke((25, 0), "east", $upright(O)$, abstand: 1.6)
          punkt((39, 7), $upright(P)$, lage: "west")
        }))
    }),
  )
]

#let vektoraddition-content = cell(title: "Vektoraddition")[
  #blank(block: true)[Ein Vektor $arrow(a)$ wird zu $arrow(b)$ addiert, indem man deren End- und Anfangspunkte verbindet. Das Ergebnis ist der Vektor $arrow(c)$, der vom Anfangspunkt von $arrow(a)$ zum Endpunkt von $arrow(b)$ zeigt.]
  #grid(
    columns: (1fr, auto),
    align: (left, center + horizon),
  )[
    #blank(block: true)[Man rechnet:]

    #blank(block: true)[$vec(a_1, a_2, a_3)#h(0mm)+#h(0mm)vec(b_1, b_2, b_3)#h(0mm)=#h(0mm)vec(a_1 + b_1, a_2 + b_2, a_3 + b_3)$]
  ][
    #canvas(length: 1mm, {
      import draw: *
      let (a, b) = ((4.5, 9), (18, 6))
      let w = calc.atan2(18, 6)
      vektor((0, 0), a, red)
      vektor(a, b, blue)
      vektor((0, 0), b, black)
      marke((2.2, 4.5), "south-east", $arrow(a)$, farbe: red, abstand: 0.2)
      marke((11.5, 7.6), "south", $arrow(b)$, farbe: blue, abstand: 0.6)
      marke((9, 3), "north", $arrow(c) = arrow(a) + arrow(b)$, winkel: w, abstand: 0.6)
    })
  ]
]

#let skalarmultiplikation-content = cell(title: "Skalarmultiplikation")[
  #blank(block: true)[Ein Vektor wird mit einer reellen Zahl multipliziert. Die Länge ändert sich entsprechend, die Richtung bleibt gleich oder wird umgekehrt.]
  #box(width: 100%)[
    #place(
      top + right,
      align(
        left,
        [
          #blank(block: true)[Man rechnet:]

          #blank(block: true)[$r dot arrow(v) = vec(r dot v_1, r dot v_2, r dot v_3)$]
        ],
      ),
    )
    #align(
      left,
      canvas(
        length: 6mm,
        {
          import draw: *
          group({
            line((0, -0.25), (rel: (2 * 2, 0)), mark: (end: "straight"), stroke: (paint: blue, thickness: 1.2pt), name: "b")
            line((0, 0.75), (rel: (2, 0)), mark: (end: "straight"), stroke: 1.2pt + red, name: "a")
            line((2.5, 0.5), (rel: (0.5 * 2, 0)), mark: (end: "straight"), stroke: (paint: black, thickness: 1.2pt), name: "c")
            line((0, 0.5), (rel: (2, 0)), mark: (start: "straight"), stroke: 1.2pt + green, name: "g-a")

            content("a.mid", anchor: "south", padding: 0.15, text(red, $arrow(a)$))
            content("b.mid", anchor: "north", padding: 0.15, text(blue, $2 dot arrow(a)$))
            content("g-a.mid", anchor: "north", padding: 0.15, text(green, $-arrow(a)$))
            content("c.mid", anchor: "south", padding: 0.15, text(black, $1 / 2 dot arrow(a)$))
          })
        },
      ),
    )
  ]
  #blank(block: true)[Mit $r=-1$ erhält man den\ *Gegenvektor* $-arrow(a)$.]
]

#let kollinearitaet-content = cell(title: "Kollinearität")[
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.3em,
    align: (left, center + horizon),
  )[
    #blank(block: true)[Zwei Vektoren $arrow(a)$ und $arrow(b)$ sind *kollinear*, wenn einer ein Vielfaches des anderen ist:\
    $arrow(a) = r dot arrow(b) quad "für ein" r in bb(R)$]
  ]
]

#let laenge-vektor-content = cell(title: "Länge eines Vektors")[
  #blank(block: true)[Die Länge eines Vektors $arrow(v)$ wird berechnet durch #text(8pt, $abs(arrow(v)) = sqrt(v_1^2 + v_2^2 + v_3^2)$)]
]

#let parametergleichung-gerade-content = cell(title: "Parametergleichung einer Geraden")[
  #align(
    center,
    canvas(length: 1mm, {
      import draw: *
      let o = (25, 5)
      let p(r) = (6 + 15 * r, 17 + 5.2 * r)
      let w = calc.atan2(15, 5.2)
      for (d, name, wo) in (((-5.5, -4.5), $x_1$, "east"), ((13, 0), $x_2$, "west"), ((0, 11), $x_3$, "east")) {
        let e = (o.at(0) + d.at(0), o.at(1) + d.at(1))
        line(o, e, mark: (end: "stealth", fill: black, scale: 0.4), stroke: 0.5pt)
        marke(e, wo, name)
      }
      line(p(-0.45), p(3), stroke: 0.9pt)
      marke(p(3), "west", $g$)
      vektor(o, p(0), blue)
      marke((16.2, 11), "north", [Stützvektor $arrow(a)$], farbe: blue, winkel: calc.atan2(19, -12), abstand: 1)
      // r·v als Maß über der Geraden, v auf der Geraden
      let hoch(q) = (q.at(0) - 0.7, q.at(1) + 2)
      line(hoch(p(0)), hoch(p(2.4)), mark: pfeil, stroke: 0.9pt + red.lighten(25%))
      marke(hoch(p(1.2)), "south", $r dot arrow(v)$, farbe: red, winkel: w)
      vektor(p(0), p(1), red)
      marke(p(0.95), "north", [Richtungsvektor $arrow(v)$], farbe: red, winkel: w, abstand: 1)
      vektor(o, p(2.4), purple)
      marke((35.5, 19), "north-west", $arrow(x) = arrow(a) + r dot arrow(v)$, farbe: purple)
      punkt(p(0), $upright(A)$, lage: "south-east", farbe: blue)
      punkt(p(2.4), $upright(X)$, lage: "north-west", farbe: purple)
      marke(o, "north-west", $upright(O)$, abstand: 0.6)
    }),
  )
  #blank(block: true)[Durch einen Punkt $upright(A)$ und einen Vektor $arrow(v) eq.not arrow(0)$ (nicht der *Nullvektor*) ist eine Gerade bestimmt.
  Die Gerade $g$ kann wie folgt beschrieben werden:

  $g: arrow(x) &= arrow(a) + r dot arrow(v)\ &= vec(a_1, a_2, a_3) + r dot vec(v_1, v_2, v_3) #text([mit $r in RR$.])$

  Diese Vektorgleichung bezeichnet man als *Parametergleichung* der Geraden $g$ mit dem Parameter $r$.

  Den Vektor #text(blue, $arrow(a)$) bezeichnet man als #hl(blue)[Stützvektor] von $g$,\ den Vektor #text(red, $arrow(v)$) als #hl(red)[Richtungsvektor] von $g$.]
]

#let zwei-punkte-gerade-content = cell[
  #blank(block: true)[Sind zwei Punkte $upright(A)$ und $upright(B)$ gegeben, so kann man eine Geradengleichung durch diese Punkte aufstellen, indem man einen Ortsvektor des einen Punktes als Stützvektor und den Richtungsvektor als Differenz der Ortsvektoren der beiden Punkte wählt:

  $ g: arrow(x) = arrow(a) + r dot (arrow(b) - arrow(a)) $]
]

#let koordinatengleichung-gerade-content = cell(title: "Koordinatengleichung einer Geraden")[
  #grid(
    columns: (auto, 1fr),
  )[
    #canvas(
      length: 5mm * gs,
      {
        import draw: *
        // Koordinatensystem im Schulbuchstil, von Hand gezeichnet
        for i in range(-1, 7) {
          let v = i / 2
          if v >= -0.5 and v <= 3 { line((v, 0), (v, 4), stroke: 0.3pt + luma(200)) }
        }
        for i in range(0, 9) { line((-0.5, i / 2), (3, i / 2), stroke: 0.3pt + luma(200)) }
        line((-0.6, 0), (3.4, 0), mark: (end: "stealth", scale: 0.5), stroke: 0.6pt)
        line((0, -0.1), (0, 4.4), mark: (end: "stealth", scale: 0.5), stroke: 0.6pt)
        content((3.4, -0.2), anchor: "north", text(7pt, $x$))
        content((0.1, 4.4), anchor: "south-west", text(7pt, $y$))
        for i in (1, 2, 3) { content((i, 0), anchor: "north", padding: 0.12, text(7pt, str(i))) }
        for i in (1, 2, 3, 4) { content((0, i), anchor: "east", padding: 0.12, text(7pt, str(i))) }
        line((-0.5, 1.75), (3, 3.5), stroke: 0.9pt)
        content((2.6, 3.3), anchor: "south-east", padding: 0.1, text(8pt, $g$))
        line((0, 0), (0, 2), stroke: 1.2pt + blue, mark: (end: "straight"), name: "u-line")
        content("u-line.mid", anchor: "west", padding: 0.2, text(blue, $arrow(a)$))
        line((0, 2), (2, 3), stroke: 1.4pt + red, mark: (end: "straight"), name: "v-line")
        content("v-line.mid", anchor: "north-west", padding: 0.1, text(red, $arrow(v)$))
      },
    )
  ][
    #blank(block: true)[Geraden im $bb(R)^2$ können entweder in *Parameterform* mit Stütz- und
    Richtungsvektor (hier $arrow(a)$ und $arrow(v)$) $g: arrow(x) = arrow(a) + r dot arrow(v)$ oder
    als *Koordinatenform*, die auch Funktionsgleichung genannt wird, mit $y eq m x plus b$ dargestellt werden.]
  ]
]

// Zwei Geraden an einem Quader: Er zeigt, ob sie in einer Ebene liegen
#let geraden-lage(art) = canvas(length: 1mm, {
  import draw: *
  let (b, h, tx, ty) = (16, 8.5, 5.5, 4)
  let q(x, y, z) = (x * b + y * tx, z * h + y * ty)
  let kante = 0.5pt + luma(150)
  // gleiche Bildgröße für alle vier Fälle
  rect((-2, -1.5), (23.5, 15.5), stroke: none)
  line(q(0, 0, 0), q(1, 0, 0), q(1, 1, 0), q(1, 1, 1), q(0, 1, 1), q(0, 0, 1), close: true, stroke: kante, fill: luma(248))
  line(q(0, 0, 1), q(1, 0, 1), q(1, 1, 1), stroke: kante)
  line(q(1, 0, 0), q(1, 0, 1), stroke: kante)
  for e in (q(0, 0, 0), q(1, 1, 0), q(0, 1, 1)) { line(q(0, 1, 0), e, stroke: (paint: luma(170), thickness: 0.4pt, dash: "dashed")) }
  // Gerade durch zwei Punkte, an beiden Enden verlängert
  let gerade(p, q, ..stil) = line(
    (p.at(0) - 0.1 * (q.at(0) - p.at(0)), p.at(1) - 0.1 * (q.at(1) - p.at(1))),
    (q.at(0) + 0.1 * (q.at(0) - p.at(0)), q.at(1) + 0.1 * (q.at(1) - p.at(1))),
    ..stil,
  )
  let (g, h) = (1.3pt + black, 1.3pt + zweite)
  if art == "identisch" {
    gerade(q(0, 0, 1), q(1, 0, 1), stroke: g)
    gerade(q(0, 0, 1), q(1, 0, 1), stroke: (paint: zweite, thickness: 1.3pt, dash: "dashed"))
    marke(q(0.5, 0, 1), "north", [$g =$ #text(zweite, $h$)])
  } else if art == "parallel" {
    gerade(q(0, 1, 1), q(1, 1, 1), stroke: h)
    gerade(q(0, 0, 0), q(1, 0, 0), stroke: g)
    marke(q(0.5, 0, 0), "south", $g$)
    marke(q(0.5, 1, 1), "south", $h$, farbe: zweite)
  } else if art == "schnitt" {
    gerade(q(0, 0, 1), q(1, 0, 0), stroke: h)
    gerade(q(0, 0, 0), q(1, 0, 1), stroke: g)
    marke(q(0.2, 0, 0.17), "north-west", $g$, abstand: 0.6)
    marke(q(0.3, 0, 0.72), "south-west", $h$, farbe: zweite, abstand: 0.9)
    circle(q(0.5, 0, 0.5), radius: 0.8, fill: purple, stroke: none)
    marke(q(0.5, 0, 0.5), "north", $upright(S)$, farbe: purple, abstand: 1.2)
  } else {
    // h liegt hinten und wird von g verdeckt
    gerade(q(0, 1, 1), q(1, 1, 0), stroke: h)
    line(q(0.83, 0, 0.83), q(0.97, 0, 0.97), stroke: 4pt + luma(248))
    gerade(q(0, 0, 0), q(1, 0, 1), stroke: g)
    marke(q(0.3, 0, 0.25), "north-west", $g$, abstand: 0.4)
    marke(q(0.35, 1, 0.68), "south-west", $h$, farbe: zweite, abstand: 0.9)
  }
})

#let lagebeziehung-geraden-content = cell(title: "Lagebeziehung von Geraden")[
  #blank(block: true)[Die Lagebeziehung der Geraden $g: arrow(x) = arrow(a) + r dot arrow(v)$ und $h: arrow(x) = arrow(b) + s dot arrow(w)$ lässt sich wie folgt untersuchen:]

  #align(
    center,
    [#blank[Sind die Richtungsvektoren $arrow(v)$ und $arrow(w)$ kollinear, also Vielfache voneinander? Gibt es ein $k in RR$ mit $arrow(v) = k dot arrow(w)$?]],
  )
  #grid(
    columns: (1fr, auto),
    align: center + top,
  )[
    #blank(block: true)[_Ja_:]
    #blank(block: true)[Liegt der Punkt $upright(A)$ auf der Geraden $h$?]
  ][
    #blank(block: true)[_Nein_:]
    #blank(block: true)[Hat die Gleichung
    $arrow(a) + r dot arrow(v) = arrow(b) + s dot arrow(w)$
    eine Lösung?]
  ]
  #grid(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    gutter: 1.5em,
  )[
    #blank(block: true)[_Ja_:]
    #blank(block: true)[$g$ und $h$ sind *parallel* und *identisch*.]
  ][
    #blank(block: true)[_Nein_:]
    #blank(block: true)[$g$ und $h$ sind *parallel* und *verschieden*.]
  ][
    #blank(block: true)[_Ja_:]
    #blank(block: true)[$g$ und $h$ *schneiden sich* in einem Punkt $upright(S)$.]
  ][
    #blank(block: true)[_Nein_:]
    #blank(block: true)[$g$ und $h$ sind\ *windschief* zueinander.]
  ]
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    align: center + horizon,
  )[
    #geraden-lage("identisch")
  ][
    #geraden-lage("parallel")
  ][
    #geraden-lage("schnitt")
  ][
    #geraden-lage("windschief")
  ]
]

// `spread: false`: der Inhalt hat ein Raster mit `1fr`-Zeilen und füllt die Zelle selbst
#let lagebeziehung-gerade-ebene-content = cell(title: "Lagebeziehung von Gerade und Ebene", spread: false)[
  #blank(block: true)[Gegeben sind die Gerade $g#h(0em): arrow(x_g) = arrow(a) + r dot arrow(v)$ und die Ebene $E#h(0em): arrow(x_E) = arrow(p) + s dot arrow(u) + t dot arrow(w)$ mit Normalenvektor $arrow(n)$.]
  #set par(leading: 0.75em)
  #grid(rows: 3 * (1fr,), inset: 0mm, column-gutter: 1em, columns: (auto, 1fr), align: left + horizon)[
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(16, 6.5, 6)
      content((-7.5, 3.6), anchor: "west", $g parallel E$)
      ebene(p, name: $E$)
      // Der Schatten auf E zeigt den gleichbleibenden Abstand
      line(p(0.05, 0.5), p(0.95, 0.5), stroke: (paint: luma(120), thickness: 0.7pt, dash: "dashed"))
      for s in (0.05, 0.95) { line(p(s, 0.5), p(s, 0.5, h: 5.5), stroke: (paint: luma(120), thickness: 0.5pt, dash: "dotted")) }
      line(p(-0.05, 0.5, h: 5.5), p(1.05, 0.5, h: 5.5), stroke: 1.3pt)
      marke(p(0.5, 0.5, h: 5.5), "south", $g$, abstand: 0.5)
    })
  ][
    #blank(block: true)[//*Gerade parallel zur Ebene*\
    *Parameterform*: Gleichsetzen $arrow(x_g) = arrow(x_E)$ hat keine Lösung\
    *Koordinatenform*: Koordinaten von $g$ in $E$ einsetzen, hat keine Lösung für $r$\
    *Normalenform*: $arrow(v) dot arrow(n) = 0$ _und_ Punkt $upright(A)$ liegt nicht in $E$]
  ][
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(16, 6.5, 6)
      content((-7.5, 3.6), anchor: "west", $g subset E$)
      ebene(p, name: $E$)
      line(p(0.06, 0.8), p(0.98, 0.55), stroke: 1.3pt + purple)
      marke(p(0.3, 0.72), "north", $g$, farbe: purple, abstand: 0.5)
    })
  ][
    #blank(block: true)[//*Gerade liegt in der Ebene*\
    *Parameterform*: Gleichsetzen $arrow(x_g) = arrow(x_E)$ hat unendlich viele Lösungen\
    *Koordinatenform*: Koordinaten von $g$ in $E$ eingesetzt ist für alle $r in RR$ erfüllt\
    *Normalenform*: $arrow(v) dot arrow(n) = 0$ _und_ Punkt $upright(A)$ liegt in $E$]
  ][
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(16, 6.5, 6)
      content((-7.5, 3.6), anchor: "west", $g parallel.not E$)
      // unter E: verdeckt bis zur Vorderkante
      let s = p(0.5, 0.5)
      let auf(k) = (s.at(0) + 0.55 * k, s.at(1) + k)
      line(auf(-3), auf(-6), stroke: 1.3pt)
      ebene(p, name: $E$)
      line(s, auf(-3), stroke: (paint: luma(110), thickness: 1pt, dash: "dashed"))
      line(s, auf(6.8), stroke: 1.3pt)
      circle(s, radius: 0.8, fill: purple, stroke: none)
      marke(s, "east", $upright(S)$, farbe: purple, abstand: 1.3)
      marke(auf(6), "west", $g$, abstand: 1)
    })
  ][
    #blank(block: true)[//*Gerade schneidet die Ebene*\
    *Parameterform*: Gleichsetzen $arrow(x_g) = arrow(x_E)$ hat genau eine Lösung für $r$, $s$ und $t$\
    *Koordinatenform*: Koordinaten von $g$ in $E$ eingesetzt liefert eindeutige Lösung für $r$\
    *Normalenform*: $arrow(v) dot arrow(n) eq.not 0$]
  ]
]

#let lagebeziehung-ebenen-content = cell(title: "Lagebeziehung von Ebenen", spread: false)[
  #blank(block: true)[Gegeben sind die Ebenen $E$ und $F$ mit Normalenvektoren $arrow(n_E)$ und $arrow(n_F)$.]
  #set par(leading: 0.75em)
  #grid(rows: 3 * (1fr,), inset: 0mm, column-gutter: 1em, columns: (auto, 1fr), align: left + horizon)[
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(16, 6.5, 6)
      content((-7.5, 3.6), anchor: "west", $E parallel F$)
      ebene(p, name: $E$)
      ebene(p, h: 6.8, farbe: f-farbe, rand: f-rand, name: $F$)
    })
  ][
    #blank(block: true)[*Parameterform*: Gleichsetzen $arrow(x_E) = arrow(x_F)$ hat keine Lösung\
    *Koordinatenform*: Normalenvektoren kollinear ($arrow(n_F) = k dot arrow(n_E)$), aber $c_F eq.not k dot c_E$\
    *Normalenform*: $arrow(n_E) parallel arrow(n_F)$ _und_ Punkt von $E$ liegt nicht in $F$]
  ][
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(16, 6.5, 6)
      content((-7.5, 3.6), anchor: "west", $E = F$)
      ebene(p)
      line(p(0, 0), p(1, 0), p(1, 1), p(0, 1), close: true, stroke: (paint: f-rand, thickness: 1pt, dash: "dashed"))
      marke(p(0.5, 0.5), "center", [#text(e-rand, $E$) $=$ #text(f-rand, $F$)], abstand: 0)
    })
  ][
    #blank(block: true)[*Parameterform*: Gleichsetzen $arrow(x_E) = arrow(x_F)$ hat unendlich viele Lösungen\
    *Koordinatenform*: Gleichungen sind Vielfache voneinander\
    *Normalenform*: $arrow(n_E) parallel arrow(n_F)$ _und_ Punkt von $E$ liegt in $F$]
  ][
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(16, 6.5, 6)
      content((-7.5, 3.6), anchor: "west", $E parallel.not F$)
      // F geht schräg durch E: unterer Teil, dann E, dann oberer Teil
      let (a, b) = (p(0.42, 0), p(0.42, 1))
      let um(q, k) = (q.at(0) - 3.2 * k, q.at(1) + 5 * k)
      line(a, b, um(b, -0.65), um(a, -0.65), close: true, fill: schimmer(f-farbe), stroke: 0.6pt + f-rand)
      ebene(p)
      marke(p(0.84, 0.5), "center", $E$, farbe: e-rand, abstand: 0)
      line(b, um(b, -0.65), um(a, -0.65), stroke: (paint: f-rand, thickness: 0.4pt, dash: "dashed"))
      line(a, b, um(b, 1), um(a, 1), close: true, fill: schimmer(f-farbe), stroke: 0.6pt + f-rand)
      line(a, b, stroke: 1.5pt + purple)
      marke(b, "south-west", $s$, farbe: purple, abstand: 0.4)
      marke(um(p(0.42, 0.5), 0.55), "center", $F$, farbe: f-rand, abstand: 0)
    })
  ][
    #blank(block: true)[*Parameterform*: Gleichsetzen $arrow(x_E) = arrow(x_F)$ liefert Schnittgerade #text(purple, $s$)\
    *Koordinatenform*: LGS der beiden Gleichungen lösen ergibt Geradengleichung\
    *Normalenform*: $arrow(n_E) parallel.not arrow(n_F)$]
  ]
]

#let ebene-bild(mass: 1mm) = canvas(length: mass, {
    import draw: *
    let e = lage(40, 14, 14)
    let hoehe = 11
    ebene(e, h: hoehe, name: $E$)
    // Gitter der Spannvektoren: s Schritte in Richtung u, t Schritte in Richtung v
    let p(s, t) = (18 + 11 * s - 4.5 * t, hoehe + 12 - 4.5 * t)
    for i in (0, 1, 2) {
      line(p(i, 0), p(i, 2), stroke: 0.4pt + luma(140))
      line(p(0, i), p(2, i), stroke: 0.4pt + luma(140))
    }
    let o = (7, 3)
    for (d, name, wo) in (((-4, -3.4), $x_1$, "east"), ((8, 0), $x_2$, "west"), ((0, 6.5), $x_3$, "east")) {
      let ende = (o.at(0) + d.at(0), o.at(1) + d.at(1))
      line(o, ende, mark: (end: "stealth", fill: black, scale: 0.4), stroke: 0.5pt)
      marke(ende, wo, name, abstand: 0.5)
    }
    // hinter der Ebene gestrichelt, davor durchgezogen
    let strahl(ziel, farbe) = {
      let k = (hoehe - o.at(1)) / (ziel.at(1) - o.at(1))
      let kante = (o.at(0) + k * (ziel.at(0) - o.at(0)), hoehe)
      line(o, kante, stroke: 1.2pt + farbe)
      line(kante, ziel, stroke: (paint: farbe, thickness: 1pt, dash: "dashed"))
    }
    strahl(p(0, 0), blue)
    strahl(p(2, 2), purple)
    marke((9.8, 8.2), "north-west", $arrow(p)$, farbe: blue, abstand: 0.3)
    marke((21, 7.5), "north-west", $arrow(x) = arrow(p) + 2 arrow(u) + 2 arrow(v)$, farbe: purple, abstand: 0.4)
    line(p(0, 0), p(2, 2), mark: pfeil, stroke: 0.9pt + red.lighten(30%))
    marke(p(1.4, 1.3), "south-west", box(fill: e-farbe.lighten(70%), inset: 0.3mm, $2 arrow(u) + 2 arrow(v)$), farbe: red, abstand: 0)
    vektor(p(0, 0), p(1, 0), red)
    vektor(p(0, 0), p(0, 1), red)
    marke(p(0.6, 0), "north", $arrow(u)$, farbe: red, abstand: 0.4)
    marke(p(0, 0.65), "south-east", $arrow(v)$, farbe: red, abstand: 0.9)
    punkt(p(0, 0), $upright(P)$, lage: "east", farbe: blue)
    punkt(p(2, 2), $upright(X)$, lage: "west", farbe: purple)
    marke(o, "north-west", $upright(O)$, abstand: 0.5)
})

#let parametergleichung-ebene-content = cell(title: "Parametergleichung einer Ebene")[
  #grid(
    columns: (1fr, auto),
    align: (left, center + horizon),
    [
      #blank(block: true)[Durch einen Stützpunkt $upright(P)$ und zwei Vektoren $arrow(u) eq.not arrow(0)$ und $arrow(v) eq.not arrow(0)$, die *nicht parallel* zueinander sind, ist eine Ebene $E$ bestimmt. Die Ebene kann wie folgt beschrieben werden:\
      $E: arrow(x) = arrow(p) + s dot arrow(u) + t dot arrow(v) quad "mit" s, t in bb(R)$\
      Diese Vektorgleichung bezeichnet man als *Parameterdarstellung* der Ebene $E$ mit den Parametern $s$ und $t$.]
    ],

    ebene-bild(),
  )
  #blank(block: true)[Den Vektor #text(blue, $arrow(p)$) nennt man #hl(blue)[Stützvektor], die Vektoren #text(red, $arrow(u)$) und #text(red, $arrow(v)$) heißen #hl(red)[Spannvektoren] der Ebene $E$.\
  Sind drei Punkte $upright(A)$, $upright(B)$ und $upright(C)$ (nicht auf einer Geraden) gegeben, lässt sich die Ebene wie folgt aufstellen:\ $E#h(0mm): arrow(x) = arrow(a) + s dot (arrow(b) - arrow(a)) + t dot (arrow(c) - arrow(a))$]
]

#let normalengleichung-ebene-content = cell(title: "Normalenvektor, Kreuzprodukt & Normalengleichung einer Ebene")[
  #blank(block: true)[Ein *Normalenvektor* $arrow(n)$ steht senkrecht zur Ebene und somit senkrecht auf den beiden Spannvektoren: $arrow(n) perp arrow(u)$ und $arrow(n) perp arrow(v)$. Er wird z. B. mit dem *Kreuzprodukt* berechnet:]
  #grid(
    columns: (auto, auto, auto),
    column-gutter: 1em,
    align: (left, left, center + horizon),
    [
      #blank(block: true)[$ arrow(n) = vec(#text(blue, $u_2 v_3$) - #text(green, $u_3 v_2$), #text(blue, $u_3 v_1$) - #text(green, $u_1 v_3$), #text(blue, $u_1 v_2$) - #text(green, $u_2 v_1$)) $]
    ],
    [
      #blank(block: true)[#text(red)[Zeile zuhalten], #text(blue)[kreuz]#text(green)[weise] multiplizieren.]

      #blank(block: true)[Für $n_2$ wird also #text(blue, $u_3 dot v_1$) minus #text(green, $u_1 dot v_3$) gerechnet.]
    ],
    canvas(length: 1cm, {
      import draw: *
      // Einträge einzeln platzieren, damit die Linien genau an den Einträgen ansetzen
      set-style(content: (padding: 0.04))
      let dy = 0.42
      let xu = 0
      let xv = 1.3
      for (i, k) in ("1", "2", "3", "1").enumerate() {
        content((xu, -i * dy), $u_#k$, name: "u" + str(i))
        content((xv, -i * dy), $v_#k$, name: "v" + str(i))
      }
      // Klammern um die ersten drei Zeilen
      for x in (xu, xv) {
        bezier((x - 0.2, 0.24), (x - 0.2, -2 * dy - 0.24), (x - 0.42, -dy), stroke: 0.8pt)
        bezier((x + 0.2, 0.24), (x + 0.2, -2 * dy - 0.24), (x + 0.42, -dy), stroke: 0.8pt)
      }
      // Zeile 2 zuhalten (halbtransparent)
      line((xu - 0.32, -dy), (xv + 0.32, -dy), stroke: red.transparentize(30%) + 4.5pt)
      content(((xu + xv) / 2, -dy), $times$)
      // kreuzweise multiplizieren: u3 * v1 (blau) minus u1 * v3 (grün)
      line("u2.east", "v3.west", stroke: blue + 1.3pt)
      line("u3.east", "v2.west", stroke: green + 1.3pt)
    }),
  )
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.5em,
    align: (left, center + horizon),
    [
      #blank(block: true)[Die *Normalenform* einer Ebene beschreibt eine Ebene $E$ durch einen Stützpunkt $upright(P)$ und den Normalenvektor:\
      $ E#h(0em): arrow(n) dot (arrow(x) - arrow(p)) = 0 $
      Ein Punkt $upright(X)$ liegt genau dann in $E$ wenn $arrow("PX") perp arrow(n)$, also $arrow("PX") dot arrow(n) = 0$.]
    ],
    [
      #canvas(length: 1mm, {
        import draw: *
        let p = lage(17, 8, 8)
        let (stuetz, x) = (p(0.24, 0.68), p(0.8, 0.8))
        ebene(p, name: $E$)
        let in-e = (x.at(0) - stuetz.at(0), x.at(1) - stuetz.at(1))
        rechter(stuetz, in-e, (0, 1), farbe: luma(60))
        vektor(stuetz, x, black)
        vektor(stuetz, (stuetz.at(0), stuetz.at(1) + 10), green)
        marke((stuetz.at(0), stuetz.at(1) + 9), "west", $arrow(n)$, farbe: green, abstand: 1.3)
        marke(p(0.55, 0.7), "north", $arrow("PX")$, abstand: 0.6)
        punkt(stuetz, $upright(P)$, lage: "east", farbe: blue)
        punkt(x, $upright(X)$, lage: "south", farbe: purple)
      })
    ],
  )
]

#let koordinatengleichung-ebene-content = cell(title: "Koordinatengleichung einer Ebene & Spurpunkte")[
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.5em,
    align: (left, center + horizon),
    [
      #blank(block: true)[Die *Koordinatengleichung* einer Ebene lautet:
      $E#h(0em): n_1 dot x_1 + n_2 dot x_2 + n_3 dot x_3 = c$, also $arrow(n) dot arrow(x) = c$.
      Sie entsteht aus der Normalengleichung:\
      $arrow(n) dot (arrow(x) - arrow(p)) = 0 quad => quad arrow(n) dot arrow(x) = arrow(n) dot arrow(p) = c$.\
      Die Koordinaten ($n_1, n_2, n_3$) des *Normalenvektors*  $arrow(n)$ sind direkt ablesbar.

      *Punktprobe*: Um zu prüfen, ob ein Punkt $P$ in der Ebene liegt, setzt man seine Koordinaten in die Gleichung ein. Ergibt sich eine wahre Aussage, liegt $P$ in $E$.]
    ],
    canvas(length: 0.84mm, {
      import draw: *
      // Schrägbild: x₁ nach vorn (verkürzt), x₂ nach rechts, x₃ nach oben
      let q(a, b, c) = (b - 0.5 * a, c - 0.42 * a)
      let (s1, s2, s3) = (q(11, 0, 0), q(0, 11, 0), q(0, 0, 9.5))
      line(s1, s2, s3, close: true, fill: schimmer(e-farbe), stroke: 0.7pt + e-rand)
      for (punkt-s, ende, name, wo) in ((s1, q(18, 0, 0), $x_1$, "east"), (s2, q(0, 17, 0), $x_2$, "north"), (s3, q(0, 0, 15), $x_3$, "east")) {
        line((0, 0), punkt-s, stroke: (paint: luma(110), thickness: 0.6pt, dash: "dashed"))
        line(punkt-s, ende, mark: (end: "stealth", fill: black, scale: 0.4), stroke: 0.6pt)
        marke(ende, wo, name)
      }
      punkt(s1, $S_1$, lage: "north-west", farbe: purple)
      punkt(s2, $S_2$, lage: "south-west", farbe: purple)
      punkt(s3, $S_3$, lage: "south-west", farbe: purple)
      marke((2.4, 2.2), "center", $E$, farbe: e-rand, abstand: 0)
    }),
  )
  #blank(block: true)[Mit der Koordinatenform lassen sich *Spurpunkte* (Schnittpunkte mit den Achsen) gut berechnen:\ Für $S_1$ setzt man z. B. $x_2 = x_3 = 0$ und löst nach $x_1$ auf.]
]

#let hessesche-normalform-content = cell(title: "Hessesche Normalform")[
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.5em,
    align: (left, center + horizon),
    [
      #blank(block: true)[Die *Hessesche Normalform* ist eine spezielle Form der Normalengleichung bzw.\ Koordinatengleichung, bei der der Normalenvektor auf Länge 1 *normiert* ist:\
      $E#h(0mm): arrow(n_0) dot (arrow(x) - arrow(p)) = 0 quad "mit" quad arrow(n_0) = (arrow(n))/(abs(arrow(n)))$
      wobei $arrow(n_0)$ der *Einheitsnormalenvektor* ist.\
      In Koordinatenschreibweise:#box(inset: (top: if classic { 2mm } else { 0mm }))[
        $(n_1 dot x_1 + n_2 dot x_2 + n_3 dot x_3 - c) / (abs(arrow(n))) = 0$
      ]\
      Setzt man statt $arrow(x)$ einen Punkt $upright(Q)$ ein, erhält man seinen *Abstand* zur Ebene:\
      $d(upright(Q), E) = (abs(n_1 dot q_1 + n_2 dot q_2 + n_3 dot q_3 - c)) / (abs(arrow(n))) = (abs(arrow(n) dot arrow("PQ")))/(abs(arrow(n)))$]
    ],
    canvas(length: 1mm, {
      import draw: *
      let p = lage(17, 8, 8)
      let (stuetz, f) = (p(0.22, 0.45), p(0.75, 0.5))
      let q = (f.at(0), f.at(1) + 12)
      ebene(p, name: $E$)
      vektor(stuetz, q, black)
      marke((11.5, 9.5), "south-east", $arrow("PQ")$, abstand: 0.2)
      vektor(stuetz, (stuetz.at(0), stuetz.at(1) + 6), green)
      marke((stuetz.at(0), stuetz.at(1) + 5), "east", $arrow(n_0)$, farbe: green)
      line(f, q, stroke: 1.3pt + purple)
      marke((f.at(0), f.at(1) + 6), "west", $d$, farbe: purple)
      rechter(f, (1, 0), (0, 1), farbe: purple)
      punkt(stuetz, $upright(P)$, lage: "east", farbe: blue)
      punkt(q, $upright(Q)$, lage: "west")
      circle(f, radius: 0.5, fill: black, stroke: none)
    }),
  )
]

#let skalarprodukt-content = cell(title: "Skalarprodukt")[
  #blank(block: true)[Das *Skalarprodukt* zweier Vektoren $arrow(a)$ und $arrow(b)$ ist definiert als]
  #grid(
    columns: (1fr, auto),
    column-gutter: 2.5mm,
    align: (left, center + horizon),
  )[
    #blank(block: true)[$ inline(arrow(a) dot arrow(b) = vec(a_1, a_2, a_3) dot vec(b_1, b_2, b_3) = a_1b_1+a_2b_2+a_3b_3) $]
    #blank(block: true)[Zwei Vektoren $arrow(a)$ und $arrow(b)$ sind genau dann zueinander *orthogonal* bzw. *senkrecht*, wenn ihr Skalarprodukt\ $arrow(a) dot arrow(b) = 0$ ist, also $a_1b_1+a_2b_2+a_3b_3=0$ gilt.]
  ][
    #canvas(
      length: 1cm,
      {
        import draw: *
        line((0, 0), (1, 0), stroke: 1.2pt + red, name: "a", mark: (end: "straight"))
        line((0, 0), (0, 1.8), stroke: 1.2pt + blue, name: "b", mark: (end: "straight"))

        content("a.mid", anchor: "north", padding: 0.1, text(red, $arrow(a)$))
        content("b.mid", anchor: "south-west", padding: 0.1, text(blue, $arrow(b)$))

        angle.angle("a.start", "a.end", "b.end", radius: 0.35, label-radius: 0.2, name: "alpha", label: $dot$, style: (stroke: black, fill: black))
      },
    )
  ]
]

#let winkel-projektion-content = cell(title: "Projektion & Winkel")[
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.3em,
    align: (left, center + horizon),
  )[
    #blank(block: true)[Das Skalarprodukt lässt sich geometrisch als *Projektion* deuten:
    $arrow(a) dot arrow(b) = plus.minus abs(arrow(a)) dot abs(arrow(b)_arrow(a))$
    wobei $arrow(b)_arrow(a)$ die Projektion von $arrow(b)$ auf $arrow(a)$ ist.]
  ][
    #canvas(
      length: 9mm,
      {
        import draw: *
        // Vektor a (horizontal)
        line((0, 0), (2.5, 0), stroke: red + 1pt, name: "a", mark: (end: "straight"))
        // Vektor b (schräg)
        line((0, 0), (1.8, 1.5), stroke: blue + 1pt, name: "b", mark: (end: "straight"))
        // Projektion von b auf a
        line((0, 0mm + 1pt), (1.8, 0mm + 1pt), stroke: green + 1pt, name: "proj", mark: (end: "straight"))
        // Lotlinie von b-Spitze auf a
        line((1.8, 1.5), (1.8, 0), stroke: (paint: gray, dash: "dashed", thickness: 0.5pt))

        // Winkel
        angle.angle("proj.start", "proj.end", "b.end", radius: 0.7, stroke: purple, label-radius: 0.45, label: text(purple, 8pt, $alpha$))

        // Rechter Winkel
        angle.angle((1.8, 0), (2.5, 0), (1.8, 1.5), radius: 0.25, stroke: gray, label-radius: 0.12, label: text(gray, $dot$))

        content("a.mid", anchor: "north", padding: 0.12, text(red, $arrow(a)$))
        content("b.mid", anchor: "east", padding: 0.12, text(blue, $arrow(b)$))
        content("proj.60%", anchor: "south", padding: 0.1, text(green, $arrow(b)_arrow(a)$))
      },
    )
  ]
  #grid(
    columns: 2,
    align: top,
    [#blank[*Vorzeichen:*]],
    gutter: 0.5em,
    [
      #box[
        #blank(block: true)[$arrow(a) dot arrow(b) > 0$ bei spitzem Winkel\
        $arrow(a) dot arrow(b) < 0$ bei stumpfem Winkel.]
      ]
    ],
  )
  #blank(block: true)[Da $arrow(a) dot arrow(b) = abs(arrow(a)) dot abs(arrow(b)) dot cos(alpha)$ gilt, ergibt sich der *Winkel* $alpha$ aus:
  $ cos(alpha) = (arrow(a) dot arrow(b))/(abs(arrow(a)) dot abs(arrow(b))) quad (0° <= alpha <= 180°) $]
]

#let winkel-geraden-ebenen-content = cell(title: "Winkel zwischen Geraden und Ebenen", inset: 0mm)[
  #cell-rows(
    ratios: (1fr, 0.85fr, 1fr),
    grid(
      columns: (1fr, 3.1cm),
      inset: rand,
      column-gutter: 0.5em,
      align: (left, center + horizon),
    )[
      #blank(block: true)[Der *Schnittwinkel zweier Geraden* ist der kleinere der beiden Winkel ($alpha <= 90°$). Für Geraden $g$ und $h$ mit Richtungsvektoren $arrow(u)$ und $arrow(v)$ gilt\
      $cos(alpha) = (abs(arrow(u) dot arrow(v)))/(abs(arrow(u)) dot abs(arrow(v)))$.\
      Die Betragsstriche im Zähler stellen sicher, dass der Winkel #box[$alpha <= 90°$] berechnet wird.]
    ][
      #canvas(length: 1cm, {
        import draw: *
        line((0, 0), (1, 0.75), stroke: red + 1pt, name: "v1", mark: (end: "straight"))
        line((0, 0), (-1.2, 0.3), stroke: red + 1pt, name: "v2", mark: (end: "straight"))

        on-layer(-1, {
          line((a: "v1.start", b: "v1.end", number: -100%), (a: "v1.start", b: "v1.end", number: 120%), stroke: black + 1pt, name: "g")
          line((a: "v2.start", b: "v2.end", number: -100%), (a: "v2.start", b: "v2.end", number: 130%), stroke: zweite + 1pt, name: "h")
        })

        angle.angle((0, 0), "v1.end", "v2.end", radius: 0.75, stroke: black.lighten(30%), label-radius: 0.42, label: text(black.lighten(30%), 7pt, $180° - alpha$))
        angle.angle((0, 0), "h.end", "g.start", inner: false, radius: 0.75, stroke: purple, label-radius: 0.5, label: text(purple, 8pt, $alpha$))

        content("g.end", anchor: "north-west", $g$)
        content("h.0%", anchor: "south", padding: 0.1, text(zweite, $h$))

        content("v1.50%", anchor: "north-west", padding: 0.05, text(red, $arrow(u)$))
        content("v2.70%", anchor: "south", padding: 0.2, text(red, $arrow(v)$))
      })
    ],
    grid(
      columns: (1fr, 3.1cm),
      inset: rand,
      align: (left, center + horizon),
    )[
      #blank(block: true)[Zwei sich schneidende Ebenen $E$ und $F$ bilden eine *Schnittgerade* $s$. Der *Schnittwinkel* entspricht dem Winkel ihrer Normalenvektoren $arrow(n_E)$ und $arrow(n_F)$:
      $cos(alpha) = (abs(arrow(n_E) dot arrow(n_F)))/(abs(arrow(n_E)) dot abs(arrow(n_F)))$.]
    ][
      #canvas(length: 1cm, {
        import draw: *

        // Schnittpunkt als Ursprung
        let origin = (0, 0)

        // Winkel der Ebene F (ca. 50° zur Horizontalen)
        let winkel-f = 55deg
        // Richtung senkrecht zu F für Verschiebung
        let winkel-normale-f = winkel-f + 90deg

        // Normalenvektoren definieren (rot)
        line(origin, (rel: (0, 1.3)), stroke: green + 1.2pt, mark: (end: "straight"), name: "n-E")
        line(origin, (rel: (-1.0, 0.7)), stroke: green + 1.2pt, mark: (end: "straight"), name: "n-F")

        // Ebene E (horizontal, blau)
        on-layer(-2, {
          line((-1.15, 0), (1.25, 0), stroke: e-farbe.darken(8%) + 2.2pt, name: "E")
          content("E.94%", anchor: "north", padding: 0.1, text(e-rand, 9pt, $E$))
        })

        // Ebene F (schräg, grün) - Verschiebung mit cos/sin berechnet
        on-layer(-2, {
          line(
            (-0.7 * calc.cos(winkel-f), -0.7 * calc.sin(winkel-f)),
            (1.4 * calc.cos(winkel-f), 1.4 * calc.sin(winkel-f)),
            stroke: f-farbe + 2.2pt,
            name: "F",
          )
          content("F.end", anchor: "south-west", padding: 0.05, text(f-rand, 9pt, $F$))
        })

        // Beschriftungen für Normalenvektoren (rot)
        content("n-E.70%", anchor: "west", padding: 0.1, text(green, $arrow(n_E)$))
        content("n-F.70%", anchor: "south", padding: 0.2, text(green, $arrow(n_F)$))

        // Rechter Winkel bei n_E und E
        angle.angle(origin, "E.end", "n-E.end", radius: 0.3, stroke: black.lighten(30%), label-radius: 0.3 / 3 * 2, label: text(black.lighten(30%), $dot$))

        // Rechter Winkel bei n_F und F
        angle.angle(origin, "n-F.end", "F.start", radius: 0.3, stroke: black.lighten(30%), label-radius: 0.3 / 3 * 2, label: text(black.lighten(30%), $dot$))

        // Winkel α (rot, zwischen den Normalenvektoren)
        angle.angle(origin, "n-E.end", "n-F.end", radius: 0.5, stroke: purple, label-radius: 0.35, label: text(purple, 8pt, $alpha$))

        // Zweiter Winkel α (rot, zwischen F und E, rechts)
        angle.angle(origin, "E.end", "F.end", radius: 0.6, stroke: purple, label-radius: 0.45, label: text(purple, 8pt, $alpha$))

        // Schnittpunkt markieren (rot)
        circle(origin, radius: 1pt, fill: black, stroke: none, name: "S")

        content("S", anchor: "north-west", padding: 0.025, text(purple, $s$))
        content((0.05, -0.62), anchor: "west", text(7pt, luma(90))[von der Seite])
      })
    ],
    grid(
      columns: (1fr, 3.1cm),
      inset: rand,
      column-gutter: 0.5em,
      align: (left, center + horizon),
    )[
      #blank(block: true)[Der *Schnittwinkel* $alpha$ zwischen *Gerade* $g$ (Richtungsvektor $arrow(u)$) und *Ebene* $E$ (Normalenvektor $arrow(n_E)$) ist der Winkel zur projizierten Geraden $g'$. Der Winkel $beta$ zwischen $arrow(u)$ und $arrow(n_E)$ ergänzt $alpha$ zu $90°$\
      $cos(beta) = sin(alpha) = (abs(arrow(u) dot arrow(n_E)))/(abs(arrow(u)) dot abs(arrow(n_E)))$.]
    ][
      #canvas(length: 1cm, {
        import draw: *

        // Schnittpunkt als Ursprung
        let origin = (0, 0)

        // Vektoren definieren (rot für wichtige Formelgrößen)
        line(origin, (rel: (0, 1.3)), stroke: green + 1.2pt, mark: (end: "straight"), name: "n")
        line(origin, (rel: (1.2, 0.85)), stroke: red + 1.2pt, mark: (end: "straight"), name: "u")
        line(origin, (rel: (1.3, 0)), stroke: none, name: "g-prime-dir")

        // Ebene E (blau)
        on-layer(-2, {
          let p1 = (rel: (0, -0.5pt / 2), to: (a: origin, b: "g-prime-dir.end", number: -88%))
          let p2 = (rel: (0, -0.5pt / 2), to: (a: origin, b: "g-prime-dir.end", number: 96%))

          line(p1, p2, stroke: e-farbe.darken(8%) + 2.2pt, name: "E")
          content("E.94%", anchor: "north", padding: 0.1, text(e-rand, $E$))
        })

        // Gerade g (grün)
        on-layer(-1, {
          line((a: origin, b: "u.end", number: -100%), (a: origin, b: "u.end", number: 135%), stroke: black + 1pt, name: "g")
          content("g.end", anchor: "south-west", padding: 0.1, $g$)
        })

        // Projizierte Gerade g' (lila)
        line(
          (rel: (0, 0.5pt), to: "E.start"),
          (rel: (0, 0.5pt), to: "E.end"),
          stroke: (paint: black, thickness: 0.8pt, dash: "dashed"),
          name: "g-prime",
        )
        content("g-prime.95%", anchor: "south", padding: 0.1, $g'$)

        // Beschriftungen für Vektoren (rot - wichtig für Formel)
        content("n.mid", anchor: "east", padding: 0.1, text(green, $arrow(n_E)$))
        content("u.end", anchor: "north-west", padding: 0.05, text(red, $arrow(u)$))

        // Winkel α (rot, zwischen g' und u)
        angle.angle(origin, "g-prime.end", "u.end", radius: 0.7, stroke: purple, label-radius: 0.5, label: text(purple, 8pt, $alpha$))

        // Winkel β (grau, zwischen u und n)
        angle.angle(origin, "u.end", "n.end", radius: 0.7, stroke: black.lighten(30%), label-radius: 0.5, label: text(black.lighten(30%), 7pt, $beta$))

        //Rechter Winkel zwische E und g'
        angle.angle(origin, "n.end", "g-prime.start", inner: false, radius: 0.3, stroke: black.lighten(30%) + 1pt, label-radius: 0.3 / 3 * 2, label: text(black.lighten(30%), $dot$))

        // Schnittpunkt markieren
        circle(origin, radius: 1pt, fill: black, stroke: none, name: "S")
      })
    ],
  )
]

#let abstand-gerade-punkt-content = cell(title: "Abstand zwischen Punkt und Gerade", inset: 0mm)[
  #cell-rows(
    ratios: (1fr, 1fr, 1fr),
    grid(
      columns: (1fr, 3.1cm),
      inset: rand,
      column-gutter: 0.5em,
      align: (left, center + horizon),
    )[
      *Skalarprodukt:* #blank[Lotfußpunkt $upright(F)$ über\ Orthogonalität bestimmen.]
      #enum(
        [#blank[$arrow("PF") = (arrow(a) + r dot arrow(u)) - arrow(p)$ aufstellen]],
        [#blank[$r$ mit $arrow(u) dot arrow("PF") = 0$ bestimmen]],
        [#blank[$d = abs(arrow("PF"))$ berechnen]],
      )
    ][
      #canvas(length: 1mm, {
        import draw: *
        let g(k) = (2 + 9 * k, 4 + 5 * k)
        let f = g(1.7)
        let p = (f.at(0) + 5, f.at(1) - 9)
        line(g(-0.35), g(2.5), stroke: 1pt)
        marke(g(2.4), "south-east", $g$, abstand: 0.5)
        vektor(g(0), g(0.9), red)
        marke(g(0.5), "south-east", $arrow(u)$, farbe: red, abstand: 0.5)
        line(f, p, stroke: 1.3pt + purple)
        marke((f.at(0) + 2.5, f.at(1) - 4.5), "west", $d$, farbe: purple)
        rechter(f, (5, -9), (-9, -5), farbe: purple)
        punkt(g(0), $upright(A)$, lage: "north-west", farbe: blue)
        punkt(f, $upright(F)$, lage: "south")
        punkt(p, $upright(P)$, lage: "east")
      })
    ],
    grid(
      columns: (1fr, 3.1cm),
      inset: rand,
      column-gutter: 0.5em,
      align: (left, center + horizon),
    )[
      *Hilfsebene:* #blank[Ebene $H perp g$ durch $upright(P)$ schneidet $g$ im Lotfußpunkt.]
      #enum(
        [#blank[$H$ mit Normalenvektor $arrow(u)$ durch $upright(P)$ aufstellen]],
        [#blank[Schnittpunkt $upright(F) = g inter H$ berechnen]],
        [#blank[$d = abs(arrow("PF"))$ berechnen]],
      )
    ][
      #canvas(length: 1mm, {
        import draw: *
        // Ebene H steht senkrecht auf g, F ist der Durchstoßpunkt
        let g(k) = (13 + 9 * k, 7 + 2.2 * k)
        let (f, p) = (g(0), (13, 16))
        line(g(-1.3), f, stroke: 1pt)
        line((7.5, -1), (18.5, 4.5), (18.5, 20), (7.5, 14.5), close: true, fill: schimmer(f-farbe), stroke: 0.6pt + f-rand)
        line((7.5, g(-0.61).at(1)), f, stroke: (paint: luma(110), thickness: 0.8pt, dash: "dashed"))
        line(f, g(1.7), stroke: 1pt)
        vektor(f, g(1.15), red)
        marke(g(0.95), "south", $arrow(u)$, farbe: red)
        marke(g(-1.1), "south", $g$)
        line(f, p, stroke: 1.3pt + purple)
        marke((13, 12.5), "east", $d$, farbe: purple)
        rechter(f, (9, 2.2), (0, 1), farbe: purple)
        marke((7.9, 0), "south-west", $H$, farbe: f-rand, abstand: 0.4)
        punkt(p, $upright(P)$, lage: "west")
        punkt(f, $upright(F)$, lage: "north-west")
      })
    ],
    grid(
      columns: (1fr, 3.1cm),
      inset: rand,
      column-gutter: 0.5em,
      align: (left, center + horizon),
    )[
      *Minimierung:* #blank[Abstandsfunktion $f(t)$ minimieren.]
      #enum(
        [#blank[$arrow("PX") = (arrow(a) + t dot arrow(u)) - arrow(p)$ aufstellen]],
        [#blank[$f(t) = abs(arrow("PX"))$ als Funktion darstellen]],
        [#blank[Minimum von $f$ ist der Abstand $d$]],
      )
    ][
      #canvas(length: 1mm, {
        import draw: *
        let g(k) = (2 + 9 * k, 3 + 3.6 * k)
        let f = g(1.4)
        let p = (f.at(0) + 4, f.at(1) - 10)
        for k in (0.4, 0.8, 1.9, 2.4) { line(p, g(k), stroke: 0.5pt + luma(130)) }
        line(g(-0.2), g(2.75), stroke: 1pt)
        marke(g(2.7), "south-east", $g$, abstand: 0.5)
        vektor(g(0), g(0.75), red)
        marke(g(0.4), "south-east", $arrow(u)$, farbe: red, abstand: 0.5)
        line(f, p, stroke: 1.3pt + purple)
        rechter(f, (4, -10), (9, 3.6), farbe: purple)
        marke(((f.at(0) + p.at(0)) / 2, (f.at(1) + p.at(1)) / 2), "east", $d$, farbe: purple, abstand: 0.5)
        punkt(g(0), $upright(A)$, lage: "north", farbe: blue)
        punkt(f, $upright(F)$, lage: "south-east")
        punkt(g(2.4), $upright(X)$, lage: "north-west")
        punkt(p, $upright(P)$, lage: "west")
      })
    ],
  )
]

#let abstand-geraden-content = cell(title: "Abstand von windschiefen Geraden")[
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.4em,
    align: (left, center + horizon),
  )[
    #blank(block: true)[Der Abstand windschiefer Geraden $g$ und $h$ mit Stützpunkten $upright(Q)$ und $upright(P)$ sowie Richtungsvektoren $arrow(u)$ (von $g$) und $arrow(v)$ (von $h$) wird über eine *Hilfsebene* $E_h$ bestimmt, die $h$ enthält und parallel zu $g$ ist. Der Normalenvektor von $E_h$ ist $arrow(n) = arrow(u) times arrow(v)$.

    Der Abstand entspricht dem Abstand von $upright(Q)$ zu $E_h$:\
    $ d(g,h) = d(upright(Q), E_h) = (abs(arrow(n) dot arrow("PQ")))/(abs(arrow(n))) $
    wobei $arrow("PQ")$ der Verbindungsvektor der Stützpunkte ist.]
  ][
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(25, 11, 12)
      ebene(p)
      marke(p(0.97, 0.03), "south-east", $E_h$, farbe: e-rand, abstand: 0.3)
      // h liegt in der Ebene, g schwebt darüber; der Schatten g' läuft parallel zu g
      let h(k) = p(0.14 + 0.72 * k, 0.2 + 0.68 * k)
      let g(k) = p(0.06 + 0.88 * k, 0.72 - 0.4 * k)
      let hoch(q) = (q.at(0), q.at(1) + 13)
      line(h(-0.12), h(1.08), stroke: 1pt + zweite)
      marke(h(0.95), "north-west", $h$, farbe: zweite, abstand: 0.4)
      line(g(0), g(1), stroke: (paint: luma(110), thickness: 0.6pt, dash: "dashed"))
      line(hoch(g(-0.05)), hoch(g(1.1)), stroke: 1pt)
      marke(hoch(g(1.05)), "south", $g$)
      let (st-p, st-q, fuss) = (h(0.1), hoch(g(0.72)), g(0.72))
      vektor(st-p, st-q, black)
      marke((14.5, 14), "south-east", $arrow("PQ")$, abstand: 0.2)
      vektor(st-p, h(0.4), red)
      marke(h(0.33), "north-west", $arrow(v)$, farbe: red, abstand: 0.3)
      vektor(st-q, hoch(g(0.4)), red)
      marke(hoch(g(0.5)), "south", $arrow(u)$, farbe: red)
      let n = p(0.02, 0.35)
      vektor(n, (n.at(0), n.at(1) + 9), green)
      marke((n.at(0), n.at(1) + 8), "east", $arrow(n)$, farbe: green, abstand: 1.3)
      line(fuss, st-q, stroke: 1.3pt + purple)
      marke((fuss.at(0), fuss.at(1) + 9.7), "west", $d(g, h)$, farbe: purple)
      rechter(fuss, (-0.88 * 25 + 0.4 * 11, 0.4 * 12), (0, 1), farbe: purple)
      punkt(st-p, $upright(P)$, lage: "north", farbe: blue)
      punkt(st-q, $upright(Q)$, lage: "south", farbe: blue)
      circle(fuss, radius: 0.5, fill: black, stroke: none)
    })
  ]
]

#let abstand-punkt-ebene-content = cell(title: "Abstand zwischen Punkt und Ebene")[
  #grid(
    columns: (1fr, auto),
    column-gutter: 0.5em,
    align: (left, center + horizon),
  )[
    #blank(block: true)[Der Abstand wird über die *Lotgerade* $ell$ bestimmt, die durch $upright(Q)$ verläuft und senkrecht auf $E$ steht. Sie hat den Normalenvektor $arrow(n)$ als Richtungsvektor.]
    #enum(
      [#blank[*Lotgerade* $ell#h(0mm): arrow(x) = arrow(q) + t dot arrow(n)$ aufstellen]],
      [#blank[*Schnittpunkt* $upright(F) = ell inter E$ bestimmen]],
      [#blank[*Abstand* $d = abs(arrow("QF"))$ berechnen]],
    )
  ][
    #canvas(length: 1mm, {
      import draw: *
      let p = lage(18, 8, 8)
      let f = p(0.42, 0.5)
      let auf(k) = (f.at(0), f.at(1) + k)
      line(auf(-4), auf(-7), stroke: 0.8pt)
      ebene(p, name: $E$)
      line(f, auf(-4), stroke: (paint: luma(110), thickness: 0.8pt, dash: "dashed"))
      line(auf(12), auf(16), stroke: 0.8pt)
      marke(auf(15.5), "west", $ell$)
      line(f, auf(12), stroke: 1.3pt + purple)
      marke(auf(6.5), "east", $d$, farbe: purple)
      rechter(f, (1, 0), (0, 1), farbe: purple)
      let n = p(0.8, 0.5)
      vektor(n, (n.at(0), n.at(1) + 8), green)
      marke((n.at(0), n.at(1) + 7), "west", $arrow(n)$, farbe: green, abstand: 1.3)
      punkt(auf(12), $upright(Q)$, lage: "east")
      punkt(f, $upright(F)$, lage: "east")
    })
  ]
]

// ============================================================================
// LAYOUT
// ============================================================================

#show: summify.with(
  title: "Analytische Geometrie – SEK II",
  visible: variante != "leer",
  answers: variante == "voll",
  spread: mit-spread,
  // sehr dichter Satz wie im Vorbild
  mark-overflow: "pruefen" in sys.inputs,
  theme: thema,
  monochrome: "sw" in sys.inputs,
  theme-overrides: (typography: (font-size: if thema in ("classic", "classic-legacy") { 8.5pt } else { 8.3pt })),
)

#let green = green

// Zusätzliche Zelle für Stil c und e
#let punktprobe-content = cell(title: "Punktprobe")[
  #blank(block: true)[Ob ein Punkt $upright(P)$ auf der Geraden $g$ liegt, prüft man, indem man seinen Ortsvektor für $arrow(x)$ einsetzt und nach $r$ auflöst. Gibt es ein $r$, das alle drei Koordinaten erfüllt, liegt $upright(P)$ auf $g$.]
]

#below(ratios: if classic { (2fr, 1fr) } else { (1.97fr, 1fr) })[
  // Erste Zeile: Grundlagen + Geraden und Ebenen
  #beside(ratios: (4.9cm, 1fr))[
    #topic(title: "Grundlagen")[
      // Höhen nach Inhalt; die letzte Zelle füllt den Rest
      #cell-rows(ratios: (auto, auto, auto, auto, 1fr),
        vektoren-content,
        vektoraddition-content,
        skalarmultiplikation-content,
        kollinearitaet-content,
        laenge-vektor-content,
      )
    ]
  ][
    #topic(title: "Geraden und Ebenen")[
      #cell-columns(ratios: if classic { (7.5cm, 14cm, 1fr) } else { (7.7cm, 13.9cm, 1fr) })[
        #cell-rows(
          ratios: if mit-zellen { (auto, auto, auto, 1fr) } else { (auto, auto, 1fr) },
          parametergleichung-gerade-content,
          zwei-punkte-gerade-content,
          koordinatengleichung-gerade-content,
          ..if mit-zellen { (punktprobe-content,) } else { () },
        )
      ][
        // Platz nach Inhalt verteilt, damit alle drei Zellen gleich dicht wirken
        #cell-rows(ratios: (1fr, 1.09fr, 1.06fr),
          lagebeziehung-geraden-content,
          lagebeziehung-gerade-ebene-content,
          lagebeziehung-ebenen-content,
        )
      ][
        #cell-rows(ratios: (auto, auto, auto, 1fr),
          parametergleichung-ebene-content,
          normalengleichung-ebene-content,
          koordinatengleichung-ebene-content,
          hessesche-normalform-content,
        )
      ]
    ]
  ]
][
  // Zweite Zeile: Geometrische Anwendungen
  #topic(title: "Geometrische Anwendungen")[
    #cell-columns(ratios: (8.3cm, 9.7cm, 10cm, 1fr))[
      #cell-rows(ratios: (auto, 1fr),
        skalarprodukt-content,
        winkel-projektion-content,
      )
    ][
      #winkel-geraden-ebenen-content
    ][
      #abstand-gerade-punkt-content
    ][
      #cell-rows(ratios: (auto, 1fr),
        abstand-punkt-ebene-content,
        abstand-geraden-content,
      )
    ]
  ]
]
