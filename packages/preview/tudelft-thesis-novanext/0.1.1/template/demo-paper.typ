#import "@preview/unify:0.8.1": qty, num
#import "@preview/cetz:0.5.3": canvas, draw
#import "@preview/tudelft-thesis-novanext:0.1.1": *
#import "@preview/nomos:0.1.0": *
#import "@preview/drafting:0.2.2": inline-note

#show: sub-document
#let sinc = math.op("sinc")
#let uppi = $upright(pi)$

= Demo Paper<awe>
This chapter demonstrates some common features you may need when writing an article.
Due to the command `#show: sub-document`, the chapter can be compiled as a standalone document, as well as included in the thesis. In the latter case, it will follow the lay-out of the rest of the thesis.

== Math
Typst has great support for typesetting math, including numbers and units. In the following, some features will be demonstrated, which come in handy when writing a thesis.

=== Numbers and units
<sec:math-numbers-units>
By default, all Latin letters, as well as lower case Greek is italicized in math, in line with British / American typesetting tradition. Nowadays, international norms state that only quantities#footnote[Quantities are numbers with units, such as the (constant) speed of light in vacuum, but also the (variable) speed of an aircraft.] @ISO80000-1[§ 7.1.1] and variables#footnote[Variables include the speed of an aircraft and 'any random function' written as $f(x)$, but not the constant numbers in the equation $upright(e^(i pi)) + 1 = 0$, or the Bessel function of the first kind $upright(J)_alpha$.] @ISO80000-2[§ 4] should be italicized. This means we will have to do some adjustments to the typesetting to get the following expressions correct.

The reduced Planck constant represents a very small amount of energy, and is defined as
// not that `uppi` was defined above.
$ planck := h / (2 uppi) approx qty(105.4571817e-36, "J s"), $
where the Plank constant itself is
$ h := qty(662.607015e-36, "J s") $
and the Archimedes constant, which is a number, is
$ uppi approx num(3.1415926535897932384626433) $

#show math.integral: math.limits.with(inline: false)
#add-ncl-silent("sinc", "normalised sinc function", unit: "-", sec: "Functions") 
This is a slightly more involved mathematical expression:
#add-ncl-silent($uppi$, [Archimedes' constant ($approx 3.14159$)], unit: "-", sec: "Greek") 
#add-ncl-silent($x$, "coordinate", unit: "m", sec: "Latin")
$ uppi/2 = integral_0^infinity sinc x dif x, $ <eq:int-sinc>
where
$ sinc(x) := cases(
  0 & "at" x = 0,
  (frak(I) upright(e)^(upright(i) x)) / x & "elsewhere"
) $ <eq:def-sinc>

=== Vector expressions
Gauss's law can be written in integral form as
$ integral.surf_(upright(partial) italic(Omega)) bold(E) dot upright(d)bold(S) = 1/epsilon_0 integral.triple_italic(Omega) rho upright(d)V. $

Einstein notation is a compact way to write vector and matrix expressions. The following expression would be a lot longer if all the implicit summations were written out in full.

#let partial = $upright(std-partial)$
The time evolution equation of Reynolds stress is given by #cite(<Chou1945>, form: "prose"):
$ (partial overline(u_i^prime u_j^prime)) / (partial t)
  + overline(u)_k (partial overline(u_i^prime u_j^prime)) / (partial x_k) =
  -overline(u_i^prime u_k^prime) (partial overline(u)_j) / (partial x_k)
  -overline(u_j^prime u_k^prime) (partial overline(u)_i) / (partial x_k)
  +overline( p^prime / rho ((partial u_i^prime) / (partial x_j) + (partial u_j^prime) / (partial x_i)) )
  - partial / (partial x_k) ( overline(u_i^prime u_j^prime u_k^prime)
       + ... \ (overline(p^prime u_i^prime)) / rho upright(delta)_(j k) 
       + (overline(p^prime u_j^prime)) / rho upright(delta)_(i k)
       - nu (partial overline(u_i^prime u_j^prime)) / (partial x_k) )
  - 2 nu overline((partial u_i^prime) / (partial x_k) (partial u_j^prime) / (partial x_k)) $

== Common elements
=== Figures
Don't worry about the placements of figures for now.
Typst will decide where the figures fit best.


#figure(
  placement: auto,
  grid(
    columns: 2,
    align: center + horizon,
    row-gutter: 2mm,
    column-gutter: 10mm,
    canvas({
      import draw: *
      polygon((0, 0), 3, angle: -90deg, radius: 4.5em,
        stroke: (paint: red, thickness: 10pt, cap: "round", join: "round"))
      content((0, 0), box(align(center)[Missing \ Figure]), name: "text")
      content((5em, -2em), box(align(left,inline-note[Additional explanation for \ the placeholder can be added])),
        anchor: "text")
    }),
    include("mass-spring.typ"),
    "a: striking graph",
    "b: insightful schematic",
  ),
  caption: [
    These  awesome  results  show  our  hypothesis  is  correct.
    In Typst, figures do not float like in LaTeX. When a figure appears at the end of a page causing an ugly gap on the previous page, you can give `#figure` the argument `placement: top` or `placement: bottom` to move it to the top or bottom of a page.
  ],
)

==== File formats
Figures can be stored in different file formats.
Typst can handle various formats#footnote[https://typst.app/docs/reference/visualize/image/#parameters-format], described in the following.
Vector formats such as portable document format (pdf) and scalable vector graphics (svg) are ideal for diagrams and figures with not too many data points.
Text in these formats is searchable (and selectable) within the document.
It's more straightforward to make the font size match the main document than when using bitmap formats.
Bitmaps can also be encapsulated, which at times is very convenient.

Normal list.
- Text
 - Math
  - Layout

Automatically numbered:
+ Preparations
 + Analysis
+ Conclusions

Dictionary-like list:
/ Ligature: A merged glyph.
 / Kerning: A spacing adjustment
  between two adjacent letters.

#figure({
  import "@preview/zero:0.6.0": format-table
  import "@preview/booktabs:0.0.4": toprule, midrule, bottomrule
  show table: format-table(none, auto, auto)
  table(
    columns: 3,
    align: (left, center, center),
    toprule(),
    $n$, $α$, $β$,
    midrule(),
    [one], [3.45], [-11.1e6.7],
    [twelve], [34.5], [-1.11],
    bottomrule(),
  )},
  placement: auto,
  caption: [Some optimistic numbers]
)

#figure({
  import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
  import fletcher.shapes: diamond
  diagram(
    node-stroke: 1pt,
    node((0,0), [Start], corner-radius: 2pt, extrude: (0, 3)),
    edge("-|>"),
    node((0,1), align(center)[
      Hey, wait,\ this flowchart\ is a trap!
    ], shape: diamond),
    edge("d,r,u,l", "-|>", [Yes], label-pos: 0.1)
  )},
  placement: auto,
  caption: [A flow chart, found on https://xkcd.com/1195/
    #footnote[
      Actually: https://github.com/cetz-package/cetz-plot/blob/master/gallery/line.typ
    ]
  ]
) <diagram>

== Cross-referencing
@diagram on #ref(<diagram>, form: "page") has a footnote.

@eq:int-sinc[Eqs.] and @eq:def-sinc[] are in @sec:math-numbers-units.

== Citing literature
Undissolved sugar gathers in the middle of a stirred cup of tea. This process can be explained by a secondary flow due to the higher rate of rotation on the surface, compared to the bottom
#cite(<Einstein1926>, supplement: "fig. 1").

#{
  // name of the thesis author should be bold, which can be realised as follows:
  show "A. Einstein": [*A. Eistein*]
  // some ad-hoc fix:
  show "~": [~]
  show bibliography: set heading(level: 2)
  bibliography(
    "typst.bib",
)}
