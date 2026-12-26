// Beispiel: Advanced Organizer „Analysis – Grundkurs“ auf A3 quer,
// grundlegendes Anforderungsniveau nach dem Kerncurriculum Niedersachsen 2018.
//
// Gegenüber analysis.typ (Leistungskurs) fehlen allgemeine Kettenregel,
// Integralfunktion, uneigentliche Integrale, Rotationskörper, logistisches
// Wachstum, Differentialgleichungen, Scharen und abschnittsweise definierte
// Funktionen. Den Platz nutzen durchgerechnete Beispiele. Zellen, die in beiden
// Kursen gleich sind, kommen aus analysis.typ.
//
//   typst compile analysis-grundkurs.typ                          voll
//   typst compile --input variante=luecken analysis-grundkurs.typ  Lücken (blank)
//   typst compile --input variante=leer analysis-grundkurs.typ     leer (visible: false)
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *
#import "analysis.typ": (
  ableitung, achsen, besondere, efunktion, flaeche, flatter, graph, gruen, hilfslinie, klein, marke, monotonie, neben,
  produktsumme, punkt, spitze, symmetrie, tafel, tangente,
)

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

#set text(lang: "de")

// ---------------------------------------------------------------------------
// Ableitung
// ---------------------------------------------------------------------------

#let regeln = cell(title: [Ableitungsregeln])[
  #tafel(
    (auto, 1fr, 1.1fr, auto),
    [*Regel*], [*Funktion*], [*Ableitung*], [*Beispiel*],
    [Faktor], [$a dot g(x)$], blank[$a dot g'(x)$], [$(5x^3)' = 15x^2$],
    [Summe], [$g(x) + h(x)$], blank[$g'(x) + h'(x)$], [$(x^2 + x)' = 2x + 1$],
    [Produkt], [$g dot h$], blank[$g' dot h + g dot h'$], [$(x e^x)' = (1 + x) e^x$],
    [Kette], [$g(m x + b)$], blank[$m dot g'(m x + b)$], [$(e^(3x + 1))' = 3 e^(3x + 1)$],
  )
]

#let tabelle = cell(title: [Ableitungen und Stammfunktionen])[
  #tafel(
    (auto, 1.5fr, 1fr, 1fr, 1fr),
    ausrichtung: center + horizon,
    [$F(x)$], blank[$1/(n+1) x^(n+1)$], blank[$e^x$], blank[$-cos(x)$], blank[$sin(x)$],
    [$f(x)$], [$x^n$], [$e^x$], [$sin(x)$], [$cos(x)$],
    [$f'(x)$], blank[$n dot x^(n-1)$], blank[$e^x$], blank[$cos(x)$], blank[$-sin(x)$],
  )
  Bei $F$ nur für $n eq.not -1$. Weitere Ableitungen:

  #blank[#box[$(1/x)' = -1/x^2$], #h(2mm) #box[$(sqrt(x))' = 1/(2 sqrt(x))$], #h(2mm) #box[$(a^x)' = ln(a) dot a^x$]]
]

// ---------------------------------------------------------------------------
// Funktionsuntersuchung
// ---------------------------------------------------------------------------

#let f-bsp(x) = calc.pow(x, 3) - 6 * x * x + 9 * x
#let zusammenhang = cell(title: [So hängen $f$, $f'$ und $f''$ zusammen])[
  #neben[
    #example[$f(x) = x^3 - 6x^2 + 9x$]

    Wo $f$ einen #text(red)[*Extrempunkt*] hat, hat $f'$ eine #blank[*Nullstelle mit Vorzeichenwechsel*].

    Wo $f$ steigt, verläuft der Graph von $f'$ #blank[*oberhalb*] der $x$-Achse.

    Am #text(gruen)[*Wendepunkt*] ist die Steigung am größten oder am kleinsten: $f'$ hat dort einen #blank[*Extrempunkt*], $f''$ eine *Nullstelle*.
  ][
    #canvas(length: 1mm, {
      import draw: *
      let b = 10
      let teil(y, f, h, von, bis, name, farbe, unten, oben) = group({
        translate((0, y))
        line((-1, 0), (43, 0), mark: spitze, stroke: 0.5pt)
        line((0, unten), (0, oben), mark: spitze, stroke: 0.5pt)
        graph(f, von, bis, (b, h), farbe: farbe)
        marke((43, 0), "north-east", $x$)
        marke((bis * b, f(bis) * h), "west", name, farbe: farbe, abstand: 0.6)
      })
      for (x, farbe) in ((1, red), (2, gruen), (3, red)) {
        line((x * b, if x == 1 { 42 } else { 45 }), (x * b, -4), stroke: (paint: farbe, thickness: 0.6pt, dash: "dashed"))
        marke((x * b, -4), "north", str(x), abstand: 0.4)
      }
      teil(32, f-bsp, 2.7, -0.03, 4.02, $f$, blue, -1, 15)
      teil(17, x => 3 * x * x - 12 * x + 9, 1.15, 0.12, 3.88, $f'$, orange.darken(10%), -4.5, 11)
      teil(3, x => 6 * x - 12, 0.42, 0.2, 3.9, $f''$, purple, -5, 6)
      punkt((10, 32 + 4 * 2.7), farbe: red)
      punkt((30, 32), farbe: red)
      punkt((20, 32 + 2 * 2.7), farbe: gruen)
      for x in (10, 30) { punkt((x, 17), farbe: red) }
      punkt((20, 17 - 3 * 1.15), farbe: gruen)
      punkt((20, 3), farbe: gruen)
      marke((10, 32 + 4 * 2.7), "south", [H], farbe: red)
      marke((30, 32), "south-west", [T], farbe: red)
      marke((20, 32 + 2 * 2.7), "south-west", [W], farbe: gruen, abstand: 0.5)
    })
  ]
]

#let optimieren = cell(title: [Extremwertproblem: Schritt für Schritt])[
  #neben[
    #example[Mit $40 "m"$ Zaun soll an einer Mauer eine möglichst große Fläche entstehen.]
  ][
    #canvas(length: 1mm, {
      import draw: *
      rect((0, 9), (32, 11), fill: luma(170), stroke: none)
      rect((5, 0), (27, 9), fill: gruen.lighten(80%), stroke: none)
      line((5, 9), (5, 0), (27, 0), (27, 9), stroke: 1.2pt + gruen)
      marke((5, 4.5), "east", $x$)
      marke((27, 4.5), "west", $x$)
      marke((16, 0), "south", $y$)
      marke((16, 10), "center", [Mauer], abstand: 0)
    })
  ]
  + *Zielgröße:* #blank[$A = x dot y$]
  + *Nebenbedingung:* #blank[$2x + y = 40$, also $A(x) = x dot (40 - 2x)$]
  + *Definitionsbereich:* #blank[$0 <= x <= 20$]
  + *Extremstelle:* #blank[$A'(x) = 40 - 4x = 0$, $x = 10$, $A''(10) = -4 < 0$]
  + *Ränder:* #blank[$A(0) = A(20) = 0$, also ist $A(10) = 200$ maximal.]
  Antwort: $10 "m"$ mal $20 "m"$, die Fläche ist $200 thin "m"^2$ groß.
]

// ---------------------------------------------------------------------------
// Kurvenanpassung
// ---------------------------------------------------------------------------

#let bedingungen = cell(title: [Eigenschaften in Bedingungen übersetzen])[
  #tafel(
    (1.35fr, 1fr),
    [*Eigenschaft des Graphen*], [*Bedingung*],
    [verläuft durch $P(2|5)$], blank[$f(2) = 5$],
    [Steigung $3$ bei $x = 0$], blank[$f'(0) = 3$],
    [Extrempunkt bei $x = 1$], blank[$f'(1) = 0$],
    [Wendepunkt bei $x = 3$], blank[$f''(3) = 0$],
    [berührt die $x$-Achse bei $x = 4$], blank[$f(4) = 0$, $f'(4) = 0$],
    [symmetrisch zur $y$-Achse], blank[gerade Exponenten],
    [symmetrisch zum Ursprung], blank[ungerade Exponenten],
  )
]

#let steckbrief = cell(title: [Beispiel: Term dritten Grades gesucht])[
  #neben[
    Der Graph verläuft durch den Ursprung, hat den Hochpunkt $H(1|4)$ und bei $x = 3$ einen Tiefpunkt.

    *Ansatz* für vier Bedingungen:\ #blank[$f(x) = a x^3 + b x^2 + c x + d$]
  ][
    #canvas(length: 1mm, {
      let m = (6.5, 4.2)
      achsen(-2, 29, -3, 21)
      graph(f-bsp, -0.05, 4.05, m)
      hilfslinie((6.5, 0), (6.5, 16.8))
      punkt((0, 0), farbe: red)
      punkt((6.5, 16.8), farbe: red)
      punkt((19.5, 0), farbe: red)
      marke((6.5, 16.8), "south-west", $H(1|4)$, abstand: 0.4)
      marke((19.5, 0), "north", $3$)
    })
  ]
  #tafel(
    (auto, 1fr),
    kopf: false,
    abstand: 1mm,
    [$f(0) = 0$], blank[$d = 0$],
    [$f(1) = 4$], blank[$a + b + c + d = 4$],
    [$f'(1) = 0$], blank[$3a + 2b + c = 0$],
    [$f'(3) = 0$], blank[$27a + 6b + c = 0$],
  )
  *Gleichungssystem lösen:* #blank[$f(x) = x^3 - 6x^2 + 9x$]

  *Probe:* Die Bedingungen sind nur notwendig, also Hoch- und Tiefpunkt noch nachweisen.
]

#let parameter = cell(title: [Einen Parameter anpassen])[
  #example[Ein Bogen $h(x) = a dot x dot (8 - x)$ soll $4 "m"$ hoch sein. Der Scheitel liegt bei $x = 4$:]
  #blank(block: true)[$h(4) = 16a = 4$, also $a = 0","25$.]
]

// ---------------------------------------------------------------------------
// Integralrechnung
// ---------------------------------------------------------------------------

#let bestand = cell(title: [Von der Änderungsrate zum Bestand])[
  Ist $f$ die *Änderungsrate* eines Bestands $B$, gilt:
  #blank(block: true)[$ B(b) = B(a) + integral_a^b f(t) dif t $]
  #neben[
    #example[In einem Becken sind $20 thin "m"^3$ Wasser. Die Zuflussrate ist #box[$f(t) = 6 - 2t$] ($t$ in Stunden, $f(t)$ in $"m"^3$ pro Stunde).]

    Am größten ist der Bestand bei #blank[#box[$t = 3$]], denn dort wird aus dem Zufluss ein Abfluss: #box[$B(3) = 20 + 9 = 29$].
  ][
    #canvas(length: 1mm, {
      let m = (7, 2.6)
      let f(t) = 6 - 2 * t
      flaeche(f, 0, 3, m, farbe: gruen)
      flaeche(f, 3, 5, m, farbe: red)
      achsen(-3, 41, -12, 20, x: $t$, y: $f(t)$)
      graph(f, 0, 5.4, m)
      hilfslinie((35, 0), (35, -10.4))
      marke((0, 15.6), "east", $6$)
      marke((21, 0), "south-west", $3$)
      marke((35, 0), "south", $5$)
      marke((6.5, 4.5), "center", $+9$, abstand: 0)
      marke((30.8, -3.3), "center", $-4$, abstand: 0)
    })
  ]
  Bestand nach $5$ Stunden:
  #blank(block: true)[$ B(5) = 20 + integral_0^5 (6 - 2t) dif t = 20 + 9 - 4 = 25 $]
]

#let hauptsatz = cell(title: [Stammfunktion und Hauptsatz])[
  #flatter[$F$ heißt *Stammfunktion* von $f$, wenn #blank[#box[$F'(x) = f(x)$]] gilt. Zur Kontrolle leitet man $F$ ab. *Hauptsatz:*]
  #blank(block: true)[$ integral_a^b f(x) dif x = [F(x)]_a^b = F(b) - F(a) $]
  #example[$integral_1^3 2x dif x = [x^2]_1^3 = 9 - 1 = 8$]
  #tafel(
    (auto, 1fr),
    kopf: false,
    [Faktor, Summe], blank[$f = c dot g + h$ hat $F = c dot G + H$],
    [innen linear], blank[$f(x) = g(m x + b)$ hat $F(x) = 1/m G(m x + b)$],
  )
]

#let flaeche-achse = cell(title: [Fläche zwischen Graph und $x$-Achse])[
  #neben[
    Flächen unter der $x$-Achse zählen negativ. Man integriert von *Nullstelle zu Nullstelle* und addiert die #blank[*Beträge*].

    #example[$f(x) = x^3 - 4x$ mit den Nullstellen $-2$, $0$ und $2$]
  ][
    #canvas(length: 1mm, {
      let m = (7.5, 2.7)
      let f(x) = calc.pow(x, 3) - 4 * x
      flaeche(f, -2, 0, m, farbe: gruen)
      flaeche(f, 0, 2, m, farbe: red)
      achsen(-19, 20, -9.5, 11)
      graph(f, -2.28, 2.28, m)
      marke((-15, 0), "south-east", $-2$, abstand: 0.6)
      marke((15, 0), "north-west", $2$)
      marke((-8.5, 4), "center", $+4$, abstand: 0)
      marke((8.5, -4), "center", $-4$, abstand: 0)
    })
  ]
  #blank(block: true)[$ A = abs(integral_(-2)^0 f(x) dif x) + abs(integral_0^2 f(x) dif x) = 4 + 4 = 8, quad "aber" integral_(-2)^2 f(x) dif x = 0 $]
]

#let flaeche-graphen = cell(title: [Fläche zwischen zwei Graphen])[
  #neben[
    Man bestimmt die *Schnittstellen* aus $f(x) = g(x)$ und integriert die #blank[*Differenz*].

    #example[$f(x) = x + 2$, $g(x) = x^2$, Schnittstellen $-1$ und $2$]
    #blank(block: true)[$ A = abs(integral_(-1)^2 (x + 2 - x^2) dif x) = 4","5 $]
  ][
    #canvas(length: 1mm, {
      let m = (8, 4.4)
      flaeche(x => x + 2, -1, 2, m, g: x => x * x, farbe: orange)
      achsen(-15, 22, -2, 24)
      graph(x => x * x, -1.75, 2.2, m, farbe: red)
      graph(x => x + 2, -1.7, 2.6, m)
      for x in (-1, 2) {
        hilfslinie((x * 8, 0), (x * 8, x * x * 4.4))
        marke((x * 8, 0), "north", if x < 0 { $-1$ } else { $2$ })
      }
      marke((9.5, 14.5), "south", $f$, farbe: blue)
      marke((-13, 11), "north", $g$, farbe: red)
    })
  ]
]

// ---------------------------------------------------------------------------
// e-Funktion und Wachstum
// ---------------------------------------------------------------------------

#let gleichungen = cell(title: [Exponentialgleichungen lösen])[
  #tafel(
    (auto, 1fr),
    kopf: false,
    [*Logarithmieren*], [$2 e^(3x) = 10 quad => quad$ #blank[$e^(3x) = 5 quad => quad x = ln(5)/3 approx 0","54$]],
    [*Andere Basis*], [$5 dot 2^x = 40 quad => quad$ #blank[$2^x = 8 quad => quad x = log_2(8) = 3$]],
    [*Nullprodukt*], [$(x^2 - 4) dot e^x = 0 quad => quad$ #blank[$x = plus.minus 2$, denn $e^x > 0$]],
  )
]

#let untersuchen = cell(title: [Beispiel: $f(x) = x dot e^(-x)$ untersuchen])[
  #neben[
    #tafel(
      (auto, 1fr),
      kopf: false,
      [Nullstelle], blank[$x = 0$, denn $e^(-x) > 0$],
      [Ableitung], blank[$f'(x) = (1 - x) dot e^(-x)$],
      [Hochpunkt], blank[$H(1|1/e)$],
      [Wendepunkt], blank[$W(2|2/e^2)$ mit $f''(x) =$\ $(x - 2) dot e^(-x)$],
      [$x -> infinity$], [#blank[$f(x) -> 0$],\ *Asymptote* $y = 0$],
      [$x -> -infinity$], blank[$f(x) -> -infinity$],
    )
  ][
    #canvas(length: 1mm, {
      let m = (7, 46)
      let f(x) = x * calc.exp(-x)
      achsen(-4, 37, -11, 22)
      graph(f, -0.18, 4.9, m)
      punkt((7, 46 / calc.e), farbe: red)
      punkt((14, 92 * calc.exp(-2)), farbe: gruen)
      marke((7, 46 / calc.e), "south", [H], farbe: red)
      marke((14, 92 * calc.exp(-2)), "south-west", [W], farbe: gruen)
      marke((28, 6), "south", $f$, farbe: blue)
    })
  ]
]

#let exponentiell = cell(title: [Exponentielles Wachstum])[
  #neben[
    #blank(block: true)[$ f(t) = c dot e^(k t) $]
    $c = f(0)$ ist der Anfangswert.\ Für #text(blue)[#box[$k > 0$]] wächst der Bestand, für #text(red)[#box[$k < 0$]] nimmt er ab.

    Die Wachstumsgeschwindigkeit ist #blank[*proportional zum Bestand*]: #blank[#box[$f'(t) = k dot f(t)$]]

    Umrechnen: #blank[#box[$c dot a^t = c dot e^(k t)$ mit $k = ln(a)$]]
  ][
    #canvas(length: 1mm, {
      let m = (8, 4)
      achsen(-3, 38, -2, 27, x: $t$, y: none)
      graph(t => 1.6 * calc.exp(0.36 * t), 0, 3.95, m)
      graph(t => 5 * calc.exp(-0.45 * t), 0, 4.3, m, farbe: red)
      marke((19, 22), "center", $k > 0$, farbe: blue, abstand: 0)
      marke((25, 6.6), "south", $k < 0$, farbe: red, abstand: 0.4)
    })
  ]
]

#let begrenzt = cell(title: [Begrenztes Wachstum])[
  #neben[
    #blank(block: true)[$ f(t) = S - c dot e^(-k t) quad "mit" c = S - f(0) $]
    Für $t -> infinity$ geht $e^(-k t) -> 0$, also #blank[$f(t) -> S$]. Die *Schranke* $y = S$ ist *Asymptote*.

    #example[Ein $5 degree"C"$ kaltes Getränk erwärmt sich bei $20 degree"C"$ im Raum: $f(t) = 20 - 15 e^(-0","1t)$, $t$ in Minuten]
  ][
    #canvas(length: 1mm, {
      let m = (0.86, 1.05)
      achsen(-3, 38, -2, 26, x: $t$, y: none)
      hilfslinie((0, 21), (36, 21))
      graph(t => 20 - 15 * calc.exp(-0.1 * t), 0, 41, m, farbe: red)
      marke((0, 21), "east", $20$)
      marke((0, 5.25), "east", $5$)
      marke((30, 21), "south", $y = S$)
      marke((13, 15.5), "north-west", $f$, farbe: red)
    })
  ]
]

#let daten = cell(title: [Modell an Daten anpassen])[
  #example[Eine Kultur wächst exponentiell: $f(0) = 20$ und $f(3) = 50$.]
  + #blank[$c = f(0) = 20$]
  + #blank[#box[$20 dot e^(3k) = 50$], also #box[$k = ln(2","5)/3 approx 0","305$]]
  + Mit einem weiteren Messwert prüfen, ob das Modell passt.
  #def[Verdopplungszeit][#blank[$t_V = ln(2)/k approx 2","27$]]\
  #def[Halbwertszeit][bei Abnahme #blank[$t_H = ln(2)/abs(k)$]]
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: "Analysis – Grundkurs",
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

#below(ratios: (1.05fr, 1fr))[
  #beside(ratios: (1fr, 2.05fr, 1fr))[
    #topic(title: "Ableitung")[
      #cell-rows(ratios: (1fr, auto, auto, auto), ableitung, regeln, tabelle, tangente)
    ]
  ][
    #topic(title: "Funktionsuntersuchung")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1fr, auto), besondere, monotonie)
      ][
        #cell-rows(ratios: (1fr, auto, auto), zusammenhang, symmetrie, optimieren)
      ]
    ]
  ][
    #topic(title: "Kurvenanpassung")[
      #cell-rows(ratios: (auto, 1fr, auto), bedingungen, steckbrief, parameter)
    ]
  ]
][
  #beside(ratios: (1fr, 1fr))[
    #topic(title: "Integralrechnung")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (auto, 1fr), produktsumme, bestand)
      ][
        #cell-rows(ratios: (1fr, auto, auto), hauptsatz, flaeche-achse, flaeche-graphen)
      ]
    ]
  ][
    #topic(title: [#text(style: "italic")[e]-Funktion und Wachstum])[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1fr, auto, auto), efunktion, gleichungen, untersuchen)
      ][
        #cell-rows(ratios: (1fr, auto, auto), exponentiell, begrenzt, daten)
      ]
    ]
  ]
]
