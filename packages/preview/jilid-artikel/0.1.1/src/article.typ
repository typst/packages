#import "validate.typ": check-authors, check-group

/// Check the options that every journal shares and fill in defaults.
///
/// - labels (dictionary): Journal wording for each language.
/// - lang (str): Article language.
/// - authors (array, dictionary): Authors as written by a user.
/// - issue (dictionary): Issue details.
/// - dates (dictionary): Editorial dates.
/// - fonts (dictionary): Font overrides.
/// - default-fonts (dictionary): Journal fonts.
/// -> dictionary
#let prepare(
  labels: (:),
  lang: "id",
  authors: (),
  issue: (:),
  dates: (:),
  fonts: (:),
  default-fonts: (:),
) = {
  assert(
    lang in labels,
    message: "jilid-artikel: `lang` must be \"id\" or \"en\"",
  )
  let authors = check-authors(authors)
  let places(author) = if type(author.affiliation) == array {
    author.affiliation
  } else { (author.affiliation,) }
  let affiliations = authors.map(places).flatten().dedup()
  let words = labels.at(lang)
  let dates = check-group("dates", dates, (
    received: none,
    revised: none,
    accepted: none,
    published: none,
  ))
  (
    words: words,
    authors: authors.map(author => (
      author
        + (
          marks: places(author).map(p => {
            affiliations.position(a => a == p) + 1
          }),
        )
    )),
    affiliations: affiliations,
    contact: authors.position(author => "email" in author),
    issue: check-group("issue", issue, (
      volume: none,
      number: none,
      date: none,
      first-page: 1,
      doi: none,
    )),
    // each journal prints only dates that its labels name.
    dates: dates
      .pairs()
      .filter(((key, date)) => date != none and key in words),
    fonts: check-group("fonts", fonts, default-fonts),
  )
}

/// Join author names with their affiliation marks.
///
/// - article (dictionary): Result of `prepare`.
/// - numbering-style (str): Numbering for marks, such as `"1"` or `"a"`.
/// - star (none, str): Text that marks the contact, such as `"*"`.
/// -> content
#let author-line(article, numbering-style: "1", star: none) = {
  article
    .authors
    .enumerate()
    .map(((i, author)) => {
      let marks = author.marks.map(n => numbering(numbering-style, n))
      let mark = marks.join(",")
      if i == article.contact { mark += star }
      [#author.name#super(mark)]
    })
    .join[, ]
}

/// List each affiliation on its own line after its mark.
///
/// - article (dictionary): Result of `prepare`.
/// - numbering-style (str): Numbering for marks, such as `"1"` or `"a"`.
/// -> content
#let affiliation-lines(article, numbering-style: "1") = {
  article
    .affiliations
    .enumerate(start: 1)
    .map(((i, place)) => {
      [#super(numbering(numbering-style, i)) #place]
    })
    .join(linebreak())
}

/// Pick one language from a value that may hold several.
///
/// - value (any): A plain value, or a dictionary with `id` and `en`.
/// - lang (str): Language to pick.
/// -> any
#let in-language(value, lang) = {
  if type(value) != dictionary { return value }
  assert(
    lang in value,
    message: "jilid-artikel: `abstract` and `keywords` need `"
      + lang
      + "`",
  )
  value.at(lang)
}

/// Print closing sections, references and an appendix under their headings.
///
/// - words (dictionary): Journal wording in one language.
/// - sections (dictionary): Content for each closing section, or `none`.
/// - bibliography (none, content): References.
/// - appendix (none, content): Content after all references.
/// -> content
#let closing(words, sections, bibliography, appendix) = {
  set heading(numbering: none)
  for (key, section) in sections {
    if section != none {
      heading(words.at(key))
      section
    }
  }
  if bibliography != none {
    heading(words.references)
    bibliography
  }
  if appendix != none {
    heading(words.appendix)
    appendix
  }
}

/// Draw rules above and below a header row and under the last row.
///
/// - body (content): Document to style.
/// -> content
#let header-rule-tables(body) = {
  set table(
    stroke: (_, y) => if y == 0 { (y: 0.5pt) },
    inset: (x: 4pt, y: 3pt),
  )
  show table: it => block(stroke: (bottom: 0.5pt), it)
  body
}

/// Convert a distance between two baselines into Typst spacing.
///
/// Typst measures spacing from one baseline to a cap height.
///
/// - distance (length): Distance between baselines.
/// - size (length): Text size of the lower line.
/// -> length
#let below-baseline(distance, size) = distance - 0.66 * size

/// Print a caption's label and number, or nothing for an unnumbered figure.
///
/// - caption (content): Caption element from a show rule.
/// - end (content): Text between number and caption.
/// -> none | content
#let caption-label(caption, end) = {
  if caption.numbering != none [
    #caption.supplement
    #context caption.counter.display(caption.numbering)#end
  ]
}
