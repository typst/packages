// English A0 3-Column Poster Example (100% synthetic demo content, generic demo circular badges)
// Compile: .\tools\render.ps1 examples\en_3col.typ -PreviewPng

#import "@preview/kit-poster:1.0.0": *

#show: sciposter.with(
  title: [Longitudinal Associations Between Daily Campus Walks and Simulated Graduate Writing Focus],
  authors: ("Hsiao-Yuan Lin¹", "Da-Fang Chen²", "Szu-Yuan Chang³"),
  institute: (
    "¹Dept. of Quantitative Studies, Formosa Fictional University",
    "²Center for Measurement & Assessment, North Island Fictional College",
    "³Graduate Institute of Methodology, South Bay Fictional University",
  ),
  email: "xiaoyuan.lin@example.org",

  left-logo: demo-lab-logo(),
  right-logo: demo-univ-logo(),

  takeaways: (
    [*Term-5 advantage:* Daily walkers lead low-frequency peers by #metric[+1.25 _SD_] (wave _z_; synthetic #box[_N_ = 2,164]).],
    [*Top slope predictor:* Net of resources, schedule, and track, daily walks predict #metric[_b_ = 0.28#super[\*\*\*]] (+0.32 _SD_/term avg.).],
    [*Low-resource compensation:* Low-resource students gain #metric[_b_ = 0.12#super[\*]] extra, nearly closing the resource gap.],
  ),

  author-qrs: (
    (url: "https://example.org/orcid-demo", label: [ORCID]),
    (url: "https://example.org/lab-demo", label: [Lab Page]),
  ),
  qr-url: "https://example.org/poster-demo",
  qr-label: [Scan for Demo PDF \ & Synthetic Code],
  conference: [2026 Global Fictional Methods Forum \ (GFMF 2026)],

  paper: "a0",
  orientation: "portrait",
  columns: 3,
  lang: "en",
  body-size: 32pt,
  preset: "kit",
  bg-theme: "wave",  // "clean" | "wave" | "grid" | "split"
)

// ==================== Column 1: Background, Questions & Methods ====================
= Background & Questions

- *Focus disparities emerge early.* In this synthetic graduate cohort, resource-linked writing focus gaps appear by Term 2; midday campus walks offer restorative pacing and cognitive reset (Chen & Lin, 2025; #box[Chang et al., 2023]\; Pan & Tsai, 2021).
- *Two methodological gaps.* Prior demos often relied on single-wave raw sum scores, confounding baseline levels with growth slopes and cross-term item difficulty shifts (Ho, 2019).

#poster-box(title: [Synthetic Research Questions])[
  - *RQ1:* Do relative writing-focus trajectories diverge across walking groups (Terms 1–5)?
  - *RQ2:* Net of resources, lab type, and track, how strongly do daily walks predict slope?
  - *RQ3:* Do daily walks narrow resource disparities in term-by-term growth?
]

= Data & Psychometric Pipeline

*Synthetic Sample & Measures.* Five simulated waves (Terms 1–5) of a fictional graduate cohort (#box[_N_ = 2,164]\; 87.3% simulated retention; Lin & Chen, 2024). All values are fictional placeholders for layout demonstration.
- *Outcome ($Y_(i t)$):* Synthetic Writing Focus Scale linked via 14 anchor items (separation reliability .86–.92), standardized to the Term 1 baseline _z_-metric (Eqs. 1–2).
- *Walking (Term 1–2 avg.):* Daily (#box[_n_ = 542]), 2–4/wk (#box[_n_ = 896]), < 1/wk (#box[_n_ = 726]; ref.).
- *Covariates:* Low resources (bottom tertile), shared lab vs. solo desk, and track; missingness handled via FIML.

#poster-box(title: [Three-Step Pipeline (R Demo: `simirt` + `simsem`; Su, 2020)])[
  #step-row(
    ("1", [Anchor Linking], [14 anchors (Ho, 2019); drift < 0.25]),
    ("2", [Latent Scoring], [Equated scores on Term 1 _z_-metric]),
    ("3", [Cond. LGCM], [FIML with Walk × Low-Resource]),
  )
]

#poster-box(
  title: [Partial Credit & Conditional LGCM Specification],
  note: [_Note._ PCM defines $sum_(h=0)^0 (theta_(i t) - delta_(j h)) equiv 0$; time loadings $lambda_t in {0, 0.5, 1, 2, 3}$; anchor drift < 0.25 logits (synthetic example).],
)[
  $ P(X_(i j t) = k | theta_(i t)) = (exp sum_(h=0)^k (theta_(i t) - delta_(j h))) / (sum_(r=0)^(m_j) exp sum_(h=0)^r (theta_(i t) - delta_(j h))) $
  $ Y_(i t) = alpha_i + lambda_t beta_i + epsilon_(i t), quad vec(alpha_i, beta_i) = vec(mu_alpha, mu_beta) + Gamma bold(x)_i + vec(zeta_(alpha i), zeta_(beta i)) $
]

#colbreak()

// ==================== Column 2: Synthetic Evidence ====================
= Diverging Trajectories (RQ1)

- *Sharp post-Term-1 divergence:* Groups differ by 0.15 _SD_ at Term 1, then fan out rapidly (0.68 _SD_ at Term 3; 1.00 _SD_ at Term 4).
- *Term-5 advantage:* By Term 5, Daily walkers (_M_ = +0.63) lead Low-frequency peers (_M_ = −0.62) by *1.25 _SD_* (2–4/wk _M_ = +0.12; Figure 1), showing a clear dose–response gradient.

#poster-box(
  title: [Figure 1: Relative Writing Focus Trajectories (Terms 1–5)],
  note: [_Note._ Wave-standardized relative _z_-scores (weighted wave _M_ = 0); shaded bands depict 95% CIs (synthetic demo data).],
)[
  #image("figures/fig_traj_en.svg", width: 93%)
]

= Growth Curve Model (RQ2)

*Excellent model fit:* $chi^2(31) = 112.4$ (#box[_p_ < .001]), CFI = .982, TLI = .976, RMSEA = .035 (90% CI [.028, .042]), SRMR = .029. Net of resources, lab type, and track, *daily walking is the strongest slope predictor (#box[_b_ = 0.28], #box[_p_ < .001]\; +0.32 _SD_/term marginal)*.

#poster-box(
  title: [Table 1: Conditional LGCM Unstandardized Estimates (Synthetic #box[_N_ = 2,164])],
  note: [_Note._ _Y_ is standardized to Term 1 baseline (slope in baseline _SD_/term). Ref. slope = 0.22 (Low walk, Mid/High resources, Solo desk, Track A); $R^2_beta = .26$. #box[\* _p_ < .05], #box[\*\*\* _p_ < .001].],
)[
  #table(
    columns: (2.1fr, auto, auto, auto),
    align: (left, right, right, right),
    [Predictor], [#sig-head[Int. _b_]], [#sig-head[Slope _b_]], [Slope 95% CI],
    [Daily Walk], [#sig("0.14*")], [#sig("0.28***")], [[0.22, 0.34]],
    [2–4/wk Walk], [#sig("0.08")], [#sig("0.14***")], [[0.08, 0.20]],
    [Low Resources], [#sig("−0.21***")], [#sig("−0.14***")], [[−0.20, −0.08]],
    [Shared Lab], [#sig("0.03")], [#sig("0.06")], [[−0.01, 0.13]],
    [Track B], [#sig("−0.09*")], [#sig("−0.05")], [[−0.11, 0.01]],
    [2–4/wk × Low], [#sig("0.02")], [#sig("0.05")], [[−0.04, 0.14]],
    [Daily × Low], [#sig("0.04")], [#sig("0.12*")], [[0.02, 0.22]],
  )
]

*Robustness & Practical Magnitude.*
- *Psychometric checks:* Unlinked raw totals attenuated the daily-walk slope by about 14% (_b_ = 0.24, #box[_p_ < .001]); latent-basis LGCM, reliability correction, and clustered SEs (shift < 0.01) held unchanged.
- *Magnitude:* The adjusted Term-5 marginal advantage (+1.11 baseline _SD_) corresponds to about 37 percentile points.

#colbreak()

// ==================== Column 3: Compensation, Suggestions & Fictional References ====================
= Resource Compensation (RQ3)

- *Convergent compensation:* Under low walking, Low-resource students trail peers by 0.14 _SD_/term (0.08 vs. 0.22, #box[_p_ < .001]), echoing daily-pacing mediation (Kuo, 2022).
- *Near parity under daily walking:* Low-resource students gain +0.40 _SD_/term (0.28 + 0.12), reaching 0.48 vs. 0.50 (Figure 2), supporting compensation.

#poster-box(
  title: [Figure 2: Moderation of Term Growth Slope by Walking & Resources],
  note: [_Note._ Error bars show 95% CIs evaluated at reference levels; all slopes match Table 1 exactly (ref. slope = 0.22; synthetic data).],
)[
  #image("figures/fig_inter_en.svg", width: 84%)
]

= Implications & Demo Notice

#poster-box(title: [Fictional Campus Practice Suggestions])[
  1. *Orientation maps:* Share 15-min campus walking routes during onboarding (Chen & Lin, 2025).
  2. *Midday walk clubs:* Encourage cross-lab walking groups to build daily routines (Pan & Tsai, 2021).
  3. *Writing bootcamps:* Embed short walk breaks into writing retreats to amplify gains (Pan & Tsai, 2021).
]

*Demo Notice.* All numbers, figures, authors, institutions, and citations on this poster are 100% fictional placeholders for `kitPoster` layout demonstration. Replace with your own empirical findings.

#references[
  Chang, S. Y., Wu, M. L., & Lee, P. K. (2023). Resource gaps in simulated academic productivity across semesters. _Imaginary Behavioral Science_, _9_(4), 102–118.

  Chen, D. F., & Lin, H. Y. (2025). Daily walking routines and simulated writing stamina in graduate cohorts. _Journal of Fictional Educational Methods_, _14_(1), 33–49.

  Ho, C. H. (2019). A partial-credit linking framework for multi-wave synthetic scales. _Fictional Psychometrika_, _41_(2), 88–105.

  Kuo, T. W. (2022). Environmental pacing and sustained attention: A synthetic longitudinal demonstration. _Quarterly Review of Synthetic Studies_, _27_(3), 210–229.

  Lin, H. Y., & Chen, D. F. (2024). [Building and applying a synthetic longitudinal database]. _Journal of Fictional Psychometrics_, _18_(2), 1–24.

  Pan, R. J., & Tsai, Y. C. (2021). To walk or not to walk: A synthetic meta-analysis of midday breaks. _Review of Imaginary Psychology_, _35_(1), 55–78.

  Su, W. L. (2020). simsem: A fictional R package for longitudinal growth curve simulation. _Journal of Synthetic Statistical Software_, _22_(5), 1–28.
]
