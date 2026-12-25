// font-theming.typ: regression example verifying that `scholia(fonts: ...)`
// propagates via state across every component (cover, note, whisper, sidenote,
// recall, TODO, knot-style, label-it, proof, block-head, trigger, yourturn,
// answer, solution, headings, body, math, raw, and footer).
// To compile against a local checkout without modifying this import:
//   mkdir -p /tmp/scholia-pkg/preview/scholia
//   ln -sfn "$PWD" /tmp/scholia-pkg/preview/scholia/0.2.0
//   typst compile --package-path /tmp/scholia-pkg examples/font-theming.typ
#import "@preview/scholia:0.2.0": *

#show: scholia.with(
  // Distinct faces make font propagation unmistakable on visual inspection:
  // Georgia body (as a Typst font descriptor dict), American Typewriter
  // headings/knots, and DejaVu Sans Mono sans (single-string override).
  fonts: (
    body: ((name: "Georgia", covers: "latin-in-cjk"), "Libertinus Serif"),
    math: ("New Computer Modern Math",),
    heading: ("American Typewriter", "DejaVu Sans Mono"),
    sans: "DejaVu Sans Mono",
    mono: ("Courier New", "DejaVu Sans Mono"),
  ),
)

#cover(
  "Font Theming",
  subtitle: "Verifying full active-fonts propagation across all Scholia components",
  author: "Eric Yang",
  date: "2026",
  kicker: "Regression Suite · Fonts",
)

= Complete Font Passthrough

Body text renders in the custom `body` face while `inline raw` uses `mono` and
$nabla f(x) = 0$ uses `math`.#sidenote[Margin `sidenote` inherits `active-fonts.sans`.]

#note[
  The `note` callout inherits `active-fonts.sans` for the full intuition voice,
  and an inline #whisper[whisper aside] uses the exact same resolved `sans` face.
]

#definition[font-themed knot][STATE-01][
  A `knot-style` header (`Definition 1.1`, italic title, and trailing period)
  uses `active-fonts.heading`, while its source badge above uses `label-it` in
  `active-fonts.sans`.
] <def:fonts>

#theorem[propagation check][THM-02][
  Referring back to @def:fonts confirms native cross-references remain intact
  alongside inline #label-it[custom-badge] labels.
] <thm:fonts>

#proof[
  The `Proof.` lead uses `active-fonts.heading` in italic, and missing steps use
  #TODO[verify active-fonts.sans inside TODO] before the end-of-proof mark.
]

#recall[Does `recall` also inherit `active-fonts.sans` via `sidenote`?]

== Heading propagation

Level-2 run-in headings inherit `active-fonts.heading` and flow cleanly into the
following paragraph.

=== Level-3 sans propagation

Level-3 run-in headings inherit `active-fonts.sans`.

#block-head[Quiet block-head in active-fonts.heading]

#trigger[The `Trigger.` lead uses `active-fonts.heading`.]

#example[worked check][
  Example boxes follow the same `knot-style` heading font rule.
]

#yourturn[
  `Your turn.` uses `active-fonts.heading` with a #fillin(width: 2cm) blank.
]

#answer[
  `Answer.` shares the active-layer box and `active-fonts.heading`.
]

#solution[
  `Solution.` shares the active-layer box and `active-fonts.heading`.
]

#remark[
  Unboxed remarks follow the custom `body` face in italic.
]
