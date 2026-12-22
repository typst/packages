// Style: Vintage
// ============================================================================
// Classic book style with ornamental elements
// PRINT-FRIENDLY: text ornaments only
// ============================================================================

#import "../typography.typ": number-gap, part-number, chapter-number, section-number, subsection-number, subsubsection-number, _sticky-title

// Bare numbers as this style prints them (see _default-numbers in lib.typ).
// The renderers below and beautitled-ref both use them.
#let _numbers = (
  chapter: n => [#numbering("I", n)],
  section: (ch, sec) => [#numbering("I", sec)],
  subsection: (ch, sec, sub) => [#numbering("i", sub)],
  subsubsection: (ch, sec, sub, subsub) => [#numbering("a", subsub)],
)

#let style-vintage = (
  numbers: _numbers,

  part: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt)[
      #align(center)[
        #text(size: 8pt, fill: secondary)[✦ ✦ ✦]
        #v(0.55em)
        #if show-num [
          #text(size: 10pt, style: "italic", fill: secondary)[#cfg.part-prefix]
          #v(0.25em)
          #text(size: 38pt, fill: secondary.lighten(30%))[#part-number(num, cfg)]
          #v(0.35em)
        ]
        #line(length: 7em, stroke: 0.5pt + secondary)
        #v(0.45em)
        #text(size: cfg.part-size, style: "italic", fill: primary)[#title]
        #v(0.45em)
        #text(size: 10pt, fill: secondary)[— ❦ —]
      ]
    ]
  },

  chapter: (title, num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #text(size: 8pt, fill: secondary)[✦ ✦ ✦]
        #v(0.4em)
        #if show-num [
          #text(size: 10pt, style: "italic", fill: secondary)[#cfg.chapter-prefix]
          #v(0.2em)
          #text(size: 32pt, fill: secondary.lighten(30%))[#chapter-number(num, cfg, fallback: (_numbers.chapter)(num))]
          #v(0.3em)
        ]
        #line(length: 6em, stroke: 0.4pt + secondary)
        #v(0.4em)
        #text(size: cfg.chapter-size, style: "italic", fill: primary)[#title]
        #v(0.4em)
        #text(size: 10pt, fill: secondary)[— ❦ —]
      ]
    ]
  },

  section: (title, ch-num, sec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(width: 100%, above: 0pt, below: 0pt, sticky: cfg.sticky-headings)[
      #align(center)[
        #text(size: 8pt, fill: secondary)[§]
        #h(0.2em)
        #if show-num [
          #text(size: 10pt, fill: secondary)[#section-number(ch-num, sec-num, cfg, fallback: [#(_numbers.section)(ch-num, sec-num).])]
          #h(number-gap(cfg, "section", 0.3em))
        ]
        #text(size: cfg.section-size, style: "italic", fill: primary)[#title]
        #h(0.2em)
        #text(size: 8pt, fill: secondary)[§]
      ]
    ]
  },

  subsection: (title, ch-num, sec-num, subsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    text(fill: primary, _sticky-title(cfg)[
      #text(size: 8pt, fill: secondary)[❧]#h(0.3em)
      #if show-num [#text(size: 10pt, style: "italic", fill: secondary)[#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#(_numbers.subsection)(ch-num, sec-num, subsec-num).])]#h(number-gap(cfg, "subsection", 0.2em))]
      #text(size: cfg.subsection-size, style: "italic")[#title]
    ])
  },

  subsubsection: (title, ch-num, sec-num, subsec-num, subsubsec-num, cfg, show-num) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color

    block(sticky: cfg.sticky-headings)[
      #pad(left: 1em)[
        #text(size: cfg.subsubsection-size, style: "italic", fill: primary)[
          #if show-num [#text(fill: secondary)[(#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: (_numbers.subsubsection)(ch-num, sec-num, subsec-num, subsubsec-num)))]#h(number-gap(cfg, "subsubsection", 0.2em))]
          #title
        ]
      ]
    ]
  },
)
