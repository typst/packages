#import "theme.typ": *
#import "figure.typ": diagram, render-figure, render-caption

#let logo = image("../assets/docdes.svg", width: 28mm, alt: "DocDes")
#let is-cover() = query(<docdes-cover>).any(mark => mark.location().page() == here().page())
#let separator = context line(length: 19mm, stroke: 1.2pt + if is-cover() { cover-frame } else { accent })

// 自动日期保留 PDF 的编译时间，页眉只显示年月日。
#let header-date(date, font-date) = {
  if date == none { return [] }
  let day = if date == auto { datetime.today() } else { date }
  text(font: font-date, size: 11.5pt, fill: muted, tracking: 0.02em,
    day.display("[year] / [month] / [day]"))
}

#let running-head(date, font-date) = grid(
  columns: (1fr, auto), align: horizon, row-gutter: 1mm,
  logo,
  header-date(date, font-date),
  grid.cell(colspan: 2, rect(width: 100%, height: 2pt, fill: header-gradient)),
)

#let running-foot(font-page) = context {
  // Typst 在有脚注的页面自动绘制分隔线，空页脚则在同侧补一条。
  let p = here().page()
  let has-notes = query(footnote).any(n => n.location().page() == p)
  grid(
    columns: (1fr, auto), align: horizon,
    if not has-notes { separator },
    if page.numbering != none {
      text(font: font-page, size: 10.5pt, fill: muted)[
        #text(12pt, weight: "bold", fill: ink, two-digits(counter(page).get().first()))
        \/ #two-digits(counter(page).final().first())
      ]
    },
  )
}

// 目录和正文共用章号栏、标题栏与下方的两段分隔线。
#let chapter-row(
  prefix, title, number-font: fonts.chapter, number-size: 26pt,
  number-color: chapter-red, number-width: 11mm, ruled: true, rule-paint: rule,
) = grid(
  columns: (number-width, 1fr), column-gutter: 16mm - number-width, row-gutter: 3.5mm,
  align: horizon,
  if prefix != none {
    text(font: number-font, size: number-size, weight: "bold", fill: number-color, prefix)
  },
  title,
  ..if ruled {
    (line(length: 100%, stroke: 1.2pt + black), line(length: 100%, stroke: 0.65pt + rule-paint))
  } else { () },
)

// 正文二级标题不编号，目录沿用独立的缩进和引导线。
#let section-heading(title) = block(
  above: 8mm, below: 4mm, sticky: true, breakable: false, width: 100%,
  grid(
    columns: (auto, 1fr), column-gutter: 3.2mm, align: horizon,
    rect(width: 1.6mm, height: 6.4mm, fill: amber, stroke: none),
    text(18pt, tracking: 0.025em, weight: 700, fill: ink, title),
  ),
)

#let contents-row(it, font-page, font-chapter: fonts.chapter, row-gap: 4mm) = {
  let chapter = it.level == 1
  let prefix = it.prefix()
  let size = if chapter { 14.5pt } else { 10.8pt }
  let color = if chapter { ink } else { muted }
  let indent = (it.level - 1) * 7mm
  let leader = (paint: contents-gradient, thickness: 0.55pt, dash: (2.5pt, 2.2pt))
  link(it.element.location(), block(
    width: 100%, breakable: false,
    above: if chapter { 6mm } else { 0pt }, below: 0pt,
    inset: if chapter { (bottom: 1.5mm) } else { (y: row-gap / 2) },
    chapter-row(
      prefix, number-font: font-chapter, ruled: chapter, rule-paint: contents-gradient,
      pad(left: indent, grid(
        columns: (auto, 1fr, auto), column-gutter: 3mm, align: horizon,
        text(size, fill: color, weight: if chapter { 500 } else { 400 }, it.body()),
        line(length: 100%, stroke: leader),
        text(font: font-page, size: size + 2pt, fill: color,
          weight: if chapter { 700 } else { 400 }, it.page()),
      )),
    ),
  ))
}

/// A4 策划书。margin 接受 Typst page.margin 支持的长度或字典。
#let docdes(
  title: none,
  author: (),
  date: auto,
  lang: "zh",
  margin: (x: 22mm, top: 32mm, bottom: 25mm),
  font-zh: fonts.zh,
  font-en: fonts.en,
  font-date: fonts.script,
  font-page: fonts.script,
  font-chapter: fonts.chapter,
  font-code: fonts.code,
  contents-gap: 4mm,
  body,
) = {
  assert(lang in ("zh", "en"), message: "Supported document languages: zh, en")
  let en = lang == "en"
  let labels = if en {
    (equation: [Eq.], figure: [Figure], table: [Table])
  } else {
    (equation: [式], figure: [图], table: [表])
  }
  set document(title: title, author: author, date: date)
  set text(
    lang: lang, region: if en { "US" } else { "CN" }, size: 11.8pt, fill: body-color,
    font: if en { (font-en, font-zh) } else { ((name: font-en, covers: "latin-in-cjk"), font-zh) },
  )
  set par(leading: 0.87em, spacing: 1em, justify: true)
  show raw: set text(font: (font-code, font-zh))
  set math.equation(numbering: equation-number, supplement: supplement-label(labels.equation))
  // 公式引用排为“式(3)”，图表引用保留前缀与数字之间的空格。
  show ref: it => {
    if not en and it.element != none and it.element.func() == math.equation and it.supplement == auto {
      text(spacing: 0pt, it)
    } else { it }
  }
  set page(
    paper: "a4", margin: margin, fill: glacier-gray, numbering: "1",
    header: running-head(date, font-date), header-ascent: 20%,
    footer: running-foot(font-page), footer-descent: 34%,
  )
  set footnote.entry(separator: separator, clearance: 5mm, gap: 2mm)
  show footnote.entry: set text(size: 9pt, fill: muted)
  show footnote.entry: set par(leading: 0.6em, justify: false)
  show footnote: set text(fill: accent)

  set heading(numbering: none)
  show heading.where(level: 1): set heading(numbering: (n, ..rest) => two-digits(n))
  show heading: set text(fill: ink, weight: 700)
  show heading.where(level: 1): set block(above: 1.6em, below: 5mm, breakable: false)
  show heading.where(level: 1): it => context {
    set text(size: 25pt, fill: ink)
    if it.numbering == none {
      it.body
    } else {
      chapter-row(counter(heading).display(it.numbering), it.body,
        number-font: font-chapter, number-size: 32pt, number-width: 12.5mm)
    }
  }
  show heading.where(level: 2): it => section-heading(it.body)
  show outline.entry: it => {
    if it.element.func() == heading {
      contents-row(it, font-page, font-chapter: font-chapter, row-gap: contents-gap)
    } else { it }
  }
  show strong: set text(fill: ink, weight: 650)
  set figure(numbering: two-digits, gap: 2mm)
  set figure.caption(separator: h(2mm))
  show figure.where(kind: image): set figure(supplement: supplement-label(labels.figure))
  show figure.where(kind: table): set figure(supplement: supplement-label(labels.table))
  show figure.where(kind: table): set block(breakable: true)
  show figure: render-figure
  show figure.caption: render-caption
  set table(
    stroke: (x: none, y: 0.55pt + rule),
    inset: (x: 3mm, y: 3.6mm),
  )
  show table: set text(size: 10.5pt)
  show table: set par(justify: false, leading: 0.55em)
  show table.cell.where(y: 0): set text(weight: 600, fill: accent)
  body
}

// 题签与副标题和主标题左对齐，保留上下间距。
#let cover-label(body, large: false) = box(
  inset: (y: if large { 3.6mm } else { 2.5mm }),
  text(
    size: if large { 30pt } else { 17pt },
    tracking: if large { 0.05em } else { 0.12em },
    top-edge: "bounds", bottom-edge: "bounds", fill: cover-accent, body,
  ),
)

// 封面署名沿用文档作者顺序，长名单在姓名栏内换行。
#let cover-authors(authors, en: false) = grid(
  columns: (auto, auto, 1fr), column-gutter: 4mm, align: horizon,
  text(11pt, tracking: 0.18em, fill: muted, if en { [BY] } else { [作者] }),
  line(length: 10mm, stroke: 0.9pt + cover-accent),
  text(15pt, fill: ink, authors.join(if en { ", " } else { "、" })),
)

#let cover-heading(kicker, title, subtitle, authors, en: false) = {
  let rows = (
    if kicker != none { cover-label(kicker) },
    if title != none {
      text(
        size: if en { 47pt } else { 54pt },
        tracking: if en { 0.01em } else { 0.06em },
        weight: 500, fill: ink, title,
      )
    },
    if subtitle != none { cover-label(subtitle, large: true) },
    if authors.len() > 0 { cover-authors(authors, en: en) },
  )
  grid(columns: (1fr,), row-gutter: 7mm, ..rows.filter(row => row != none))
}

// 封面和目录均可省略。目录和页脚共用从正文首页开始的逻辑页码。
#let start-body() = {
  pagebreak(weak: true)
  counter(page).update(1)
}

/// 封面默认读取文档标题和作者，位置参数仅覆盖封面标题。
#let cover(kicker: none, subtitle: none, artwork: none, intro: none, ..args) = {
  let titles = args.pos()
  assert(args.named() == (:) and titles.len() <= 1, message: "cover 至多接受一个位置参数作为封面标题")
  pagebreak(weak: true)
  set page(numbering: none)
  [#metadata(none) <docdes-cover>]
  v(0.45fr)
  context cover-heading(kicker, titles.at(0, default: document.title), subtitle, document.author, en: text.lang == "en")
  if artwork != none {
    v(0.8fr)
    artwork
  }
  if intro != none {
    v(0.6fr)
    intro
  }
  v(0.5fr)
  start-body()
}

/// 独立目录页。长目录自然续页，前后允许已有分页符。
#let contents(depth: 2, title: auto) = {
  pagebreak(weak: true)
  set page(numbering: none)
  block(width: 100%, sticky: true, below: 10mm, inset: (top: 4mm))[
    #context {
      let en = text.lang == "en"
      let heading = if title != auto { title } else if en { [Contents] } else { [目录] }
      let label = text(31pt, fill: ink, weight: 500, heading)
      if en { label } else { [#label #h(4mm)#eyebrow[CONTENTS]] }
    }
  ]
  outline(title: none, depth: depth)
  start-body()
}
