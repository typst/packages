// Style: Scholarly
// ============================================================================
// Elegant traditional style with centered chapters and thin rules
// PRINT-FRIENDLY: thin rules, classic typography
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

// Bare numbers as this style prints them (see _default-numbers in lib.typ).
// The renderers below and beautitled-ref both use them.
#let _numbers = (
  chapter: n => [#numbering("I", n)],
)

#let style-scholarly = (
  numbers: _numbers,

  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #line(length: 38%, stroke: 0.6pt + secondary)
        #v(0.75em)
        #if show-num [
          #text(size: 10pt, fill: secondary, tracking: 0.18em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
          #v(0.5em)
        ]
        #text(size: cfg.part-size, weight: "bold", fill: primary)[#title]
        #v(0.75em)
        #line(length: 38%, stroke: 0.6pt + secondary)
      ]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #line(length: 30%, stroke: 0.5pt + secondary)
        #v(0.6em)
        #if show-num [
          #text(size: 10pt, fill: secondary, tracking: 0.15em)[#upper(cfg.chapter-prefix) #chapter-number(num, cfg, fallback: (_numbers.chapter)(num))]
          #v(0.4em)
        ]
        #text(size: cfg.chapter-size, weight: "bold", fill: primary)[#title]
        #v(0.6em)
        #line(length: 30%, stroke: 0.5pt + secondary)
      ]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #text(size: cfg.section-size, weight: "bold", fill: primary)[
        #if show-num [#section-number(ch-num, sec-num, cfg, fallback: [#sec-num.])#h(number-gap(cfg, "section", 0.6em))]
        #title
      ]
      #v(-0.15em)
      #line(length: 100%, stroke: 0.4pt + secondary)
    ]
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

    text(size: cfg.subsubsection-size, weight: "medium", style: "italic", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])#h(number-gap(cfg, "subsubsection", 0.4em))]
      #title
    ])
  },
)
