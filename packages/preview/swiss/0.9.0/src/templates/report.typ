// Report / thesis / project paper.
//
// Body text runs in columns (hang+1)..12. Heading numbers, figure captions
// and running heads hang out into columns 1..hang — the classic Swiss
// margin column.

#import "../tokens.typ": resolve, u, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": one-of, base, content-rules, hrule-with, type-size-with, md, check-flags, as-list, count-mark
#import "../i18n.typ": str-for, format-date
#import "../longform.typ": longform, page-margin, running-header, running-footer, header-slots, footer-slots, bind, abbreviation-list, glossary-list, symbols-table, index-list, check-entries, review-state, status-mark, watermark-text, todos-outline, ai-tools-table, revision-table, current-version, equations-outline, mini-toc as _mini-toc, appendix as _appendix-fn, check-hang
#import "../band.typ": slots, logo-image
#import "../study.typ": set-theorem-counter

// ---- Title page -----------------------------------------------------------

#let _authors(t, authors) = {
  if authors == none { return none }
  if type(authors) != array { authors = (authors,) }
  authors
    .map(a => if type(a) == dictionary {
      let extra = a.at("affiliation", default: a.at("email", default: none))
      if extra != none { [#a.name \ #text(fill: t.gray, extra)] } else { a.name }
    } else { a })
    .join(parbreak())
}

#let _title-page(t, title, subtitle, authors, institution, date, logo, abstract, extra) = {
  page(margin: t.margin, header: none, footer: none, {
    set text(hyphenate: false)
    // No line numbers of the draft here: the title page is not reviewed
    // line by line.
    set par.line(numbering: none)
    // Top band: logo left, institution right.
    span-row-with(t,
      (3, logo-image(logo, u(t, 3), who: "report")),
      (x: 4, span: 6, body: if institution != none {
        type-size-with(t, "small", weight: "bold", md(institution))
      }),
      (x: 10, span: 3, body: if extra.confidential {
        type-size-with(t, "small", weight: "bold", fill: t.accent, str-for(t, "confidential"))
      }),
    )
    v(u(t, 14))
    hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
    span-row-with(t, (12, {
      type-size-with(t, "display", weight: "bold", par(md(title)))
      if subtitle != none {
        v(u(t, 1))
        type-size-with(t, "large", fill: t.gray, par(md(subtitle)))
      }
    }))
    if abstract != none {
      v(u(t, 4))
      span-row-with(t,
        (3, text(weight: "bold", str-for(t, "abstract"))),
        (8, md(abstract)),
      )
    }
    if extra.keywords.len() > 0 {
      v(u(t, if abstract != none { 1 } else { 4 }))
      span-row-with(t,
        (3, text(weight: "bold", str-for(t, "keywords"))),
        (8, extra.keywords.map(md).join(", ")),
      )
    }
    v(1fr)
    hrule-with(t, strength: "regular", below: u(t, 1))
    let meta = ()
    if authors != none and authors != () {
      meta.push((str-for(t, "authors"), _authors(t, authors)))
    }
    if institution != none { meta.push((str-for(t, "institution"), md(institution))) }
    if date != none { meta.push((str-for(t, "date"), format-date(t, date))) }
    if extra.version != none { meta.push((str-for(t, "version"), md(extra.version))) }
    if extra.status != none { meta.push((str-for(t, "status"), status-mark(t, extra.status))) }
    for (k, v) in extra.meta { meta.push((k, md(v))) }
    span-row-with(t, row-gutter: u(t, 1), ..meta.map(((key, value)) => (3, {
      // set for the whole cell: inside the value it would start a new
      // paragraph, one line lower than a single value
      set par(spacing: line-gap(t, 0.5))
      text(size: t.size.small, fill: t.gray, key)
      linebreak()
      value
    })))
  })
}

// ---- Template -------------------------------------------------------------

/// Report or project paper with a margin column.
///
/// - title, subtitle: content or markup string
/// - short-title: running-head title (default: title)
/// - authors: string | array of strings | array of (name:, affiliation:)
/// - institution: content
/// - date: auto (today) | datetime | content | none
/// - logo: none | path("logo.svg") | image(..). On the title page, and as
///   `logo` in a header or footer slot; tokens.logo sets it for every document
/// - abstract: content shown on the title page
/// - preface: none (default). Content after the title page, under its own
///   heading, each on a new page
/// - management-summary: none (default). Content after the preface, under
///   its own heading, on a new page
/// - keywords: array of strings, on the title page and in the PDF metadata
/// - version: auto (default). On the title page: the version of the last
///   revision-history entry, or e.g. "1.2"; none leaves it out
/// - revision-history: () (default). The versions, oldest first, as
///   (version:, date:, author:, change:), in a table after the title page
/// - meta: extra ((label, value), ..) pairs on the title page (client, project, …)
/// - confidential: print a "Confidential" mark on the title page
/// - title-page: true (default) | false. The title page with logo, title and authors
/// - toc: table of contents (default true)
/// - toc-depth: heading levels in the table of contents (default 2)
/// - figures-list, tables-list: lists of figures / tables (default false; left out
///   while the document has none)
/// - code-list: false (default) | true. List of the code with a caption
///   (`code(caption: ..)`); left out while the document has none
/// - equations-list: false (default) | true. List of the equations with a
///   label; left out while the document has none
/// - numbering: heading numbering pattern, default "1.1"
/// - bibliography: none | path("refs.bib") | bibliography(..)
/// - citation-style: any Typst/CSL style name, default "ieee"
/// - ai-tools: AI tools used, a list of (name:, purpose:, sections:), as a
///   table with its own heading after the bibliography
/// - appendix: content placed after the bibliography with A.1 numbering
/// - hang: number of columns for the hanging margin (default 4)
/// - chapter-pagebreak: start every level-1 heading on a new page
/// - figure-placement: none (in the flow) | auto | top | bottom
/// - figure-numbering: "continuous" (default) | "chapter". Figures, tables
///   and code counted through the document, or by chapter: 2.1, A.1
/// - footnotes: "page" | "margin" (as sidenotes in the margin column)
/// - two-sided: mirrored margins, margin column on the outside
/// - binding-offset: 0pt (default). Extra inner margin for the binding,
///   e.g. 8mm; only with two-sided
/// - status: none (default) | "draft" | "review" | "final". The stage of the
///   document, on the title page; draft and todos follow it
/// - draft: auto (default) | true | false. Line numbers, visible todos and
///   the status in the footer; auto: on while the status is draft or review
/// - todos: auto (default) | "hide" | "error". Outside the draft todos are
///   hidden; "error" stops the build while any is left; auto: "error" for a
///   final document
/// - todos-list: false (default) | true. In draft mode, a list of the todos
///   with their pages, linked, after the other lists
/// - watermark: none (default) | auto | content. A word in the tint grey
///   behind the text, once in the middle of every page, flush left on the
///   grid; auto shows the status ("Draft", "Review") while the document
///   is in draft
/// - abbreviations: (KEY: "Long form", ..) for `abbr("KEY")` + a list
/// - glossary: (:) (default). (Term: [definition], ..) for `term("Term")`, which
///   links to the glossary after the lists
/// - symbols: () (default). The symbols as (symbol:, unit:, meaning:), in a
///   table after the abbreviations
/// - index: false (default) | true. An index of the terms marked with
///   `index("Term")`, with page numbers, at the end
/// - mini-toc: false (default) | true. The sections of a chapter, with pages,
///   below its heading
/// - header: auto (title, chapter) | none | (left:, middle:, right:, first:)
///   slots | content; from the second page unless first: true
/// - footer: auto (draft note, page number) | none | slots | content
/// - tokens, accent: design overrides
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - theorem-counter: "shared" (default) | "separate". Theorems,
///   definitions, lemmas and examples counted together, or each on its own
#let report(
  title: none,
  subtitle: none,
  short-title: auto,
  authors: (),
  institution: none,
  date: auto,
  logo: none,
  abstract: none,
  preface: none,
  management-summary: none,
  keywords: (),
  version: auto,
  revision-history: (),
  meta: (),
  confidential: false,
  title-page: true,
  toc: true,
  toc-depth: 2,
  figures-list: false,
  tables-list: false,
  code-list: false,
  equations-list: false,
  numbering: "1.1",
  bibliography: none,
  citation-style: "ieee",
  ai-tools: (),
  appendix: none,
  hang: 4,
  chapter-pagebreak: false,
  figure-placement: none,
  figure-numbering: "continuous",
  footnotes: "page",
  two-sided: false,
  binding-offset: 0pt,
  status: none,
  draft: auto,
  todos: auto,
  todos-list: false,
  watermark: none,
  abbreviations: (:),
  glossary: (:),
  symbols: (),
  index: false,
  mini-toc: false,
  header: auto,
  footer: auto,
  equation-numbering: "all",
  theorem-counter: "shared",
  tokens: (:),
  accent: auto,
  body,
) = {
  one-of("report", "equation-numbering", equation-numbering, ("all", "labelled", none))
  check-flags("report", (confidential: confidential, title-page: title-page, toc: toc,
    figures-list: figures-list, tables-list: tables-list, chapter-pagebreak: chapter-pagebreak,
    two-sided: two-sided))
  check-hang("report", hang)
  if type(bibliography) == str {
    panic("report: pass the bibliography as path(\"" + bibliography + "\") or bibliography(..), not as a string")
  }
  let keywords = as-list("report", "keywords", keywords)
  let t = resolve(tokens, accent: accent, logo: logo)
  let t = bind("report", t, binding-offset, two-sided)
  let logo = t.logo
  let authors-plain = if type(authors) == array {
    authors.map(a => if type(a) == dictionary { a.name } else { a })
  } else { (authors,) }
  let (status, draft, todos) = review-state("report", status, draft, todos)
  one-of("report", "todos-list", todos-list, (false, true))
  check-entries("report", "abbreviations", abbreviations)
  check-entries("report", "glossary", glossary)
  one-of("report", "index", index, (false, true))
  one-of("report", "mini-toc", mini-toc, (false, true))
  one-of("report", "code-list", code-list, (false, true))
  one-of("report", "equations-list", equations-list, (false, true))
  one-of("report", "footnotes", footnotes, ("page", "margin"))
  one-of("report", "figure-placement", figure-placement, (none, auto, top, bottom))
  one-of("report", "figure-numbering", figure-numbering, ("continuous", "chapter"))
  set document(
    title: if type(title) == str { title } else { none },
    author: authors-plain.filter(a => type(a) == str),
  )
  set document(keywords: keywords.filter(k => type(k) == str)) if keywords.len() > 0
  show: base.with(t)
  set-theorem-counter("report", theorem-counter)

  set page(
    margin: page-margin(t, hang, two-sided),
    numbering: "1",
    header: running-header(t, slots(header, header-slots(t, if short-title == auto { title } else { short-title }),
      who: "report", kind: "header")),
    footer: running-footer(t, slots(footer, footer-slots(t), who: "report", keep: "right")),
  )
  show: content-rules.with(t, equations: equation-numbering)
  show: longform.with(t, (
    hang: hang,
    two-sided: two-sided,
    footnotes: footnotes,
    draft: draft,
    todos: todos,
    status: status,
    watermark: watermark-text(t, "report", watermark, draft, status),
    who: "report",
    figure-placement: figure-placement,
    figure-numbering: figure-numbering,
    numbering: numbering,
    heading-style: "rule",
    citation-style: citation-style,
    abbreviations: abbreviations,
    glossary: glossary,
  ))
  // After longform, whose heading layout does not show `it` again.
  show heading.where(level: 1): it => {
    if chapter-pagebreak { pagebreak(weak: true) }
    it
    if mini-toc and it.numbering != none and it.outlined { _mini-toc(t) }
  }

  // ---- Front matter
  if title-page {
    _title-page(t, title, subtitle, authors, institution, date, logo, abstract,
      (keywords: keywords, version: current-version(version, revision-history), status: status, meta: meta, confidential: confidential))
    counter(page).update(1)
  }
  // Front matter in its own pages, before the contents.
  let history = revision-table(t, revision-history, who: "report")
  if history != none { history; pagebreak(weak: true) }
  for (body, key) in ((preface, "preface"), (management-summary, "management-summary")) {
    if body != none {
      heading(numbering: none, outlined: false, str-for(t, key))
      md(body)
      pagebreak(weak: true)
    }
  }
  if toc {
    outline(title: str-for(t, "contents"), depth: toc-depth)
  }
  // A list of figures or tables only when there is something to list.
  if figures-list {
    context if query(figure.where(kind: image)).len() > 0 {
      outline(title: str-for(t, "figures"), target: figure.where(kind: image))
    }
  }
  if tables-list {
    context if query(figure.where(kind: table)).len() > 0 {
      outline(title: str-for(t, "tables"), target: figure.where(kind: table))
    }
  }
  if code-list {
    context if query(figure.where(kind: raw)).len() > 0 {
      outline(title: str-for(t, "listings"), target: figure.where(kind: raw))
    }
  }
  if equations-list { context equations-outline(t) }
  if todos-list { context todos-outline(t) }
  abbreviation-list(t, abbreviations)
  let symbol-list = symbols-table(t, symbols, who: "report")
  symbol-list
  glossary-list(t, glossary)
  if toc or figures-list or tables-list or code-list or equations-list or (todos-list and draft) or abbreviations.len() > 0 or symbol-list != none or glossary.len() > 0 { pagebreak(weak: true) }

  // ---- Main matter
  count-mark(body, "main")
  body

  // ---- Back matter
  if bibliography != none {
    if type(bibliography) == content { bibliography } else { std.bibliography(bibliography) }
  }
  ai-tools-table(t, ai-tools, who: "report")
  if appendix != none {
    // `appendix` is the argument here; call the module's function.
    (_appendix-fn)(appendix)
  }
  if index {
    pagebreak(weak: true)
    index-list(t)
  }
}

