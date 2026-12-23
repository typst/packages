#import "@preview/latent-iclr:0.1.0": paper, bib-style, appendix

// Compile with --input mode=final to check the author block.
#let review = sys.inputs.at("mode", default: "review") != "final"

#show: paper.with(
  review: review,
  title: [When Attention Sees Double],
  running-title: [When Attention Sees Double],
  authors: (
    (name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),
    (name: "Sam Rivera", affiliation: "Example Institute", email: "sam@example.org"),
  ),
  keywords: ("self-attention", "token merging", "softmax"),
  abstract: [
    A query assigns 40% of its attention to an image patch containing a red
    kite. What happens if the model sees the same patch twice? With each
    key's score held fixed, the two copies together receive 57.1%. Duplicating
    every patch restores the original 40%. We derive both results from the
    softmax denominator and use a scalar example to show how one extra copy
    can reverse the sign of the output. We then examine when a single token
    can represent several patches exactly.
  ],
)

#include "paper.typ"

#heading(level: 2, numbering: none)[AI use statement]
OpenAI Codex generated this fictional example, including its text and
typesetting code. The illustration uses four hypothetical image patches.

#heading(level: 2, numbering: none)[Reproducibility statement]
The bar chart and table in `paper.typ` use weights of 2, 1, 1 and 1.
The heatmap evaluates the group share for each starting share and copy
count. Recompile the document to regenerate all three.

#bibliography("references.bib", style: bib-style, title: [References])

// Optional appendices. Switch numbering once before the first appendix.
// #show: appendix
// = Proofs <app:proofs>
// == Lemmas
// = Additional experiments
