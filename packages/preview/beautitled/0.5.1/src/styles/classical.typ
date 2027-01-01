// Style: Classical
// ============================================================================
// Refined scholarly style with small caps and minimal decoration
// PRINT-FRIENDLY: minimal decoration, serif-friendly
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

#let style-classical = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #if show-num [
          #text(size: 12pt, fill: secondary, tracking: 0.14em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
          #v(0.65em)
        ]
        #text(size: cfg.part-size, weight: "bold", fill: primary, tracking: 0.04em)[#smallcaps[#title]]
        #v(0.5em)
        #line(length: 28%, stroke: 0.5pt + secondary)
      ]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #if show-num [
          #text(size: 12pt, fill: secondary)[#cfg.chapter-prefix #chapter-number(num, cfg)]
          #v(0.5em)
        ]
        #text(size: cfg.chapter-size, weight: "bold", fill: primary, tracking: 0.03em)[#smallcaps[#title]]
      ]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    text(size: cfg.section-size, weight: "bold", fill: primary, _sticky-title(cfg)[
      #if show-num [#text(fill: secondary)[§#section-number(ch-num, sec-num, cfg, fallback: [#sec-num.])]#h(number-gap(cfg, "section", 0.5em))]
      #title
    ])
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    text(size: cfg.subsection-size, weight: "semibold", fill: primary, _sticky-title(cfg)[
      #if show-num [#text(fill: secondary)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)])]#h(number-gap(cfg, "subsection", 0.4em))]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color

    text(size: cfg.subsubsection-size, style: "italic", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])#h(number-gap(cfg, "subsubsection", 0.4em))]
      #title
    ])
  },
)
