#import "@preview/unofficial-uni-weimar-thesis:0.1.0": *
#import "../figures/plot.typ": plot
#import "../figures/grid.typ": grid-drawing

= Using This Template <ch:using>

This chapter shows the elements that a thesis usually needs. Keep the source
file open next to the PDF and copy what you need. Delete the chapter before you
submit. The Typst documentation at https://typst.app/docs explains every function
in detail.

== General Instructions

Title, author, date and language are set in `main.typ`. Every chapter is a
separate file in the folder `chapters`. A chapter starts on a right-hand page.
The template inserts the blank page before it if one is needed.

=== Structure

@ch:introduction introduces the topic. The chapters after it cover the state of
the art, the method, the results and their discussion. The last chapter
summarizes the findings and names open questions.

=== Page Format

The text is set in 11 pt on A4 paper, justified, with single line
spacing. Paragraphs are separated by half a blank line and are not indented. Ask
your supervisor before you change the layout.

==== Headings

Use at most three levels below the chapter. The third level is numbered, but it
does not appear in the table of contents. Write at least one sentence between two
headings.

=== Language

Write in one language throughout and set it with the argument `lang`. Prefer an
impersonal style to "I" and "we". The university publishes guidelines for
gender-sensitive language on its website.

== Figures, Tables and Listings

=== Figures

Mention every figure in the text, as done here for @fig:bridge. Typst creates the
word "Figure" and the number. Use a vector format such as SVG or PDF for drawings
and plots. Photos need at least 150 dpi in print.

#figure(
  image("../figures/bridge.jpg", width: 65%),
  caption: short-caption(
    [The Great Belt East Bridge in Denmark.],
    [The Great Belt East Bridge, Denmark (photo by DrKjaergaard, Wikimedia Commons,
      public domain). The first argument of `short-caption` is used in the list of
      figures, the second one here.],
  ),
) <fig:bridge>

Plots look best as vector graphics. @fig:plot is drawn with Typst itself. A plot from
MATLAB or Python can be included with `image` as an SVG or PDF file. Use the same font
and font size in all plots.

#figure(
  plot,
  caption: short-caption(
    [Lift coefficient over time.],
    [Lift coefficient $C_L$ over the dimensionless time. The line is the analytical
      solution, and the points are measured values.],
  ),
) <fig:plot>

Technical drawings can also be written in Typst. @fig:grid is an example. The text in
a figure should not be smaller than 8 pt.

#figure(
  grid-drawing,
  caption: [Calculation grid with the temperature $theta.alt_(i,j)^k$ at the nodes.],
) <fig:grid>

=== Tables

The caption of a table stands above it, see @tab:results.

#figure(
  block(width: 80%, table(
    columns: (2fr, 1fr, 1fr),
    align: (left, center, center),
    table.hline(),
    table.header([Model], [Value 1], [Value 2]),
    table.hline(),
    [Neural network], [75.1], [1.27],
    [Simulation], [73.1], [1.29],
    table.hline(),
  )),
  caption: [Comparison of two models.],
) <tab:results>

=== Listings

Show only code that the reader needs to see. @lst:matlab is a listing in MATLAB.
Short code such as ```matlab f = @(x) sqrt(x) + 5``` can stand in the text.

#figure(
  ```matlab
  a = zeros(1, 5);
  for i = 2:length(a)
      a(i) = a(i-1)^i;   % each value depends on the previous one
  end
  ```,
  caption: [A loop in MATLAB.],
) <lst:matlab>

=== Lists

A list is part of the text and follows its punctuation:

- the first item,
- the second item, and
- the last item.

== Equations

Variables in the text are set in math mode, for example $omega = 2 pi f$. Number
important equations and treat them as part of the sentence. The lift force is

$ F_L = 1/2 rho U^2 B C_L, $ <eq:lift>

where $rho$ is the air density, $U$ the wind speed, $B$ the width of the deck and
$C_L$ the lift coefficient. Refer to it as @eq:lift. Longer equations can be
broken and aligned:

$
  rho(theta) c(theta) (partial theta)/(partial t)
  &= nabla^upright(T) [lambda(theta) nabla theta] \
  &+ dot(W)(theta, x, t).
$ <eq:heat>

== Symbols and Acronyms

The function `newsym` prints a symbol and adds it to the list of symbols:
#newsym($chi_S$, [Sears admittance function], body: $chi_S (k)$) is the Sears
admittance function.

Acronyms are defined in `main.typ`. The function `ac` prints the long form at the
first use, as in #ac("ANN"), and the short form afterwards: #ac("ANN"). Use `acp`
for the plural, as in #acp("UAS"). Use `ace` to add an ending to the long form,
as in the #ace("VIV")['s] amplitude.

== Citations

The file `references.bib` contains the sources in BibTeX format. Cite one source
with its key, such as @Article2020, or several in a row @PartOne2021
@PartTwo2021. The file has examples for a book @Book2018, a conference paper
@Conference2019 and a dissertation @Dissertation2017.

== Units

Use SI units. The functions `num` and `quan` set numbers and units consistently:

- `num` for numbers, such as #num("12345.678") and #num("1.23e-4"), and
- `quan` for units with or without a number, such as #quan("kN/cm^2") and
  #quan("3.5e3 kN/cm^2").
