// scripting school math: a short tutorial for the threedee library.
// Every example is run exactly as shown. You can change it right here or copy
// it into a file of your own.

#import "@preview/cetz:0.5.2": canvas, draw
#import "@preview/threedee:0.1.0" as td

#set document(title: "scripting school math", author: "drei")
#set page(paper: "a4", margin: 2cm, numbering: "1")
#set text(lang: "en", region: "GB", size: 10.5pt)
#set par(spacing: 1em)
#set heading(numbering: "1.")
#set table(stroke: .5pt + gray, inset: 5pt)
#show heading: set block(above: 1.6em, below: .8em)

#let panel(body, color: luma(245)) = block(
  fill: color, inset: 8pt, radius: 3pt, width: 100%, breakable: false, body,
)
#let output(code) = eval(
  code.text, mode: "markup", scope: (td: td, draw: draw, canvas: canvas),
)

// Code on the left, result on the right
#let example(code) = block(breakable: false, above: 1.2em, below: 1.2em, grid(
  columns: (1.15fr, 1fr), gutter: 1em, align: horizon,
  panel(raw(code.text, lang: "typ", block: true)),
  align(center, output(code)),
))

#let tip(body) = panel(color: yellow.lighten(80%))[*Tip:* #body]

// Keeps a step together when there is little space left on the page
#let need(height) = {
  block(height: height, above: 0pt, below: 0pt, breakable: false)
  v(-height, weak: false)
}

#align(center)[
  #text(18pt)[*scripting school math*]

  3D geometry with threedee: a short tutorial

  #text(.9em)[Author: drei]
]

In this tutorial you solve a typical problem step by step and draw every object along
the way:

#panel(color: blue.lighten(88%))[
  The points $A(4, 0, 0)$, $B(0, 4, 0)$ and $C(0, 0, 4)$ define a plane $E$. The line
  $g$ passes through $P(1, 0, 0)$ and has the direction vector
  $arrow(v) = #td.col((0, 1, 2))$.

  Where does $g$ intersect the plane? And how far is $P$ from the plane?
]

= The first picture

Every file starts with these two lines:

#panel(raw(lang: "typ", block: true, "#import \"@preview/cetz:0.5.2\": canvas, draw
#import \"@preview/threedee:0.1.0\" as td"))

Commands with `td.` come from threedee, commands with `draw.` from CeTZ. Every drawing
goes inside a `canvas` and starts with the coordinate system. `length` is the length of
one unit, so you use it to change the size. Then come the objects, for example the
points of our problem:

#example(`#canvas(length: .75cm, {
  td.coord-system(size: (5, 5, 5))
  td.point((4, 0, 0), label: $A$,
    label-anchor: "south-east")
  td.point((0, 4, 0), label: $B$)
  td.point((0, 0, 4), label: $C$)
})`)

#need(6cm)
Use `angle` to rotate the view, and `depth` to lengthen the axis that points towards
you. This view suits our problem better:

#example(`#canvas(length: .75cm, {
  td.coord-system(
    size: (5, 5, 5),
    angle: -15deg,
    depth: .4,
  )
  td.point((4, 0, 0), label: $A$,
    label-anchor: "south-east")
  td.point((0, 4, 0), label: $B$)
  td.point((0, 0, 4), label: $C$)
})`)

#tip[`grid: false` removes the grid, and `grid: ("xy",)` keeps only the floor. The comma
is required. For negative axes, give a range such as `size: ((-2, 4), 4, 4)`.]

#need(7.5cm)
= Drawing and computing vectors

An arrow goes `from` one point `to` another. Without `from` it starts at the origin.
It is best to store coordinates with `let`:

#example(`#canvas(length: .75cm, {
  let A = (4, 0, 0)
  let B = (0, 4, 0)
  td.coord-system(
    size: (5, 5, 5), angle: -15deg, depth: .4)
  td.vector(to: A, stroke: blue)
  td.vector(to: B, stroke: blue)
  td.vector(from: A, to: B, stroke: red,
    label: $arrow(A B)$,
    label-anchor: "north")
})`)

#need(6cm)
threedee can also compute with vectors. `td.col` shows the result as a column:

#example(`#let A = (4, 0, 0)
#let B = (0, 4, 0)
#let C = (0, 0, 4)
#let AB = td.vec-sub(B, A)
#let AC = td.vec-sub(C, A)
#let n = td.cross-product(AB, AC)

$arrow(A B) = #td.col(AB), quad
 arrow(A C) = #td.col(AC)$

$arrow(n) = arrow(A B) times arrow(A C)
 = #td.col(n)$

$|arrow(A B)| =
 #calc.round(td.norm(AB), digits: 2)$`)

The vector $arrow(n)$ is perpendicular to the plane $E$. You will find more commands for
computing in the overview at the end.

#need(7.5cm)
= The plane

A plane is written as a pair `(n, d)` of a normal vector and the right-hand side.
threedee computes it directly from three points:

#example(`#let (n, d) = td.plane-from-points(
  (4, 0, 0), (0, 4, 0), (0, 0, 4))

$arrow(n) = #td.col(n), quad d = #d$`)

So the equation is $16 x_1 + 16 x_2 + 16 x_3 = 64$, or in simplest form
$x_1 + x_2 + x_3 = 4$. As a pair, this is #box(`((1, 1, 1), 4)`).

#need(6cm)
There are three commands for drawing a plane, depending on what you know about it. Here
we know the axis intercepts:

#example(`#canvas(length: .75cm, {
  td.coord-system(
    size: (5, 5, 5), angle: -15deg, depth: .4)
  td.plane-intercept(x: 4, y: 4, z: 4,
    label: $E$)
})`)

#need(6cm)
If you know two direction vectors, use `plane-param`. If you know a normal vector, use
`plane-normal`:

#example(`#canvas(length: .75cm, {
  td.coord-system(size: (4, 5, 4))
  td.plane-param(
    p: (2, 0, 1), u: (0, 2, 0), v: (-1, 0, 2),
    label: $E_1$)
  td.plane-normal(
    p: (0, 3.5, 2), n: (1, 1, 1), size: 1.2,
    label: $E_2$,
    fill: green.transparentize(70%),
    normal-stroke: black)
})`)

#tip[`plane-param` only draws from the point `p` in the direction of the two vectors.
With `both-sides: true` the plane extends to both sides.]

#need(7.5cm)
= The line

A line is a pair `(p, v)` of a position vector and a direction vector. `extent` sets the
values of $t$ for which it is drawn:

#example(`#canvas(length: .75cm, {
  td.coord-system(
    size: (5, 5, 5), angle: -15deg, depth: .4)
  td.line-param(
    p: (1, 0, 0),
    v: (0, 1, 2),
    extent: (0, 1.8),
    ends: .5,
    label: $g$,
  )
})`)

The green arrow is the direction vector, and the grey dot is the point $P$. Hide them
with #box(`show-vector: false`) and #box(`show-point: false`). `ends` is the length of
the dashed ends.

#need(7.5cm)
= The point of intersection

Now we bring both together. `td.intersect-line-plane` computes how the line and the
plane are related:

#example(`#let g = ((1, 0, 0), (0, 1, 2))
#let e = ((1, 1, 1), 4)
#let r = td.intersect-line-plane(g, e)

#if r.type == "point" [
  They meet at $S = #td.col(r.point)$
  for $t = #r.t$.
] else if r.type == "contained" [
  The line lies in the plane.
] else [
  The line is parallel to the plane.
]`)

#need(6cm)
`r.type` tells you the relative position, and `r.point` is the point of intersection.
You can draw it straight away without retyping it:

#example(`#canvas(length: .75cm, {
  let g = ((1, 0, 0), (0, 1, 2))
  let e = ((1, 1, 1), 4)
  let r = td.intersect-line-plane(g, e)
  let (p, v) = g

  td.coord-system(
    size: (5, 5, 5), angle: -15deg, depth: .4)
  td.plane-intercept(x: 4, y: 4, z: 4)
  td.line-param(p: p, v: v,
    extent: (0, 1.8), ends: .5, label: $g$)
  td.point(r.point, radius: .1,
    fill: red, label: $S$)
})`)

#need(4cm)
Use `td.intersect-lines` to compare two lines and `td.intersect-planes` for two planes.
They work in the same way:

#table(
  columns: (auto, 1fr),
  table.header[*Command*][*Possible values of `type`*],
  [`intersect-lines(g, h)`], [`"point"`, `"identical"`, `"parallel"`, `"skew"`],
  [`intersect-line-plane(g, e)`], [`"point"`, `"contained"` (lies in the plane), `"parallel"`],
  [`intersect-planes(e, f)`], [`"line"` (line of intersection in `line`), `"identical"`, `"parallel"`],
)

#need(7.5cm)
= The distance

To find the distance from $P$ to the plane, you need the perpendicular: a line through
$P$ in the direction of the normal vector. It meets $E$ at the foot $F$ of the
perpendicular.

#example(`#let P = (1, 0, 0)
#let e = ((1, 1, 1), 4)
#let h = (P, e.at(0))
#let F = td.intersect-line-plane(h, e).point
#let PF = td.vec-sub(F, P)

$F = #td.col(F)$

$|arrow(P F)| =
 #calc.round(td.norm(PF), digits: 2)$`)

#example(`#canvas(length: .75cm, {
  let P = (1, 0, 0)
  let F = (2, 1, 1)
  td.coord-system(
    size: (5, 5, 5), angle: -35deg, depth: .4)
  td.plane-intercept(x: 4, y: 4, z: 4)
  draw.line(P, F,
    stroke: (paint: red, dash: "dashed"))
  td.point(P, label: $P$,
    label-anchor: "north-east")
  td.point(F, fill: red, label: $F$)
})`)

This solves the problem: the line intersects the plane at $S(1, 1, 2)$, and $P$ is
$sqrt(3) approx 1.73$ away from it.

#need(7.5cm)
= Solids

There are ready-made commands for solids. A house consists of a cuboid with a pyramid as
its roof:

#example(`#canvas(length: .75cm, {
  td.coord-system(
    size: (4, 5, 5), angle: 20deg, depth: .4,
    grid: ("xy",))
  td.cuboid(
    corner: (0, 1, 0),
    u: (3, 0, 0), v: (0, 3, 0), w: (0, 0, 2),
    fill: blue.transparentize(85%))
  td.pyramid(
    a: (0, 1, 2), b: (3, 1, 2),
    c: (3, 4, 2), d: (0, 4, 2),
    tip: (1.5, 2.5, 4),
    fill: orange.transparentize(75%))
})`)

#need(6cm)
Draw a tetrahedron with `td.tetrahedron(a: …, b: …, c: …, d: …)`. For other shapes, use
`draw.line` with `close: true` and a colour in `fill`:

#example(`#canvas(length: .75cm, {
  td.coord-system()
  draw.line(
    (0, 1, 0), (0, 3, 0), (0, 3, 1),
    (0, 2, 2), (0, 1, 1),
    close: true,
    fill: green.transparentize(70%),
  )
})`)

#tip[Whatever comes later in the code is drawn on top. So draw the faces at the back
first, and use `transparentize` to make fills see-through.]

#need(5cm)
= Try it yourself

+ Draw a cuboid with edge lengths 3, 2 and 1 that starts at the origin. Label the corner
  opposite the origin $G$.
+ Where does the line $h: arrow(x) = #td.col((0, 0, 1)) + t dot #td.col((1, 1, 0))$
  intersect the plane $E$?
+ Find the line of intersection of $E$ and the plane $x_1 - x_2 = 0$.

The solutions are on the last page.

#pagebreak(weak: true)
= All commands at a glance

#table(
  columns: (auto, 1fr),
  table.header[*Drawing*][*Meaning*],
  [`coord-system()`], [axes, grid and view, always first],
  [`point(p)`], [point, size set with `radius`],
  [`vector(from:, to:)`], [arrow],
  [`line-param(p:, v:)`], [line],
  [`plane-param(p:, u:, v:)`], [plane with two direction vectors],
  [`plane-normal(p:, n:)`], [plane with a normal vector, size set with `size`],
  [`plane-intercept(x:, y:, z:)`], [plane with axis intercepts],
  [`cuboid(corner:, u:, v:, w:)`], [cuboid],
  [`pyramid(a:, b:, c:, d:, tip:)`], [pyramid],
  [`tetrahedron(a:, b:, c:, d:)`], [tetrahedron],
)

All of them accept `stroke` for the lines, and points, planes and solids also accept
`fill`. Points, vectors, lines and planes also have `label` and `label-anchor`. The
anchor is the side of the label that touches the object: with `"north"` the label is
below it.

#table(
  columns: (auto, 1fr),
  table.header[*Computing*][*Meaning*],
  [`vec-add(u, v)`, `vec-sub(u, v)`], [sum, difference],
  [`vec-scale(v, k)`], [vector times a number],
  [`dot-product(u, v)`, `cross-product(u, v)`], [dot product, cross product],
  [`norm(v)`, `normalize(v)`], [length, unit vector],
  [`rotate-around(v, axis, angle)`], [rotation around an axis, angle e.g. `90deg`],
  [`col(v, digits: 2)`], [show a vector as a column],
  [`plane-from-point(p, n)`], [plane `(n, d)` from a point and a normal vector],
  [`plane-from-points(a, b, c)`], [plane `(n, d)` from three points],
  [`intersect-lines`, `intersect-line-plane`, `intersect-planes`], [relative position, intersections],
)

#pagebreak()
#heading(numbering: none)[Solutions]

*Exercise 1*
#example(`#canvas(length: .75cm, {
  td.coord-system()
  td.cuboid(
    u: (3, 0, 0), v: (0, 2, 0), w: (0, 0, 1))
  td.point((3, 2, 1), label: $G$)
})`)

*Exercise 2*
#example(`#let h = ((0, 0, 1), (1, 1, 0))
#let e = ((1, 1, 1), 4)
#let r = td.intersect-line-plane(h, e)

$t = #r.t, quad S = #td.col(r.point)$`)

*Exercise 3*
#example(`#let e = ((1, 1, 1), 4)
#let f = ((1, -1, 0), 0)
#let (p, v) = td.intersect-planes(e, f).line

$arrow(x) = #td.col(p) + t dot #td.col(v)$`)
