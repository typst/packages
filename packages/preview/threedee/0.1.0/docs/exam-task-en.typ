// Practice task in the style of the German Abitur: analytic geometry
// All numbers in the code boxes are computed with threedee.

#import "@preview/cetz:0.5.2": canvas, draw
#import "@preview/threedee:0.1.0" as td

// Set to false to print the task only
#let with-solution = true
// Set to false to print the solution without the code boxes
#let with-code = true

#set document(title: "Shade Sail", author: "drei")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2cm), numbering: "1")
#set text(lang: "en", region: "GB", size: 11pt)
#set par(justify: true)

// ---------- Data of the task ----------

#let P = (6, 0, 6)
#let Q = (6, 4, 2)
#let R = (0, 4, 5)
#let H = (3, 0, 3)    // patio heater
#let T = (2, 5, 0)    // mark on the ground
#let sun = (-1, 1, -2)
#let E = ((1, 2, 2), 18) // plane (n, d), result of a)

// ---------- Helper functions ----------

// Rounded number, rounded angle, coordinates of a point
#let num(x, digits: 2) = $#str(calc.round(x, digits: digits))$
#let deg(angle) = $#(str(calc.round(angle.deg(), digits: 1)) + "°")$
#let pt(p) = $(#p.map(x => num(x)).join($, thin$))$

#let part(letter, marks, body) = block(
  breakable: false, above: 1.3em,
  grid(
    columns: (1.6em, 1fr, 4.6em), gutter: .4em,
    [#letter)], body, align(right + bottom)[(#marks marks)],
  ),
)
#let solution(letter, body) = block(above: 1.5em, grid(
  columns: (1.6em, 1fr), gutter: .4em, [*#letter)*], body,
))

#let box-fill = rgb("#eef4fb")

// Box with code (left) and its output (right). The code is run exactly as
// shown. It knows all the data of the task.
// With "always: true" the output stays visible without the code boxes.
#let code-box(code, always: false) = {
  let output = eval(code.text, mode: "markup", scope: (
    td: td, draw: draw, canvas: canvas, num: num, deg: deg, pt: pt,
    P: P, Q: Q, R: R, H: H, T: T, sun: sun, E: E,
  ))
  if with-code {
    block(
      breakable: false, width: 100%, inset: 8pt, radius: 3pt,
      above: 1.1em, below: 1.1em, fill: box-fill,
      grid(
        columns: (1.45fr, 1fr), gutter: 1em, align: (left, left + horizon),
        raw(code.text, lang: "typ", block: true),
        {
          set text(size: 10pt)
          set par(justify: false)
          output
        },
      ),
    )
  } else if always {
    align(center, output)
  }
}

// Drawing of the sail for the task
#let picture = canvas(length: .72cm, {
  td.coord-system(size: (8, 6, 7), angle: -28deg, depth: .45, grid: ("xy",))
  for (x, y, z) in (P, Q, R) {
    draw.line((x, y, 0), (x, y, z), stroke: gray.darken(40%) + 1.8pt)
  }
  draw.line(P, Q, R, close: true,
    fill: orange.transparentize(55%), stroke: orange.darken(30%) + 1pt)
  td.point(P, label: $P$)
  td.point(Q, label: $Q$, label-anchor: "north-west")
  td.point(R, label: $R$)
})

// ---------- Task ----------

#align(center)[
  #text(15pt)[*Shade Sail*]

  Analytic geometry #sym.dot.c Practice task in the style of the German Abitur
  #sym.dot.c 25 marks

  #text(.9em)[Author: drei]
]

A triangular shade sail is stretched over the terrace of a café. Its corners
$P#pt(P)$, $Q#pt(Q)$ and $R#pt(R)$ are attached to the tops of three vertical masts.
The sail is modelled as a flat surface that lies in the plane $E$. The ground lies in
the $x_1 x_2$-plane. One unit of length corresponds to one metre.

#align(center, picture)

#part("a", 4)[
  Determine an equation of the plane $E$ in Cartesian form. \
  #text(.9em)[(For checking: $E: x_1 + 2 x_2 + 2 x_3 = 18$)]
]
#part("b", 5)[
  Calculate the interior angle of the sail at corner $Q$. Show that the area of the
  sail is $18 thin "m"^2$.
]
#part("c", 3)[
  For rainwater to drain off well, the sail should be inclined to the ground by at
  least $20 degree$. Check whether this condition is met.
]
#part("d", 3)[
  There is a patio heater at the point $H#pt(H)$. It must be at least
  $2.5 thin "m"$ away from the sail. Investigate whether this distance is kept.
]
#part("e", 5)[
  At a certain time, sunlight falls in the direction of the vector
  $arrow(v) = #td.col(sun)$. There is a mark on the ground at the point $T#pt(T)$.

  Show that the mark lies in the shadow of the sail at this time.
]
#part("f", 5)[
  The attachment point $R$ can be moved along its mast. Its possible positions are
  given by $R_a (0, thin 4, thin a)$ with $0 <= a <= 5$.

  Determine the value of $a$ for which the area of the triangle $P Q R_a$ is minimal.
  State this area and explain why the triangle is right-angled in this case.
]

// ---------- Solution ----------

#if with-solution [
  #pagebreak()
  #align(center, text(15pt)[*Solution*])
  #show math.frac: math.display

  #if with-code [
    The blue boxes show how each step is done with `threedee`: the code on the left,
    its output on the right. All boxes use the following data:

    #block(width: 100%, inset: 8pt, radius: 3pt, fill: box-fill, raw(
      block: true, lang: "typ",
      "#let P = (6, 0, 6)
#let Q = (6, 4, 2)
#let R = (0, 4, 5)
#let H = (3, 0, 3)        // patio heater
#let T = (2, 5, 0)        // mark on the ground
#let sun = (-1, 1, -2)    // direction of the sunlight
#let E = ((1, 2, 2), 18)  // plane (n, d), result of a)",
    ))

    The functions `num` and `deg` round numbers and angles, and `pt` displays the
    coordinates of a point. They are defined at the beginning of this file.
  ]

  #solution("a")[
    $arrow(P Q) times arrow(P R) = #td.col((0, 4, -4)) times #td.col((-6, 4, -1))
      = #td.col((12, 24, 24)) = 12 dot #td.col((1, 2, 2))$

    With the normal vector $arrow(n) = #td.col((1, 2, 2))$ and the point $P$ we get
    $d = 6 + 2 dot 0 + 2 dot 6 = 18$, so
    $ E: x_1 + 2 x_2 + 2 x_3 = 18. $

    #code-box(`#let PQ = td.vec-sub(Q, P)
#let PR = td.vec-sub(R, P)
#let cross = td.cross-product(PQ, PR)
#let n = td.vec-scale(cross, 1 / 12)
#let (n, d) = td.plane-from-point(P, n)

$arrow(P Q) times arrow(P R) = #td.col(cross)$

$arrow(n) = #td.col(n), quad d = #num(d)$`)
  ]

  #solution("b")[
    $cos beta = (arrow(Q P) dot arrow(Q R)) / (|arrow(Q P)| dot |arrow(Q R)|)
      = 12 / (sqrt(32) dot sqrt(45)) = 1 / sqrt(10)$, so $beta approx 71.6°$.

    #code-box(`#let QP = td.vec-sub(P, Q)
#let QR = td.vec-sub(R, Q)
#let cos-beta = (td.dot-product(QP, QR)
  / (td.norm(QP) * td.norm(QR)))

$arrow(Q P) dot arrow(Q R)
  = #num(td.dot-product(QP, QR))$

$beta approx #deg(calc.acos(cos-beta))$`)

    $A = 1/2 dot |arrow(P Q) times arrow(P R)|
      = 1/2 dot sqrt(12^2 + 24^2 + 24^2) = 1/2 dot 36 = 18$

    The area of the sail is $18 thin "m"^2$.

    #code-box(`#let cross = td.cross-product(
  td.vec-sub(Q, P), td.vec-sub(R, P))

$A = #num(td.norm(cross) / 2)$`)
  ]

  #solution("c")[
    The angle of inclination is the angle between $E$ and the $x_1 x_2$-plane, whose
    normal vector is #box($arrow(n)_0 = #td.col((0, 0, 1))$).

    $cos phi = (|arrow(n) dot arrow(n)_0|) / (|arrow(n)| dot |arrow(n)_0|)
      = 2 / 3$, so $phi approx 48.2°$.

    The sail is inclined by more than $20 degree$, so the condition is met.

    #code-box(`#let (n, d) = E
#let n0 = (0, 0, 1)
#let cos-phi = (calc.abs(td.dot-product(n, n0))
  / (td.norm(n) * td.norm(n0)))

$phi approx #deg(calc.acos(cos-phi))$`)
  ]

  #solution("d")[
    Distance of $H$ from the plane $E$, using the point-plane distance formula:

    $d(H, E) = (|3 + 2 dot 0 + 2 dot 3 - 18|) / sqrt(1^2 + 2^2 + 2^2)
      = 9 / 3 = 3$

    The plane $E$ itself is already $3 thin "m"$ away from the heater. The sail is part
    of $E$, so its distance is at least as large. The minimum distance of
    $2.5 thin "m"$ is kept.

    #code-box(`#let (n, d) = E
#let distance = (calc.abs(
  td.dot-product(n, H) - d) / td.norm(n))

$d(H, E) = #num(distance)$

#if distance >= 2.5 [Distance is kept] else [
  Distance is too small]`)
  ]

  #solution("e")[
    Trace the ray of light through $T$ backwards:
    $g: arrow(x) = #td.col(T) + t dot #td.col(sun)$.

    Substituting into $E$ gives $(2 - t) + 2 (5 + t) + 2 (-2 t) = 18$, so
    $12 - 3 t = 18$ and $t = -2$. The point of intersection is $X#pt((4, 3, 4))$. Since
    $t < 0$, the light reaches $X$ first and then $T$.

    #code-box(`#let hit = td.intersect-line-plane(
  (T, sun), E)

$t = #num(hit.t)$

$X#pt(hit.point)$`)

    It remains to check whether $X$ lies inside the triangle $P Q R$. We set
    $arrow(O X) = arrow(O P) + r dot arrow(P Q) + s dot arrow(P R)$:

    $#td.col((4, 3, 4)) = #td.col(P) + r dot #td.col((0, 4, -4))
      + s dot #td.col((-6, 4, -1))$

    The first row gives $s = 1/3$, and the second row then gives $r = 5/12$. The third
    row is satisfied: #box($6 - 4 dot 5/12 - 1/3 = 4$).

    Since $r >= 0$, $s >= 0$ and $r + s = 3/4 <= 1$, the point $X$ lies inside the
    triangle $P Q R$. The mark is therefore in the shadow of the sail.

    #code-box(`#let X = (4, 3, 4)
#let PQ = td.vec-sub(Q, P)
#let PR = td.vec-sub(R, P)
#let PX = td.vec-sub(X, P)
// PQ has x1-coordinate 0, so find s first
#let s = PX.at(0) / PR.at(0)
#let r = (PX.at(1) - s * PR.at(1)) / PQ.at(1)

$s approx #num(s), quad r approx #num(r)$

$r + s = #num(r + s)$`)

    The drawing shows the sail, its shadow and the ray of light through $T$:

    #code-box(`// Shadow: ray of light meets the ground
#let ground = ((0, 0, 1), 0)
#let shadow(p) = td.intersect-line-plane(
  (p, sun), ground).point
#let X = (4, 3, 4)

#canvas(length: .37cm, {
  td.coord-system(
    size: ((-3, 8), 8, 7), angle: -28deg,
    depth: .45, grid: ("xy",))
  // Shadow and masts
  draw.line(..(P, Q, R).map(shadow),
    close: true, stroke: gray,
    fill: gray.transparentize(50%))
  for (x, y, z) in (P, Q, R) {
    draw.line((x, y, 0), (x, y, z),
      stroke: gray + 1.5pt)
  }
  // Sail
  draw.line(P, Q, R, close: true,
    stroke: orange,
    fill: orange.transparentize(55%))
  td.point(P, label: $P$)
  td.point(Q, label: $Q$,
    label-anchor: "north-west")
  td.point(R, label: $R$)
  // Ray of light
  draw.line(X, T, stroke: red + 1pt)
  td.point(X, fill: red, label: $X$)
  td.point(T, fill: red, label: $T$,
    label-anchor: "north")
})`, always: true)
  ]

  #solution("f")[
    $arrow(P Q) times arrow(P R_a) = #td.col((0, 4, -4)) times #td.col((-6, 4, $a - 6$))
      = #td.col(($4 a - 8$, 24, 24))$

    $A(a) = 1/2 dot sqrt((4 a - 8)^2 + 24^2 + 24^2)$

    The expression under the root is minimal when $(4 a - 8)^2 = 0$, that is, for
    $a = 2$. This value lies in the permitted range.

    $A(2) = 1/2 dot sqrt(2 dot 24^2) = 12 sqrt(2) approx 16.97$

    The minimal area is approximately $16.97 thin "m"^2$.

    For $a = 2$ we have
    $arrow(Q P) dot arrow(Q R_2) = #td.col((0, -4, 4)) dot #td.col((-6, 0, 0)) = 0$,
    so the triangle has a right angle at $Q$.

    #if with-code [A table of values confirms the minimum:]

    #code-box(`#let area(a) = {
  let PQ = td.vec-sub(Q, P)
  let PR = td.vec-sub((0, 4, a), P)
  td.norm(td.cross-product(PQ, PR)) / 2
}

#table(
  columns: 2, inset: 4pt,
  [$a$], [$A(a)$],
  ..range(6).map(a =>
    (num(a), num(area(a)))).flatten(),
)

#let QP = td.vec-sub(P, Q)
#let QR2 = td.vec-sub((0, 4, 2), Q)
$arrow(Q P) dot arrow(Q R_2)
  = #td.dot-product(QP, QR2)$`)
  ]
]
