// Summary: compact exam notes.
//
// Two (or more) columns that follow the 12-column grid, small type,
// no title page — just a one-line header strip.

#import "../tokens.typ": resolve, merge, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with, check-columns
#import "../components.typ": one-of, old-name, names, author-meta, base, content-rules, hrule-with, md, check-flags
#import "../band.typ": slots, page-band, number
#import "../i18n.typ": format-date, str-for
#import "../study.typ": set-theorem-counter

// Denser defaults; anything passed in `tokens` still wins.
#let compact = (
  margin: (left: 16mm, right: 10mm, top: 12mm, bottom: 16mm),
  size: (small: 6.5pt, body: 7.5pt, large: 9pt, display: 16pt),
  pitch: (small: 0.75, body: 0.8125, large: 1, display: 1.75),
)

#let _heading(t, it) = {
  let num = if it.numbering != none { counter(heading).display(it.numbering) + h(0.6em) }
  set text(hyphenate: false)
  if it.level == 1 {
    block(above: u(t, 2), below: u(t, 1), sticky: true, {
      hrule-with(t, strength: "regular", below: u(t, 0.75))
      text(size: t.size.large, weight: "bold", fill: t.accent, [#num#it.body])
    })
  } else if it.level == 2 {
    block(above: u(t, 1.25), below: u(t, 0.5), sticky: true, text(weight: "bold", [#num#it.body]))
  } else {
    block(above: u(t, 1), below: u(t, 0.5), sticky: true, text(weight: "bold", fill: t.gray, [#num#it.body]))
  }
}

/// Two-column exam summary.
///
/// - title: content
/// - subtitle: e.g. course / module name
/// - authors: string | content | array of strings (joined with commas)
/// - date: auto (today) | datetime | content | none
/// - columns: number of text columns (2 = two columns of 6 grid columns)
/// - landscape: turn the page to landscape
/// - numbering: heading numbering, default none (e.g. "1.1")
/// - column-rule: hair rule between the text columns
/// - column-break: every level-1 heading starts a new column
/// - toc: compact table of contents at the start
/// - header: none (default) | (left:, middle:, right:, first:) slots |
///   content; from the second page unless first: true
/// - footer: auto (title, subtitle, page number) | none | slots | content
/// - logo: none | path("logo.svg") | image(..). Shown as `logo` in a header
///   or footer slot
/// - tokens, accent: design overrides (merged over the compact defaults)
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - theorem-counter: "shared" (default) | "separate". Theorems,
///   definitions, lemmas and examples counted together, or each on its own
/// - author, flipped: (old name) stops the build with the new name
#let summary(
  title: none,
  subtitle: none,
  authors: none,
  date: auto,
  columns: 2,
  landscape: false,
  numbering: none,
  column-rule: false,
  column-break: false,
  toc: false,
  header: none,
  footer: auto,
  logo: none,
  equation-numbering: "all",
  theorem-counter: "shared",
  tokens: (:),
  accent: auto,
  author: auto,
  flipped: auto,
  body,
) = {
  one-of("summary", "equation-numbering", equation-numbering, ("all", "labelled", none))
  old-name("summary", "author", author, "`authors` (a name or a list)")
  old-name("summary", "flipped", flipped, "`landscape`")
  check-columns("summary", columns)
  check-flags("summary", (landscape: landscape, column-rule: column-rule, column-break: column-break, toc: toc))
  let t = resolve(merge(compact, tokens), accent: accent, logo: logo)
  set document(
    title: if type(title) == str { title } else { none },
    author: author-meta(authors),
  )
  show: base.with(t)
  set-theorem-counter("summary", theorem-counter)
  show: content-rules.with(t, equations: equation-numbering)

  // Header strip across all columns.
  let head = {
    set text(hyphenate: false)
    hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1))
    span-row-with(t,
      (6, text(size: t.size.display, weight: "bold", md(title))),
      (3, if subtitle != none { text(weight: "bold", md(subtitle)) }),
      (3, {
        names(authors)
        let d = format-date(t, date)
        if authors != none and d != none { linebreak() }
        if d != none { text(fill: t.gray, d) }
      }),
    )
  }

  // Hair rules in the middle of each column gutter, below the header strip.
  // The background centres its content: anchor the layout top left.
  let rules = place(top + left, layout(size => context {
    let m = t.margin
    let w = size.width - m.left - m.right
    let col = (w - (columns - 1) * t.gutter) / columns
    let y0 = m.top + if here().page() == 1 {
      measure(block(width: w, head)).height + u(t, 2)  // below the title strip
    } else { 0pt }
    for i in range(1, columns) {
      place(top + left, dx: m.left + i * (col + t.gutter) - t.gutter / 2, dy: y0,
        line(angle: 90deg, length: size.height - y0 - m.bottom, stroke: t.stroke.hair + t.rule))
    }
  }))

  set page(
    flipped: landscape,
    columns: columns,
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (:), who: "summary", kind: "header")),
    footer: page-band(t, hide-single: true, spans: (left: 6, right: 2),
      slots(footer, (left: md(title), middle: md(subtitle), right: number(t)), who: "summary", keep: "right")),
    background: if column-rule and columns > 1 { rules },
  )
  set std.columns(gutter: t.gutter)
  set heading(numbering: numbering)
  show heading: it => _heading(t, it)
  show heading.where(level: 1): it => {
    if column-break { colbreak(weak: true) }
    it
  }
  set par(spacing: line-gap(t, 0.5))
  set list(spacing: leading(t, "body"))

  place(top + left, scope: "parent", float: true, clearance: u(t, 2), head)

  if toc {
    show outline.entry: it => link(it.element.location(), pad(left: (it.level - 1) * 1em,
      grid(columns: (1fr, auto), column-gutter: 0.5em,
        [#if it.prefix() != none [#it.prefix()#h(0.5em)]#it.body()],
        text(fill: t.gray, it.page()),
      )))
    outline(title: str-for(t, "contents"), depth: 2)
  }

  body
}
