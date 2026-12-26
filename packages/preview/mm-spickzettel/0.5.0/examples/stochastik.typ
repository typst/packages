// Beispiel: Advanced Organizer „Stochastik – SEK II“ auf A3 quer.
// Die Diagramme sind vereinfacht und mit CeTZ gezeichnet. Wie bei der
// Analytischen Geometrie entstehen drei Fassungen aus einer Quelle:
//
//   typst compile stochastik.typ                          voll
//   typst compile --input variante=luecken stochastik.typ  Lücken (blank)
//   typst compile --input variante=leer stochastik.typ     leer (visible: false)
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *

#let variante = sys.inputs.at("variante", default: "voll")
// Thema: `--input theme=…` (classic, classic-legacy, kacheln, lehrbuch,
// heft), `--input sw=ja` den Schwarz-Weiß-Modus
#let thema = sys.inputs.at("theme", default: "classic")
// Die anderen Themen haben größere Titel als classic: oben etwas mehr Höhe und
// etwas kleinere Grafiken gleichen das aus.
#let classic = thema == "classic-legacy"
#let gs = if classic { 1 } else { 0.93 }

#set text(lang: "de")

// ---------------------------------------------------------------------------
// Hilfen
// ---------------------------------------------------------------------------

#let binom-pdf(n, p, k) = {
  let coeff = 1
  for j in range(1, calc.min(k, n - k) + 1) {
    coeff = coeff * (n - j + 1) / j
  }
  coeff * calc.pow(p, k) * calc.pow(1 - p, n - k)
}

#let gauss(x) = calc.exp(-x * x / 2)

// Zwei Merkmale als farbige Marken statt Bilder
#let mark(name, color) = box(
  fill: color.lighten(55%),
  stroke: 0.5pt + color.darken(20%),
  radius: 2pt,
  inset: (x: 2pt, y: 0pt),
  outset: (y: 1.5pt),
  text(0.85em, weight: "bold", name),
)
#let pizza = mark("Pi", rgb("#e07b00"))
#let pasta = mark("Pa", rgb("#9a6b2f"))
#let mathe = mark("M", rgb("#2563eb"))
#let sport = mark("S", rgb("#16a34a"))

// ---------------------------------------------------------------------------
// Inhalte
// ---------------------------------------------------------------------------

#let zufallsgroesse = cell(title: [Zufallsgröße])[
  #blank(block: true)[Wenn jedem Ergebnis eines Zufallsexperiments ein Zahlenwert zugeordnet wird, spricht man von einer #hl(black)[Zufallsgröße $X$].]
]

#let erwartungswert = cell(title: [Erwartungswert])[
  #blank(block: true)[Für eine Zufallsgröße $X$ mit den Werten $x_1, x_2, ..., x_n$ heißt
    $ mu = x_1 dot P(X=x_1) + x_2 dot P(X=x_2) + ... + x_n dot P(X=x_n) $
    *Erwartungswert von $X$*.]
  Er gibt an, welchen Mittelwert man bei ausreichend großer Anzahl an Durchführungen auf lange Sicht erwartet.
  Ein Spiel gilt als *fair*, wenn der Erwartungswert Null ist.
]

#let verteilung = cell(title: [Wahrscheinlichkeitsverteilung])[
  Die *Wahrscheinlichkeitsverteilung* einer Zufallsgröße $X$ ist eine Tabelle oder ein Diagramm, bei der jedem Wert $k$ von $X$ die Wahrscheinlichkeit $P(X = k)$ zugeordnet ist.
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: (left, center + horizon),
    [
      $X$: Augensumme von 2 Würfeln
      #v(1mm)
      #table(
        columns: 5,
        rows: 2 * (7mm,),
        stroke: 0.5pt,
        align: center + horizon,
        [$k$], [$2$], [$3$], [$dots$], [$12$],
        [$P(X=k)$], [$1/36$], [$2/36$], [$dots$], [$1/36$],
      )
    ],
    canvas(length: 1mm, {
      import draw: *
      // Histogramm der Augensumme
      for k in range(2, 13) {
        let h = (6 - calc.abs(k - 7)) / 6 * 16
        rect((k * 4, 0), (k * 4 + 3.4, h), fill: red.lighten(25%), stroke: 0.4pt + red.darken(30%))
      }
      line((6, 0), (50, 0), stroke: 0.5pt)
      for k in (2, 4, 6, 8, 10, 12) {
        content((k * 4 + 1.7, -1), anchor: "north", text(6pt, str(k)))
      }
      content((6, 19), anchor: "south-west", text(6pt, $P(X = k)$))
    }),
  )
]

#let varianz = cell(title: [Standardabweichung & Varianz])[
  #blank(block: true)[
    Für eine Zufallsgröße $X$ mit den Werten $x_1, x_2, ..., x_n$ und Erwartungswert $mu$ heißt
    $ V = (x_1 - mu)^2 dot P(X=x_1) + ... + (x_n - mu)^2 dot P(X=x_n) $
    *Varianz von $X$* und $sigma = sqrt(V)$ *Standardabweichung von $X$*.
    Die Standardabweichung gibt an, wie weit die Werte um den Erwartungswert verteilt sind.
  ]
]

#let vierfeldertafel = cell(title: [Vierfeldertafeln])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    [
      Betrachtet man bei einer Datenerhebung *zwei Merkmale* mit jeweils *zwei Möglichkeiten*, lassen sich die Häufigkeiten oder Wahrscheinlichkeiten in einer *Vierfeldertafel* darstellen.

      In den inneren Zellen (getönt) stehen die „Und“-Wahrscheinlichkeiten, z. B. $P(#pizza inter #mathe) = 27%$.
    ],
    table(
      columns: 4 * (1.25cm,),
      rows: 4 * (7.5mm,),
      fill: (x, y) => if x in (1, 2) and y in (1, 2) { rgb("#EF7F72").lighten(60%) } else { white },
      stroke: 0.5pt,
      align: center + horizon,
      [], mathe, sport, [],
      pizza, [$27%$], [$3","5%$], [$30","5%$],
      pasta, [$3%$], [$66","5%$], [$69","5%$],
      [], [$30%$], [$70%$], [$100%$],
    ),
  )
  In den äußeren Zellen stehen die Wahrscheinlichkeiten eines Merkmals, z. B. $P(#sport) = 70%$.
  Die Werte lassen sich auch *in ein Baumdiagramm übertragen*.
]

#let baumdiagramm = cell(title: [Baumdiagramme])[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 3mm,
    canvas(length: 12.5mm, {
      import draw: *
      let node(pos, body, name) = {
        circle(pos, radius: 0.28, fill: white, stroke: 0.5pt, name: name)
        content(pos, text(6pt, body))
      }
      let edge(a, b, label, side) = {
        line(a, b, stroke: 0.6pt)
        content((a: a, b: b, number: 0.45), box(fill: white, inset: 0.6mm, text(6.5pt, label)), anchor: side)
      }
      edge((2.4, 2.6), (1.0, 1.3), [30,5%], "east")
      edge((2.4, 2.6), (3.8, 1.3), [69,5%], "west")
      edge((1.0, 1.3), (0.2, 0), [88,5%], "east")
      edge((1.0, 1.3), (1.8, 0), [11,5%], "west")
      edge((3.8, 1.3), (3.0, 0), [4,3%], "east")
      edge((3.8, 1.3), (4.6, 0), [95,7%], "west")
      node((1.0, 1.3), [Pi], "a")
      node((3.8, 1.3), [Pa], "b")
      for (x, t, p) in ((0.2, [M], [27,0%]), (1.8, [S], [3,5%]), (3.0, [M], [3,0%]), (4.6, [S], [66,5%])) {
        node((x, 0), t, "leaf" + str(calc.round(x * 10)))
        content((x, -0.55), text(6.5pt, p))
      }
    }),
    [
      Ein Zufallsexperiment hat mehrere *Ergebnisse*. Die Menge aller Ergebnisse nennt man *Ergebnismenge* $Omega$, Teilmengen davon *Ereignisse* (z. B. $E$: „mag Pizza“).

      #def[Pfadregel][Die Wahrscheinlichkeit eines Ergebnisses ist das Produkt der Wahrscheinlichkeiten längs des Pfades. #example[$P(#pizza inter #mathe) = 30","5% dot 88","5% = 27","0%$]]

      #def[Summenregel][Die Wahrscheinlichkeit eines Ereignisses ist die Summe der zugehörigen Pfadwahrscheinlichkeiten.]
    ],
  )
]

#let bedingt = cell[
  #blank(block: true)[
    Die Wahrscheinlichkeiten der zweiten Stufe werden in Abhängigkeit von der ersten Stufe angegeben, z. B. $P_"Pi" (#mathe) = 88","5%$ oder $P(#mathe | #pizza) = 88","5%$.
    Man nennt sie *bedingte Wahrscheinlichkeit*.
    Verändert eine Bedingung die Wahrscheinlichkeit nicht, so spricht man von *stochastischer Unabhängigkeit*, und es gilt $P_E (F) = P(F)$.
    Da hier $88","5% eq.not 30","0%$ gilt, sind die Ereignisse stochastisch abhängig.
  ]
]

#let sigmaregeln = cell[
  Für eine binomialverteilte Zufallsgröße $X$ mit Erwartungswert $mu$ und Standardabweichung $sigma > 3$ gelten folgende Näherungen für symmetrische Intervalle um den Erwartungswert:
  #grid(
    columns: (auto, 1fr),
    column-gutter: 4mm,
    align: horizon,
    blank(text(8.5pt)[
      $
        &P(mu - 1 sigma <= X <= mu + 1 sigma) &&approx 68","3% \
        &P(mu - 1","64 sigma <= X <= mu + 1","64 sigma) &&approx 90% \
        &P(mu - 1","96 sigma <= X <= mu + 1","96 sigma) &&approx 95% \
        &P(mu - 2 sigma <= X <= mu + 2 sigma) &&approx 95","4% \
        &P(mu - 2","58 sigma <= X <= mu + 2","58 sigma) &&approx 99% \
        &P(mu - 3 sigma <= X <= mu + 3 sigma) &&approx 99","7%
      $
    ]),
    align(center, canvas(length: 1.1mm * gs, {
      import draw: *
      let n = 100
      for k in range(30, 68) {
        let color = if k >= 45 and k <= 55 { red } else if k >= 40 and k <= 60 { blue } else if k >= 35 and k <= 65 { green } else { gray }
        let h = binom-pdf(n, 0.5, k) / 0.09 * 26
        rect(((k - 30) * 1.6, 0), ((k - 30) * 1.6 + 1.6, h), fill: color.lighten(35%), stroke: 0.3pt + color.darken(20%))
      }
      line((0, 0), (62, 0), stroke: 0.5pt)
      for k in range(30, 70, step: 5) {
        content(((k - 30) * 1.6, -0.8), anchor: "north", text(6pt, str(k)))
      }
      for (i, (a, b)) in ((45, 55), (40, 60), (35, 65)).enumerate() {
        let y = -5 - i * 3.4
        line(((a - 30) * 1.6, y), ((b - 30) * 1.6, y), stroke: 0.5pt, mark: (symbol: "|", scale: 0.2, start: true, end: true))
        content((((a + b) / 2 - 30) * 1.6, y - 0.4), anchor: "north", text(6pt, $#(i + 1) sigma$))
      }
      content((62, 24), anchor: "east", text(6pt)[$n = 100$, $p = 0","5$])
    })),
  )
  #note[Für die Normalverteilung gelten die Sigmaregeln *exakt*.]
]

#let prognose = cell(title: [Prognoseintervalle])[
  #blank(block: true)[
    Kennt man die Erfolgswahrscheinlichkeit $p$ einer $n$-stufigen Bernoulli-Kette, kann man Prognosen abgeben:
    - #def[Punktschätzung][$mu = n dot p$]
    - #def[Prognoseintervall (absolute Häufigkeit)][mit Sicherheit $beta$: $I_beta = [mu - z dot sigma; med mu + z dot sigma]$]
    - #def[Prognoseintervall (relative Häufigkeit)][mit Sicherheit $beta$:\ $I_beta = [p - z dot sqrt(p(1-p))/sqrt(n); med p + z dot sqrt(p(1-p))/sqrt(n)]$]
    Man nennt $p$ mit $k$ bzw. $h$ #hl(blue)[verträglich], wenn $k$ bzw. $h$ im Prognoseintervall liegt. Für eine gute Näherung muss $sigma > 3$ sein.
  ]
]

#let konfidenz = cell(title: [Konfidenzintervalle])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    [
      Alle Anteile $p$, mit denen die relative Häufigkeit $h$ einer Stichprobe verträglich ist, liegen in einem Intervall $[p_"min"; p_"max"]$.
      Die Grenzen folgen aus der Lösung der Gleichungen
      #text(0.9em, $ p + z dot sqrt(p(1-p))/sqrt(n) = h quad "und" quad p - z dot sqrt(p(1-p))/sqrt(n) = h . $)
      Das Intervall nennt man *Konfidenzintervall* oder *Vertrauensintervall* für $p$.
    ],
    canvas(length: 1mm * gs, {
      import draw: *
      line((0, 0), (36, 0), mark: (end: "stealth", scale: 0.4), stroke: 0.5pt)
      line((0, 0), (0, 36), mark: (end: "stealth", scale: 0.4), stroke: 0.5pt)
      line((0, 0), (32, 32), stroke: 0.3pt + gray)
      let upper = range(0, 33).map(i => (i, 32 * calc.sqrt(i / 32)))
      let lower = range(0, 33).map(i => (i, 32 * calc.pow(i / 32, 1.8)))
      line(..upper, stroke: 0.7pt + blue)
      line(..lower, stroke: 0.7pt + red)
      line((0, 14), (32, 14), stroke: (dash: "dashed", paint: green.darken(20%), thickness: 0.5pt))
      content((36, -1), anchor: "north-east", text(6pt, $p$))
      content((-1, 35), anchor: "east", text(6pt, $h$))
    }),
  )
]

#let binomialkoeffizient = cell(title: [Binomialkoeffizient])[
  // der Bruch ragt über die Zeile: etwas Abstand zur Überschrift
  #show: pad.with(top: if classic { 0mm } else { 0.6mm })
  #blank(block: true)[
    $binom(n, k) = (n!)/(k! dot (n-k)!)$ heißt *Binomialkoeffizient*.
    Beim Baumdiagramm einer Bernoulli-Kette der Länge $n$ gibt es $binom(n, k)$ Pfade mit genau $k$ Treffern.
  ]
]

#let kumuliert = cell(title: [Kumulierte Wahrscheinlichkeit])[
  #blank(block: true)[
    Die Wahrscheinlichkeit $P(X <= k) = P(X = 0) + ... + P(X = k)$ heißt *kumulierte Wahrscheinlichkeit*. Für ein Intervall gilt
    $
      P(a <= X <= b) &= P(X <= b) - P(X <= a - 1) \
                     &= "binomCdf"(n,p,a,b)
    $
  ]
]

#let bernoulli = cell(title: [Bernoulli-Experiment & Bernoulli-Formel])[
  #blank(block: true)[
    Ein Zufallsexperiment mit genau zwei Ergebnissen („Erfolg“ und „Misserfolg“) heißt *Bernoulli-Experiment*; die Erfolgswahrscheinlichkeit heißt $p$.
    Zählt $X$ die Treffer einer Bernoulli-Kette, ist die Wahrscheinlichkeit für genau $k$ Treffer
    $ P(X = k) = binom(n, k) dot p^k dot (1-p)^(n-k) = "binomPdf"(n,p,k) . $
  ]
]

#let binomialverteilung = cell(title: [Binomialverteilung])[
  #blank(block: true)[
    Die Zufallsgröße $X$, die jeder Zahl $k$ die Wahrscheinlichkeit für $k$ Erfolge bei einer Bernoulli-Kette der Länge $n$ zuordnet, heißt *Binomialverteilung* mit den Parametern $n$ und $p$.
    Sie hat den *Erwartungswert* $mu = n dot p$ und die *Standardabweichung* $sigma = sqrt(n dot p dot (1-p))$.
  ]
]

// kleine Skizze: Glockenkurve, optional mit gefärbter Fläche, oder Verteilungsfunktion
#let glocke(shaded: true) = canvas(length: 1mm, {
  import draw: *
  let pts = range(-30, 31).map(i => (i / 30 * 3 * 4.5 + 20, gauss(i / 10) * 14))
  if shaded {
    let part = range(-6, 16).map(i => (i / 10 * 4.5 + 20, gauss(i / 10) * 14))
    line((part.first().at(0), 0), ..part, (part.last().at(0), 0), fill: orange.lighten(55%), stroke: none)
  }
  line(..pts, stroke: 0.7pt + blue)
  line((0, 0), (40, 0), mark: (end: "stealth", scale: 0.4), stroke: 0.5pt)
  if shaded {
    content((16, -1), anchor: "north", text(6pt, $a$))
    content((27, -1), anchor: "north", text(6pt, $b$))
  }
  content((20, -1), anchor: "north", text(6pt, $mu$))
})

#let verteilungsfunktion = canvas(length: 1mm, {
  import draw: *
  let pts = range(-30, 31).map(i => {
    let x = i / 10
    // Näherung der Verteilungsfunktion der Normalverteilung
    (i / 30 * 13.5 + 20, 14 / (1 + calc.exp(-1.702 * x)))
  })
  line(..pts, stroke: 0.7pt + blue)
  line((0, 0), (40, 0), mark: (end: "stealth", scale: 0.4), stroke: 0.5pt)
  content((20, -1), anchor: "north", text(6pt, $mu$))
})

#let normalverteilung = cell(title: [Normalverteilung])[
  Eine Zufallsgröße $X$ heißt *normalverteilt* mit Erwartungswert $mu$ und Standardabweichung $sigma$, wenn für alle Wahrscheinlichkeiten gilt:
  $ P(a <= X <= b) = integral_a^b phi_(mu;sigma)(x) dif x = integral_a^b 1/(sigma dot sqrt(2 pi)) dot e^(-1/2 dot ((x-mu)/sigma)^2) dif x . $
  Die Funktion $phi_(mu;sigma)$ heißt *Dichtefunktion*, die Integralfunktion $Phi_(mu;sigma)(x) = integral_(-infinity)^x phi_(mu;sigma)(t) dif t$ *Verteilungsfunktion*. Es gilt $P(X <= b) = Phi_(mu;sigma)(b)$.
  #grid(columns: (1fr, 1fr), align: center, glocke(), verteilungsfunktion)
  $P(a <= X <= b) = "normCdf"(a, b, mu, sigma)$
]

#let modellieren = cell(title: [Modellieren mit der Normalverteilung])[
  #blank(block: true)[
    Eine binomialverteilte Zufallsgröße $X$ mit $sigma > 3$ lässt sich durch eine normalverteilte Zufallsgröße $Y$ annähern. Als Parameter $mu$ und $sigma$ von $Y$ werden Erwartungswert und Standardabweichung der Binomialverteilung gewählt.

    Um die Randbalken des Histogramms zu erfassen, muss eine *Stetigkeitskorrektur* durchgeführt werden:
    $P(X = k) approx integral_(k - 0","5)^(k + 0","5) phi_(mu;sigma)(x) dif x .$

    Daten mit annähernd glockenförmiger Häufigkeitsverteilung kann man mit einer normalverteilten Zufallsgröße $Y$ modellieren. Dabei dienen das arithmetische Mittel $overline(x)$ und die empirische Standardabweichung $s$ der Daten als Schätzwerte für $mu$ und $sigma$.
  ]
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: "Stochastik – SEK II",
  mark-overflow: "pruefen" in sys.inputs,
  theme: thema,
  monochrome: "sw" in sys.inputs,
  visible: variante != "leer",
  answers: variante == "voll",
  theme-overrides: (typography: (font-size: if classic { 11pt } else { 10.5pt })),
)

#below(ratios: if classic { (12.2fr, 5.7fr) } else { (12.4fr, 5.5fr) })[
  #beside(ratios: if classic { (8fr, 4fr) } else { (7.8fr, 4.2fr) })[
    #below(ratios: (1fr, 1.12fr))[
      #topic(title: "Zufallsgrößen")[
        #cell-columns(ratios: (1.5fr, 2fr))[
          #cell-rows(ratios: (auto, 1fr), zufallsgroesse, verteilung)
        ][
          #cell-rows(ratios: (1fr, 1fr), erwartungswert, varianz)
        ]
      ]
    ][
      #topic(title: "Baumdiagramme und Vierfeldertafeln")[
        #cell-rows(ratios: (1fr, auto),
          cell-columns(ratios: (1fr, 1.25fr), vierfeldertafel, baumdiagramm),
          bedingt,
        )
      ]
    ]
  ][
    #below(ratios: if classic { (1fr, 1.45fr) } else { (1fr, 1.5fr) })[
      #topic(title: "Sigmaregeln")[#sigmaregeln]
    ][
      #topic(title: "Prognose- und Konfidenzintervalle", accent: if classic { rgb("#2563eb") } else { auto })[
        #cell-rows(ratios: (auto, 1fr), prognose, konfidenz)
      ]
    ]
  ]
][
  #beside(ratios: (1fr, 1.14fr))[
    #topic(title: "Binomialverteilung")[
      #cell-columns(ratios: (1fr, 1.4fr))[
        #cell-rows(ratios: (1fr, 1.5fr), binomialkoeffizient, kumuliert)
      ][
        #cell-rows(ratios: (1.1fr, 1fr), bernoulli, binomialverteilung)
      ]
    ]
  ][
    #topic(title: "Normalverteilung")[
      #cell-columns(ratios: (1fr, 1fr), normalverteilung, modellieren)
    ]
  ]
]
