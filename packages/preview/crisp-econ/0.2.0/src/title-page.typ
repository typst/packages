#let present(value) = (
  value != none
    and value != []
    and (
      type(value) != str or value.trim() != ""
    )
)

#let items(value) = {
  let values = if type(value) == array { value } else { (value,) }
  values.filter(present)
}

#let plain-name(value) = {
  if type(value) == str {
    value
  } else if type(value) == content {
    if value.func() == [ ].func() or value.func() == linebreak {
      " "
    } else if value.has("text") {
      value.text
    } else if value.has("body") {
      plain-name(value.body)
    } else if value.has("children") {
      value.children.map(plain-name).join("")
    } else {
      ""
    }
  } else {
    ""
  }
}

#let normalize-authors(authors) = {
  items(authors)
    .map(author => {
      if type(author) != dictionary {
        author = (name: author)
      }
      let affiliations = author.at("affiliations", default: author.at("affiliation", default: ()))
      (
        name: author.at("name", default: none),
        affiliations: items(affiliations)
          .map(aff => {
            if type(aff) == dictionary {
              items((aff.at("department", default: none), aff.at("name", default: none))).join([, ])
            } else {
              aff
            }
          })
          .filter(present),
        note: author.at("note", default: author.at("acknowledgements", default: none)),
      )
    })
    .filter(author => present(author.name))
}

#let author-grid(authors, vertical: false) = {
  let remaining = authors
  while remaining.len() > 0 {
    // Split the last four names evenly instead of leaving one on its own.
    let n = if vertical {
      1
    } else if remaining.len() == 4 {
      2
    } else {
      calc.min(3, remaining.len())
    }
    let row = remaining.slice(0, n)
    remaining = remaining.slice(n)
    grid(
      columns: (1fr,) * n,
      column-gutter: 1.2em,
      align: center + top,
      ..row.map(author => {
        set par(leading: 0.42em)
        text(size: 1.16em)[#author.name#if present(author.note) { footnote(author.note) }]
        if author.affiliations.len() > 0 {
          v(0.45em)
          text(size: 0.96em)[#author.affiliations.join(linebreak())]
        }
      }),
    )
    if remaining.len() > 0 { v(1.4em) }
  }
}

// Center long titles in the narrowest column that preserves their line count.
#let balanced-title(body) = layout(area => {
  let width = area.width
  let height = measure(body, width: width).height
  if measure(body).width > width {
    for ratio in (55%, 62%, 69%, 76%, 83%, 90%, 97%) {
      if measure(body, width: ratio * width).height <= height {
        width *= ratio
        break
      }
    }
  }
  align(center, block(width: width, align(center, body)))
})

#let front-matter(
  title,
  title-footnote,
  authors,
  author-format,
  date,
  date-prefix,
  article-url,
  article-url-label,
  abstract,
  keywords,
  jel-codes,
  separate: true,
  abstract-leading: 0.81em,
) = {
  let keywords = items(keywords)
  let codes = items(jel-codes)
  let compact = authors.len() >= 5 or (author-format == "vertical" and authors.len() >= 3)
  set par(first-line-indent: 0pt, justify: false, leading: 0.55em, spacing: 0.55em)
  set footnote(numbering: "*")
  if separate { v(0.2fr) }
  if present(title) {
    block(
      width: 100%,
      above: 0pt,
      below: 0pt,
      inset: (
        top: if separate { 1em } else { 0pt },
        x: if separate and not compact { 4% } else { 0pt },
      ),
      {
        set text(size: if separate and not compact { 2em } else { 1.6em }, hyphenate: false)
        set par(leading: 0.48em, linebreaks: "optimized")
        balanced-title[#title#if present(title-footnote) { footnote(title-footnote) }]
      },
    )
  }
  if authors.len() > 0 {
    block(
      width: 100%,
      above: if compact { 1.4em } else { 2.4em },
      below: 0pt,
      author-grid(authors, vertical: author-format == "vertical"),
    )
  }
  let date = if date == auto { datetime.today() } else { date }
  if type(date) == datetime { date = date.display("[month repr:long] [day padding:none], [year]") }
  let details = ()
  if present(date) { details.push([#date-prefix#date]) }
  if present(article-url) { details.push(link(article-url, article-url-label)) }
  if details.len() > 0 {
    block(
      width: 100%,
      above: if compact { 1em } else { 1.8em },
      below: 0pt,
      align(center, details.join([#h(0.6em)·#h(0.6em)])),
    )
  }
  if present(abstract) or keywords.len() > 0 or codes.len() > 0 {
    if separate { v(0.25fr) }
    block(
      width: 100%,
      above: 1.7em,
      below: 0pt,
      inset: (x: if separate and not compact { 3em } else { 0pt }),
      {
        if present(abstract) {
          block(
            width: 100%,
            above: 0pt,
            below: 0.9em,
            sticky: true,
            align(center, text(weight: "bold")[Abstract]),
          )
          par(justify: true, leading: if compact { 0.56em } else { abstract-leading }, abstract)
        }
        if keywords.len() > 0 or codes.len() > 0 {
          block(above: 1.5em, below: 0pt, breakable: false, {
            if keywords.len() > 0 { par[_Keywords:_ #keywords.join([, ])] }
            if codes.len() > 0 { par[_JEL codes:_ #codes.join([, ])] }
          })
        }
      },
    )
  }
  if separate { v(1fr) }
}
