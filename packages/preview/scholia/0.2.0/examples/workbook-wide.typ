// workbook-wide.typ: regression example for the wide/workbook layout preset,
// custom running headers, cover suppression, answer/solution aliases, and
// graceful sidenote/recall fallback without the marginalia side column.
// To compile against a local checkout without modifying this import:
//   mkdir -p /tmp/scholia-pkg/preview/scholia
//   ln -sfn "$PWD" /tmp/scholia-pkg/preview/scholia/0.2.0
//   typst compile --package-path /tmp/scholia-pkg examples/workbook-wide.typ
#import "@preview/scholia:0.2.0": *

#show: scholia.with(
  layout: "workbook", // alias for "wide": symmetric margins, no marginalia column
  header: [FIT2014 · Week 4 #h(1fr) Active-Recall Workbook],
)

#cover(
  "Finite Automata",
  subtitle: "Wide-page workbook preset with custom running header",
  author: "Eric Yang",
  date: "Semester 2, 2026",
  kicker: "FIT2014 · Workbook",
)

= Wide-Page Layout and Tables

The `layout: "workbook"` (or `"wide"`) preset disables the right `marginalia`
margin column and uses symmetric page margins so wide multi-column reference
tables, long derivations, and exercise sheets use the full text width while the
running header stays aligned above the body and absent from the cover page.

#figure(
  table(
    columns: (auto, auto, 1fr, 1fr),
    align: left,
    stroke: none,
    table.header[#label-it[model]][#label-it[memory]][#label-it[accepted class]][#label-it[closure properties]],
    table.hline(stroke: 0.4pt),
    [DFA / NFA], [Finite states], [Regular languages], [Union, intersection, complement, concatenation, Kleene star],
    [PDA], [Unbounded stack], [Context-free languages], [Union, concatenation, Kleene star (not closed under intersection)],
    [TM], [Unbounded tape], [Recursively enumerable], [Union, intersection, concatenation, Kleene star],
  ),
  caption: [Wide four-column summary table using the full workbook measure.],
) <tab:models>

== Running derivation across the full measure

For a $sigma$-sub-Gaussian random variable $X$ with $t > 0$ and any $lambda > 0$,
a wide Chernoff tail derivation uses the full measure cleanly:
$
  Pr[ |X - EE[X]| >= t ]
  = Pr[e^(lambda (X - EE[X])) >= e^(lambda t)] + Pr[e^(-lambda (X - EE[X])) >= e^(lambda t)]
  <= 2 exp((lambda^2 sigma^2) / 2 - lambda t),
$
and choosing $lambda = t / sigma^2 > 0$ yields $Pr[ |X - EE[X]| >= t ] <= 2 exp(-(t^2) / (2 sigma^2))$.

= Workbook Active-Recall Prompts

#definition[deterministic finite automaton][
  A DFA is a 5-tuple $(Q, Sigma, delta, q_0, F)$ where $delta: Q times Sigma -> Q$
  is total and a word $w in Sigma^*$ is accepted iff $hat(delta)(q_0, w) in F$.
] <def:dfa>

#yourturn[
  Construct a minimal DFA over $Sigma = {0, 1}$ accepting all binary strings
  divisible by $3$. Number of states needed: #fillin(width: 2cm).
  #workspace(n: 2)
]

#answer[
  Three states $q_0, q_1, q_2$ tracking the remainder modulo $3$, with start and
  accepting state $q_0$.
]

#solution[
  Reading bit $b in {0, 1}$ from remainder $r in {0, 1, 2}$ updates the value to
  $2 r + b$, so define $delta(q_r, b) = q_((2 r + b) mod 3)$. By induction on
  $|w|$, $hat(delta)(q_0, w) = q_(n(w) mod 3)$, which lands in $F = {q_0}$ iff
  $3 divides n(w)$.
]

#recall[In wide/workbook layouts, `recall` and `sidenote` degrade gracefully into
a quiet bordered aside block instead of clipping into a disabled margin column.]

#sidenote[The same layout also works in dark mode (`theme: "dark"`) and with
custom `margin` overrides. Omitting `header` (`header: auto`) preserves any
outer `#set page(header: ...)`, while `header: none` suppresses it explicitly.]
