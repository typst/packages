// Everything above the first section: title, authors, date, abstract, keywords.
//
// The distances come from `\@maketitle` in arxiv.sty.

#import "checks.typ": expect
#import "orcid.typ": orcid-link

#let author-keys = ("name", "affiliation", "email", "orcid", "note")

/// Wrap a lone value in an array, so that `("a")` works like `("a",)`.
#let as-array(value) = if value == none {
  ()
} else if type(value) == array {
  value
} else {
  (value,)
}

/// Check the author dictionaries and fill in the missing keys.
#let normalize-authors(authors) = as-array(authors).map(author => {
  assert(
    type(author) == dictionary
      and type(author.at("name", default: none)) == str,
    message: "arxiv: every author must be a dictionary with a string `name`, got "
      + repr(author),
  )
  for key in author.keys() {
    assert(
      key in author-keys,
      message: "arxiv: unknown key `"
        + key
        + "` for author "
        + author.name
        + ", expected one of "
        + author-keys.join(", "),
    )
  }
  expect("email", author.at("email", default: none), str, none)
  (
    name: author.name,
    affiliation: as-array(author.at("affiliation", default: none)),
    email: author.at("email", default: none),
    orcid: author.at("orcid", default: none),
    notes: as-array(author.at("note", default: none)),
  )
})

#let email-link(email) = link("mailto:" + email, raw(email))

/// Footnote marks for the notes of one author. Notes with the same content
/// share one footnote; `notes` lists the distinct ones in order.
#let note-marks(authors, index) = {
  let seen = authors.slice(0, index).map(a => a.notes).flatten()
  for note in authors.at(index).notes {
    let distinct = seen.dedup()
    let position = distinct.position(n => n == note)
    if position == none {
      position = distinct.len()
      [#footnote(note)#label("arxiv-note-" + str(position))]
    } else {
      footnote(label("arxiv-note-" + str(position)))
    }
    seen.push(note)
  }
}

#let author-name(author) = {
  let name = strong(author.name)
  if author.orcid == none { name } else { orcid-link(author.orcid, name) }
}

/// Lay out `items` in centered rows, as many per row as fit, with the free
/// space of a row split evenly around them. This is `\hfil` between tabulars.
#let centered-rows(items, min-gap: 1.5em, row-gap: 15pt) = layout(size => {
  let gap = min-gap.to-absolute()
  let rows = ((),)
  let used = 0pt
  for item in items {
    let width = calc.min(measure(item).width, size.width)
    if rows.last().len() > 0 and used + gap + width > size.width {
      rows.push(())
      used = 0pt
    }
    if rows.last().len() > 0 { used += gap }
    used += width
    rows.last().push((item, width))
  }
  for (i, row) in rows.enumerate() {
    block(
      above: if i == 0 { 0pt } else { row-gap },
      breakable: false,
      below: 0pt,
      grid(
        columns: (1fr, ..row.map(((_, width)) => (width, 1fr)).flatten()),
        align: center + top,
        none, ..row.map(((item, _)) => (item, none)).flatten(),
      ),
    )
  }
})

/// One block per author, with the affiliation under the name.
#let author-blocks(authors) = centered-rows(
  authors
    .enumerate()
    .map(((i, author)) => {
      let lines = (author-name(author) + note-marks(authors, i),)
      lines += author.affiliation
      if author.email != none { lines.push(email-link(author.email)) }
      lines.join(linebreak())
    }),
)

/// All names together, with numbers that refer to a list of affiliations.
#let author-list(authors, affiliations) = {
  let used = authors.map(a => a.affiliation).flatten().dedup()
  for key in used {
    assert(
      type(key) == str and key in affiliations,
      message: "arxiv: unknown affiliation "
        + repr(key)
        + ", expected one of "
        + affiliations.keys().join(", "),
    )
  }
  for key in affiliations.keys() {
    assert(
      key in used,
      message: "arxiv: no author has the affiliation `" + key + "`",
    )
  }

  let names = authors
    .enumerate()
    .map(((i, author)) => {
      let numbers = author.affiliation.map(key => str(
        used.position(k => k == key) + 1,
      ))
      if numbers.len() > 0 and author.notes.len() > 0 { numbers.push("") }
      box({
        author-name(author)
        if numbers.len() > 0 { super(numbers.join(",")) }
        note-marks(authors, i)
      })
    })
  block(below: 13pt, names.join(h(2em, weak: true) + sym.zws))

  for (i, key) in used.enumerate() {
    block(spacing: 4pt, super(str(i + 1)) + affiliations.at(key))
  }

  let emails = authors.map(a => a.email).filter(e => e != none)
  if emails.len() > 0 {
    block(above: 9pt, emails.map(e => box(email-link(e))).join([, ]))
  }
}

#let show-date(date) = {
  if date == auto { date = datetime.today() }
  if type(date) == datetime {
    date.display("[month repr:long] [day padding:none], [year]")
  } else {
    date
  }
}

/// A run-in line such as "*Keywords* a · b · c".
#let labelled-line(name, items) = {
  strong(emph(name))
  h(0.75em)
  items.join([ #sym.dot.c ])
}

#let front-matter(
  title: none,
  notice: none,
  authors: (),
  affiliations: (:),
  date: auto,
  abstract: none,
  keywords: (),
  classification: (:),
  body-style: it => it,
) = {
  // Notes on the title and the authors use symbols, and numbers start after.
  set footnote(numbering: "*")

  // Distance to body text that follows without a heading. Whatever else can
  // follow asks for more than this, and the larger distance wins.
  let gap-below = 15pt

  // Title between two heavy rules.
  if title != none {
    show std.title: set text(17pt, weight: "regular", hyphenate: false)
    show std.title: set par(leading: 0.48em, justify: false)
    show std.title: set align(center)
    show std.title: set block(above: 18pt, below: 18pt)
    let rule = block(spacing: 0pt, line(length: 100%, stroke: 2pt))
    v(7.2pt)
    rule
    std.title(smallcaps(title))
    rule
  }

  {
    set align(center)
    set par(justify: false)
    if notice != none {
      block(above: 13pt, below: gap-below, smallcaps(notice))
    }
    if authors.len() > 0 or affiliations.len() > 0 {
      let names = if affiliations.len() > 0 {
        author-list(authors, affiliations)
      } else {
        author-blocks(authors)
      }
      block(above: 25pt, below: gap-below, width: 100%, names)
    }
    if date != none {
      block(above: 29pt, below: gap-below, show-date(date))
    }
  }
  counter(footnote).update(0)
  set footnote(numbering: "1")

  if abstract != none {
    show heading: it => block(
      above: 21pt,
      below: 15.6pt,
      width: 100%,
      align(center, text(12pt, smallcaps(it.body))),
    )
    heading(level: 1, numbering: none, outlined: false)[Abstract]
    block(width: 100%, inset: (x: 36pt), below: gap-below, body-style(abstract))
  }

  let lines = ()
  if keywords.len() > 0 { lines.push(labelled-line([Keywords], keywords)) }
  for (name, codes) in classification {
    lines.push(labelled-line(name, as-array(codes)))
  }
  if lines.len() > 0 {
    block(above: 18pt, below: gap-below, lines.join(parbreak()))
  }
}
