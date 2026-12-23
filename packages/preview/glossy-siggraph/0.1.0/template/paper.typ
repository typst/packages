// A worked example for one attention head. The bar chart and table share the
// same unnormalized weights. If you change them, also update the prose.
#let weights = (2, 1, 1, 1)
#let labels = ("A", "B", "C", "D")
#let share(m, others: 1) = {
  let a = m * weights.first()
  a / (a + others * weights.slice(1).sum())
}
#let mass(p, m) = m * p / (1 + (m - 1) * p)
#let fixed(x, digits) = {
  let parts = str(calc.round(calc.abs(x), digits: digits)).split(".")
  let fraction = parts.at(1, default: "")
  (if x < 0 { "−" } else { "" }) + parts.first() + "." + fraction + "0" * (digits - fraction.len())
}
#let percent(x) = [#fixed(100 * x, 1)%]

= Introduction

A camera sees a red kite against a blue sky. Suppose a vision model divides
the scene into four patches. Patch A contains the kite. The other three
patches contain sky. A query assigns the kite 40% of its attention. Now
imagine that a tiling error sends the kite patch through the model twice.
Will the two copies split the original 40%?

We can answer this question at the level of one attention head. We hold the
query fixed and copy the key and value of A after the model has encoded
position. This leaves every individual score unchanged. The extra copy
still contributes to the sum that normalizes those scores.

#figure(
  block(width: 100%, inset: (y: 2pt))[
    #set text(size: 9pt)
    #let bar(m, others) = {
      let ids = range(weights.len()).map(i => (i,) * (if i == 0 { m } else { others })).flatten()
      grid(
        columns: ids.map(i => weights.at(i) * 1fr),
        ..ids.map(i => block(
          width: 100%, height: 1.85em,
          fill: if i == 0 { rgb("#af421c") } else { rgb("#146574") },
          stroke: (x: 0.35pt + white),
          align(center + horizon, text(fill: white, weight: "bold", labels.at(i))),
        )),
      )
    }
    #grid(
      columns: (5.2em, 1fr, 3.6em),
      align: (left + horizon, left + horizon, right + horizon),
      row-gutter: 0.42em,
      ..(("Original", 1, 1), ("Copy A", 2, 1), ("Copy all", 2, 2)).map(
        ((label, m, n)) => ([#label], bar(m, n), percent(share(m, others: n))),
      ).flatten(),
    )
  ],
  caption: [Attention to the kite (A) and sky (B, C, D). Each segment spans
    one key's share. The percentages sum the segments labeled A in each row.],
) <patches>

In @patches, each copy of A receives less attention than the original,
yet the pair receives a majority. Copying every patch restores the original
balance. The difference matters when a model combines several tokens into
one and must decide how much weight to give the result.

= Counting repeated keys

== One extra patch

Scaled dot-product attention converts a score $s_i$ into a positive weight
#box[$w_i = exp(s_i)$] and divides by the sum of all weights @transformer.
Choose a score of $ln 2$ for the kite and zero for each patch of sky.
The resulting weights are #box[$2, 1, 1, 1$]. With a second kite patch, the sum
rises from five to seven. Each copy receives two sevenths of the total.
Together they receive four sevenths, or about 57.1%.

== Any number of copies

Let $p$ be the original share of A. Measure all weights in units of the
original total, so the other keys together weigh #box[$1 - p$]. With $m$ instances
of A, including the original, the group weighs $m p$. Its new share is
$ P_m = (m p) / (1 + (m - 1) p). $ <mass>

For #box[$0 < p < 1$], the group gains attention with each additional copy.
The gain shrinks as the group approaches the entire budget. To find when
the kite first receives a majority, compare $m p$ with #box[$1 - p$]. A patch
with a 40% share needs only two instances to cross this threshold.

#figure(
  block(width: 100%, inset: (y: 2pt))[
    #set text(size: 9pt)
    #let copies = (2, 3, 4, 8)
    #let cell(p, m) = {
      let total = mass(p, m)
      let tone = if total > 0.5 { rgb("#af421c") } else { rgb("#146574") }
      let distance = calc.abs(2 * total - 1)
      let shade = if distance < 0.0001 { rgb("#e8e8e8") }
        else if distance > 0.6 { tone.darken((distance - 0.6) * 60%) }
        else { tone.lighten((1 - distance) * 90%) }
      block(width: 100%, height: 1.85em, fill: shade, align(center + horizon)[
        #text(fill: if distance > 0.6 { white } else { black })[#calc.round(100 * total)%]
      ])
    }
    #grid(
      columns: (5.2em, 1fr, 1fr, 1fr, 1fr),
      align: (left + horizon, center + horizon, center + horizon, center + horizon, center + horizon),
      gutter: 1.5pt,
      [*Start*], ..copies.map(m => [*#m×*]),
      ..(0.1, 0.2, 0.4, 0.6).map(p => ([#calc.round(100 * p)%], ..copies.map(m => cell(p, m)))).flatten(),
    )
  ],
  caption: [Group share by copy count, rounded to whole percentages. Gray marks a tie.],
) <thresholds>

In @thresholds, a patch starting at 20% ties the background with four
copies and claims two thirds with eight. A patch starting at 10% still
falls short of a majority with eight copies.

= From weights to outputs

Let $v$ be the kite's value and $u$ the weighted average of sky values,
normalized over sky patches alone. Because their relative weights stay
fixed, $u$ is the same in every row of @outputs. The attention head returns
$ y_m = P_m v + (1 - P_m) u. $ <output>

#figure(
  table(
    columns: (auto, 1fr, 1fr, 1fr),
    align: (left, right, right, right),
    stroke: none,
    inset: (x: 2pt, y: 3pt),
    table.hline(stroke: 0.8pt),
    table.header([*Copies*], [*Each*], [*Group*], [*Output*]),
    table.hline(stroke: 0.45pt),
    ..(1, 2, 4, 8).map(m => {
      let p = share(m)
      ([#m], percent(p / m), percent(p), [#fixed(2 * p - 1, 3)])
    }).flatten(),
    table.hline(stroke: 0.8pt),
  ),
  caption: [Attention per copy, group share and output for #box[$v = 1$] and #box[$u = -1$].],
) <outputs>

The sign of the output flips after just one duplication. A decision rule
that predicts a kite whenever the output is positive would change its
answer without seeing another pixel. This example also explains why
inspecting only the largest individual attention weight can be misleading.
That weight falls from 40% to about 28.6% as the output moves toward the kite.

= When can we merge the copies?

== Equal keys

A group of $m$ identical keys with score $s$ contributes $m exp(s)$ to
the denominator. A single key with score #box[$s + ln m$] contributes exactly
the same amount. Give this key the arithmetic mean of the group's values
and its contribution to the numerator also matches. This is the equal-key
case of proportional attention in Token Merging @tome.

The application determines which count to keep. If a tile was read twice
by mistake, retaining one instance with its original score recovers the
intended input. If two distinct tiles happen to have identical keys, a
merged token needs the count to preserve both contributions. When all
counts increase by the same factor, the common multiplier cancels, as in
the last row of @patches. A related invariance arises in graph attention
when every neighbor is repeated equally often @cardinality.

== Unequal keys

Consider two patches with scores zero and $ln 3$ and scalar values zero
and one, respectively. Within this pair the second patch receives three
times the weight of the first. Their weighted mean is 0.75. A merged
value of 0.5 loses this preference even if the group keeps exactly the
right total weight. For a different query the preference can reverse.

The calculation assumes that the query, mask and remaining scores stay
fixed. Inserting a patch before positional encoding can change several
scores at once. Predicting how a full network responds to a repeated
region would require tracing those changes through later layers.

= Conclusion

Two copies of a kite patch can turn a 40% minority into a 57.1% majority.
The useful check when merging tokens is to compare both the total weight
of the group and the value it contributes. For equal keys, a count and an
average preserve both quantities. For unequal keys, even the average can
depend on which query is looking at the scene.
