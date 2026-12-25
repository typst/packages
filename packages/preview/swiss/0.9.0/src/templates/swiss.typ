// Free document: the Swiss base without a fixed structure.
//
// Page, grid, type, colours, headings, tables, code and footnotes are set
// up; everything else is built from the building blocks (span-row,
// label-row, callout, stat, …) in the document itself.

#import "../tokens.typ": resolve, u, line-gap
#import "../grid.typ": span-row-with, grid-overlay, check-columns
#import "../components.typ": one-of, old-name, names, author-meta, base, content-rules, hrule-with, type-size-with, md, check-flags
#import "../band.typ": slots, page-band, number
#import "../i18n.typ": format-date
#import "../study.typ": set-theorem-counter

#let _heading(t, it, style) = {
  let num = if it.numbering != none {
    text(fill: t.accent, counter(heading).display(it.numbering)) + h(0.6em)
  }
  set text(hyphenate: false)
  if it.level == 1 {
    block(above: u(t, 3), below: u(t, 1), sticky: true, {
      if style != "plain" {
        hrule-with(t, strength: "regular", color: if style == "accent" { t.accent } else { t.ink }, below: u(t, 1))
      }
      type-size-with(t, "large", weight: "bold", [#num#it.body])
    })
  } else if it.level == 2 {
    block(above: u(t, 2), below: u(t, 0.5), sticky: true, text(weight: "bold", [#num#it.body]))
  } else {
    block(above: u(t, 1.5), below: u(t, 0.5), sticky: true, text(weight: "bold", fill: t.gray, [#num#it.body]))
  }
}

/// Free document: Swiss page, type and headings, no fixed structure.
///
/// - title, subtitle: content or markup string; with a title a head
///   (accent rule, title, subtitle, authors and date) opens the document
/// - authors: string | content | array of strings (joined with commas)
/// - date: none (default) | auto (today) | datetime | content
/// - head: auto (default, shown when there is a title) | true | false
/// - paper: auto (default, A4 from the tokens) | "a5" | "a3" | "us-letter"; any Typst paper name works
/// - landscape: turn the page to landscape
/// - columns: text columns on the grid (2, 3, 4 or 6 line up with it)
/// - numbering: heading numbering, default none (e.g. "1.1")
/// - heading-style: "rule" (default) | "accent" | "plain"; rule above level-1 headings
/// - header: none (default) | auto (title and subtitle) | (left:, middle:,
///   right:, first:) slots | content; from page 2 unless first: true
/// - footer: auto (default, title, authors and page number) | none | slots |
///   content (replaces title and authors)
/// - page-numbers: "1 / 1" (default) | "1" | none
/// - logo: none | path("logo.svg") | image(..). Shown as `logo` in a header
///   or footer slot
/// - show-grid: draw the column and baseline grid (for building layouts)
/// - tokens, accent: design overrides
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - theorem-counter: "shared" (default) | "separate". Theorems,
///   definitions, lemmas and examples counted together, or each on its own
/// - author, flipped: (old name) stops the build with the new name
#let swiss(
  title: none,
  subtitle: none,
  authors: none,
  date: none,
  head: auto,
  paper: auto,
  landscape: false,
  columns: 1,
  numbering: none,
  heading-style: "rule",
  header: none,
  footer: auto,
  page-numbers: "1 / 1",
  logo: none,
  show-grid: false,
  equation-numbering: "all",
  theorem-counter: "shared",
  tokens: (:),
  accent: auto,
  author: auto,
  flipped: auto,
  body,
) = {
  one-of("swiss", "equation-numbering", equation-numbering, ("all", "labelled", none))
  old-name("swiss", "author", author, "`authors` (a name or a list)")
  old-name("swiss", "flipped", flipped, "`landscape`")
  one-of("swiss", "heading-style", heading-style, ("rule", "accent", "plain"))
  one-of("swiss", "page-numbers", page-numbers, ("1 / 1", "1", none))
  check-columns("swiss", columns)
  check-flags("swiss", (landscape: landscape, show-grid: show-grid))

  let t = resolve(tokens, accent: accent, logo: logo)
  if paper != auto { t.insert("paper", paper) }
  set document(
    title: if type(title) == str { title } else { none },
    author: author-meta(authors),
  )
  show: base.with(t)
  set-theorem-counter("swiss", theorem-counter)
  show: content-rules.with(t, equations: equation-numbering)

  let show-head = if head == auto { title != none } else { head }
  set page(
    flipped: landscape,
    header: page-band(t, kind: "header", spans: (left: 6, right: 2),
      slots(header,
        (left: text(weight: "bold", fill: t.ink, md(title)), middle: md(subtitle)),
        who: "swiss", kind: "header")),
    footer: page-band(t, hide-single: true, spans: (left: 6, right: 2),
      slots(footer, (left: md(title), middle: names(authors), right: number(t, style: page-numbers)),
        who: "swiss", keep: "right")),
    background: if show-grid { grid-overlay(t: t) },
  )
  // Blocks (grid rows, callouts, figures) sit one empty line apart, like paragraphs.
  set block(spacing: line-gap(t, 1))
  set heading(numbering: numbering)
  show heading: it => _heading(t, it, heading-style)

  if show-head {
    block(below: u(t, 4), {
      set text(hyphenate: false)
      hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
      span-row-with(t, (t.columns - 1, type-size-with(t, "display", weight: "bold", par(md(title)))))
      if subtitle != none {
        v(u(t, 1))
        span-row-with(t, (t.columns - 3, type-size-with(t, "large", fill: t.gray, par(md(subtitle)))))
      }
      let d = format-date(t, date)
      if authors != none or d != none {
        v(u(t, 2))
        span-row-with(t,
          (6, names(authors)),
          (6, if d != none { text(fill: t.gray, d) }),
        )
      }
    })
  }

  if columns > 1 {
    std.columns(columns, gutter: t.gutter, body)
  } else {
    body
  }
}
