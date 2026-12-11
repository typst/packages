// pzai-thesis-unofficial.typ -- a Typst version of the pzai thesis from https://github.com/th-nuernberg/phd-thesis-template
//
// Usage:
// #import "pzai-thesis-unofficial.typ": pzai-thesis-unofficial
//
// #show: pzai-thesis-unofficial.with(
//   main-title: [A fancy and very good title],
//   translated-title: [A fancy and very good translated title],
//   degree: "Doktor der Ingenieurwissenschaften (Dr.-Ing.)",
//   author: [Mulmus Autorus],
//   birth-info: "geboren am 01.01.2000 in Mulmburg",
//   exam-date: datetime.today().display(),
//   evaluators: (
//     "Prof. Dr. Vorname Nachname",
//     "Prof. Dr. Vorname Nachname",
//   ),
// )
//
// Options
//   fontsize  11pt      -- 10pt / 11pt / 12pt
//   paper     "a4"
//   lang      "en"
//   glossary: none,
//   university: none,
//   bibliography: none,
//   acknowledgements: none,
//   link-color: black,
//
#import "@preview/glossarium:0.5.10": gls, glspl, make-glossary, print-glossary, register-glossary

#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.10": *


#let serif-fonts = ("New Computer Modern", "Latin Modern Roman", "CMU Serif", "Libertinus Serif")
#let sans-fonts = ("New Computer Modern Sans", "Latin Modern Sans", "CMU Sans Serif")

#let in-appendix = state("in-appendix", false)

#let universities = (
  HM: "Hochschule München",
  OTH: "Ostbayerische Technische Hochschule Regensburg",
  THN: "Technische Hochschule Nürnberg Georg Simon Ohm",
)

#let pzai-thesis-unofficial(
  main-title: "",
  translated-title: none,
  degree: "Doktor der Ingenieurwissenschaften (Dr.-Ing.)",
  author: "",
  birth-info: none,
  exam-date: "",
  evaluators: (),
  published: false, // Set to true when ready for publication to include approval text
  university: none,

  acknowledgements: none,
  glossary: none,
  bibliography: none,

  fontsize: 11pt,
  paper: "a4",
  lang: "en",

  link-color: black,

  body,
) = {
  // ==================== General Setup ====================

  let (icon, accent) = if university == universities.HM {
    let img = image("images/HM_Logo.svg", height: 3em)
    (img, rgb("#fc5555").darken(20%))
  } else if university == universities.OTH {
    let img = image("images/OTH_Logo.svg", height: 3em)
    (img, black)
  } else if university == universities.THN {
    let img = image("images/ohm-logo.svg", height: 3em)
    (img, rgb("#c72426").darken(20%))
  } else {
    (none, black)
  }

  // --- Code blocks ---
  show: codly.lang-set_(languages: codly-languages)
  show: codly.theme("one-light", stroke: 0.8pt + gray, radius: 4pt)
  show: codly.number-set_(numbering: "1")
  show raw.where(block: true): codly.new

  // --- Headings ---
  show heading.where(level: 1): it => {
    set par(
      first-line-indent: 0em,
    )

    let name = if in-appendix.get() [Appendix] else [Chapter]

    pagebreak(weak: true, to: "odd")
    v(3.8em)
    if it.numbering != none {
      text(size: 1.2em, fill: luma(100), smallcaps[#name #counter(heading).display(it.numbering)])
      v(0.5em)
    }
    text(size: 1.5em, weight: "bold", it.body)
    v(0.5em)
    line(length: 100%, stroke: 0.6pt)
    v(2em)
  }

  show heading.where(level: 2): it => block(above: 2em, below: 1.1em, sticky: true, {
    set text(size: 1.1em, weight: "bold")
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em) // the gap between the number and the text
    }
    it.body
  })

  show heading.where(level: 3): it => block(above: 2em, below: 1em, sticky: true, {
    set text(size: 1em, weight: "bold")
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em) // the gap between the number and the text
    }
    it.body
  })

  show heading.where(level: 4): it => block(above: 2em, below: 1em, sticky: true, {
    set text(size: 1em, weight: "bold")
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em) // the gap between the number and the text
    }
    it.body
  })

  // --- Links ---
  show link: it => context {
    if type(it.dest) == str {
      text(fill: blue, it)
    } else {
      it
    }
  }

  // --- Glossary ---
  show: if glossary != none { make-glossary } else { it => it }

  // --- General Page Setup ---
  set page(
    paper: "a4",
    margin: (
      inside: 22.5mm,
      outside: 17.5mm,
      top: 22.4mm,
      bottom: 19.6mm,
    ),
  )

  // --- Figures ---
  set figure(numbering: n => numbering("1.1", counter(heading).get().first(), n))

  // ==================== COVER PAGE ====================
  let muted = luma(90)
  let rule(width: 100%, weight: 0.6pt) = line(length: width, stroke: weight + accent)
  let spaced(body) = text(tracking: 0.2em, body)

  page(numbering: none)[
    #set align(center)
    #set par(justify: false, leading: 0.6em)
    #v(1fr)

    // --- Framed Title block ---
    #rule(weight: 1.5pt)
    #v(-0.55em)
    #rule(weight: 0.5pt)
    #v(1.2em)

    #block(width: 90%)[
      #text(size: 24pt, weight: "bold", fill: accent, hyphenate: false)[#main-title]
    ]

    #if translated-title != none [
      #v(1em)
      #block(width: 85%)[
        #text(size: 14pt, style: "italic", fill: muted, hyphenate: false)[#translated-title]
      ]
    ]

    #v(1.2em)
    #rule(weight: 0.5pt)
    #v(-0.55em)
    #rule(weight: 1.5pt)

    #v(2fr)

    // --- Submission statement ---
    #text(size: 15pt)[
      #spaced(smallcaps[Dissertation])
    ]

    #text(size: 12pt)[

      #v(0.8em)
      Dem Promotionszentrum Angewandte Informatik \
      des Verbunds

      #v(0.9em)
      #text(fill: muted)[
        Hochschule für Angewandte Wissenschaften München \
        Technische Hochschule Nürnberg Georg Simon Ohm \
        Ostbayerische Technische Hochschule Regensburg
      ]

      #v(0.9em)
      zur Erlangung des akademischen Grades \
      #v(0.2em)
      #text(size: 13pt, weight: "bold", fill: accent)[#degree]
    ]

    #v(2fr)

    // --- Author ---
    #text(size: 11pt, fill: muted)[#spaced(smallcaps[vorgelegt von])]
    #v(0.3em)
    #rule(width: 3cm, weight: 0.5pt)
    #v(0.3em)
    #text(size: 16pt, weight: "bold")[#smallcaps(author)]

    #if birth-info != none [
      #v(0.2em)
      #text(size: 11pt, fill: muted)[#birth-info]
    ]

    #v(1fr)
    #icon
    #v(1fr)
  ]

  pagebreak()

  // ==================== VERSO / APPROVAL PAGE ====================
  if published [
    #v(4cm)
    #text(size: 10pt)[
      Als Dissertation genehmigt durch das Promotionszentrum Angewandte Informatik des Verbunds der Hochschule für Angewandte Wissenschaften München, der Technischen Hochschule Nürnberg Georg Simon Ohm und der Ostbayerischen Technische Hochschule Regensburg.
    ]
  ]

  v(1fr)

  align(center)[
    #table(
      columns: (6cm, 8cm),
      stroke: none,
      align: (left, left),
      [*Tag der mündlichen Prüfung:*], [#exam-date],
      [*Gutachter:*],
      [
        #for (i, eval) in evaluators.enumerate() [
          #eval #if i < evaluators.len() - 1 [\ ]
        ]
      ],
    )
  ]

  v(1cm)

  pagebreak()

  // ==================== ACKNOWLEDGEMENTS ====================

  if acknowledgements != none {
    text(size: 15pt, weight: "bold")[Acknowledgements]
    v(1em)
    acknowledgements
    pagebreak(to: "odd")
  }

  // ==================== TABLE OF CONTENTS ====================

  set page(numbering: "i")

  show outline.entry.where(level: 1): it => {
    set block(above: 1.5em)
    set text(weight: "bold")
    it
  }

  outline()

  // ==================== MAIN BODY SETUP ====================

  let chapter-starts-here() = {
    let pg = here().page()
    query(heading.where(level: 1)).any(hd => hd.location().page() == pg)
  }
  let is-odd() = { query(heading.where(level: 1)).any(hd => hd.location().page() == pg) }

  // --- Text and paragraphs ---------------------------------------------------
  set text(font: serif-fonts, size: fontsize, lang: lang)

  let leading = 0.55em
  let (par-spacing, indent) = (leading, 1em + leading)
  set par(
    justify: true,
    leading: leading,
    spacing: par-spacing,
    first-line-indent: indent,
  )

  pagebreak(to: "odd")

  set heading(numbering: "1.1")

  //_AI GENERATED START_
  set page(
    numbering: "1",
    header: context {
      let current = here().page()
      let chapter-starts-here = query(heading.where(level: 1)).any(hd => hd.location().page() == current)
      let chapters = query(selector(heading.where(level: 1)).before(here()))

      if not chapter-starts-here and chapters.len() > 0 {
        let ch = chapters.last()

        // Format a heading as "number  title", or just "title" if unnumbered.
        let label-of(hd, prefix: none) = {
          if hd.numbering != none {
            prefix
            numbering(hd.numbering, ..counter(heading).at(hd.location()))
            h(0.6em)
          }
          hd.body
        }

        // Current section: the first one starting on this page,
        // otherwise the last one before this page in the current chapter.
        let on-page = query(heading.where(level: 2)).filter(s => s.location().page() == current)
        let earlier = query(
          selector(heading.where(level: 2)).after(ch.location()).before(here()),
        )
        let sec = if on-page.len() > 0 { on-page.first() } else if earlier.len() > 0 { earlier.last() } else { none }

        let num = counter(page).display()
        set text(size: 0.9em)

        if calc.odd(current) {
          smallcaps(if sec != none { label-of(sec) } else { label-of(ch, prefix: [Chapter ]) })
          h(1fr)
          num
        } else {
          num
          h(1fr)
          // Fall back to the chapter if it has no section yet.
          smallcaps(label-of(ch, prefix: [Chapter ]))
        }
      }
    },
    footer: context {
      let current = here().page()
      let chapter-starts-here = query(heading.where(level: 1)).any(h => h.location().page() == current)
      if chapter-starts-here {
        align(center, counter(page).display())
      }
    },
  )
  //_AI GENERATED END_

  counter(page).update(1)

  if glossary != none {
    register-glossary(glossary)
  }

  body

  // ==================== APPENDIX ====================

  if glossary != none {
    heading(numbering: none)[Acronyms]
    print-glossary(
      // show-all: true,
      user-print-title: entry => {
        let short = entry.at("short", default: none)
        let long = entry.at("long", default: none)
        if short != none and long != none {
          [#strong(short) #h(1em) #long #h(1em)]
        }
      },
      deduplicate-back-references: true,
      glossary,
    )
  }

  outline(
    title: "List of Figures",
    target: figure.where(kind: image),
  )

  outline(
    title: "List of Tables",
    target: figure.where(kind: table),
  )

  if bibliography != none {
    bibliography
  }
}


#let subfigures(
  ..subs,
  columns: auto, // defaults to one column per subfigure
  gutter: 1em, // space between the subfigures
  gap: 1.5em, // space between the subcaptions and the main caption
  caption: none,
) = {
  let subs = subs.pos()
  let n = if columns == auto { subs.len() } else { columns }
  figure(
    {
      // restart (a), (b), ... for every main figure
      counter(figure.where(kind: "subfigure")).update(0)
      grid(
        columns: (1fr,) * n,
        gutter: gutter,
        ..subs.map(((body, cap, ..lbl)) => {
          let f = figure(
            body,
            kind: "subfigure",
            supplement: "",
            numbering: "(a)",
            caption: cap,
          )
          if lbl.len() > 0 { [#f#lbl.first()] } else { f }
        }),
      )
    },
    kind: image,
    gap: gap,
    caption: caption,
  )
}

#let appendix(body) = {
  set heading(numbering: "A.1", supplement: [Appendix])
  counter(heading).update(0)
  in-appendix.update(true)
  body
}
