// Beispiel: Advanced Organizer „Analysis – Einführungsphase“ auf A3 quer,
// Jahrgang 11 nach dem Kerncurriculum Niedersachsen 2018 (Lernbereiche
// „Elementare Funktionenlehre“ und „Ableitungen“). Produkt- und Kettenregel,
// e-Funktion und Integral folgen erst in der Qualifikationsphase, siehe
// analysis-grundkurs.typ und analysis.typ.
//
//   typst compile analysis-einfuehrungsphase.typ                          voll
//   typst compile --input variante=luecken analysis-einfuehrungsphase.typ  Lücken (blank)
//   typst compile --input variante=leer analysis-einfuehrungsphase.typ     leer (visible: false)
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *
#import "analysis.typ": achsen, flatter, graph, gruen, hilfslinie, klein, marke, neben, punkt, tafel
#import "analysis-grundkurs.typ": optimieren

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

#set text(lang: "de")

#let dunkelorange = orange.darken(10%)
// Vorzeichen ohne den Abstand eines Rechenzeichens, für Punkte wie (−1|−1)
#let minus = math.class("normal", $-$)

// Kleine Bilder in gleich breiten Spalten, darunter je eine Unterschrift
#let bildreihe(..paare) = grid(
  columns: (1fr,) * paare.pos().len(),
  column-gutter: 2mm,
  row-gutter: 1mm,
  align: center + horizon,
  ..paare.pos().map(p => p.at(0)),
  ..paare.pos().map(p => flatter(p.at(1))),
)

// ---------------------------------------------------------------------------
// Potenzfunktionen
// ---------------------------------------------------------------------------

#let farben = (blue, red, gruen)

// Drei Potenzfunktionen in einem Bild; `teile` sind die gezeichneten Intervalle
#let potenzbild(exponenten, teile, m, unten: -2, oben: 14.5, namen: ()) = canvas(length: 1mm, {
  achsen(-19, 20, unten, oben)
  hilfslinie((m.at(0), 0), (m.at(0), m.at(1)), (0, m.at(1)))
  for (n, farbe) in exponenten.zip(farben) {
    for (von, bis) in teile(n) { graph(x => calc.pow(x, n), von, bis, m, farbe: farbe, dicke: 0.9pt) }
  }
  punkt(m)
  for (ort, lage, body, farbe) in namen { marke(ort, lage, body, farbe: farbe, abstand: 0.3) }
})

#let hoch(y, n) = calc.pow(y, 1 / calc.abs(n))
#let parabeln = cell(title: [Parabeln: $f(x) = x^n$])[
  #bildreihe(
    (
      potenzbild((2, 4, 6), n => ((-hoch(2.1, n), hoch(2.1, n)),), (9, 5.6), oben: 15, namen: (
        ((13.4, 11.2), "west", $x^2$, blue), ((-10.2, 12.2), "south", $x^4, x^6$, red),
      )),
      [*$n$ gerade:* symmetrisch zur #blank[#box[*$y$-Achse*]]\ $f(x) -> infinity$ für $x -> plus.minus infinity$],
    ),
    (
      potenzbild((1, 3, 5), n => ((-hoch(1.6, n), hoch(2.1, n)),), (9, 5.6), unten: -9.5, oben: 15, namen: (
        ((18.6, 10.5), "west", $x$, blue), ((11.2, 12.2), "south", $x^3, x^5$, red),
      )),
      [*$n$ ungerade:* symmetrisch zum #blank[*Ursprung*]\ $f(x) -> plus.minus infinity$ für $x -> plus.minus infinity$],
    ),
  )
  *Parabeln vom Grad $n$* ($n >= 2$) verlaufen durch $(0|0)$ und #blank[$(1|1)$], bei geradem $n$ auch durch #blank[$(-1|1)$], bei ungeradem durch #blank[$(-1|minus 1)$].
]

#let hyperbeln = cell(title: [Hyperbeln: $f(x) = x^(-n) = 1/x^n$])[
  #let aeste(oben, rand, links: 2.3) = n => ((-rand, -1 / hoch(links, n)), (1 / hoch(oben, n), rand))
  #bildreihe(
    (
      potenzbild((-2, -4), aeste(2.3, 2), (9, 5.4), namen: (
        ((15, 2.2), "south-west", $1/x^2$, blue), ((3.5, 10.5), "center", $1/x^4$, red),
      )),
      [*$n$ gerade:* symmetrisch zur #blank[#box[*$y$-Achse*]]],
    ),
    (
      potenzbild((-1, -3), aeste(2.3, 2, links: 1.7), (9, 5.4), unten: -9.5, namen: (
        ((14, 3.8), "south-west", $1/x$, blue), ((-3.5, 10), "center", $1/x^3$, red),
      )),
      [*$n$ ungerade:* symmetrisch zum #blank[*Ursprung*]],
    ),
  )
  Es gilt #blank[$D_f = RR without {0}$]. Beide Achsen sind *Asymptoten*: Für #box[$x -> plus.minus infinity$] geht #blank[#box[$f(x) -> 0$]]. Alle verlaufen durch $(1|1)$, bei geradem $n$ auch durch #blank[$(-1|1)$], bei ungeradem durch #blank[$(-1|minus 1)$].
]

#let wurzel = cell(title: [Wurzelfunktionen])[
  #neben[
    Wurzeln sind Potenzen mit einem Bruch im Exponenten:
    #blank(block: true)[$ root(n, x) = x^(1/n) quad (n >= 2) $]
    #blank[$D_f = W_f = RR_0^+$]\
    Alle verlaufen durch $(0|0)$ und $(1|1)$.
  ][
    #canvas(length: 1mm, {
      let m = (8, 8.5)
      achsen(-3, 39, -2, 21)
      hilfslinie((8, 0), (8, 8.5), (0, 8.5))
      // als y ↦ (yⁿ | y) gezeichnet, damit der Anfang glatt bleibt
      for (n, farbe) in ((2, blue), (3, red)) {
        draw.line(..range(61).map(i => {
          let y = hoch(4.3, n) * i / 60
          (calc.pow(y, n) * 8, y * 8.5)
        }), stroke: 1.1pt + farbe)
      }
      punkt((8, 8.5))
      marke((8, 0), "north", $1$)
      marke((0, 8.5), "east", $1$)
      marke((30, 17), "south-east", $sqrt(x)$, farbe: blue, abstand: 0.6)
      marke((30, 12.8), "north", $root(3, x)$, farbe: red, abstand: 0.5)
    })
  ]
]

#let parameter = cell(title: [Parameter verändern: $g(x) = a dot f(b dot (x - c)) + d$])[
  #tafel(
    (auto, 1fr),
    kopf: false,
    [$a$], [Streckung in $y$-Richtung mit #blank[*Faktor $abs(a)$*], bei $a < 0$ auch Spiegelung an der #blank[$x$-Achse]],
    [$b$], [Streckung in $x$-Richtung mit #blank[*Faktor $1/abs(b)$*], bei $b < 0$ auch Spiegelung an der #blank[$y$-Achse]],
    [$c$], [Verschiebung um $c$ in $x$-Richtung: $c > 0$ nach #blank[*rechts*]],
    [$d$], [Verschiebung um $d$ in $y$-Richtung: $d > 0$ nach #blank[*oben*]],
  )
  #neben[
    #example[Aus #text(blue)[$f(x) = x^2$] wird #text(dunkelorange)[$g(x) = -1/2 (x - 3)^2 + 2$]:] an der #blank[$x$-Achse] gespiegelt, in $y$-Richtung mit Faktor #blank[$1/2$] gestaucht, um $3$ nach #blank[rechts] und $2$ nach #blank[oben] verschoben.
  ][
    #canvas(length: 1mm, {
      let m = (6, 6)
      achsen(-10, 37, -6, 17)
      graph(x => x * x, -1.65, 1.65, m)
      graph(x => -0.5 * calc.pow(x - 3, 2) + 2, -0.1, 5.5, m, farbe: dunkelorange)
      hilfslinie((18, 0), (18, 12), (0, 12))
      punkt((18, 12), farbe: dunkelorange)
      marke((18, 0), "north", $3$)
      marke((0, 12), "east", $2$, abstand: 0.6)
      marke((10, 14.5), "west", $f$, farbe: blue)
      marke((26.5, 8.7), "west", $g$, farbe: dunkelorange)
    })
  ]
]

// ---------------------------------------------------------------------------
// Ganzrationale Funktionen
// ---------------------------------------------------------------------------

#let globalverhalten = cell(title: [Grad und Globalverhalten])[
  Summen von Potenzfunktionen mit Vorfaktoren (*Koeffizienten*) heißen *ganzrational*. Der höchste Exponent $n$ ist der *Grad*, $a_0$ der #blank[#box[$y$-Achsenabschnitt]]:
  #blank(block: true)[$ f(x) = a_n x^n + a_(n-1) x^(n-1) + ... + a_1 x + a_0 quad (a_n eq.not 0) $]
  Für $x -> plus.minus infinity$ entscheidet allein der Summand #blank[*$a_n x^n$*] über den Verlauf:
  #let mini(links, rechts) = canvas(length: 1mm, {
    let ast(x, richtung, farbe) = draw.bezier(
      (x * 3.6, richtung * 1), (x * 8, richtung * 7), (x * 6.8, richtung * 2),
      stroke: 1.1pt + farbe, mark: (end: "stealth", fill: farbe, scale: 0.35),
    )
    draw.line((-9, 0), (9, 0), stroke: 0.5pt)
    draw.line((0, -7), (0, 7), stroke: 0.5pt)
    draw.line((-3.6, links * 1), (3.6, rechts * 1), stroke: (paint: luma(120), thickness: 0.7pt, dash: "dotted"))
    ast(-1, links, if links > 0 { blue } else { red })
    ast(1, rechts, if rechts > 0 { blue } else { red })
  })
  #bildreihe(
    (mini(1, 1), [$n$ gerade\ $a_n > 0$]),
    (mini(-1, -1), [$n$ gerade\ $a_n < 0$]),
    (mini(-1, 1), [$n$ ungerade\ $a_n > 0$]),
    (mini(1, -1), [$n$ ungerade\ $a_n < 0$]),
  )
]

#let symmetrie = cell(title: [Symmetrie])[
  - *achsensymmetrisch zur $y$-Achse*, wenn alle Exponenten #blank[*gerade*] sind: #blank[$f(-x) = f(x)$]
  - *punktsymmetrisch zum Ursprung*, wenn alle Exponenten #blank[*ungerade*] sind: #blank[$f(-x) = -f(x)$]
  #let mini(f, rand, m, farbe) = canvas(length: 1mm, {
    draw.line((-10, 0), (10, 0), stroke: 0.5pt)
    draw.line((0, -6), (0, 7), stroke: 0.5pt)
    graph(f, -rand, rand, m, farbe: farbe)
  })
  #bildreihe(
    (mini(x => -calc.pow(x, 4) + 3 * x * x, 1.85, (4.8, 2.6), blue), $-x^4 + 3x^2$),
    (mini(x => 1 - x * x, 1.4, (5.5, 5.5), blue), $-x^2 + 1$),
    (mini(x => calc.pow(x, 3) - x, 1.35, (6.5, 5.5), red), $x^3 - x$),
    (mini(x => -2 * calc.pow(x, 5) + 7 * calc.pow(x, 3), 1.83, (4.8, 0.62), red), $-2x^5 + 7x^3$),
  )
  Eine Konstante wie $1 = 1 dot x^0$ zählt als *gerader* Exponent.
]

#let nullstellen = cell(title: [Nullstellen: $f(x) = 0$])[
  #tafel(
    (auto, 1fr),
    kopf: false,
    [*Wurzelziehen*], [$1/3 x^4 - 27 = 0$\ #blank[$x^4 = 81$, also $x = 3$ oder $x = -3$]],
    [*Ausklammern*], [$x^3 - 4x^2 = 0$\ #blank[$x^2 dot (x - 4) = 0$, also $x = 0$ oder $x = 4$]],
    [*$p$-$q$-Formel*], [$x^2 + p x + q = 0$\ #blank[$x_(1,2) = -p/2 plus.minus sqrt((p/2)^2 - q)$]],
    [*Substitution*], [$x^4 - 5x^2 + 4 = 0$ mit $z = x^2$\ #blank[$z = 1$ oder $z = 4$, also $x = plus.minus 1$ oder $x = plus.minus 2$]],
  )
  *Satz vom Nullprodukt:* Ein Produkt ist genau dann null, wenn #blank[*mindestens ein Faktor*] null ist.
]

#let linearfaktoren = cell(title: [Linearfaktoren und Vielfachheit])[
  Hat $f$ die Nullstelle $x_1$, lässt sich #blank[*$(x - x_1)$*] ausklammern. Eine Funktion vom Grad $n$ hat daher #blank[*höchstens $n$*] Nullstellen. Der Exponent des Faktors bestimmt, wie der Graph dort verläuft:
  #let mini(f, rand) = canvas(length: 1mm, {
    draw.line((-10, 0), (10, 0), stroke: 0.5pt)
    graph(f, -rand, rand, (8, 6))
    punkt((0, 0), farbe: dunkelorange)
    marke((0, 0), "north-west", $x_1$, abstand: 0.7)
  })
  #bildreihe(
    (mini(x => x, 1), [einfach: $(x - x_1)$\ #blank[*schneidet*]]),
    (mini(x => x * x, 1.1), [doppelt: $(x - x_1)^2$\ #blank[*berührt*]]),
    (mini(x => calc.pow(x, 3), 1.1), [dreifach: $(x - x_1)^3$\ #blank[*Sattelpunkt*]]),
  )
  #flatter[#example[$f(x) = x^3 - 6x^2 + 9x =$ #blank[$x dot (x - 3)^2$]:] #blank[$0$ ist einfache, $3$ doppelte Nullstelle.]]
]

// ---------------------------------------------------------------------------
// Ableitung
// ---------------------------------------------------------------------------

#let f-steil(x) = 0.32 * x * x + 0.7
#let mittlere = cell(title: [Mittlere Änderungsrate])[
  #neben[
    *Differenzenquotient* im Intervall #box[$[x_0; x_1]$], Steigung der #text(red)[*Sekante*] durch $P$ und $Q$:
    #blank(block: true)[$ m = (f(x_1) - f(x_0)) / (x_1 - x_0) $]
  ][
    #canvas(length: 1mm, {
      let m = (9, 4.3)
      achsen(-3, 40, -2, 24)
      graph(f-steil, 0, 3.95, m)
      let (a, b) = (1.2, 3.4)
      let st = (f-steil(b) - f-steil(a)) / (b - a)
      graph(x => f-steil(a) + st * (x - a), 0.55, 3.8, m, farbe: red, dicke: 0.8pt)
      let (p, q) = ((a * 9, f-steil(a) * 4.3), (b * 9, f-steil(b) * 4.3))
      let ecke = (q.at(0), p.at(1))
      hilfslinie(p, (p.at(0), 0))
      hilfslinie(ecke, (q.at(0), 0))
      draw.line(p, ecke, q, stroke: 0.7pt + red)
      punkt(p)
      punkt(q)
      marke(p, "south-east", $P$, abstand: 0.6)
      marke(q, "south-east", $Q$, abstand: 0.6)
      marke((p.at(0), 0), "north", $x_0$)
      marke((q.at(0), 0), "north", $x_1$)
      marke(((a + b) * 4.5, p.at(1)), "north", $x_1 - x_0$, abstand: 0.5)
      marke((q.at(0), (p.at(1) + q.at(1)) / 2 - 3), "west", rotate(-90deg, reflow: true, $f(x_1) - f(x_0)$), abstand: 0.5)
    })
  ]
  #example[beim Weg $s(t)$ die Durchschnittsgeschwindigkeit]
]

#let lokale = cell(title: [Lokale Änderungsrate: Ableitung])[
  #neben[
    Rückt $Q$ auf $P$ zu, wird aus der #text(red)[Sekante] die #text(gruen)[*Tangente*]. Ihre Steigung ist die *Ableitung* $f'(x_0)$.
  ][
    #canvas(length: 1mm, {
      let m = (9, 4.3)
      achsen(-3, 40, -2, 23)
      graph(f-steil, 0, 3.9, m)
      let a = 1.2
      for (b, hell) in ((3.4, 65%), (2.6, 40%), (1.9, 0%)) {
        let st = 0.32 * (a + b)
        graph(x => f-steil(a) + st * (x - a), 0.5, calc.min(4.1, b + 0.6), m, farbe: red.lighten(hell), dicke: 0.7pt)
        punkt((b * 9, f-steil(b) * 4.3), farbe: red.lighten(hell))
      }
      graph(x => f-steil(a) + 0.64 * a * (x - a), 0.15, 4.1, m, farbe: gruen)
      hilfslinie((a * 9, 0), (a * 9, f-steil(a) * 4.3))
      punkt((a * 9, f-steil(a) * 4.3))
      marke((a * 9, 0), "north", $x_0$)
      marke((a * 9, f-steil(a) * 4.3), "south-east", $P$, abstand: 0.6)
      marke((3.4 * 9, f-steil(3.4) * 4.3), "south-east", $Q$, farbe: red, abstand: 0.6)
      marke((33, 10.4), "north", [Tangente], farbe: gruen, abstand: 0.6)
    })
  ]
  #blank(block: true)[$ f'(x_0) = lim_(x -> x_0) (f(x) - f(x_0)) / (x - x_0) = lim_(h -> 0) (f(x_0 + h) - f(x_0)) / h $]
  #flatter[#example[$f(x) = x^2$:] #blank[$f'(3) = 6$, denn $(6h + h^2) slash h = 6 + h$]]
]

#let regeln = cell(title: [Ableitungsregeln])[
  #tafel(
    (auto, auto, auto, 1fr),
    [*Regel*], [*Funktion*], [*Ableitung*], [*Beispiel*],
    [Potenz], [$x^n$], blank[$n dot x^(n-1)$], [$(x^7)' = 7x^6$],
    [Summe], [$g + h$], blank[$g' + h'$], [$(x^2 - x^3)' = 2x - 3x^2$],
    [Faktor], [$a dot g$], blank[$a dot g'$], [$(7x^2)' = 14x$],
  )
  Die Potenzregel gilt auch für negative Zahlen und Brüche im Exponenten:
  #blank(block: true)[$ (1/x)' = (x^(-1))' = -1/x^2 quad quad (sqrt(x))' = (x^(1/2))' = 1/(2 sqrt(x)) $]
]

#let trigonometrisch = cell(title: [Trigonometrische Funktionen])[
  #align(center, canvas(length: 1mm, {
    let m = (9.3, 6)
    achsen(-3, 66, -9, 10)
    graph(x => calc.sin(x), 0, 6.75, m)
    graph(x => calc.cos(x), 0, 6.75, m, farbe: red)
    for i in (1, 2, 3, 4) {
      let x = i * calc.pi / 2 * 9.3
      let (s, c) = (calc.sin(i * calc.pi / 2) * 6, calc.cos(i * calc.pi / 2) * 6)
      hilfslinie((x, s), (x, c))
      let (ts, tc) = if calc.odd(i) { ([E], [N]) } else { ([W], [E]) }
      punkt((x, s), farbe: blue)
      punkt((x, c), farbe: red)
      marke((x, s), if i == 1 { "south" } else if i == 3 { "north" } else if i == 2 { "south-west" } else { "south-east" }, ts, farbe: blue, abstand: 1.1)
      marke((x, c), if i == 2 { "north" } else if i == 4 { "south" } else if i == 1 { "south-west" } else { "south-east" }, tc, farbe: red, abstand: 1.1)
    }
    marke((21.5, 4.6), "south-west", $sin(x)$, farbe: blue, abstand: 0.4)
    marke((52.5, 4.6), "south-east", $cos(x)$, farbe: red, abstand: 0.4)
  }))
  E Extrempunkt, W Wendepunkt, N Nullstelle
  #tafel(
    (auto, 1fr, 1fr, 1fr, 1fr),
    kopf: false,
    ausrichtung: center + horizon,
    [$f(x)$], [$sin(x)$], [$cos(x)$], [$-sin(x)$], [$-cos(x)$],
    [$f'(x)$], blank[$cos(x)$], blank[$-sin(x)$], blank[$-cos(x)$], blank[$sin(x)$],
  )
]

#let tangente = cell(title: [Tangente und Normale])[
  #neben[
    #def[Tangente $t$][Steigung\ #blank[$m = f'(x_0)$]]\
    #def[Normale $n$][senkrecht zu $t$,\ Steigung #blank[$-1/m$]]

    #example[$f(x) = 1/2 x^2$ in $P(2|2)$]\
    + Ansatz $y = m x + b$
    + Steigung $m = f'(2) =$ #blank[$2$]
    + $P$ einsetzen: #blank[$2 = 2 dot 2 + b$]
    + Nach $b$ auflösen: #blank[$b = -2$]
    $t: y =$ #blank[$2x - 2$], $n: y =$ #blank[$-1/2 x + 3$]
  ][
    #canvas(length: 1mm, {
      let m = (6, 6)
      achsen(-4, 28, -7, 23)
      graph(x => 0.5 * x * x, -0.6, 2.75, m)
      graph(x => 2 * x - 2, 0.55, 2.85, m, farbe: gruen, dicke: 0.9pt)
      graph(x => 3 - 0.5 * x, -0.4, 4.4, m, farbe: dunkelorange, dicke: 0.9pt)
      // rechter Winkel zwischen t und n
      let s = 1 / calc.sqrt(5)
      let e(u, v) = (12 + 2.2 * (u * 2 * s + v * s), 12 + 2.2 * (-u * s + v * 2 * s))
      draw.line(e(1, 0), e(1, 1), e(0, 1), stroke: 0.5pt)
      punkt((12, 12))
      marke((12, 12), "north-east", $P$, abstand: 1.2)
      marke((16.5, 22), "east", $f$, farbe: blue, abstand: 1.2)
      marke((16.8, 20.5), "west", $t$, farbe: gruen, abstand: 0.8)
      marke((24, 6), "south", $n$, farbe: dunkelorange, abstand: 0.7)
    })
  ]
]

// ---------------------------------------------------------------------------
// Funktionsuntersuchung
// ---------------------------------------------------------------------------

// Übereinander stehende Graphen; `stellen` sind die gestrichelten Senkrechten
#let tafelbild(f, von, bis, m, farbe, name, links, rechts, unten, oben, stellen, strich: none, mehr: none) = canvas(length: 1mm, {
  let (u, o) = if strich == none { (unten, oben) } else { strich }
  for x in stellen { hilfslinie((x * m.at(0), u), (x * m.at(0), o)) }
  achsen(links, rechts, unten, oben, y: none)
  graph(f, von, bis, m, farbe: farbe)
  marke((bis * m.at(0), f(bis) * m.at(1)), "west", name, farbe: farbe, abstand: 0.6)
  mehr
})
#let stapel(abstand: 1.5mm, ..zeilen) = grid(
  columns: (auto, 1fr),
  column-gutter: 2.5mm,
  row-gutter: abstand,
  align: (left + horizon, left + horizon),
  ..zeilen.pos().map(z => (z.at(0), flatter(z.at(1)))).flatten(),
)

#let graphisch = cell(title: [Graphisches Ableiten])[
  #let m = (8.5, 4.6)
  #let wort(x, y, t, farbe) = marke((x, y), "center", t, farbe: farbe, abstand: 0)
  #stapel(
    (
      tafelbild(
        x => 0.0625 * calc.pow(x, 4) - 0.5 * calc.pow(x, 3) + x * x + 0.4, 0, 4.9, m, blue, $f$, -2, 46, -1, 11.5, (2, 4),
        mehr: { wort(8, 9.6, [steigt], blue); wort(25.5, 9.6, [fällt], blue) },
      ),
      [Wo $f$ steigt, ist #blank[$f'(x) > 0$]. Wo $f$ fällt, ist #blank[$f'(x) < 0$].],
    ),
    (
      tafelbild(
        x => 0.25 * x * (x - 2) * (x - 4), 0, 4.75, m, red, $f'$, -2, 46, -4.8, 10, (2, 4),
        mehr: {
          wort(8, 6.5, $f' > 0$, red); wort(25.5, 3, $f' < 0$, red)
          for x in (17, 34) { punkt((x, 0), farbe: red) }
        },
      ),
      [An Hoch- und Tiefpunkten hat $f'$ eine #blank[*Nullstelle*].],
    ),
  )
  Die *Ableitungsfunktion* $f'$ gibt zu jeder Stelle die #blank[*Steigung*] des Graphen von $f$ an.
]

#let monotonie = cell(title: [Monotonie])[
  // steigt bis 2, fällt bis 4, steigt bis 7 mit waagerechtem Stück von 5 bis 6
  #let f(x) = if x < 2 { 1 - calc.cos(calc.pi * x / 2) } else if x < 4 { 1.3 + 0.7 * calc.cos(calc.pi * (x - 2) / 2) } else if x < 5 {
    1.05 - 0.45 * calc.cos(calc.pi * (x - 4))
  } else if x < 6 { 1.5 } else { 1.9 - 0.4 * calc.cos(calc.pi * (x - 6)) }
  #let b = 9
  #align(center, canvas(length: 1mm, {
    draw.line((-2, 0), (68, 0), mark: (end: "stealth", fill: black, scale: 0.35), stroke: 0.5pt)
    for (von, bis, mitte, farbe, t) in ((0, 2, 0.9, gruen, [streng steigend]), (2, 4, 3.05, red, [streng fallend]), (4, 7, 5.4, purple, [monoton steigend])) {
      graph(f, von, bis, (b, 5), farbe: farbe)
      marke((mitte * b, 13), "south", t, farbe: farbe, abstand: 0)
    }
    for (x, t) in ((0, $a$), (2, $b$), (4, $c$), (7, $d$)) {
      hilfslinie((x * b, 0), (x * b, 12))
      marke((x * b, 0), "north", t, abstand: 0.7)
    }
  }))
  Gilt überall im Intervall
  #tafel(
    (auto, 1fr),
    kopf: false,
    [$f'(x) > 0$], [$f$ ist dort #blank[*streng monoton steigend*]],
    [$f'(x) < 0$], [$f$ ist dort #blank[*streng monoton fallend*]],
    [$f'(x) >= 0$], [$f$ ist dort #blank[*monoton steigend*]],
    [$f'(x) <= 0$], [$f$ ist dort #blank[*monoton fallend*]],
  )
  *Streng* steigend: aus $x_1 < x_2$ folgt $f(x_1) < f(x_2)$. Ohne „streng“ reicht $f(x_1) <= f(x_2)$, der Graph darf also waagerecht verlaufen.
]

#let extremstellen = cell(title: [Extremstellen])[
  #let b = 6.8
  #let y1(x) = -3 / 16 * calc.pow(x, 5) + 1.25 * calc.pow(x, 3)
  #let y2(x) = -15 / 16 * calc.pow(x, 4) + 3.75 * x * x
  #let y3(x) = -3.75 * calc.pow(x, 3) + 7.5 * x
  #let s = (-2, 0, 2)
  #stapel(
    (
      tafelbild(y1, -2.85, 2.85, (b, 1.35), blue, none, -22, 24, -10, 10.5, s, strich: (-6.5, 6.5), mehr: {
        for (x, t, l, farbe) in ((-2, $T(-2|minus 4)$, "north-west", red), (0, [S], "north-west", purple), (2, $H(2|4)$, "south-east", red)) {
          punkt((x * b, y1(x) * 1.35), farbe: farbe)
          marke((x * b, y1(x) * 1.35), l, t, farbe: farbe, abstand: 0.7)
        }
        punkt((-2.85 * b, y1(-2.85) * 1.35))
        punkt((2.85 * b, y1(2.85) * 1.35))
        marke((-2.85 * b, y1(-2.85) * 1.35), "west", [glob. Max.], abstand: 0.9)
        marke((2.85 * b, y1(2.85) * 1.35), "east", [glob. Min.], abstand: 0.9)
        marke((2.55 * b, 1), "south-west", $f$, farbe: blue)
      }),
      [$x = -2$ ist *Extremstelle*, $f(-2) = -4$ *Extremwert*, hier ein #blank[*lokales Minimum*].\ *Globale* Extrema können am #blank[*Rand*] liegen.],
    ),
    (
      tafelbild(y2, -2.24, 2.24, (b, 1.5), red, $f'$, -22, 24, -8.5, 8, s, mehr: {
        for x in s { punkt((x * b, 0), farbe: if x == 0 { purple } else { red }) }
        for (x, y, t) in ((-17.5, -3, $-$), (-7, 2.2, $+$), (7, 2.2, $+$), (17.5, -3, $-$)) { marke((x, y), "center", t, farbe: red, abstand: 0) }
      }),
      [#text(red)[*Notwendig:*] #blank[$f'(x_0) = 0$]\
        #text(red)[*Hinreichend:*] zusätzlich Vorzeichenwechsel von $f'$:\
        $+$ nach $-$: #blank[*Hochpunkt*]\
        $-$ nach $+$: #blank[*Tiefpunkt*]\
        keiner: #blank[*Sattelpunkt* S]],
    ),
    (
      tafelbild(y3, -2.2, 2.2, (b, 0.38), gruen, $f''$, -22, 24, -9, 9, s, mehr: {
        for x in (-2, 2) { punkt((x * b, y3(x) * 0.38), farbe: gruen) }
        marke((-2 * b, 15 * 0.38), "west", $f''(-2) > 0$, farbe: gruen, abstand: 1.2)
        marke((2 * b, -15 * 0.38), "east", $f''(2) < 0$, farbe: gruen, abstand: 1.2)
      }),
      [*Oder:* $f'(x_0) = 0$ und\
        #blank[$f''(x_0) < 0$: Hochpunkt]\
        #blank[$f''(x_0) > 0$: Tiefpunkt]\
        Bei $f''(x_0) = 0$ hilft der Vorzeichenwechsel.],
    ),
  )
]

#let wendestellen = cell(title: [Zweite Ableitung und Wendestellen])[
  #let b = 7
  #let y1(x) = 0.0625 * calc.pow(x, 4) - 0.5 * calc.pow(x, 3) + 1.125 * x * x - x + 2.9
  #let y2(x) = 0.25 * calc.pow(x, 3) - 1.5 * x * x + 2.25 * x - 1
  #let y3(x) = 0.75 * (x - 1) * (x - 3)
  #let zahlen = for x in (1, 3) { marke((x * b, 0), "north-west", str(x), abstand: 0.5) }
  An einer *Wendestelle* wechselt die #blank[*Krümmung*]. Die Steigung ist dort lokal am #blank[größten] (Wechsel von links- zu rechtsgekrümmt) oder am #blank[kleinsten].
  #stapel(
    abstand: 4mm,
    (
      tafelbild(y1, -0.45, 5.4, (b, 4), blue, $f$, -4, 42, -2, 19.5, (1, 3), mehr: {
        punkt((b, y1(1) * 4), farbe: purple)
        punkt((3 * b, y1(3) * 4), farbe: gruen)
        marke((b, y1(1) * 4), "south-west", [S], farbe: purple, abstand: 0.7)
        marke((3 * b, y1(3) * 4), "south-west", [W], farbe: gruen, abstand: 0.7)
        for (x, t) in ((3.7, [links]), (2 * b, [rechts]), (4.2 * b, [links])) { marke((x, 17), "center", t, farbe: gruen, abstand: 0) }
      }),
      [#blank[$f''(x) > 0$]: *linksgekrümmt*\ #blank[$f''(x) < 0$]: *rechtsgekrümmt*\
        Ein *Sattelpunkt* S ist ein Wendepunkt mit #blank[waagerechter] Tangente.],
    ),
    (
      tafelbild(y2, -0.35, 4.75, (b, 3.6), red, $f'$, -4, 42, -7.5, 10, (1, 3), mehr: {
        zahlen
        for x in (1, 3) { punkt((x * b, y2(x) * 3.6), farbe: red) }
      }),
      [$f'$ hat an den Wendestellen #blank[*Extrempunkte*].],
    ),
    (
      tafelbild(y3, -0.2, 4.25, (b, 3.6), gruen, $f''$, -4, 42, -5.5, 11, (1, 3), mehr: {
        zahlen
        for x in (1, 3) { punkt((x * b, 0), farbe: gruen) }
        for (x, y, t) in ((3, 2, $+$), (2 * b, -4.3, $-$), (4.1 * b, 2, $+$)) { marke((x, y), "center", t, farbe: gruen, abstand: 0) }
      }),
      [#text(gruen)[*Notwendig:*] #blank[$f''(x_0) = 0$]\
        #text(gruen)[*Hinreichend:*] zusätzlich Vorzeichenwechsel von $f''$],
    ),
    (
      tafelbild(x => 1.5 * x - 3, -0.2, 4.4, (b, 2), purple, $f'''$, -4, 42, -8, 9, (1, 3), mehr: {
        zahlen
        for x in (1, 3) { punkt((x * b, (1.5 * x - 3) * 2), farbe: purple) }
      }),
      [*Oder:* $f''(x_0) = 0$ und #blank[$f'''(x_0) eq.not 0$]],
    ),
  )
]

#let beispiel = cell(title: [Beispiel: Extrem- und Wendepunkte])[
  #example[$f(x) = x^3 - 6x^2 + 9x$] mit $f'(x) =$ #blank[$3x^2 - 12x + 9$] und $f''(x) =$ #blank[$6x - 12$]
  #tafel(
    (auto, 1fr),
    kopf: false,
    [*Notwendig*], [$f'(x) = 0$: #blank[$x^2 - 4x + 3 = 0$, also $x = 1$ oder $x = 3$]],
    [*Hinreichend*], [#blank[$f''(1) = -6 < 0$: Hochpunkt]\ #blank[$f''(3) = 6 > 0$: Tiefpunkt]],
    [*Punkte*], [#blank[$f(1) = 4$, also $H(1|4)$]\ #blank[$f(3) = 0$, also $T(3|0)$]],
    [*Wendepunkt*], [$f''(x) = 0$: #blank[$x = 2$, $f'''(2) = 6 eq.not 0$, also $W(2|2)$]],
  )
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: "Analysis – Einführungsphase",
  mark-overflow: "pruefen" in sys.inputs,
  theme: thema,
  monochrome: "sw" in sys.inputs,
  visible: variante != "leer",
  answers: variante == "voll",
  spread: true,
  theme-overrides: (typography: (font-size: 9.5pt)),
)

// Lieber etwas weitere Wortabstände als getrennte Wörter
#set text(costs: (hyphenation: 6000%))

#below(ratios: (1fr, 1.33fr))[
  #beside(ratios: (1fr, 1fr))[
    #topic(title: "Potenzfunktionen")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1fr, auto), parabeln, hyperbeln)
      ][
        #cell-rows(ratios: (1fr, auto), parameter, wurzel)
      ]
    ]
  ][
    #topic(title: "Ganzrationale Funktionen")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1fr, auto), globalverhalten, symmetrie)
      ][
        #cell-rows(ratios: (1fr, auto), nullstellen, linearfaktoren)
      ]
    ]
  ]
][
  #beside(ratios: (2fr, 3fr))[
    #topic(title: "Ableitungen")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (auto, 1fr, auto), mittlere, lokale, graphisch)
      ][
        #cell-rows(ratios: (auto, 1fr, auto), regeln, trigonometrisch, tangente)
      ]
    ]
  ][
    #topic(title: "Untersuchen von Funktionen")[
      #cell-columns(ratios: (0.95fr, 1.1fr, 1.04fr))[
        #cell-rows(ratios: (1fr, auto), monotonie, optimieren)
      ][
        #cell-rows(ratios: (1fr, auto), extremstellen, beispiel)
      ][
        #cell-rows(ratios: (1fr,), wendestellen)
      ]
    ]
  ]
]
