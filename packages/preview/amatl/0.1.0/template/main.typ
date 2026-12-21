#import "@preview/amatl:0.1.0": poster, section, callout, badge
// More palettes, header layouts, charts and diagrams: Amatl Pro, https://nezzontli.xyz/shop/amatl-pro/

#let placeholder(height, label) = rect(
  width: 100%, height: height, fill: luma(242), radius: 0.27em,
  stroke: (paint: luma(175), thickness: 0.07em, dash: "dashed"),
  align(center + horizon, text(fill: luma(120), label)),
)

#show: poster.with(
  title: [Title of Your Research Poster],
  subtitle: [A clear subtitle that states the main finding in one line],
  authors: ([*First Author*], [Second Author], [Third Author]),
  affiliation: [Department of Physics, Your University · Research Group or Lab],
  size: "a0",
  columns: 3,
  footer: {
    set text(size: 0.55em)
    set par(justify: false)
    grid(columns: (1fr,) * 4, gutter: 2em,
      [[1] A. Author, B. Author. Title of a cited paper. _Journal_ 12, 345 (2024).],
      [[2] C. Author. A book you relied on. Publisher, 2021.],
      [[3] D. Author et al. Another reference. _Journal_ 8, 90 (2023).],
      [[4] E. Author. Software or dataset used, version 1.0 (2025).],
    )
  },
)

#section[Abstract][
State the question, the method and the main result in four or five sentences. Readers decide in a few seconds whether to stop at your poster, so lead with the finding, give one number that supports it, and say why it matters. Keep the rest of the poster for the evidence.
]

#section[Motivation][
Explain the problem the work addresses and what was missing before. One short paragraph is usually enough on a poster: the audience can ask you for details in person.

#callout[
  *Goal:* write the objective in one sentence, the way you would say it to someone passing by.
]

- Context that a non-specialist needs
- What earlier approaches could not do
- What this work adds
]

#section[Background][
Introduce the concepts the reader needs to follow the poster: the physical model, the standard technique, or the definitions you will use later. Cite the key references [1, 2] and keep the notation consistent with the rest of the poster.

#figure(
  placeholder(29em, [illustration of the background]),
  caption: [An illustration of the system or concept studied.],
)
]

#section[Data][
#figure(
  table(
    columns: (1fr, auto, auto),
    align: (left, right, left),
    table.header[Dataset][Size][Source],
    [Training set], [12 000], [Survey A],
    [Validation set], [3 000], [Survey A],
    [Independent test], [1 500], [Survey B],
  ),
  caption: [Describe what each dataset is used for and where it comes from.],
)
Mention any selection criteria, cleaning steps, or known biases in the data.
]

#section[Method][
#figure(
  placeholder(34em, [diagram of the method]),
  caption: [A diagram of the pipeline or the experimental setup.],
)

Equations are typeset with Typst's math mode:
$ hat(y) = arg min_theta sum_(i=1)^N (y_i - f(x_i; theta))^2 + lambda norm(theta)^2 $
Code and identifiers look like `fit(model, data)` inside the text.
]

#colbreak()

#section[Results][
#figure(
  placeholder(40em, [main figure]),
  caption: [The central result of the poster. Make the caption readable on its own: what is plotted, and what the reader should notice.],
)

#grid(columns: (1fr, 1fr), gutter: 1em,
  figure(placeholder(22.7em, [figure]), caption: [A supporting result.]),
  figure(placeholder(22.7em, [figure]), caption: [A comparison with a baseline.]),
)

#callout[
  *Key result:* one sentence with the number that matters most, e.g. a 35 % reduction in error compared to the baseline.
]
]

#section[Comparison #badge[new]][
#figure(
  table(
    columns: (1fr, auto, auto, auto),
    align: (left, right, right, right),
    table.header[Method][Accuracy][Time (s)][Memory],
    [Baseline], [0.81], [120], [2.1 GB],
    [Previous work], [0.86], [95], [3.4 GB],
    [*This work*], [*0.91*], [*40*], [*1.2 GB*],
  ),
  caption: [Tables get the palette automatically: a colored header and striped rows.],
)
Badges such as #badge[new] or #badge(fill: rgb("#2e8b57"))[in progress] mark what changed since the last version.
]

#section[Ablation study][
Remove one component at a time and report how much each contributes to the final result [3].

#figure(
  placeholder(27.7em, [ablation figure]),
  caption: [Effect of removing each component on the main metric.],
)
]

#colbreak()

#section[Discussion][
Interpret the results: what they mean, where they hold, and where they do not. Compare with previous work and mention alternative explanations.

#figure(
  placeholder(43em, [figure]),
  caption: [A figure that supports the discussion.],
)
]

#section[Outlook][
Describe where this work could lead: new datasets, other instruments, or applications outside the field [4].

#figure(
  placeholder(38em, [outlook figure]),
  caption: [A preview of ongoing work or a proposed extension.],
)
]

#section[Limitations and future work][
- What the method cannot do yet
- Assumptions that may not hold in every case
- Next experiments

+ First planned step
+ Second planned step
+ Long-term goal
]

#section[Conclusions][
#callout[
  Summarize the take-home message in two or three sentences. This is the part most people will remember.
]
]

#section[Acknowledgements][
#text(size: 0.85em)[Thank the people, institutions, and funding agencies that made the work possible, and credit the data and software you used.]
]
