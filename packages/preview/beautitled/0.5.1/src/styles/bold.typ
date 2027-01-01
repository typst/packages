// Style: Bold
// ============================================================================
// Strong visual hierarchy with thick left border
// PRINT-FRIENDLY: left border only, no backgrounds
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

#let style-bold = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt, stroke: (left: 6pt + accent), inset: (left: 1.2em, y: 0.5em))[
      #if show-num [
        #text(size: 12pt, fill: accent, weight: "bold", tracking: 0.14em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
        #v(0.15em)
      ]
      #text(size: cfg.part-size, weight: "black", fill: primary)[#upper(title)]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt, stroke: (left: 4pt + accent), inset: (left: 1em, y: 0.3em), sticky: cfg.sticky-headings)[
      #if show-num [
        #text(size: 11pt, fill: accent, weight: "bold", tracking: 0.1em)[#upper(cfg.chapter-prefix) #chapter-number(num, cfg)]
        #v(0.1em)
      ]
      #text(size: cfg.chapter-size, weight: "black", fill: primary)[#upper(title)]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt, stroke: (left: 3pt + accent), inset: (left: 0.8em, y: 0.2em), sticky: cfg.sticky-headings)[
      #text(size: cfg.section-size, weight: "bold", fill: primary)[
        #if show-num [#text(fill: accent)[#section-number(ch-num, sec-num, cfg, fallback: [#sec-num.])]#h(number-gap(cfg, "section", 0.3em))]
        #upper(title)
      ]
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color
    text(size: cfg.subsection-size, weight: "bold", fill: primary, _sticky-title(cfg)[
      #if show-num [#text(fill: accent)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)])]#h(number-gap(cfg, "subsection", 0.4em))]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    text(size: cfg.subsubsection-size, weight: "semibold", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])#h(number-gap(cfg, "subsubsection", 0.4em))]
      #title
    ])
  },
)
