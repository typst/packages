#import "@preview/ssrn-scribe:0.11.0": paper, appendix, table-note

#show: paper.with(
  meta: (
    title: [Your Working Paper Title],
    subtitle: [An optional subtitle describing the scope],
    authors: (
      (
        name: "Your Name",
        department: "Department of Economics",
        affiliation: "Your Institution",
        email: "you@example.edu",
        note: "Corresponding author.",
      ),
    ),
    date: "November 2026",
    abstract: [
      Briefly state the research question, methodology, main finding, and
      contribution in one concise paragraph.
    ],
    keywords: [keyword one, keyword two, keyword three],
    JEL: [C61, D02],
    bibliography: bibliography("refs.bib"),
  ),
  layout: (
    maketitle: true,
    preset: "default",
  ),
)

= Introduction

Introduce the research question and motivate why it matters @keller2024. Add
secondary context or data definitions in footnotes when helpful.#footnote[Replace
these fictional citations and numbers with your own references and data.]

= Model

Summarize the main relationship in a numbered display equation:

$ y_i = alpha + beta x_i + epsilon_i $ <eq-main>

Reference numbered equations directly as @eq-main and cite supporting work
@morales2025.

= Results

Present headline estimates in a booktabs table with a note (@tab-results).

#figure(
  kind: table,
  caption: [Summary of baseline outcomes.],
)[
  #table(
    columns: 3,
    align: (left, right, right),
    table.header([*Specification*], [*Estimate*], [*Std. Error*]),
    [Baseline], [0.42], [0.09],
    [With controls], [0.38], [0.08],
  )
  #table-note[Notes: Fictional placeholder values for the starter template.]
] <tab-results>

= Conclusion

Summarize the contribution, note key limitations, and point readers to
@app-details for auxiliary material.

#show: appendix

= Additional Details <app-details>

Place supplementary derivations, robustness tables, or calibration notes in
the appendix. When `meta.bibliography` is set, references appear automatically
before this section.
