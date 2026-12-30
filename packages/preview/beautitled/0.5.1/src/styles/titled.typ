// Style: Titled (Original/Default)
// ============================================================================
// The original titled style - boxed sections with floating labels
// Perfect for school documents, exercises, and educational materials
// PRINT-FRIENDLY: thin strokes only
// ============================================================================

#import "../typography.typ": number-gap, colon-space, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

#let titled-chapter-info = state("titled-chapter-info", (num: none, title: none))

#let style-titled = (
  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, stroke: 1pt + primary, inset: (x: 1.2em, y: 1em))[
      #align(center)[
        #if show-num [
          #text(size: 10pt, weight: "regular", fill: secondary, tracking: 0.14em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
          #v(0.45em)
        ]
        #text(size: cfg.part-size, weight: "bold", fill: primary)[#title]
      ]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    // Store chapter info for section labels (both number and title)
    if show-num {
      titled-chapter-info.update((num: num, title: title))
    } else {
      titled-chapter-info.update((num: none, title: title))
    }

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #text(size: cfg.chapter-size, weight: "bold", fill: primary)[
          #if show-num [#cfg.chapter-prefix #chapter-number(num, cfg)#colon-space(): ]
          #title
        ]
      ]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => context {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    let show-ch = cfg.at("show-chapter-in-section", default: true)
    let ch-info = titled-chapter-info.get()

    let label-text = text(size: 9pt, weight: "regular", fill: secondary)[
      #if show-ch and ch-info.num != none [
        // in the appendix the chapter goes by its prefix: "Annexe A", not "Ch. A"
        #if cfg.at("appendix", default: false) [#cfg.chapter-prefix] else [Ch.] #chapter-number(ch-info.num, cfg) : #ch-info.title #h(0.3em) — #h(0.3em)
      ]
      #if show-num [#text(tracking: 0.1em)[#upper(cfg.section-prefix) #section-number(ch-num, sec-num, cfg, fallback: [#sec-num])]]
    ]

    block(width: 100%, above: 0pt, below: 0pt, stroke: 0.8pt + primary, inset: (x: 1em, y: 0.8em), sticky: cfg.sticky-headings)[
      #place(top + left, dy: -1em - 2.5pt, dx: 0pt)[
        #box(fill: white, inset: (x: 2pt, y: 2pt))[#label-text]
      ]
      #align(center)[#text(size: cfg.section-size, weight: "bold", fill: primary)[#title]]
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    text(size: cfg.subsection-size, weight: "bold", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)]) #h(number-gap(cfg, "subsection", 0.5em))]
      #title
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    text(size: cfg.subsubsection-size, weight: "semibold", fill: primary, _sticky-title(cfg)[
      #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#"\u{2060}.\u{2060}"#str(subsec-num)#"\u{2060}.\u{2060}"#str(subsubsec-num)]) #h(number-gap(cfg, "subsubsection", 0.4em))]
      #title
    ])
  },
)
