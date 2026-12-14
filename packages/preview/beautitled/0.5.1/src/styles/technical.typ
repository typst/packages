// Style: Technical
// ============================================================================
// Engineering/documentation style with clear structure
// PRINT-FRIENDLY: thin borders, no fills
// ============================================================================

#import "../typography.typ": chapter-tag, number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

// Bare numbers as this style prints them (see _default-numbers in lib.typ).
// The renderers below and beautitled-ref both use them.
#let _numbers(cfg) = (
  section: (ch, sec) => [#if ch > 0 [#chapter-tag(ch, cfg).]#sec],
  subsection: (ch, sec, sub) => [#if ch > 0 [#chapter-tag(ch, cfg).]#str(sec)#"\u{2060}.\u{2060}"#str(sub)],
)

#let style-technical = (
  numbers: _numbers,

  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, stroke: (left: 2pt + primary, bottom: 0.8pt + secondary), inset: (left: 1.1em, bottom: 0.65em, y: 0.6em))[
      #if show-num [
        #text(size: 9pt, fill: secondary, tracking: 0.14em)[#upper(cfg.part-prefix)]
        #h(0.35em)
        #text(size: 20pt, weight: "bold", fill: primary)[#part-number(num, cfg)]
        #v(0.15em)
      ]
      #text(size: cfg.part-size, weight: "bold", fill: primary)[#title]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(
      width: 100%,
      above: 0pt,
      below: 0pt,
      stroke: (left: 1.5pt + primary, bottom: 0.5pt + secondary),
      inset: (left: 1em, bottom: 0.5em, y: 0.5em),
      sticky: cfg.sticky-headings,
    )[
      #if show-num [
        #text(size: 9pt, fill: secondary, tracking: 0.1em)[#upper(cfg.chapter-prefix)]
        #h(0.3em)
        #text(size: 16pt, weight: "bold", fill: primary)[#chapter-number(num, cfg)]
        #v(0.1em)
      ]
      #text(size: cfg.chapter-size, weight: "bold", fill: primary)[#title]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(sticky: cfg.sticky-headings)[
      #grid(
        columns: (auto, 1fr),
        column-gutter: number-gap(cfg, "section", 0.6em),
        row-gutter: 0.6em,
        align: horizon,
        [
          #if show-num [
            #box(stroke: 0.8pt + primary, inset: (x: 0.4em, y: 0.2em))[
              #text(size: 10pt, weight: "bold", fill: primary)[#section-number(ch-num, sec-num, cfg, fallback: (_numbers(cfg).section)(ch-num, sec-num))]
            ]
          ]
        ],
        text(size: cfg.section-size, weight: "bold", fill: primary)[#title],
      )
      #v(-0.2em)
      #line(length: 100%, stroke: (paint: secondary, thickness: 0.5pt, dash: "dotted"))
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    text(size: cfg.subsection-size, weight: "bold", fill: primary, _sticky-title(cfg)[
      #if show-num [
        #text(size: 9pt, fill: secondary)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: (_numbers(cfg).subsection)(ch-num, sec-num, subsec-num))]
        #h(number-gap(cfg, "subsection", 0.5em))
      ]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(sticky: cfg.sticky-headings)[
      #pad(left: 0.8em)[
        #text(size: cfg.subsubsection-size, weight: "semibold", fill: primary)[
          #if show-num [#text(size: 9pt, fill: secondary)[#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])]#h(number-gap(cfg, "subsubsection", 0.4em))]
          #title
        ]
      ]
    ]
  },
)
