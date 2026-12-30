// ══════════ Tokens & Constants ══════════
#let _colors = (
  external-link: rgb("#993333"),
  fill: luma(250),
  stroke: luma(200),
)

#let _base-size = 12pt

#let _spacing = (
  compact: 0.75em,
  list: 1.1em,
  normal: 1.5em,
  large: 2em,
)

#let _leading = (
  tight: 0.55em,
  normal: 0.65em,
  relaxed: 0.75em, // yields a baseline distance of ~= 16.8 pt (1.40x)
)

// ══════════ Helper Functions ══════════
// Extract plain text from content or strings.
#let _plain-text(val) = {
  if type(val) == str {
    val
  } else if type(val) == content {
    let fields = val.fields()
    if "text" in fields {
      fields.text
    } else if "children" in fields {
      fields
        .children
        .map(c => {
          if type(c) == str {
            c
          } else if c.func() == [ ].func() {
            " "
          } else {
            _plain-text(c)
          }
        })
        .join()
    } else if "body" in fields {
      _plain-text(fields.body)
    } else if "child" in fields {
      _plain-text(fields.child)
    } else {
      ""
    }
  } else {
    ""
  }
}

// Numbering of the form "<chapter>.<n>", adapting to "1.1" or "A.1" automatically.
#let _chapter-num(n) = {
  let ch = query(heading.where(level: 1).before(here())).last(default: none)
  if ch != none and ch.numbering != none {
    numbering(ch.numbering, counter(heading).get().first(), n)
  } else {
    numbering("1", n)
  }
}

// Normalize `authors` (`none`, `str`, or `array`) into an array.
#let _normalize-authors(authors) = {
  if type(authors) == str {
    (authors,)
  } else if type(authors) == array {
    authors
  } else {
    ()
  }
}

// Check whether a link displays a bare URL or bibliography DOI.
#let _is-bare-url(it) = (
  type(it.dest) == str
    and it.body.func() == text
    and it.dest in (it.body.text, "https://doi.org/" + it.body.text)
)

// Render the footer content based on the footer style.
#let _render-footer(footer) = context {
  // Odd/even follows the physical PDF page index, matching `pagebreak(to: "odd" / "even")`.
  let loc = here()
  let is-odd = calc.odd(loc.page())
  let aln = if is-odd { right } else { left }
  let i = text(number-type: "old-style", counter(page).display())

  // Only get chapter info if needed.
  let chapter = none

  if footer.ends-with("with-chapter") {
    // Typst evaluates `footer` after the page body, so any level-1 heading on this page
    // is already `.before(loc)`.
    let current = query(heading.where(level: 1).before(loc)).last(default: none)
    if current != none and current.numbering != none and current.location().page() != loc.page() {
      let title = {
        show linebreak: ""
        current.body
      }
      chapter = std.smallcaps(all: true, text(tracking: 0.08em, title))
    }
  }

  let gap = 1em

  // Apply footer style.
  if footer == "page-number-alternate-with-chapter" {
    if chapter != none {
      if is-odd {
        align(aln)[#chapter #h(gap) #i]
      } else {
        align(aln)[#i #h(gap) #chapter]
      }
    } else {
      align(aln)[#i]
    }
  } else if footer == "page-number-left-with-chapter" {
    if chapter != none {
      align(left)[#i #h(gap) #chapter]
    } else {
      align(left)[#i]
    }
  } else if footer == "page-number-right-with-chapter" {
    if chapter != none {
      align(right)[#chapter #h(gap) #i]
    } else {
      align(right)[#i]
    }
  } else if footer == "page-number-center" {
    align(center)[#i]
  } else if footer == "page-number-left" {
    align(left)[#i]
  } else if footer == "page-number-right" {
    align(right)[#i]
  } else {
    // Fallback to default behavior.
    align(aln)[#i]
  }
}

// Format an outline entry's body, dot leader, and tabular lining page number.
// Callers wrap each entry row in `pad(right: 2em, ...)` so multi-line titles stop cleanly
// before the right-aligned page-number column; `#page#h(-2em)` projects into that gutter.
#let _outline-inner(entry) = {
  let page = box(
    width: 2em,
    align(right, text(number-type: "lining", number-width: "tabular", entry.page())),
  )
  if entry.fill == none {
    [#entry.body()#h(1fr)#sym.wj#page#h(-2em)]
  } else {
    [#entry.body() #box(width: 1fr, entry.fill) #sym.wj#page#h(-2em)]
  }
}

////////////////////////////////////////////////////////////////////////////////////////////////////

#let _ilm-meta = state("ilm--meta", (:))
#let _in-bib = state("ilm--in-bib", false)

// ══════════ CAPS ══════════
// Overwrite the default `smallcaps` and `upper` functions with increased spacing between
// characters. Default tracking is 0pt.
#let smallcaps(body, all: false, tracking: 0.05em) = std.smallcaps(
  all: all,
  text(tracking: tracking, body),
)
#let upper(body, tracking: 0.05em) = std.upper(text(tracking: tracking, body))

// ══════════ Blockquote ══════════
#let blockquote(body) = {
  block(
    width: 100%,
    fill: _colors.fill,
    inset: (x: 2em, y: 1.5em),
    stroke: (y: 0.5pt + _colors.stroke),
    body,
  )
}

// ══════════ Cover Page ══════════
#let cover-page(
  title: auto,
  authors: auto,
  date: auto,
  date-format: auto,
  abstract: auto,
) = page(
  header: none,
  footer: none,
  context {
    let meta = _ilm-meta.get()
    let title = if title != auto { title } else { meta.at("title", default: [Your Title]) }
    let authors = if authors != auto {
      _normalize-authors(authors)
    } else {
      meta.at("authors", default: ("Author Name",))
    }
    let date = if date != auto { date } else { meta.at("date", default: none) }
    let date-format = if date-format != auto {
      date-format
    } else {
      meta.at("date-format", default: "[month repr:long] [day padding:zero], [year repr:full]")
    }
    let abstract = if abstract != auto { abstract } else { meta.at("abstract", default: none) }

    // Add cover bookmark without showing heading or listing it in the outline
    {
      show heading: none
      heading(level: 1, numbering: none, outlined: false, bookmarked: true, "Cover")
    }

    let v-space = v(2em, weak: true)
    align(
      left + horizon,
      block(width: 72%)[
        #let title-len = _plain-text(title).trim().len()
        #let title-size = if title-len < 35 {
          3.0 * _base-size
        } else if title-len < 60 {
          2.5 * _base-size
        } else if title-len < 100 {
          2.1 * _base-size
        } else {
          1.8 * _base-size
        }
        #show std.title: set text(size: title-size)
        #show std.title: set par(justify: false, leading: _leading.normal)
        #std.title(title)

        #if authors.len() > 0 {
          v-space
          let author-count = authors.len()
          let author-size = if author-count == 1 {
            1.6em
          } else if author-count == 2 {
            1.4em
          } else if author-count == 3 {
            1.2em
          } else {
            1.1em
          }
          for (i, auth) in authors.enumerate() {
            text(author-size, auth)
            if i < author-count - 1 {
              linebreak()
            }
          }
        }

        #if abstract != none {
          v-space
          set par(leading: 0.78em, justify: true, linebreaks: "optimized")
          abstract
        }

        #if date != none {
          v-space
          text(date.display(date-format))
        }
      ],
    )
  },
)

// ══════════ List of Figures, Tables, Listings ══════════
#let list-of-figures = outline.with(
  title: [List of Figures],
  target: figure.where(kind: image),
)
#let list-of-tables = outline.with(
  title: [List of Tables],
  target: figure.where(kind: table),
)
#let list-of-listings = outline.with(
  title: [List of Listings],
  target: figure.where(kind: raw),
)

// ══════════ Appendix ══════════
#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1")
  show heading.where(level: 1): set heading(supplement: [Appendix])
  body
}

////////////////////////////////////////////////////////////////////////////////////////////////////

// This function gets your whole document as its `body`.
#let ilm(
  // The title for your work.
  title: [Your Title],
  // Author(s) of your work. Can be `none`, a string, or an array of strings.
  authors: ("Author Name",),
  // The paper size to use.
  paper-size: "a4",
  // Date that will be displayed on cover page.
  // The value needs to be of the 'datetime' type.
  // More info: https://typst.app/docs/reference/foundations/datetime/
  // Example: datetime(year: 2024, month: 03, day: 17)
  date: datetime.today(),
  // Format in which the date will be displayed on cover page.
  // More info: https://typst.app/docs/reference/foundations/datetime/#format
  // The default format will display date as: MMMM DD, YYYY
  date-format: "[month repr:long] [day padding:zero], [year repr:full]",
  // An abstract for your work. Can be omitted if you don't have one.
  abstract: none,
  // Whether to start a chapter on a new page.
  chapter-pagebreak: true,
  // Whether to display a maroon circle next to external links.
  external-link-circle: true,
  // Footer style for page numbering.
  // Set to `none` to disable footer entirely.
  // Available styles:
  // - "page-number-alternate-with-chapter": alternating sides with chapter name (default)
  // - "page-number-left-with-chapter": left-aligned with chapter name
  // - "page-number-right-with-chapter": right-aligned with chapter name
  // - "page-number-center": centered page number only
  // - "page-number-left": left-aligned page number only
  // - "page-number-right": right-aligned page number only
  footer: "page-number-alternate-with-chapter",
  // The content of your work.
  body,
) = {
  // Normalize to array for simpler processing.
  let authors = _normalize-authors(authors)

  // Store metadata in state for other components that use it, e.g. cover-page, etc.
  _ilm-meta.update((
    title: title,
    authors: authors,
    date: date,
    date-format: date-format,
    abstract: abstract,
  ))

  // ══════════ Page Setup ══════════
  set document(
    title: title,
    ..if authors.len() > 0 {
      (author: authors.join(", "))
    } else {
      (:)
    },
  )

  set page(
    paper: paper-size,
    footer-descent: 1cm, // a4 paper has 2.5cm margins so footer sits 1.5cm above paper edge (1cm below body)
    footer: if footer != none { _render-footer(footer) },
  )

  // Blank filler pages inserted by `pagebreak(to: "odd" / "even")` get no header or footer.
  show pagebreak.where(to: "odd").or(pagebreak.where(to: "even")): set page(
    header: none,
    footer: none,
  )

  // ══════════ Typography ══════════
  set text(font: "Libertinus Serif", size: _base-size)

  set par(
    justify: true,
    linebreaks: "optimized",
    leading: _leading.relaxed, // spacing between lines (default: 0.65em)
    spacing: _spacing.normal, // spacing between paragraphs (default: 1.2em)
  )

  set underline(offset: 2pt)

  // ══════════ Headings ══════════
  show heading: set text(font: "Lato", features: (liga: 0), hyphenate: false)
  show heading: set block(above: 1.8em, below: 1.3em)
  show heading: it => {
    if it.numbering == none { return it }
    let num = counter(heading).display()
    let prefix = if it.supplement == [Appendix] [Appendix #num:] else { num }
    block(
      sticky: true,
      grid(
        columns: (auto, 1fr),
        column-gutter: 0.5em,
        prefix, it.body,
      ),
    )
  }
  show heading.where(level: 1): set text(size: 20pt) // ~1.65x of base-size
  show heading.where(level: 2): set text(size: 15pt) // 1.25x of base-size
  show heading.where(level: 3): set text(size: _base-size)

  // ══════════ Math ══════════
  set math.equation(numbering: n => [(#_chapter-num(n))])

  // ══════════ Figures ══════════
  set figure(gap: 1.2em, numbering: _chapter-num)
  show figure: set block(spacing: _spacing.large)
  show figure.caption: it => {
    set text(size: 11pt)
    if it.numbering != none {
      strong[#it.supplement #context it.counter.display(it.numbering)#it.separator]
    } else if it.supplement != none {
      strong[#it.supplement#it.separator]
    }
    it.body
  }

  // ══════════ Tables ══════════
  show table: set par(justify: false, leading: _leading.normal)
  show table: set text(hyphenate: false, number-type: "lining", number-width: "tabular")
  set table(
    inset: 7pt, // increase cell padding (default: 5pt)
    stroke: (0.5pt + _colors.stroke),
  )
  show table.cell.where(y: 0): set align(bottom)
  show table.cell.where(y: 0): smallcaps

  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): set figure(gap: _spacing.compact)
  show figure.where(kind: table): set figure.caption(position: top)

  // ══════════ Code ══════════
  set raw(tab-size: 4)
  // Typst defaults raw elements to 0.8em of surrounding text; `1.25em` cancels that
  // built-in reduction so inline/block raw sizes below scale proportionally everywhere.
  show raw: set text(
    font: ("IBM Plex Mono", "DejaVu Sans Mono"),
    size: 1.25em,
    features: (
      calt: 1, // contextual alternates (ligatures)
      case: 1, // case-sensitive forms
    ),
  )

  // We use `highlight` instead of `box` so long snippets can wrap across line breaks
  // while retaining the exact same dimensions:
  // - `extent` extends the background horizontally on both sides without adding layout
  //   width, so `h(x-pad)` reserves matching horizontal space.
  // - `top-edge` and `bottom-edge` are measured from the baseline, so adding `y-pad`
  //   above cap-height (`measure(it).height`) and `-y-pad` below the baseline adds
  //   vertical padding.
  // 0.8em matches serif x-height parity (9.6pt at 12pt body).
  show raw.where(block: false): set text(size: 0.8em)
  show raw.where(block: false): it => context {
    let x-pad = 0.3125em // 3pt at 9.6pt inline raw size
    let y-pad = 0.3125em

    h(x-pad)
    highlight(
      fill: _colors.fill.darken(2%),
      top-edge: measure(it).height + y-pad,
      bottom-edge: -y-pad,
      extent: x-pad,
      radius: 2pt,
      it,
    )
    h(x-pad)
  }

  // Keep block code styling minimal so third-party packages (e.g. Codly) work without conflict.
  show raw.where(block: true): set par(leading: _leading.normal)
  show raw.where(block: true): set text(size: 0.75em)

  // ══════════ Outlines ══════════
  show outline: set heading(outlined: true)
  set outline.entry(fill: pad(left: 0.25em, right: 1em, repeat(gap: 0.5em)[.]))
  // Table of contents only: bold chapter entries without dot leaders, and appendix
  // entries labelled "Appendix A:" instead of a bare number.
  show outline.where(target: selector(heading)): it => context {
    set heading(outlined: false, bookmarked: true)
    show outline.entry: entry => {
      show linebreak: ""
      let inner = _outline-inner(entry)
      let body = if entry.prefix() == none {
        entry.indented(none, inner)
      } else if entry.element.supplement == [Appendix] {
        entry.indented(none, [Appendix ] + entry.prefix() + [: ] + inner)
      } else {
        entry.indented(entry.prefix(), inner, gap: _spacing.compact)
      }
      link(entry.element.location(), pad(right: 2em, body))
    }
    show outline.entry.where(level: 1): set outline.entry(fill: none)
    show outline.entry.where(level: 1): set block(sticky: true)
    show outline.entry.where(level: 1): set text(weight: "bold")
    let first-h1 = query(heading.where(level: 1, outlined: true)).first(default: none)
    let first-loc = if first-h1 != none { first-h1.location() }
    show outline.entry.where(level: 1): entry => {
      let has-prev = first-loc != none and first-loc != entry.element.location()
      block(above: if has-prev { 1.7em } else { 0pt }, entry)
    }
    it
  }

  // Separate figure outline entries by chapter (e.g. List of Figures, Tables, Listings).
  show outline.entry: entry => {
    if entry.element.func() != figure { return entry }
    context {
      show linebreak: ""
      let loc = entry.element.location()
      let prev = query(figure.where(kind: entry.element.kind).before(loc, inclusive: false)).last(
        default: none,
      )
      if prev != none {
        let ch-between = query(heading.where(level: 1).after(prev.location()).before(loc))
        // Include body leading because `weak: true` collapses against it.
        if ch-between.len() > 0 {
          v(_leading.relaxed + _spacing.list, weak: true)
        }
      }
      link(loc, pad(right: 2em, entry.indented(entry.prefix(), _outline-inner(entry))))
    }
  }

  // ══════════ Bibliography ══════════
  show bibliography: it => {
    pagebreak(weak: true)
    set par(leading: _leading.normal)
    show block.where(above: auto): set block(breakable: false)
    _in-bib.update(true)
    it
    _in-bib.update(false)
  }

  // ══════════ Links ══════════
  // Monospace bare URLs/DOIs with soft break points, and show a small maroon circle next to
  // external links (excluding bibliography entries).
  show link: it => {
    if type(it.dest) != str { return it }
    let is-bare = _is-bare-url(it)
    if is-bare {
      let broken = it.body.text.replace(regex("[:/._-]"), m => m.text + sym.zws)
      if broken != it.body.text {
        return link(it.dest, text(font: ("IBM Plex Mono", "DejaVu Sans Mono"), size: 0.8em, broken))
      }
    }
    if is-bare {
      text(font: ("IBM Plex Mono", "DejaVu Sans Mono"), size: 0.8em, it)
    } else {
      it
    }
    // Only string destinations get a circle. Other destinations such as internal labels
    // or labels generated by third-party packages don't.
    if external-link-circle {
      context if not _in-bib.get() {
        sym.wj
        h(1.6pt)
        sym.wj
        super(box(height: 3.8pt, circle(radius: 1.2pt, stroke: 0.7pt + _colors.external-link)))
      }
    }
  }

  // ══════════ Footnotes ══════════
  show footnote.entry: set text(size: 11pt) // 0.9x of base-size
  show footnote.entry: set par(leading: _leading.tight)

  // ══════════ Main Body ══════════
  // Wrap `body` in curly braces so that it has its own context. This way show/set rules
  // will only apply to body.
  {
    // Configure heading numbering.
    set heading(numbering: "1.1")
    show heading.where(level: 1): set heading(supplement: [Chapter])

    // Start chapters on a new page and reset per-chapter counters.
    show heading.where(level: 1): it => {
      if it.numbering != none {
        if chapter-pagebreak {
          pagebreak(weak: true)
        }

        // Reset figure and equation numbering for each chapter.
        for kind in (image, table, raw) {
          counter(figure.where(kind: kind)).update(0)
        }
        counter(math.equation).update(0)
      }
      it
    }

    body
  }
}
