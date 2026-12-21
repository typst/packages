// Style: Modern
// ============================================================================
// Clean contemporary style with accent line
// PRINT-FRIENDLY: small accent bar only
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title, _two-digits

#let style-modern = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt)[
      #if show-num [
        #text(size: 12pt, fill: accent, weight: "bold", tracking: 0.12em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
        #v(0.35em)
      ]
      #text(size: cfg.part-size, weight: "bold", fill: primary)[#title]
      #v(0.35em)
      #box(width: 72pt, height: 2.5pt, fill: accent)
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #if show-num [
        #text(size: 12pt, fill: accent, weight: "bold")[#chapter-number(num, cfg, fallback: [#_two-digits(num)])]
        #h(number-gap(cfg, "chapter", 0.5em))
        #box(width: 2pt, height: 1.2em, fill: accent)
        #h(number-gap(cfg, "chapter", 0.5em))
      ]
      #text(size: cfg.chapter-size + 4pt, weight: "bold", fill: primary)[#title]
      #v(0.2em)
      #box(width: 40pt, height: 2pt, fill: accent)
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #box(width: 4pt, height: 4pt, fill: accent)
      #h(0.5em)
      #text(size: cfg.section-size, weight: "bold", fill: primary)[
        #if show-num [#text(fill: accent)[#section-number(ch-num, sec-num, cfg, fallback: [#sec-num])] #h(number-gap(cfg, "section", 0.3em))]
        #title
      ]
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color
    text(size: cfg.subsection-size, weight: "semibold", fill: primary, _sticky-title(cfg)[
      #if show-num [#text(fill: accent)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)])]#h(number-gap(cfg, "subsection", 0.4em))]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    text(size: cfg.subsubsection-size, weight: "medium", fill: primary, _sticky-title(cfg)[
      #if show-num [#text(fill: secondary)[#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])]#h(number-gap(cfg, "subsubsection", 0.3em))]
      #title
    ])
  },
)
