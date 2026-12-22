// Style: Minimal
// ============================================================================
// Ultra-clean with maximum clarity
// PRINT-FRIENDLY: minimal ink usage
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title, _two-digits

#let style-minimal = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #if show-num [
          #text(size: 10pt, fill: secondary, tracking: 0.22em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
          #v(0.65em)
        ]
        #text(size: cfg.part-size, weight: "light", fill: primary)[#title]
      ]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #if show-num [
          #text(size: 10pt, fill: secondary, tracking: 0.2em)[#chapter-number(num, cfg, fallback: [#_two-digits(num)])]
          #v(0.5em)
        ]
        #text(size: cfg.chapter-size, weight: "light", fill: primary)[#title]
      ]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #text(size: cfg.section-size, weight: "regular", fill: primary)[
        #if show-num [#text(fill: secondary)[#section-number(ch-num, sec-num, cfg, fallback: [#sec-num])]#h(number-gap(cfg, "section", 0.8em))]
        #title
      ]
      #v(0.1em)
      #line(length: 2.5em, stroke: 0.5pt + secondary)
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    text(size: cfg.subsection-size, fill: primary, _sticky-title(cfg)[
      #if show-num [#text(fill: secondary)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)])]#h(number-gap(cfg, "subsection", 0.6em))]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    text(size: cfg.subsubsection-size, fill: secondary, _sticky-title(cfg)[
      #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])#h(number-gap(cfg, "subsubsection", 0.5em))]
      #text(fill: primary)[#title]
    ])
  },
)
