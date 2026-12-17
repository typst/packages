#import "@preview/docbeacon:0.1.0": preflight, audit-banner, collect-findings

#set document(title: "Accessible Technical Brief", author: "Islam Ayoub")
#set page(paper: "a4", margin: 2cm)

#show: preflight.with(placement: "bottom", show-when-clean: true)

= Introduction

Accessible documents maintain a logical heading hierarchy, provide alternative
descriptions for figures, and label links clearly.

== Architecture Overview

#figure(
  rect(width: 65%, height: 36pt, radius: 4pt, fill: luma(240))[
    #align(center + horizon)[Semantic Tag Tree -> PDF/UA Structure]
  ],
  alt: "Flow diagram showing source document elements mapped into a PDF/UA semantic tag tree.",
  caption: [Semantic tagging pipeline.],
)

#table(
  columns: (1fr, 2fr),
  table.header([*Check ID*], [*Standard Reference*]),
  [`UA-HDG-SKIP`], [ISO 14289-1 / Matterhorn 14-003],
  [`UA-FIG-ALT`], [WCAG 2.2 SC 1.1.1 / Matterhorn 13-004],
  [`UA-LNK-VAGUE`], [WCAG 2.2 SC 2.4.4],
  [`UA-TBL-HDR`], [ISO 14289-1 / Matterhorn 15-005],
)

Read the #link("https://www.w3.org/TR/WCAG22/")[WCAG 2.2 Recommendation] for full normative guidance.
