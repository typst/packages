//
// CogSci Proceedings Template
// Style file for the Annual Meeting of the Cognitive Science Society
//

// LaTeX lengths are TeX points (1/72.27 in); Typst's `pt` is the PostScript point (1/72 in).
#let tex-pt = 1in / 72.27

// Text edges (em), the same for every line of a paragraph, so a bold word does not make its line
// taller. The top is the height pdfTeX gives capitals and ascenders in the newtx fonts of the LaTeX
// class (ntx-Regular-tlf-t1.tfm 0.676, ntx-Bold-tlf-t1.tfm 0.6885): with \topskip at 0.01pt, LaTeX
// puts the first baseline of a page, column or titlebox that far below its top. All-bold blocks
// (title, author line, headings) use the bold top. The bottom is TeX Gyre Termes' descender
// (OS/2 sTypoDescender -217).
#let edges = (top: 0.676, bold-top: 0.6885, bottom: 0.217)

// Typst `leading` for LaTeX's `\@setfontsize{size}{baselineskip}` (same argument order): `leading` is
// the space between one line's bottom edge and the next line's top edge, so with explicit edges the
// baseline-to-baseline distance is `baseline` for lines without taller inline content.
#let calc-leading(size, baseline, top: edges.top) = baseline - (top + edges.bottom) * size

// Block spacing that puts the baseline of a line of size `lower` exactly `baseline` below the
// baseline of a line of size `upper` (LaTeX: a vertical skip plus the lower line's baselineskip).
#let baseline-gap(baseline, upper, lower, lower-top: edges.top) = (
  baseline - edges.bottom * upper - lower-top * lower
)

// Internal: the text of content (text, spaces, line breaks, and smart quotes), collected through
// sequences and the `body`/`child` of wrapping and styled elements; other content contributes nothing.
#let _text-of(c) = {
  if type(c) == str { return c }
  if type(c) != content { return "" }
  if c.has("text") { return c.text }
  let f = c.func()
  if f in ([ ].func(), linebreak) { return " " }
  if f == smartquote { return if c.at("double", default: true) { "\"" } else { "'" } }
  if c.has("children") { return c.children.map(_text-of).sum(default: "") }
  if c.has("body") { return _text-of(c.body) }
  if c.has("child") { return _text-of(c.child) }
  ""
}

// Internal: content as plain text for PDF metadata (`document.author` takes only strings), with each
// whitespace run, non-breaking spaces included, collapsed to one space and the ends trimmed.
#let _plain-text(c) = _text-of(c).replace(regex("\s+"), " ").trim()

// Internal: the names `format-authors` attaches to its output (a `metadata` element labeled
// `<cogsci-author-names>`), found through sequences and the `body`/`child` of wrapping elements;
// `none` for any other content.
#let _author-names(c) = {
  if type(c) != content { return none }
  if c.func() == metadata and c.has("label") and c.label == <cogsci-author-names> { return c.value }
  let kids = if c.has("children") { c.children } else if c.has("body") { (c.body,) } else if c.has("child") {
    (c.child,)
  } else { () }
  for kid in kids {
    let names = _author-names(kid)
    if names != none { return names }
  }
  none
}


/// Formats author and affiliation information according to CogSci conference style.
///
/// Authors appear on a single line in 11pt bold, centered, joined with commas
/// and ampersand. Optional superscript numbers (not bold) link authors to affiliations.
/// Affiliations appear below in 10pt regular font.
///
/// The result also carries the authors' names as plain text: passed to `cogsci()` as
/// `author-info`, they become the PDF author metadata (custom `author-info` content sets none).
///
/// Accepts multiple input patterns:
///
/// #example(```
/// // Named parameters with full dictionary structure
/// #format-authors(
///   authors: (
///     (name: [Author One], email: "a1@ua.edu", super: [1]),
///     (name: [Author Two], super: [2]),
///   ),
///   affiliations: (
///     (super: [1], affil: [Department A]),
///     (super: [2], affil: [Department B]),
///   ),
/// )
/// ```)
///
/// #example(```
/// // Positional arguments with tuple affiliations
/// #format-authors(
///   (
///     (name: [Author One], email: "a1@ua.edu", super: [1]),
///     (name: [Author Two], super: [2]),
///   ),
///   (
///     ([1], [Department A]),
///     ([2], [Department B]),
///   ),
/// )
/// ```)
///
/// #example(```
/// // Single shared affiliation (simplest form)
/// #format-authors(
///   (
///     (name: [Author One], email: "a1@ua.edu"),
///     (name: [Author Two]),
///   ),
///   [Department A],
/// )
/// ```)
///
/// Each author dictionary must contain:
/// - `name` (content): Author's full name (required)
/// - `email` (str): Email address (optional)
/// - `super` (content): Superscript linking to affiliation (optional)
///
/// Affiliations can be:
/// - Array of dictionaries: `((super: [1], affil: [Dept A]), ...)`
/// - Array of tuples: `(([1], [Dept A]), ...)`
/// - Single content: `[Shared Department]`
///
/// - authors (array): Array of author dictionaries, or first positional argument
/// - affiliations (array, content): Affiliation data, or second positional argument
/// -> content, none
#let format-authors(..args, authors: none, affiliations: none) = {
  // Internal: Normalizes heterogeneous author/affiliation input formats.
  //
  // Parameters:
  //   authors (array, none): Array of author dicts, or first positional arg
  //   affiliations (array, content, str, none): Affiliation data, or second positional arg
  //
  // Returns (dictionary):
  //   authors (array): ((name: content, email: str|none, super: content), ...)
  //   affiliations (array): ((super: content, affil: content), ...)
  let authors-structure-input(
    authors: none,
    affiliations: none,
    ..args,
  ) = {
    // Resolve authors and affiliations from either named or positional args
    let resolved-authors = if authors != none { authors } else { args.pos().at(0, default: ()) }
    let resolved-affiliations = if affiliations != none { affiliations } else { args.pos().at(1, default: ()) }

    // Validate resolved-authors is an array
    if resolved-authors != () {
      assert(
        type(resolved-authors) == array,
        message: "format-authors: 'authors' must be an array, got " + str(type(resolved-authors)),
      )
    }

    // Normalize affiliations to standard format
    let normalize-affiliations(affils) = {
      // Case: Empty/none
      if affils == none or affils == () {
        return ()
      }

      // Case: Single content value (one shared affiliation)
      if type(affils) == content {
        return ((super: [], affil: affils),)
      }

      // Case: Single string value
      if type(affils) == str {
        return ((super: [], affil: [#affils]),)
      }

      // Case: Array of affiliations
      if type(affils) == array {
        return affils
          .enumerate()
          .map(((idx, a)) => {
            // Already in dict format with affil key
            if type(a) == dictionary and "affil" in a {
              (
                super: a.at("super", default: []),
                affil: a.affil,
              )
            } // Tuple format: (super, affil)
            else if type(a) == array and a.len() >= 2 {
              (
                super: a.at(0),
                affil: a.at(1),
              )
            } // Single-element tuple: (affil,) - no super
            else if type(a) == array and a.len() == 1 {
              (super: [], affil: a.at(0))
            } // Single content in array (no super)
            else if type(a) == content {
              (super: [], affil: a)
            } // Single string in array
            else if type(a) == str {
              (super: [], affil: [#a])
            } else {
              panic(
                "format-authors: affiliation at index "
                  + str(idx)
                  + " has invalid type: "
                  + str(type(a))
                  + ". Expected dictionary with 'affil' key, array (super, affil), or content.",
              )
            }
          })
      }

      panic(
        "format-authors: 'affiliations' has invalid type: "
          + str(type(affils))
          + ". Expected array, content, or string.",
      )
    }

    // Normalize authors to standard format
    let normalize-authors(auths) = {
      if auths == () or auths == none {
        return ()
      }

      auths
        .enumerate()
        .map(((idx, a)) => {
          // Validate author entry is a dictionary
          assert(
            type(a) == dictionary,
            message: "format-authors: author at index " + str(idx) + " must be a dictionary, got " + str(type(a)),
          )
          assert(
            "name" in a,
            message: "format-authors: author at index " + str(idx) + " must have a 'name' key",
          )

          let name = a.name
          let email = a.at("email", default: none)

          // Normalize super: treat none and [] as equivalent (no superscript)
          let super-val = a.at("super", default: [])
          if super-val == none {
            super-val = []
          }

          (
            name: name,
            email: email,
            super: super-val,
          )
        })
    }

    // Process affiliations first
    let normalized-affiliations = normalize-affiliations(resolved-affiliations)

    // Process authors
    let normalized-authors = normalize-authors(resolved-authors)

    // Return standardized structure
    (
      authors: normalized-authors,
      affiliations: normalized-affiliations,
    )
  }

  // Use authors-structure-input to normalize all input formats
  let data = authors-structure-input(..args, authors: authors, affiliations: affiliations)
  let author-list = data.authors
  let affil-list = data.affiliations

  if author-list.len() == 0 {
    return none
  }

  // Helper to check if super is "empty" (none or empty content)
  let is-empty-super(s) = s == none or s == []

  // Each author entry (name, email, superscript) is one unbreakable box, so the author line breaks
  // only between entries (after "," or "&"). Names and separators are bold; the marks are not
  // (authblk's `\textsuperscript{\normalfont …}`), so they stay outside `strong`.
  let author-entries = author-list.map(entry => {
    let email = if entry.email != none [ (#entry.email)]
    let mark = if not is-empty-super(entry.super) { super(entry.super) }
    box[#strong[#entry.name#email]#mark]
  })
  let comma = text(weight: "bold")[, ]
  let ampersand = text(weight: "bold")[~& ]

  // Join authors with comma/ampersand, binding & to second-to-last author
  // Pattern: "A", "A & B", "A, B & C", "A, B, C & D"
  let authors-line = if author-entries.len() == 0 {
    []
  } else if author-entries.len() == 1 {
    author-entries.at(0)
  } else if author-entries.len() == 2 {
    // "A &" + " " + "B"
    author-entries.at(0) + ampersand + author-entries.at(1)
  } else {
    // 3+ authors: "A," + " " + "B &" + " " + "C"
    let first-entries = author-entries.slice(0, -2).map(e => e + comma)
    let second-to-last = author-entries.at(-2) + ampersand
    let last = author-entries.last()
    first-entries.join([]) + second-to-last + last
  }

  // Build affiliation lines: superscript label + affiliation text
  let affil-lines = affil-list.map(entry => {
    let has-super = not is-empty-super(entry.super)
    if has-super {
      super[#entry.super~] + entry.affil
    } else {
      entry.affil
    }
  })

  // HTML (and Markdown via typlite): one paragraph, the author line and each affiliation on its own line.
  let semantic = if affil-lines.len() > 0 {
    [#text(size: 11pt, authors-line) \ #affil-lines.join(linebreak())]
  } else {
    text(size: 11pt, authors-line)
  }
  // Print: LaTeX (authblk) sets the authors in \large (11/13) and the affiliations in \normalsize
  // (10/12) directly below, so a wrapped author line is 13 TeX pt below the previous one and the first
  // affiliation 12.
  let author-par = block({
    set par(leading: calc-leading(11pt, 13 * tex-pt, top: edges.bold-top))
    text(size: 11pt, top-edge: edges.bold-top * 1em, authors-line)
  })
  let paged = if affil-lines.len() == 0 { author-par } else {
    block(below: baseline-gap(12 * tex-pt, 11pt, 10pt), author-par)
    block(above: baseline-gap(12 * tex-pt, 11pt, 10pt), {
      set par(leading: calc-leading(10pt, 12 * tex-pt))
      text(size: 10pt, affil-lines.join(linebreak()))
    })
  }
  // The names for the PDF metadata, read by `cogsci()` (outside the `context`, which it cannot inspect).
  let names = author-list.map(entry => _plain-text(entry.name))
  [#metadata(names) <cogsci-author-names>]
  context if target() == "html" { semantic } else { paged }
}


// Internal (HTML/Markdown): whether a `<section role="doc-bibliography">` has the structure Typst
// 0.15.1 gives a bibliography: optional whitespace, at most one leading title heading, then exactly
// one `ul` whose children are all `li` elements with inline-only bodies. The Markdown re-wrap runs
// only when this holds; otherwise the template panics.
#let _block-tags = (
  "address",
  "article",
  "aside",
  "blockquote",
  "details",
  "dialog",
  "dd",
  "div",
  "dl",
  "dt",
  "fieldset",
  "figcaption",
  "figure",
  "footer",
  "form",
  "h1",
  "h2",
  "h3",
  "h4",
  "h5",
  "h6",
  "header",
  "hgroup",
  "hr",
  "li",
  "main",
  "nav",
  "ol",
  "p",
  "pre",
  "section",
  "table",
  "ul",
)

#let _children(c) = if c == none { () } else if c.func() == [].func() { c.children } else { (c,) }

#let _blank(c) = c.func() in ([ ].func(), parbreak, linebreak)

#let _inline-only(c) = {
  if type(c) != content { return true }
  let f = c.func()
  if f in (par, block, list, enum, terms, table, figure, heading) { return false }
  if f == html.elem and c.tag in _block-tags { return false }
  c
    .fields()
    .values()
    .all(v => if type(v) == content { _inline-only(v) } else if type(v) == array {
      v.all(_inline-only)
    } else { true })
}

#let _bibliography-structure-ok(body) = {
  let kids = _children(body).filter(k => not _blank(k))
  if kids.len() > 0 and kids.first().func() == heading { kids = kids.slice(1) }
  if kids.len() != 1 { return false }
  let list = kids.first()
  if list.func() != html.elem or list.tag != "ul" { return false }
  let items = _children(list.at("body", default: none)).filter(k => not _blank(k))
  items.all(item => item.func() == html.elem and item.tag == "li" and _inline-only(item.at("body", default: none)))
}


/// Main CogSci conference template function.
///
/// Applies the CogSci conference paper format to a document: the page layout and margins, the typography, the title (14pt bold, centered), the author block, the abstract (9pt), and the keywords. The layout follows the official LaTeX template.
///
/// ```
/// #show: cogsci.with(
///   title: [Paper Title],
///   author-info: format-authors(
///     authors: ((name: [Author One], email: "a1@ua.edu", super: [1]),),
///     affiliations: ((super: [1], affil: [Department Details]),),
///   ),
///   abstract: [This is the abstract text...],
///   keywords: ("keyword1", "keyword2"),
///   anonymize: false, // the camera-ready version
/// )
///
/// = Introduction
/// Paper content...
/// ```
///
/// ```
/// // Anonymous submission for review (the default)
/// #show: cogsci.with(
///   title: [Paper Title],
///   abstract: [Abstract text...],
///   keywords: ("cognitive science", "research"),
/// )
/// ```
///
/// - title (content, str, none): Paper title, displayed in 14pt bold and centered (also the document title).
/// - author-info (content, none): Pre-formatted author information from the `format-authors()` function, whose authors' names also become the PDF author metadata, or custom content, which sets no PDF author. Ignored if `anonymize` is true (the PDF author is then "Anonymous").
/// - abstract (content, str, none): Paper abstract, displayed in 9pt font under an "Abstract" heading; `none` (the default, e.g. for 2-page short summaries) omits both.
/// - keywords (array): Array of keyword strings to display after the abstract.
/// - anonymize (bool): If true (the default, as in the LaTeX style), displays "Anonymous CogSci submission" instead of author information for blind review submissions. Set it to false for the camera-ready version and for 2-page short summaries, which are never anonymized.
/// - hyphenate (bool): If false, disables automatic hyphenation throughout the document.
/// - paper (str): Paper size, either "us-letter" (default) or "a4". Right and bottom margins are calculated automatically to keep the text area at the required 7 × 9.25 inches.
/// - text-kwargs (dictionary): Additional named arguments to pass to `set text()`.
/// - page-kwargs (dictionary): Additional named arguments to pass to `set page()`. The page geometry is fixed by the template (`paper` chooses the size), so `paper`, `width`, `height`, `flipped`, `margin`, `columns`, `binding`, and a nonzero `bleed` are rejected, as are `numbering`, `number-align`, `footer`, and `footer-descent`, which the template sets.
/// - document-kwargs (dictionary): Additional named arguments to pass to `set document()`; an `author` here replaces the names from `format-authors()` (unless `anonymize` is true).
/// - body (content): The main document content.
///
/// -> content
#let cogsci(
  title: none,
  author-info: none,
  abstract: none,
  keywords: (),
  anonymize: true,
  hyphenate: true,
  paper: "us-letter",
  text-kwargs: (:),
  page-kwargs: (:),
  document-kwargs: (:),
  body,
) = {
  // Runtime type validation for parameters

  assert(
    type(title) in (content, str, type(none)),
    message: "cogsci: title must be content or string, got " + str(type(title)),
  )

  assert(
    type(author-info) in (content, type(none)),
    message: "cogsci: author-info must be content (e.g. the output of the format-authors() helper function), got "
      + str(type(author-info)),
  )

  assert(
    type(abstract) in (content, str, type(none)),
    message: "cogsci: abstract must be content or string, got " + str(type(abstract)),
  )

  assert(
    type(keywords) == array,
    message: "cogsci: keywords must be an array, got " + str(type(keywords)),
  )

  assert(
    type(anonymize) == bool,
    message: "cogsci: anonymize must be a boolean, got " + str(type(anonymize)),
  )

  assert(
    type(hyphenate) == bool,
    message: "cogsci: hyphenate must be a boolean, got " + str(type(hyphenate)),
  )

  assert(
    paper in ("us-letter", "a4"),
    message: "cogsci: paper must be \"us-letter\" or \"a4\", got " + repr(paper),
  )

  // The template guarantees the paper size and the 7 × 9.25 in two-column text area, so page-kwargs
  // may not change the geometry. Other page fields can be overridden, except the numbering and footer
  // fields checked below.
  for key in ("paper", "width", "height", "flipped", "margin", "columns", "binding") {
    if key in page-kwargs {
      panic(
        "cogsci: page-kwargs must not set "
          + key
          + " (the template fixes the page size, margins and columns; choose the paper with `paper`)",
      )
    }
  }
  if page-kwargs.at("bleed", default: 0pt) != 0pt {
    panic("cogsci: page-kwargs must not set a non-zero bleed (the template fixes the exported page size)")
  }
  for key in ("numbering", "number-align", "footer", "footer-descent") {
    assert(not (key in page-kwargs), message: "cogsci: page-kwargs must not set " + key
      + " (the template controls the page footer)")
  }

  let md-export = sys.inputs.at("x-target", default: none) == "md" // set by typlite

  // `mimic-latex` turns on departures from Typst's own behavior whose only purpose is to reproduce
  // LaTeX's rendering where the CogSci format specifies nothing: derived and calibrated spacing, float
  // clearance, the run-in heading gap, and the author-block superscript raise. Each use is commented
  // with its LaTeX value. With `false`, Typst's default applies, or a plain value where Typst has
  // none. Format requirements, semantics, and fixes never depend on it.
  let mimic-latex = true

  // Document metadata. The PDF author is the names `format-authors` supplies (custom `author-info`
  // content supplies none) unless `document-kwargs` sets one; an anonymous submission's author is
  // "Anonymous".
  let adapter-names = _author-names(author-info)
  let doc-specs = (
    author: if adapter-names == none { () } else { adapter-names },
    title: title,
    keywords: keywords,
    ..document-kwargs, // Additional user-specified document settings
  )
  if anonymize {
    doc-specs = doc-specs + (author: "Anonymous")
  }
  // typlite wraps the document in a container, where `set document` is an error ("document set rules
  // are not allowed inside of containers"); the Markdown export has no metadata to set anyway.
  set document(..doc-specs) if not md-export

  // Semantic configuration shared by every target (paged, HTML, Markdown via typlite).
  set text(
    /* Global settings */
    font: (
      "TeX Gyre Termes",
      "Times New Roman",
    ),
    top-edge: edges.top * 1em,
    bottom-edge: -edges.bottom * 1em,
    lang: "en", // ISO 639-1/2/3 language code
    region: "US", // ISO 3166-1 alpha-2 region code
    /* Typography */
    kerning: true,
    ligatures: true,
    discretionary-ligatures: false,
    historical-ligatures: false,
    number-type: "lining",
    slashed-zero: false,
    overhang: false, // Default: true; allows punctuation to hang in the margin for more pleasing edge alignment in justified text. This looks better, but we're disabling it to respect the specified margins exactly.
    /* Body settings */
    size: 10pt,
    /* Draft settings */
    hyphenate: hyphenate,
    /* User overrides */
    ..text-kwargs, // Additional user-specified text settings
  )

  set heading(numbering: none)
  set footnote(numbering: "1")
  set figure(numbering: "1")
  // Display equations are numbered "(1)" at the right margin, like LaTeX's `equation` environment
  // (`\@eqnnum`: `(\theequation)`); a pattern is trimmed in references, so `@label` gives "Equation 1".
  // Set for every target so that references to equations also resolve in HTML and Markdown.
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: top)
  set bibliography(title: "References", style: "apa")

  // Front-matter pieces, defined once.
  let author-block = if anonymize { format-authors(((name: [Anonymous CogSci submission]),)) } else { author-info }
  let abstract-heading = heading(
    level: 1,
    outlined: false,
    numbering: none,
    text("Abstract", size: 10pt, weight: "bold", top-edge: edges.bold-top * 1em), // \normalsize\bfseries
  )
  let keywords-line = if keywords.len() > 0 [#strong[Keywords:] #keywords.join("; ")]

  // Paged output: page geometry, typography and the LaTeX-matched layout.
  let paged-layout(rest) = {
    // Line spacing: `calc-leading` and `baseline-gap` (module level) turn LaTeX's baselineskips and
    // vertical skips, in TeX points, into Typst leading and block spacing, so baselines sit exactly where
    // LaTeX puts them. Font sizes stay in Typst points.

    /* INDENTATION
    __Explicit__
    «Indent the first line of each paragraph by 1/8 inch (except for the first paragraph of a new section). Do not add extra vertical space between paragraphs.»

    __LaTeX__
    \parindent=0.125in
    */
    let indent = 1in / 8

    /* LINE HEIGHT
    __Explicit__
    «Use 10 point Times Roman with 12 point vertical spacing, unless otherwise specified.»

    __LaTeX__
    \renewcommand\normalsize{\@setfontsize\normalsize{10}{12}}
    */
    let line-height = 12pt

    /* PAGE LAYOUT
    __Explicit__
    «The text of the paper should be formatted in two columns with an overall width of 7 inches (17.8 cm) and length of 9.25 inches (23.5 cm), with 0.25 inches between the columns. Leave two line spaces between the last author affiliation and the text of the paper; the text of the paper (starting with the abstract) should begin no less than 2.75 inches below the top of the page. The left margin should be 0.75 inches and the top margin should be 1 inch. *The right and bottom margins will depend on whether you use U.S. letter or A4 paper, so you must be sure to measure the width of the printed text.* Use 10 point Times Roman with 12 point vertical spacing, unless otherwise specified.»

    __LaTeX__
    \setlength\oddsidemargin{-0.25in}
    \setlength\maxdepth{3pt}
    \setlength\textheight{9.25in}
    \addtolength\textheight{-\maxdepth}
    \setlength\textwidth{7in}
    \setlength\columnsep{0.25in}
    \setlength\topmargin{0in}
    \setlength\topskip{0.01pt}
    */

    // Fixed constraints from CogSci spec
    let text-width = 7in // 17.8cm
    let text-height = 9.25in // 23.5cm
    let column-gap = 0.25in
    let left-margin = 0.75in // fixed per spec
    let top-margin = 1in // fixed per spec

    // Paper dimensions lookup table
    // Right and bottom margins are calculated to maintain the required text area
    let paper-dimensions = (
      "us-letter": (width: 8.5in, height: 11in),
      "a4": (width: 210mm, height: 297mm),
    )
    let paper-dims = paper-dimensions.at(paper)
    let right-margin = paper-dims.width - text-width - left-margin
    let bottom-margin = paper-dims.height - text-height - top-margin

    // The complete protected geometry, set explicitly so that page settings inherited from the
    // document (rotation, bleed, sizes, margins, columns) cannot leak through. `background`,
    // `foreground` and `fill` are never set, so inherited ones still apply.
    set page(
      paper: paper,
      flipped: false,
      bleed: 0pt,
      margin: (
        left: left-margin,
        right: right-margin,
        top: top-margin,
        bottom: bottom-margin,
      ),
      header: none,
      footer: none,
      footer-descent: 30 * tex-pt,
      numbering: none,
      number-align: center + bottom,
      columns: 2,
      ..page-kwargs, // Additional user-specified page settings (geometry keys rejected above)
    )
    set columns(gutter: column-gap)

    /* FONTS
    https://www.gust.org.pl/projects/e-foundry/tex-gyre/termes
    4 OTF files: regular, italic, bold and bold italic (ver. 2.004; a flat zip archive, primarily for non-TeXies)

    https://www.gust.org.pl/projects/e-foundry/tg-math/download
    TeX Gyre Termes Math (OTF), version 1.543.
     */

    /* MATH FONT
    __LaTeX__ (cogsci.sty)
    \RequirePackage{newtxtext}
    \RequirePackage{newtxmath}

    newtxtext: Text font based on TeX Gyre Termes (Type 1 format for pdfLaTeX).
    newtxmath: Math font package providing Times-compatible math symbols.
      - Uses Type 1 fonts (.pfb) with TeX font metrics (.tfm) and virtual fonts (.vf)
      - Math italic derived from Times, with custom-tuned metrics
      - Symbols from txfonts with fixes and enhancements
      - Designed specifically for pdfLaTeX (not OpenType)

    __Typst__
    TeX Gyre Termes Math (v1.543): Native OpenType math font with MATH table.
      - Designed for Unicode engines (XeLaTeX/LuaLaTeX/Typst)
      - Basic serif script: TeX Gyre Termes (regular, bold, italic, bold italic)
      - Calligraphic, double-struck, Greek, Hebrew: drawn from scratch
      - Fraktur: from Leipziger Fraktur (Peter Wiegel)
      - Sans-serif: from TeX Gyre Heros
      - Monospaced: from TeX Gyre Cursor
      - Math extension programmed from scratch

    Note: newtxmath (Type 1) and TeX Gyre Termes Math (OpenType) are distinct fonts
    with different metrics and symbol coverage. Both are Times-compatible but not
    identical. Minor visual differences in math rendering may occur.

    New Computer Modern Math: Fallback if TeX Gyre Termes Math unavailable.
      - Typst's embedded default math font
      - Modern OpenType implementation of Computer Modern Math
    */
    show math.equation: set text(font: (
      "TeX Gyre Termes Math",
      "New Computer Modern Math",
    ))

    /* MATH EQUATION SETTINGS
    __LaTeX__
    \abovedisplayskip=7pt plus 2pt minus 5pt
    \belowdisplayskip=\abovedisplayskip
    \abovedisplayshortskip=0pt plus 3pt
    \belowdisplayshortskip=4pt plus 3pt minus 3pt
    Note: These are smaller than LaTeX defaults (12pt), appropriate for two-column format.

    __Typst__
    Typst has no separate short and long display skips; display equations keep Typst's default
    block spacing.
    */

    // Inactive alternative: LaTeX's \abovedisplayskip and \belowdisplayskip as block spacing. It does
    // not reproduce LaTeX's distances: LaTeX puts a display's baseline 7 + 12 TeX pt (skip plus
    // \baselineskip) from the baselines of the lines around it, whatever the equation's height, while
    // Typst's block spacing runs from a text line's bottom edge to the equation's frame, whose height
    // above the baseline depends on the equation.
    // show math.equation.where(block: true): set block(
    //   above: 7 * tex-pt, // \abovedisplayskip=7pt plus 2pt minus 5pt
    //   below: 7 * tex-pt, // \belowdisplayskip=\abovedisplayskip
    // ) if mimic-latex

    /* BODY
    __Explicit__
    «Indent the first line of each paragraph by 1/8 inch (except for the first paragraph of a new section). Do not add extra vertical space between paragraphs.»

    __LaTeX__
    \renewcommand\normalsize{\@setfontsize\normalsize{10}{12}}
    */
    set par(
      /* Global settings */
      justify: true,
      /* Body settings */
      first-line-indent: indent,
      leading: calc-leading(10pt, 12 * tex-pt), // \normalsize 10/12
      spacing: calc-leading(10pt, 12 * tex-pt),
      /* Microtypography */
      linebreaks: "optimized",
      // justification-limits: (
      //   spacing: (min: 95%, max: 140%), // The spacing entry defines how much the width of spaces between words may be adjusted.
      //   tracking: (min: -0.005em, max: 0.015em), // The tracking entry defines how much the spacing between letters may be adjusted.
      // ),
    )

    /* LISTS
    __LaTeX__
    \topsep=4pt plus 1pt minus 2pt
    \partopsep=1pt plus 0.5pt minus 0.5pt
    \itemsep=1pt plus 1pt minus 0.5pt
    \parsep=1pt plus 1pt minus 0.5pt
    \leftmargin=10pt
    \labelsep=5pt
    */

    set list(
      tight: false,
      marker: ([•], [◦], [▪]), // Bullet styles
      indent: indent, // 1/8in matches LaTeX \leftmargin=10pt approximately
      body-indent: 0.5em,
      spacing: baseline-gap(14 * tex-pt, 10pt, 10pt), // depth 1, see below
    )

    set enum(
      tight: false,
      indent: indent,
      body-indent: 0.5em,
      spacing: baseline-gap(14 * tex-pt, 10pt, 10pt),
    )

    // Vertical spacing per nesting depth (\@listi to \@listiii; itemize and enumerate share a depth),
    // baseline to baseline in TeX pt. Items are 12 + \itemsep + \parsep apart, and paragraphs within
    // an item 12 + \parsep. The first item is 12 + \topsep below the preceding line, plus \partopsep
    // at depth 1 or \parsep in a nested list. The line after a list is \topsep + 12 below the list's
    // last line, plus \partopsep at depth 1 or the enclosing item's \parsep in a nested list.
    // Typst fixes a list's item spacing before the list's show rule runs, so each list sets the
    // spacing of the lists nested in it. Typst also uses that spacing between an item's text and its
    // nested list (depth 2: 14, LaTeX 15), and after a nested list it continues with the outer item
    // spacing, 1 less than LaTeX.
    let list-pitch = (
      item: (14, 14, 13),
      par: (13, 13, 12),
      above: (17, 15, 13),
      below: (17, 15, 14),
    )
    let list-depth = state("cogsci-list-depth", 0)
    show selector.or(list, enum): it => {
      list-depth.update(d => d + 1)
      context {
        let k = calc.min(list-depth.get(), 3) - 1
        let gap(pitch) = baseline-gap(pitch * tex-pt, 10pt, 10pt)
        set list(spacing: gap(list-pitch.item.at(calc.min(k + 1, 2))))
        set enum(spacing: gap(list-pitch.item.at(calc.min(k + 1, 2))))
        set par(spacing: gap(list-pitch.par.at(k)))
        set block(above: gap(list-pitch.above.at(k)), below: gap(list-pitch.below.at(k)))
        it
      }
      list-depth.update(d => d - 1)
    }

    /* HEADINGS */

    /* HEADINGS - Level 1
    __Explicit__
    «First level headings should be in 12 point, initial caps, bold and centered. Leave one line space above the heading and 1/4 line space below the heading.»

    __LaTeX__
    \def\section{\@startsection{section}{1}{\z@}%
      {-7pt plus -3pt minus -0pt}%    % beforeskip: 12pt above = 12 - (15 - 10) = 7pt
      {3pt plus 2pt minus 0pt}%       % afterskip:  3pt below  = 3 - (12 - 12) = 3pt
      {\Large\bfseries\centering}}
    \Large = 12pt font, 15pt baselineskip

    Note: LaTeX's @startsection calculates actual space as:
      beforeskip_actual = beforeskip + (heading_baselineskip - body_font_size)
      afterskip_actual = afterskip + (body_baselineskip - heading_font_size)
    */
    // Baselines (TeX pt): 7 + 15 below the previous body line (beforeskip + \Large baselineskip),
    // 15 between wrapped heading lines, 3 + 12 above the next body line (afterskip + body baselineskip).
    show heading.where(level: 1): it => {
      set block(
        above: baseline-gap((7 + 15) * tex-pt, 10pt, 12pt, lower-top: edges.bold-top),
        below: baseline-gap((3 + 12) * tex-pt, 12pt, 10pt),
      )
      set text(size: 12pt, weight: "bold", top-edge: edges.bold-top * 1em)
      set par(leading: calc-leading(12pt, 15 * tex-pt, top: edges.bold-top))
      align(center, it)
    }

    /* HEADINGS - Level 2
    __Explicit__
    «Second level headings should be 11 point, initial caps, bold, and flush left. Leave one line space above the heading and 1/4 line space below the heading.»

    __LaTeX__
    \def\subsection{\@startsection{subsection}{2}{\z@}%
      {-9pt plus -3pt minus -0pt}%    % beforeskip: 12pt above = 12 - (13 - 10) = 9pt
      {2pt plus 2pt minus 0pt}%       % afterskip:  3pt below  = 3 - (12 - 11) = 2pt
      {\large\bfseries\raggedright}}
    \large = 11pt font, 13pt baselineskip
    */
    // Baselines (TeX pt): 9 + 13 below the previous body line, 13 between wrapped heading lines,
    // 2 + 12 above the next body line.
    show heading.where(level: 2): it => {
      set block(
        above: baseline-gap((9 + 13) * tex-pt, 10pt, 11pt, lower-top: edges.bold-top),
        below: baseline-gap((2 + 12) * tex-pt, 11pt, 10pt),
      )
      set text(size: 11pt, weight: "bold", top-edge: edges.bold-top * 1em)
      set par(leading: calc-leading(11pt, 13 * tex-pt, top: edges.bold-top))
      it
    }

    /* HEADINGS - Level 3
    __Explicit__
    «Third level headings should be 10 point, initial caps, bold, and flush left. Leave one line space above the heading, but no space after the heading.»

    __LaTeX__
    \def\subsubsection{\@startsection{subparagraph}{3}{\z@}%
      {-9pt plus -3pt minus -0pt}%    % beforeskip: 12pt above (empirically 9pt fits better)
      {-1em}%                         % afterskip: negative = run-in heading
      {\normalsize\bfseries}}
    \normalsize = 10pt font, 12pt baselineskip
    Negative afterskip means run-in heading (inline with following text)
    */

    // The run-in line's baseline is 9 + 12 TeX pt below the previous body line. TeX makes a line as tall
    // as its tallest glyph, here the bold heading's; a zero-width strut gives that line (only) the bold
    // top, which places it like LaTeX at the top of a column. With `mimic-latex`, the text follows 1em
    // (10 TeX pt) after the heading, LaTeX's `\unskip\hskip 1em`: weak spacing removes the space that
    // follows the heading in the source, so the gap does not stretch with justification.
    show heading.where(level: 3): it => {
      v(baseline-gap((9 + 12) * tex-pt, 10pt, 10pt, lower-top: edges.bold-top), weak: true)
      (
        block(above: 0pt, below: 0pt)
          + box(width: 0pt, height: edges.bold-top * 10pt)
          + text(
            size: 10pt,
            weight: "bold",
            it.body + if mimic-latex { h(10 * tex-pt, weak: true) } else { h(0.5em, weak: false) },
          )
      )
    }

    /* FOOTNOTES
    __Explicit__
    «Indicate footnotes with a number in the text. Place the footnotes in 9 point font at the bottom of the column on which they appear. Precede the footnote block with a horizontal rule.»

    __LaTeX__
    \footnotesep=6.65pt
    \skip\footins=9pt plus 4pt minus 2pt
    \def\footnoterule{\kern-3pt \hrule width 5pc \kern 2.6pt}

    | Parameter       | Value                       | Description                                            |
    |-----------------|-----------------------------|--------------------------------------------------------|
    | \skip\footins   | 9pt                         | Space between body text baseline and footnote rule     |
    | \footnotesep    | 6.65pt                      | Height of strut before first footnote (vertical space) |
    | \footnoterule   | \kern-3pt \hrule \kern2.6pt | Rule + kerns (5pc = 60pt wide rule)                    |
    | \footnotesize   | 9pt font, 10pt baseline     |                                                        |

    With \maxdepth=3pt and footnote descenders ~2.7pt, footnotes positioning is affected.
    */

    // LaTeX: a footnote ends with \@finalstrut, whose depth (\dp\strutbox, 3 TeX pt at \footnotesize)
    // \maxdepth lets hang below the text block. It starts as tall as its mark, which is taller than
    // \footnotesep: TeX's text-style superscript raise (newtxmath sup2, 0.363 × 9) plus the digit
    // height (0.676) at the mark's 6.6 pt. So footnote lines get a 3 TeX pt bottom edge, and
    // - consecutive footnotes are 3 + the mark's top apart;
    // - the rule's middle is 2.6 (\kern) + 0.2 above the first footnote;
    // - the last footnote's baseline is 3 TeX pt above the text-block bottom;
    // - the rule's middle is 9 - 3 + 0.2 (\skip\footins, \kern-3pt) below the descender of the last
    //   text line.
    let footnote-depth = 3 * tex-pt
    let footnote-mark-top = (0.363 * 9 + 0.676 * 6.6) * tex-pt
    let footnote-separator-line = line(length: 60 * tex-pt, stroke: 0.4 * tex-pt) // \hrule width 5pc
    set footnote.entry(
      separator: if mimic-latex {
        footnote-separator-line
        v((2.6 + 0.2) * tex-pt)
      } else {
        footnote-separator-line
      },
      gap: if mimic-latex { footnote-mark-top - edges.top * 9pt } else { 0.5em },
      indent: if mimic-latex { 12.7pt } else { indent },
      clearance: if mimic-latex { (9 - 3 + 0.2) * tex-pt } else { 1em },
    )

    show footnote.entry: it => {
      set text(
        size: 9pt,
        top-edge: edges.top * 1em, // as in the main text
        bottom-edge: -footnote-depth,
      )
      set par(
        first-line-indent: indent,
        hanging-indent: 0pt,
        leading: 10 * tex-pt - edges.top * 9pt - footnote-depth, // \footnotesize 9/10
        spacing: 10 * tex-pt - edges.top * 9pt - footnote-depth,
      )
      it
    }

    /* FLOATS
    __LaTeX__ (cogsci.sty; size10.clo)
    \textfloatsep=12pt plus 2pt minus 4pt      % top/bottom float ↔ text (article: 20pt)
    \dbltextfloatsep=12pt plus 2pt minus 4pt   % two-column float ↔ text (article: 20pt)
    \floatsep=12pt plus 2pt minus 2pt          % float ↔ float
    \dblfloatsep=12pt plus 2pt minus 2pt       % two-column float ↔ float

    __Typst__
    Each float keeps one clearance, used for whatever follows it (another float or the text).
    */
    // The default for every floating `place` (a figure with a `placement`, an author's own float):
    // LaTeX's float skips, which are all one 12pt line.
    set place(clearance: 12 * tex-pt) if mimic-latex

    /* FIGURES AND TABLES
    __Explicit__
    «Number figures sequentially, placing the figure number and caption, in 10 point, after the figure with one line space above the caption and one line space below it»
    «Number tables consecutively. Place the table number and title (in 10 point) above the table with one line space above the caption and one line space below it»

    __LaTeX__ (caption, as cogsci.sty sets it)
    skip=12pt       % between a caption and its figure (above the caption) or table (below it)
    belowskip=0pt   % the caption's outer side, where the float spacing applies
    strut           % each caption line box: 8.4pt above its baseline, 3.6pt below
    */
    show figure.caption: set par(first-line-indent: 0pt)
    // caption's strut: caption lines 8.4 TeX pt above and 3.6 below their baselines, 12 apart.
    show figure.caption: set text(top-edge: 8.4 * tex-pt, bottom-edge: -3.6 * tex-pt) if mimic-latex
    show figure.caption: set par(leading: 0pt) if mimic-latex
    // LaTeX (caption): a caption that fits on one line is centered; a longer one is set as an
    // ordinary paragraph, justified, its last line flush left.
    show figure.caption: it => layout(size => if measure(it).width > size.width { align(start, it) } else { it })
    // The caption skip, from the figure or table to the caption's line box.
    set figure(gap: if mimic-latex { 12 * tex-pt } else { line-height })
    // A figure or table in the text (no placement), as the float package's [H] sets it: \intextsep
    // (12pt) above and below the float. Above, TeX adds \lineskip (1pt) between the previous line
    // and the float, which is taller than a line. The float ends with zero depth, so the next line
    // gets its whole baselineskip after the 12pt: a body line's baseline is 24pt below the float.
    show figure: set block(
      above: if mimic-latex { (12 + 1) * tex-pt } else { line-height },
      below: if mimic-latex { 24 * tex-pt - edges.top * 10pt } else { line-height },
    )

    // Table styling to match LaTeX tabular
    // LaTeX aligns text baseline so ascenders are near the top of cells
    // Typst centers text vertically, so we use asymmetric inset to match LaTeX
    set table.hline(stroke: 0.4 * tex-pt) // \arrayrulewidth=0.4pt
    set table.vline(stroke: 0.4 * tex-pt)

    show table: set table(
      stroke: none,
      gutter: 0em,
      // align: left, // LaTeX default, but intentionally leaving out here
      // A tabular row is a 12 TeX pt strut, 8.4 above and 3.6 below the baseline.
      inset: (top: 8.4 * tex-pt - edges.top * 10pt, bottom: 3.6 * tex-pt - edges.bottom * 10pt, x: indent),
    )

    /* TITLEBOX
    __Explicit__
    «Leave two line spaces between the last author affiliation and the text of the paper; the text of the paper (starting with the abstract) should begin no less than 2.75 inches below the top of the page.»

    __LaTeX__
    \setlength\titlebox{1.75in}       % Minimum height from top margin to body
    \def\@maketitle{%
      ...
      {\LARGE\bfseries \@title \par}  % Title: 14pt font, 17pt baseline
      \vskip 1em                      % Gap after title
      \cogsci@showauthor              % Authors
      \vskip 24pt\relax               % 24pt buffer before body text
    }

    Titlebox grows to fit content; always maintains 24pt buffer before body.
    Body text starts at least 2.75in from top of page (1in margin + 1.75in titlebox).
    */
    /* TITLEBOX STRUCTURE
    LaTeX uses one \centering for the entire titlebox:
      \setbox\@tempboxa=\vbox{%
        \centering              % One centering context for all content
        {\LARGE\bfseries \@title \par}%
        \vskip 1em%
        \cogsci@showauthor      % Inherits centering
        \vskip 24pt\relax       % Buffer before body text (INSIDE measured box)
      }%
      \ifdim\ht\@tempboxa<\titlebox
        \vbox to\titlebox{\unvbox\@tempboxa\vfill}%  % Pad to min height
      \else
        \box\@tempboxa          % Use as-is if content exceeds min height
      \fi

    NOTE: LaTeX measures the box INCLUDING the 24pt buffer, then pads to
    reach min-height if needed. The buffer is always exactly 24pt.

    In Typst, we keep the buffer OUTSIDE the measured content and use clearance
    to handle both the minimum height requirement AND the 24pt buffer:
    - clearance = max(24pt, min-height - content-height)
    - Small content: clearance fills gap to min-height (body at 2.75in from top)
    - Large content: clearance = 24pt (minimum buffer preserved)
    */
    let titlebox-content = align(center)[
      // TITLE
      // LaTeX: {\LARGE\bfseries \@title \par} - 14pt font, 17pt baselineskip
      #if title != none {
        // `std.title` (the `title` parameter shadows the element) tags the title as the document title.
        show std.title: set text(size: 14pt, weight: "bold", top-edge: edges.bold-top * 1em)
        set par(
          leading: calc-leading(14pt, 17 * tex-pt, top: edges.bold-top), // \LARGE 14/17
          spacing: calc-leading(14pt, 17 * tex-pt, top: edges.bold-top),
          justify: true,
        )
        set block(above: 0pt, below: 0pt)
        std.title(title)
      }

      // LaTeX: \vskip 1em (10pt at \normalsize), then the author line's \large baselineskip (13)
      #v(baseline-gap((10 + 13) * tex-pt, 14pt, 11pt, lower-top: edges.bold-top), weak: true)

      // AUTHOR BLOCK
      // LaTeX: \cogsci@showauthor - inherits \centering from titlebox
      #if author-block != none {
        block[
          #set par(justify: false)
          // LaTeX (authblk): marks are `\textsuperscript`, raised by newtxmath's sup2 (0.363 em); Typst
          // takes the raise from the font (0.35 em). The size stays Typst's (0.6 em; LaTeX's script size
          // is 7.3 pt at 10 pt, 8 at 11 pt), which would rewrap a long author line.
          #set super(baseline: -0.363em) if mimic-latex
          #author-block
        ]
      }
    ]

    // Without a width, measure() lays content out at infinite width, which gives the wrong height for
    // wrapped text. The titlebox spans both columns (`scope: "parent"`), so it is measured at the full
    // text width (7in), not the column width that layout() would give.
    // See: https://typst.app/docs/reference/layout/measure/
    context {
      let min-height = 2.75in - 1in // Minimum titlebox height (body starts at 2.75in from page top)
      // LaTeX: \vskip 24pt below the last affiliation line's deepest glyph (TFM depth: 0.2165 em for
      // descenders, 0.0125 em for N, 0 for most capitals); Typst's bottom edge is always the descender.
      // Empirical: calibrated against a LaTeX titlebox whose last affiliation line ends in capitals.
      let buffer = if mimic-latex { 24 * tex-pt - 2.1pt } else { line-height * 2 }

      // Measure with text width constraint (__Explicit__: «The text of the paper should be formatted in two columns with an overall width of 7 inches ...»)
      let content-height = measure(width: 7in, titlebox-content).height

      // clearance handles BOTH the min-height padding AND the 24pt buffer:
      // - If content is small: clearance = min-height - content (ensures body at 2.75in)
      // - If content is large: clearance = buffer (ensures at least 24pt gap)
      let gap-needed = calc.max(buffer, min-height - content-height)

      place(
        top + center,
        scope: "parent",
        float: true,
        clearance: gap-needed,
        block(
          width: 100%,
          height: auto,
          breakable: false,
          clip: false,
          titlebox-content,
        ),
      )
    }

    /* ABSTRACT
    __Explicit__
    «The abstract should be one paragraph, no more than 150 words, indented 1/8 inch on both sides, in 9 point font with single spacing.»

    __Word__
    9pt font with exact 10pt line spacing

    __LaTeX__
    \renewenvironment{abstract}{
      \centerline{\normalsize\bfseries Abstract}
      \vskip 1em
      \begin{list}{}{%
        \setlength{\leftmargin}{0.125in}%
        \setlength{\rightmargin}{0.125in}%
        \setlength{\topsep}{0pt}%
        \setlength{\parsep}{10pt}%
      }\item\relax
      \small
    }{\par\end{list}}

    \small = 9pt font, 10pt baselineskip
    */
    // The next section's baseline is 7 + 15 TeX pt below the abstract's last line.
    block(
      above: 0pt,
      below: baseline-gap((7 + 15) * tex-pt, 9pt, 12pt, lower-top: edges.bold-top),
      inset: 0pt,
      outset: 0pt,
    )[
      #pad(x: indent)[
        #set text(size: 9pt)  // LaTeX \small
        #set par(
          first-line-indent: indent,
          justify: true,
          leading: calc-leading(9pt, 10 * tex-pt), // \small 9/10
          spacing: baseline-gap((10 + 10) * tex-pt, 9pt, 9pt), // \parsep=10pt: one blank line
        )

        /*
        __Explicit__
        «The heading "Abstract" should be 10 point, bold, centered, with one line of space below it. This one-paragraph abstract section is required only for standard proceedings papers. Following the abstract should be a blank line, followed by the header "Keywords:" and a list of descriptive keywords separated by semicolons, all in 9 point font...»

        __Word__
        10pt bold centered heading "Abstract" with 6pt space below

        __LaTeX__
        \centerline{\normalsize\bfseries Abstract}
        \vskip 1em
        */
        #if abstract != none {
          // \vskip 1em (10) + \small baselineskip (10) to the first abstract line
          block(width: 100%, above: 0pt, below: baseline-gap((10 + 10) * tex-pt, 10pt, 9pt))[
            #align(center, abstract-heading)
          ]
          abstract
        }

        #if keywords-line != none {
          block(above: baseline-gap((10 + 10) * tex-pt, 9pt, 9pt), text(size: 9pt, keywords-line)) // \parsep + 10
        }
      ]
    ]

    /* BIBLIOGRAPHY
    __Explicit__
    «Use a first level section heading, "References", as shown below. Use a hanging indent style, with the first line of the reference flush against the left margin and subsequent lines indented by 1/8 inch.»

    __Typst__
    Hanging indent 1/8 in (`indent`). Typst ≤ 0.15.1 ignores `par.hanging-indent` in bibliographies
    (typst/typst#2639, fixed by typst/typst#8712 after 0.15.1), so a fallback rebuilds each entry.
    */
    // Native hanging indent (typst/typst#8712; inert in 0.15.1).
    show bibliography: set par(hanging-indent: indent)
    // Typst ≤ 0.15.1 sizes each entry's block to its content, so justified entries fall short of the
    // measure; full-width blocks fix that.
    show bibliography: set block(width: 100%)
    // Fallback for Typst ≤ 0.15.1, which builds each entry as
    // `block(inset: (<start>: 1.5em), h(-1.5em) + entry)`. Matches that internal representation
    // (LTR `left` only; an RTL override keeps Typst's native 1.5em hang). It is not needed once the
    // compiler floor includes typst/typst#8712.
    show bibliography: it => {
      show block: b => if b.has("inset") and b.inset == (left: 0% + 1.5em) {
        block(inset: (left: indent), h(1.5em - indent) + b.body)
      } else { b }
      it
    }

    /* APA MODIFICATIONS
    __Explicit__
    «Follow the APA Publication Manual for citation format, both within the text and in the reference list, with the following exception: use the same format for unpublished references as for published ones. Alphabetize references by the surnames of the authors, with single author entries preceding multiple author entries. Order references by the same authors by the year of publication, with the earliest first. Include DOIs if available.»
    */

    rest
  }

  // HTML (and Markdown through typlite): semantic structure; drawings become SVG frames.
  let html-layout(rest) = {
    // Stray shapes outside figures: rendered as SVG (inside a frame the target is "paged").
    show selector.or(rect, square, circle, ellipse, line, polygon, curve): it => context {
      if target() == "html" { html.frame(it) } else { it }
    }
    // Typst 0.15.1's HTML export does not emit `figure.alt`. When a figure has a description (its own
    // `alt` or one from `set figure(alt:)`) and its body is not a bare image, the native `<figure>` is
    // kept and its non-caption content becomes a single `role="img"` element around one frame,
    // labeled with the description and placed where the body was. Caption placement, numbering, `id`,
    // references, and paragraph grouping stay as Typst produces them. A bare image gets the
    // description as its alt unless it has its own. Figures without a description, and table and raw
    // figures, stay native.
    show figure: it => context {
      if target() != "html" or it.kind in (table, raw) { return it }
      let alt = it.at("alt", default: figure.alt)
      if alt == none { return it }
      // A styled block: `set image(alt: alt); return it` would discard the set rule.
      if it.body.func() == image {
        return {
          set image(alt: alt)
          it
        }
      }
      show html.elem.where(tag: "figure"): f => {
        if "data-cogsci" in f.attrs { return f } // own output: stop
        let kids = if f.body.has("children") { f.body.children } else { (f.body,) }
        let visual = kids.filter(k => k.func() != figure.caption).join()
        let labelled = html.elem("div", attrs: (role: "img", aria-label: alt), html.frame(visual))
        let out = ()
        let placed = false
        for k in kids {
          if k.func() == figure.caption { out.push(k) } else if not placed {
            out.push(labelled)
            placed = true
          }
        }
        html.elem("figure", attrs: f.attrs + ("data-cogsci": "alt"), out.join())
      }
      it
    }
    // Workarounds for typlite (Myriad-Dreamin/tinymist#2296).
    // Internal links lose their targets in Markdown: keep their text.
    show link: it => if not md-export or type(it.dest) == str { it } else { it.body }
    // typlite rejects `id` on `<li>`, so the bibliography's list becomes `div`s, each entry a `div`
    // (attributes and location kept) wrapping its inline entry in a `p`. Any other bibliography
    // structure panics.
    show html.elem.where(tag: "section"): sec => {
      if not md-export or sec.attrs.at("role", default: none) != "doc-bibliography" { return sec }
      if not _bibliography-structure-ok(sec.body) {
        panic("cogsci: unexpected bibliography HTML structure; cannot prepare it for typlite")
      }
      show html.elem.where(tag: "ul"): e => html.elem("div", attrs: e.at("attrs", default: (:)), e.body)
      show html.elem.where(tag: "li"): e => html.elem(
        "div",
        attrs: e.at("attrs", default: (:)),
        html.elem("p", e.body),
      )
      html.elem("div", attrs: sec.at("attrs", default: (:)), sec.body)
    }
    if title != none { std.title(title) }
    if author-block != none { block(author-block) }
    if abstract != none {
      abstract-heading
      abstract
    }
    if keywords-line != none { par(keywords-line) }
    rest
  }

  show: rest => context if target() == "html" { html-layout(rest) } else { paged-layout(rest) }
  body
}
