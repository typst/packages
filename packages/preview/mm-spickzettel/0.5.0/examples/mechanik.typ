// Beispiel: Advanced Organizer „Mechanik“ auf A4 quer.
//
//   typst compile mechanik.typ                          voll
//   typst compile --input variante=luecken mechanik.typ  Lücken (blank)
//   typst compile --input variante=leer mechanik.typ     leer (visible: false)
//
// Das Thema wählt `--input theme=…` (classic, classic-legacy, kacheln, lehrbuch,
// heft), `--input sw=ja` den Schwarz-Weiß-Modus. Die Grafiken zeichnet CeTZ.
#import "@preview/mm-spickzettel:0.5.0": *
#import "@preview/cetz:0.4.2": *

#let variante = sys.inputs.at("variante", default: "voll")
#let thema = sys.inputs.at("theme", default: "classic")

#set text(lang: "de")

// ---------------------------------------------------------------------------
// Hilfen
// ---------------------------------------------------------------------------

// Text links, Grafik rechts
#let mit-bild(body, bild) = grid(columns: (1fr, auto), column-gutter: 3mm, align: horizon, body, bild)

#let pfeil = (end: "stealth", fill: black, scale: 0.5)

// Kraftpfeil mit Beschriftung an der Spitze
#let kraft(von, nach, farbe, name, anker) = {
  import draw: *
  line(von, nach, stroke: 1.2pt + farbe, mark: (end: "stealth", fill: farbe, scale: 0.6))
  content(nach, text(farbe, name), anchor: anker, padding: 0.08)
}

// kleines Diagramm über der Zeit: `kurve` ordnet x von 0 bis 1 einen Wert von 0 bis 1 zu
#let diagramm(groesse, farbe, kurve, flaeche: false) = canvas(length: 1.12cm, {
  import draw: *
  let punkte = range(0, 21).map(i => (i / 20 * 1.7, kurve(i / 20) * 1.05))
  if flaeche {
    line((0, 0), ..punkte, (1.7, 0), close: true, fill: farbe.lighten(75%), stroke: none)
  }
  line((0, 0), (2, 0), mark: pfeil, stroke: 0.5pt)
  line((0, 0), (0, 1.35), mark: pfeil, stroke: 0.5pt)
  line(..punkte, stroke: 1.2pt + farbe)
  content((2, -0.05), $t$, anchor: "north-east", padding: 0.05)
  content((-0.05, 1.3), groesse, anchor: "north-east", padding: 0.03)
})

// ---------------------------------------------------------------------------
// Inhalte
// ---------------------------------------------------------------------------

#let gleichfoermig = cell(title: [Gleichförmige Bewegung])[
  Die *Geschwindigkeit* ist konstant, in gleichen Zeiten werden gleiche Strecken zurückgelegt.
  #blank(block: true)[$ s(t) = v dot t + s_0 quad quad v = (Delta s)/(Delta t) $]
  #grid(columns: (1fr, 1fr), align: center,
    diagramm($s$, blue, x => 0.15 + 0.8 * x),
    diagramm($v$, red, x => 0.6, flaeche: true),
  )
]

#let beschleunigt = cell(title: [Gleichmäßig beschleunigte Bewegung])[
  Bei konstanter *Beschleunigung* wächst $v$ linear.
  #blank(block: true)[$ s(t) = 1/2 a t^2 + v_0 t + s_0 quad quad v(t) = a dot t + v_0 $]
  #grid(columns: (1fr, 1fr), align: center,
    diagramm($s$, blue, x => x * x),
    diagramm($v$, red, x => 0.95 * x, flaeche: true),
  )
  Die Fläche unter dem $v$-$t$-Graphen ist der zurückgelegte *Weg*, die Steigung die Beschleunigung.
]

#let wurf = cell(title: [Freier Fall und waagerechter Wurf])[
  #mit-bild[
    Ohne Luftwiderstand fallen alle Körper mit $g = 9","81 thin "m"/"s"^2$. Beim Wurf überlagern sich zwei Bewegungen:
    #blank(block: true)[$ x(t) = v_0 dot t quad quad y(t) = h - 1/2 g t^2 $]
    #def[Fallzeit][#blank[$t_"F" = sqrt((2h)/g)$]]
  ][
    #canvas(length: 1.12cm, {
      import draw: *
      line((0, 0), (2.7, 0), mark: pfeil, stroke: 0.5pt)
      line((0, 0), (0, 1.9), mark: pfeil, stroke: 0.5pt)
      let bahn(x) = 1.5 - 1.5 * calc.pow(x / 2.2, 2)
      line(..range(0, 23).map(i => (i / 10, bahn(i / 10))), stroke: (paint: gray, thickness: 0.8pt, dash: "dashed"))
      for x in (0, 0.7, 1.4, 2.1) { circle((x, bahn(x)), radius: 0.06, fill: black) }
      kraft((0, 1.5), (0.8, 1.5), blue, $arrow(v)_0$, "west")
      kraft((1.4, bahn(1.4)), (1.4, 0.2), red, $arrow(v)_y$, "east")
      content((0, 1.5), $h$, anchor: "east", padding: 0.1)
      content((2.7, 0), $x$, anchor: "north-east", padding: 0.1)
      content((0, 1.9), $y$, anchor: "east", padding: 0.1)
    })
  ]
]

#let newton = cell(title: [Newtonsche Axiome])[
  #set enum(spacing: 1.1em)
  + #def[Trägheit][#blank[Ohne resultierende Kraft bleibt ein Körper in Ruhe oder gleichförmiger Bewegung.]]
  + #def[Grundgesetz][#blank[$arrow(F) = m dot arrow(a)$, Einheit $1 thin "N" = 1 thin "kg" dot "m"/"s"^2$]]
  + #def[Wechselwirkung][#blank[Zu jeder Kraft gibt es eine gleich große Gegenkraft: $arrow(F)_(1 -> 2) = -arrow(F)_(2 -> 1)$.]]
]

#let ebene = cell(title: [Schiefe Ebene])[
  #mit-bild[
    Die *Gewichtskraft* $F_"G" = m dot g$ wird zerlegt in
    - #hl(blue)[Hangabtriebskraft]\ #blank[$F_"H" = F_"G" dot sin(alpha)$]
    - #hl(green.darken(20%))[Normalkraft]\ #blank[$F_"N" = F_"G" dot cos(alpha)$]
  ][
    #canvas(length: 1.12cm, {
      import draw: *
      let w = 28deg
      let auf(l, h) = (l * calc.cos(w) - h * calc.sin(w), l * calc.sin(w) + h * calc.cos(w))
      line((0, 0), (3.2, 0), (3.2, 3.2 * calc.tan(w)), close: true, fill: rgb("#FCD34D").lighten(70%), stroke: 0.6pt)
      line(auf(1.85, 0), auf(2.55, 0), auf(2.55, 0.5), auf(1.85, 0.5), close: true, fill: luma(225), stroke: 0.6pt)
      let s = auf(2.2, 0.25)
      let g = 1.15
      let h = (s.at(0) - g * calc.sin(w) * calc.cos(w), s.at(1) - g * calc.sin(w) * calc.sin(w))
      let n = (s.at(0) + g * calc.cos(w) * calc.sin(w), s.at(1) - g * calc.cos(w) * calc.cos(w))
      let e = (s.at(0), s.at(1) - g)
      line(h, e, n, stroke: (thickness: 0.4pt, dash: "dashed", paint: gray))
      kraft(s, h, blue, $F_"H"$, "south-east")
      kraft(s, n, green.darken(20%), $F_"N"$, "west")
      kraft(s, e, red, [], "north")
      content((s.at(0), s.at(1) - 0.8 * g), text(red, $F_"G"$), anchor: "east", padding: 0.08)
      circle(s, radius: 0.04, fill: black)
      arc((0.75, 0), start: 0deg, stop: w, radius: 0.75, stroke: 0.5pt)
      content((0.52, 0.13), text(0.9em, $alpha$))
    })
  ]
]

#let kraefte = cell(title: [Weitere Kräfte])[
  #blank(block: true)[
    #grid(columns: (auto, 1fr), column-gutter: 3mm, row-gutter: 0.75em,
      [*Gravitation*], $F = G dot (m_1 dot m_2)/r^2$,
      [*Reibung*], $F_"R" = mu dot F_"N"$,
      [*Hookesches Gesetz*], $F = D dot s$,
      [*Zentripetalkraft*], $F_"Z" = m dot v^2/r$,
    )
  ]
]

#let kreis = cell(title: [Kreisbewegung])[
  #mit-bild[
    #blank(block: true)[$ omega = (2 pi)/T = 2 pi f quad quad v = omega dot r $]
    Die Geschwindigkeit steht *tangential*, die Zentripetalkraft zeigt zum *Mittelpunkt*.
  ][
    #canvas(length: 1.12cm, {
      import draw: *
      circle((0, 0), radius: 0.85, stroke: 0.6pt)
      let p = (0.85 * calc.cos(35deg), 0.85 * calc.sin(35deg))
      line((0, 0), p, stroke: (thickness: 0.4pt, dash: "dashed", paint: gray))
      kraft(p, (p.at(0) - 0.55 * calc.sin(35deg) * 1.4, p.at(1) + 0.55 * calc.cos(35deg) * 1.4), blue, $arrow(v)$, "south")
      kraft(p, (0.3 * calc.cos(35deg), 0.3 * calc.sin(35deg)), red, [], "north-west")
      content((0.45, 0.1), text(red, $arrow(F)_"Z"$), anchor: "north")
      circle(p, radius: 0.07, fill: black)
      circle((0, 0), radius: 0.03, fill: black)
    })
  ]
]

#let energieformen = cell(title: [Energieformen])[
  #blank(block: true)[
    #grid(columns: (auto, 1fr), column-gutter: 3mm, row-gutter: 0.75em, align: horizon,
      [*Lageenergie*], $E_"pot" = m dot g dot h$,
      [*Bewegungsenergie*], $E_"kin" = 1/2 m v^2$,
      [*Spannenergie*], $E_"Sp" = 1/2 D s^2$,
    )
  ]
]

#let erhaltung = cell(title: [Energieerhaltung])[
  In einem abgeschlossenen System bleibt die *Summe aller Energien* gleich.
  #align(center, canvas(length: 1.12cm, {
    import draw: *
    // Energiebalken beim Fallen: oben, auf halber Höhe, unten
    for (i, (pot, name)) in ((1, [oben]), (0.5, [Mitte]), (0, [unten])).enumerate() {
      let x = i * 1.5
      if pot > 0 { rect((x, 0), (x + 0.6, pot * 1.1), fill: blue.lighten(30%), stroke: 0.5pt) }
      if pot < 1 { rect((x, pot * 1.1), (x + 0.6, 1.1), fill: red.lighten(82%), stroke: 0.5pt) }
      content((x + 0.3, 0), name, anchor: "north", padding: 0.1)
    }
    line((-0.3, 0), (3.9, 0), stroke: 0.5pt)
    rect((4.3, 0.75), (4.5, 0.95), fill: red.lighten(82%), stroke: 0.5pt)
    content((4.6, 0.85), $E_"kin"$, anchor: "west")
    rect((4.3, 0.25), (4.5, 0.45), fill: blue.lighten(30%), stroke: 0.5pt)
    content((4.6, 0.35), $E_"pot"$, anchor: "west")
  }))
]

#let arbeit = cell(title: [Arbeit und Leistung])[
  #blank(block: true)[$ W = F dot s dot cos(alpha) quad quad P = W/t = F dot v $]
  Einheiten: $1 thin "J" = 1 thin "N" dot "m"$ und $1 thin "W" = 1 thin "J"/"s"$.
]

#let impuls = cell(title: [Impuls])[
  #blank(block: true)[$ arrow(p) = m dot arrow(v) quad quad arrow(F) = (Delta arrow(p))/(Delta t) $]
  Im abgeschlossenen System bleibt der *Gesamtimpuls* erhalten.
]

#let stoss = cell(title: [Zentrale Stöße])[
  #align(center, canvas(length: 1.12cm, {
    import draw: *
    line((-0.4, -0.25), (4.6, -0.25), stroke: 0.5pt)
    circle((0.3, 0), radius: 0.25, fill: blue.lighten(60%), stroke: 0.5pt)
    circle((2.8, 0), radius: 0.25, fill: red.lighten(60%), stroke: 0.5pt)
    content((0.3, 0), text(0.8em, $m_1$))
    content((2.8, 0), text(0.8em, $m_2$))
    kraft((0.55, 0), (1.5, 0), blue, $arrow(v)_1$, "south")
    kraft((3.05, 0), (3.6, 0), red, $arrow(v)_2$, "south")
  }))
  - #def[elastisch][Impuls und Bewegungsenergie bleiben erhalten.]
  - #def[unelastisch][Die Körper bewegen sich gemeinsam weiter:]
  #blank(block: true)[$ u = (m_1 v_1 + m_2 v_2)/(m_1 + m_2) $]
]

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

#show: summify.with(
  title: [Physik – Mechanik],
  paper: "a4",
  theme: thema,
  monochrome: "sw" in sys.inputs,
  visible: variante != "leer",
  answers: variante == "voll",
  mark-overflow: "pruefen" in sys.inputs,
  spread: true,
  theme-overrides: (typography: (font-size: 9pt)),
)

#beside(ratios: (1fr, 1fr, 1fr))[
  #topic(title: [Kinematik])[
    #cell-rows(ratios: (1fr, 1.25fr, 0.95fr), gleichfoermig, beschleunigt, wurf)
  ]
][
  #topic(title: [Kräfte])[
    #cell-rows(ratios: (1fr, 0.92fr, 0.72fr, 0.85fr), newton, ebene, kraefte, kreis)
  ]
][
  #below(ratios: (1.25fr, 1fr))[
    #topic(title: [Energie])[
      #cell-rows(ratios: (1fr, 1.25fr, 0.9fr), energieformen, erhaltung, arbeit)
    ]
  ][
    #topic(title: [Impuls])[
      #cell-rows(ratios: (1fr, 1.9fr), impuls, stoss)
    ]
  ]
]
