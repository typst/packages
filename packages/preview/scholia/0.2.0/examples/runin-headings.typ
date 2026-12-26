// runin-headings.typ: regression example for true run-in level-2 and level-3
// headings, outline/numbering preservation, book-mode indentation, and safe
// standalone fallback before non-paragraph blocks.
// To compile against a local checkout without modifying this import:
//   mkdir -p /tmp/scholia-pkg/preview/scholia
//   ln -sfn "$PWD" /tmp/scholia-pkg/preview/scholia/0.2.0
//   typst compile --package-path /tmp/scholia-pkg examples/runin-headings.typ
#import "@preview/scholia:0.2.0": *

#show: scholia.with(
  prose: "book",
)

#outline(title: "Contents", depth: 3)

= Run-in Headings with Regular Paragraphs

== Standard run-in subsection <sec:runin>

Once $f$ is differentiable, convexity wears a cleaner face: every tangent plane
is a global _underestimate_ of the function. Because this heading is genuinely
run-in, the sentence wraps naturally onto the second and third lines directly
below the flush-left heading number.#sidenote[A mid-paragraph `sidenote` stays
attached to the run-in paragraph.]

This second paragraph in `prose: "book"` mode should still receive its standard
first-line indentation right after the run-in paragraph.

=== Why avoid double punctuation?

When a heading already ends with a question mark, period, or colon, Scholia does
not append a redundant trailing period. Referring back to @sec:runin works
natively via Typst labels.

=== Starting with a Scholia inline helper

#keyword[Keyword-led paragraphs] still merge cleanly with a preceding level-3
run-in heading, as do paragraphs starting with inline math or styled spans.

== Inline math lead

$f(x) = 1/2 x^top A x$ starts this paragraph directly after a level-2 run-in
heading without creating a stray line break.

#let _step-counter = counter("runin-demo")
#let _demo-state = state("runin-demo-state", 0)

== Mid-paragraph inline state and quotes

This paragraph stays on one continuous flow across #_step-counter.step() a
counter step, #_demo-state.update(1) a state update, and an inline
#quote[quoted phrase] without splitting mid-line.

=== Leading inline quote and counter step

#_step-counter.step()
#quote[An inline quote] led by a counter step still runs into its heading cleanly.

== Multi-paragraph `#set` after a heading

#set text(fill: rgb("#16202E"))

First paragraph inside a multi-paragraph `#set` scope runs right after the
heading without falling back to standalone.

Second paragraph inside the same `#set` scope receives normal book-mode
first-line indentation.

= Safe Fallbacks Before Non-Paragraph Blocks

== Consecutive level-2 heading

=== Immediately following level-3 run-in

Here the level-2 heading above stayed standalone because it was followed by
another heading, while this level-3 heading runs smoothly into its paragraph.

== Before an unordered list

- First item in a bullet list.
- Second item verifying the heading stayed standalone above the list.

== Before an ordered enumeration

#set enum(numbering: "(a)")

+ First enumerated item.
+ Second enumerated item.

== Run-in after a `#set` scope

Even after a local `#set` rule wraps the remainder of the document in a `styled`
node, level-2 headings continue to run into regular paragraphs cleanly, and
labelled styled spans such as #text(fill: rgb("#2F5EA8"))[anchor one] <lbl:one>
remain intact for #link(<lbl:one>)[internal links].

== Labelled span inside a regular paragraph

Here is a labelled styled span in a plain paragraph: #text(fill: rgb("#B45309"))[anchor two]<lbl:two>,
verified by #link(<lbl:two>)[jumping back to anchor two] alongside #link(<lbl:one>)[anchor one].

== Before a table

#table(
  columns: (auto, 1fr),
  stroke: none,
  table.header[#label-it[case]][#label-it[expected layout]],
  table.hline(stroke: 0.4pt),
  [Before table], [Heading falls back to a standalone sticky block above the table.],
  [Cell wrapping], [Table cells stay ragged-right under Scholia's table default.],
)

== Before a theorem knot and callout

#theorem[standalone fallback][
  A heading before a `frame-it` figure knot remains a standalone sticky block.
]

=== Before an intuition note

#note[
  A heading before `#note[...]` remains standalone rather than injecting into
  the callout block.
]

=== Before a display equation

$ sum_(k=1)^n 1/k^2 <= 2 - 1/n. $

=== Before a raw code block

```typ
#show: scholia.with(prose: "book")
```

=== Before a figure

#figure(
  rect(width: 50%, height: 1cm, stroke: 0.5pt + gray)[Sample figure body],
  caption: [Heading above a figure stays standalone.],
) <fig:sample>

== Trailing heading at end of document

= Downstream Heading Show-Rule Priority

#{
  show heading.where(level: 2): it => block(
    above: 10pt, below: 4pt,
    fill: luma(242), inset: (x: 6pt, y: 3pt), radius: 2pt,
  )[*Custom H2:* #it.body]

  [
    == Custom rule before a paragraph

    A downstream `#show heading.where(level: 2)` rule keeps priority over
    Scholia's default run-in rule when followed by a paragraph.

    == Custom rule before a table

    #table(
      columns: (auto, 1fr),
      stroke: none,
      [Priority], [Matches standalone headings consistently with paragraph headings.],
    )
  ]
}
