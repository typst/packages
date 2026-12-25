// Article: a paper for a journal, a conference or a course. No title
// page: a title block opens the first page, with the authors, the
// abstract and the keywords; the text follows in one column (with the
// margin column for numbers and captions) or in two.

#import "../tokens.typ": resolve, u, leading
#import "../grid.typ": span-row-with
#import "../components.typ": one-of, base, content-rules, type-size-with, md, as-list, count-mark, auto-link, hrule-with
#import "../i18n.typ": str-for, format-date
#import "../longform.typ": longform, page-margin, full, running-header, running-footer, header-slots, footer-slots, _to-unit
#import "../band.typ": slots
#import "../study.typ": set-theorem-counter

// One column: the margin column of the report, 3 grid columns wide.
#let _hang = 3

// The authors as (name:, affiliation:, email:) entries.
#let _people(authors) = {
  let list = if type(authors) == array { authors } else if authors == none { () } else { (authors,) }
  list.map(a => {
    if type(a) == dictionary {
      if "name" not in a {
        panic("article: each author needs a name, e.g. (name: \"A. Meier\", affiliation: \"ETH Zurich\"), got " + repr(a))
      }
      for key in a.keys() {
        if key not in ("name", "affiliation", "email") {
          panic("article: an author has no " + repr(key) + "; use name, affiliation and email")
        }
      }
      a
    } else if type(a) in (str, content) { (name: a) }
    else { panic("article: authors must be names or (name:, affiliation:, email:), got " + repr(a)) }
  })
}

// Content that starts on the grid and ends on it: lines of the large and
// display sizes are not whole units high, so the space after them is
// rounded up.
#let _on-grid(t, body) = layout(size => {
  block(above: 0pt, below: 0pt, body)
  v(_to-unit(t, measure(block(width: size.width, body)).height))
})

// The title block over all 12 columns.
#let _title-block(t, title, subtitle, people, date, abstract, keywords) = {
  set text(hyphenate: false)
  hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
  span-row-with(t, (11, _on-grid(t, type-size-with(t, "display", weight: "bold", par(md(title))))))
  if subtitle != none {
    span-row-with(t, (9, _on-grid(t, type-size-with(t, "large", fill: t.gray, par(md(subtitle))))))
  }
  let d = format-date(t, date)
  if people.len() > 0 or d != none {
    v(u(t, 1))
    // Four authors to a row, three grid columns each; the date after them.
    let cells = people.map(p => (3, {
      text(weight: "bold", md(p.name))
      for key in ("affiliation", "email") {
        let v = p.at(key, default: none)
        if v != none { linebreak(); text(fill: t.gray, if key == "email" { auto-link(v) } else { md(v) }) }
      }
    }))
    if d != none { cells.push((3, text(fill: t.gray, d))) }
    span-row-with(t, row-gutter: u(t, 1), ..cells)
  }
  // Abstract and keywords: the label in columns 1–3, the text beside it.
  let rows = (
    if abstract != none { (str-for(t, "abstract"), md(abstract)) },
    if keywords.len() > 0 { (str-for(t, "keywords"), keywords.map(md).join(", ")) },
  ).filter(r => r != none)
  for (i, (label, value)) in rows.enumerate() {
    // the first a line below the people, the next on the following line
    v(if i == 0 { u(t, 1) } else { leading(t, "body") })
    span-row-with(t, (3, text(weight: "bold", label)), (9, {
      set text(hyphenate: auto)
      value
    }))
  }
}

/// Article for a journal, a conference or a course: a title block
/// instead of a title page, the text in one column or two.
///
/// - title, subtitle: content or markup string
/// - short-title: auto (default, the title) | content; the title in the
///   running head
/// - authors: string | array of strings | array of (name:, affiliation:,
///   email:)
/// - date: auto (today) | datetime | content | none
/// - abstract: none (default) | content. Under the authors, beside its label
/// - keywords: () (default). Array of strings, under the abstract and in the
///   PDF metadata
/// - columns: 1 (default) | 2. One column with the margin column for
///   numbers and captions, or two columns of six grid columns
/// - numbering: heading numbering pattern, default "1.1"
/// - bibliography: none | path("refs.bib") | bibliography(..)
/// - citation-style: any Typst/CSL style name, default "ieee"
/// - figure-placement: none (in the flow) | auto | top | bottom
/// - footnotes: "page" (default) | "margin". In one column, "margin" sets
///   them as sidenotes in the margin column
/// - header: auto (title, section) | none | (left:, middle:, right:,
///   first:) slots | content; from the second page unless first: true
/// - footer: auto (page number) | none | slots | content
/// - logo: none | path("logo.svg") | image(..). Shown as `logo` in a header
///   or footer slot
/// - tokens, accent: design overrides
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - theorem-counter: "shared" (default) | "separate". Theorems,
///   definitions, lemmas and examples counted together, or each on its own
#let article(
  title: none,
  subtitle: none,
  short-title: auto,
  authors: (),
  date: auto,
  abstract: none,
  keywords: (),
  columns: 1,
  numbering: "1.1",
  bibliography: none,
  citation-style: "ieee",
  figure-placement: none,
  footnotes: "page",
  header: auto,
  footer: auto,
  logo: none,
  equation-numbering: "all",
  theorem-counter: "shared",
  tokens: (:),
  accent: auto,
  body,
) = {
  one-of("article", "columns", columns, (1, 2))
  one-of("article", "equation-numbering", equation-numbering, ("all", "labelled", none))
  one-of("article", "figure-placement", figure-placement, (none, auto, top, bottom))
  one-of("article", "footnotes", footnotes, ("page", "margin"))
  if footnotes == "margin" and columns == 2 {
    panic("article: footnotes: \"margin\" needs the margin column of one column; with columns: 2 use \"page\"")
  }
  if type(bibliography) == str {
    panic("article: pass the bibliography as path(\"" + bibliography + "\") or bibliography(..), not as a string")
  }
  if type(numbering) not in (str, function) {
    panic("article: numbering must be a numbering pattern, e.g. \"1.1\", got " + repr(numbering))
  }
  let keywords = as-list("article", "keywords", keywords)
  let people = _people(authors)
  let t = resolve(tokens, accent: accent, logo: logo)
  let hang = if columns == 1 { _hang } else { 0 }

  set document(
    title: if type(title) == str { title } else { none },
    author: people.map(p => p.name).filter(n => type(n) == str),
  )
  set document(keywords: keywords.filter(k => type(k) == str)) if keywords.len() > 0
  show: base.with(t)
  set-theorem-counter("article", theorem-counter)
  set page(
    margin: page-margin(t, hang, false),
    columns: columns,
    header: running-header(t, slots(header, header-slots(t, if short-title == auto { title } else { short-title }),
      who: "article", kind: "header")),
    footer: running-footer(t, slots(footer, footer-slots(t), who: "article", keep: "right")),
  )
  set std.columns(gutter: t.gutter)
  show: content-rules.with(t, equations: equation-numbering)
  show: longform.with(t, (
    hang: hang,
    two-sided: false,
    footnotes: footnotes,
    draft: false,
    status: none,
    who: "article",
    figure-placement: figure-placement,
    numbering: numbering,
    heading-style: "rule",
    citation-style: citation-style,
    abbreviations: (:),
  ))

  // The title block: over the margin column in one column, over both
  // columns in two (a float at the top of the first page). Its height is
  // rounded up to whole units, so the text below starts on the grid.
  let head = _on-grid(t, _title-block(t, title, subtitle, people, date, abstract, keywords))
  if columns == 1 {
    full(t, head, below: u(t, 2))
  } else {
    place(top + left, scope: "parent", float: true, clearance: u(t, 4), head)
  }

  count-mark(body, "main")
  body

  if bibliography != none {
    if type(bibliography) == content { bibliography } else { std.bibliography(bibliography) }
  }
}
