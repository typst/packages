// Style: Creative (Student Portfolio)
// ============================================================================
// Clean modern style for student work and portfolios
// PRINT-FRIENDLY: minimal ink, clear hierarchy
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

#let style-creative = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt)[
      #if show-num [
        #text(size: 11pt, fill: accent, weight: "medium", tracking: 0.1em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
        #v(0.25em)
      ]
      #text(size: cfg.part-size, weight: "bold", fill: primary)[#title]
      #v(0.45em)
      #grid(
        columns: (auto, auto, auto, 1fr),
        gutter: 0.35em,
        circle(radius: 3pt, stroke: 1pt + accent),
        circle(radius: 3pt, stroke: 1pt + primary),
        circle(radius: 3pt, stroke: 1pt + cfg.secondary-color),
        line(length: 100%, stroke: 0.8pt + accent),
      )
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #if show-num [
        #text(size: 10pt, fill: accent, weight: "medium")[#cfg.chapter-prefix #chapter-number(num, cfg)]
        #v(0.2em)
      ]
      #text(size: cfg.chapter-size, weight: "bold", fill: primary)[#title]
      #v(0.3em)
      #grid(
        columns: (auto, auto, auto),
        gutter: 0.3em,
        circle(radius: 2.5pt, stroke: 0.8pt + accent),
        circle(radius: 2.5pt, stroke: 0.8pt + primary),
        circle(radius: 2.5pt, stroke: 0.8pt + cfg.secondary-color),
      )
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color

    block(sticky: cfg.sticky-headings)[
      #grid(
        columns: (auto, 1fr),
        column-gutter: number-gap(cfg, "section", 0.6em),
        row-gutter: 0.6em,
        align: horizon,
        [
          #if show-num [
            #circle(radius: 10pt, stroke: 1.5pt + accent)[
              #align(center + horizon)[
                #text(size: 10pt, weight: "bold", fill: accent)[#section-number(ch-num, sec-num, cfg, fallback: [#sec-num])]
              ]
            ]
          ] else [
            #circle(radius: 3pt, stroke: 1pt + accent)
          ]
        ],
        [
          #text(size: cfg.section-size, weight: "bold", fill: primary)[#title]
          #v(-0.4em)
          #line(length: 3em, stroke: 0.8pt + accent)
        ],
      )
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(sticky: cfg.sticky-headings)[
      #grid(
        columns: (auto, auto, 1fr),
        gutter: 0.3em,
        align: horizon,
        box(width: 8pt, height: 2pt, stroke: 0.8pt + cfg.accent-color),
        box(width: 4pt, height: 2pt, stroke: 0.8pt + secondary),
        text(size: cfg.subsection-size, weight: "semibold", fill: primary)[
          #if show-num [#text(fill: secondary)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)])]#h(number-gap(cfg, "subsection", 0.3em))]
          #title
        ],
      )
    ]
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    text(size: cfg.subsubsection-size, fill: primary, _sticky-title(cfg)[
      #text(fill: cfg.accent-color)[→]#h(0.2em)
      #if show-num [#text(fill: secondary)[#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)])]#h(number-gap(cfg, "subsubsection", 0.2em))]
      #text(weight: "medium")[#title]
    ])
  },
)
