#import "@preview/kestrel-madrid:0.1.0": *
#show: deck.with(
  font: "Libertinus Serif",
  title: [My research talk],
  subtitle: [The question this study addresses],
  author: [Presenter name],
  institute: [Department and institution],
  short: [Short title],
  short-author: [Presenter],
  short-institute: [Institution],
  ratio: "4:3",
)
#agenda()
#frame([Research question], section: [Motivation])[
  #panel[Question][What do we want to measure?]
  #v(6pt)
  - Explain the context.
  - Identify the comparison.
]
#frame([Experimental design], section: [Method])[
  #split[
    #panel[Baseline][Describe the reference case.]
  ][
    #exampleblock[Proposed method][Describe what changed.]
  ]
]
#frame([Main finding], section: [Results], steps: 2, step => [
  #exampleblock[Observation][Give the measured value and its units.]
  #v(6pt)
  #uncover(step, 2)[
    #alertblock[Limitation][Explain when the result applies.]
  ]
])
