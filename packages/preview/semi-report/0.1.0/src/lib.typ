#import "@preview/theorion:0.6.0": *
#import cosmos.fancy: * // 控制 theorion 的样式
#import "@preview/numbly:0.1.0": numbly
#import "@preview/pointless-size:0.1.2": zh
#import "@preview/cheq:0.4.0": checklist
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *
#import "@preview/i-figured:0.2.4"

#let default-font = (
  main: "Times New Roman",
  mono: "DejaVu Sans Mono",
  cjk-serif: "SimSun",
  cjk-sans: "SimHei",
)

/// 三线表
/// - top-stroke (length): 顶线和底线的粗细。
/// - header-stroke (length): 栏目线的粗细。
/// - caption (content | none): 表格标题。
/// - inset (dictionary): 表格内容的内边距。
/// - tbl (content): 表格内容。
/// -> figure
#let three-line-table(top-stroke: 1.5pt, header-stroke: 0.75pt, caption: none, inset: (x: 0.8em, y: 0.4em), tbl) = {
  // 处理表格的元数据
  let meta = tbl.fields()
  meta.stroke = none
  meta.remove("children")
  // 处理表格的内容
  let header = tbl.children.find(c => c.func() == table.header)
  let cells = tbl.children.filter(c => c.func() == table.cell)
  if header == none {
    let columns = meta.columns.len()
    header = table.header(..cells.slice(0, columns))
    cells = cells.slice(columns)
  }
  let tbl = table(
    ..meta,
    inset: (col, row) => if row == 0 {
      (x: inset.x, y: inset.y * 1.5)
    } else {
      (x: inset.x, y: inset.y)
    },
    table.hline(stroke: top-stroke),
    header,
    table.hline(stroke: header-stroke),
    ..cells,
    table.hline(stroke: top-stroke),
  )

  return figure(tbl, caption: caption, kind: table)
}

/// 编号图片
/// - caption (string | none): 图片标题。
/// - image_content (content): 图片。
/// -> figure
#let img(caption: none, image_content) = {
  return figure(image_content, caption: caption, kind: image)
}


/// 模板的核心类，规范了文档的格式。
/// - media (string): 显示模式，可选值为 `"screen"` 和 `"print"`。默认为 `"print"`。
/// - size (length): 字体大小。默认为 `12pt`。
/// - title (string): 文档的标题。
/// - author (string): 作者。
/// - subject (string): 课程名。
/// - semester (string): 学期。
/// - date (datetime): 时间。注意，在 WASM 环境下，`datetime` 会使用 UTC 时间。
/// - font (object): 字体。默认为 `default-font`。如果你想使用不同的字体，可以传入一个字典，包含 `main`、`mono`、`cjk-serif` 和 `cjk-sans` 字段。
/// - cjk-latin-spacing (auto | none): CJK 与英文字符间的空格。可选值为 `"auto"` 和 `"none"`。
/// - code-style (dictionary | none): 代码块样式，可传入一个字典自定义样式，传入 none 则使用基础样式。
/// - first-line-indent (auto | dictionary): 首行缩进。可选值为 `"auto"` 和一个字典，字典包含 `amount`（缩进量）和 `all`（是否对所有段落生效）字段。
/// - show-cover (bool): 是否显示封面。
/// - show-outline (bool): 是否显示目录。
/// - outline-depth (int): 目录深度。
/// - lang (string): 语言。默认为 `zh`。
/// - region (string): 地区。默认为 `cn`。
/// - body (content): 文档的内容。
/// -> content
#let report(
  media: "print",
  size: 12pt,
  title: none,
  author: none,
  subject: none,
  semester: none,
  date: auto,
  font: default-font,
  cjk-latin-spacing: auto,
  code-style: auto,
  first-line-indent: (amount: 0em, all: true),
  show-cover: false,
  show-outline: false,
  outline-depth: 2,
  lang: "zh",
  region: "cn",
  body,
) = {
  assert(media in ("screen", "print"), message: "media must be 'screen' or 'print'")
  let page-margin = if media == "screen" { (x: 50pt, top: 45pt, bottom: 60pt) } else { (x: 2.54cm, y: 3.18cm) }
  let font = default-font + font
  date = if date == auto { datetime.today() }
  // 此处设置页面大小，是方便导出为图片时，目录和标题也是相同大小
  set page(paper: "a4", margin: page-margin)

  // 设置字体。
  set text(
    font: ((name: font.main, covers: "latin-in-cjk"), font.cjk-serif),
    size: size,
    lang: lang,
    region: region,
    cjk-latin-spacing: cjk-latin-spacing,
  )

  // 数学公式
  show math.equation: it => {
    set block(breakable: true)
    show regex("\p{script=Han}"): set text(font: font.cjk-serif)
    it
  }

  // 设置段落样式。
  set par(
    justify: true,
    leading: 0.8em,
    first-line-indent: if first-line-indent == auto {
      (amount: 2em, all: true)
    } else {
      first-line-indent
    },
  )

  // 设置标题样式。
  set heading(numbering: numbly("{1:一}、", "（{2:一}）、", "{3:1}、", "（{4:1}）、"))
  show heading: it => {
    show h.where(amount: 0.3em): none
    it
  }
  show heading: set block(spacing: 1.2em)

  // 设置双编号。
  show figure.where(kind: table): set figure.caption(position: top)
  show heading: i-figured.reset-counters
  show figure: i-figured.show-figure.with(numbering: "1-1")
  show math.equation: i-figured.show-equation.with(numbering: "（1-1）", only-labeled: true)

  // 设置代码块样式。
  // 多行代码块
  show: codly-init.with()
  show raw: set text(font: (font.mono, font.cjk-sans))

  let basic-code-style = (
    fill: rgb("#f6f8fa"), // GitHub 风格的背景色
    zebra-fill: none,
    display-name: false,
    display-icon: false,
    number-format: none,
  )

  if code-style == auto {
    codly(
      languages: codly-languages,
    )
  } else if type(code-style) == dictionary {
    let opts = (:)
    if "fill" in code-style { opts.fill = code-style.fill }
    if "show-zebra" in code-style and code-style.show-zebra == false {
      opts.zebra-fill = none
    }
    if "show-number" in code-style and code-style.show-number == false {
      opts.number-format = none
    }
    if "show-name" in code-style { opts.display-name = code-style.show-name }
    if "show-icon" in code-style { opts.display-icon = code-style.show-icon }

    codly(languages: codly-languages, ..opts)
  } else {
    codly(..basic-code-style)
  }

  // 行内代码块
  show raw.where(block: false): it => box(
    fill: rgb("#f0f1f2"), // GitHub 风格的背景色
    inset: (x: 3pt), // 文字边距
    outset: (y: 3pt), // 背景边距
    radius: 4pt,
    it,
  )

  // 设置链接样式。
  show link: it => {
    if type(it.dest) == str {
      set text(fill: blue)
      it
    } else {
      it
    }
  }

  // 设置列表样式。
  set list(indent: 1em)
  set enum(indent: 1em)

  // 设置引用样式。
  set bibliography(style: "ieee")

  // 基础设置。
  set document(title: title, author: if type(author) == str { author } else { () }, date: date)

  // 封面。
  if show-cover {
    set text(font: font.cjk-sans)
    align(center + horizon)[
      // 装饰线
      #line(length: 6em, stroke: 2pt)
      #v(2em)
      // 标题
      #text(2.5em, weight: "bold")[#title]
      #if subject != none [
        #v(1em)
        #text(1.5em, weight: "medium", fill: luma(64))[#subject]
      ]
      #v(2em)
      // 装饰线
      #line(length: 6em, stroke: 2pt)
      #v(4em)
      // 作者 + 日期
      #set text(size: 1.2em, weight: "medium", fill: luma(100))

      #if author != none [#author]
      #if date != none [#date.display("[year]年[month]月[day]日")]
    ]
    pagebreak()
  }

  // 目录。
  if show-outline {
    show heading: align.with(center)
    show outline.entry: set block(spacing: 1.2em)
    set outline.entry(fill: repeat(text(font: font.main)[·]))

    outline(depth: outline-depth, indent: 2em)
    pagebreak(weak: true)
  }

  // 重置页面计数器。
  counter(page).update(1)

  // 设置页面。
  set page(
    // 页眉
    header: if media == "print" {
      set text(font: font.cjk-sans, fill: luma(90))
      stack(
        spacing: 0.2em,
        if semester == none and subject != none {
          grid(
            columns: (auto, 1fr),
            align(left, title), align(right, subject),
          )
        } else {
          grid(
            columns: (1fr, auto, 1fr),
            align(left, semester), align(center, title), align(right, subject),
          )
        },
        v(0.4em),
        // 底部横线
        line(length: 100%, stroke: 2pt + luma(90)),
      )
      // 重置页脚计数器
      counter(footnote).update(0)
    },

    // 页脚
    // print 模式下的页脚
    numbering: "1",

    // screen 模式下的页脚
    footer: if media == "screen" {
      v(0.5em)
      context {
        set text(font: font.cjk-sans, size: 0.8em, fill: luma(128))
        grid(
          columns: (1fr, auto),
          title, counter(page).display("1"),
        )
      }
    } else { auto },
  )

  // 设置定理环境。
  show: show-theorion

  // 设置待办列表环境。
  show: checklist

  body
}
