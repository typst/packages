// This function gets your whole document as its `body` and formats
// it as an article in the style of the IEEE.
#let ieee(
  // The paper's title.
  title: [Paper Title],

  // An array of authors. For each author you can specify a name,
  // department, organization, location, email and (CHANGE) orcid.
  // Everything but the name is optional.
  authors: (),
  // CHANGE:
  // example (single or multiple authors):
  //   authors: (
  //   (
  //     name: "Name Surname",
  //     department: [Faculty XYZ],
  //     organization: [University of XYZ],
  //     location: [City, Country],
  //     email: "mail@example.com"
  //   ),
  //   (
  //     name: "Name Surname",
  //     department: [Faculty XYZ],
  //     organization: [University of XYZ],
  //     location: [City, Country],
  //     email: "mail@example.com"
  //   ),
  // ),

  // CHANGE:
  // Language of the labels (Abstract, Index Terms, References, Fig., Table,
  // Section) and of hyphenation: "sk" for Slovak, "en" for English.
  lang: "sk",

  // CHANGE:
  // Unmarked note at the bottom of the first column, like IEEEtran's \thanks,
  // e.g. [This work was supported by ...].
  thanks: none,

  // CHANGE:
  // Publication ID / copyright line centered at the bottom of the first page,
  // like IEEEtran's \IEEEpubid, e.g. [979-8-xxxx-xxxx-x/26/\$31.00 ©2026 IEEE].
  pubid: none,

  // The paper's abstract. Can be omitted if you don't have one.
  // abstract: [This is an abstract.],
  abstract: none,
  // CHANGE:
  // Label of the abstract: auto -> from `lang`, or custom content, e.g. [Súhrn]
  abstract-name: auto,
  // Deprecated, kept for 0.1.0 documents: true -> Abstrakt, false -> Abstract,
  // or custom content. abstract-name wins if both are given.
  abstract-name-slovak: auto,

  // A list of index terms to display after the abstract.
  // index-terms: ["example_term1", "example_term2", "example_term3"],
  index-terms: (),
  // CHANGE:
  // Label of the index terms: auto -> from `lang`, or custom content
  index-terms-name: auto,
  // Deprecated, kept for 0.1.0 documents: true -> Kľúčové slová,
  // false -> Index Terms, or custom content. index-terms-name wins.
  index-terms-name-slovak: auto,

  // The article's paper size. Also affects the margins.
  // ORIGINALLY:
  // paper-size: "us-letter",
  // CHANGE:
  // A4 is the standard paper size in Slovakia
  paper-size: "a4",

  // The result of a call to the `bibliography` function or `none`.
  bibliography: none,
  // CHANGE:
  // auto -> from `lang` (Literatúra / References), or custom content,
  // e.g. [Referencie]
  bib-name: auto,

  // How figures are referred to from within the text.
  // Use "Figure" instead of "Fig." for computer-related publications.
  // ORIGINALLY: 
  // figure-supplement: [Fig.],

  // CHANGE:
  // auto -> from `lang`: Obr. / Fig., Tabuľka / Table, Sekcia / Section,
  // or custom content. These supplements are used both in captions and for
  // references in the text; table captions show them in capitals.
  figure-reference-supplement: auto,
  table-reference-supplement: auto,
  section-reference-supplement: auto,

  // CHANGE:
  // For acknowledgments, use a 1st level heading named Poďakovanie or
  // Acknowledgment; it is not numbered.
  // CHANGE:
  // underline-links == 3 --> underline all links
  // underline-links == 2 --> underline all links except for email of the authors
  // underline-links == 1 --> underline all links except for email of the authors and abstract / index terms
  // underline-links == 0 --> underline no links
  // default: 2
  underline-links: 2,

  // The paper's content.
  body
) = {
  // CHANGE:
  // Check the arguments, so a mistake gives a clear message instead of an
  // error from deep inside the template.
  assert(lang in ("sk", "en"),
    message: "tatras-ieee: `lang` must be \"sk\" or \"en\", got " + repr(lang))
  assert(underline-links in (0, 1, 2, 3),
    message: "tatras-ieee: `underline-links` must be 0, 1, 2 or 3, got " + repr(underline-links))
  assert(type(paper-size) == str,
    message: "tatras-ieee: `paper-size` must be a paper name such as \"a4\" or \"us-letter\", got " + str(type(paper-size)))
  assert(type(authors) == array and authors.all(author => type(author) == dictionary),
    message: "tatras-ieee: `authors` must be an array of dictionaries, got " + str(type(authors)))
  let author-keys = ("name", "department", "organization", "location", "email", "orcid")
  for author in authors {
    assert("name" in author, message: "tatras-ieee: every author needs a `name`")
    for key in author.keys() {
      assert(key in author-keys,
        message: "tatras-ieee: unknown author key `" + key + "`, expected one of: " + author-keys.join(", "))
    }
  }
  for (name, value) in ("abstract-name-slovak": abstract-name-slovak, "index-terms-name-slovak": index-terms-name-slovak) {
    assert(value == auto or type(value) in (bool, content, str),
      message: "tatras-ieee: `" + name + "` must be auto, true, false or content, got " + str(type(value)))
  }
  for (name, value) in (
    "abstract-name": abstract-name,
    "index-terms-name": index-terms-name,
    "bib-name": bib-name,
    "figure-reference-supplement": figure-reference-supplement,
    "table-reference-supplement": table-reference-supplement,
    "section-reference-supplement": section-reference-supplement,
  ) {
    assert(value == auto or type(value) in (content, str),
      message: "tatras-ieee: `" + name + "` must be auto or content, got " + str(type(value)))
  }

  // CHANGE:
  // Labels for the chosen language; parameters left at auto use them.
  let names = (
    sk: (abstract: [Abstrakt], index-terms: [Kľúčové slová], bibliography: [Literatúra],
      figure: [Obr.], table: [Tabuľka], section: [Sekcia]),
    en: (abstract: [Abstract], index-terms: [Index Terms], bibliography: [References],
      figure: [Fig.], table: [Table], section: [Section]),
  ).at(lang)
  let figure-reference-supplement = if figure-reference-supplement == auto { names.figure } else { figure-reference-supplement }
  let table-reference-supplement = if table-reference-supplement == auto { names.table } else { table-reference-supplement }
  let section-reference-supplement = if section-reference-supplement == auto { names.section } else { section-reference-supplement }
  let bib-name = if bib-name == auto { names.bibliography } else { bib-name }
  let abstract-name = if abstract-name != auto { abstract-name }
    else if abstract-name-slovak == true [Abstrakt]
    else if abstract-name-slovak == false [Abstract]
    else if abstract-name-slovak != auto { abstract-name-slovak }
    else { names.abstract }
  let index-terms-name = if index-terms-name != auto { index-terms-name }
    else if index-terms-name-slovak == true [Kľúčové slová]
    else if index-terms-name-slovak == false [Index Terms]
    else if index-terms-name-slovak != auto { index-terms-name-slovak }
    else { names.index-terms }

  // CHANGE:
  // underline-links: links are underlined from the region of the given level
  // on: 3 the author block, 2 the front matter (abstract, index terms, thanks,
  // pubid), 1 the body and bibliography. Only external links (URLs, e-mail)
  // are underlined; references, citations and other internal links are not.
  // Each region gets its own rule, and only the rule matching the mode acts,
  // so a link is never underlined twice.
  let underline-links-from(level) = it => {
    if underline-links == level and type(it.dest) == str { underline(it) } else { it }
  }
  show link: underline-links-from(3)

  // Set document metadata.
  // ORIGINALLY:
  // set document(title: title, author: authors.map(author => author.name))
  // CHANGE:
  // Names may be content (e.g. with a footnote mark), but PDF metadata needs
  // strings, so content is reduced to its plain text.
  let plain-text(it) = if type(it) == str { it }
    else if it.has("text") { it.text }
    else if it.has("children") { it.children.map(plain-text).sum(default: "") }
    else if it.has("body") { plain-text(it.body) }
    else if it == [ ] { " " }
    else { "" }
  set document(title: title, author: authors.map(author => plain-text(author.name)))

  // Set the body font.
  // As of 2024-08, the IEEE LaTeX template uses wider interword spacing
  // - See e.g. the definition \def\@IEEEinterspaceratioM{0.35} in IEEEtran.cls
  // CHANGE:
  // lang for hyphenation, quotes and bibliography terms
  // CHANGE:
  // overhang: false, because IEEEtran (pdflatex without microtype) does not
  // hang punctuation into the margin; justified lines end at the column edge.
  set text(font: "TeX Gyre Termes", size: 10pt, spacing: .35em, lang: lang, overhang: false)

  // Enums numbering
  // ORIGINALLY:
  // set enum(numbering: "1)a)i)")
  // CHANGE: IEEEtran's fourth level is A)
  set enum(numbering: "1)a)i)A)")

  // Tables & figures
  show figure: set block(spacing: 15.5pt)
  show figure: set place(clearance: 15.5pt)

  show figure.where(kind: table): set figure.caption(position: top, separator: [\ ])
  show figure.where(kind: table): set text(size: 8pt)
  // ORIGINALLY:
  // show figure.where(kind: table): set figure(numbering: "I")
  // show figure.where(kind: image): set figure(supplement: figure-supplement, numbering: "1")
  // CHANGE:
  show figure.where(kind: table): set figure(supplement: table-reference-supplement, numbering: "I")
  show figure.where(kind: image): set figure(supplement: figure-reference-supplement, numbering: "1")

  show figure.caption: set text(size: 8pt)
  show figure.caption: set align(start)
  show figure.caption.where(kind: table): set align(center)

  // Adapt supplement in caption independently from supplement used for
  // references.
  // ORIGINALLY:
  // set figure.caption(separator: [. ])
  // CHANGE:
  // IEEEtran follows the label with two non-breaking spaces: "Fig. 1.~~Text"
  set figure.caption(separator: [.~~])
  show figure: fig => {
    let prefix = (
      // ORIGINALLY:
      // if fig.kind == table [TABLE]
      // else if fig.kind == image [Fig.]
      // else [#fig.supplement]
      // CHANGE:
      // The supplements set above already hold the reference names, so
      // captions use the same text. Table labels are in capitals, like
      // IEEEtran's TABLE.
      if fig.kind == table { upper(fig.supplement) } else { fig.supplement }
    )
    // CHANGE: figures without numbering have no label (typst/templates#89)
    let label = if fig.numbering != none {
      [#prefix~#numbering(fig.numbering, ..fig.counter.at(fig.location()))]
    }
    // Wrap figure captions in block to prevent the creation of paragraphs. In
    // particular, this means `par.first-line-indent` does not apply.
    // See https://github.com/typst/templates/pull/73#discussion_r2112947947.
    // ORIGINALLY:
    // show figure.caption: it => block[#prefix~#numbers#it.separator#it.body]
    // CHANGE:
    // Like IEEEtran in conference mode, a figure caption is centered when it
    // fits on one line and otherwise justified over the full width. Table
    // captions are always centered.
    show figure.caption: it => {
      let caption = if label == none { it.body } else [#label#it.separator#it.body]
      if fig.kind == table { return block(caption) }
      layout(size => block(width: 100%, align(
        if measure(caption).width <= size.width { center } else { start },
        caption,
      )))
    }
    show figure.caption.where(kind: table): smallcaps
    fig
  }

  // Code blocks
  show raw: set text(
    font: "TeX Gyre Cursor",
    ligatures: false,
    size: 1em / 0.8,
    spacing: 100%,
  )

  // Configure the page and multi-column properties.
  set columns(gutter: 12pt)
  set page(
    columns: 2,
    paper: paper-size,
    // The margins depend on the paper size.
    // ORIGINALLY:
    // margin: if paper-size == "a4" {
    //   (x: 41.5pt, top: 80.51pt, bottom: 89.51pt)
    // } else {
    // CHANGE:
    // a4 and us-letter follow IEEEtran.cls v1.8b in conference mode: a fixed
    // 516 x 672 TeX pt text block of 56 lines, centered horizontally. In Typst
    // pt the block is 514.08pt wide, its first baseline is 58.85pt from the
    // top and its last baseline 716.39pt from the top. The top margin is the
    // first baseline minus the cap height of TeX Gyre Termes at 10pt (6.62pt),
    // because Typst starts the text area at the first line's cap height.
    margin: if paper-size in ("a4", "us-letter") {
      (x: 50% - 257.04pt, top: 52.23pt, bottom: 100% - 716.39pt)
    } else {
      (
        x: (50pt / 216mm) * 100%,
        top: (55pt / 279mm) * 100%,
        bottom: (64pt / 279mm) * 100%,
      )
    }
  )

  // Configure equation numbering and spacing.
  set math.equation(numbering: "(1)")
  show math.equation: set block(spacing: 0.65em)

  // Configure appearance of equation references
  show ref: it => {
    if it.element != none and it.element.func() == math.equation {
      // Override equation references.
      link(it.element.location(), numbering(
        it.element.numbering,
        ..counter(math.equation).at(it.element.location())
      ))
    } else {
      // Other references as usual.
      it
    }
  }

  // CHANGE:
  // Block quotes like IEEEtran's quote list: 2em margins on both sides and
  // \topsep (2pt) extra space above and below (typst/templates#96).
  show quote.where(block: true): set pad(x: 2em)
  show quote.where(block: true): set block(spacing: 0.5335em + 2pt)

  // Configure lists.
  set enum(indent: 10pt, body-indent: 9pt)
  // ORIGINALLY:
  // set list(indent: 10pt, body-indent: 9pt)
  // CHANGE:
  // Markers from IEEEtran: $\scriptstyle\bullet$, \textbf{--}, $\ast$ and
  // $\cdot$. The math symbols come from the math font like in LaTeX.
  set list(indent: 10pt, body-indent: 9pt, marker: (
    $script(bullet)$, text(weight: "bold")[–], $ast$, $dot.c$,
  ))

  // Configure headings.
  // ORIGINALLY:
  // set heading(numbering: "I.A.a)")
  // CHANGE:
  // set heading numbering from LaTeX IEEE template
  // ORIGINALLY:
  // set heading(numbering: "I.A.1)")
  // CHANGE:
  // The headings themselves show I. / A. / 1) (see the show rule below).
  // References use IEEEtran's \thesection / \thesubsection /
  // \thesubsubsection forms: I / I-A / I-A1.
  set heading(numbering: "I-A1", supplement: section-reference-supplement)
  
  show heading: it => {
    // Find out the final number of the heading counter.
    let levels = counter(heading).get()
    let deepest = if levels != () {
      levels.last()
    } else {
      1
    }

    set text(10pt, weight: 400)
    if it.level == 1 {
      // First-level headings are centered smallcaps.
      // We don't want to number the acknowledgment section.
      // ORIGINALLY:
      // let is-ack = it.body in ([Acknowledgment], [Acknowledgement], [Acknowledgments], [Acknowledgements])
      // CHANGE:
      // Slovak (also without diacritics) and English names, compared as plain
      // lowercase text so case and formatting do not matter.
      let is-ack = lower(plain-text(it.body)).trim() in ("poďakovanie", "poďakovania",
        "podakovanie", "podakovania", "acknowledgment", "acknowledgement",
        "acknowledgments", "acknowledgements")

      set align(center)
      // ORIGINALLY:
      // set text(if is-ack { 10pt } else { 11pt })
      // CHANGE:
      // IEEEtran conference sections are \normalsize (10pt) small caps, and
      // the number is followed by 0.5em.
      show: block.with(above: 15pt, below: 13.75pt, sticky: true)
      show: smallcaps
      if it.numbering != none and not is-ack {
        numbering("I.", deepest)
        h(0.5em, weak: true)
      }
      it.body
    } else if it.level == 2 {
      // Second-level headings are run-ins.
      set text(style: "italic")
      show: block.with(spacing: 10pt, sticky: true)
      if it.numbering != none {
        numbering("A.", deepest)
        // CHANGE: 0.5em after the number, as in IEEEtran
        h(0.5em, weak: true)
      }
      it.body
    } else [
      // Third level headings are run-ins too, but different.
      #if it.level == 3 {
        // ORIGINALLY:
        // numbering("a)", deepest)
        // CHANGE:
        // IEEEtran sets the whole run-in heading in italics, number included
        emph(numbering("1)", deepest))
        h(0.5em, weak: true)
      }
      _#(it.body):_
    ]
  }

  // Style bibliography.
  show std.bibliography: set text(8pt)
  show std.bibliography: set block(spacing: 0.5em)
  // ORIGINALLY:
  // set std.bibliography(title: text(10pt)[References], style: "ieee")
  // CHANGE:
  set std.bibliography(title: text(10pt)[#bib-name], style: "ieee")

  // Display the paper's title and authors at the top of the page,
  // spanning all columns (hence floating at the scope of the
  // columns' parent, which is the page).
  place(
    top + center,
    float: true,
    scope: "parent",
    clearance: 30pt,
    {
      show std.title: set align(center)
      show std.title: set par(leading: 0.5em)
      show std.title: set text(size: 24pt, weight: "regular")
      show std.title: set block(below: 8.35mm)
      std.title()

      // Display the authors list.
      set par(leading: 0.6em)
      for i in range(calc.ceil(authors.len() / 3)) {
        let end = calc.min((i + 1) * 3, authors.len())
        let is-last = authors.len() == end
        let slice = authors.slice(i * 3, end)
        grid(
          columns: slice.len() * (1fr,),
          gutter: 12pt,
          ..slice.map(author => align(center, {
            text(size: 11pt, author.name)
            if "department" in author [
              \ #emph(author.department)
            ]
            if "organization" in author [
              \ #emph(author.organization)
            ]
            if "location" in author [
              \ #author.location
            ]
            if "email" in author {
              if type(author.email) == str [
                \ #link("mailto:" + author.email)
              ] else [
                \ #author.email
              ]
            }
            // CHANGE: ORCID iD as a string links to orcid.org (typst/templates#75)
            if "orcid" in author {
              if type(author.orcid) == str [
                \ #link("https://orcid.org/" + author.orcid, author.orcid)
              ] else [
                \ #author.orcid
              ]
            }
          }))
        )

        if not is-last {
          v(16pt, weak: true)
        }
      }
    }
  )

  // Configure paragraph properties.
  // ORIGINALLY:
  // set par(justify: true, first-line-indent: (amount: 1em, all: true), spacing: 0.5em, leading: 0.5em)
  // CHANGE:
  // IEEEtran sets 10pt text on a 12 TeX pt (11.955pt) baseline. With a cap
  // height of 6.62pt that needs a leading of 5.335pt, so a column holds 56
  // lines like in LaTeX instead of 57.
  set par(justify: true, first-line-indent: (amount: 1em, all: true), spacing: 0.5335em, leading: 0.5335em)

  // CHANGE: front matter starts here (see underline-links-from)
  show link: underline-links-from(2)

  // CHANGE:
  // IEEEtran's \thanks: an unmarked \footnotesize note (8pt on a 9 TeX pt
  // baseline, so a leading of 0.459em) with a 1em indent and no rule, at the
  // bottom of the first column (typst/templates#90).
  if thanks != none {
    place(bottom, float: true, clearance: 12pt, {
      set text(8pt)
      set par(leading: 0.459em, spacing: 0.459em)
      // the parbreak makes it a paragraph, so the 1em indent applies
      thanks
      parbreak()
    })
  }

  // CHANGE:
  // IEEEtran's \IEEEpubid: \footnotesize (8pt), centered, with its baseline
  // on the bottom of the text block. Like \IEEEpubidadjcol, both columns of
  // the first page end 1.3 baselines (15.54pt) higher: the 5.296pt cap height
  // of the line plus a clearance of 10.244pt (typst/templates#88).
  if pubid != none {
    place(bottom + center, float: true, scope: "parent", clearance: 10.244pt, text(8pt, pubid))
  }

  // Display abstract and index terms.
  if abstract != none {
    // ORIGINALLY:
    // set par(spacing: 0.45em, leading: 0.45em)
    // CHANGE:
    // IEEEtran sets the abstract in \small: 9pt on a 10 TeX pt (9.963pt)
    // baseline. The abstract is bold, and bold TeX Gyre Termes has a cap
    // height of 6.084pt at 9pt, so the leading is 3.879pt.
    set par(spacing: 0.431em, leading: 0.431em)
    set text(9pt, weight: 700, spacing: 150%)

    // ORIGINALLY:
    // [_Abstract_---#h(weak: true, 0pt)#abstract]
    // CHANGE: label resolved above from abstract-name, abstract-name-slovak and lang
    [#emph(abstract-name)---#h(weak: true, 0pt)#abstract]

    // CHANGE: a single term may be given as a string or content (typst/templates#65)
    let index-terms = if type(index-terms) == array { index-terms } else { (index-terms,) }
    if index-terms != () {
      parbreak()
      // ORIGINALLY:
      // [_Index Terms_---#h(weak: true, 0pt)#index-terms.join[, ]]
      // CHANGE: label resolved above from index-terms-name, index-terms-name-slovak and lang
      [#emph(index-terms-name)---#h(weak: true, 0pt)#index-terms.join[, ]]
    }
    v(2pt)
  }

  // CHANGE: body starts here (see underline-links-from)
  show link: underline-links-from(1)

  // Display the paper's contents.
  body

  // Display bibliography.
  bibliography
}