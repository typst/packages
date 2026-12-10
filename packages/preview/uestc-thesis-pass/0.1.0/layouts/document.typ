#import "../utils/style.typ": mixed-font
#import "../utils/numbering.typ": numbered-objects, chapter-number
#import "../utils/metrics.typ": typography
#import "../utils/footnotes.typ": footnotes
#import "../utils/figures.typ": render-caption
#import "../utils/bibliography.typ": bibliography-style

#let document-layout(config, fonts, bib-style, body) = {
  let metrics = typography(config)
  let unit = metrics.unit
  let graduate = config.doctype != "bachelor"
  let bib-style = bibliography-style(bib-style)
  set document(
    title: config.info.title,
    author: if config.anonymous { () } else { (config.info.author,) },
    keywords: if config.anonymous { ("学位论文",) } else { ("UESTC", "学位论文") },
  )
  set page(
    paper: "a4",
    margin: 30mm,
    numbering: none,
    header-ascent: if graduate { 13.4pt } else { 16.611pt },
    footer-descent: if graduate { 19.317pt } else { 25.703pt },
  )
  set text(
    font: mixed-font(fonts),
    size: 12 * unit,
    lang: "zh",
    region: "CN",
    top-edge: metrics.top,
    bottom-edge: -metrics.bottom,
    overhang: false,
  )
  set par(
    justify: true,
    first-line-indent: (amount: 24 * unit, all: true),
    leading: 0pt,
    spacing: 0pt,
  )
  set heading(numbering: chapter-number, supplement: [章])
  // Distinguish consecutive headings from headings separated by body content.
  show par: it => [#metadata("uestc-body")#it]
  show heading: it => {
    show par: p => p
    set par(first-line-indent: 0pt)
    set text(font: mixed-font(fonts, chinese: "hei"))
    let size = (
      (if it.level == 1 { 15 } else if it.level <= 3 { 14 } else { 12 }) * unit
    )
    let factor = if it.supplement == [参考文献] { 1.667 } else { 1.391 }
    set text(
      size: size,
      top-edge: if graduate { metrics.top } else {
        size * factor - metrics.bottom
      },
      bottom-edge: -metrics.bottom,
      weight: if it.supplement == [ABSTRACT] { "bold" } else { "regular" },
    )
    let title = it.body
    // Keep visual spacing out of navigation and running heads.
    if (
      it.level == 1
        and it.numbering == none
        and title in ([摘要], [目录], [致谢])
    ) {
      title = title.text.clusters().join(h(1em))
    }
    let rendered = if it.numbering == none { title } else {
      context {
        let number = numbering(
          it.numbering,
          ..counter(heading).at(it.location()),
        )
        let number = if graduate { strong(number) } else { number }
        [#number#h(size / 2)#it.body]
      }
    }
    if it.level == 1 {
      pagebreak(weak: true)
      v(if graduate { 24pt } else { metrics.baseline }, weak: false)
      block(above: 0pt, below: 18 * unit, sticky: true, width: 100%)[#align(
          center,
          rendered,
        )]
    } else {
      context {
        let previous = query(
          selector(heading).before(it.location(), inclusive: false),
        )
        let adjacent = (
          graduate
            and previous.len() > 0
            and query(
              selector(metadata.where(value: "uestc-body"))
                .or(figure)
                .or(math.equation)
                .or(raw)
                .after(previous.last().location())
                .before(it.location()),
            ).len()
              == 0
        )
        block(
          above: if adjacent { 0pt } else {
            (if it.level == 2 { 18 } else { 12 }) * unit
          },
          below: 6 * unit,
          sticky: true,
          rendered,
        )
      }
    }
  }
  set figure.caption(separator: h(0.5em))
  set figure(gap: 6 * unit)
  show figure.caption: set text(
    size: 10.5 * unit,
    top-edge: metrics.caption - metrics.bottom,
    bottom-edge: -metrics.bottom,
  )
  show figure.caption: set par(
    first-line-indent: 0pt,
    leading: 0pt,
    spacing: 0pt,
  )
  show figure: set text(size: 10.5 * unit)
  show figure: set block(
    above: if graduate { 6pt } else { 9 * unit },
    below: if graduate { 12pt } else { 9 * unit },
  )
  show figure.where(kind: table): set block(
    above: if graduate { 12pt } else { 9 * unit },
    below: if graduate { 6pt } else { 9 * unit },
  )
  show figure.where(kind: table): set figure(
    gap: if graduate { 6pt } else { 9 * unit },
  )
  show table: set text(size: 10.5 * unit, top-edge: 0.8em, bottom-edge: -0.2em)
  show table: set par(
    first-line-indent: 0pt,
    justify: false,
    leading: if graduate { 2.1pt } else { (12.6 * 1.391 - 10.5) * unit },
    spacing: 0pt,
  )
  show math.equation: set text(font: fonts.math, size: 1em)
  show math.equation.where(block: true): set par(leading: 0.45em)
  show math.equation.where(block: true): set block(
    above: if graduate { 6pt } else { 8 * unit },
    below: if graduate { 6pt } else { 8 * unit },
  )
  show raw: set text(
    font: mixed-font(fonts, latin: "mono"),
    size: if graduate { 9pt } else { 12 * unit },
  )
  show figure.caption: it => {
    show raw: set text(size: 10.5 * unit)
    render-caption(config, it)
  }
  show raw.where(block: true): set block(
    inset: 10pt,
    fill: luma(96%),
    above: 9pt,
    below: 9pt,
  )
  set cite(style: bib-style)
  set bibliography(style: bib-style, title: none)
  show: numbered-objects.with(config)
  show: footnotes.with(config)
  if graduate { body } else {
    set list(indent: 19.8 * unit, body-indent: 10.2 * unit, spacing: 0pt)
    set enum(indent: 15 * unit, body-indent: 6 * unit, spacing: 0pt)
    body
  }
}
