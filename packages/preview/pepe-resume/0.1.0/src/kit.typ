#import "@preview/fontawesome:0.6.0": fa-icon
#import "data.typ": *

// Part of a url -> Font Awesome icon. The first match wins; "globe" otherwise.
#let link-icons = (
  "github.com": "github",
  "gitlab": "gitlab",
  "linkedin.com": "linkedin",
  "leetcode.com": "code",
  "drive.google.com": "google-drive",
  "behance.net": "behance",
  "youtu": "youtube",
  "mailto:": "envelope",
  "tel:": "phone",
)

#let entry-mark = metadata("pepe-resume-entry")

#let has-entry(body) = {
  if type(body) != content { false }
  else if body == entry-mark { true }
  else if body.has("children") { body.children.any(has-entry) }
  else if body.has("child") { has-entry(body.child) }
  else { false }
}

/// The parts of a resume, all drawn with the same settings. Returns a dictionary of
/// functions: setup, header, section, entry, school, highlights, bullets, skills, to, links.
/// Lengths and colors may be strings, so settings can be kept in JSON as well.
#let kit(
  // — Links —
  link-style: "labels", // "labels" (underlined words) or "icons" (Font Awesome 7)
  icons: (:), // more icons, e.g. ("kaggle.com": "kaggle")
  underline-links: true,

  // — Page and type —
  paper: "a4",
  margin: (x: 1cm, y: 0.3cm),
  lang: "en",
  font: "Libertinus Serif",
  text-size: 9.6pt,
  name-size: 20pt,
  section-size: 10.5pt,
  entry-size: 10.5pt,
  skill-size: 10pt,
  name-tracking: 2pt,
  section-tracking: 1pt,

  // — Colors —
  text-color: black,
  accent: color.hsl(240deg, 100%, 25%),
  section-color: rgb("#444444"),
  rule-color: black,

  // — Words and marks —
  date-format: "[month repr:short] [year]",
  present: "Present",
  bullet: "•",
  contact-separator: "  |  ",
  contact-per-row: 3,
  highlight-separator: "•",

  // — Spacing. Gaps are added to the normal line distance, so many are negative. —
  leading: 0.65em, // between lines and bullets
  name-gap: 1pt, // above the name
  section-gap: -5pt, // above a section title
  rule-width: 1pt,
  rule-gap: -6pt, // rule to content
  content-inset: 8pt, // left and right of the content
  education-gap: -3pt, // between two schools
  entry-gap: -4pt, // after each entry
  entries-end-gap: 3pt, // after the last entry of a section
  skill-gap: -2.5pt, // between two rows of skills
) = {
  if link-style not in ("labels", "icons") {
    panic("pepe-resume: link-style must be \"labels\" or \"icons\", not \"" + str(link-style) + "\"")
  }
  let use-icons = link-style == "icons"
  let accent = to-color(accent)
  let entry-size = to-length(entry-size)
  let skill-size = to-length(skill-size)
  let margin = if type(margin) == dictionary {
    margin.pairs().map(((side, value)) => (side, to-length(value))).to-dict()
  } else { to-length(margin) }

  // — Links —
  let glyph(item) = {
    let url = item.href
    let hit = (icons + link-icons).pairs().find(((part, _)) => part in url)
    let name = get(item, "icon", default: if hit != none { hit.at(1) } else { "globe" })
    // No height of its own, so switching the style never moves a line.
    box(text(fill: accent, top-edge: "baseline", bottom-edge: "baseline", fa-icon(name)))
  }
  let words(body) = {
    let body = text(fill: accent, weight: "bold", body)
    if underline-links { underline(offset: 2pt, body) } else { body }
  }

  /// A link anywhere in text: to("github.com/you")[words]. Without words it is an icon or "Link".
  let to(url, ..label) = {
    let url = to-url(url)
    let label = label.pos().at(0, default: none)
    link(url, if label != none { words(label) } else if use-icons { glyph((href: url)) } else { words("Link") })
  }
  let rich = rich.with(link-to: to)
  let mark(item) = {
    let item = as-link(item)
    let item = item + (href: to-url(item.href))
    link(item.href, if use-icons { glyph(item) } else { words(get(item, "label", default: "Link")) })
  }
  let marks(links) = shown(links).map(mark)

  /// Links after a line of text, in the current link style: links(("url", "Slides"))
  let links(..items) = for item in marks(items.pos()) {
    h(3pt)
    item
  }
  let trailing-links = links

  // — Parts —
  let setup(body, name: none) = {
    set document(title: name + " – Resume", author: name) if name != none
    set page(paper: paper, margin: margin)
    set text(size: to-length(text-size), font: font, lang: lang, fill: to-color(text-color))
    set par(leading: to-length(leading))
    set list(marker: [#bullet])
    body
  }

  let contact-item(item) = {
    let item = if type(item) == str { (label: item, href: to-url(item)) } else if type(item) == array { as-link(item) } else { item }
    let label = text(fill: accent, need(item, "label", "every entry of \"contact\""))
    let href = get(item, "href")
    if href == none { return label }
    let href = to-url(href)
    if use-icons {
      glyph(item + (href: href))
      h(4pt)
    }
    link(href, label)
  }

  // `contact` is one list, or a list of rows to choose the line breaks by hand.
  let header(name, contact: ()) = block(width: 100%, {
    set align(center)
    v(to-length(name-gap))
    text(name, weight: "bold", fill: accent, size: to-length(name-size), tracking: to-length(name-tracking))
    let by-row = contact.len() > 0 and type(contact.first()) == array and type(contact.first().first()) != str
    let rows = if by-row { contact.map(shown) } else { shown(contact).chunks(contact-per-row) }
    for row in rows.filter(row => row.len() > 0) {
      linebreak()
      row.map(contact-item).join(contact-separator)
    }
  })

  // `heading: false` leaves out the title and its line, `visible: false` everything.
  let section(title, body, heading: true, visible: true) = if visible {
    if heading {
      v(to-length(section-gap))
      text(
        size: to-length(section-size),
        fill: to-color(section-color),
        tracking: to-length(section-tracking),
        smallcaps(title),
      )
      linebreak()
      let rule = line(length: 100%, stroke: to-length(rule-width) + to-color(rule-color))
      box(height: 1pt, width: 1fr, move(dy: -2pt, rule))
      v(to-length(rule-gap))
    }
    pad(x: to-length(content-inset), {
      body
      if has-entry(body) { v(to-length(entries-end-gap)) }
    })
  }

  let bullets(items) = for item in shown(items) [
    - #item-text(item, rich, trailing-links)
  ]

  // A job, project or anything else with a title. `body` is its bullet list.
  let entry(
    title, body, href: none, subtitle: none, from: none, to: none,
    links: (), tech: (), dates: true, visible: true,
  ) = if visible {
    v(0pt)
    let title = text(rich(title), size: entry-size, fill: accent, weight: "bold")
    if href != none { link(to-url(href), title) } else { title }
    h(3pt)
    for item in marks(as-list(links)) {
      text("|")
      h(3pt)
      item
      h(3pt)
    }
    let tech = as-list(tech)
    if tech.len() > 0 {
      text("|")
      h(4pt)
      text(tech.map(rich).join(", "), style: "italic")
    }
    h(1fr)
    if dates { show-range((from: from, to: to), date-format, present) }
    linebreak()
    if subtitle != none { text(rich(subtitle), weight: "bold") }
    body
    v(to-length(entry-gap))
    entry-mark
  }

  let school(institution, degree: none, score: none, from: none, to: none, dates: true, last: false, visible: true) = if visible {
    text(weight: "bold", rich(institution))
    h(1fr)
    if dates { show-range((from: from, to: to), date-format, present) }
    linebreak()
    if degree != none { rich(degree) }
    h(1fr)
    if score != none { text(style: "italic", weight: "bold", rich(score)) }
    if not last { v(to-length(education-gap)) }
  }

  // Items on one line with a mark between them. A line never starts or ends
  // with the mark, and blank items leave no mark behind.
  let highlights(..items) = layout(size => {
    let mark = [ #h(1.5pt)#highlight-separator#h(1.5pt) ]
    let lines = ((),)
    for item in shown(items.pos()).map(item => item-text(item, rich, trailing-links)) {
      let longer = lines.last() + (item,)
      if longer.len() > 1 and measure(longer.join(mark)).width > size.width {
        lines.push((item,))
      } else {
        lines.last() = longer
      }
    }
    lines.map(line => line.join(mark)).join(linebreak())
  })

  // (category, items) pairs or {"category", "items"} objects
  let skills(..rows) = {
    let pair(row) = if type(row) == array { row } else {
      (need(row, "category", "every entry of \"skills\""), get(row, "items"))
    }
    v(-4pt)
    table(
      row-gutter: to-length(skill-gap),
      columns: (auto, auto),
      align: (horizon, left),
      stroke: none,
      ..shown(rows.pos())
        .map(pair)
        .map(((category, items)) => (
          text(rich(category), size: skill-size),
          text(as-list(items).map(rich).join(", "), weight: "bold", size: skill-size, fill: accent),
        ))
        .flatten()
    )
  }

  (
    setup: setup, header: header, section: section, entry: entry, school: school,
    highlights: highlights, bullets: bullets, skills: skills, to: to, links: trailing-links, rich: rich,
  )
}
