#import "@preview/rewarding-rlj:0.1.0": paper, bib-style, appendix, supplementary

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
  contributions: (
    (
      claim: [Duplicating a single patch can reverse the sign of an attention head's output.],
      contextualization: [A four-patch example isolates the effect of the softmax denominator for a fixed query.],
    ),
    (
      claim: [For identical keys, one token with a log-count correction and the mean value preserves the output.],
      contextualization: [We illustrate proportional attention and give a counterexample for unequal keys.],
    ),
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

// Optional, before the references. Cite the first appendix with @app:proofs.
// #show: appendix
// = Proofs <app:proofs>
// == Proof of Lemma 1
// = Additional experiments

#bibliography("references.bib", style: bib-style, title: [References])

// Optional, after the references. The heading and disclaimer are automatic.
// #show: supplementary
// We report the parameters used in each run.
