// inline-frac-table.typ: regression example for inline-fraction line bounds,
// display-math preservation, and non-justified table typography.
// To compile against a local checkout without modifying this import:
//   mkdir -p /tmp/scholia-pkg/preview/scholia
//   ln -sfn "$PWD" /tmp/scholia-pkg/preview/scholia/0.2.0
//   typst compile --package-path /tmp/scholia-pkg examples/inline-frac-table.typ
#import "@preview/scholia:0.2.0": *

#show: scholia.with(
  // theme: "dark",   // light (default) | dark (slate)
  // prose: "book",   // notes (default) | book (first-line indent, tight)
)

= Inline Fractions in Justified Prose

Consider a dense justified paragraph that places tall inline fractions across
consecutive wrapped lines: the rational weight $(x^2 + 1)/(y^2 + 1)$, the
explicit form $frac(alpha + beta, gamma + delta)$, the continued fraction
$1 / (1 + (a + b)/(c + d))$, the step size $eta = (L + mu)/(2 L mu)$, the
variance ratio $(sigma_1^2 + sigma_2^2)/(n_1 + n_2)$, the fractional exponent
$x^(1/2)$ alongside the Gaussian kernel $e^(-x^2 / (2 sigma^2))$, the square
root $sqrt((a + b)/(c + d))$, and the partial sum $sum_(k=1)^n 1/k^2$. Every
line containing a stacked fraction should expand cleanly by glyph bounds with
no vertical overlap between adjacent numerators and denominators.

By contrast, an ordinary justified paragraph with inline mathematics that does
not contain stacked fractions keeps standard line spacing: let $x_1, x_2 in bb(R)^n$,
bound the gradient norm $||nabla f(x_t)||^2 <= 2 L (f(x_t) - f^*)$, and track
the slashed rate $O(1 slash t)$ across iterations $t = 1, 2, dots, T$ without
inflating line height.#sidenote[In the narrow margin, inline fractions such as
$eta = 1/(2 L)$ and the contraction ratio $(L - mu)/(L + mu)$ also avoid
colliding across wrapped lines.]

= Environments and Display Equations

#note[
  Inside an intuition block, inline fractions like $1/(1 + lambda)$ and
  $(f(x_k) - f^*)/(f(x_0) - f^*)$ wrap cleanly across lines while keeping the
  lighter sans voice legible.
]

#definition[condition number and step ratio][
  For a $mu$-strongly convex, $L$-smooth function $f: bb(R)^n -> bb(R)$, define
  the condition number $kappa = L/mu$ and the damped step ratio
  $rho = (kappa - 1)/(kappa + 1) = (L - mu)/(L + mu)$. Display equations remain
  untouched by the inline bounds rule:
  $
    f(x_(t+1)) - f^* <= ((L - mu) / (L + mu))^2 (f(x_t) - f^*),
    quad "with" quad
    eta^* = 2 / (L + mu).
  $
] <def:cond>

#theorem[multi-step contraction][
  Under the hypotheses of @def:cond, choosing $eta = 2/(L + mu)$ yields the
  per-iteration error factor $(kappa - 1)/(kappa + 1)$ and the root-level bound
  $||x_t - x^*|| <= sqrt(L/mu) ((kappa - 1)/(kappa + 1))^t ||x_0 - x^*||$.
] <thm:contract>

#proof[
  Expand the quadratic upper bound with $1/(2 L)$ and substitute the nested
  ratio $(1 - mu/L)/(1 + mu/L)$ into the display derivation:
  $
    ||x_(t+1) - x^*||^2
    &= ||x_t - x^*||^2 - 2 eta ⟨ nabla f(x_t), x_t - x^* ⟩ + eta^2 ||nabla f(x_t)||^2 \
    &<= (1 - (2 eta mu L) / (mu + L)) ||x_t - x^*||^2 + eta (eta - 2 / (mu + L)) ||nabla f(x_t)||^2.
  $
  Setting $eta = 2/(mu + L)$ removes the second term and leaves
  $((L - mu)/(L + mu))^2 ||x_t - x^*||^2$.
]

#example[two-point step comparison][
  Compare the conservative step $eta_1 = 1/L$ with the optimal step
  $eta_2 = 2/(L + mu)$ when $L = 10$ and $mu = 2$: the contraction ratios are
  $1 - 2/10 = 4/5$ versus $(10 - 2)/(10 + 2) = 2/3$.
]

#yourturn[
  Verify that the momentum parameter $beta = (sqrt(kappa) - 1)/(sqrt(kappa) + 1)$
  reduces to $beta = (sqrt(L/mu) - 1)/(sqrt(L/mu) + 1)$ and write the resulting
  step size: $alpha = #fillin(width: 2.2cm)$.
  #workspace(n: 1)
]

#remark[
  Inline fractions inside unboxed remarks, such as $1/(2 sqrt(t))$ and
  $(p + q)/(r + s)$, inherit the exact same bounds adjustment.
]

= Tables in Justified Body Text

Body paragraphs in Scholia are fully justified, which works well in prose but
stretches narrow table columns. Scholia sets `show table: set par(justify: false)`
by default so table cells stay ragged-right while surrounding prose stays justified.

#table(
  columns: (auto, 1fr),
  stroke: none,
  table.header[#label-it[case]][#label-it[standalone table cell wrapping]],
  table.hline(stroke: 0.4pt),
  [Default table], [Narrow cell descriptions remain ragged-right with even word spacing even though surrounding body paragraphs are fully justified.],
  [With fraction], [Inline ratios such as $(L - mu)/(L + mu)$ and $1/(2 L)$ inside table cells keep clear vertical bounds without squeezing neighbouring rows.],
)

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: left,
    stroke: none,
    table.header[#label-it[method]][#label-it[step / rate]][#label-it[behaviour in narrow cells]],
    table.hline(stroke: 0.4pt),
    [Gradient descent], [$eta = 1/L$, $O(1/t)$], [Steady monotone decrease without extra momentum parameters or line search tuning.],
    [Heavy ball], [$beta = (sqrt(kappa) - 1)/(sqrt(kappa) + 1)$], [Accelerates strongly convex quadratics with an explicit spectral contraction bound.],
    [Nesterov], [$O(1/t^2)$], [Evaluates the gradient at an extrapolated lookahead point before taking the step.],
  ),
  caption: [Default Scholia table typography inside a figure: cells are ragged-right (not stretched) and inline fractions keep clear line spacing.],
) <tab:rates>

User overrides remain straightforward: scoping `#show table: set par(justify: true)`
re-enables full justification for a specific table when desired.

#{
  show table: set par(justify: true)
  table(
    columns: (auto, 1fr),
    stroke: none,
    table.header[#label-it[scope]][#label-it[override check]],
    table.hline(stroke: 0.4pt),
    [Opt-in justified], [This scoped table re-enables justification via `#show table: set par(justify: true)` after `#show: scholia`, confirming defaults stay easy to override.],
  )
}
