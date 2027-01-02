#import "../external.typ"
#import "../utils/lang.typ"
#import "../utils/utils.typ"

/// The "Part N" / "Chapter N" prefix of a numbered part or chapter, styled
/// with `theme.heading.level-N.label`.
#let heading-label(cfg, key, it) = text(
  ..cfg.label.text,
  utils.maybe-apply-style(cfg.label.text-style, [#lang.tr(key) #counter(heading).at(it.location()).last()]),
)

/// The `decoration` of a part or chapter opener (an ornament under the
/// title), or nothing.
#let decoration(cfg) = if cfg.at("decoration", default: none) != none { block(above: 0.3em, cfg.decoration) }

/// 2024 part or chapter opener: a small label over a large title, centered,
/// and the decoration under it.
#let opener-2024(cfg, it, show-label: true, key: "part") = text(hyphenate: false, ..cfg.text)[
  #if show-label { block(below: 0.35em, heading-label(cfg, key, it)) }
  #utils.maybe-apply-style(cfg.text-style, { it.body })
  #decoration(cfg)
]

#let rule-level-1-heading(self, it) = {
  let cfg = self.theme.heading.level-1
  if it.numbering != none and self.theme.heading.style == 2024 {
    return {
      pagebreak(weak: true, to: cfg.to)
      align(center + horizon, opener-2024(cfg, it, show-label: self.show-part, key: "part"))
    }
  }
  if it.numbering == none and self.theme.heading.style == 2024 {
    // e.g. the outline's "Contents": a section-sized title, not a part opener
    let l3 = self.theme.heading.level-3
    return block(below: 0.8em, text(..l3.text, text(size: 1.4em, utils.maybe-apply-style(l3.text-style, it.body))))
  }
  if it.numbering == none {
    // Unnumbered `=` headings (e.g. the outline's "Contents" title) are not
    // parts: no part page and no "Part N" prefix.
    smallcaps[
      #text(
        ..self.theme.heading.level-1.text,
      )[#it.body #v(-2.3em)]
    ]
    linebreak()
    linebreak()
  } else {
    pagebreak(weak: true, to: self.theme.heading.level-1.to)
    align(center + horizon)[
      #smallcaps[
        #text(
          ..self.theme.heading.level-1.text,
        )[
          // The style applies to the title, with or without the "Part N" prefix.
          #let title = utils.maybe-apply-style(self.theme.heading.level-1.text-style, { it.body })
          #if self.show-part {
            [#heading-label(cfg, "part", it) #linebreak() #title]
          } else {
            title
          }
        ]
      ]
      #decoration(cfg)
    ]
  }
}

#let rule-level-2-heading(self, it) = {
  // Unnumbered headings (e.g. the outline's "Contents" title, which is a
  // level-1 heading and lands here with `use-part: false`) are not chapters:
  // no page break (the outline is inside columns) and no "Chapter N" prefix.
  if it.numbering == none {
    return block(below: 0.65em, text(..self.theme.heading.level-2.text, utils.maybe-apply-style(self.theme.heading.level-2.text-style, it.body)))
  }
  if (
    it.fields().keys().contains("label") and it.label != "dnd-image-heading-section"
      or not it.fields().keys().contains("label")
  ) {
    // 02/11/2026 removed pb - why? 29/12
    // 29/12/2025 added pb back in.
    pagebreak(weak: true, to: self.theme.heading.level-1.to)
  }

  let cfg = self.theme.heading.level-2
  if self.theme.heading.style == 2024 {
    block(width: 100%, below: 1.4em, align(center, opener-2024(cfg, it, show-label: self.show-chapter, key: "chapter")))
  } else {
  align(left)[
    #text(..self.theme.heading.level-2.text)[
      // The style applies to the title, with or without the "Chapter N:" prefix.
      #let title = utils.maybe-apply-style(self.theme.heading.level-2.text-style, { it.body })
      #if self.show-chapter {
        [#smallcaps[#heading-label(cfg, "chapter", it): #title]]
      } else {
        title
      }
    ]
  ]
  decoration(cfg)
  }
}

#let rule-level-3-heading(self, it) = {
  // A block, so the heading never runs into the previous paragraph, kept
  // on the same page as the text that follows it.
  block(sticky: true, below: 0.65em)[
    #text(..self.theme.heading.level-3.text)[
      #utils.maybe-apply-style(self.theme.heading.level-3.text-style, { it.body })
    ]
  ]
}

#let rule-level-4-heading(self, it) = {
  v(-6pt)
  stack(
    spacing: self.theme.heading.level-4.spacing,
    text(
      ..self.theme.heading.level-4.text,
    )[
      #utils.maybe-apply-style(self.theme.heading.level-4.text-style, { it.body })
    ],
    self.theme.heading.level-4.decorative-line,
    v(-4pt),
  )
}

#let rule-level-5-heading(self, it) = {
  // A block, so the heading never runs into the previous paragraph, kept
  // on the same page as the text that follows it.
  block(sticky: true, below: 0.65em)[
    #text(..self.theme.heading.level-5.text)[
      #utils.maybe-apply-style(self.theme.heading.level-5.text-style, { it.body })
    ]
  ]
}

#let rule-level-6-heading(self, it) = {
  v(-0.6em, weak: false)
  set text(..self.theme.heading.level-6.text)
  // a run-in heading ends with a period, unless it already ends with punctuation
  let body = utils.to-string(it.body)
  let ends = body != none and body.trim().ends-with(regex("[.!?:;…]"))
  utils.maybe-apply-style(self.theme.heading.level-6.text-style, { it.body + (if ends { "" } else { "." }) + h(1em, weak: true) })
}

#let rule-level-7-heading(self, it) = {
  v(-0.6em, weak: false)
  h(1em, weak: false)
  set text(..self.theme.heading.level-7.text)
  utils.maybe-apply-style(self.theme.heading.level-7.text-style, { it.body })
}

#let switch-rule(level, self, it) = {
  // [#self]
  if level == 1 {
    if self.use-part {
      rule-level-1-heading(self, it)
    } else {
      rule-level-2-heading(self, it)
    }
  }
  if level == 2 {
    if self.use-part {
      rule-level-2-heading(self, it)
    } else {
      rule-level-3-heading(self, it)
    }
  }
  if level == 3 {
    if self.use-part {
      rule-level-3-heading(self, it)
    } else {
      rule-level-4-heading(self, it)
    }
  }
  if level == 4 {
    if self.use-part {
      rule-level-4-heading(self, it)
    } else {
      rule-level-5-heading(self, it)
    }
  }
  if level == 5 {
    if self.use-part {
      rule-level-5-heading(self, it)
    } else {
      rule-level-6-heading(self, it)
    }
  }
  if level == 6 {
    if self.use-part {
      rule-level-6-heading(self, it)
    } else {
      rule-level-7-heading(self, it)
    }
  }
  if level == 7 {
    rule-level-7-heading(self, it)
  }
}

#let setup-heading-rules(self, body) = {
  show heading.where(level: 1): it => switch-rule(1, self, it)
  show heading.where(level: 2): it => switch-rule(2, self, it)
  show heading.where(level: 3): it => switch-rule(3, self, it)
  show heading.where(level: 4): it => switch-rule(4, self, it)
  show heading.where(level: 5): it => switch-rule(5, self, it)
  show heading.where(level: 6): it => switch-rule(6, self, it)
  show heading.where(level: 7): it => switch-rule(7, self, it)
  [#body]
}
