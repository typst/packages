// Beispiel: Advanced Organizer „Analysis – SEK II“ auf A3 quer, erhöhtes
// Anforderungsniveau (Leistungskurs) nach dem Kerncurriculum Niedersachsen 2018.
// Die Fassung für den Grundkurs steht in analysis-grundkurs.typ.
// Alle Bilder sind mit CeTZ gezeichnet und zeigen echte Funktionsgraphen.
//
//   typst compile analysis.typ                          voll
//   typst compile --input variante=luecken analysis.typ  Lücken (blank)
//   typst compile --input variante=leer analysis.typ     leer (visible: false)
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

// Lücke ohne eigene Linie: in einer Tabelle mit Zeilenlinien stünden sonst zwei
// Striche übereinander. Im Lückenblatt trennen dafür feine Linien die Spalten.
#let frei = blank.with(stroke: none)
#let spaltenlinie(x) = if variante == "luecken" and x > 0 { (left: 0.4pt + luma(150)) } else { (:) }

#set text(lang: "de")

// ---------------------------------------------------------------------------
// Hilfen
// ---------------------------------------------------------------------------

#let klein(body) = text(7.5pt, body)
#let gruen = green.darken(25%)
#let spitze = (end: "stealth", fill: black, scale: 0.35)

// Schmale Textspalten neben einem Bild: linksbündig und ohne Silbentrennung
#let flatter(body) = {
  set par(justify: false)
  set text(hyphenate: false)
  body
}

// Text links, Bild rechts
#let neben(text, bild, breiten: (1fr, auto)) = grid(
  columns: breiten,
  column-gutter: 3mm,
  align: (left + horizon, center + horizon),
  flatter(text), bild,
)

// Punkte eines Graphen; `m` gibt die Länge einer Einheit in x- und y-Richtung an
#let punkte(f, von, bis, m, n: 80) = range(n + 1).map(i => {
  let x = von + (bis - von) * i / n
  (x * m.at(0), f(x) * m.at(1))
})
#let graph(f, von, bis, m, farbe: blue, dicke: 1.1pt, n: 80, strich: none) = draw.line(
  ..punkte(f, von, bis, m, n: n),
  stroke: (paint: farbe, thickness: dicke, dash: strich),
)
#let flaeche(f, von, bis, m, g: x => 0, farbe: blue) = draw.line(
  ..punkte(f, von, bis, m, n: 40),
  ..punkte(g, von, bis, m, n: 40).rev(),
  close: true, fill: farbe.lighten(75%), stroke: none,
)
#let achsen(links, rechts, unten, oben, x: $x$, y: $y$) = {
  draw.line((links, 0), (rechts, 0), mark: spitze, stroke: 0.5pt)
  draw.line((0, unten), (0, oben), mark: spitze, stroke: 0.5pt)
  draw.content((rechts, -0.8), anchor: "north-east", klein(x))
  draw.content((-0.8, oben), anchor: "north-east", klein(y))
}
#let punkt(ort, farbe: black) = draw.circle(ort, radius: 0.65, fill: farbe, stroke: none)
#let marke(ort, lage, body, farbe: black, abstand: 0.8) = draw.content(ort, anchor: lage, padding: abstand, klein(text(farbe, body)))
#let hilfslinie(..orte) = draw.line(..orte, stroke: (thickness: 0.5pt, dash: "dashed"))

// Nullstelle durch Halbieren des Intervalls
#let nullstelle(f, a, b) = {
  for _ in range(40) {
    let m = (a + b) / 2
    if f(a) * f(m) <= 0 { b = m } else { a = m }
  }
  (a + b) / 2
}

// Tabelle mit feinen waagerechten Linien und optionaler Kopfzeile
#let tafel(spalten, ..zellen, kopf: true, abstand: 1.3mm, ausrichtung: left + horizon) = table(
  columns: spalten,
  stroke: (x, y) => spaltenlinie(x) + if y > 0 { (top: if kopf and y == 1 { 0.7pt } else { 0.4pt + luma(150) }) },
  inset: (x: 1mm, y: abstand),
  align: ausrichtung,
  ..zellen.pos().map(z => flatter(z)),
)

// ---------------------------------------------------------------------------
// Funktionsuntersuchung
// ---------------------------------------------------------------------------

#let ableitung = cell(title: [Ableitung als lokale Änderungsrate])[
  #neben[
    Steigung der #text(red)[*Sekante*]: *mittlere* Änderungsrate
    #blank(block: true)[$ (f(x_0 + h) - f(x_0)) / h $]
    Für $h -> 0$ wird daraus die Steigung der #text(gruen)[*Tangente*], die *lokale* Änderungsrate:
    #blank(block: true)[$ f'(x_0) = lim_(h -> 0) (f(x_0 + h) - f(x_0)) / h $]
  ][
    #canvas(length: 1mm, {
      let m = (9, 5.2)
      let f(x) = 0.32 * x * x + 0.8
      achsen(-3, 40.5, -2, 31)
      graph(f, -0.2, 3.85, m)
      let (a, b) = (1.4, 3.3)
      let st = (f(b) - f(a)) / (b - a)
      graph(x => f(a) + st * (x - a), 0.75, 3.9, m, farbe: red, dicke: 0.8pt)
      graph(x => f(a) + 0.64 * a * (x - a), 0.1, 4.1, m, farbe: gruen, dicke: 0.8pt)
      let (p, q) = ((a * 9, f(a) * 5.2), (b * 9, f(b) * 5.2))
      hilfslinie(p, (p.at(0), 0))
      hilfslinie(q, (q.at(0), 0))
      hilfslinie(p, (q.at(0), p.at(1)))
      punkt(p)
      punkt(q)
      marke((a * 9, 0), "north", $x_0$)
      marke((b * 9, 0), "north", $x_0 + h$)
      marke(((a + b) * 4.5, p.at(1)), "north", $h$, abstand: 0.6)
      marke((33.6, 28), "south", $f$, farbe: blue, abstand: 0.4)
    })
  ]
]

#let regeln = cell(title: [Ableitungsregeln])[
  #tafel(
    (auto, 1fr, 1.1fr, auto),
    [*Regel*], [*Funktion*], [*Ableitung*], [*Beispiel*],
    [Faktor], [$a dot g(x)$], frei[$a dot g'(x)$], [$(5x^3)' = 15x^2$],
    [Summe], [$g(x) + h(x)$], frei[$g'(x) + h'(x)$], [$(x^2 + x)' = 2x + 1$],
    [Produkt], [$g dot h$], frei[$g' dot h + g dot h'$], [$(x e^x)' = (1 + x) e^x$],
    [Kette], [$g(h(x))$], frei[$g'(h(x)) dot h'(x)$], [$(e^(x^2))' = 2x e^(x^2)$],
  )
]

#let tabelle = cell(title: [Ableitungen und Stammfunktionen])[
  #tafel(
    (auto, 1.3fr, 1fr, 0.6fr, 1.35fr, 1.1fr, 1.1fr),
    ausrichtung: center + horizon,
    [$F(x)$], frei[$1/(n+1) x^(n+1)$], frei[$ln(abs(x))$], frei[$e^x$], frei[$a^x / ln(a)$], frei[$-cos(x)$], frei[$sin(x)$],
    [$f(x)$], [$x^n$], [$1/x$], [$e^x$], [$a^x$], [$sin(x)$], [$cos(x)$],
    [$f'(x)$], frei[$n dot x^(n-1)$], frei[$-1/x^2$], frei[$e^x$], frei[$ln(a) dot a^x$], frei[$cos(x)$], frei[$-sin(x)$],
  )
  Potenzregel auch für Wurzeln: #box[$sqrt(x) = x^(1/2)$]. Bei $F$ nur #box[$n eq.not -1$].

  #def[Innen linear][Zu $f(x) = g(m x + b)$ gehört #blank[#box[$F(x) = 1/m G(m x + b)$]].]
]

// f'(x) = x (x + 2) (x − 3)²: Hochpunkt −2, Tiefpunkt 0, Sattelpunkt 3
#let f-punkte(x) = calc.pow(x, 5) / 5 - calc.pow(x, 4) - calc.pow(x, 3) + 9 * x * x - 8
#let kurve-punkte(m: (8, 0.56), beschriften: true) = canvas(length: 1mm, {
  achsen(-24, 38, -9, 20)
  graph(f-punkte, -2.78, 4.2, m)
  let ort(x) = (x * m.at(0), f-punkte(x) * m.at(1))
  for (a, b) in ((-2.9, -2.1), (-1.9, -0.1), (0.1, 2)) {
    let n = nullstelle(f-punkte, a, b)
    punkt(ort(n), farbe: orange)
    marke(ort(n), if a > -2 and a < 0 { "north-east" } else { "north-west" }, [N], farbe: orange.darken(15%), abstand: 0.6)
  }
  let w = calc.sqrt(1.5)
  for x in (-w, w) { punkt(ort(x), farbe: gruen) }
  marke(ort(-w), "south-west", [W], farbe: gruen)
  marke(ort(w), "south-east", [W], farbe: gruen)
  for (x, t, l) in ((-2, [H], "south"), (0, [T], "north-west")) {
    punkt(ort(x), farbe: red)
    marke(ort(x), l, t, farbe: red)
  }
  punkt(ort(3), farbe: purple)
  marke(ort(3), "south", [S], farbe: purple)
  marke(ort(4.2), "west", $f$, farbe: blue)
})

#let besondere = cell(title: [Besondere Punkte])[
  #align(center, kurve-punkte())
  #tafel(
    (auto, auto, 1fr),
    [*Stelle*], [*notwendig*], [*hinreichend*],
    [#text(orange.darken(15%))[*Nullstelle*]], frei[$f(x) = 0$], [–],
    [#text(red)[*Extremstelle*]], frei[$f'(x) = 0$], frei[und $f''(x) < 0$: Hochpunkt\ und $f''(x) > 0$: Tiefpunkt],
    [#text(gruen)[*Wendestelle*]], frei[$f''(x) = 0$], frei[und $f'''(x) eq.not 0$],
    [#text(purple)[*Sattelstelle*]], frei[$f'(x) = f''(x) = 0$], frei[und $f'''(x) eq.not 0$],
  )
  Ist auch $f''(x) = 0$, hilft der *Vorzeichenwechsel* von $f'$:\ $+$ nach $-$: Hochpunkt, $-$ nach $+$: Tiefpunkt.
]

#let monotonie = cell(title: [Monotonie und Krümmung])[
  Gilt in einem Intervall überall
  #tafel(
    (auto, 1fr),
    kopf: false,
    [$f'(x) > 0$], [$f$ ist dort #frei[*streng monoton steigend*]],
    [$f'(x) < 0$], [$f$ ist dort #frei[*streng monoton fallend*]],
    [$f''(x) > 0$], [der Graph ist #frei[*linksgekrümmt*]],
    [$f''(x) < 0$], [der Graph ist #frei[*rechtsgekrümmt*]],
  )
  Aber: #box[$x^3$] steigt streng monoton trotz #box[$f'(0) = 0$].
]

#let symmetrie = cell(title: [Symmetrie und Globalverhalten])[
  - #def[achsensymmetrisch zur $y$-Achse][#blank[$f(-x) = f(x)$]]
  - #def[punktsymmetrisch zum Ursprung][#blank[$f(-x) = -f(x)$]]
  Für $x -> plus.minus infinity$ entscheidet bei ganzrationalen Funktionen der Summand mit dem #blank[*höchsten Exponenten*].
]

#let tangente = cell(title: [Tangente und Normale])[
  #def[Tangente][#blank[$y = f'(x_0) dot (x - x_0) + f(x_0)$]]\
  #def[Normale][senkrecht dazu, Steigung #blank[$-1 slash f'(x_0)$] (für $f'(x_0) eq.not 0$)]
]

#let optimieren = cell(title: [Extremwertprobleme])[
  + *Zielgröße* als Term aufschreiben.
  + Mit der *Nebenbedingung* auf eine Variable bringen.
  + *Definitionsbereich* angeben und lokale Extrema bestimmen.
  + Mit den Werten an den #blank[*Rändern*] vergleichen.
]

// ---------------------------------------------------------------------------
// Integralrechnung
// ---------------------------------------------------------------------------

#let f-huegel(x) = 0.9 + 1.5 * x - 0.28 * x * x
#let produktsumme = cell(title: [Integral als Grenzwert von Produktsummen])[
  #neben[
    Man nähert die Größe durch $n$ Produkte #box[$f(x_i) dot Delta x$] an. Für $n -> infinity$ entsteht das *bestimmte Integral*:
    #blank(block: true)[$ integral_a^b f(x) dif x = lim_(n -> infinity) sum_(i=1)^n f(x_i) dot Delta x $]
    Flächen *unter* der $x$-Achse zählen negativ. Das Integral ist der *orientierte* Flächeninhalt.
  ][
    #canvas(length: 1mm, {
      let m = (9, 7.6)
      let (a, b, n) = (0.6, 4.2, 6)
      let d = (b - a) / n
      for i in range(n) {
        let x = a + i * d
        draw.rect((x * 9, 0), ((x + d) * 9, f-huegel(x + d / 2) * 7.6), fill: blue.lighten(75%), stroke: 0.5pt + blue)
      }
      achsen(-3, 46, -2, 28)
      graph(f-huegel, 0.1, 4.8, m)
      marke((a * 9, 0), "north", $a$)
      marke((b * 9, 0), "north", $b$)
      let x = (a + 2.5 * d) * 9
      marke((x, 0), "north", $x_i$)
      marke((x, 9), "center", rotate(-90deg, reflow: true, $f(x_i)$), abstand: 0)
      let y = f-huegel(a + 3.5 * d) * 7.6 + 2
      draw.line(((a + 3 * d) * 9, y), ((a + 4 * d) * 9, y), mark: (start: "stealth", end: "stealth", fill: black, scale: 0.25), stroke: 0.5pt)
      marke(((a + 3.5 * d) * 9, y), "south", $Delta x$, abstand: 0.5)
    })
  ]
]

#let bestand = cell(title: [Von der Änderungsrate zum Bestand])[
  #neben[
    Ist $f$ die *Änderungsrate* eines Bestands $B$, liefert das Integral die gesamte Änderung:
    #blank(block: true)[$ B(b) = B(a) + integral_a^b f(t) dif t $]
    #example[Zufluss in $"m"^3/"h"$ über der Zeit in $"h"$: Das Integral gibt die Änderung der Wassermenge in $"m"^3$ an.]
  ][
    #canvas(length: 1mm, {
      let m = (9, 7)
      let f(t) = 1.7 * calc.cos(t * 0.95 - 0.55)
      let n = (calc.pi / 2 + 0.55) / 0.95
      flaeche(f, 0, n, m, farbe: gruen)
      flaeche(f, n, 4.1, m, farbe: red)
      achsen(-3, 42, -14, 15, x: $t$, y: $f(t)$)
      graph(f, 0, 4.1, m)
      marke((8, 4), "center", [Zunahme], abstand: 0)
      marke((30.7, -5), "center", [Abnahme], abstand: 0)
    })
  ]
]

#let hauptsatz = cell(title: [Stammfunktion und Hauptsatz])[
  #set par(justify: false)
  #set text(hyphenate: false)
  $F$ heißt *Stammfunktion* von $f$, wenn #blank[#box[$F'(x) = f(x)$]] gilt. Zwei davon unterscheiden sich nur um eine *Konstante*. Es gilt:
  #blank(block: true)[$ integral_a^b f(x) dif x = [F(x)]_a^b = F(b) - F(a) $]
  #example[$integral_1^3 2x dif x = [x^2]_1^3 = 9 - 1 = 8$]
]

#let integralfunktion = cell(title: [Integralfunktion])[
  #set par(justify: false)
  #set text(hyphenate: false)
  Die obere Grenze ist *variabel*, die untere fest:
  #blank(block: true)[$ I_a (x) = integral_a^x f(t) dif t $]
  Es gilt $I'_a (x) = f(x)$ und #blank[$I_a (a) = 0$].

  Jede Integralfunktion ist eine Stammfunktion, aber nicht umgekehrt: #box[$F(x) = x^2 + 1$] hat keine Nullstelle, ist also keine.
]

#let integralregeln = cell(title: [Integrale berechnen])[
  #tafel(
    (auto, 1fr),
    kopf: false,
    abstand: 1.35mm,
    [Faktor, Summe], frei[$integral_a^b (c dot f(x) + g(x)) dif x = c integral_a^b f(x) dif x + integral_a^b g(x) dif x$],
    [Intervalle], frei[$integral_a^b f(x) dif x + integral_b^c f(x) dif x = integral_a^c f(x) dif x$],
    [Grenzen tauschen], frei[$integral_b^a f(x) dif x = -integral_a^b f(x) dif x$],
  )
]

#let f-zwei(x) = 0.42 * (x - 0.5) * (x - 2.2) * (x - 4)
#let bild-achse = canvas(length: 1mm, {
  let m = (8.5, 8)
  flaeche(f-zwei, 0.5, 2.2, m)
  flaeche(f-zwei, 2.2, 4, m)
  achsen(-2, 39, -8, 10)
  graph(f-zwei, 0.22, 4.25, m)
  marke((0.5 * 8.5, 0), "north-west", $x_1$)
  marke((2.2 * 8.5, 0), "south-west", $x_2$, abstand: 0.6)
  marke((4 * 8.5, 0), "south-east", $x_3$, abstand: 0.6)
})
#let bild-graphen = canvas(length: 1mm, {
  let m = (8.5, 8)
  let g(x) = 0.2 * x + 0.35
  let f(x) = g(x) + f-zwei(x)
  flaeche(f, 0.5, 2.2, m, g: g, farbe: orange)
  flaeche(f, 2.2, 4, m, g: g, farbe: orange)
  achsen(-2, 39, -3, 15)
  graph(f, 0.1, 4.25, m)
  graph(g, 0, 4.35, m, farbe: red)
  for (i, s) in (0.5, 2.2, 4).enumerate() {
    hilfslinie((s * 8.5, g(s) * 8), (s * 8.5, 0))
    marke((s * 8.5, 0), "north", $s_#(i + 1)$, abstand: 0.5)
  }
  marke((1.3 * 8.5, f(1.3) * 8), "south", $f$, farbe: blue, abstand: 0.6)
  marke((3.1 * 8.5, g(3.1) * 8), "south", $g$, farbe: red, abstand: 0.6)
})

#let flaechen = cell(title: [Flächeninhalte])[
  #grid(
    columns: (1fr, auto, auto),
    column-gutter: 5mm,
    align: (left + horizon, center + horizon, center + horizon),
    flatter[
      #def[Graph und $x$-Achse][Nullstellen $x_1, x_2, ...$ bestimmen, dann abschnittsweise integrieren und #blank[*Beträge addieren*]:]
      #blank(block: true)[$ A = abs(integral_(x_1)^(x_2) f(x) dif x) + abs(integral_(x_2)^(x_3) f(x) dif x) $]
      #def[Zwei Graphen][Ebenso mit den Schnittstellen $s_1, s_2, ...$ und der #blank[*Differenz* $f - g$].]
    ],
    bild-achse, bild-graphen,
  )
]

#let uneigentlich = cell(title: [Uneigentliche Integrale])[
  #neben[
    Reicht eine Fläche ins Unendliche, integriert man bis $z$ und bildet den *Grenzwert*:
    #blank(block: true)[$ integral_1^infinity 2/x^2 dif x = lim_(z -> infinity) [-2/x]_1^z = lim_(z -> infinity) (2 - 2/z) = 2 $]
  ][
    #canvas(length: 1mm, {
      let m = (5.4, 8)
      let f(x) = 2 / (x * x)
      flaeche(f, 1, 5, m)
      achsen(-2, 35, -2, 20)
      graph(f, 0.93, 6, m)
      hilfslinie((5 * 5.4, 0), (5 * 5.4, 5))
      marke((5.4, 0), "north", $1$)
      marke((5 * 5.4, 0), "north", $z$)
      draw.line((5 * 5.4 + 0.6, 4), (5 * 5.4 + 5, 4), mark: spitze, stroke: 0.6pt)
      marke((9, 12), "west", $f(x) = 2/x^2$, farbe: blue)
    })
  ]
]

#let rotation = cell(title: [Rotationskörper])[
  #neben[
    Rotiert der Graph um die $x$-Achse, entstehen Scheiben mit #box[Radius $f(x)$]:
    #blank(block: true)[$ V = pi dot integral_a^b (f(x))^2 dif x $]
    Erst quadrieren, dann integrieren.
  ][
    #canvas(length: 1mm, {
      import draw: *
      // Der Verlauf von Blau über Weiß nach Blau lässt den Körper rund wirken
      // (Verläufe rechnet `monochrome` nicht um, daher der eigene Grauton)
      let ton = if "sw" in sys.inputs { luma(110) } else { blue }
      let (rand, hell) = (ton.lighten(68%), ton.lighten(90%))
      let mantel = gradient.linear(rand, hell, white, hell, rand, angle: 90deg)
      let deckel = blue.transparentize(78%)
      let f(x) = 5.4 + 0.024 * calc.pow(x - 17, 2)
      let (a, b, x) = (9, 30, 18.5)
      // Halbe Ellipse: 1 = rechte, −1 = linke Seite
      let bogen(x, r, seite, ..stil) = line(
        ..range(31).map(i => {
          let w = -90deg + i * 6deg
          (x + seite * r * calc.cos(w), f(x) * calc.sin(w))
        }),
        ..stil,
      )
      let verdeckt = (paint: luma(130), thickness: 0.7pt, dash: "dashed")
      line((0, -11), (0, 12), mark: spitze, stroke: 0.5pt)
      line(..punkte(f, a, b, (1, 1), n: 40), ..punkte(x => -f(x), a, b, (1, 1), n: 40).rev(), close: true, fill: mantel, stroke: none)
      line((-1.5, 0), (40.5, 0), mark: spitze, stroke: 0.5pt)
      circle((a, 0), radius: (1.6, f(a)), fill: deckel, stroke: none)
      circle((b, 0), radius: (2.4, f(b)), fill: deckel, stroke: 0.8pt)
      bogen(a, 1.6, -1, stroke: 0.8pt)
      bogen(a, 1.6, 1, stroke: verdeckt)
      bogen(x, 1.4, -1, stroke: 0.8pt)
      bogen(x, 1.4, 1, stroke: verdeckt)
      for g in (a, b) { line((g, -f(g)), (g, f(g)), stroke: 0.8pt + red) }
      graph(f, a, b, (1, 1), n: 40)
      graph(x => -f(x), a, b, (1, 1), n: 40)
      line((x, 0), (x, f(x)), stroke: 0.9pt + orange.darken(10%))
      marke((x, 2.5), "west", $f(x)$, farbe: orange.darken(25%), abstand: (left: 1.7))
      // Drehrichtung: Die Spitze liegt genau in Richtung der Bahn
      let bahn(w) = (35.2 + 1.3 * calc.cos(w), 3 * calc.sin(w))
      let ende = 318deg
      line(..range(41).map(i => bahn(45deg + i * (ende - 45deg) / 40)), stroke: 0.7pt + red)
      let (px, py) = bahn(ende)
      let (rx, ry) = (-1.3 * calc.sin(ende), 3 * calc.cos(ende))
      let laenge = calc.sqrt(rx * rx + ry * ry)
      let (rx, ry) = (rx / laenge, ry / laenge)
      line((px + 1.4 * rx, py + 1.4 * ry), (px - 0.6 * ry, py + 0.6 * rx), (px + 0.6 * ry, py - 0.6 * rx), close: true, fill: red, stroke: none)
      marke((40.5, 0), "north-east", $x$)
      marke((-0.8, 12), "north-east", $y$, abstand: 0)
      marke((a, f(a)), "south", $a$, farbe: red, abstand: 0.6)
      marke((b, f(b)), "south", $b$, farbe: red, abstand: 0.6)
      marke((x - 1.5, f(x)), "south", $f$, farbe: blue, abstand: 0.6)
    })
  ]
]

// ---------------------------------------------------------------------------
// e-Funktion und Wachstum
// ---------------------------------------------------------------------------

#let efunktion = cell(title: [Die $e$-Funktion und der natürliche Logarithmus])[
  #neben[
    Die Basis #box[$e approx 2","718$] ist so gewählt, dass die Funktion mit ihrer Ableitung übereinstimmt: #blank[#box[$(e^x)' = e^x$]].
    Der *natürliche Logarithmus* ist die Umkehrfunktion:
    #blank[#box[$ln(e^x) = x$] und #box[$e^(ln(x)) = x$] für $x > 0$.]

    Jede Basis lässt sich umschreiben: #blank[#box[$a^x = e^(ln(a) dot x)$]]
  ][
    #canvas(length: 1mm, {
      let m = (5.3, 5.3)
      achsen(-11, 21, -7, 19)
      graph(x => x, -1.3, 3.3, m, farbe: luma(120), dicke: 0.6pt, strich: "dashed")
      graph(calc.exp, -2.1, 1.28, m)
      graph(calc.ln, 0.28, 3.7, m, farbe: red)
      punkt((0, 5.3))
      punkt((5.3, 0))
      marke((0, 5.3), "east", $1$)
      marke((5.3, 0), "north-west", $1$)
      marke((6, 16.5), "west", $e^x$, farbe: blue)
      marke((19, 6), "north", $ln(x)$, farbe: red)
      marke((17, 16.5), "north-west", $y = x$, abstand: 0.8)
    })
  ]
]

#let gleichungen = cell(title: [Exponentialgleichungen lösen])[
  #tafel(
    (auto, 1fr),
    kopf: false,
    [*Logarithmieren*], [$2 e^(3x) = 10 quad => quad$ #frei[$e^(3x) = 5 quad => quad x = ln(5)/3$]],
    [*Nullprodukt*], [$(x^2 - 4) dot e^x = 0 quad => quad$ #frei[$x = plus.minus 2$, denn $e^x > 0$]],
    [*Substitution*], [$e^(2x) - 3 e^x + 2 = 0 quad => quad$ #frei[mit $u = e^x$: $u in {1, 2}$, #box[$x in {0, ln(2)}$]]],
  )
]

#let verknuepfen = cell(title: [Verknüpfungen mit der $e$-Funktion])[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 3mm,
    align: center + top,
    [
      #canvas(length: 1mm, {
        let m = (7.5, 32)
        let f(x) = x * calc.exp(-x)
        achsen(-4, 40, -5, 15)
        graph(f, -0.12, 5, m)
        punkt((7.5, 32 / calc.e), farbe: red)
        marke((7.5, 32 / calc.e), "south", $(1|1/e)$, farbe: red, abstand: 0.5)
        marke((21, 8), "west", $f(x) = x e^(-x)$, farbe: blue)
      })
      #flatter[*Produkt:* Für $x -> infinity$ setzt sich $e^(-x)$ durch, #blank[$f(x) -> 0$].]
    ],
    [
      #canvas(length: 1mm, {
        let m = (6.4, 4)
        achsen(-9, 32, -4, 16)
        graph(x => x, -1.1, 4, m, farbe: luma(120), dicke: 0.7pt, strich: "dashed")
        graph(x => x + calc.exp(-x), -1.45, 4, m, farbe: red)
        marke((25, 16), "east", $g(x) = x + e^(-x)$, farbe: red, abstand: 2)
        marke((19, 11.8), "north-west", $y = x$, abstand: 0.6)
      })
      #flatter[*Summe:* Für $x -> infinity$ ist $y = x$ *Asymptote*, denn #blank[#box[$g(x) - x = e^(-x) -> 0$]].]
    ],
  )
]

#let wachstumsbild(f, schranke: none, farbe: blue, wende: none) = canvas(length: 1mm, {
  achsen(-1, 28, -1, 11.5, x: $t$, y: none)
  if schranke != none {
    hilfslinie((0, schranke * 0.88), (26, schranke * 0.88))
    marke((0, schranke * 0.88), "east", $S$, abstand: 0.6)
  }
  graph(f, 0, 1, (25, 0.88), farbe: farbe)
  if wende != none {
    punkt((wende * 25, f(wende) * 0.88), farbe: gruen)
    marke((wende * 25, f(wende) * 0.88), "north-west", [W], farbe: gruen, abstand: 0.4)
  }
})

#let wachstum = cell(title: [Drei Wachstumsmodelle im Vergleich])[
  #tafel(
    (auto, 1fr, 1fr, 1fr),
    ausrichtung: (x, _) => if x == 0 { left + horizon } else { center + horizon },
    [], [*exponentiell*], [*begrenzt*], [*logistisch*],
    [Graph],
    wachstumsbild(x => 1.5 * calc.exp(2 * x)),
    wachstumsbild(x => 10 - 8.5 * calc.exp(-4 * x), schranke: 10, farbe: red),
    wachstumsbild(x => 10 / (1 + 14 * calc.exp(-7 * x)), schranke: 10, farbe: purple, wende: calc.ln(14) / 7),
    [$f(t) =$], frei[$c dot e^(k t)$], frei[$S - c dot e^(-k t)$], frei[$S/(1 + a dot e^(-k S t))$],
    [Anfang], [$c = f(0)$], [$c = S - f(0)$], [$a = S/(f(0)) - 1$],
    [$f'(t) =$], frei[$k dot f(t)$], frei[$k dot (S - f(t))$], frei[$k dot f(t) dot (S - f(t))$],
    [proportional zu], [Bestand], [Abstand zu $S$], [Produkt beider],
  )
  $S$ ist die *Schranke*. Logistisches Wachstum ist bei #blank[#box[$f(t) = S/2$]] am schnellsten.
]

#let dgl = cell(title: [Differentialgleichung prüfen])[
  #set par(justify: false)
  #set text(hyphenate: false)
  Man setzt $f$ und $f'$ in *beide Seiten* ein. Prüfe #box[$f(t) = S - c e^(-k t)$]\ an #box[$f'(t) = k dot (S - f(t))$]:
  - links: #blank[$f'(t) = k dot c dot e^(-k t)$]
  - rechts: #blank[$k dot (S - (S - c e^(-k t)))$\ $= k dot c dot e^(-k t)$, erfüllt]
]

#let daten = cell(title: [Parameter aus Daten bestimmen])[
  #set par(justify: false)
  #set text(hyphenate: false)
  #example[exponentiell mit #box[$f(0) = 20$], #box[$f(3) = 50$]:]

  #blank(block: true)[$c = 20$ und #box[$20 e^(3k) = 50$], also\ #box[$k = ln(2","5)/3 approx 0","305$]]

  #def[Verdopplungszeit][#blank[$t_V = ln(2)/k$]]\
  #def[Halbwertszeit][#blank[$t_H = ln(2)/abs(k)$] ($k < 0$)]
]

// ---------------------------------------------------------------------------
// Scharen und Kurvenanpassung
// ---------------------------------------------------------------------------

#let schar = cell(title: [Funktionenschar und Ortskurve])[
  #neben[
    Ein *Parameter* $t$ im Term liefert für jeden Wert eine eigene Funktion $f_t$. Beim Ableiten wird $t$ wie eine Zahl behandelt.

    Auf der *Ortskurve* liegen alle Punkte derselben Art, hier alle Tiefpunkte von #box[$f_t (x) = x^2 - 2 t x$]:
    + Punkt abhängig von $t$: #blank[$T(t|-t^2)$]
    + Nach $t$ auflösen: #blank[$x = t$]
    + In $y$ einsetzen: #blank[$y = -x^2$]
  ][
    #canvas(length: 1mm, {
      let m = (5.6, 3.6)
      achsen(-13, 27, -20, 17)
      for (t, farbe) in ((-1, purple), (0.5, gruen), (1, blue), (2, red)) {
        let weite = calc.sqrt(3.6 + t * t)
        graph(x => x * x - 2 * t * x, t - weite, t + weite, m, farbe: farbe, dicke: 0.8pt)
        punkt((t * 5.6, -t * t * 3.6), farbe: farbe)
      }
      graph(x => -x * x, -1.9, 2.25, m, farbe: black, dicke: 1pt, strich: "dashed")
      marke((2.2 * 5.6, -17.5), "west", [Ortskurve], abstand: 1.2)
      for (x, name, farbe) in ((-17.6, $f_(-1)$, purple), (12.6, $f_(0","5)$, gruen), (18.4, $f_1$, blue), (26.6, $f_2$, red)) {
        marke((x, 13), "south", name, farbe: farbe, abstand: 0.4)
      }
    })
  ]
]

#let bedingungen = cell(title: [Funktionsterm aus Bedingungen])[
  #tafel(
    (1.5fr, 1fr),
    [*Eigenschaft des Graphen*], [*Bedingung*],
    [verläuft durch $P(2|5)$], frei[$f(2) = 5$],
    [Extrempunkt bei $x = 1$], frei[$f'(1) = 0$],
    [Wendepunkt bei $x = 3$], frei[$f''(3) = 0$],
    [berührt die $x$-Achse bei $x = 4$], frei[$f(4) = 0$, $f'(4) = 0$],
    [symmetrisch zur $y$-Achse], frei[gerade Exponenten],
  )
  Für $n$ Bedingungen wählt man einen Ansatz mit $n$ Koeffizienten, löst das *Gleichungssystem* und macht die #blank[*Probe*]: Die Bedingungen sind nur notwendig.
]

#let abschnitte = cell(title: [Abschnittsweise definierte Funktionen])[
  An der Nahtstelle $x = a$ sollen $g$ (links) und $h$ (rechts) zusammenpassen:
  #let naht(h, body) = {
    canvas(length: 1mm, {
      let g(x) = 0.35 * x * x
      draw.rect((0, -3), (23, 13.5), stroke: none)
      graph(g, 0, 2, (6, 6))
      graph(h, 2, 3.6, (6, 6), farbe: red)
      hilfslinie((12, 0), (12, 12))
      punkt((12, 1.4 * 6), farbe: blue)
      punkt((12, h(2) * 6), farbe: red)
      draw.line((0, 0), (23, 0), stroke: 0.5pt)
      marke((12, 0), "north", $a$)
    })
    v(-1mm)
    flatter(body)
  }
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 2mm,
    align: center,
    naht(x => 0.7 + 0.35 * (x - 2))[*nicht stetig:*\ Sprung],
    naht(x => 1.4 - 0.4 * (x - 2))[*stetig:*\ #blank[$g(a) = h(a)$]],
    naht(x => 1.4 + 1.4 * (x - 2) - 0.6 * calc.pow(x - 2, 2))[*differenzierbar:*\ #blank[$g'(a) = h'(a)$]],
  )
  #set par(justify: false)
  #set text(hyphenate: false)
  Jede Bedingung kommt zur vorigen hinzu. Mit #blank[#box[$g''(a) = h''(a)$]] ist der Übergang #blank[*ohne Krümmungsruck*].
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: "Analysis – SEK II",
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

#below(ratios: (1.53fr, 1fr))[
  #beside(ratios: (1fr, 1.12fr))[
    #topic(title: "Ableitung und Funktionsuntersuchung")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1fr, auto, auto, auto), ableitung, regeln, tabelle, symmetrie)
      ][
        #cell-rows(ratios: (1fr, auto, auto, auto), besondere, monotonie, tangente, optimieren)
      ]
    ]
  ][
    #topic(title: "Integralrechnung")[
      #cell-rows(ratios: (1fr, auto, auto))[
        #cell-columns(ratios: (1fr, 1fr))[
          #cell-rows(ratios: (1fr, 1fr), produktsumme, bestand)
        ][
          #cell-rows(ratios: (1fr, auto, auto), hauptsatz, integralfunktion, integralregeln)
        ]
      ][
        #flaechen
      ][
        #cell-columns(ratios: (1.1fr, 1fr), height: auto, uneigentlich, rotation)
      ]
    ]
  ]
][
  #beside(ratios: (1.55fr, 1fr))[
    #topic(title: [#text(style: "italic")[e]-Funktion und Wachstum])[
      #cell-columns(ratios: (1fr, 1.1fr))[
        #cell-rows(ratios: (1fr, auto, auto), efunktion, gleichungen, verknuepfen)
      ][
        #cell-rows(ratios: (1fr, auto), wachstum, cell-columns(ratios: (1fr, 1fr), height: auto, dgl, daten))
      ]
    ]
  ][
    #topic(title: "Scharen und Kurvenanpassung")[
      #cell-rows(ratios: (1fr, auto),
        schar,
        cell-columns(ratios: (1fr, 1fr), height: auto, bedingungen, abschnitte),
      )
    ]
  ]
]
