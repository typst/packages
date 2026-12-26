// Beispiel: Advanced Organizer „GeoGebra im Abitur“ auf A3 quer.
//
// Er erklärt nicht den Stoff, sondern wie man die Standardaufgaben aus Analysis,
// Analytischer Geometrie und Stochastik mit der GeoGebra Suite löst. Je Themenfeld
// läuft ein Beispiel durch, dessen Ergebnisse in der rechten Spalte stehen.
//
// Im Prüfungsmodus „Niedersachsen“ sind der 3D-Rechner und der wissenschaftliche
// Rechner gesperrt. Die Analytische Geometrie läuft deshalb über das CAS, das weder
// `Ebene` noch `Winkel`, `Vieleck` oder `Volumen` kennt.
//
//   typst compile geogebra.typ                          voll
//   typst compile --input variante=luecken geogebra.typ  Befehle und Ergebnisse als Lücken
//   typst compile --input variante=leer geogebra.typ     leer (visible: false)
//   typst compile --input kurs=ga geogebra.typ           ohne die Zeilen für den Leistungskurs
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

// Lücke ohne eigene Linie: in einer Tabelle mit Zeilenlinien stünden sonst zwei
// Striche übereinander. Im Lückenblatt trennen dafür feine Linien die Spalten.
#let frei = blank.with(stroke: none)
#let spaltenlinie(x) = if variante == "luecken" and x > 0 { (left: 0.4pt + luma(150)) } else { (:) }
#let nur-ga = sys.inputs.at("kurs", default: "ea") == "ga"

#set text(lang: "de")

#let klein(body) = text(7.5pt, body)
#let ea = box(fill: orange.lighten(65%), inset: (x: 0.8mm), outset: (y: 0.6mm), radius: 0.6mm, klein[*eA*])

// Eine Zeile: Aufgabe, Befehl (raw), Ergebnis; `ea: true` für Themen des Leistungskurses
#let zeile(aufgabe, befehl, ergebnis, nur-ea: false) = (aufgabe: aufgabe, befehl: befehl, ergebnis: ergebnis, nur-ea: nur-ea)
#let befehle(spalten: (38%, 1fr, auto), hoehe: 1.45mm, ..zeilen) = table(
  columns: spalten,
  stroke: (x, y) => spaltenlinie(x) + if y > 0 { (top: 0.4pt + luma(150)) },
  inset: (x: 0.8mm, y: hoehe),
  align: (left + horizon, left + horizon, right + horizon),
  ..zeilen
    .pos()
    .filter(z => not (nur-ga and z.nur-ea))
    .map(z => (
      [#z.aufgabe#if z.nur-ea [ #ea]],
      frei(z.befehl),
      frei(z.ergebnis),
    ))
    .flatten(),
)

// ---------------------------------------------------------------------------
// Grundlagen
// ---------------------------------------------------------------------------

#let pruefung = cell(title: [Vor der Prüfung])[
  + Flugmodus einschalten, WLAN und Bluetooth prüfen.
  + GeoGebra Suite öffnen, *Prüfungsmodus* starten und das eigene *Bundesland* wählen.
  + Der *grüne Rand* zeigt, dass der Prüfungsmodus läuft.
]

#let rechner = cell(title: [Welcher Rechner?])[
  - #def[Grafik][Graphen, Schnittpunkte, Extrempunkte ablesen]
  - #def[CAS][exakte Werte, Parameter, Vektoren]
  - #def[Wahrscheinlichkeit][Verteilung wählen, Grenzen ziehen]
  - #def[3D][im Prüfungsmodus Niedersachsen *gesperrt*]
]

#let eingabe = cell(title: [Richtig eingeben])[
  - #def[Dezimalzahl][Punkt, kein Komma: `0.25`]
  - #def[Mal][immer schreiben: `a*x`, sonst wird `ax` ein neuer Name]
  - #def[Zuweisen][im CAS mit `:=`, etwa `f(x):=x^2`]
  - #def[Punkt oder Vektor][`A=(1,2,3)`, `v=(1,2,3)`]
]

#let dokumentieren = cell(title: [Richtig dokumentieren])[
  Der Befehl allein reicht nicht. Zum Lösungsweg gehören:
  + *Ansatz* in mathematischer Schreibweise
  + *Befehl* mit Ergebnis: „GeoGebra: `Löse(f(x)=0)` liefert …“
  + *Antwort* im Sachzusammenhang, sinnvoll gerundet
]

// ---------------------------------------------------------------------------
// Analysis
// ---------------------------------------------------------------------------

#let beispiel-analysis = cell(title: [Beispiel für alle Zeilen])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    [
      `f(x)=x^3-6x^2+9x`

      `g(x)=x`

      Schnittpunkte: $(0|0)$, $(2|2)$, $(4|4)$
    ],
    canvas(length: 1mm, {
      import draw: *
      let (sx, sy) = (9, 3.6)
      let f(x) = x * x * x - 6 * x * x + 9 * x
      let pt(x, y) = (x * sx, y * sy)
      let xs = range(0, 81).map(i => i / 20)
      line(..xs.map(x => pt(x, f(x))), ..xs.rev().map(x => pt(x, x)), close: true, fill: orange.lighten(70%), stroke: none)
      line(pt(-0.3, 0), pt(4.8, 0), mark: (end: "stealth", fill: black, scale: 0.35), stroke: 0.5pt)
      line(pt(0, -0.8), pt(0, 5.4), mark: (end: "stealth", fill: black, scale: 0.35), stroke: 0.5pt)
      line(..range(-1, 85).map(i => pt(i / 20, f(i / 20))), stroke: 1pt + blue)
      line(pt(-0.3, -0.3), pt(4.6, 4.6), stroke: 1pt + red)
      for (x, y, t, lage) in ((1, 4, [H], "south"), (3, 0, [T], "north"), (2, 2, [W], "west")) {
        circle(pt(x, y), radius: 0.6, fill: black, stroke: none)
        content(pt(x, y), anchor: lage, padding: 1, klein(t))
      }
      content(pt(4.25, 5.3), anchor: "south-west", padding: 0.3, klein(text(blue, $f$)))
      content(pt(4.6, 4.5), anchor: "north-west", padding: 0.3, klein(text(red, $g$)))
    }),
  )
]

#let untersuchen = cell(title: [Funktionen untersuchen])[
  #befehle(
    zeile([Nullstellen], `Löse(f(x)=0)`, [$x = 0$, $x = 3$]),
    zeile([Ableitungen], [`f'(x)`, `f''(x)`], [$3x^2 - 12x + 9$]),
    zeile([Steigung an einer Stelle], `f'(2)`, [$-3$]),
    zeile([mittlere Änderungsrate], `(f(3)-f(1))/(3-1)`, [$-2$]),
    zeile([Stellen mit Steigung $9$], `Löse(f'(x)=9)`, [$x = 0$, $x = 4$]),
    zeile([Hoch- und Tiefpunkte], `Extremum(f)`, [$(1|4)$, $(3|0)$]),
    zeile([dasselbe im Intervall], `Extremum(f,0,5)`, [für alle Funktionen]),
    zeile([Wendepunkte], `Wendepunkt(f)`, [$(2|2)$]),
    zeile([Tangente bei $x = 2$], `Tangente(2,f)`, [$y = -3x + 8$]),
    zeile([Schnittpunkte], `Schnittpunkt(f,g)`, [siehe Bild]),
    zeile([Globalverhalten], `Grenzwert(f(x),∞)`, [$infinity$]),
  )
]

#let integrieren = cell(title: [Integrale und Flächen])[
  #befehle(
    zeile([Stammfunktion], `Integral(f)`, [$1/4 x^4 - 2x^3 + 9/2 x^2$]),
    zeile([Integral von $0$ bis $3$], `Integral(f,0,3)`, [$6","75$]),
    zeile([Fläche zur $x$-Achse], `Integral(abs(f),0,3)`, [$6","75$]),
    zeile([Fläche zwischen $f$ und $g$], `Integral(abs(f-g),0,4)`, [$8$]),
    zeile([Mittelwert auf $[0; 3]$], `Integral(f,0,3)/3`, [$2","25$]),
    zeile([Rotationskörper], `π*Integral(f^2,0,3)`, [$approx 65","4$], nur-ea: true),
  )
  #note[Ohne `abs` heben sich Flächen auf: `Integral(f-g,0,4)` liefert $0$.]
]

#let bestimmen = cell(title: [Funktion aus Bedingungen bestimmen (CAS)])[
  `p(x):=a*x^3+b*x^2+c*x+d`

  #blank[`Löse({p(0)=0,p(1)=4,p'(1)=0,p'(3)=0},{a,b,c,d})`] \
  liefert #blank[$a = 1$, $b = -6$, $c = 9$, $d = 0$], also wieder $f$.

  #def[Messwerte][#blank[`TrendPoly({A,B,C,D},2)`, `TrendExp({A,B,C,D})`]]
]

#let schar = cell(title: [Funktionenschar (CAS)])[
  `h(x):=x^3-3*a*x`. Man gibt an, nach welcher Variablen gelöst wird:\
  #blank[`Löse(h'(x)=0,x)`] liefert #blank[#box[$x = -sqrt(a)$], #box[$x = sqrt(a)$]] (für $a > 0$).
]

// ---------------------------------------------------------------------------
// Analytische Geometrie
// ---------------------------------------------------------------------------

#let beispiel-geometrie = cell(title: [Beispiel für alle Zeilen])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    [
      `O=(0,0,0)`, `A=(2,0,0)`,\
      `B=(0,3,0)`, `C=(0,0,6)`

      `u=Vektor(A,B)`, `v=Vektor(A,C)`

      `a=(1,1,1)`, `b=(1,0,0)`\
      `g(r)=O+r*a`, `h(s)=(0,1,1)+s*b`\
      `E(p,q)=A+p*u+q*v`
    ],
    canvas(length: 3.9mm, {
      import draw: *
      let raum(x1, x2, x3) = (x2 - 0.45 * x1, x3 - 0.45 * x1)
      let (o, a, b, c) = ((0, 0), raum(2, 0, 0), raum(0, 3, 0), raum(0, 0, 6))
      for (e, t, lage) in ((raum(3.6, 0, 0), $x_1$, "north"), (raum(0, 4.4, 0), $x_2$, "west"), (raum(0, 0, 7), $x_3$, "west")) {
        line(o, e, mark: (end: "stealth", fill: black, scale: 0.35), stroke: 0.5pt)
        content(e, anchor: lage, padding: 0.12, klein(t))
      }
      line(a, b, c, close: true, fill: (if "sw" in sys.inputs { luma(200) } else { rgb("#FBBF24") }).transparentize(55%), stroke: 0.8pt + rgb("#92600A"))
      line(raum(-0.5, -0.5, -0.5), raum(4.5, 4.5, 4.5), stroke: 1pt)
      circle(raum(1, 1, 1), radius: 0.16, fill: purple, stroke: none)
      content(raum(1, 1, 1), anchor: "south-east", padding: 0.12, klein(text(purple)[S]))
      content(raum(4.5, 4.5, 4.5), anchor: "west", padding: 0.12, klein($g$))
      content(a, anchor: "east", padding: 0.15, klein[A])
      content(b, anchor: "north-west", padding: 0.1, klein[B])
      content(c, anchor: "east", padding: 0.15, klein[C])
    }),
  )
]

#let vektoren = cell(title: [Punkte und Vektoren (CAS)])[
  #befehle(
    spalten: (35%, 1fr, auto),
    hoehe: if nur-ga { 1.9mm } else { 1.2mm },
    zeile([Vektor $arrow("AB")$], `u=Vektor(A,B)`, [$(-2|3|0)$]),
    zeile([Länge eines Vektors], `|u|`, [$sqrt(13) approx 3","61$]),
    zeile([Mittelpunkt von A und B], `(A+B)/2`, [$(1|1","5|0)$]),
    zeile([Skalarprodukt], `Skalarprodukt(u,v)`, [$4$]),
    zeile([Winkel zweier Vektoren], `acosg(u*v/(|u|*|v|))`, [$79","9 degree$]),
    // Im Leistungskurs geht beides kürzer über das Kreuzprodukt
    ..if nur-ga {
      (
        zeile([Dreiecksfläche ABC], `|u|*|v|*sin(79.9°)/2`, [$approx 11","2$]),
        zeile([Sind $arrow(u)$ und $arrow(v)$ parallel?], `Löse(u=k*v,k)`, [nein, `{}`]),
      )
    },
    zeile([Kreuzprodukt], `n=Kreuzprodukt(u,v)`, [$(18|12|6)$], nur-ea: true),
    zeile([Dreiecksfläche ABC], `|n|/2`, [$approx 11","2$], nur-ea: true),
    zeile([Pyramide OABC], `|A*Kreuzprodukt(B,C)|/6`, [$6$], nur-ea: true),
  )
]

#let geraden = cell(title: [Geraden (CAS)])[
  #befehle(
    spalten: (35%, 1fr, auto),
    hoehe: if nur-ga { 1.9mm } else { 1.2mm },
    ..if nur-ga { (zeile([Punkt zu $r = 2$], `g(2)`, [$(2|2|2)$]),) },
    zeile([Liegt $(3|3|3)$ auf $g$?], `Löse(g(r)=(3,3,3),r)`, [ja, $r = 3$]),
    zeile([Schnitt von $g$ und $h$], `Löse(g(r)=h(s),{r,s})`, [$r = 1$, $s = 1$]),
    zeile([Schnittpunkt dazu], `g(1)`, [$(1|1|1)$]),
    zeile([Winkel von $g$ und $h$], `acosg(|a*b|/(|a|*|b|))`, [$54","7 degree$]),
    zeile([Lotfußpunkt von C auf $g$], `Löse((g(r)-C)*a=0,r)`, [$r = 2$], nur-ea: true),
    zeile([Abstand von C und $g$], `Abstand(C,g(2))`, [$sqrt(24) approx 4","90$], nur-ea: true),
  )
  #note[`{}` heißt *keine Lösung*: kein gemeinsamer Punkt.]
]

#let ebenen = cell(title: [Ebenen (CAS)])[
  #befehle(
    spalten: (35%, 1fr, auto),
    hoehe: if nur-ga { 1.9mm } else { 1.2mm },
    zeile([Liegt $(1|1|1)$ in $E$?], `Löse(E(p,q)=(1,1,1),{p,q})`, [ja, $p = 1/3$, $q = 1/6$]),
    zeile([Koordinatenform], [`n*A` als rechte Seite], [$18x + 12y + 6z = 36$], nur-ea: true),
    zeile([Schnitt von $g$ und $E$], [`Löse(n*g(r)=36,r)`, dann `g(1)`], [$r = 1$, $(1|1|1)$], nur-ea: true),
    zeile([Winkel von $g$ und $E$], `asing(|n*a|/(|n|*|a|))`, [$67","8 degree$], nur-ea: true),
    zeile([Abstand von O und $E$], `Abstand(O,3x+2y+z=6)`, [$approx 1","60$], nur-ea: true),
    zeile([Schnitt zweier Ebenen], `Löse({3x+2y+z=6,x+y+z=3},{x,y,z})`, [$x = z$, $y = 3 - 2z$], nur-ea: true),
  )
]

#let grafikrechner = cell(title: [Kürzer im Grafikrechner])[
  #set par(justify: false)
  Das CAS kennt diese Befehle nicht. Gerade hier eingeben als #box[`g: X=O+r*a`].
  #befehle(
    spalten: (35%, 1fr, auto),
    hoehe: if nur-ga { 1.9mm } else { 1.2mm },
    zeile([Schnitt zweier Geraden], `Schnittpunkt(g,h)`, [$(1|1|1)$]),
    zeile([Winkel zweier Vektoren], `Winkel(u,v)`, [$79","9 degree$]),
    zeile([Punkte auf einer Geraden?], `LiegenAufGerade(A,B,C)`, [false]),
  )
  #note[Ist der Winkel zweier Richtungsvektoren größer als $90 degree$, ist der Schnittwinkel #box[$180 degree - alpha$].#if not nur-ga [ `Winkel(a,n)` misst zur *Normalen*, der Winkel zur Ebene ist #box[$90 degree - alpha$].]]
]

// ---------------------------------------------------------------------------
// Stochastik
// ---------------------------------------------------------------------------

#let beispiel-stochastik = cell(title: [Beispiel für alle Zeilen])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    [
      #set par(justify: false)
      #set text(hyphenate: false)
      $X$ ist binomialverteilt mit $n = 50$ und $p = 0","3$. #if not nur-ga [$Y$ ist normalverteilt mit $mu = 180$ und $sigma = 8$.]

      Gefärbt: $P(9 <= X <= 21)$
    ],
    canvas(length: 1mm, {
      import draw: *
      for k in range(4, 27) {
        let w = calc.binom(50, k) * calc.pow(0.3, k) * calc.pow(0.7, 50 - k)
        let farbe = if k >= 9 and k <= 21 { blue.lighten(35%) } else { luma(200) }
        rect((k * 2, 0), (k * 2 + 2, w * 135), fill: farbe, stroke: 0.3pt)
      }
      line((7, 0), (55, 0), stroke: 0.5pt)
      for k in (9, 15, 21) { content((k * 2 + 1, -0.6), anchor: "north", klein(str(k))) }
    }),
  )
]

#let binomial = cell(title: [Binomialverteilung])[
  #befehle(
    zeile([genau $15$], `Binomial(50,0.3,15..15)`, [$0","122$]),
    zeile([höchstens $15$], `Binomial(50,0.3,0..15)`, [$0","569$]),
    zeile([mindestens $18$], `Binomial(50,0.3,18..50)`, [$0","218$]),
    zeile([von $9$ bis $21$], `Binomial(50,0.3,9..21)`, [$0","957$]),
    zeile([$binom(10, 3)$ und $5!$], [`nCr(10,3)`, `5!`], [$120$, $120$]),
  )
  #note[Die Grenzen *gehören dazu*. Statt „mehr als $17$“ also `18..50` eingeben.]
]

#let gesucht = cell(title: [n oder p gesucht])[
  Wie viele Versuche braucht man, damit #box[$P(X >= 3) >= 0","95$] gilt?

  #blank[`Löse(1-Binomial(x,0.3,0..2)=0.95,x)`] liefert #blank[$x approx 18","7$, also $n = 19$.]

  Welches $p$ gehört zu #box[$P(X >= 1) = 0","9$] bei $n = 50$?

  #blank[`Löse(Binomial(50,x,1..50)=0.9,x,0<x<1)`] liefert #blank[$p approx 0","045$.]

  #note[Eine Variable im Bereich wie `3..x` kann `Löse` nicht verarbeiten. Dann hilft das *Gegenereignis*.]
]

#let kennwerte = cell(title: [Erwartungswert und Standardabweichung])[
  Werte und Wahrscheinlichkeiten (oder Häufigkeiten) als Listen eingeben:\
  #blank[`w={2,1,-1}`] und #blank[`q={1/6,1/6,4/6}`]
  #befehle(
    zeile([$mu$ oder $overline(x)$], `Mittelwert(w,q)`, [$approx -0","17$]),
    zeile([$sigma$ oder $s$], `Standardabweichung(w,q)`, [$approx 1","21$]),
  )
]

#let normal = cell(title: [Normalverteilung und Konfidenzintervall #ea])[
  #befehle(
    spalten: (1fr, auto, auto),
    zeile([$P(170 <= Y <= 190)$], `Normal(180,8,170,190)`, [$0","789$]),
    zeile([$P(Y >= 190)$], `Normal(180,8,190,∞)`, [$0","106$]),
    zeile([Grenze: $P(Y <= b) = 0","9$], `Löse(Normal(180,8,-∞,b)=0.9)`, [$190","3$]),
    zeile([$mu$ mit $P(Y <= 190) = 0","9$], `Löse(Normal(x,8,-∞,190)=0.9)`, [$179","7$]),
    zeile([$h = 0","4$, $n = 200$, $95%$], `GaußAnteilSchätzer(0.4,200,0.95)`, [$[0","332; 0","468]$]),
  )
]

#let simulation = cell(title: [Prognoseintervall mit Schieberegler])[
  #blank[`k=Schieberegler(0,50,1)`] und dazu #blank[`Binomial(50,0.3,15-k..15+k)`]

  $k$ vergrößern, bis der Wert zum ersten Mal mindestens $0","95$ ist. Hier ist #blank[$k = 6$, also $[9; 21]$].
]

#let wrechner = cell(title: [Ohne Befehl: der Wahrscheinlichkeitsrechner])[
  + Verteilung wählen und #if nur-ga [$n$ und $p$] else [$n$, $p$ oder $mu$, $sigma$] eintragen.
  + Art des Bereichs wählen: links, zwischen oder rechts.
  + Grenzen eintragen und die Wahrscheinlichkeit ablesen.
  Ist $n$ oder $p$ gesucht, verändert man den Wert, bis die Wahrscheinlichkeit passt.
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: if nur-ga { "GeoGebra im Abitur – Grundkurs" } else { "GeoGebra im Abitur" },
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
#show raw: set text(font: "DejaVu Sans Mono", size: 1.1em)

#below(ratios: (3.5cm, 1fr))[
  #topic(title: "Vorbereiten und dokumentieren")[
    #cell-columns(ratios: (1fr, 1fr, 1.12fr, 1fr), pruefung, rechner, eingabe, dokumentieren)
  ]
][
  #beside(ratios: (1fr, 1fr, 1.04fr))[
    #topic(title: "Analysis")[
      #cell-rows(ratios: (auto, 1.6fr, 1.1fr, 0.85fr, auto), beispiel-analysis, untersuchen, integrieren, bestimmen, schar)
    ]
  ][
    #topic(title: "Analytische Geometrie")[
      #cell-rows(ratios: if nur-ga { (auto, 1.15fr, 1fr, auto, auto) } else { (auto, auto, auto, 1fr, auto) }, beispiel-geometrie, vektoren, geraden, ebenen, grafikrechner)
    ]
  ][
    #topic(title: "Stochastik")[
      #cell-rows(ratios: (auto, auto, auto, 1fr, auto, auto) + if nur-ga { () } else { (auto,) }, beispiel-stochastik, wrechner, binomial, gesucht, simulation, kennwerte, ..if nur-ga { () } else { (normal,) })
    ]
  ]
]
