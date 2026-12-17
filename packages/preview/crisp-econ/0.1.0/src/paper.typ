#import "components.typ": after-heading-state, theorem-kinds
#import "title-page.typ": is-non-empty, render-title-page

#let space-func = [ ].func()

#let extract-plain-text(val) = {
  if type(val) == str {
    val
  } else if type(val) == content {
    if val.func() == space-func {
      " "
    } else if val.has("text") {
      val.text
    } else if val.has("body") {
      extract-plain-text(val.body)
    } else if val.has("children") {
      val.children.map(extract-plain-text).join()
    } else {
      ""
    }
  } else {
    ""
  }
}

/// Main show-rule template for `crisp-econ`, a 1:1 native Typst port of
/// `hchulkim/econ-paper-template`.
#let econ-paper(
  title: none,
  title-footnote: none,
  authors: (),
  author-format: "horizontal",
  date: none,
  date-prefix: "Last updated ",
  article-url: none,
  article-url-label: "Link to Latest version",
  abstract: none,
  keywords: (),
  jel-codes: (),
  blinded: false,
  indent: true,
  line-spacing: 1.2,
  paper: "us-letter",
  margin: 1in,
  font: ("TeX Gyre Pagella", "Palatino", "P052", "Libertinus Serif"),
  math-font: ("Latin Modern Math", "New Computer Modern Math"),
  mono-font: ("TeX Gyre Cursor", "Nimbus Mono PS", "Courier New", "DejaVu Sans Mono"),
  link-color: rgb("#00ADEF"),
  cite-color: rgb("#00ADEF"),
  url-color: rgb("#00ADEF"),
  bibliography-style: auto,
  body,
) = {
  // PDF document metadata (omit author metadata in blinded mode)
  let author-names = if blinded {
    ()
  } else {
    authors.map(a => extract-plain-text(a.at("name", default: ""))).filter(s => s != "")
  }
  set document(
    title: if is-non-empty(title) { title } else { auto },
    author: author-names,
  )

  // Page geometry: US Letter, 1in margins, no running header, centered Arabic page number
  // at exact LaTeX footer baseline y = 42.112pt from bottom (visible on Page 1 too).
  set page(
    paper: paper,
    margin: margin,
    header: none,
    footer-descent: 22.339pt,
    numbering: "1",
    footer: context align(
      center,
      text(size: 10.909pt, fill: black, counter(page).display("1")),
    ),
  )

  // Base typography: 10.909pt (11pt article.cls = 10.95 TeX pt)
  set text(font: font, size: 10.909pt, fill: black)

  // External URLs and DOIs: serif text font (\urlstyle{same}) in url-color
  show link: it => {
    if type(it.dest) == str {
      text(fill: url-color, it)
    } else {
      it
    }
  }

  // Citations: author names and years in cite-color; parens, commas, and semicolons stay black
  show cite: it => {
    set text(fill: cite-color)
    show regex("[(),;]"): set text(fill: black)
    it
  }

  // Math typography: Latin Modern Math / NewCM Math (stylistic-set 6 restores classic \mathcal);
  // right-aligned equation numbers set in Palatino Regular (body font).
  let default-eq-numbering = (..nums) => text(
    font: font,
    size: 10.909pt,
    "(" + numbering("1", ..nums) + ")",
  )
  set math.equation(numbering: default-eq-numbering, supplement: [Equation])
  show math.equation: set text(font: math-font, stylistic-set: 6)

  // Cross-references: color ONLY the reference number in link-color; prefixes & parens stay black
  show ref: it => {
    let el = it.element
    if el == none or it.form != "normal" {
      it
    } else if el.numbering == none {
      it
    } else {
      let fn = el.func()
      let loc = el.location()
      let sup = if it.supplement == auto { el.supplement } else { it.supplement }
      let has-sup = sup != none and sup != []
      if fn == heading {
        let num = numbering(el.numbering, ..counter(heading).at(loc))
        if has-sup {
          [#sup~#link(it.target, text(fill: link-color, num))]
        } else {
          link(it.target, text(fill: link-color, num))
        }
      } else if fn == figure {
        let num = numbering(el.numbering, ..counter(figure.where(kind: el.kind)).at(loc))
        if has-sup {
          [#sup~#link(it.target, text(fill: link-color, num))]
        } else {
          link(it.target, text(fill: link-color, num))
        }
      } else if fn == math.equation {
        let nums = counter(math.equation).at(loc)
        let num-bare = numbering("1", ..nums)
        if not has-sup {
          link(it.target, text(fill: link-color, num-bare))
        } else if el.numbering == default-eq-numbering {
          [#sup~(#link(it.target, text(fill: link-color, num-bare)))]
        } else if type(el.numbering) == str {
          let formatted = numbering(el.numbering, ..nums)
          if formatted.starts-with("(") and formatted.ends-with(")") {
            [#sup~(#link(it.target, text(fill: link-color, formatted.slice(1, -1))))]
          } else {
            [#sup~#link(it.target, text(fill: link-color, formatted))]
          }
        } else {
          [#sup~#link(it.target, text(fill: link-color, numbering(el.numbering, ..nums)))]
        }
      } else {
        it
      }
    }
  }

  // Body baseline spacing metrics (calibrated for 16.259pt baseline-to-baseline at line-spacing: 1.2)
  let body-baselineskip = 13.549pt * line-spacing
  let body-leading = calc.max(body-baselineskip - 7.549pt, 2pt)
  let body-spacing = if indent { body-leading } else { body-leading + 6pt }
  let verbatim-leading = calc.max(body-baselineskip - 6.08pt, 2pt)

  // Inline and block code: full 10.909pt mono-font; shaded #F1F3F5 when lang is set,
  // unshaded verbatim output when lang is none.
  show raw: set text(font: mono-font, size: 10.909pt)
  show raw.where(block: true): it => {
    after-heading-state.update(false)
    if it.lang != none {
      block(
        width: 100%,
        fill: rgb("#F1F3F5"),
        outset: (x: 2.989pt, y: 0pt),
        inset: (x: 0pt, top: 3.44pt, bottom: 5.72pt),
        above: 19.2pt,
        below: 19.2pt,
        breakable: true,
        {
          set par(first-line-indent: 0pt, justify: false, leading: 6.5pt, spacing: 6.5pt)
          it
        },
      )
    } else {
      block(
        width: 100%,
        above: 19.2pt,
        below: 14pt,
        breakable: true,
        {
          set par(
            first-line-indent: 0pt,
            justify: false,
            leading: verbatim-leading,
            spacing: verbatim-leading,
          )
          it
        },
      )
    }
  }

  // Render single-spaced title page (followed by pagebreak) before enabling body spacing/indent
  render-title-page(
    title: title,
    title-footnote: title-footnote,
    authors: authors,
    author-format: author-format,
    date: date,
    date-prefix: date-prefix,
    article-url: article-url,
    article-url-label: article-url-label,
    abstract: abstract,
    keywords: keywords,
    jel-codes: jel-codes,
    blinded: blinded,
  )

  // Body paragraph settings (\spacingset{line-spacing}, 16.936pt parindent, 0pt extra parskip)
  set par(
    justify: true,
    leading: body-leading,
    spacing: body-spacing,
    first-line-indent: if indent { (amount: 16.936pt, all: true) } else { 0pt },
  )

  // Suppress first-line indent ONLY for the first paragraph immediately following a heading
  show par: it => context {
    if indent and par.first-line-indent.amount != 0pt and after-heading-state.get() {
      after-heading-state.update(false)
      set par(first-line-indent: (amount: 0pt, all: false))
      par(first-line-indent: (amount: 0pt, all: false), it.body)
    } else {
      it
    }
  }

  // Display math vertical spacing & after-heading state reset
  show math.equation.where(block: true): set block(above: 15.5pt, below: 15.5pt)
  show math.equation.where(block: true): it => {
    after-heading-state.update(false)
    it
  }

  // Body footnotes: Arabic numerals, 40% x 0.398pt black rule, 8.966pt single-spaced text
  set footnote(numbering: "1")
  set footnote.entry(
    separator: line(length: 40%, stroke: 0.398pt + black),
    indent: 16.139pt,
    clearance: 10.461pt,
    gap: 5.010pt,
  )
  show footnote.entry: it => {
    set text(size: 8.966pt)
    set par(justify: true, leading: 4.754pt, spacing: 5.010pt, first-line-indent: 0pt)
    it
  }

  // Headings up to depth 5 (secnumdepth=5), left-aligned bold, 1em gap after number, no trailing dot
  set heading(numbering: "1.1")
  show heading: it => {
    let lvl = it.level
    let sz = if lvl == 1 {
      14.346pt
    } else if lvl == 2 {
      11.955pt
    } else {
      10.909pt
    }
    let sp-above = if lvl == 1 {
      29.39pt
    } else if lvl == 2 {
      24.58pt
    } else {
      24.9pt
    }
    let sp-below = if lvl == 1 {
      20.48pt
    } else if lvl == 2 {
      16.384pt
    } else if lvl == 3 {
      16.2pt
    } else {
      8.71pt
    }
    let left-pad = if lvl >= 5 { 16.936pt } else { 0pt }
    block(
      width: 100%,
      above: sp-above,
      below: sp-below,
      inset: (left: left-pad),
      sticky: true,
      {
        set text(size: sz, weight: "bold")
        set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
        if it.numbering != none {
          [#counter(heading).display(it.numbering)#h(1em)#it.body]
        } else {
          it.body
        }
      },
    )
    after-heading-state.update(true)
  }

  // Figures, tables, and native theorem-like environments
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10.909pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 6.0pt, spacing: 6.0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(gap: 14.5pt)
  show figure.where(kind: table): set block(above: 16pt, below: 21pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: image): set figure(gap: 11.9pt)
  show figure.where(kind: image): set block(above: 13.5pt, below: 21.65pt)
  show table: set par(first-line-indent: 0pt)

  show figure: it => {
    if it.kind in theorem-kinds {
      after-heading-state.update(false)
      block(
        width: 100%,
        above: 15pt,
        below: 15pt,
        breakable: true,
        align(left, it.body),
      )
      after-heading-state.update(false)
    } else {
      after-heading-state.update(false)
      it
    }
  }

  // Tight lists matching LaTeX \leftmargini = 27.273pt (bullet at 15.207pt)
  set list(indent: 15.207pt, body-indent: 5.957pt, tight: true, spacing: body-leading)
  set enum(indent: 15.207pt, body-indent: 6pt, tight: true, spacing: body-leading)
  show list: it => {
    set par(first-line-indent: 0pt)
    after-heading-state.update(false)
    it
  }
  show enum: it => {
    set par(first-line-indent: 0pt)
    after-heading-state.update(false)
    it
  }

  // Bibliography: bundled MIT econ.csl by default, References heading, exact 10.847pt hanging indent,
  // 16.259pt line spacing, and 24.828pt baseline-to-baseline entry separation.
  let resolved-bib-style = if bibliography-style == auto {
    path("econ.csl")
  } else {
    bibliography-style
  }
  set bibliography(title: [References], style: resolved-bib-style)
  show bibliography: it => {
    set par(
      first-line-indent: 0pt,
      justify: true,
      leading: body-leading,
      spacing: body-leading + 8.569pt,
    )
    show block: b => {
      if b.has("inset") and type(b.inset) == dictionary and b.inset.at("left", default: none) == 1.5em {
        pad(left: 10.847pt, { h(1.5em - 10.847pt); b.body })
      } else {
        b
      }
    }
    it
    after-heading-state.update(false)
  }

  body
}
