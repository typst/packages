// SPDX-License-Identifier: MIT-0
// Copyright (c) 2026 PUNIPO
// Replace strings, labels, explanations and notes. Counts update automatically.
#import "@preview/punipo-text-lab:0.1.0": text-lab, compare

#show: text-lab.with(
  title: "Unicode, side by side",
  subtitle: "Three comparisons for a lesson on invisible text differences.",
  credit: [PUNIPO · Text Lab · editable teaching example],
)

#compare(
  "01 / A space is not always the same space",
  "A B", "A\u{00A0}B",
  left-label: "SPACE · U+0020", right-label: "NO-BREAK SPACE · U+00A0",
  explanation: [These strings can look alike. SPACE normally permits a line break; NO-BREAK SPACE normally keeps the adjacent text together.],
  note: [Line breaking also depends on the surrounding text and the layout engine.],
)

#compare(
  "02 / One cluster, different code points",
  "é", "e\u{0301}",
  left-label: "Precomposed letter", right-label: "Letter + combining accent",
  explanation: [The right sample contains a separate combining acute accent. Both samples form one grapheme cluster. NFC normalizes these two strings to U+00E9.],
  note: [Grapheme clusters are segmentation units, not a count of drawn glyphs.],
)

#compare(
  "03 / An invisible break opportunity",
  "AB", "A\u{200B}B",
  left-label: "No separator", right-label: "ZERO WIDTH SPACE · U+200B",
  explanation: [ZERO WIDTH SPACE adds a possible line break without visible spacing. It does not force a line break. Its presence changes the sequence and counts.],
  note: [Inspect before removing characters: an invisible character may be intentional.],
)

#text(size: 9.5pt)[
  *Try it:* replace a sample string in #raw("main.typ") and compile again.
  Code-point labels and all three counts are calculated from the supplied string.
  The sample's displayed shape depends on the font; use the labels to inspect the sequence.
]
