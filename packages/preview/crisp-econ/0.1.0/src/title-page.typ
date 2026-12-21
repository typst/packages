#let fn-symbols = ("*", "†", "‡", "§", "¶", "‖", "**", "††", "‡‡")

#let get-fn-symbol(index) = fn-symbols.at(calc.rem(index, fn-symbols.len()))

#let is-non-empty(val) = val != none and val != "" and val != []

#let normalize-list(val) = {
  if val == none {
    ()
  } else if type(val) == array {
    val.filter(item => is-non-empty(item))
  } else if is-non-empty(val) {
    (val,)
  } else {
    ()
  }
}

#let format-affiliation(aff) = {
  if type(aff) == dictionary {
    let dept = aff.at("department", default: none)
    let org = aff.at("name", default: none)
    if is-non-empty(dept) and is-non-empty(org) {
      [#dept, #org]
    } else if is-non-empty(dept) {
      [#dept]
    } else if is-non-empty(org) {
      [#org]
    } else {
      none
    }
  } else if is-non-empty(aff) {
    [#aff]
  } else {
    none
  }
}

#let build-author-block(author, sym-mark) = {
  let name = author.at("name", default: "")
  let raw-affs = author.at("affiliations", default: author.at("affiliation", default: ()))
  let aff-list = if type(raw-affs) == array {
    raw-affs
  } else if raw-affs == none {
    ()
  } else {
    (raw-affs,)
  }
  let lines = ()
  let name-line = if sym-mark != none {
    [#name#text(size: 7.970pt, baseline: -4.34pt)[#sym-mark]]
  } else {
    [#name]
  }
  lines.push(name-line)
  for aff in aff-list {
    let formatted = format-affiliation(aff)
    if formatted != none {
      lines.push(formatted)
    }
  }
  align(center, lines.join(linebreak()))
}

#let chunk-authors(items) = {
  let count = items.len()
  if count == 0 {
    ()
  } else if count <= 3 {
    (items,)
  } else if count == 4 {
    (items.slice(0, 2), items.slice(2, 4))
  } else {
    let rows = ()
    let idx = 0
    while idx < count {
      let stop = calc.min(idx + 3, count)
      rows.push(items.slice(idx, stop))
      idx = stop
    }
    rows
  }
}

#let render-horizontal-authors(blocks) = {
  let rows = chunk-authors(blocks)
  layout(avail => {
    for (row-idx, row) in rows.enumerate() {
      if row-idx > 0 {
        v(13.948pt)
      }
      let n = row.len()
      let natural-sum = 0pt
      for item in row {
        natural-sum += measure(item).width
      }
      let wide-gutter = 40pt
      let tight-gutter = 18pt
      if n == 1 {
        align(center, row.first())
      } else if natural-sum + (n - 1) * wide-gutter <= avail.width {
        align(
          center,
          grid(
            columns: (auto,) * n,
            column-gutter: wide-gutter,
            align: top + center,
            ..row,
          ),
        )
      } else if natural-sum + (n - 1) * tight-gutter <= avail.width {
        align(
          center,
          grid(
            columns: (auto,) * n,
            column-gutter: tight-gutter,
            align: top + center,
            ..row,
          ),
        )
      } else {
        grid(
          columns: (1fr,) * n,
          column-gutter: tight-gutter,
          align: top + center,
          ..row,
        )
      }
    }
  })
}

#let render-vertical-authors(blocks) = {
  for (idx, item) in blocks.enumerate() {
    if idx > 0 {
      v(13.948pt)
    }
    align(center, item)
  }
}

#let render-title-page(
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
) = {
  let kw-items = normalize-list(keywords)
  let jel-items = normalize-list(jel-codes)
  let has-content = (
    is-non-empty(title)
      or (not blinded and authors.len() > 0)
      or is-non-empty(abstract)
      or kw-items.len() > 0
      or jel-items.len() > 0
  )
  if not has-content {
    return none
  }

  let footnotes = ()
  let title-sym = none
  let author-blocks = ()

  if not blinded {
    if is-non-empty(title-footnote) {
      title-sym = get-fn-symbol(footnotes.len())
      footnotes.push((sym: title-sym, body: title-footnote))
    }
    for author in authors {
      let note = author.at("note", default: author.at("acknowledgements", default: none))
      let sym-mark = none
      if is-non-empty(note) {
        sym-mark = get-fn-symbol(footnotes.len())
        footnotes.push((sym: sym-mark, body: note))
      }
      author-blocks.push(build-author-block(author, sym-mark))
    }
  }

  let resolved-date = if date == auto {
    datetime.today().display("[month repr:long] [day padding:none], [year]")
  } else {
    date
  }

  // Title page uses LaTeX single spacing (\spacingset{1}) regardless of body line-spacing.
  {
    set par(first-line-indent: 0pt, justify: false)

    // Paper title (17.215pt Regular, centered)
    if is-non-empty(title) {
      let top-offset = if blinded { 0.48pt } else { 42.782pt }
      block(
        width: 100%,
        above: 0pt,
        below: 0pt,
        inset: (top: top-offset),
        {
          set text(size: 17.215pt, weight: "regular")
          set par(leading: 10.005pt, spacing: 10.005pt, first-line-indent: 0pt, justify: false)
          let title-mark = if title-sym != none {
            text(size: 11.955pt, baseline: -3.14pt)[#title-sym]
          } else {
            []
          }
          align(center)[#title#title-mark]
        },
      )
    }

    // Authors, Article URL, and Date (suppressed in blinded mode)
    if not blinded {
      if author-blocks.len() > 0 {
        block(
          width: 100%,
          above: 28.753pt,
          below: 0pt,
          {
            set text(size: 11.955pt, weight: "regular")
            set par(leading: 5.675pt, spacing: 5.675pt, first-line-indent: 0pt, justify: false)
            if author-format == "vertical" {
              render-vertical-authors(author-blocks)
            } else {
              render-horizontal-authors(author-blocks)
            }
          },
        )
      }

      if is-non-empty(article-url) {
        block(
          width: 100%,
          above: 16.466pt,
          below: 0pt,
          {
            set text(size: 11.955pt, weight: "regular")
            set par(leading: 5.675pt, spacing: 5.675pt, first-line-indent: 0pt, justify: false)
            align(center, link(article-url)[#article-url-label])
          },
        )
      }

      if is-non-empty(resolved-date) {
        let date-gap = if is-non-empty(article-url) { 17.231pt } else { 16.466pt }
        block(
          width: 100%,
          above: date-gap,
          below: 0pt,
          {
            set text(size: 11.955pt, weight: "regular")
            set par(leading: 5.675pt, spacing: 5.675pt, first-line-indent: 0pt, justify: false)
            let date-content = if is-non-empty(date-prefix) {
              [#date-prefix#resolved-date]
            } else {
              [#resolved-date]
            }
            align(center, date-content)
          },
        )
      }
    }

    // Abstract (9.963pt Bold centered heading + 9.963pt justified body inset 27.273pt L/R
    // with 14.944pt extra first-line indent matching LaTeX quotation environment)
    if is-non-empty(abstract) {
      let abs-above = if blinded { 69.03pt } else { 69.355pt }
      block(
        width: 100%,
        above: abs-above,
        below: 0pt,
        {
          set text(size: 9.963pt, weight: "bold")
          set par(first-line-indent: 0pt, justify: false)
          align(center)[Abstract]
        },
      )
      block(
        width: 100%,
        above: 12.035pt,
        below: 0pt,
        inset: (x: 27.273pt),
        {
          set text(size: 9.963pt, weight: "regular")
          set par(
            justify: true,
            leading: 5.061pt,
            spacing: 5.061pt,
            first-line-indent: (amount: 14.944pt, all: true),
          )
          abstract
          parbreak()
        },
      )
    }

    // Keywords (flush-left 10.909pt, italic label)
    if kw-items.len() > 0 {
      block(
        width: 100%,
        above: 26.922pt,
        below: 0pt,
        {
          set text(size: 10.909pt, weight: "regular")
          set par(justify: true, leading: 6.0pt, spacing: 6.0pt, first-line-indent: 0pt)
          [#emph[Keywords:] #kw-items.join([, ])]
        },
      )
    }

    // Optional JEL Codes (hidden when empty)
    if jel-items.len() > 0 {
      let jel-above = if kw-items.len() > 0 { 6.0pt } else { 26.922pt }
      block(
        width: 100%,
        above: jel-above,
        below: 0pt,
        {
          set text(size: 10.909pt, weight: "regular")
          set par(justify: true, leading: 6.0pt, spacing: 6.0pt, first-line-indent: 0pt)
          [#emph[JEL Codes:] #jel-items.join([, ])]
        },
      )
    }

    // Bottom-aligned title & author footnotes resting on the 1in bottom margin
    if not blinded and footnotes.len() > 0 {
      v(1fr)
      block(
        width: 100%,
        above: 0pt,
        below: 0pt,
        {
          set text(size: 8.966pt, weight: "regular")
          set par(
            justify: true,
            leading: 4.754pt,
            spacing: 5.010pt,
            first-line-indent: 0pt,
            hanging-indent: 0pt,
          )
          block(above: 0pt, below: 4.256pt, line(length: 40%, stroke: 0.398pt + black))
          for item in footnotes {
            let mark-raise = if item.sym == "*" { -2.255pt } else { -3.5pt }
            let mark = box(
              width: 16.139pt,
              align(right, text(size: 5.978pt, baseline: mark-raise)[#item.sym]),
            )
            par(first-line-indent: 0pt, hanging-indent: 0pt)[#mark#item.body]
          }
        },
      )
    }
  }

  pagebreak()
}
