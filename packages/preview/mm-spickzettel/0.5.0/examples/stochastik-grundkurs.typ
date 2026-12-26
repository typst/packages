// Beispiel: Advanced Organizer „Stochastik – Grundkurs“ auf A3 quer,
// grundlegendes Anforderungsniveau nach dem Kerncurriculum Niedersachsen 2018.
//
// Gegenüber stochastik.typ (Leistungskurs) fehlen Normalverteilung, Sigmaregeln
// und Konfidenzintervalle. Den Platz nutzen Beispiele und Bilder. Zellen, die in
// beiden Kursen gleich sind, kommen aus stochastik.typ.
//
//   typst compile stochastik-grundkurs.typ                          voll
//   typst compile --input variante=luecken stochastik-grundkurs.typ  Lücken (blank)
//   typst compile --input variante=leer stochastik-grundkurs.typ     leer (visible: false)
//   typst compile --input rechner=geogebra stochastik-grundkurs.typ  Befehle für GeoGebra statt TI-Nspire
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *
#import "@preview/probabilitree:0.1.3": proba-tree
#import "stochastik.typ": (
  baumdiagramm, bedingt, binom-pdf, erwartungswert, flatter, formel, hervorheben, kenngroessen-binomial, klein,
  kumuliert, mathe, pizza, saeulen, varianz, verteilung, vierfeldertafel,
)

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

#set text(lang: "de")

#let gruen = green.darken(25%)
#let achse = (end: "stealth", fill: black, scale: 0.4)

// ---------------------------------------------------------------------------
// Zufallsgrößen
// ---------------------------------------------------------------------------

// Würfeln mit einem einfachen Zufallsgenerator, immer mit derselben Folge
#let wuerfe(anzahl, start) = {
  let z = start
  let sechsen = 0
  let punkte = ()
  for i in range(1, anzahl + 1) {
    z = calc.rem(z * 16807, 2147483647)
    if calc.rem(calc.quo(z, 1000), 6) == 0 { sechsen += 1 }
    punkte.push(sechsen / i)
  }
  punkte
}

#let haeufigkeit = cell(title: [Relative Häufigkeit und Wahrscheinlichkeit])[
  #blank(block: true)[Bei vielen Versuchen *stabilisiert* sich die relative Häufigkeit in der Nähe der Wahrscheinlichkeit. So kann man Wahrscheinlichkeiten auch durch eine *Simulation* schätzen.]
  #align(center, canvas(length: 1mm, {
    import draw: *
    let (b, h) = (80, 17)
    let y(v) = calc.min(v, 0.42) / 0.42 * h
    for (start, farbe) in ((12345, blue), (2024, red), (777, gruen)) {
      let p = wuerfe(600, start)
      line(..range(4, 600, step: 4).map(i => (i / 600 * b, y(p.at(i)))), stroke: 0.8pt + farbe)
    }
    line((0, y(1 / 6)), (b, y(1 / 6)), stroke: (thickness: 0.9pt, dash: "dashed"))
    line((0, 0), (b + 4, 0), mark: achse, stroke: 0.5pt)
    line((0, 0), (0, h + 3), mark: achse, stroke: 0.5pt)
    for i in (200, 400, 600) { content((i / 600 * b, -0.8), anchor: "north", klein(str(i))) }
    content((-1, y(1 / 6)), anchor: "east", klein($1/6$))
    content((b + 4, -0.8), anchor: "north", klein($n$))
    content((b, h + 2), anchor: "north-east", klein[relative Häufigkeit der Sechs in drei Wurfserien])
  }))
]

#let spiel = cell(title: [Beispiel: Ist das Spiel fair?])[
  Einsatz $1$ €. Bei einer $6$ erhält man $3$ €, bei einer $5$ erhält man $2$ €, sonst nichts. $G$ ist der Gewinn, also Auszahlung minus Einsatz.
  #align(center, table(
    columns: 4,
    stroke: 0.5pt,
    inset: (x: 2.5mm, y: 1.3mm),
    align: center + horizon,
    [$g$], [$2$ €], [$1$ €], [$-1$ €],
    [$P(G = g)$], [$1/6$], [$1/6$], [$4/6$],
  ))
  #blank(block: true)[$E(G) = 2 dot 1/6 + 1 dot 1/6 - 1 dot 4/6 = -1/6$]

  Man verliert auf lange Sicht etwa $17$ Cent je Spiel, das Spiel ist *nicht fair*.
]

#let streuung = cell(title: [Was sagt die Standardabweichung?])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 4mm,
    align: horizon,
    flatter[
      Beide Verteilungen haben denselben Erwartungswert. #blank[Je *größer* $sigma$ ist, desto *weiter* liegen die Werte im Mittel von $mu$ entfernt.]
    ],
    canvas(length: 1mm, {
      import draw: *
      for (i, (w, farbe, t)) in (((0, 1, 4, 10, 4, 1, 0), blue, [kleines $sigma$]), ((2, 3, 3.3, 3.4, 3.3, 3, 2), red, [großes $sigma$])).enumerate() {
        group({
          translate((i * 27, 0))
          for (k, v) in w.enumerate() {
            rect((k * 3.2, 0), (k * 3.2 + 2.7, v * 1.1), fill: farbe.lighten(35%), stroke: 0.4pt + farbe.darken(20%))
          }
          line((-1, 0), (23, 0), stroke: 0.5pt)
          line((10.95, 0), (10.95, 13), stroke: (thickness: 0.8pt, dash: "dashed"))
          content((11.6, 13.5), anchor: "north-west", klein($mu$))
          content((10.95, -0.8), anchor: "north", klein(t))
        })
      }
    }),
  )
]

// ---------------------------------------------------------------------------
// Bedingte Wahrscheinlichkeit und Unabhängigkeit
// ---------------------------------------------------------------------------

#let unabhaengig = cell(title: [Stochastische Unabhängigkeit])[
  #blank(block: true)[Zwei Teilvorgänge heißen *stochastisch unabhängig*, wenn der Ausgang des ersten die Wahrscheinlichkeiten des zweiten *nicht verändert*. Dann gilt #box[$P(A inter B) = P(A) dot P(B)$].]
  Eine Urne enthält $3$ rote und $2$ blaue Kugeln, man zieht zweimal:
  #let kugel(farbe) = circle(radius: 1.7mm, fill: farbe.lighten(25%), stroke: 0.5pt)
  #let urne(rot, blau, rest-rot, rest-blau) = box(proba-tree(
    h: 1.75,
    v: 0.62,
    proba-distance: 0.36,
    proba-style: (size: 9pt),
    data: (
      [Ω],
      (kugel(red), rot, (kugel(red), rest-rot.at(0)), (kugel(blue), rest-rot.at(1))),
      (kugel(blue), blau, (kugel(red), rest-blau.at(0)), (kugel(blue), rest-blau.at(1))),
    ),
  ))
  // Ohne Raster um die Bäume: Typst begrenzt, wie tief Inhalte geschachtelt sein dürfen
  // Als abgesetzte Formel, damit das Paket keine Stütze für die Zeilenhöhe ergänzt
  #let b(oben, unten) = math.equation(block: true, math.inline(math.frac[#oben][#unten]))

  #h(1fr) *mit Zurücklegen: unabhängig* #h(2fr) *ohne Zurücklegen: abhängig* #h(1fr)

  #h(1fr) #urne(b(3, 5), b(2, 5), (b(3, 5), b(2, 5)), (b(3, 5), b(2, 5))) #h(2fr) #urne(b(3, 5), b(2, 5), (b(2, 4), b(2, 4)), (b(3, 4), b(1, 4))) #h(1fr)

  *Test an der Vierfeldertafel:* $30","5% dot 30% approx 9% eq.not 27%$, also sind #pizza und #mathe abhängig.
]

// ---------------------------------------------------------------------------
// Binomialverteilung
// ---------------------------------------------------------------------------

#let bernoulli = cell(title: [Passt das Modell? Die Bernoulli-Kette])[
  #blank(block: true)[Ein Versuch mit genau zwei Ergebnissen (Treffer, Niete) heißt *Bernoulli-Experiment*. Wird er $n$-mal durchgeführt, entsteht eine *Bernoulli-Kette* der Länge $n$, wenn]
  - #blank[die Trefferwahrscheinlichkeit $p$ immer *gleich* bleibt und]
  - #blank[die Durchführungen *unabhängig* voneinander sind.]
  Beim Ziehen ohne Zurücklegen aus einer großen Grundgesamtheit passt das Modell näherungsweise.
]

#let pfade = cell(title: [Pfade zählen: 2 Treffer bei 3 Versuchen])[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 4mm,
    align: horizon,
    {
      // T: Treffer, N: Niete; die drei Pfade mit genau zwei Treffern sind rot
      let (p, q) = (text(style: "italic")[p], [1 − #text(style: "italic")[p]])
      let ende = ((text(8pt)[T], []), (text(8pt)[N], []))
      let stufe2 = (([T], [], ..ende), ([N], [], ..ende))
      proba-tree(
        h: 1.3,
        v: 0.4,
        node-padding: 0.22,
        proba-distance: 0.3,
        proba-style: (size: 8pt),
        data: ([Ω], ([T], p, ..stufe2), ([N], q, ..stufe2)),
        extra: (pos, draw) => {
          hervorheben(pos, draw, red, ("N11", "N21"), ("N11", "N22"), ("N21", "N31"), ("N21", "N32"), ("N22", "N33"), ("N31", "N42"), ("N32", "N43"), ("N33", "N45"))
          for (i, w) in ((2, $p dot p dot (1-p)$), (3, $p dot (1-p) dot p$), (5, $(1-p) dot p dot p$)) {
            let (x, y) = pos.at("N4" + str(i))
            draw.content((x + 0.25, y), anchor: "west", text(8pt, red.darken(10%), w))
          }
        },
      )
    },
    flatter[
      Jeder der #blank[$binom(3, 2) = 3$] Pfade hat dieselbe Wahrscheinlichkeit #blank[#box[$p^2 dot (1-p)$]]. Zusammen:
      #blank(block: true)[$ P(X = 2) = 3 dot p^2 dot (1-p) $]
    ],
  )
]

#let ablesen = cell(title: [Höchstens, mindestens, zwischen])[
  #align(center, canvas(length: 1mm, {
    import draw: *
    for (i, (test, farbe, t)) in ((k => k <= 4, blue, $P(X <= 4)$), (k => k >= 7, red, $P(X >= 7) = 1 - P(X <= 6)$), (k => k >= 4 and k <= 7, gruen, $P(4 <= X <= 7)$)).enumerate() {
      group({
        translate((i * 38, 0))
        saeulen(10, 0.5, 0, 10, breite: 3, hoehe: 13, farbe: k => if test(k) { farbe } else { luma(190) })
        line((-0.5, 0), (33.5, 0), stroke: 0.5pt)
        for k in (0, 5, 10) { content((k * 3 + 1.5, -0.6), anchor: "north", klein(str(k))) }
        content((16.5, -4), anchor: "north", klein(t))
      })
    }
  }))
  #def[Mindestens ein Treffer][Der Weg über das Gegenereignis ist kürzer:\ #blank[#box[$P(X >= 1) = 1 - (1-p)^n$]]]
]

// ---------------------------------------------------------------------------
// Prognoseintervalle
// ---------------------------------------------------------------------------

#let prognose = cell(title: [Prognoseintervall: Was ist zu erwarten?])[
  #blank(block: true)[Ist $p$ bekannt, kann man vorhersagen, in welchem Bereich um $mu$ die Trefferzahl einer Stichprobe mit großer Sicherheit liegt. Dieser Bereich heißt *Prognoseintervall*.]
  #example[$n = 50$, $p = 0","3$, also $mu = 15$. Gesucht ist das Intervall zu $95%$.]
  #align(center, canvas(length: 1mm, {
    import draw: *
    let b = 3.9
    saeulen(50, 0.3, 3, 27, breite: b, hoehe: 31, farbe: k => if k >= 9 and k <= 21 { blue } else { red })
    let x(k) = (k - 3 + 0.5) * b
    line((0, 0), (25 * b, 0), stroke: 0.5pt)
    for k in (5, 9, 15, 21, 25) { content((x(k), -0.8), anchor: "north", klein(str(k))) }
    line((x(8.5), -5.2), (x(21.5), -5.2), stroke: 1pt + blue, mark: (symbol: "|", scale: 0.25))
    content((x(15), -5.2), box(fill: white, inset: (x: 0.8mm), klein(text(blue)[*Prognoseintervall* $[9; 21]$])))
    line((x(15), 0), (x(15), 34), stroke: (thickness: 0.8pt, dash: "dashed"))
    content((x(15) + 0.8, 34.5), anchor: "north-west", klein($mu = 15$))
    content((x(22.6), 9), anchor: "south-west", klein(text(red.darken(10%), align(left)[ungewöhnliche\ Ergebnisse])))
  }))
]

#let tabelle = cell(title: [Intervall mit einer Tabelle finden])[
  Man vergrößert das Intervall um $mu$ schrittweise, bis die Sicherheit zum ersten Mal erreicht ist:
  #align(center, table(
    columns: 5,
    stroke: 0.5pt,
    inset: (x: 2.2mm, y: 1.5mm),
    align: center + horizon,
    fill: (x, _) => if x == 4 { blue.lighten(80%) },
    [Intervall], [$[12; 18]$], [$[11; 19]$], [$[10; 20]$], [$[9; 21]$],
    [$P$], [$72%$], [$84%$], [$91%$], blank[$96%$],
  ))
]

#let vertraeglich = cell(title: [Passt die Vermutung zur Stichprobe?])[
  #blank(block: true)[Ein vermuteter Wert $p$ ist mit einer Stichprobe #hl(blue)[verträglich], wenn ihr Ergebnis *im* Prognoseintervall zu $p$ liegt.]
  Vermutung $p = 0","3$, Stichprobe mit $n = 50$:
  - #def[19 Treffer][#blank[$19$ liegt in $[9; 21]$: *verträglich*. Das ist kein Beweis, andere Werte für $p$ passen auch.]]
  - #def[24 Treffer][#blank[$24$ liegt außerhalb: *nicht verträglich*. Man zweifelt an $p = 0","3$, ganz sicher ist das aber nicht.]]
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: "Stochastik – Grundkurs",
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

#below(ratios: (1.14fr, 1fr))[
  #beside(ratios: (1.08fr, 1fr))[
    #topic(title: "Zufallsgrößen")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1.2fr, 1fr, 0.62fr), verteilung, haeufigkeit, streuung)
      ][
        #cell-rows(ratios: (1fr, 1.05fr, 1fr), erwartungswert, spiel, varianz)
      ]
    ]
  ][
    #topic(title: "Baumdiagramme und Vierfeldertafeln")[
      #cell-rows(ratios: (1fr, 1.15fr),
        cell-columns(ratios: (1fr, 1.3fr), vierfeldertafel, baumdiagramm),
        cell-columns(ratios: (1fr, 1.45fr), bedingt, unabhaengig),
      )
    ]
  ]
][
  #beside(ratios: (1.6fr, 1fr))[
    #topic(title: "Binomialverteilung")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (0.8fr, 0.75fr, 1.22fr), bernoulli, formel, pfade)
      ][
        #cell-rows(ratios: (1fr, 0.95fr, 1.13fr), kumuliert, ablesen, kenngroessen-binomial)
      ]
    ]
  ][
    #topic(title: "Prognoseintervalle")[
      #cell-rows(ratios: (1.5fr, auto, auto), prognose, tabelle, vertraeglich)
    ]
  ]
]
