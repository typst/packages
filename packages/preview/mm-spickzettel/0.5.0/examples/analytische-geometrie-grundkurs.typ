// Beispiel: Advanced Organizer „Analytische Geometrie – Grundkurs“ auf A3 quer,
// grundlegendes Anforderungsniveau nach dem Kerncurriculum Niedersachsen 2018.
//
// Gegenüber analytische-geometrie.typ (Leistungskurs) fehlen Normalen- und
// Koordinatenform, Lagebeziehungen mit Ebenen und Abstände zu Geraden und Ebenen.
// Den Platz nutzen durchgerechnete Beispiele und Bilder.
//
//   typst compile analytische-geometrie-grundkurs.typ                          voll
//   typst compile --input variante=luecken analytische-geometrie-grundkurs.typ  Lücken (blank)
//   typst compile --input variante=leer analytische-geometrie-grundkurs.typ     leer (visible: false)
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *
#import "analytische-geometrie.typ": winkel-projektion-content

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

#set text(lang: "de")

#let gruen = green.darken(25%)
#let klein(body) = text(8pt, body)

// Schmale Textspalten neben einem Bild: linksbündig und ohne Silbentrennung
#let flatter(body) = {
  set par(justify: false)
  set text(hyphenate: false)
  body
}
#let pfeil = (end: "straight")
#let achse = (end: "stealth", fill: black, scale: 0.4)

// Schrägbild: die x₁-Achse zeigt nach vorn und ist verkürzt
#let raum(x1, x2, x3) = (x2 - 0.38 * x1, x3 - 0.38 * x1)
#let achsen(a, b, c) = {
  import draw: *
  for (ende, name, lage) in ((raum(a, 0, 0), $x_1$, "north-east"), (raum(0, b, 0), $x_2$, "north-west"), (raum(0, 0, c), $x_3$, "south-west")) {
    line((0, 0), ende, mark: achse, stroke: 0.5pt)
    content(ende, anchor: lage, padding: 0.04, klein(name))
  }
}
#let punkt(p, name, lage: "south-west", farbe: black) = {
  import draw: *
  circle(p, radius: 1.6pt, fill: farbe, stroke: none)
  content(p, anchor: lage, padding: 0.1, klein(text(farbe, name)))
}

// ---------------------------------------------------------------------------
// Punkte und Vektoren
// ---------------------------------------------------------------------------

#let punkte = cell(title: [Punkte im Raum])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      $upright(P)(3|4|2)$ erreicht man vom Ursprung $upright(O)$ aus so: #blank[$3$ nach vorn, $4$ nach rechts, $2$ nach oben.]

      #blank(block: true)[Im Schrägbild sieht man einem Punkt seine Koordinaten *nicht eindeutig* an. Dafür braucht man den Weg über die #box[$x_1 x_2$-Ebene].]
    ],
    canvas(length: 6.2mm, {
      import draw: *
      achsen(4.4, 5, 3.2)
      line((0, 0), raum(3, 0, 0), stroke: 1.2pt + red)
      line(raum(3, 0, 0), raum(3, 4, 0), stroke: 1.2pt + blue)
      line(raum(3, 4, 0), raum(3, 4, 2), stroke: 1.2pt + gruen)
      content(raum(1.3, 0, 0), anchor: "south-east", padding: 0.08, klein(text(red)[$3$]))
      content(raum(3, 2, 0), anchor: "north", padding: 0.12, klein(text(blue)[$4$]))
      content(raum(3, 4, 1), anchor: "west", padding: 0.12, klein(text(gruen)[$2$]))
      punkt(raum(3, 4, 2), $upright(P)$)
    }),
  )
]

#let vektoren = cell(title: [Vektoren])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      #blank(block: true)[Ein Vektor beschreibt eine *Verschiebung*. Alle Pfeile mit gleicher Länge und Richtung stellen denselben Vektor dar.]

      #blank(block: true)[Der *Ortsvektor* $arrow(a) = arrow("OA")$ führt vom Ursprung zum Punkt $upright(A)$.]

      #def[Ende minus Anfang][#blank[$arrow("AB") = arrow(b) - arrow(a)$]]
    ],
    canvas(length: 7.2mm, {
      import draw: *
      line((0, 0), (0.6, 2.6), mark: pfeil, stroke: 1pt + blue)
      line((0, 0), (3.8, 1.4), mark: pfeil, stroke: 1pt + blue)
      line((0.6, 2.6), (3.8, 1.4), mark: pfeil, stroke: 1.2pt + red)
      content((0.1, 1.5), anchor: "east", klein(text(blue, $arrow(a)$)))
      content((2.2, 0.55), anchor: "north", klein(text(blue, $arrow(b)$)))
      content((2.3, 2.2), anchor: "south", padding: 0.05, klein(text(red, $arrow(b) - arrow(a)$)))
      punkt((0, 0), $upright(O)$, lage: "north")
      punkt((0.6, 2.6), $upright(A)$, lage: "south")
      punkt((3.8, 1.4), $upright(B)$, lage: "west")
    }),
  )
]

#let addition = cell(title: [Addieren])[
  #blank(block: true)[Zwei Verschiebungen *hintereinander* ausführen. Man rechnet in jeder Zeile einzeln:]
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    [$vec(2, 1, 0) + vec(1, -3, 4) = #blank[$vec(3, -2, 4)$]$],
    canvas(length: 7.2mm, {
      import draw: *
      line((0, 0), (1, 1.6), mark: pfeil, stroke: 1pt + red)
      line((1, 1.6), (3.6, 1), mark: pfeil, stroke: 1pt + blue)
      line((0, 0), (3.6, 1), mark: pfeil, stroke: 1.2pt)
      content((0.4, 1), anchor: "south-east", klein(text(red, $arrow(a)$)))
      content((2.4, 1.4), anchor: "south", padding: 0.05, klein(text(blue, $arrow(b)$)))
      content((2, 0.45), anchor: "north", padding: 0.05, klein($arrow(a) + arrow(b)$))
    }),
  )
]

#let vielfache = cell(title: [Vielfache und Kollinearität])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      #blank(block: true)[$r dot arrow(a)$ *streckt* den Vektor, für $r < 0$ kehrt sich die Richtung um. $-arrow(a)$ heißt *Gegenvektor*.]

      #def[Kollinear][#blank[Ein Vektor ist ein Vielfaches des anderen, die Pfeile sind also parallel.] #box[$vec(2, -4, 6) = 2 dot vec(1, -2, 3)$]]
    ],
    canvas(length: 7.2mm, {
      import draw: *
      for (i, (r, farbe, t)) in ((1, black, $arrow(a)$), (2, blue, $2 arrow(a)$), (0.5, gruen, $1/2 arrow(a)$), (-1, red, $-arrow(a)$)).enumerate() {
        let start = if r < 0 { (1.5, -i) } else { (0, -i) }
        line(start, (rel: (1.5 * r, 0.45 * r)), mark: pfeil, stroke: 1.1pt + farbe)
        content((if r == 2 { 3.1 } else { 1.7 }, -i + 0.35), anchor: "west", klein(text(farbe, t)))
      }
    }),
  )
]

#let laenge = cell(title: [Länge und Abstand zweier Punkte])[
  #blank(block: true)[$ abs(arrow(v)) = sqrt(v_1^2 + v_2^2 + v_3^2) $]

  Der *Abstand* von $upright(A)$ und $upright(B)$ ist die Länge von $arrow("AB")$. 

  #example[$upright(A)(1|2|3)$, $upright(B)(3|5|9)$:]
  $ arrow("AB") = vec(2, 3, 6), quad abs(arrow("AB")) = #blank[$sqrt(4 + 9 + 36) = 7$] $
]

#let mittelpunkt = cell(title: [Mittelpunkt und vierter Eckpunkt])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      #def[Mitte von $overline("AB")$][#blank[#box[$arrow(m) = 1/2 dot (arrow(a) + arrow(b))$]]]

      #def[Parallelogramm ABCD][Gegenüberliegende Seiten sind gleiche Vektoren: #blank[#box[$arrow("AD") = arrow("BC")$]], also #blank[#box[$arrow(d) = arrow(a) + arrow("BC")$.]]]
    ],
    canvas(length: 7.2mm, {
      import draw: *
      let (a, b, c, d) = ((0, 0), (3, 0.3), (3.9, 2.3), (0.9, 2))
      line(a, b, c, d, close: true, fill: blue.lighten(85%), stroke: 0.6pt)
      line(b, c, mark: pfeil, stroke: 1.2pt + red)
      line(a, d, mark: pfeil, stroke: 1.2pt + red)
      punkt(a, $upright(A)$, lage: "north")
      punkt(b, $upright(B)$, lage: "north")
      punkt(c, $upright(C)$, lage: "south")
      punkt(d, $upright(D)$, lage: "south")
      punkt((1.5, 0.15), $upright(M)$, lage: "south", farbe: blue)
    }),
  )
]

// ---------------------------------------------------------------------------
// Geraden
// ---------------------------------------------------------------------------

#let gerade = cell(title: [Parametergleichung einer Geraden])[
  #blank(block: true)[$ g: arrow(x) = arrow(a) + r dot arrow(v), quad r in RR $]
  #align(center, canvas(length: 9.5mm, {
    import draw: *
    let p(r) = (3 + r * 1.9, 1.7 + r * 0.55)
    line(p(-1.5), p(2.6), stroke: 0.7pt)
    line((0.4, 0), p(0), mark: pfeil, stroke: 1.1pt + blue)
    line(p(0), p(1), mark: pfeil, stroke: 1.4pt + red)
    content((1.8, 0.7), anchor: "north-west", klein(text(blue, $arrow(a)$)))
    content(p(0.55), anchor: "north-west", padding: 0.06, klein(text(red, $arrow(v)$)))
    for (r, t) in ((-1, $r = -1$), (0, $r = 0$), (1, $r = 1$), (2, $r = 2$)) {
      circle(p(r), radius: 1.6pt, fill: black, stroke: none)
      content(p(r), anchor: "south", padding: 0.13, klein(t))
    }
    content((0.4, 0), anchor: "east", padding: 0.1, klein($upright(O)$))
    content(p(2.6), anchor: "west", padding: 0.06, klein($g$))
  }))

  #blank(block: true)[Der #hl(blue)[Stützvektor] $arrow(a)$ führt auf die Gerade, der #hl(red)[Richtungsvektor] $arrow(v)$ gibt die Richtung an. Zu *jedem* $r$ gehört genau ein Punkt.]

  #def[Durch A und B][#blank[$arrow(x) = arrow(a) + r dot arrow("AB")$. Für $0 <= r <= 1$ erhält man genau die *Strecke* $overline("AB")$.]]
]

#let punktprobe = cell(title: [Punktprobe])[
  Liegt $upright(P)(4|6|2)$ auf $g: arrow(x) = vec(1, 0, 2) + r dot vec(1, 2, 0)$?
  #blank(block: true)[$ 4 &= 1 + r quad &&=> r = 3\ 6 &= 0 + 2r &&=> r = 3\ 2 &= 2 + 0r &&"wahr für jedes" r $]

  #blank(block: true)[Alle Zeilen passen zu $r = 3$, also liegt $upright(P)$ auf $g$. Bei verschiedenen Werten oder einem *Widerspruch* läge er nicht darauf.]
]

#let lage = cell(title: [Lagebeziehung von Geraden])[
  #blank(block: true)[Zwei Fragen entscheiden: Sind die Richtungsvektoren *kollinear*? Haben $g$ und $h$ einen *gemeinsamen Punkt*?]
  #let bild(art) = canvas(length: 11mm, {
    import draw: *
    let g = 1.1pt + blue
    let h = 1.1pt + red
    if art == "identisch" {
      line((0, 0), (2.4, 0.9), stroke: g)
      line((0, 0), (2.4, 0.9), stroke: (paint: red, thickness: 1.1pt, dash: "dashed"))
      content((1.4, 0.4), anchor: "north-west", klein[#text(blue, $g$) $=$ #text(red, $h$)])
    } else if art == "parallel" {
      line((0, 0), (2.4, 0.9), stroke: g)
      line((0, 0.5), (2.4, 1.4), stroke: h)
      content((1.4, 0.4), anchor: "north-west", klein(text(blue, $g$)))
      content((1, 1), anchor: "south-east", klein(text(red, $h$)))
    } else if art == "schnitt" {
      line((0, 0), (2.4, 1), stroke: g)
      line((0, 1), (2.4, 0), stroke: h)
      circle((1.2, 0.5), radius: 0.06, fill: white, stroke: 0.8pt)
      content((1.2, 0.4), anchor: "north", padding: 0.05, klein($upright(S)$))
      content((0.5, 0.15), anchor: "north-west", klein(text(blue, $g$)))
      content((0.5, 0.85), anchor: "south-west", klein(text(red, $h$)))
    } else {
      line((0, 0), (2.4, 1), stroke: g)
      line((0, 1), (1.02, 0.575), stroke: h)
      line((1.38, 0.425), (2.4, 0), stroke: h)
      content((0.5, 0.15), anchor: "north-west", klein(text(blue, $g$)))
      content((0.5, 0.85), anchor: "south-west", klein(text(red, $h$)))
    }
  })
  #let fall(art, name) = grid(row-gutter: 2mm, align: center, bild(art), blank[*#name*])
  #table(
    columns: (auto, 1fr, 1fr),
    stroke: 0.5pt,
    inset: 2mm,
    align: center + horizon,
    [], [gemeinsamer Punkt], [kein gemeinsamer Punkt],
    [kollinear], fall("identisch", [identisch]), fall("parallel", [parallel und verschieden]),
    [nicht\ kollinear], fall("schnitt", [schneiden sich in S]), fall("windschief", [windschief]),
  )
]

#let schnittpunkt = cell(title: [Beispiel: Schnittpunkt berechnen])[
  $g: arrow(x) = vec(1, 0, 2) + r dot vec(1, 2, 0)$ und $h: arrow(x) = vec(3, 1, 1) + s dot vec(0, 3, 1)$
  + #blank[Die Richtungsvektoren sind *nicht kollinear*.]
  + Gleichsetzen: #blank[#box[$1 + r = 3$,] #box[$2r = 1 + 3s$,] #box[$2 = 1 + s$]]
  + #blank[Aus der ersten und dritten Zeile folgt $r = 2$, $s = 1$.]
  + #blank[*Probe* in der zweiten Zeile: $4 = 4$, wahr.]
  + #blank[Einsetzen von $r = 2$ in $g$ liefert $upright(S)(3|4|2)$.]

  Wäre die Probe falsch, wären $g$ und $h$ *windschief*.
]

#let bewegung = cell(title: [Geraden als Flugbahnen])[
  Ein Flugzeug startet in $upright(A)(2|1|0)$ (Angaben in km, $t$ in Minuten): $arrow(x) = vec(2, 1, 0) + t dot vec(2, 3, 6)$
  - #blank[Position nach $2$ Minuten: $(6|7|12)$]
  - #blank[Geschwindigkeit: $abs(arrow(v)) = 7$ km pro Minute]
  #note[Schneiden sich zwei Bahnen, stoßen die Flugzeuge nur zusammen, wenn sie zur *gleichen Zeit* im Schnittpunkt sind.]
]

// ---------------------------------------------------------------------------
// Skalarprodukt und Winkel
// ---------------------------------------------------------------------------

#let skalarprodukt = cell(title: [Skalarprodukt und Orthogonalität])[
  #blank(block: true)[$ arrow(a) dot arrow(b) = a_1 b_1 + a_2 b_2 + a_3 b_3 $]

  Das Ergebnis ist eine *Zahl*, kein Vektor.

  #def[Orthogonal][#blank[$arrow(a)$ und $arrow(b)$ stehen genau dann senkrecht aufeinander, wenn $arrow(a) dot arrow(b) = 0$ ist.]]

  #example[$vec(1, 2, 2) dot vec(2, 1, -2) = 2 + 2 - 4 = 0$]
]

#let winkel = cell(title: [Winkel berechnen])[
  #example[$arrow(a) = vec(1, 2, 2)$, $arrow(b) = vec(0, 3, 4)$:]
  $ cos(alpha) = #blank[$(0 + 6 + 8) / (3 dot 5) = 14/15$] quad => quad alpha approx #blank[$21,0 degree$] $
  - #def[Winkel im Dreieck bei A][#blank[$arrow("AB")$ und $arrow("AC")$ nehmen, beide zeigen *von A weg*.]]
  - #def[Schnittwinkel von Geraden][#blank[Winkel der Richtungsvektoren, höchstens $90 degree$, sonst rechnet man $180 degree - alpha$.]]
]

// ---------------------------------------------------------------------------
// Ebenen, Flächen und Körper
// ---------------------------------------------------------------------------

#let ebene = cell(title: [Parametergleichung einer Ebene])[
  #blank(block: true)[$ E: arrow(x) = arrow(p) + s dot arrow(u) + t dot arrow(v), quad s, t in RR $]
  #align(center, canvas(length: 10.5mm, {
    import draw: *
    let p(s, t) = (2.2 + s * 1.5 - t * 0.55, 2.3 - t * 0.75)
    line(p(-0.5, -0.5), p(3.1, -0.5), p(3.1, 2.4), p(-0.5, 2.4), close: true, fill: yellow.lighten(75%), stroke: 0.5pt)
    for s in (0, 1, 2) { line(p(s, 0), p(s, 2), stroke: 0.3pt + luma(140)) }
    for t in (0, 1, 2) { line(p(0, t), p(2, t), stroke: 0.3pt + luma(140)) }
    line((-0.6, 0.6), p(0, 0), mark: pfeil, stroke: 1.1pt + blue)
    line(p(0, 0), p(1, 0), mark: pfeil, stroke: 1.4pt + red)
    line(p(0, 0), p(0, 1), mark: pfeil, stroke: 1.4pt + red)
    line(p(0, 0), p(2, 1), mark: pfeil, stroke: 1.1pt + gruen)
    content((-0.6, 0.6), anchor: "north", padding: 0.1, klein($upright(O)$))
    content((0.7, 1.55), anchor: "south-east", klein(text(blue, $arrow(p)$)))
    content(p(0.6, 0), anchor: "south", padding: 0.06, klein(text(red, $arrow(u)$)))
    content(p(0, 0.75), anchor: "west", padding: 0.12, klein(text(red, $arrow(v)$)))
    content(p(2, 1), anchor: "west", padding: 0.1, klein(text(gruen, $2 arrow(u) + arrow(v)$)))
    content(p(2.9, 2.2), anchor: "south-east", klein($E$))
  }))

  #blank(block: true)[Die beiden #hl(red)[Spannvektoren] spannen ein *Gitter* auf. $s$ und $t$ sagen, wie viele Schritte man in jede Richtung geht. Sie dürfen *nicht kollinear* sein.]

  #def[Aus drei Punkten][#blank[#box[$arrow(x) = arrow(a) + s dot arrow("AB") + t dot arrow("AC")$]]]
]

#let festlegen = cell(title: [Wodurch ist eine Ebene festgelegt?])[
  - #blank[*drei Punkte*, die nicht auf einer Geraden liegen]
  - #blank[eine *Gerade* und ein *Punkt*, der nicht auf ihr liegt]
  - #blank[zwei *parallele*, verschiedene Geraden]
  - #blank[zwei Geraden, die sich *schneiden*]
  Als Spannvektoren nimmt man immer zwei Vektoren, die *in der Ebene* liegen und nicht kollinear sind.
]

#let figuren = cell(title: [Dreiecke und Vierecke untersuchen])[
  - #def[Gleichschenklig][#blank[zwei Seitenvektoren sind gleich *lang*]]
  - #def[Rechtwinklig][#blank[das Skalarprodukt zweier Seitenvektoren ist $0$]]
  - #def[Parallelogramm][#blank[$arrow("AB") = arrow("DC")$]]
  - #def[Rechteck][#blank[Parallelogramm mit einem *rechten Winkel*]]
  - #def[Raute][#blank[Parallelogramm mit vier *gleich langen* Seiten]]
  - #def[Quadrat][#blank[Rechteck und Raute zugleich]]
]

#let flaeche = cell(title: [Flächeninhalt])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      #blank(block: true)[$ A_"Dreieck" = 1/2 dot abs(arrow("AB")) dot abs(arrow("AC")) dot sin(alpha) $]
      Der Term $abs(arrow("AC")) dot sin(alpha)$ ist die *Höhe* $h$. Beim Parallelogramm fällt der Faktor $1/2$ weg.
    ],
    canvas(length: 7.2mm, {
      import draw: *
      let (a, b, c) = ((0, 0), (3.6, 0), (1.3, 2))
      line(a, b, c, close: true, fill: blue.lighten(85%), stroke: 0.8pt)
      line(c, (1.3, 0), stroke: (paint: red, thickness: 1pt, dash: "dashed"))
      content((1.35, 0.8), anchor: "west", padding: 0.08, klein(text(red, $h$)))
      arc((0.75, 0), start: 0deg, stop: 57deg, radius: 0.75, stroke: 0.6pt)
      content((0.5, 0.26), klein($alpha$))
      punkt(a, $upright(A)$, lage: "north")
      punkt(b, $upright(B)$, lage: "north")
      punkt(c, $upright(C)$, lage: "south")
    }),
  )
]

#let koerper = cell(title: [Rauminhalt])[
  #grid(
    columns: (1fr, auto),
    column-gutter: 3mm,
    align: horizon,
    flatter[
      #def[Prisma, Quader][#blank[$V = G dot h$]]

      #def[Pyramide][#blank[$V = 1/3 dot G dot h$]]

      #example[Quadratische Grundfläche in der #box[$x_1 x_2$-Ebene] mit Seitenlänge $4$, Spitze $upright(S)(2|2|6)$: Die Höhe ist die $x_3$-Koordinate $6$, also] #blank[#box[$V = 1/3 dot 16 dot 6 = 32$.]]
    ],
    canvas(length: 3.2mm, {
      import draw: *
      achsen(5.2, 5.6, 7)
      let (a, b, c, d, s) = (raum(0, 0, 0), raum(4, 0, 0), raum(4, 4, 0), raum(0, 4, 0), raum(2, 2, 6))
      line(a, b, c, d, close: true, fill: blue.lighten(80%), stroke: none)
      line(b, c, d, stroke: 0.9pt)
      line(b, a, d, stroke: (thickness: 0.6pt, dash: "dashed"))
      line(a, s, stroke: (thickness: 0.6pt, dash: "dashed"))
      for p in (b, c, d) { line(p, s, stroke: 0.9pt) }
      line(raum(2, 2, 0), s, stroke: (paint: red, thickness: 1pt, dash: "dashed"))
      content(raum(2, 2, 2.6), anchor: "west", padding: 0.12, klein(text(red, $h$)))
      punkt(s, $upright(S)$, lage: "south-west")
    }),
  )
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: "Analytische Geometrie – Grundkurs",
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

#below(ratios: (1.28fr, 1fr))[
  #beside(ratios: (1fr, 1.12fr))[
    #topic(title: "Punkte und Vektoren")[
      #cell-columns(ratios: (1fr, 1fr))[
        #cell-rows(ratios: (1fr, 1.05fr, 1fr), punkte, vektoren, laenge)
      ][
        #cell-rows(ratios: (0.9fr, 1.05fr, 1.05fr), addition, vielfache, mittelpunkt)
      ]
    ]
  ][
    #topic(title: "Geraden")[
      #cell-columns(ratios: (1fr, 1.35fr))[
        #cell-rows(ratios: (1.35fr, 1fr), gerade, punktprobe)
      ][
        #cell-rows(ratios: (1.3fr, 1fr), lage, schnittpunkt)
      ]
    ]
  ]
][
  #beside(ratios: (1.3fr, 1fr, 1.25fr))[
    #topic(title: "Skalarprodukt und Winkel")[
      #cell-columns(ratios: (1fr, 1.05fr))[
        #cell-rows(ratios: (1fr, 1.15fr), skalarprodukt, winkel)
      ][
        #cell-rows(ratios: (1.35fr, 1fr), winkel-projektion-content, bewegung)
      ]
    ]
  ][
    #topic(title: "Ebenen")[
      #cell-rows(ratios: (1.9fr, 1fr), ebene, festlegen)
    ]
  ][
    #topic(title: "Figuren und Körper")[
      #cell-rows(ratios: (0.92fr, 0.8fr, 1.25fr), figuren, flaeche, koerper)
    ]
  ]
]
