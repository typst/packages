#import "@preview/crisp-econ:0.2.0": *
#import "sales.typ": sales-plot, windows, two-decimals

#let mode = sys.inputs.at("mode", default: "working-paper")
#show: econ-paper.with(
  mode: mode,
  title: [Temporary Price Cuts and the Timing of Purchases],
  authors: (
    (
      name: "Mira Chen",
      affiliation: "Northbridge University",
      note: link("mailto:chen@example.org"),
    ),
    (
      name: "Daniel Reyes",
      affiliation: "Lakeview School of Business",
      note: link("mailto:reyes@example.org"),
    ),
  ),
  date: "December 2026",
  abstract: [
    How much of a retailer's sales gain during a promotion survives the return
    to regular prices? We simulate a one-week coffee sale in eight pairs of
    grocery stores. Stores offering the discount sell 24 extra packs each
    during the sale, then 18 fewer packs over the next three weeks relative
    to their partners. The four-week gain is six packs per store. Its 95%
    confidence interval includes zero.
  ],
  keywords: ("Sales promotions", "Purchase timing", "Retail demand"),
  jel-codes: ("D12", "L81", "M31"),
  disclosures: if mode == "jf" [
    *Mira Chen* \ _Insert individual disclosure._

    *Daniel Reyes* \ _Insert individual disclosure._
  ],
)

A customer who buys two packs of coffee on sale may skip the coffee aisle
next week. Both decisions affect the grocer's orders. Only the first shows
up in a report on the week of the sale.

#cite(<gupta1988>, form: "prose") distinguishes changes in purchase timing,
quantity, and brand choice. A household that buys more coffee at a discount
can draw on its pantry in later weeks @hendel2006. We use a numerical
example to show how the length of the sales window affects the grocer's
estimate of the gain.

= Measuring the sales gain

We simulate eight pairs of stores. One store in each pair cuts its price
for a week while its partner keeps the regular price. For each pair _i_ and
week _t_, let #math.equation(alt: "d sub i t", $d_(i t)$) denote sales at
the discount store less sales at its partner. We sum these differences from
the sale week (week zero) through week _h_ and average across pairs.
#math.equation(
  block: true,
  alt: "The gain through week h is the mean across eight pairs of the sum of weekly sales differences from zero to h.",
  $ G(h) = 1/8 sum_(i=1)^8 sum_(t=0)^h d_(i t). $,
) <eq-gain>

We compute the standard error from the eight independent pair totals in
@eq-gain. This allows sales in successive weeks at the same store to covary.

#figure(
  kind: table,
  caption: [Cumulative sales gain in packs per store],
  [
    #booktabs-table(
      columns: (1.5fr, 1fr, 1fr, 1fr, 1fr),
      align: (left, center, center, center, center),
      table.header([Window], [1 week], [2 weeks], [3 weeks], [4 weeks]),
      [Extra packs],
      ..windows.map(w => [#w.mean]),
      [],
      ..windows.map(w => [(#two-decimals(w.se))]),
      mid-rule(),
      [95% interval],
      ..windows.map(w => [\[#two-decimals(w.low), #two-decimals(w.high)\]]),
    )
    #table-note[
      _Notes:_ Each window begins with the sale. Parentheses contain
      standard errors across pairs. All sales are simulated.
    ]
  ],
) <tab-windows>

= What happens after the sale?

@tab-windows shows how quickly the initial gain shrinks. After the sale,
the stores that offered the discount sell 12 fewer packs per store than
their partners in the first week. The gap narrows to six packs in the
second week and disappears in the third.

#figure(
  kind: image,
  alt: "The weekly difference rises to 24 packs during the sale, then falls to minus 12, minus 6 and zero.",
  caption: figure.caption(position: top)[Weekly sales difference in packs per store],
  [
    #align(center, block(width: 86%, sales-plot))
    #figure-note[
      _Notes:_ Points are mean differences between paired stores. Bars show
      pointwise 95% confidence intervals based on a _t_ distribution with
      seven degrees of freedom.
    ]
  ],
) <fig-weekly>

The dip in @fig-weekly offsets three quarters of the initial gain.
At four weeks, the confidence interval runs from −1.04 to 13.04 packs.
The data are consistent with no net increase in sales.

For the grocer, ordering 24 extra packs for the month would leave 18 on
the shelf in this example. To learn whether individual customers bought
early or switched stores, the grocer would need purchase histories.

#bibliography("bibliography.bib")
