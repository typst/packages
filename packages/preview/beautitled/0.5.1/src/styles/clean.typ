// Style: Clean
// ============================================================================
// Very clean and simple, maximum readability
// PRINT-FRIENDLY: minimal ink, pure text
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

#let style-clean = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color

    text(size: cfg.part-size, weight: "bold", fill: primary)[
      #if show-num [#cfg.part-prefix #part-number(num, cfg). #h(number-gap(cfg, "part", 0.5em))]
      #title
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color

    text(size: cfg.chapter-size, weight: "bold", fill: primary, _sticky-title(cfg)[
      #if show-num [#chapter-number(num, cfg).#h(number-gap(cfg, "chapter", 0.5em))]
      #title
    ])
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color

    text(size: cfg.section-size, weight: "bold", fill: primary, _sticky-title(cfg)[
      #if show-num [#section-number(ch-num, sec-num, cfg, fallback: [#sec-num.])#h(number-gap(cfg, "section", 0.5em))]
      #title
    ])
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color

    text(size: cfg.subsection-size, weight: "semibold", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)])#h(number-gap(cfg, "subsection", 0.5em))]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color

    text(size: cfg.subsubsection-size, weight: "medium", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])#h(number-gap(cfg, "subsubsection", 0.4em))]
      #title
    ])
  },
)
