// Thesis: Bachelor / Master / Matura thesis and other long academic work.
//
// Built on the long-form engine: margin column with sidenotes and captions,
// chapters opening on a new page, front matter numbered i, ii, …, main
// matter 1, 2, …, optional two-sided layout for printing.

#import "../tokens.typ": resolve, u, leading, line-gap
#import "../grid.typ": span-row-with
#import "../components.typ": one-of, base, content-rules, hrule-with, type-size-with, md, auto-link, check-flags, as-list, count-mark
#import "../i18n.typ": strings, str-for, format-date
#import "../longform.typ": break-start, break-end, break-to, heading-layout, longform, page-margin, running-header, running-footer, header-slots, footer-slots, bind, abbreviation-list, glossary-list, symbols-table, index-list, check-entries, review-state, status-mark, watermark-text, todos-outline, ai-tools-table, revision-table, current-version, equations-outline, mini-toc as _mini-toc, appendix as _appendix-fn, check-hang
#import "../band.typ": slots, logo-image
#import "../study.typ": set-theorem-counter

// ---- Helpers ----------------------------------------------------------------

#let _as-array(x) = if x == none { () } else if type(x) == array { x } else { (x,) }

#let _person(t, p) = {
  if type(p) != dictionary { return md(p) }
  let extra = (
    md(p.at("id", default: none)),
    if "email" in p { auto-link(p.email) },
    if "affiliation" in p { md(p.affiliation) },
  ).filter(x => x != none)
  [#md(p.name)#if extra.len() > 0 { linebreak(); text(fill: t.gray, extra.join(linebreak())) }]
}

// Several people: a paragraph each (the title page sets the spacing).
#let _people(t, list) = _as-array(list).map(p => _person(t, p)).join(parbreak())

#let _name(p) = if type(p) == dictionary { p.name } else { p }

// ---- Title page -------------------------------------------------------------

#let _title-page(t, a) = page(margin: t.margin, header: none, footer: none, numbering: none, {
  set text(hyphenate: false)
  // No line numbers of the draft on the title page.
  set par.line(numbering: none)
  span-row-with(t,
    (3, logo-image(a.logo, u(t, 3), who: "thesis")),
    (x: 4, span: 6, body: {
      set par(leading: leading(t, "small"))
      set text(size: t.size.small)
      if a.institution != none { text(weight: "bold", md(a.institution)) }
      if a.institution != none and a.department != none { linebreak() }
      if a.department != none { md(a.department) }
    }),
    (x: 10, span: 3, body: if a.confidential {
      align(end, text(size: t.size.small, weight: "bold", fill: t.accent, str-for(t, "confidential")))
    }),
  )
  v(1fr)
  hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 2))
  if a.kind != none {
    text(weight: "bold", fill: t.accent, md(a.kind))
    v(u(t, 1.5))
  }
  span-row-with(t, (t.columns - 1, {
    type-size-with(t, "display", weight: "bold", par(md(a.title)))
    if a.subtitle != none {
      v(u(t, 1))
      type-size-with(t, "large", fill: t.gray, par(md(a.subtitle)))
    }
  }))
  v(1.6fr)

  // Meta block: label above value, four columns of three grid columns.
  let authors = _as-array(a.authors)
  let meta = ()
  if authors.len() > 0 {
    meta.push((str-for(t, if authors.len() > 1 { "authors" } else { "author" }), _people(t, authors)))
  }
  if a.programme != none { meta.push((str-for(t, "programme"), md(a.programme))) }
  let sup = _as-array(a.supervisors)
  if sup.len() > 0 {
    meta.push((str-for(t, if sup.len() > 1 { "supervisors" } else { "supervisor" }), _people(t, sup)))
  }
  let ex = _as-array(a.examiners)
  if ex.len() > 0 { meta.push((str-for(t, "examiner"), _people(t, ex))) }
  if a.version != none { meta.push((str-for(t, "version"), md(a.version))) }
  if a.status != none { meta.push((str-for(t, "status"), status-mark(t, a.status))) }
  for (k, v) in a.meta { meta.push((k, md(v))) }
  let when = (if a.place != none { md(a.place) }, format-date(t, a.date)).filter(x => x != none)
  if when.len() > 0 { meta.push((str-for(t, "submitted"), when.join(", "))) }

  hrule-with(t, strength: "regular", below: u(t, 1))
  grid(
    columns: (1fr,) * 4,
    column-gutter: t.gutter,
    row-gutter: u(t, 2),
    ..meta.map(((k, v)) => {
      // set for the whole cell: inside the value it would start a new
      // paragraph, one line lower than a single value
      set par(spacing: line-gap(t, 0.5))
      text(size: t.size.small, fill: t.gray, k)
      linebreak()
      v
    }),
  )
  break-start
})

// ---- Front and back matter -------------------------------------------------

#let _unnumbered(title, outlined: false) = heading(numbering: none, outlined: outlined, title)

#let _abstracts(t, abstract, abstracts, keywords) = {
  if abstract != none {
    _unnumbered(str-for(t, "abstract"))
    md(abstract)
  }
  if keywords.len() > 0 {
    block(above: line-gap(t, 1), {
      text(weight: "bold", str-for(t, "keywords"))
      linebreak()
      keywords.map(md).join(", ")
    })
  }
  for (lang, body) in abstracts {
    let title = strings.at(lang, default: strings.en).abstract
    _unnumbered(title)
    set text(lang: lang)
    md(body)
  }
}

#let _declaration(t, text-body, authors, place) = {
  let authors = _as-array(authors)
  _unnumbered(str-for(t, "declaration"), outlined: true)
  let body = if text-body == auto {
    str-for(t, if authors.len() > 1 { "declaration-n" } else { "declaration-1" })
  } else { text-body }
  md(body)
  v(u(t, 4))
  let line-field(label) = {
    v(u(t, 3))
    line(length: 100%, stroke: t.stroke.regular + t.ink)
    v(u(t, 0.5))
    text(size: t.size.small, fill: t.gray, label)
  }
  for a in (if authors.len() > 0 { authors } else { (none,) }) {
    block(breakable: false, below: u(t, 3), {
      if a != none { text(weight: "bold", md(_name(a))) }
      // two halves of the text column, each on whole page columns
      span-row-with(t,
        (6, line-field(if place != none [#md(place), #str-for(t, "date")] else { str-for(t, "place-date") })),
        (6, line-field(str-for(t, "signature"))),
      )
    })
  }
}

// ---- Template -------------------------------------------------------------

/// Thesis with title page, front matter, chapters, appendix and declaration.
///
/// Title page
/// - title, subtitle: content
/// - short-title: running-head title (default: title)
/// - kind: e.g. "Bachelor Thesis", "Master Thesis", "Matura Thesis"
/// - authors: string | (name:, id:, email:) | array of these
/// - programme, institution, department: content
/// - supervisors, examiners: like authors
/// - place, date: shown as "Submitted: Zurich, 14 March 2026"
/// - logo: none | path(..) | image(..). On the title page, and as `logo` in a
///   header or footer slot; tokens.logo sets it for every document
/// - meta: extra ((label, value), ..) pairs on the title page
/// - version: auto (default). On the title page: the version of the last
///   revision-history entry, or e.g. "1.2"; none leaves it out
/// - revision-history: () (default). The versions, oldest first, as
///   (version:, date:, author:, change:), in a table at the start of the
///   front matter
/// - confidential: print a "Confidential" mark
/// Front / back matter
/// - preface: none (default). Content at the start of the front matter,
///   under its own heading
/// - management-summary: none (default). Content after the preface, under
///   its own heading
/// - abstract: content (in the document language)
/// - abstracts: (de: [..], fr: [..]) further abstracts in other languages
/// - keywords: array of strings, under the abstract and in the PDF metadata
/// - acknowledgements: content
/// - declaration: auto (standard text) | content | none
/// - declaration-position: "back" | "front"
/// - ai-tools: AI tools used, a list of (name:, purpose:, sections:), as a
///   table with its own heading, before the declaration (which says that AI
///   use is declared in the thesis)
/// - toc: table of contents (default true)
/// - toc-depth: heading levels in the table of contents (default 3)
/// - figures-list, tables-list: lists of figures / tables (default false;
///   left out while the document has none)
/// - code-list: false (default) | true. List of the code with a caption
///   (`code(caption: ..)`); left out while the document has none
/// - equations-list: false (default) | true. List of the equations with a
///   label; left out while the document has none
/// - abbreviations: (KEY: "Long form", ..) for `abbr("KEY")` and a list
/// - glossary: (:) (default). (Term: [definition], ..) for `term("Term")`, which
///   links to the glossary after the lists
/// - symbols: () (default). The symbols as (symbol:, unit:, meaning:), in a
///   table after the abbreviations
/// - index: false (default) | true. An index of the terms marked with
///   `index("Term")`, with page numbers, at the end
/// - mini-toc: false (default) | true. The sections of a chapter, with pages,
///   below its opening
/// - bibliography: path("refs.bib") | bibliography(..)
/// - citation-style: any Typst/CSL style name, default "apa"
/// - appendix: content after the bibliography, numbered A, B, …
/// Layout
/// - numbering: heading numbering, default "1.1"
/// - hang: columns of the margin column (default 4)
/// - two-sided: mirrored margins, chapters start on odd pages
/// - binding-offset: 0pt (default). Extra inner margin for the binding,
///   e.g. 8mm; only with two-sided
/// - chapter-style: "opening" (default, large number and title) | "compact"
///   (chapters still start on a new page, with a rule heading like the report)
/// - footnotes: "margin" (default) | "page"
/// - figure-placement: auto (default, floating) | none | top | bottom
/// - figure-numbering: "continuous" (default) | "chapter". Figures, tables
///   and code counted through the document, or by chapter: 2.1, A.1
/// - status: none (default) | "draft" | "review" | "final". The stage of the
///   thesis, on the title page; draft and todos follow it
/// - draft: auto (default) | true | false. Line numbers, visible todos and
///   the status in the footer; auto: on while the status is draft or review
/// - todos: auto (default) | "hide" | "error". Outside the draft todos are
///   hidden; "error" stops the build while any is left; auto: "error" for a
///   final thesis
/// - todos-list: false (default) | true. In draft mode, a list of the todos
///   with their pages, linked, after the other lists
/// - watermark: none (default) | auto | content. A word in the tint grey
///   behind the text, once in the middle of every page, flush left on the
///   grid; auto shows the status ("Draft", "Review") while the document
///   is in draft
/// - header: auto (title, chapter; not on chapter openings) | none |
///   (left:, middle:, right:, first:) slots | content
/// - footer: auto (draft note, page number) | none | slots | content
/// - tokens, accent: design overrides
/// - equation-numbering: "all" (default) | "labelled" | none.
///   Which equations get a number: all, only those with a label, or none
/// - theorem-counter: "shared" (default) | "separate". Theorems,
///   definitions, lemmas and examples counted together, or each on its own
#let thesis(
  title: none,
  subtitle: none,
  short-title: auto,
  kind: none,
  authors: (),
  programme: none,
  institution: none,
  department: none,
  supervisors: (),
  examiners: (),
  place: none,
  date: auto,
  logo: none,
  meta: (),
  version: auto,
  revision-history: (),
  confidential: false,
  preface: none,
  management-summary: none,
  abstract: none,
  abstracts: (:),
  keywords: (),
  acknowledgements: none,
  declaration: auto,
  declaration-position: "back",
  ai-tools: (),
  toc: true,
  toc-depth: 3,
  figures-list: false,
  tables-list: false,
  code-list: false,
  equations-list: false,
  abbreviations: (:),
  glossary: (:),
  symbols: (),
  index: false,
  mini-toc: false,
  bibliography: none,
  citation-style: "apa",
  appendix: none,
  numbering: "1.1",
  hang: 4,
  two-sided: false,
  binding-offset: 0pt,
  chapter-style: "opening",
  footnotes: "margin",
  figure-placement: auto,
  figure-numbering: "continuous",
  status: none,
  draft: auto,
  todos: auto,
  todos-list: false,
  watermark: none,
  header: auto,
  footer: auto,
  equation-numbering: "all",
  theorem-counter: "shared",
  tokens: (:),
  accent: auto,
  body,
) = {
  one-of("thesis", "equation-numbering", equation-numbering, ("all", "labelled", none))
  check-flags("thesis", (confidential: confidential, toc: toc, figures-list: figures-list,
    tables-list: tables-list, two-sided: two-sided))
  check-hang("thesis", hang)
  if type(bibliography) == str {
    panic("thesis: pass the bibliography as path(\"" + bibliography + "\") or bibliography(..), not as a string")
  }
  let keywords = as-list("thesis", "keywords", keywords)
  let t = resolve(tokens, accent: accent, logo: logo)
  let t = bind("thesis", t, binding-offset, two-sided)
  let logo = t.logo
  one-of("thesis", "declaration-position", declaration-position, ("back", "front"))
  let (status, draft, todos) = review-state("thesis", status, draft, todos)
  one-of("thesis", "todos-list", todos-list, (false, true))
  check-entries("thesis", "abbreviations", abbreviations)
  check-entries("thesis", "glossary", glossary)
  one-of("thesis", "index", index, (false, true))
  one-of("thesis", "mini-toc", mini-toc, (false, true))
  one-of("thesis", "code-list", code-list, (false, true))
  one-of("thesis", "equations-list", equations-list, (false, true))
  one-of("thesis", "footnotes", footnotes, ("margin", "page"))
  one-of("thesis", "figure-placement", figure-placement, (auto, none, top, bottom))
  one-of("thesis", "figure-numbering", figure-numbering, ("continuous", "chapter"))
  set document(
    title: if type(title) == str { title } else { none },
    author: _as-array(authors).map(_name).filter(a => type(a) == str),
  )
  set document(keywords: keywords.filter(k => type(k) == str)) if keywords.len() > 0
  one-of("thesis", "chapter-style", chapter-style, ("opening", "compact"))
  show: base.with(t)
  set-theorem-counter("thesis", theorem-counter)
  set page(
    margin: page-margin(t, hang, two-sided),
    header: running-header(t, slots(header,
      header-slots(t, if short-title == auto { title } else { short-title }) + (first: true),
      who: "thesis", kind: "header"), hide-on-chapter: true),
    footer: running-footer(t, slots(footer, footer-slots(t), who: "thesis", keep: "right")),
  )
  show: content-rules.with(t, equations: equation-numbering)
  show: longform.with(t, (
    hang: hang,
    two-sided: two-sided,
    footnotes: footnotes,
    draft: draft,
    todos: todos,
    status: status,
    watermark: watermark-text(t, "thesis", watermark, draft, status),
    who: "thesis",
    figure-placement: figure-placement,
    figure-numbering: figure-numbering,
    numbering: numbering,
    heading-style: if chapter-style == "opening" { "opening" } else { "rule" },
    citation-style: citation-style,
    abbreviations: abbreviations,
    glossary: glossary,
    chapter-pages: true,
  ))
  // Compact chapters keep the new page, without the large opening.
  show heading.where(level: 1): it => {
    if chapter-style == "compact" { break-to(if two-sided { "odd" }) }
    it
    if mini-toc and it.numbering != none and it.outlined { _mini-toc(t) }
  }

  let odd = if two-sided { "odd" }

  // ---- Title page
  _title-page(t, (
    title: title, subtitle: subtitle, kind: kind, authors: authors,
    programme: programme, institution: institution, department: department,
    supervisors: supervisors, examiners: examiners, place: place, date: date,
    logo: logo, meta: meta, confidential: confidential,
    version: current-version(version, revision-history),
    status: status,
  ))

  // ---- Front matter: i, ii, …
  {
    set page(numbering: "i")
    pagebreak(weak: true, to: odd)
    break-end
    counter(page).update(1)
    revision-table(t, revision-history, who: "thesis")
    for (body, key) in ((preface, "preface"), (management-summary, "management-summary")) {
      if body != none {
        _unnumbered(str-for(t, key))
        md(body)
      }
    }
    _abstracts(t, abstract, abstracts, keywords)
    if acknowledgements != none {
      _unnumbered(str-for(t, "acknowledgements"))
      md(acknowledgements)
    }
    if declaration != none and declaration-position == "front" {
      ai-tools-table(t, ai-tools, who: "thesis")
      _declaration(t, declaration, authors, place)
    }
    if toc { outline(title: str-for(t, "contents"), depth: toc-depth) }
    // Short lists share one page: the first opens it, the others run on.
    // A list of figures or tables only when there is something to list.
    context {
      let lists = ()
      if figures-list and query(figure.where(kind: image)).len() > 0 {
        lists.push(outline(title: str-for(t, "figures"), target: figure.where(kind: image)))
      }
      if tables-list and query(figure.where(kind: table)).len() > 0 {
        lists.push(outline(title: str-for(t, "tables"), target: figure.where(kind: table)))
      }
      if code-list and query(figure.where(kind: raw)).len() > 0 {
        lists.push(outline(title: str-for(t, "listings"), target: figure.where(kind: raw)))
      }
      let equations = if equations-list { equations-outline(t) }
      if equations != none { lists.push(equations) }
      let todo-list = if todos-list { todos-outline(t) }
      if todo-list != none { lists.push(todo-list) }
      if abbreviations.len() > 0 { lists.push(abbreviation-list(t, abbreviations)) }
      let symbol-list = symbols-table(t, symbols, who: "thesis")
      if symbol-list != none { lists.push(symbol-list) }
      if glossary.len() > 0 { lists.push(glossary-list(t, glossary)) }
      for (i, list) in lists.enumerate() {
        if i == 0 { list } else {
          show heading.where(level: 1): it => heading-layout(t, it, style: "rule", inline: two-sided or hang == 0)
          list
        }
      }
    }
    break-start
  }

  // ---- Main matter: 1, 2, …
  {
    set page(numbering: "1")
    pagebreak(weak: true, to: odd)
    break-end
    counter(page).update(1)
    count-mark(body, "main")
    body

    // ---- Back matter
    if bibliography != none {
      if type(bibliography) == content { bibliography } else { std.bibliography(bibliography) }
    }
    if declaration == none { ai-tools-table(t, ai-tools, who: "thesis") }
    // No divider page: appendix chapters A, B, … open directly.
    if appendix != none { (_appendix-fn)(appendix, title: none, pagebreak: false) }
    if index { index-list(t) }
    if declaration != none and declaration-position == "back" {
      ai-tools-table(t, ai-tools, who: "thesis")
      _declaration(t, declaration, authors, place)
    }
  }
}
