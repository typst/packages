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
      pad(y: 0.35 * (1cm * gs - einheit), canvas(
        length: einheit,
        {
          import draw: *
          line((0, 0), (2, 0.25), mark: ("end": "straight"), name: "vector-a", stroke: red)
          content("vector-a.mid", anchor: "south", padding: 0.1, text(red, $arrow(a)$))
          line((4, 0), (2.6, 0.5), mark: ("end": "straight"), name: "vector-p", stroke: blue)
          content("vector-p.mid", anchor: "south", padding: 0.1, text(blue, $arrow(p)$))
          mark("vector-p.start", "vector-p.end", symbol: "x")
          content("vector-p.start", anchor: "south-west", padding: 0.1, $upright(O)$)
          content("vector-p.end", anchor: "south-west", padding: 0.1, $upright(P)$)
          on-layer(
            -1,
            {
              circle("vector-p.end", radius: 2pt, fill: white, stroke: black)
            },
          )
        },
      ))
    }),
  )
]

#let vektoraddition-content = cell(title: "Vektoraddition")[
  #blank(block: true)[Ein Vektor $arrow(a)$ wird zu $arrow(b)$ addiert, indem man deren End- und Anfangspunkte verbindet. Das Ergebnis ist der Vektor $arrow(c)$, der vom Anfangspunkt von $arrow(a)$ zum Endpunkt von $arrow(b)$ zeigt.]
  #grid(
    columns: (1fr, 1.2cm),
  )[
    #blank(block: true)[Man rechnet:]

    #blank(block: true)[$vec(a_1, a_2, a_3)#h(0mm)+#h(0mm)vec(b_1, b_2, b_3)#h(0mm)=#h(0mm)vec(a_1 + b_1, a_2 + b_2, a_3 + b_3)$]
  ][
    // klein genug, um neben den Vektoren Platz zu haben
    #pad(
      left: -1.2mm,
      y: 1.503mm, // gleicht die kleinere Skizze aus
      canvas(
        length: 0.58cm,
        {
          import draw: *
          group({
            rotate(40deg)
            line((0, 0), (rel: (1, 2)), mark: (end: "straight"), stroke: red, name: "a")
            line((), (rel: (1, -0.5)), mark: (end: "straight"), stroke: blue, name: "b")
            line("a.start", "b.end", mark: (end: "straight"), stroke: black, name: "c")

            content("a.mid", anchor: "east", padding: 0.1, text(red, $arrow(a)$))
            content("b.mid", anchor: "south", padding: 0.1, text(blue, $arrow(b)$))
            content("c.mid", anchor: "west", padding: 0.2, $arrow(a) + arrow(b)$)
          })
        },
      ),
    )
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
            line((0, -0.25), (rel: (2 * 2, 0)), mark: (end: "straight"), stroke: (paint: blue, thickness: 1pt, dash: "solid"), name: "b")
            line((0, 0.75), (rel: (2, 0)), mark: (end: "straight"), stroke: red, name: "a")
            line((2.5, 0.5), (rel: (0.5 * 2, 0)), mark: (end: "straight"), stroke: (paint: black, thickness: 1pt, dash: "solid"), name: "c")
            line((0, 0.5), (rel: (2, 0)), mark: (start: "straight"), stroke: green, name: "g-a")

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
    canvas(
      length: 4mm,
      {
        import draw: *
        line((0, 0, 0), (3, 0, 0), mark: (end: "straight"))
        line((0, 0, 0), (0, 3, 0), mark: (end: "straight"))
        line((0, 0, 0), (0, 0, 3), mark: (end: "straight"))

        circle((-4, 4, 2), name: "a", radius: 2pt, fill: white, stroke: black)

        content((0, 0, 0), anchor: "north-west", padding: 0.1, text($upright(O)$))
        content("a.north-east", anchor: "south-east", padding: 0.3, text(black, $upright(A)$))

        line((0, 0, 0), "a.center", mark: (end: (symbol: "straight")), stroke: red, name: "o-a")
        content("o-a.mid", angle: (0, 0.8, 0), anchor: "north", padding: 0.3, text(9pt, red, [Stützvektor $arrow(a)$]))

        line((rel: (0, -0.08, 0), to: "a"), (rel: (4, 1.5, -2)), mark: (end: (symbol: "straight")), stroke: blue, name: "v")
        content("v.60%", angle: (0, 5.7, 0), anchor: "north", padding: 0.3, text(9pt, blue, par(leading: 0.5em, align(center, [Richtungs-\ vektor $arrow(v)$]))))

        let scale = 1.75

        line("a", (rel: (4 * scale, 1.5 * scale, -2 * scale)), mark: (end: (symbol: "straight")), stroke: green, name: "x")

        circle("x.end", radius: 2pt, fill: white, stroke: black)
        content("x.end", anchor: "south-east", padding: 0.3, text(black, $upright(X)$))

        line((0, 0, 0), "x.end", mark: (end: (symbol: "straight")), stroke: green, name: "x2")
        content("x.mid", angle: "x.end", anchor: "south", padding: 0.3, text(9pt, green, par(leading: 0.5em, align(center, [$r dot arrow(v)$]))))

        content("x2.mid", anchor: "west", padding: 0.3, text(9pt, green, par(leading: 0.5em, align(center, [$arrow("x") = arrow("a") + r dot arrow(v)$]))))

        on-layer(
          -2,
          {
            line(("x2.end", -2, "a"), ("a", -2, "x2.end"), name: "g")
          },
        )

        content("g.0.9", anchor: "north-west", padding: 0.2, $g$)
      },
    ),
  )
  #blank(block: true)[Durch einen Punkt $upright(A)$ und einen Vektor $arrow(v) eq.not arrow(0)$ (nicht der *Nullvektor*) ist eine Gerade bestimmt.
  Die Gerade $g$ kann wie folgt beschrieben werden:

  $g: arrow(x) &= arrow(a) + r dot arrow(v)\ &= vec(a_1, a_2, a_3) + r dot vec(v_1, v_2, v_3) #text([mit $r in RR$.])$

  Diese Vektorgleichung bezeichnet man als *Parametergleichung* der Geraden $g$ mit dem Parameter $r$.

  Den Vektor #text(red, $arrow(a)$) bezeichnet man als #hl(red)[Stützvektor] von $g$,\ den Vektor #text(blue, $arrow(v)$) als #hl(blue)[Richtungsvektor] von $g$.]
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
        line((-0.5, 1.75), (3, 3.5), stroke: red + 1pt)
        line((0, 0), (0, 2), stroke: blue, fill: blue, mark: (end: "straight"), name: "u-line")
        content("u-line.mid", anchor: "west", padding: 0.2, text(blue, $arrow(a)$))
        line((0, 2), (2, 3), stroke: red, fill: red, mark: (end: "straight"), name: "v-line")
        content("v-line.mid", anchor: "north-east", padding: 0.1, text(red, $arrow(v)$))
      },
    )
  ][
    #blank(block: true)[Geraden im $bb(R)^2$ können entweder in *Parameterform* mit Stütz- und
    Richtungsvektor (hier $arrow(upright(a))$ und $arrow(upright(v))$) $g: arrow(x) = arrow(a) + r dot arrow(v)$ oder
    als *Koordinatenform*, die auch Funktionsgleichung genannt wird, mit $y eq m x plus b$ dargestellt werden.]
  ]
]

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
    #canvas(
      length: 1.2cm,
      {
        import draw: *
        line((0, 0), (2, 1), stroke: blue, name: "g")
        content("g.mid", anchor: "north-west", padding: 0.1, [#text(blue, $g$) = #text(red, $h$)])
      },
    )
  ][
    #canvas(
      length: 1.2cm,
      {
        import draw: *
        line((0, 0), (2, 1), stroke: blue, name: "g")
        line((0, 0.5), (2, 1.5), stroke: red, name: "h")
        content("g.mid", anchor: "north-west", padding: 0.1, [#text(blue, $g$)])
        content("h.mid", anchor: "south-east", padding: 0.1, [#text(red, $h$)])
      },
    )
  ][
    #canvas(
      length: 1.2cm,
      {
        import draw: *

        line((0, 0), (2, 1), stroke: blue, name: "g")
        line((0, 1), (2, 0), stroke: red, name: "h")
        circle((1, 0.5), radius: 0.05, fill: white, name: "S")
        content("S", anchor: "north", padding: 0.2, $upright(S)$)

        content("g.0.2", anchor: "north-west", padding: 0.1, [#text(blue, $g$)])
        content("h.0.2", anchor: "south-west", padding: 0.1, [#text(red, $h$)])
      },
    )
  ][
    #canvas(
      length: 1.2cm,
      {
        import draw: *

        line((0, 0), (2, 1), stroke: blue, name: "g")
        line((0, 1), (a: (0, 1), number: 01, b: (2, 0)), stroke: red, name: "h")
        line((2, 0), (a: (0, 1), number: 1.2, b: (2, 0)), stroke: red, name: "h")


        content("g.0.2", anchor: "north-west", padding: 0.1, [#text(blue, $g$)])
        content("h.0.2", anchor: "south-west", padding: 0.1, [#text(red, $h$)])
      },
    )
  ]
]

// `spread: false`: der Inhalt hat ein Raster mit `1fr`-Zeilen und füllt die Zelle selbst
#let lagebeziehung-gerade-ebene-content = cell(title: "Lagebeziehung von Gerade und Ebene", spread: false)[
  #blank(block: true)[Gegeben sind die Gerade $g#h(0em): arrow(x_g) = arrow(a) + r dot arrow(v)$ und die Ebene $E#h(0em): arrow(x_E) = arrow(p) + s dot arrow(u) + t dot arrow(w)$ mit Normalenvektor $arrow(n)$.]
  #set par(leading: 0.75em)
  #grid(rows: 3 * (1fr,), inset: 0mm, column-gutter: 1em, columns: (auto, auto, 1fr), align: (x, _) => (center, right, left).at(x) + horizon)[
    #rotate(90deg, reflow: true)[$g parallel E$]
  ][
    #canvas(length: 1.15cm, {
      import draw: *
      line((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")
      line((0, 0.3, 0), (1, 0.3, 0), stroke: blue, name: "g")

      content("g.mid", anchor: "south", padding: 0.05, text(blue, $g$))
      content("E.90%", anchor: "east", padding: 0.2, $E$)
    })
  ][
    #blank(block: true)[//*Gerade parallel zur Ebene*\
    *Parameterform*: Gleichsetzen $arrow(x_g) = arrow(x_E)$ hat keine Lösung\
    *Koordinatenform*: Koordinaten von $g$ in $E$ einsetzen, hat keine Lösung für $r$\
    *Normalenform*: $arrow(v) dot arrow(n) = 0$ _und_ Punkt $upright(A)$ liegt nicht in $E$]
  ][
    #rotate(90deg, reflow: true)[$g "in" E$]
  ][
    #canvas(length: 1.15cm, {
      import draw: *
      line((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")
      line((0, 0, 0.8), (1, 0, 0.3), stroke: blue, name: "g")

      content("g.40%", anchor: "south", padding: 0.05, text(blue, $g$))
      content("E.90%", anchor: "east", padding: 0.2, $E$)
    })
  ][
    #blank(block: true)[//*Gerade liegt in der Ebene*\
    *Parameterform*: Gleichsetzen $arrow(x_g) = arrow(x_E)$ hat unendlich viele Lösungen\
    *Koordinatenform*: Koordinaten von $g$ in $E$ eingesetzt ist für alle $r in RR$ erfüllt\
    *Normalenform*: $arrow(v) dot arrow(n) = 0$ _und_ Punkt $upright(A)$ liegt in $E$]
  ][
    #rotate(90deg, reflow: true)[$g inter E$]
  ][
    #canvas(length: 1.15cm, {
      import draw: *
      line((0.5, 0, 0.5), (rel: (0.36, -0.216, 0.36)), stroke: (paint: blue, thickness: 1pt, dash: "dashed"), name: "g")
      line((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")
      circle((0.5, 0, 0.5), radius: 0.05, fill: white, name: "S")
      line((0, 0.3, 0), (0.5, 0, 0.5), stroke: blue, name: "g")

      content("g.start", anchor: "west", padding: 0.1, text(blue, $g$))
      content("E.90%", anchor: "east", padding: 0.2, $E$)
      content("S", anchor: "west", padding: 0.1, $upright(S)$)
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
  #grid(rows: 3 * (1fr,), inset: 0mm, column-gutter: 1em, columns: (auto, auto, 1fr), align: (x, _) => (center, right, left).at(x) + horizon)[
    #rotate(90deg, reflow: true)[$E parallel F$]
  ][
    #canvas(length: 1.15cm, {
      import draw: *
      line((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")
      line((0, 0.3, 0), (1, 0.3, 0), (1, 0.3, 1), (0, 0.3, 1), close: true, stroke: black + 0.5pt, fill: rgb("#3B82F6").lighten(70%).transparentize(30%), name: "F")

      content("E.70%", anchor: "north", padding: 0.05, $E$)
      content("F.90%", anchor: "east", padding: 0.25, text(blue, $F$))
    })
  ][
    #blank(block: true)[*Parameterform*: Gleichsetzen $arrow(x_E) = arrow(x_F)$ hat keine Lösung\
    *Koordinatenform*: Normalenvektoren kollinear ($arrow(n_F) = k dot arrow(n_E)$), aber $c_F eq.not k dot c_E$\
    *Normalenform*: $arrow(n_E) parallel arrow(n_F)$ _und_ Punkt von $E$ liegt nicht in $F$]
  ][
    #rotate(90deg, reflow: true)[$E eq F$]
  ][
    #canvas(length: 1.15cm, {
      import draw: *
      line((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")

      content("E.10%", anchor: "south", padding: 0.1, $E eq F$)
    })
  ][
    #blank(block: true)[*Parameterform*: Gleichsetzen $arrow(x_E) = arrow(x_F)$ hat unendlich viele Lösungen\
    *Koordinatenform*: Gleichungen sind Vielfache voneinander\
    *Normalenform*: $arrow(n_E) parallel arrow(n_F)$ _und_ Punkt von $E$ liegt in $F$]
  ][
    #rotate(90deg, reflow: true)[$E inter F$]
  ][
    #canvas(length: 1.15cm, {
      import draw: *
      // Ebene F Teil unterhalb von E (rechts) - wird von E überdeckt, daher zuerst
      line((0.75, 0, 0), (1, -0.1, 0), (1, -0.1, 1), (0.75, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#3B82F6").lighten(70%).transparentize(30%), name: "F2")
      // Ebene E (horizontal)
      line((0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")
      // Ebene F Teil oberhalb von E (links) - überdeckt E, daher danach
      line((0, 0.3, 0), (0.75, 0, 0), (0.75, 0, 1), (0, 0.3, 1), close: true, stroke: black + 0.5pt, fill: rgb("#3B82F6").lighten(70%).transparentize(30%), name: "F1")
      // Schnittgerade
      line((0.75, 0, 0), (0.75, 0, 1), stroke: red + 1pt, name: "s")

      content("E.70%", anchor: "north", padding: 0.05, $E$)
      content("F1.0%", anchor: "east", padding: 0.15, text(blue, $F$))
      content("s.mid", anchor: "south-east", padding: 0.05, text(red, $s$))
    })
  ][
    #blank(block: true)[*Parameterform*: Gleichsetzen $arrow(x_E) = arrow(x_F)$ liefert Schnittgerade $s$\
    *Koordinatenform*: LGS der beiden Gleichungen lösen ergibt Geradengleichung\
    *Normalenform*: $arrow(n_E) parallel.not arrow(n_F)$]
  ]
]

#let parametergleichung-ebene-content = cell(title: "Parametergleichung einer Ebene")[
  #grid(
    columns: (1fr, auto),
    align: (left, center + horizon),
    [
      #blank(block: true)[Durch einen Stützpunkt $upright(P)$ und zwei Vektoren $arrow(u) eq.not arrow(0)$ und $arrow(v) eq.not arrow(0)$, die *nicht parallel* zueinander sind, ist eine Ebene $E$ bestimmt. Die Ebene kann wie folgt beschrieben werden:\
      $E: arrow(x) = arrow(p) + s dot arrow(u) + t dot arrow(v) quad "mit" s, t in bb(R)$\
      Diese Vektorgleichung bezeichnet man als *Parameterdarstellung* der Ebene $E$ mit den Parametern $s$ und $t$.]
    ],

    canvas(length: 1cm, {
      import draw: *

      set-style(
        circle: (radius: 1pt, fill: black, stroke: none),
      )

      // Koordinatensystem mit Achsen
      let axis-length = 0.5
      line((-0.2 * axis-length, 0, 0), (axis-length, 0, 0), mark: (end: "straight"))
      line((0, -0.2 * axis-length, 0), (0, axis-length, 0), mark: (end: "straight"))
      line((0, 0, -0.2 * axis-length), (0, 0, axis-length), mark: (end: "straight"))

      content((0, 0, 0), anchor: "north-west", padding: 0.1, text($upright(O)$))

      let ebenen-shift = (1, 2.5, 0)
      line((0, 0, 0), (rel: ebenen-shift, to: (0.5, 0, 0.7)), stroke: blue, name: "0P", mark: (end: "straight"))

      let richtung(v: 1, u: 1) = {
        (rel: (0.4 * v + 1 * u, 0, 1 * v), to: "P.center")
      }

      on-layer(2, {
        line(
          (rel: ebenen-shift, to: (0, 0, 0)),
          (rel: ebenen-shift, to: (3.7, 0, 0)),
          (rel: ebenen-shift, to: (3.7, 0, 3.5)),
          (rel: ebenen-shift, to: (0, 0, 3.5)),
          close: true,
          stroke: black + 0.5pt,
          fill: rgb("#FCD34D").lighten(70%).transparentize(30%),
        )
      })

      on-layer(3, {
        circle("0P.end", name: "P")
        content("P", anchor: "south", padding: 0.04, text(blue, $upright(P)$))
        line("P.center", richtung(v: 0, u: 1), mark: (end: "straight"), stroke: red, name: "u")
        line("P.center", richtung(v: 1, u: 0), mark: (end: "straight"), stroke: red, name: "v")

        content("u.mid", anchor: "south", padding: 0.05, text(red, $arrow(u)$))
        content("v.mid", anchor: "east", padding: 0.15, text(red, $arrow(v)$))

        line("P.center", richtung(v: 2, u: 2), mark: (end: "straight"), stroke: green, name: "X")

        content("X.30%", anchor: "west", padding: 0.3, text(green, $2 arrow(u) + 2 arrow(v)$))

        circle("X.end", name: "X")
        content("X", anchor: "west", padding: 0.1, text(black, $upright(X)$))

        line("P.center", richtung(v: 0, u: 2), mark: (end: "straight"), stroke: red, name: "2u")
        line("P.center", richtung(v: 2, u: 0), mark: (end: "straight"), stroke: red, name: "2v")

        line("2u.end", "X", stroke: (paint: red, thickness: 1pt, dash: "dashed"))
        line("2v.end", "X", stroke: (paint: red, thickness: 1pt, dash: "dashed"))

        circle("0P.end", name: "P")
      })

      line((0, 0, 0), richtung(v: 2, u: 2), mark: (end: "straight"), stroke: purple, name: "0X")
      content("0X.40%", anchor: "north-west", padding: 0.05, text(purple, $arrow(p) + 2 arrow(u) + 2 arrow(v)$))
    }),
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
      #canvas(length: 1cm, {
        import draw: *

        set-style(circle: (radius: 1pt, fill: black, stroke: none))

        // Ebene E
        line((0, 0, 0), (1.5, 0, 0), (1.5, 0, 1.5), (0, 0, 1.5), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")

        // Stützpunkt P
        circle((0.4, 0, 1), name: "P")
        circle((0.5, 0, 0.1), name: "X")
        anchor("N", (1, 0, 0.75))
        content("P", anchor: "east", padding: 0.1, text(blue, $upright(P)$))
        content("X", anchor: "south-east", padding: 0.1, text(blue, $upright(X)$))

        // Normalenvektor (senkrecht nach oben)
        line("N", (rel: (0, 1, 0)), stroke: green.darken(30%) + 1.2pt, mark: (end: "straight"), name: "n")
        content("n.end", anchor: "west", padding: 0.1, text(green.darken(30%), $arrow(n)$))

        // Hilfslinie in der Ebene für den rechten Winkel
        line((0.75, 0, 0.75), (1.1, 0, 0.75), stroke: none, name: "ebene-linie")
        line("P", "X", stroke: blue + 1pt, mark: (end: "straight"))

        // Rechter Winkel mit angle.angle
        angle.angle("N", "ebene-linie.end", "n.end", radius: 0.25, stroke: black, label-radius: 0.15, label: $dot$)

        content("E.90%", anchor: "east", padding: 0.2, $E$)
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
    canvas(length: if classic { 6.5mm } else { 6mm }, {
      import draw: *

      set-style(circle: (radius: 2pt, fill: white, stroke: black))

      // Koordinatenachsen
      line((0, 0, 0), (2, 0, 0), mark: (end: "straight"), name: "x1")
      line((0, 0, 0), (0, 2, 0), mark: (end: "straight"), name: "x2")
      line((0, 0, 0), (0, 0, 2), mark: (end: "straight"), name: "x3")

      content("x1.end", anchor: "north", padding: 0.1, $x_1$)
      content("x2.end", anchor: "east", padding: 0.1, $x_2$)
      content("x3.end", anchor: "south-east", padding: 0.1, $x_3$)

      // Spurpunkte
      let S1 = (1.25, 0, 0)
      let S2 = (0, 1.1, 0)
      let S3 = (0, 0, 1.1)

      // Ebene (Dreieck durch Spurpunkte)
      line(S1, S2, S3, close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")

      // Spurpunkte markieren
      circle(S1, name: "S1")
      circle(S2, name: "S2")
      circle(S3, name: "S3")

      content("S1", anchor: "north", padding: 0.15, text(red, $S_1$))
      content("S2", anchor: "south-east", padding: 0.1, text(red, $S_2$))
      content("S3", anchor: "north-west", padding: 0.1, text(red, $S_3$))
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
    canvas(length: 1cm, {
      import draw: *

      set-style(circle: (radius: 1pt, fill: black, stroke: none))

      // Ebene E
      line((0, 0, 0), (1.5, 0, 0), (1.5, 0, 1.5), (0, 0, 1.5), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), name: "E")

      // Stützpunkt P
      circle((0.4, 0, 1), name: "P")
      circle((0.5, 0, 0.1), name: "X")
      anchor("N", (1, 0, 0.75))
      content("P", anchor: "east", padding: 0.1, text(blue, $upright(P)$))
      content("X", anchor: "south-east", padding: 0.1, text(blue, $upright(X)$))

      // Normalenvektor (senkrecht nach oben)
      line("N", (rel: (0, 1, 0)), stroke: green.darken(30%) + 1.2pt, mark: (end: "straight"), name: "n")
      content("n.end", anchor: "south", padding: 0.1, text(green.darken(30%), $arrow(n_0)$))
      content("n.60%", anchor: "west", padding: 0.1, text(8pt, green.darken(30%), $|arrow(n_0)| = 1$))

      // Hilfslinie in der Ebene für den rechten Winkel
      line((0.75, 0, 0.75), (1.1, 0, 0.75), stroke: none, name: "ebene-linie")
      line("P", "X", stroke: blue + 1pt, mark: (end: "straight"))

      // Rechter Winkel mit angle.angle
      angle.angle("N", "ebene-linie.end", "n.end", radius: 0.25, stroke: black, label-radius: 0.15, label: $dot$)

      content("E.90%", anchor: "east", padding: 0.2, $E$)
    }),
  )
]

#let skalarprodukt-content = cell(title: "Skalarprodukt")[
  #blank(block: true)[Das *Skalarprodukt* zweier Vektoren $arrow(a)$ und $arrow(b)$ ist definiert als]
  #grid(
    columns: (1fr, auto),
    align: (left, center + horizon),
  )[
    #blank(block: true)[$ inline(arrow(a) dot arrow(b) = vec(a_1, a_2, a_3) dot vec(b_1, b_2, b_3) = a_1b_1+a_2b_2+a_3b_3) $]
    #blank(block: true)[Zwei Vektoren $arrow(a)$ und $arrow(b)$ sind genau dann zueinander *orthogonal* bzw. *senkrecht*, wenn ihr Skalarprodukt\ $arrow(a) dot arrow(b) = 0$ ist, also $a_1b_1+a_2b_2+a_3b_3=0$ gilt.]
  ][
    #canvas(
      length: 1cm,
      {
        import draw: *
        line((0, 0), (-0.8, 0), stroke: red, name: "a", mark: (end: "straight"))
        line((0, 0), (0, 1.8), stroke: blue, name: "b", mark: (end: "straight"))

        content("a.mid", anchor: "north", padding: 0.1, text(red, $arrow(a)$))
        content("b.mid", anchor: "south-west", padding: 0.1, text(blue, $arrow(b)$))

        angle.angle("a.start", "b.end", "a.end", radius: 0.35, label-radius: 0.2, name: "alpha", label: $dot$, style: (stroke: black, fill: black))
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
        line((0, 0mm + 1pt), (1.8, 0mm + 1pt), stroke: green.darken(20%) + 1pt, name: "proj", mark: (end: "straight"))
        // Lotlinie von b-Spitze auf a
        line((1.8, 1.5), (1.8, 0), stroke: (paint: gray, dash: "dashed", thickness: 0.5pt))

        // Winkel
        angle.angle("proj.start", "proj.end", "b.end", radius: 0.7, stroke: purple, label-radius: 0.45, label: text(purple, 8pt, $alpha$))

        // Rechter Winkel
        angle.angle((1.8, 0), (2.5, 0), (1.8, 1.5), radius: 0.25, stroke: gray, label-radius: 0.12, label: text(gray, $dot$))

        content("a.mid", anchor: "north", padding: 0.12, text(red, $arrow(a)$))
        content("b.mid", anchor: "east", padding: 0.12, text(blue, $arrow(b)$))
        content("proj.60%", anchor: "south", padding: 0.1, text(green.darken(20%), $arrow(b)_arrow(a)$))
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
          line((a: "v1.start", b: "v1.end", number: -100%), (a: "v1.start", b: "v1.end", number: 120%), stroke: blue + 1pt, name: "g")
          line((a: "v2.start", b: "v2.end", number: -100%), (a: "v2.start", b: "v2.end", number: 130%), stroke: green.darken(10%) + 1pt, name: "h")
        })

        angle.angle((0, 0), "v1.end", "v2.end", radius: 0.75, stroke: black.lighten(30%), label-radius: 0.42, label: text(black.lighten(30%), 7pt, $180° - alpha$))
        angle.angle((0, 0), "h.end", "g.start", inner: false, radius: 0.75, stroke: red, label-radius: 0.5, label: text(red, 7pt, $alpha$))

        content("g.end", anchor: "north-west", text(blue, $g$))
        content("h.0%", anchor: "south", padding: 0.1, text(green.darken(10%), $h$))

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
        let F-angle = 55deg
        // Richtung senkrecht zu F für Verschiebung
        let F-normal-angle = F-angle + 90deg

        // Normalenvektoren definieren (rot)
        line(origin, (rel: (0, 1.3)), stroke: red + 1.2pt, mark: (end: "straight"), name: "n-E")
        line(origin, (rel: (-1.0, 0.7)), stroke: red + 1.2pt, mark: (end: "straight"), name: "n-F")

        // Ebene E (horizontal, blau)
        on-layer(-2, {
          line((-1.15, 0), (1.25, 0), stroke: blue + 1pt, name: "E")
          content("E.94%", anchor: "south", padding: 0.1, text(blue, 9pt, $E$))
        })

        // Ebene F (schräg, grün) - Verschiebung mit cos/sin berechnet
        on-layer(-2, {
          line(
            (-0.7 * calc.cos(F-angle), -0.7 * calc.sin(F-angle)),
            (1.4 * calc.cos(F-angle), 1.4 * calc.sin(F-angle)),
            stroke: green.darken(10%) + 1pt,
            name: "F",
          )
          content("F.end", anchor: "south-west", padding: 0.05, text(green.darken(10%), 9pt, $F$))
        })

        // Beschriftungen für Normalenvektoren (rot)
        content("n-E.70%", anchor: "west", padding: 0.1, text(red, $arrow(n_E)$))
        content("n-F.70%", anchor: "south", padding: 0.2, text(red, $arrow(n_F)$))

        // Rechter Winkel bei n_E und E
        angle.angle(origin, "E.end", "n-E.end", radius: 0.3, stroke: black.lighten(30%), label-radius: 0.3 / 3 * 2, label: text(black.lighten(30%), $dot$))

        // Rechter Winkel bei n_F und F
        angle.angle(origin, "n-F.end", "F.start", radius: 0.3, stroke: black.lighten(30%), label-radius: 0.3 / 3 * 2, label: text(black.lighten(30%), $dot$))

        // Winkel α (rot, zwischen den Normalenvektoren)
        angle.angle(origin, "n-E.end", "n-F.end", radius: 0.5, stroke: red, label-radius: 0.35, label: text(red, 7pt, $alpha$))

        // Zweiter Winkel α (rot, zwischen F und E, rechts)
        angle.angle(origin, "E.end", "F.end", radius: 0.6, stroke: red, label-radius: 0.45, label: text(red, 7pt, $alpha$))

        // Schnittpunkt markieren (rot)
        circle(origin, radius: 1pt, fill: black, stroke: none, name: "S")

        content("S", anchor: "north-west", padding: 0.025, $s$)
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
        line(origin, (rel: (0, 1.3)), stroke: red + 1.2pt, mark: (end: "straight"), name: "n")
        line(origin, (rel: (1.2, 0.85)), stroke: red + 1.2pt, mark: (end: "straight"), name: "u")
        line(origin, (rel: (1.3, 0)), stroke: none, name: "g-prime-dir")

        // Ebene E (blau)
        on-layer(-2, {
          let p1 = (rel: (0, -0.5pt / 2), to: (a: origin, b: "g-prime-dir.end", number: -88%))
          let p2 = (rel: (0, -0.5pt / 2), to: (a: origin, b: "g-prime-dir.end", number: 96%))

          line(p1, p2, stroke: blue + 1pt, name: "E")
          content("E.94%", anchor: "north", padding: 0.1, text(blue, $E$))
        })

        // Gerade g (grün)
        on-layer(-1, {
          line((a: origin, b: "u.end", number: -100%), (a: origin, b: "u.end", number: 135%), stroke: green.darken(10%) + 1pt, name: "g")
          content("g.end", anchor: "south-west", padding: 0.1, text(green.darken(10%), $g$))
        })

        // Projizierte Gerade g' (lila)
        line(
          (rel: (0, 0.5pt), to: "E.start"),
          (rel: (0, 0.5pt), to: "E.end"),
          stroke: purple + 0.5pt,
          name: "g-prime",
        )
        content("g-prime.95%", anchor: "south", padding: 0.1, text(purple, $g'$))

        // Beschriftungen für Vektoren (rot - wichtig für Formel)
        content("n.mid", anchor: "east", padding: 0.1, text(red, $arrow(n)$))
        content("u.end", anchor: "north-west", padding: 0.05, text(red, $arrow(u)$))

        // Winkel α (rot, zwischen g' und u)
        angle.angle(origin, "g-prime.end", "u.end", radius: 0.7, stroke: red, label-radius: 0.5, label: text(red, 7pt, $alpha$))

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
      #canvas(length: 5mm, {
        import draw: *

        let a = (0, 0)
        let b = (3, 2)
        let c = (a: b, b: a, angle: 90deg, number: 50%)

        set-style(circle: (radius: .05, fill: auto, stroke: auto), content: (padding: .3))

        line((a: a, b: b, number: -1, abs: true), (a: b, b: a, number: -1, abs: true), stroke: 1pt)
        line(b, c, stroke: red, mark: (start: "straight"))

        line((a: a, b: b, number: 30%), (a: a, b: b, number: 60%), stroke: blue + 1pt, mark: (end: "straight"))

        angle.angle(b, a, c, label: $ dot $)

        fill(black)
        circle(b)
        circle(c)
        circle(a)

        content((a: a, b: b, number: 50%), text(blue, $arrow(u)$), anchor: "south-east", padding: 0.1)
        content((a: a, b: b, number: 20%), $ g $, anchor: "south")
        content(a, $ upright(A) $, anchor: "north")
        content(b, $ upright(F) $, anchor: "south")
        content(c, $ upright(P) $, anchor: "east")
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
      #canvas(length: 6mm, {
        import draw: *

        let a = (0, 0)
        let b = (4, 1)
        let s = (a: a, b: b, number: 37.5%)
        let p = (1.5, 2)

        set-style(circle: (radius: .05, fill: auto, stroke: auto), content: (padding: .3))

        line((a: a, b: b, number: -0.5, abs: true), (a: b, b: a, number: -0.5, abs: true), stroke: 1pt)

        line((0.5, -0.7), (rel: (2, 0.9)), (rel: (0, 2.5)), (rel: (-2, -0.9)), close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%))

        line(s, b)
        line(s, a, stroke: (dash: "dashed"))
        line(s, (a: s, b: b, number: 2, abs: true), stroke: blue + 1pt, mark: (end: "straight"))

        line(p, s, stroke: red)
        angle.angle(s, b, p, label: text(red, $ dot $), label-padding: 0.3, stroke: red)

        fill(black)
        circle(p)
        circle(s)

        content((a: a, b: b, number: 70%), text(blue, $arrow(u)$), anchor: "south")
        content(a, $ g $, anchor: "south")
        content(p, $ upright(P) $, anchor: "west")
        content(s, $ upright(F) $, anchor: "north-west", padding: 0.1)
        content((0.4, -0.6), text(orange, $ H $), anchor: "south-west")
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
      #canvas(length: 5mm, {
        import draw: *

        let a = (0, 0)
        let b = (2, 0.75)
        let c = (a: b, b: a, angle: 90deg, number: 70%)

        set-style(circle: (radius: .05, fill: black, stroke: auto), content: (padding: .3))

        line((a: a, b: b, number: -1, abs: true), (a: b, b: a, number: -3, abs: true), stroke: 1pt)

        for i in range(0, 7) {
          let d = (a: a, b: b, number: 40% * i - 20%)
          circle(d, radius: 0.02)
          line(c, d, stroke: 0.5pt)
        }
        line(b, c, stroke: red)

        line(a, (a: a, b: b, number: 1, abs: true), stroke: blue + 1pt, mark: (end: "straight"))

        fill(black)
        circle(b)
        circle(c)
        circle(a, fill: blue, stroke: blue)

        content(a, text(blue, $ A $), anchor: "north")
        content((a: a, b: b, number: 180%), $ g $, anchor: "south")
        content(b, $ upright(F) $, anchor: "south")
        content(c, $ upright(P) $, anchor: "west")
        content((a: a, b: b, number: 30%), text(blue, $arrow(u)$), anchor: "south-east", padding: 0.2)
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
    #canvas(length: 5mm, {
      import draw: *

      set-style(circle: (radius: 0.05, fill: black), line: (stroke: 0.5pt))

      // Ebene E_h (Parallelogramm in 3D-Perspektive)
      let e1 = (0, -0.5)
      let e2 = (5.5, 0)
      let e3 = (7, 2.5)
      let e4 = (1.5, 2)

      line(e1, e2, e3, e4, close: true, stroke: black + 0.5pt, fill: rgb("#FCD34D").lighten(70%).transparentize(30%))

      // Gerade h in der Ebene
      let h1 = (0.2, 0.8)
      let h2 = (7, 1.4)
      line(h1, h2, stroke: 1pt)

      // Punkt P auf h
      let p = (2, 0.96)
      circle(p)

      // Gerade g oberhalb (parallel zur Ebene)
      let g1 = (1.5, 4)
      let g2 = (6, 3.5)
      line((a: g1, b: g2, number: -1, abs: true), (a: g2, b: g1, number: -1, abs: true), stroke: (dash: "dashed", thickness: 0.5pt))
      line(g1, g2, stroke: 1pt)

      // Punkt Q auf g
      let q = (4.5, 3.65)
      circle(q)

      // Verbindungsvektor PQ (blau)
      line(p, q, stroke: (paint: blue), mark: (end: "straight", fill: blue))

      // Lotfußpunkt von Q auf Ebene
      let q_proj = (4.5, 1.15)

      // PQ_perp (senkrecht, = Abstand)
      line(q_proj, q, stroke: (paint: red, thickness: 1pt))

      // Normalenvektor n_0
      let n_start = (1.6, 1.4)
      line(n_start, (rel: (0, 1.5)), mark: (end: "straight"), stroke: (paint: green.darken(30%), thickness: 1pt))

      // Richtungsvektoren
      line(p, (rel: (1.2, 0.1)), stroke: (paint: red.darken(30%)), mark: (end: "straight"))
      line(q, (rel: (1.5, -0.15)), stroke: (paint: red.darken(30%)), mark: (end: "straight"))

      // Rechte Winkel
      angle.angle(q_proj, h2, q, label: text(red, $dot$), stroke: (paint: red), label-radius: 0.35)
      angle.angle(q, q_proj, q, label: text(red, $dot$), stroke: (paint: red), label-radius: 0.25)

      // Beschriftungen
      content(p, $upright(P)$, anchor: "north", padding: 0.2)
      content(q, $upright(Q)$, anchor: "south", padding: 0.2)
      content((a: g1, b: g2, number: 0.95), $g$, anchor: "north", padding: 0.15)
      content((a: h1, b: h2, number: 0.9), $h$, anchor: "north", padding: 0.15)
      content((a: p, b: q, number: 60%), text(blue, $arrow("PQ")$), anchor: "east", padding: 0.26)
      content((a: q_proj, b: q, number: 30%), text(red, $d(g,h)$), anchor: "west", padding: 0.15)
      content((rel: (0.15, 0.95), to: n_start), text(green.darken(30%), $arrow(n)$), anchor: "west", padding: 0.1)
      content((rel: (0.6, -0.1), to: p), text(red.darken(30%), $arrow(v)$), anchor: "north", padding: 0.1)
      content((rel: (0.6, 0), to: q), text(red.darken(30%), $arrow(u)$), anchor: "south", padding: 0.1)
      content(e3, $E_h$, anchor: "north-west", padding: 0.2)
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
    #canvas(length: 4mm, {
      import draw: *

      set-style(circle: (radius: 0.05, fill: black), line: (stroke: 0.5pt))

      // Ebene E (Parallelogramm)
      let e1 = (0, 0)
      let e2 = (5, 0.5)
      let e3 = (6.5, 2.5)
      let e4 = (1.5, 2)

      line(e1, e2, e3, e4, close: true, fill: rgb("#FCD34D").lighten(70%).transparentize(30%), stroke: black + 0.5pt)

      // Punkt P oberhalb der Ebene
      let p = (3.5, 4)
      circle(p)

      // Lotfußpunkt F (Projektion von P auf E)
      let f = (3.5, 1.4)
      circle(f)

      // Lotgerade ℓ von P durch F (gestrichelt verlängert)
      line((3.5, 4.8), p, stroke: (paint: blue, dash: "dashed", thickness: 0.5pt))
      line(f, (3.5, 0.6), stroke: (paint: blue, dash: "dashed", thickness: 0.5pt))

      // Lotgerade von P auf F (rot = Abstand)
      line(p, f, stroke: (paint: red, thickness: 1pt))

      // Normalenvektor n (grün)
      let n_start = (5, 1.6)
      line(n_start, (rel: (0, 2)), mark: (end: "straight"), stroke: (paint: green.darken(30%), thickness: 1pt))

      // Rechter Winkel bei F (perspektivisch korrekt entlang Ebenenkante)
      let f_dir = (4.5, 1.5) // Punkt in Richtung der Ebene (parallel zu e1-e2)
      angle.angle(f, f_dir, p, label: text(red, $dot$), stroke: (paint: red), label-radius: 0.4)

      // Beschriftungen
      content(p, $upright(Q)$, anchor: "south-west", padding: 0.15)
      content(f, $upright(F)$, anchor: "east", padding: 0.15)
      content((a: p, b: f, number: 0.5), text(red, $d$), anchor: "west", padding: 0.15)
      content((rel: (0.15, 1.5), to: n_start), text(green.darken(30%), $arrow(n)$), anchor: "west", padding: 0.1)
      content(e3, $E$, anchor: "north-west", padding: 0.2)
      content((3.5, 4.8), text(blue, $ell$), anchor: "south-west", padding: 0.1)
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

#let green = green.darken(20%)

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
