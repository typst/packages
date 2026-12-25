// Layout of the thesis. All lengths were measured in the PDF that pdfLaTeX
// creates from the original LaTeX template.

#import "@preview/zero:0.7.1": set-group, set-num, set-unit
#import "acronyms.typ": acronym-list, definitions, normalize
#import "strings.typ": strings
#import "symbols.typ": symbol-list
#import "utils.typ": clear-to-right-page, dot-leaders, is-blank-page, outline-mode

// Font sizes of the LaTeX class `report` with the option 11pt.
#let sizes = (
  tiny: 5.98pt,
  code: 8.97pt,
  small: 9.96pt,
  normal: 10.91pt,
  large: 11.96pt,
  huge: 20.66pt,
  giant: 24.79pt,
)

// The bold letters of New Computer Modern are wider than those that LaTeX uses
// for sizes of 12pt and more.
#let bold-tracking = -0.012em

// ---------------------------------------------------------------------------
// Headings

#let chapter-title(
  title,
  prefix: none,
  above: 25.1pt,
  below: 45.2pt,
  size: sizes.huge,
) = block(width: 100%, above: 0pt, below: below, sticky: true, {
  set text(tracking: bold-tracking)
  set par(justify: false, leading: 0.5em)
  v(if prefix == none { above } else { 27.3pt })
  if prefix != none {
    block(above: 0pt, below: 20pt, text(size: sizes.giant, prefix))
  }
  block(above: 0pt, below: 0pt, text(size: size, title))
})

// An unnumbered chapter of the front matter.
#let front-chapter(title, outlined: false, ..args) = {
  show heading.where(level: 1): it => chapter-title(it.body, ..args)
  heading(
    level: 1,
    numbering: none,
    outlined: outlined,
    bookmarked: true,
    title,
  )
}

// ---------------------------------------------------------------------------
// Page header and footer

#let heading-number(it) = if it.numbering != none {
  numbering(it.numbering, ..counter(heading).at(it.location()))
}

// The number of a figure, table, listing or equation, e.g. "2.1" or "A.1".
#let number-in-chapter(n, loc) = {
  let chapters = query(heading.where(level: 1).before(loc))
  let prefix = if chapters.len() > 0 { heading-number(chapters.last()) }
  if prefix != none [#prefix.]
  str(n)
}

// Space between the number and the title in the page header.
#let header-gap = h(0.78em)

#let page-header = context {
  let page = here().page()
  if is-blank-page(page) { return }
  let chapters = query(heading.where(level: 1))
  // No header on the first page of a chapter.
  if chapters.any(it => it.location().page() == page) { return }
  let chapter = chapters.filter(it => it.location().page() < page).at(
    -1,
    default: none,
  )
  if chapter == none { return }

  let chapter-mark = upper({
    if chapter.numbering != none [#chapter.supplement #heading-number(chapter).#header-gap]
    chapter.body
  })
  let mark = if calc.odd(page) {
    align(left, chapter-mark)
  } else {
    // The first section that starts on this page, or the current one.
    let sections = query(heading.where(level: 2)).filter(it => {
      let pos = it.location().page()
      pos >= chapter.location().page() and pos <= page
    })
    let section = sections.find(it => it.location().page() == page)
    if section == none { section = sections.at(-1, default: none) }
    if section == none {
      align(right, chapter-mark)
    } else {
      align(right, {
        if section.numbering != none [#heading-number(section).#header-gap]
        section.body
      })
    }
  }
  set text(size: sizes.normal)
  block(width: 100%, above: 0pt, below: 4.2pt, outline-mode(mark))
  line(length: 100%, stroke: 0.4pt)
}

#let page-footer = context {
  if is-blank-page(here().page()) { return }
  if here().page-numbering() == none { return }
  align(center, counter(page).display())
}

// ---------------------------------------------------------------------------
// Title page

#let title-page(logo, title, author, date, text-of, university, place) = page(
  header: none,
  footer: none,
  numbering: none,
  {
    set align(center)
    set par(justify: false, leading: 6.1pt, spacing: 0pt)
    let gap(length) = v(length, weak: false)
    let university-name = university

    v(-3.5pt)
    block(height: 32.3pt, width: 100%, {
      if logo != none {
        set image(height: 32.3pt)
        align(center + horizon, if logo == auto {
          image("uni-weimar-logo.svg", alt: "Bauhaus-Universität Weimar")
        } else { logo })
      } else {
        align(center + horizon, text(
          size: sizes.huge,
          weight: "bold",
          university-name,
        ))
      }
    })
    gap(62.1pt)
    text(size: sizes.large, weight: "bold", tracking: bold-tracking, upper(text-of("thesis-type")))
    gap(100.8pt)
    {
      set text(
        size: sizes.huge,
        weight: "bold",
        tracking: bold-tracking,
        hyphenate: false,
      )
      set par(leading: 10.8pt)
      title
    }
    gap(91pt)
    text-of("submitted-by")
    gap(33.7pt)
    text(
      size: sizes.large,
      weight: "bold",
      tracking: bold-tracking,
      author,
    )
    gap(34.4pt)
    text-of("degree")
    v(1fr)
    upper(university-name)
    linebreak()
    text-of("faculty")
    linebreak()
    text-of("chair")
    gap(34.4pt)
    [#place#if date != none [, #date]]
  },
)

// Full-page inserts, e.g. the pages of a PDF file.
#let insert-pages(pages) = {
  let pages = if type(pages) == array { pages } else { (pages,) }
  for item in pages {
    page(margin: 0pt, header: none, footer: none, numbering: none, {
      set image(width: 100%, height: 100%, fit: "contain")
      item
    })
  }
}

// ---------------------------------------------------------------------------
// Table of contents and other lists

#let contents-entry(it, rename: none) = {
  let element = it.element
  let is-heading = element.func() == heading
  let is-chapter = is-heading and it.level == 1
  let (indent, number-width) = if is-chapter {
    (0pt, 1.5em)
  } else if is-heading and it.level > 2 {
    (3.8em, 3.2em)
  } else {
    (1.5em, 2.3em)
  }
  let number = if is-heading {
    heading-number(element)
  } else {
    let loc = element.location()
    number-in-chapter(element.counter.at(loc).first(), loc)
  }
  let page-number = box(width: 1.55em, align(right, it.page()))

  set par(justify: false)
  set text(weight: "bold") if is-chapter
  block(
    above: if is-chapter { 19.9pt } else { 9.05pt },
    below: 9.05pt,
    inset: (bottom: if is-chapter { 3pt } else { 0pt }),
    link(element.location(), grid(
      columns: (indent, if number == none { 0pt } else { number-width }, 1fr),
      [],
      if number == none [] else { number },
      {
        if is-chapter and rename != none and element.body == rename.first() {
          rename.last()
        } else {
          it.body()
        }
        if is-chapter { h(1fr) } else { dot-leaders }
        page-number
      },
    )),
  )
}

// `rename: (from, to)` gives one chapter another title in the table of contents.
#let contents-style(body, rename: none) = {
  show outline.entry: contents-entry.with(rename: rename)
  body
}

// ---------------------------------------------------------------------------
// Template

/// The template function, to be used with `#show: weimar-thesis.with(..)`.
#let weimar-thesis(
  lang: "en",
  title: [Title of the Thesis],
  author: "First Name Last Name",
  date: none,
  place: "Weimar",
  logo: auto,
  thesis-type: auto,
  degree: auto,
  university: [Bauhaus-Universität Weimar],
  faculty: auto,
  chair: auto,
  cover-letter: none,
  task-sheet: none,
  declaration: auto,
  abstract: none,
  keywords: (),
  acknowledgements: none,
  acronyms: (:),
  show-contents: true,
  show-lists: false,
  show-symbols: true,
  bibliography: none,
  appendix: none,
  margin: (inside: 30mm, outside: 15mm),
  code-font: "DejaVu Sans Mono",
  body,
) = {
  assert(
    lang in strings,
    message: "`lang` must be \"en\" or \"de\", found " + repr(lang),
  )
  let keywords = if type(keywords) == array { keywords } else { (keywords,) }
  let custom = (
    thesis-type: thesis-type,
    degree: degree,
    faculty: faculty,
    chair: chair,
    declaration-text: declaration,
  )
  let text-of(key) = {
    let value = custom.at(key, default: auto)
    if value == auto { strings.at(lang).at(key) } else { value }
  }

  set document(
    title: title,
    author: author,
    keywords: keywords.filter(it => type(it) == str),
  )

  // Page and text
  set page(
    paper: "a4",
    // 0.6pt of tolerance at the bottom, so that full pages break like in LaTeX
    margin: (top: 88.45pt, bottom: 15mm - 0.6pt, ..margin),
    binding: left,
    header: page-header,
    header-ascent: 26.55pt,
    footer: page-footer,
    footer-descent: 21.8pt,
  )
  set text(
    font: "New Computer Modern",
    size: sizes.normal,
    lang: lang,
    region: if lang == "en" { "GB" } else { "DE" },
    hyphenate: lang == "de",
    overhang: false,
  )
  show math.equation: set text(font: "New Computer Modern Math")
  set par(
    justify: true,
    leading: 6.1pt,
    spacing: 12.88pt,
    first-line-indent: 0pt,
  )
  set list(indent: 13.4pt, body-indent: 5.5pt, spacing: 12.88pt)
  set enum(indent: 13.4pt, body-indent: 5.5pt, spacing: 12.88pt)

  // Headings
  set heading(numbering: "1.1", supplement: text-of("section"))
  show heading.where(level: 1): set heading(supplement: text-of("chapter"))
  show heading.where(level: 5): set heading(numbering: none, outlined: false)
  show heading: it => block(above: 17.46pt, below: 17.82pt, sticky: true, {
    set text(size: sizes.large, weight: "bold", tracking: bold-tracking)
    set par(justify: false)
    let number = heading-number(it)
    if number == none {
      it.body
    } else {
      grid(
        columns: (auto, 1fr),
        column-gutter: 1.12em,
        number, it.body,
      )
    }
  })
  show heading.where(level: 1): it => {
    clear-to-right-page()
    counter(math.equation).update(0)
    counter(footnote).update(0)
    for kind in (image, table, raw) {
      counter(figure.where(kind: kind)).update(0)
    }
    let number = heading-number(it)
    chapter-title(
      it.body,
      prefix: if number != none [#it.supplement #number],
    )
  }

  // Numbers of figures, tables, listings and equations: chapter.number.
  // Typst evaluates this at the location of the numbered element.
  let chapter-numbering(n) = number-in-chapter(n, here())

  // Figures, tables and listings
  set figure(numbering: chapter-numbering, gap: 6.6pt)
  show figure: set block(above: 12.3pt, below: 17.5pt)
  show figure.where(kind: table): set figure(gap: 3.8pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: raw): set figure(gap: 5.9pt)
  show figure.where(kind: raw): set block(above: 7.2pt, below: 21.8pt)
  show figure.caption: it => {
    set align(left)
    set text(
      size: if it.kind == raw { sizes.normal } else { sizes.small },
    )
    set par(leading: 5.2pt)
    grid(
      columns: (auto, 1fr),
      [#it.supplement #it.counter.display(it.numbering):#h(0.33em)],
      it.body,
    )
  }
  set table(
    stroke: none,
    inset: (x: 6pt, top: 4.2pt, bottom: 4.9pt),
  )
  set table.hline(stroke: 0.4pt)

  // Code
  set raw(theme: bytes(read("code.tmTheme")))
  // Latin Modern Mono, the font of the LaTeX template, is smaller than other
  // monospaced fonts and is therefore not scaled down.
  let is-latin-modern = code-font.starts-with("Latin Modern Mono")
  let code-scale = if is-latin-modern { 100% } else { 86% }
  show raw: set text(
    font: code-font,
    size: if is-latin-modern { 1.25em } else { 1em },
  )
  // Web addresses that are printed in full, like \url
  show link: it => {
    let is-address = type(it.dest) == str and it.body == [#it.dest]
    if is-address { text(
        font: code-font,
        size: if is-latin-modern { 1em } else { 0.8em },
        it,
      ) } else { it }
  }
  show raw.where(block: true): it => {
    set text(size: sizes.code * code-scale)
    set par(justify: false, leading: 5pt)
    set align(left)
    show raw.line: line => {
      // A zero-width box keeps the number in the line of the code.
      box(width: 0pt, std.place(
        dx: -8.2pt - 2em,
        bottom,
        box(width: 2em, align(
          right,
          text(size: 0.67em, fill: black, str(line.number)),
        )),
      ))
      line.body
    }
    block(
      width: 100%,
      stroke: 0.4pt,
      inset: (y: 4pt),
      outset: (x: 3.4pt),
      it,
    )
  }

  // Wider spaces after sentences in English, like in LaTeX
  show regex("[\\p{Ll}\\p{Nd})\\]][.!?:] "): it => context {
    if text.lang == "en" and text.font == "new computer modern" {
      text(spacing: 133%, it)
    } else { it }
  }

  // Numbers and units
  set-num(
    product: math.dot,
    decimal-separator: if lang == "de" { "," } else { "." },
  )
  set-group(separator: if lang == "de" { sym.space.nobreak.narrow } else { "," })
  set-unit(fraction: "inline")

  // Equations
  set math.equation(numbering: n => [(#chapter-numbering(n))])
  show math.equation.where(block: true): set block(above: 20.8pt, below: 14.4pt)

  // References to equations without parentheses, like \autoref
  show ref: it => {
    let element = it.element
    if element == none or element.func() != math.equation { return it }
    let supplement = if it.supplement == auto {
      element.supplement
    } else { it.supplement }
    let loc = element.location()
    link(loc, {
      supplement
      if supplement != none and supplement != [] { sym.space.nobreak }
      number-in-chapter(counter(math.equation).at(loc).first(), loc)
    })
  }

  // Bibliography
  set std.bibliography(
    title: none,
    style: bytes(read("uni-weimar-numeric.csl")),
  )
  show std.bibliography: it => {
    // No line breaks within page ranges
    show regex("\\d+–\\d+"): box
    show "Doctoral dissertation": if lang == "de" [Dissertation] else [PhD thesis]
    block(width: 100%, above: 46.7pt, breakable: true, it)
  }

  // --- Title page, cover letter and task sheet -----------------------------
  title-page(logo, title, author, date, text-of, university, place)
  clear-to-right-page()
  for insert in (cover-letter, task-sheet) {
    if insert != none {
      insert-pages(insert)
      clear-to-right-page()
    }
  }

  // --- Declaration, abstract, acknowledgements: i, ii, iii, ... -------------
  set page(numbering: "i")
  counter(page).update(1)

  if declaration != none {
    front-chapter(text-of("declaration"))
    text-of("declaration-text")
    v(28.2pt)
    [#place#if date != none [, #date].]
    v(28.2pt)
    align(right, author)
    clear-to-right-page()
  }
  if abstract != none {
    front-chapter(text-of("abstract"), below: 25.4pt)
    abstract
    if keywords.len() > 0 {
      v(14.1pt)
      par[_*#text-of("keywords")*_ #h(0.66em) #keywords.join[, ]]
    }
    clear-to-right-page()
  }
  if acknowledgements != none {
    front-chapter(text-of("acknowledgements"))
    acknowledgements
    clear-to-right-page()
  }

  // --- Contents and lists: I, II, III, ... ----------------------------------
  set page(numbering: "I")
  counter(page).update(1)

  show: contents-style.with(
    rename: (text-of("acronyms"), text-of("acronyms-short")),
  )
  let list-title(title) = front-chapter(
    title,
    outlined: true,
    above: 58.4pt,
    below: 56.7pt,
    size: sizes.giant,
  )
  if show-contents {
    front-chapter(
      text-of("contents"),
      above: 58.4pt,
      below: 56.7pt,
      size: sizes.giant,
    )
    outline-mode(outline(title: none, depth: 3))
    clear-to-right-page()
  }
  if show-lists {
    for (key, kind) in (figures: image, tables: table, listings: raw) {
      list-title(text-of(key))
      outline-mode(outline(title: none, target: figure.where(kind: kind)))
      clear-to-right-page()
    }
  }
  if acronyms.len() > 0 {
    definitions.update(normalize(acronyms))
    front-chapter(text-of("acronyms"), outlined: true)
    text-of("acronyms-intro")
    v(15.3pt)
    acronym-list()
    v(1.8pt)
    text-of("acronyms-outro")
    clear-to-right-page()
  }
  if show-symbols {
    front-chapter(text-of("symbols"), outlined: true, below: 55.1pt)
    symbol-list()
    pad(left: 15pt, text-of("symbols-outro"))
    clear-to-right-page()
  }

  // --- Chapters, bibliography and appendix: 1, 2, 3, ... --------------------
  set page(numbering: "1")
  counter(page).update(1)

  body

  if bibliography != none {
    heading(level: 1, numbering: none, text-of("bibliography"))
    bibliography
  }
  if appendix != none {
    counter(heading).update(0)
    set heading(numbering: "A.1")
    show heading.where(level: 1): set heading(supplement: text-of("appendix"))
    appendix
  }
}
