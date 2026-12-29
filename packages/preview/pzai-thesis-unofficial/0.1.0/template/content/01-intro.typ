#import "@preview/pzai-thesis-unofficial:0.1.0": subfigures

#import "@preview/algorithmic:1.0.7"
#import algorithmic: algorithm-figure, style-algorithm
#show: style-algorithm


= Introduction
This document uses several abbreviations, including the @gps, @api, and @ram.

The @gps is a satellite-based navigation system, the @api is a set of tools for building software applications, and @ram is a type of computer memory.

== Citations <sec:citations>
Details about citations are in @sec:citations.
This is a citation~@wagner2024optimized.
Here is a textual citation that shows the author's name: Wagner et al. @wagner2024optimized.
Here is an author-only citation: Wagner et al. did something useful.
You can also specify page numbers and extra info #cite(<wagner2024optimized>, supplement: "see p.  5").

This is an example of multiple citations @Bocklet2014ErlangenCLPLarge, @Bocklet2013AutomaticPhonemeAnalysis, @Bocklet2009TowardsLanguageindependenta.

== URLs
#link("https://www.example.com")[Click here to open example.com]. You can change the `link-color` configuration in the document setup if you prefer a different URL color.

== Tables

As shown in @tab:example, the data is easy to understand.

#figure(
  table(
    columns: 3,
    stroke: none,
    table.hline(stroke: 0.75pt),
    table.header([*Column 1*], [*Column 2*], [*Column 3*]),
    table.hline(stroke: 0.75pt),
    [Apple], [10], [#sym.dollar 1.00],
    [Banana], [5], [#sym.dollar 0.50],
    [Cherry], [20], [#sym.dollar 3.00],

    table.hline(stroke: 0.75pt),

    [Total], [35], [#sym.dollar 4.50],

    table.hline(stroke: 1.5pt),
  ),
  caption: [An example table],
)<tab:example>


== Figures

The `subfigure` command provides support for adding subfigures within a figure environment.
This is particularly useful when you want to include multiple images or plots, as part of a larger group, each with its own label and caption. This is a reference to @fig:mainfig.

#subfigures(
  (rect(width: 100%, height: 5.7cm, fill: luma(220)), [First Subfigure], <fig:left>),
  (rect(width: 100%, height: 5.7cm, fill: luma(220)), [Second Subfigure], <fig:right>),
  caption: [Main figure caption describing both subfigures.],
) <fig:mainfig>


== Listings
// \Cref{lst:example} is a listing:
#figure(
  ```py
  import sympy as sp

  def approaching_zero(epsilon=1e-10):
      """
      Calculates the limit of 1/x as x approaches zero from the positive side.
      """
      x = sp.Symbol('x', real=True, positive=True)
      limit_expr = 1 / x

      # Calculate the limit
      limit_result = sp.limit(limit_expr, x, epsilon)

      if limit_result == sp.oo:
          return "As x approaches zero, 1/x approaches... infinity! (wow!)"
      elif limit_result == -sp.oo:
          return "Wait, how did we get negative infinity?"
      else:
          return f"The limit is {limit_result}."

  print(approaching_zero())
  ```,
  caption: [Example],
)

== Algorithms
This is an algorithm:

#block(breakable: false)[
  #algorithm-figure(
    "Approaching Zero",
    vstroke: .5pt + luma(200),
    {
      import algorithmic: *
      Line[*Require:* Epsilon ($epsilon$) $<- 1 times 10^(-10)$]
      Line[Define a symbol $x$ such that $x > 0$]
      Assign[Define the expression $L$][$1/x$]
      Line[Compute the limit as $x -> epsilon$: $"limit_result" <- "limit"(L, x, epsilon)$]
      IfElseChain(
        $"limit_result" = oo$,
        {
          Return["As $x$ approaches zero, $1\/x$ approaches infinity!"]
        },
        $"limit_result" = -oo$,
        {
          Return["Wait, how did we get negative infinity?"]
        },
        {
          Return["The limit is $"limit_result"$. That was unexpected!"]
        },
      )
    },
  ) <alg:approaching_zero>
]
