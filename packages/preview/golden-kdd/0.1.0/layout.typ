// KDD ’27 — sigconf layout.
#let bib-style = "association-for-computing-machinery"
#let publication = [Proceedings of the 33rd ACM SIGKDD Conference on Knowledge Discovery and Data Mining (KDD ’27)]
#let conference = [KDD ’27, August 1–5, 2027, San Jose, CA, USA]

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Linux Libertine O", "Libertinus Serif"),
  display: ("Linux Biolinum O", "Libertinus Sans", "Libertinus Serif"),
  mono: ("Inconsolatazi4", "Inconsolata", "DejaVu Sans Mono"),
  equation: ("Libertinus Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let tex-fonts = not builtin and sys.inputs.at("acm-fonts", default: "") == "tex"
#let families(role) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if tex-fonts {
    if role in ("equation", "mono") { return names.last() }
    return names.first()
  }
  names
}
#let serif = families("serif")
#let display = families("display")

// acmart places a continuous ruler in each outer margin, including beside
// illustrations, the full-width title, and blank space.
#let rulers = context {
  let page-no = counter(page).get().first()
  let count = 58
  let y = 92.1pt + if page-no > 1 { 0.9pt } else { 0pt }
  set text(fill: rgb("#ff0000"), size: 5.98pt, top-edge: "baseline", bottom-edge: "baseline")
  for (side, x) in (27.8pt, 578.1pt).enumerate() {
    let start = (2 * (page-no - 1) + side) * count + 1
    for i in range(count) {
      place(top + left, dx: x, dy: y + i * 10.959pt, str(start + i))
    }
  }
}

// On a short final page reserve space below both columns. Pin the float
// to the first heading of the last page, before balancing moves later text.
#let balance-short-page(it, top-margin, bottom-margin) = context {
  let end = query(<acm-end>)
  if end.len() == 0 { return }
  let pos = end.last().location().position()
  if pos.page <= 1 { return }
  let heads = query(heading)
  let self = heads.position(h => h.location() == it.location())
  if self == none { return }
  let saved = query(<acm-break>)
  let choice = if saved.len() > 0 {
    let old = saved.first().value
    // Back out if an indivisible float or bibliography would add a page.
    if pos.page > old.page { old.reserve = 0pt }
    old
  } else if pos.x < 306pt {
    let height = pos.y - top-margin
    let goal = height / 2 + 8pt
    let idx = heads.position(h => h.location().page() == pos.page)
    // Require room for a few lines on either side of the split.
    if idx != none and height > 120pt and heads.at(idx).location().position().y < top-margin + goal - 60pt {
      (page: pos.page, id: idx, reserve: 792pt - bottom-margin - top-margin - goal)
    }
  }
  if choice != none and choice.id == self {
    [#metadata(choice) <acm-break>]
    if choice.reserve > 0pt {
      place(bottom, float: true, scope: "parent", clearance: 0pt, block(height: choice.reserve))
    }
  }
}

// Use once before the first appendix. Keep figure, table and equation counters.
#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  // In acmart a third-level title shares a line with its first paragraph.
  show heading.where(level: 3): it => {
    block(height: 0pt, sticky: true, above: 8.4pt, below: 0pt)[]
    text(font: display, size: 8.97pt, weight: "regular", style: "italic", {
      if it.numbering != none { context counter(heading).display(it.numbering) + h(1em) }
      it.body
      if it.body.func() != text or not it.body.text.ends-with(regex("[.?!]$")) { [.] }
    })
    h(3.49pt)
  }
  if body.func() != [].func() { return body }
  let run-in = false
  for node in body.children {
    if run-in and node.func() in (parbreak, [ ].func()) { continue }
    run-in = node.func() == heading and (node.at("level", default: auto) == 3
      or node.at("depth", default: 1) == 3)
    node
  }
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (), review: true,
  paper-id: none, running-title: none,
  concepts: none, doi: none,
  rights: none, print-reference: true, balance: true, body,
) = {
  let names = authors.map(a => a.name)
  let byline = if review { [Anonymous Author(s)] } else { names.join(", ", last: " and ") }
  // acmart keeps the ID out of the ACM reference block.
  let submission = if review and paper-id != none and paper-id != "" {
    [Submission Id: #paper-id]
  }
  let short-title = if running-title == none { title } else { running-title }
  let plain-title = if type(title) == str { title } else if title.func() == text { title.text } else { "" }
  let title-end = if plain-title.ends-with(regex("[.?!]$")) {
    []
  } else {
    [.]
  }
  set document(title: title, author: if review { () } else { names }, keywords: keywords)
  set text(font: serif, size: 8.97pt, top-edge: 0.7em, bottom-edge: -0.2em, lang: "en")
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set par(
    justify: true, leading: 2.89pt, spacing: 2.89pt,
    first-line-indent: 9.96pt,
  )
  set columns(gutter: 23.91pt)

  let short-authors = if submission != none { [Anon. #submission] }
    else if review { [Anon.] }
    else if names.len() > 2 { [#names.first() et al.] }
    else { byline }
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: 53.8pt, top: 87.3pt, bottom: 82.7pt),
    background: if review { rulers },
    header-ascent: 18.6pt,
    header: context {
      set text(font: display, size: 6.97pt)
      let n = counter(page).get().first()
      if n > 1 {
        if calc.even(n) {
          [#conference #h(1fr) #short-authors]
        } else {
          [#short-title #h(1fr) #conference]
        }
      }
    },
    footer-descent: 5.12pt,
    footer: context {
      set text(size: 6.97pt)
      if review { align(center, counter(page).display()) }
    },
  )

  set heading(numbering: "1.1")
  show heading: set text(size: 10.91pt, weight: "bold")
  show heading: it => context {
    if balance { balance-short-page(it, 87.3pt, 82.7pt) }
    // A subsection immediately following a section uses the compact skip.
    let point = it.location().position()
    let previous = query(selector(heading).before(it.location(), inclusive: false))
    let compact = if it.level > 1 and previous.len() > 0 {
      let p = previous.last().location().position()
      p.page == point.page and p.x == point.x and point.y - p.y < 25pt
    } else { false }
    let space = if compact { 5.9pt } else { 12.4pt }
    block(sticky: true, above: space, below: 5.2pt, {
      set par(first-line-indent: 0pt, justify: false)
      let num = if it.numbering != none {
        counter(heading).display(it.numbering) + h(1em)
      }
      if it.level < 3 {
        num
        it.body
      } else {
        text(font: display, size: 8.97pt, weight: "regular", style: "italic")[#num#it.body.]
      }
    })
  }
  show math.equation.where(block: true): set block(above: 7pt, below: 7pt)
  // Keep the space around a figure outside its internal grids and plots.
  show figure: set block(above: 0pt, below: 0pt)
  show figure: it => {
    if it.placement == none { v(13.9pt, weak: true) }
    it
    if it.placement == none {
      v(if it.kind == table { 21.2pt } else { 13.9pt }, weak: true)
    }
  }
  show figure.where(kind: table): set figure(gap: 13.5pt)
  show table: set text(top-edge: .555em, bottom-edge: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 8.97pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: true)
  show figure.caption: it => layout(region => {
    if measure(it, width: region.width).height > 12pt { align(left, it) } else { it }
  })
  show bibliography: set text(size: 6.97pt)
  show bibliography: set par(first-line-indent: 0pt, leading: 1.70pt, spacing: 1.70pt)
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }

  // acmart leaves a smaller gap after a two-line anonymous byline.
  let title-gap = if submission == none { 10.4pt } else { 7.78pt }
  place(top + center, float: true, scope: "parent", clearance: title-gap, {
    set align(center)
    set par(justify: false, first-line-indent: 0pt, leading: 8.19pt, spacing: 0pt)
    text(font: display, size: 17.215pt, top-edge: 8.3pt, weight: "bold", title)
    v(12.2pt)
    set text(size: 11.96pt)
    set par(leading: 3.19pt)
    if review {
      byline
      if submission != none { linebreak(); submission }
    } else if authors.len() > 0 {
      // Center a short last row, including the common four-author case.
      let width = if authors.len() == 4 { 2 } else { calc.min(3, authors.len()) }
      for (i, row) in authors.chunks(width).enumerate() {
        block(width: 100% * row.len() / width, above: if i == 0 { 0pt } else { 8pt }, below: 0pt, grid(
          columns: (1fr,) * row.len(), column-gutter: 8pt,
          ..row.map(a => {
            set par(leading: 3pt)
            a.name
            set text(size: 9.96pt)
            for item in (a.affiliation, a.at("location", default: ""), a.at("email", default: "")) {
              if item != "" { linebreak(); item }
            }
          }),
        ))
      }
    }
  })

  // Reserve bottom-of-column space for publication details without
  // assigning a license or a DOI to an unpublished draft.
  place(bottom + left, float: true, clearance: 7pt, block(width: 100%, {
    set text(size: 6.97pt)
    set par(leading: 1.7pt, spacing: 2pt, first-line-indent: 0pt)
    line(length: 100%, stroke: 0.4pt)
    if rights != none { rights; parbreak() }
    [_#conference._]
    if doi != none { linebreak(); link("https://doi.org/" + doi) }
  }))

  let front-heading(title) = block(
    sticky: true, above: 12.6pt, below: 5.2pt,
    text(size: 10.91pt, weight: "bold", title),
  )
  front-heading[Abstract]
  abstract
  if concepts != none {
    front-heading[CCS Concepts]
    concepts
  }
  if keywords.len() > 0 {
    front-heading[Keywords]
    keywords.join(", ")
  }
  if print-reference {
    block(above: 8.32pt, below: 15pt, {
      set text(size: 7.97pt)
      set par(leading: 2.79pt, first-line-indent: 0pt)
      let pages = context {
        let n = counter(page).final().first()
        [#n #if n == 1 [page] else [pages].]
      }
      [*ACM Reference Format:* #linebreak()
        #byline. 2027. #title#title-end In #emph(publication). ACM, New York, NY, USA, #pages]
      if doi != none { [ #link("https://doi.org/" + doi)] }
    })
  }
  body
  if balance {
    // Wait until citations and bibliography entries have been laid out.
    context {
      if query(heading).len() > 0 { [#metadata(true) <acm-measuring>] }
      if query(<acm-measuring>).len() > 0 { [#metadata(true) <acm-end>] }
    }
  }
}
