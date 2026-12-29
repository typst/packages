#import "@preview/crisp-econ:0.1.0": *

#show: econ-paper.with(
  title: [Dynamic Labor Market Responses to Local Industrial Policy: Evidence from Panel Microdata],
  title-footnote: [We thank seminar participants for constructive comments and suggestions. All remaining errors are our own.],
  authors: (
    (
      name: "Elena Vance",
      affiliations: (
        (department: "Economics", name: "Alden University"),
      ),
      note: [Corresponding author: #link("mailto:evance@alden.edu")[evance\@alden.edu].],
    ),
    (
      name: "Marcus Lin",
      affiliations: (
        (department: "Public Policy", name: "Westfield Institute"),
      ),
      note: [Email: #link("mailto:mlin@westfield.edu")[mlin\@westfield.edu].],
    ),
  ),
  author-format: "horizontal",
  date: "December 14, 2026",
  article-url: "https://example.org/working-papers/local-industrial-policy",
  abstract: [
    This paper studies how targeted place-based investment subsidies affect local manufacturing employment and wage growth over a multi-year horizon. Exploiting staggered municipal eligibility cutoffs in a difference-in-differences event-study design, we find that treated districts experience a 3.3 percent employment gain on impact that builds to 8.0 percent four years after adoption, with no evidence of differential pre-trends. Decomposition results show that roughly two-thirds of the cumulative employment expansion reflects incumbent plant scaling rather than net entry. We outline a stylized spatial equilibrium framework that rationalizes both the gradual adjustment path and muted local wage spillovers.
  ],
  keywords: ("Industrial Policy", "Difference-in-Differences", "Local Labor Markets"),
  jel-codes: ("H25", "J23", "R11"),
)

= Introduction <sec-intro>

Place-based industrial subsidies have returned to the center of economic policy debates across advanced and emerging economies. A central empirical question is whether targeted capital incentives generate persistent gains in local employment or merely reallocate economic activity across neighboring jurisdictions. Classic analyses of market frictions and labor demand highlight that adjustment costs, informational asymmetries @akerlof1970, and local wage rigidities @card1994 can substantially alter the incidence of regional interventions.

In this paper, we evaluate a staggered municipal investment-credit program using matched employer--employee panel microdata. Following modern quasi-experimental methods @angrist2009, we estimate dynamic treatment effects over a nine-year window surrounding policy adoption. Building on cross-regional institutional evidence in #cite(<acemoglu2001>, form: "prose") and recent labor-market adjustment analyses @autor2024, our empirical strategy separates immediate investment responses from medium-run hiring dynamics.

Our main findings can be summarized in three parts. First, as shown in @fig-event-study, employment trajectories in treated and comparison districts evolve in parallel during the four years prior to policy adoption, supporting the identifying assumption. Second, @tbl-estimates demonstrates that cumulative log employment rises by 0.062 log points in the baseline two-way fixed effects specification and remains robust to state-by-year shocks and pre-treatment industry controls. Third, our conceptual framework in @sec-model clarifies why incumbent expansion dominates entry when fixed setup costs are high.#footnote[A complete replication archive containing synthetic microdata and estimation scripts is documented in the appendix.]

= Conceptual Framework <sec-model>

Consider a continuum of local labor markets indexed by $i in cal(I)$ over discrete periods $t in bb(Z)$. Each district hosts a representative tradable-goods sector with production function
$ Y_(i t) = A_(i t) K_(i t)^alpha L_(i t)^(1 - alpha), quad alpha in (0, 1), $ <eq-prod>
#par(first-line-indent: 0pt)[where $A_(i t)$ denotes local total factor productivity, $K_(i t)$ is installed capital, and $L_(i t)$ is local labor input. A place-based investment credit reduces the user cost of capital by a fraction $tau_(i t) in [0, 1)$.]

#assumption(title: [Parallel Trends])[
  In the absence of treatment, mean potential log employment $EE[ln L_(i t)(0)]$ evolves identically across eventually treated and never-treated districts conditional on district and time fixed effects.
] <asm-parallel>

Under @asm-parallel, linearizing first-order labor demand around the pre-policy steady state yields the event-study estimating equation
$ ln L_(i t) = gamma_i + delta_t + sum_(k = -4, k != -1)^(4) beta_k dot.op bb(1)[t - E_i = k] + X'_(i t) theta + epsilon_(i t), $ <eq-did>
#par(first-line-indent: 0pt)[where $E_i$ denotes the adoption year of district $i$, $gamma_i$ and $delta_t$ are district and year fixed effects, $X_(i t)$ is a vector of pre-determined demographic and industrial controls, and $beta_(-1)$ is normalized to zero.]

#proposition(title: [Monotone Dynamic Pass-Through])[
  Suppose capital adjustment costs are strictly convex and labor supply elasticity $eta > 0$ is finite. Then a permanent investment subsidy $tau > 0$ induces a strictly increasing sequence of post-adoption employment responses $0 < beta_0 < beta_1 < dots.c < beta_oo$.
] <prop-pass-through>

#proof[
  Convex adjustment costs imply that the shadow value of installed capital jumps on impact at $t = E_i$ while physical capital $K_(i t)$ accumulates monotonically toward its higher steady state $K^*$. Because $K_(i t)$ and $L_(i t)$ are $q$-complements in @eq-prod, the marginal revenue product of labor shifts outward each period, raising equilibrium employment along the transition path for any finite $eta > 0$.
]

= Empirical Results <sec-results>

== Main Regression Estimates

We estimate @eq-did by ordinary least squares with standard errors clustered at the commuting-zone level. @tbl-estimates reports pooled post-adoption estimates across three progressively richer fixed-effects specifications.

#figure(
  kind: table,
  caption: [Effect of Place-Based Investment Credits on Log Manufacturing Employment],
  [
    #booktabs-table(
      columns: (1.9fr, 1fr, 1fr, 1fr),
      align: (left, center, center, center),
      table.header(
        [], [(1)], [(2)], [(3)],
        [Variable], [Baseline], [State $times$ Year], [Full Controls],
      ),
      [Treated $times$ Post], [0.062\*\*\*], [0.058\*\*\*], [0.055\*\*\*],
      [], [(0.011)], [(0.012)], [(0.011)],
      [Log Pre-Policy Wage], [--], [--], [0.142\*\*],
      [], [], [], [(0.064)],
      mid-rule(),
      [District Fixed Effects], [Yes], [Yes], [Yes],
      [Year Fixed Effects], [Yes], [No], [No],
      [State $times$ Year FE], [No], [Yes], [Yes],
      [Observations], [14,820], [14,820], [14,820],
      [$R^2$], [0.941], [0.956], [0.962],
    )
    #table-note[
      _Notes:_ Dependent variable is log district manufacturing employment. Standard errors clustered by commuting zone are reported in parentheses. Significance levels: \* $p < 0.10$, \*\* $p < 0.05$, \*\*\* $p < 0.01$.
    ]
  ],
) <tbl-estimates>

The baseline point estimate in column (1) indicates a 6.2 log-point increase in district manufacturing employment following program adoption. Adding state-by-year fixed effects in column (2) and pre-policy wage controls in column (3) leaves the magnitude virtually unchanged, confirming that regional macroeconomic shocks do not drive the result.

== Dynamic Event-Study Path

To examine pre-trends and post-adoption adjustment speeds directly, @fig-event-study plots the estimated event-time coefficients $hat(beta)_k$ from @eq-did alongside 95 percent pointwise confidence intervals.

#figure(
  image("figure.svg", width: 92%),
  caption: [Dynamic Employment Effects Relative to Policy Adoption],
) <fig-event-study>
#figure-note[
  _Notes:_ Event-study estimates from @eq-did relative to the omitted period $t = -1$. Shaded bands and vertical whiskers denote 95 percent confidence intervals clustered at the commuting-zone level.
]

== Replication Workflow

Estimation routines are implemented in standard econometric software. For transparency, the core specification in R (`fixest`) is structured as follows:

```r
library(fixest)
mod <- feols(
  log_emp ~ i(event_time, treated, ref = -1) + log_wage_pre
    | district_id + state_id^year,
  data = panel_df,
  cluster = ~cz_id
)
```

= Conclusion <sec-conclusion>

Using a staggered event-study design and panel microdata, we document persistent positive employment responses to targeted municipal investment credits. Consistent with @prop-pass-through, gains materialize gradually over four years and withstand saturated regional fixed-effects controls.

#bibliography("bibliography.bib")

#pagebreak()

#supplementary-heading[Appendix]

This appendix records supplemental robustness specifications and data-construction notes. Additional sensitivity checks—including alternative clustering levels, matched synthetic control estimators, and plant-level entry decompositions—confirm that the baseline dynamic profile in @fig-event-study is robust across subsamples.
