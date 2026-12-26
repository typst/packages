// Beispiel: Advanced Organizer „Stochastik – SEK II“ auf A3 quer, erhöhtes
// Anforderungsniveau (Leistungskurs) nach dem Kerncurriculum Niedersachsen 2018.
// Die Fassung für den Grundkurs steht in stochastik-grundkurs.typ.
// Die Diagramme sind vereinfacht und mit CeTZ gezeichnet. Wie bei der
// Analytischen Geometrie entstehen drei Fassungen aus einer Quelle:
//
//   typst compile stochastik.typ                          voll
//   typst compile --input variante=luecken stochastik.typ  Lücken (blank)
//   typst compile --input variante=leer stochastik.typ     leer (visible: false)
//
// Die Rechnerbefehle gibt es für den TI-Nspire (Vorgabe) und für die GeoGebra Suite:
//   typst compile --input rechner=geogebra stochastik.typ
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *
#import "@preview/probabilitree:0.1.3": proba-tree

#let variante = sys.inputs.at("variante", default: "voll")
// Thema: `--input theme=…` (classic, classic-legacy, kacheln, lehrbuch,
// heft), `--input sw=ja` den Schwarz-Weiß-Modus
#let thema = sys.inputs.at("theme", default: "classic")

// Lücke ohne eigene Linie: in einer Tabelle mit Zeilenlinien stünden sonst zwei
// Striche übereinander. Im Lückenblatt trennen dafür feine Linien die Spalten.
#let frei = blank.with(stroke: none)
#let spaltenlinie(x) = if variante == "luecken" and x > 0 { (left: 0.4pt + luma(150)) } else { (:) }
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

// Säulendiagramm einer Binomialverteilung; `farbe` ordnet jedem k eine Farbe zu
#let saeulen(n, p, von, bis, breite: 1.6, hoehe: 26, max: auto, farbe: k => red) = {
  import draw: *
  let max = if max == auto { binom-pdf(n, p, calc.floor((n + 1) * p)) } else { max }
  for k in range(von, bis + 1) {
    let x = (k - von) * breite
    let c = farbe(k)
    rect((x, 0), (x + breite, binom-pdf(n, p, k) / max * hoehe), fill: c.lighten(35%), stroke: 0.3pt + c.darken(20%))
  }
}

#let klein(body) = text(7pt, body)

// Waagerechte Spanne mit Endstrichen, z. B. unter einem Diagramm
#let spanne(a, b, y, farbe, body) = {
  import draw: *
  line((a, y), (b, y), stroke: 0.9pt + farbe)
  for x in (a, b) { line((x, y - 0.8), (x, y + 0.8), stroke: 0.9pt + farbe) }
  content(((a + b) / 2, y), box(fill: white, inset: (x: 0.6mm), klein(text(farbe, body))))
}

// Schmale Textspalten neben einem Bild: linksbündig und ohne Silbentrennung
#let flatter(body) = {
  set par(justify: false)
  set text(hyphenate: false)
  body
}

// Rechnerbefehle: TI-Nspire oder GeoGebra Suite (deutsche Oberfläche)
#let geogebra = sys.inputs.at("rechner", default: "nspire") == "geogebra"
#let befehl(nspire, ggb) = if geogebra { ggb } else { nspire }
#let binom-genau(k) = befehl($"binomPdf"(n, p, #k)$, $"Binomial"(n, p, #k".."#k)$)
#let binom-von-bis(a, b) = befehl($"binomCdf"(n, p, #a, #b)$, $"Binomial"(n, p, #a".."#b)$)
#let norm-von-bis(a, b) = befehl($"normCdf"(#a, #b, mu, sigma)$, $"Normal"(mu, sigma, #a, #b)$)
// GeoGebra löst die Gleichung nach der Grenze b auf
#let norm-grenze(w) = befehl($"invNorm"(#w, mu, sigma)$, $"Löse"("Normal"(mu, sigma, -infinity, b) = #w)$)

// Äste eines Baums nachziehen: `wege` nennt Paare von Knoten wie ("N11", "N21")
#let hervorheben(pos, draw, farbe, ..wege) = {
  for (a, b) in wege.pos() {
    let (p, q) = (pos.at(a), pos.at(b))
    let l = calc.sqrt(calc.pow(q.at(0) - p.at(0), 2) + calc.pow(q.at(1) - p.at(1), 2))
    let punkt(t) = (p.at(0) + (q.at(0) - p.at(0)) * t, p.at(1) + (q.at(1) - p.at(1)) * t)
    draw.line(punkt(0.3 / l), punkt(1 - 0.3 / l), stroke: 1.5pt + farbe)
  }
}

// ---------------------------------------------------------------------------
// Zufallsgrößen
// ---------------------------------------------------------------------------

#let verteilung = cell(title: [Zufallsgröße & Wahrscheinlichkeitsverteilung])[
  #blank(block: true)[Wird jedem Ergebnis eines Zufallsexperiments ein Zahlenwert zugeordnet, spricht man von einer #hl(black)[Zufallsgröße $X$]. Ihre *Wahrscheinlichkeitsverteilung* gibt zu jedem Wert $k$ die Wahrscheinlichkeit $P(X = k)$ an, als Tabelle oder Säulendiagramm. Alle Wahrscheinlichkeiten ergeben zusammen $1$.]
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: (left + horizon, center + horizon),
    [
      #example[$X$: Augensumme zweier Würfel]
      #v(1mm)
      #table(
        columns: 6,
        rows: 2 * (7mm,),
        inset: (x: 1.6mm),
        stroke: 0.5pt,
        align: center + horizon,
        [$k$], [$2$], [$3$], [$4$], [$dots$], [$12$],
        [$P(X=k)$], [$1/36$], [$2/36$], [$3/36$], [$dots$], [$1/36$],
      )
    ],
    canvas(length: 1mm, {
      import draw: *
      for k in range(2, 13) {
        let h = (6 - calc.abs(k - 7)) / 6 * 15
        rect((k * 3.6, 0), (k * 3.6 + 3.1, h), fill: red.lighten(25%), stroke: 0.4pt + red.darken(30%))
      }
      line((6, 0), (47.5, 0), stroke: 0.5pt)
      for k in (2, 4, 6, 8, 10, 12) {
        content((k * 3.6 + 1.55, -1), anchor: "north", klein(str(k)))
      }
      content((6.5, 15), anchor: "north-west", klein($P(X = k)$))
      line((26.75, 0), (26.75, 17), stroke: (paint: blue, thickness: 1pt, dash: "dashed"))
      content((27.6, 18), anchor: "north-west", klein(text(blue, $mu = 7$)))
    }),
  )
]

#let erwartungswert = cell(title: [Erwartungswert])[
  #blank(block: true)[Für eine Zufallsgröße $X$ mit den Werten $x_1, x_2, ..., x_n$ heißt
    $ mu = E(X) = x_1 dot P(X=x_1) + x_2 dot P(X=x_2) + ... + x_n dot P(X=x_n) $
    *Erwartungswert von $X$*. Er gibt an, welchen Mittelwert man bei vielen Durchführungen auf lange Sicht erwartet.]
  Ein Spiel ist *fair*, wenn der Erwartungswert des Gewinns (Auszahlung minus Einsatz) null ist.
]

#let varianz = cell(title: [Varianz & Standardabweichung])[
  #blank(block: true)[
    $ V(X) = (x_1 - mu)^2 dot P(X=x_1) + ... + (x_n - mu)^2 dot P(X=x_n) $
    heißt *Varianz*, $sigma = sqrt(V(X))$ heißt *Standardabweichung von $X$*.
    Sie gibt an, wie stark die Werte um den Erwartungswert streuen.]
  #example[Augensumme: $mu = 7$, $V(X) = 35/6$, $sigma approx 2","42$]
]

#let kenngroessen = cell[
  #def[Modell und Daten][Die Kenngrößen $mu$ und $sigma$ der Wahrscheinlichkeitsverteilung sind das Gegenstück zum arithmetischen Mittel $overline(x)$ und zur empirischen Standardabweichung $s$ einer Häufigkeitsverteilung. Bei vielen Versuchen nähern sich relative Häufigkeiten den Wahrscheinlichkeiten an.]
]

// ---------------------------------------------------------------------------
// Baumdiagramme und Vierfeldertafeln
// ---------------------------------------------------------------------------

#let vierfeldertafel = cell(title: [Vierfeldertafeln])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      Eine *Vierfeldertafel* zeigt *zwei Merkmale* mit je *zwei Ausprägungen* (hier Pizza/Pasta und Mathe/Sport) als Anteile oder Häufigkeiten.
    ],
    table(
      columns: 4 * (1.2cm,),
      rows: 4 * (7mm,),
      fill: (x, y) => if x in (1, 2) and y in (1, 2) { rgb("#EF7F72").lighten(60%) } else { white },
      stroke: 0.5pt,
      align: center + horizon,
      [], mathe, sport, [],
      pizza, [$27%$], [$3","5%$], [$30","5%$],
      pasta, [$3%$], [$66","5%$], [$69","5%$],
      [], [$30%$], [$70%$], [$100%$],
    ),
  )
  - #def[Innen (getönt)][„und“, z. B. $P(#pizza inter #mathe) = 27%$]
  - #def[Am Rand][ein Merkmal allein, z. B. $P(#sport) = 70%$]
  - #def[Oder][$P(A union B) = P(A) + P(B) - P(A inter B)$]
]

#let baumdiagramm = cell(title: [Baumdiagramme])[
  #grid(
    columns: (auto, 1fr),
    column-gutter: 3mm,
    align: horizon,
    proba-tree(
      h: 1.75,
      v: 0.72,
      proba-distance: 0.32,
      proba-style: (size: 8pt),
      data: (
        [Ω],
        (pizza, [30,5%], (mathe, [88,5%]), (sport, [11,5%])),
        (pasta, [69,5%], (mathe, [4,3%]), (sport, [95,7%])),
      ),
      extra: (pos, draw) => {
        hervorheben(pos, draw, red, ("N11", "N21"), ("N21", "N31"))
        for (i, w) in ([27%], [3,5%], [3%], [66,5%]).enumerate() {
          let (x, y) = pos.at("N3" + str(i + 1))
          draw.content((x + 0.35, y), anchor: "west", text(8pt, w))
        }
      },
    ),
    flatter[
      Jeder Pfad ist ein *Ergebnis*. Alle Ergebnisse bilden die *Ergebnismenge* $Omega$, Teilmengen davon heißen *Ereignisse*.

      #def[Pfadregel][Entlang eines Pfades *multiplizieren*.\ #box[$P(#pizza inter #mathe) = 30","5% dot 88","5% approx 27%$]]

      #def[Summenregel][Gehören mehrere Pfade zum Ereignis, *addiert* man sie.]

      #def[Gegenereignis][$P(overline(A)) = 1 - P(A)$]
    ],
  )
]

#let bedingt = cell(title: [Bedingte Wahrscheinlichkeit])[
  #blank(block: true)[Die Wahrscheinlichkeit von $B$ *unter der Bedingung*, dass $A$ eingetreten ist, heißt *bedingte Wahrscheinlichkeit*:
    $ P_A (B) = P(B | A) = P(A inter B) / P(A) . $]
  Im Baumdiagramm steht sie an den Ästen der zweiten Stufe. Bedingung und bedingtes Ereignis darf man nicht vertauschen:\
  $P_#pizza (#mathe) = (27%)/(30","5%) approx 88","5%$, aber $P_#mathe (#pizza) = (27%)/(30%) = 90%$.
]

#let unabhaengig = cell(title: [Stochastische Unabhängigkeit])[
  #blank(block: true)[$A$ und $B$ heißen *stochastisch unabhängig*, wenn die Bedingung die Wahrscheinlichkeit nicht verändert:
    $ P_A (B) = P(B) quad "bzw." quad P(A inter B) = P(A) dot P(B) . $]
  Hier gilt $88","5% eq.not 30%$, also sind #pizza und #mathe *abhängig*. Ziehen *mit* Zurücklegen ist unabhängig, *ohne* Zurücklegen abhängig.
  #note[Stochastische Abhängigkeit bedeutet nicht, dass das eine die *Ursache* des anderen ist (kausale Abhängigkeit).]
]

// ---------------------------------------------------------------------------
// Sigmaregeln, Prognose- und Konfidenzintervalle
// ---------------------------------------------------------------------------

#let sigmaregeln = cell[
  Wahrscheinlichkeiten für Intervalle um den Erwartungswert: *genau* für normalverteilte, *näherungsweise* für binomialverteilte Zufallsgrößen mit $sigma > 3$.
  #grid(
    columns: (auto, 1fr),
    column-gutter: 3mm,
    align: horizon,
    table(
      columns: 2,
      stroke: (x, y) => spaltenlinie(x) + if y > 0 { (top: 0.5pt) },
      inset: (x: 1.6mm, y: 1mm),
      align: (left, right),
      [$mu plus.minus 1 sigma$], frei[$68","3%$],
      [$mu plus.minus 2 sigma$], frei[$95","4%$],
      [$mu plus.minus 3 sigma$], frei[$99","7%$],
      [$mu plus.minus 1","64 sigma$], frei[$90%$],
      [$mu plus.minus 1","96 sigma$], frei[$95%$],
      [$mu plus.minus 2","58 sigma$], frei[$99%$],
    ),
    align(center, canvas(length: 1.14mm * gs, {
      import draw: *
      // Ein Farbton: je weiter von mu entfernt, desto heller
      let stufen = (rgb("#1D4ED8"), rgb("#3B9BE8"), rgb("#9CCBEF"))
      saeulen(100, 0.5, 31, 69, breite: 2.2, hoehe: 16, farbe: k => if k >= 45 and k <= 55 { stufen.at(0) } else if k >= 40 and k <= 60 { stufen.at(1) } else if k >= 35 and k <= 65 { stufen.at(2) } else { gray })
      let x(k) = (k - 31 + 0.5) * 2.2
      line((0, 0), (85.8, 0), stroke: 0.5pt)
      for k in range(35, 70, step: 5) {
        content((x(k), -0.8), anchor: "north", klein(str(k)))
      }
      for i in (1, 2, 3) {
        let y = -4.8 - (i - 1) * 3
        spanne(x(50 - 5 * i), x(50 + 5 * i), y, stufen.at(i - 1).darken(if i == 3 { 35% } else { 15% }), $mu plus.minus #i sigma$)
      }
      content((0, 16), anchor: "north-west", klein[$n = 100$\ $p = 0","5$\ $mu = 50$\ $sigma = 5$])
    })),
  )
]

#let prognose = cell(title: [Prognoseintervall: Was ist zu erwarten?])[
  #blank(block: true)[
    Der Anteil $p$ ist *bekannt*, das Ergebnis einer Stichprobe vom Umfang $n$ wird vorhergesagt. Punktschätzung: #box[$mu = n dot p$]. Mit der Sicherheitswahrscheinlichkeit $beta$ liegt
    - die *absolute* Häufigkeit $k$ in\ $[mu - z dot sigma; thick mu + z dot sigma]$,
    - die *relative* Häufigkeit $h = k/n$ in\ $[p - z dot sqrt((p (1-p))/n); thick p + z dot sqrt((p (1-p))/n)]$.
  ]]

// Grenzen des Konfidenzintervalls (Schnittpunkte der Geraden h mit der Ellipse)
#let konfidenz-grenzen(h, n, z) = {
  let nenner = 1 + z * z / n
  let mitte = (h + z * z / (2 * n)) / nenner
  let halb = z / nenner * calc.sqrt(h * (1 - h) / n + z * z / (4 * n * n))
  (mitte - halb, mitte + halb)
}

#let konfidenz = cell(title: [Konfidenzintervall: Welches $p$ passt?])[
  #blank(block: true)[Der Anteil $p$ ist *unbekannt*, gemessen wurde $h$. Alle $p$, die mit $h$ #hl(blue)[verträglich] sind (also $h$ in ihrem Prognoseintervall haben), bilden das *Konfidenzintervall* oder *Vertrauensintervall* $[p_"min"; p_"max"]$. Die Grenzen löst man aus
    $ abs(h - p) = z dot sqrt((p (1-p))/n) . $]
  #def[Näherung][#blank[$h plus.minus z dot sqrt((h (1-h))/n)$]]
]

// Beide Intervalle in einem Bild: zu jedem p gehört senkrecht ein Prognoseintervall
// für h, zu jedem h waagerecht ein Konfidenzintervall für p.
#let farbe-prognose = rgb("#d97706")
#let farbe-konfidenz = rgb("#15803d")
#let skizze = cell(title: [Beide Intervalle in einem Bild])[
  #align(center, canvas(length: 1mm * gs, {
    import draw: *
    let (n, z, l) = (25, 1.96, 47)
    let rand(p, v) = calc.clamp(p + v * z * calc.sqrt(p * (1 - p) / n), 0, 1)
    let kurve(v) = range(0, 101).map(i => (i / 100 * l, rand(i / 100, v) * l))
    // Bereich der verträglichen Paare
    line(..kurve(1), ..kurve(-1).rev(), close: true, fill: blue.lighten(88%), stroke: none)
    for i in range(1, 11) {
      line((i / 10 * l, 0), (i / 10 * l, l), stroke: 0.3pt + luma(215))
      line((0, i / 10 * l), (l, i / 10 * l), stroke: 0.3pt + luma(215))
    }
    line(..kurve(1), stroke: 1pt + blue)
    line(..kurve(-1), stroke: 1pt + red)
    line((0, 0), (l, l), stroke: (paint: luma(120), thickness: 0.6pt, dash: "dashed"))
    line((0, 0), (l + 4, 0), mark: (end: "stealth", fill: black, scale: 0.4), stroke: 0.6pt)
    line((0, 0), (0, l + 4), mark: (end: "stealth", fill: black, scale: 0.4), stroke: 0.6pt)
    for v in (0.5, 1) {
      let t = if v == 1 { $1$ } else { $0","5$ }
      content((v * l, -1), anchor: "north", klein(t))
      content((-1, v * l), anchor: "east", klein(t))
    }
    content((-1, -1), anchor: "north-east", klein($0$))
    content((l / 2, -5.5), anchor: "north", klein[Anteil $p$ in der Grundgesamtheit])
    content((-8, l / 2), angle: 90deg, anchor: "south", klein[relative Häufigkeit $h$ in der Stichprobe])
    // Prognoseintervall: senkrecht über p0
    let p0 = 0.7
    let (u, o) = (rand(p0, -1), rand(p0, 1))
    line((p0 * l, 0), (p0 * l, u * l), stroke: (paint: farbe-prognose, thickness: 0.7pt, dash: "dotted"))
    for y in (u, o) { line((p0 * l, y * l), (l, y * l), stroke: (paint: farbe-prognose, thickness: 0.7pt, dash: "dotted")) }
    line((p0 * l, u * l), (p0 * l, o * l), stroke: 2pt + farbe-prognose)
    content((p0 * l, -1), anchor: "north", klein(text(farbe-prognose, $p_0$)))
    line((l + 1.5, u * l), (l + 1.5, o * l), stroke: 0.8pt + farbe-prognose)
    for y in (u, o) { line((l + 0.8, y * l), (l + 1.5, y * l), stroke: 0.8pt + farbe-prognose) }
    content((l + 2.5, (u + o) / 2 * l), anchor: "west", klein(text(farbe-prognose, align(left)[*Prognose-*\ *intervall*\ für $h$])))
    // Konfidenzintervall: waagerecht auf Höhe h0
    let h0 = 0.2
    let (a, b) = konfidenz-grenzen(h0, n, z)
    line((0, h0 * l), (a * l, h0 * l), stroke: (paint: farbe-konfidenz, thickness: 0.7pt, dash: "dotted"))
    for x in (a, b) { line((x * l, h0 * l), (x * l, 0), stroke: (paint: farbe-konfidenz, thickness: 0.7pt, dash: "dotted")) }
    line((a * l, h0 * l), (b * l, h0 * l), stroke: 2pt + farbe-konfidenz)
    content((-1, h0 * l), anchor: "east", klein(text(farbe-konfidenz, $h_0$)))
    content((a * l, -1), anchor: "north", klein(text(farbe-konfidenz, $p_"min"$)))
    content((b * l - 1.5, -1), anchor: "north", klein(text(farbe-konfidenz, $p_"max"$)))
    content((b * l + 1.5, h0 * l), anchor: "west", box(fill: white, inset: 0.5mm, klein(text(farbe-konfidenz, align(left)[*Konfidenz-*\ *intervall* für $p$]))))
    // Beschriftung der Kurven
    content((1.5, l - 1), anchor: "north-west", box(fill: white, inset: 0.5mm, klein(text(blue, $h = p + z dot sqrt((p (1-p))/n)$))))
    content((l - 1, 1), anchor: "south-east", box(fill: white, inset: 0.5mm, klein(text(red, $h = p - z dot sqrt((p (1-p))/n)$))))
    content((0.52 * l, 0.52 * l), anchor: "south-east", angle: 45deg, padding: 0.3, klein(text(luma(80), $h = p$)))
  }))
  *Senkrecht* zu $p_0$: Prognoseintervall, *waagerecht* zu $h_0$: Konfidenzintervall. Hier ist $n = 25$, $beta = 95%$.
]

#let umfang = cell(title: [Nötiger Stichprobenumfang])[
  Soll das Intervall höchstens die Länge $L$ haben, wählt man #blank[#box[$n >= (z / L)^2$]]. *Halbe* Länge heißt *vierfacher* Umfang.
]

#let deutung = cell(title: [Sicherheitswahrscheinlichkeit deuten])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 4mm,
    align: horizon,
    [
      #blank(block: true)[Das wahre $p$ ist fest, die *Intervallgrenzen sind zufällig*: Jede Stichprobe liefert ein anderes Konfidenzintervall. Bei $beta = 95%$ überdecken auf lange Sicht etwa $95%$ dieser Intervalle das wahre $p$.]
    ],
    canvas(length: 1mm * gs, {
      import draw: *
      let werte = (0.41, 0.37, 0.45, 0.40, 0.34, 0.43, 0.38, 0.47, 0.39, 0.52, 0.42, 0.36, 0.44, 0.40, 0.33, 0.46, 0.35, 0.41, 0.38, 0.43)
      let y(p) = (p - 0.22) * 36
      for (i, h) in werte.enumerate() {
        let (a, b) = konfidenz-grenzen(h, 100, 1.96)
        let c = if a > 0.4 or b < 0.4 { red } else { blue }
        line((i * 2.8, y(a)), (i * 2.8, y(b)), stroke: 0.9pt + c, mark: (symbol: "|", scale: 0.13))
        circle((i * 2.8, y(h)), radius: 0.45, fill: c, stroke: none)
      }
      line((-2, y(0.4)), (55, y(0.4)), stroke: 0.7pt)
      content((-2.4, y(0.4)), anchor: "east", klein[wahres $p$])
      content((26.6, -0.5), anchor: "north", klein[20 Stichproben, #text(red)[ein Intervall] verfehlt $p$])
    }),
  )
]

// ---------------------------------------------------------------------------
// Binomialverteilung
// ---------------------------------------------------------------------------

#let bernoulli = cell(title: [Bernoulli-Kette])[
  #blank(block: true)[
    Ein Zufallsexperiment mit genau zwei Ergebnissen (Treffer, Niete) heißt *Bernoulli-Experiment*. $n$ *unabhängige* Wiederholungen mit *gleicher* Trefferwahrscheinlichkeit $p$ bilden eine *Bernoulli-Kette* der Länge $n$.]
  Ohne Zurücklegen passt das Modell näherungsweise, wenn die Stichprobe vergleichsweise klein ist.
]

#let formel = cell(title: [Bernoulli-Formel])[
  #blank(block: true)[
    Zählt $X$ die Treffer, ist $X$ *binomialverteilt* mit $n$ und $p$:
    $ P(X = k) = #text(blue, $binom(n, k)$) dot #text(red, $p^k$) dot #text(green.darken(20%), $(1-p)^(n-k)$) = #binom-genau($k$) . $]
  #text(red, $p^k$): $k$ Treffer, #text(green.darken(20%), $(1-p)^(n-k)$): $n-k$ Nieten. Der *Binomialkoeffizient* #box(text(blue, $binom(n, k) = (n!)/(k! dot (n-k)!)$)) zählt die Pfade mit genau $k$ Treffern.
]

#let kumuliert = cell(title: [Kumulierte Wahrscheinlichkeit])[
  #blank(block: true)[$P(X <= k) = P(X = 0) + ... + P(X = k)$]
  #table(
    columns: (auto, 1fr, auto),
    stroke: (x, y) => spaltenlinie(x) + if y > 0 { (top: 0.5pt) },
    inset: (x: 1mm, y: 1.1mm),
    align: left + horizon,
    [höchstens $k$], frei[$P(X <= k)$], frei(binom-von-bis($0$, $k$)),
    [weniger als $k$], frei[$P(X <= k-1)$], frei(binom-von-bis($0$, $k-1$)),
    [mindestens $k$], frei[$1 - P(X <= k-1)$], frei(binom-von-bis($k$, $n$)),
    [mehr als $k$], frei[$1 - P(X <= k)$], frei(binom-von-bis($k+1$, $n$)),
    [$a$ bis $b$], frei[#box[$P(X <= b) - P(X < a)$]], frei(binom-von-bis($a$, $b$)),
  )
]

#let kenngroessen-binomial = cell(title: [Kenngrößen und Form])[
  #blank(block: true)[*Erwartungswert*: $mu = n dot p$\ *Standardabweichung*: $sigma = sqrt(n dot p dot (1-p))$]
  #align(center, canvas(length: 1mm, {
    import draw: *
    for (i, (n, p, c, t)) in ((20, 0.2, red, $n = 20, thick p = 0","2$), (20, 0.5, blue, $n = 20, thick p = 0","5$), (50, 0.5, green, $n = 50, thick p = 0","5$)).enumerate() {
      let (von, bis) = if n == 20 { (0, 20) } else { (12, 38) }
      group({
        translate((i * 26, 0))
        saeulen(n, p, von, bis, breite: 22 / (bis - von + 1) * (if n == 20 { 0.82 } else { 1 }), hoehe: 11 * binom-pdf(n, p, int(n * p)) / 0.2182, farbe: k => c)
        line((-0.5, 0), (22.5, 0), stroke: 0.5pt)
        // Erwartungswert
        let (b, h) = (22 / (bis - von + 1) * (if n == 20 { 0.82 } else { 1 }), 11 * binom-pdf(n, p, int(n * p)) / 0.2182)
        let m = (n * p - von + 0.5) * b
        line((m, 0), (m, h + 1), stroke: (thickness: 0.6pt, dash: "dashed"))
        content((m + 0.7, h - 0.3), anchor: "south-west", klein($mu$))
        content((11, -0.8), anchor: "north", klein(t))
      })
    }
  }))
  Für $p = 0","5$ ist die Verteilung symmetrisch, das Maximum liegt bei $mu$. Mit größerem $n$ wird sie breiter und flacher.
]

#let mindestens = cell(title: [Mindestens ein Treffer])[
  Nötige Länge $n$, damit mit einer Wahrscheinlichkeit von mindestens $beta$ mindestens ein Treffer auftritt:
  #blank(block: true)[$ 1 - (1-p)^n >= beta quad => quad n >= ln(1 - beta)/ln(1-p) $]
]

// ---------------------------------------------------------------------------
// Normalverteilung
// ---------------------------------------------------------------------------

#let normalverteilung = cell(title: [Stetige Zufallsgrößen & Normalverteilung])[
  Eine *diskrete* Zufallsgröße nimmt einzelne Werte an (Trefferzahl), eine *stetige* jeden Wert eines Intervalls (Körpergröße, Zeit). Wahrscheinlichkeiten sind dann *Flächen unter der Dichtefunktion*, einzelne Werte haben $P(X = k) = 0$.
  #blank(block: true)[$X$ heißt *normalverteilt* mit $mu$ und $sigma$, wenn gilt:
    $ P(a <= X <= b) = integral_a^b phi_(mu;sigma)(x) dif x quad "mit" quad phi_(mu;sigma)(x) = 1/(sigma dot sqrt(2 pi)) dot e^(-1/2 dot ((x-mu)/sigma)^2) $]
  - #def[Fläche][#blank[$P(a <= X <= b) = #norm-von-bis($a$, $b$)$]]
  - #def[Verteilungsfunktion][#blank[$Phi_(mu;sigma)(b) = P(X <= b) = integral_(-infinity)^b phi_(mu;sigma)(x) dif x$]]
  - #def[Grenze gesucht][#blank[$P(X <= b) = beta$ liefert $b$: #box[$#norm-grenze($beta$)$]]]
]

#let glockenkurve = cell(title: [Glockenkurve und Parameter])[
  #align(center, canvas(length: 1mm * gs, {
    import draw: *
    let hoch(m, s, x) = gauss((x - m) / s) / s * 78
    let kurve(m, s, von, bis) = range(0, 61).map(i => {
      let x = von + (bis - von) * i / 60
      (x, hoch(m, s, x))
    })
    line((19, 0), ..kurve(28, 9, 19, 37), (37, 0), close: true, fill: orange.lighten(60%), stroke: none)
    line(..kurve(28, 9, 2, 54), stroke: 1pt + blue)
    line(..kurve(66, 5, 50, 82), stroke: 1pt + red)
    // Wendestellen
    for x in (19, 37) { circle((x, hoch(28, 9, x)), radius: 0.7, fill: blue, stroke: none) }
    content((14, 6.5), anchor: "south-east", klein(text(blue)[$sigma_1$ groß: flach]))
    content((60, 11.5), anchor: "south-east", klein(text(red)[$sigma_2$ klein: schmal]))
    line((0, 0), (85, 0), mark: (end: "stealth", fill: black, scale: 0.4), stroke: 0.5pt)
    for (x, m, sg, t) in ((19, 28, 9, $mu_1 - sigma_1$), (28, 28, 9, $mu_1$), (37, 28, 9, $mu_1 + sigma_1$), (66, 66, 5, $mu_2$)) {
      line((x, 0), (x, hoch(m, sg, x)), stroke: (thickness: 0.5pt, dash: "dashed"))
      content((x, -1), anchor: "north", klein(t))
    }
    content((28, 2.5), box(fill: orange.lighten(60%), inset: 0.4mm, klein($68","3%$)))
  }))
  - $mu$ *verschiebt* die Kurve, $sigma$ macht sie *breiter und flacher*. Die Gesamtfläche bleibt $1$.
  - #blank[Symmetrisch zu $x = mu$, Maximum bei $mu$, *Wendestellen* bei $mu - sigma$ und $mu + sigma$.]
]

#let modellieren = cell(title: [Modellieren mit der Normalverteilung])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    [
      #blank(block: true)[Eine Binomialverteilung mit $sigma > 3$ lässt sich durch die Normalverteilung mit gleichem $mu$ und $sigma$ annähern. Damit die Randsäulen ganz erfasst werden, braucht man die *Stetigkeitskorrektur*:]
    ],
    canvas(length: 1mm * gs, {
      import draw: *
      let (n, b) = (40, 2.7)
      let mx = binom-pdf(n, 0.5, 20)
      saeulen(n, 0.5, 13, 27, breite: b, hoehe: 15, farbe: k => if k >= 17 and k <= 22 { orange } else { gray })
      let s = calc.sqrt(10)
      line(..range(0, 61).map(i => {
        let k = 12.5 + 15 * i / 60
        ((k - 12.5) * b, gauss((k - 20) / s) * 15)
      }), stroke: 1pt + blue)
      line((-1, 0), (42, 0), stroke: 0.5pt)
      content(((16.5 - 12.5) * b, -0.8), anchor: "north", klein($a - 0","5$))
      content(((22.5 - 12.5) * b, -0.8), anchor: "north", klein($b + 0","5$))
    }),
  )
  #blank(block: true)[$ P(a <= X <= b) approx integral_(a - 0","5)^(b + 0","5) phi_(mu;sigma)(x) dif x $]
]

#let daten = cell(title: [Daten modellieren])[
  #blank(block: true)[Daten mit annähernd glockenförmiger Häufigkeitsverteilung kann man durch eine normalverteilte Zufallsgröße beschreiben. Das arithmetische Mittel $overline(x)$ und die empirische Standardabweichung $s$ dienen als Schätzwerte für $mu$ und $sigma$.]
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
  spread: true,
  theme-overrides: (typography: (font-size: 9.5pt)),
)

// Lieber etwas weitere Wortabstände als getrennte Wörter
#set text(costs: (hyphenation: 6000%))

#below(ratios: (1.84fr, 1fr))[
  #beside(ratios: (1.3fr, 1fr))[
    #below(ratios: (1fr, 1.4fr))[
      #topic(title: "Zufallsgrößen")[
        #cell-columns(ratios: (1fr, 1fr))[
          #cell-rows(ratios: (1fr, auto), verteilung, kenngroessen)
        ][
          #cell-rows(ratios: (1.13fr, 1fr), erwartungswert, varianz)
        ]
      ]
    ][
      #topic(title: "Baumdiagramme und Vierfeldertafeln")[
        #cell-rows(ratios: (1.16fr, 1fr),
          cell-columns(ratios: (1fr, 1.28fr), vierfeldertafel, baumdiagramm),
          cell-columns(ratios: (1fr, 1fr), bedingt, unabhaengig),
        )
      ]
    ]
  ][
    #below(ratios: (1fr, 2.5fr))[
      #topic(title: "Sigmaregeln")[#sigmaregeln]
    ][
      #topic(title: "Prognose- und Konfidenzintervalle", accent: if classic { rgb("#2563eb") } else { auto })[
        #cell-rows(ratios: (1fr, auto),
          cell-columns(ratios: (1fr, 1.08fr))[
            #cell-rows(ratios: (1fr, 1.1fr), prognose, konfidenz)
          ][
            #cell-rows(ratios: (1fr, auto), skizze, umfang)
          ],
          deutung,
        )
      ]
    ]
  ]
][
  #beside(ratios: (1fr, 1.13fr))[
    #topic(title: "Binomialverteilung")[
      #cell-columns(ratios: (1.04fr, 1fr))[
        #cell-rows(ratios: (1.12fr, 1.09fr, 0.93fr), bernoulli, formel, mindestens)
      ][
        #cell-rows(ratios: (1fr, 1.1fr), kumuliert, kenngroessen-binomial)
      ]
    ]
  ][
    #topic(title: "Normalverteilung")[
      #cell-columns(ratios: (1fr, 1.05fr))[
        #cell-rows(ratios: (1fr, auto), normalverteilung, daten)
      ][
        #cell-rows(ratios: (1.06fr, 1fr), glockenkurve, modellieren)
      ]
    ]
  ]
]
