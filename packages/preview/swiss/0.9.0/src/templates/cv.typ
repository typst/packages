// CV.
//
// Data-driven (YAML) or written by hand with `cv-section` / `cv-entry`.
// Layout: a heavy rule across the top, then the photo in columns 1–3 beside
// the name, the role and the contact. The sections follow on three
// edges: titles in columns 1–3, dates in columns 4–5, everything else from
// column 6, which keeps lines near 70 characters. With a `sidebar` list in
// the data, the page splits into a narrow column (photo, contact, sidebar
// sections) and a wide one (name, profile, sections).

#import "../tokens.typ": resolve, theme, u, pitch, leading, line-gap
#import "../grid.typ": span-row-with, span-width, page-width
#import "../components.typ": old-name, one-of, base, hrule-with, label-row-with, type-size-with, md, auto-link, pairs-of, count-mark
#import "../band.typ": slots, page-band, number

#import "../i18n.typ": str-for

// ---- Photo ----------------------------------------------------------------

// Baseline grid: every text baseline of the single-column CV sits on a grid
// of half lines (2 mm) from the top margin, counted from the cap height of
// body text. Blocks start where a body line's cap would start and end on a
// baseline, so their gaps are line-gap(t, n) with n in half lines.

// Text of size `key` whose line box is as tall as a body line's: its first
// baseline falls where a body line's would, and its lines keep their pitch.
#let _on-grid(t, key, body) = {
  let cap = t.cap * t.size.body
  set text(size: t.size.at(key), top-edge: cap)
  set par(leading: pitch(t, key) - cap)
  body
}

// Height of the photo for a width: 4:5, rounded so that the photo ends on a
// baseline when it starts where a line's cap starts.
#let _photo-height(t, w) = {
  let cap = t.cap * t.size.body
  calc.max(1, calc.round((w * 1.25 - cap) / u(t, 1))) * u(t, 1) + cap
}

#let _photo(t, p) = {
  if p == none or p == auto { return none }
  if type(p) == str {
    panic(
      "cv: pass the photo as path(\"" + p + "\") or image(\"" + p + "\"), "
        + "a plain string would be resolved inside the package.",
    )
  }
  if type(p) == content { return p }
  layout(size => image(p, width: size.width, height: _photo-height(t, size.width), fit: "cover", alt: "Portrait photo"))
}

// ---- Entries --------------------------------------------------------------

/// One CV entry. All fields are optional.
///   date:     left column (e.g. "2021–heute"); alias: label
///   title:    bold first line
///   org, location: second line, grey
///   text:     paragraph (markup string or content)
///   bullets:  array of markup strings / content
///   tags:     array, rendered as "A · B · C"
/// split: grid columns of the date; 0 sets the date inline instead, after
/// org and location on the grey line under the title (dates: "inline").
#let cv-entry-with(t, e, split: 2) = {
  let left = e.at("date", default: e.at("label", default: none))
  let title = e.at("title", default: none)
  let sub = (e.at("org", default: none), e.at("location", default: none))
    .filter(x => x != none)
  let body = e.at("text", default: none)
  let bullets = e.at("bullets", default: ())
  let tags = e.at("tags", default: ())

  let right = {
    set par(spacing: line-gap(t, 0.5))
    // Title and sub line form one paragraph so they share the baseline pitch.
    if title != none or sub.len() > 0 {
      par({
        if title != none { strong(md(title)) }
        if title != none and sub.len() > 0 { linebreak() }
        if sub.len() > 0 { text(fill: t.gray, sub.map(md).join(", ")) }
      })
    }
    if body != none { par(md(body)) }
    if bullets.len() > 0 { list(..bullets.map(md)) }
    if tags.len() > 0 {
      par(text(fill: t.gray, tags.map(md).join([ · ])))
    }
  }
  // Rich entries (with a title) get one empty line, simple rows half a line.
  let rich = title != none or bullets.len() > 0

  // Inline: one column, so text extraction (application tracking systems)
  // reads every date together with its entry.
  if split == 0 {
    let meta = sub.map(md) + if left != none { (text(number-width: "tabular", md(left)),) } else { () }
    return block(below: line-gap(t, if rich { 1 } else { 0.5 }), breakable: false, {
      set par(spacing: line-gap(t, 0.5))
      if title != none {
        par({
          strong(md(title))
          if meta.len() > 0 { linebreak(); text(fill: t.gray, meta.join(", ")) }
        })
        if body != none { par(md(body)) }
      } else {
        // A label row (skills, languages): label and text in one line.
        let lead = if meta.len() > 0 { text(fill: t.gray, meta.join(", ")) }
        if body != none { par({ lead; if lead != none [ ]; md(body) }) }
        else if lead != none { par(lead) }
      }
      if bullets.len() > 0 { list(..bullets.map(md)) }
      if tags.len() > 0 { par(text(fill: t.gray, tags.map(md).join([ · ]))) }
    })
  }
  // A note (no date, no title) also takes the date columns.
  if left == none and title == none {
    return block(below: line-gap(t, 1), breakable: false, right)
  }
  label-row-with(
    t,
    text(number-width: "tabular", if left != none { md(left) }),
    right,
    label-style: "plain",
    split: split,
    gap: line-gap(t, if rich { 1 } else { 0.5 }),
    // An entry moves to the next page whole rather than losing its date.
    breakable: false,
  )
}

// Entry in the narrow sidebar: everything stacked, the label as a small
// grey line above.
#let _side-entry(t, e) = {
  let left = e.at("date", default: e.at("label", default: none))
  let title = e.at("title", default: none)
  let sub = (e.at("org", default: none), e.at("location", default: none)).filter(x => x != none)
  let body = e.at("text", default: none)
  let bullets = e.at("bullets", default: ())
  let tags = e.at("tags", default: ())
  block(above: 0pt, below: line-gap(t, 0.5), {
    set par(spacing: line-gap(t, 0), leading: leading(t, "body"))
    set text(hyphenate: false)
    if left != none { par(text(fill: t.gray, number-width: "tabular", md(left))) }
    if title != none { par(strong(md(title))) }
    if sub.len() > 0 { par(text(fill: t.gray, sub.map(md).join(", "))) }
    if body != none { par(md(body)) }
    if bullets.len() > 0 { list(..bullets.map(md)) }
    if tags.len() > 0 { par(tags.map(md).join(linebreak())) }
  })
}

// Date columns chosen by `cv` (label-columns, dates), so entries written by
// hand line up with the generated ones.
#let _split = state("swiss-cv-split", 2)

/// One CV entry: date, title, org and location, text, bullets and tags,
/// all optional, e.g. `#cv-entry(date: "2021–2024", title: "Engineer")`.
/// Example: #cv-entry(date: "2021–2024", title: "Designer", org: "Muster AG")
#let cv-entry(..e) = context cv-entry-with(theme.get(), e.named(), split: _split.get())

// Columns the section titles take when they hang beside the entries.
#let _title-columns = 3

#let _title(t, title) = text(weight: "bold", fill: t.accent, hyphenate: false, md(title))

/// Section. hang: true puts the title in columns 1–3 beside the entries
/// (single-column CV); false sets it above them (narrow columns).
/// `t` is the token set of the whole row; entries inside a hanging section
/// see a grid of `t.columns - 3` columns, so they stay on the page grid.
#let cv-section-with(t, title, body, hang: false, rule: true) = {
  if hang {
    // Half a line above the rule, one below it: on the baseline grid.
    block(above: line-gap(t, 0.5), below: 0pt, {
      if rule { hrule-with(t, strength: "hair", below: u(t, 1)) }
      span-row-with(t, (_title-columns, _title(t, title)), (t.columns - _title-columns, body))
    })
  } else {
    block(above: u(t, 1), below: line-gap(t, 0.5), sticky: true, {
      hrule-with(t, strength: "hair", below: u(t, 1))
      _title(t, title)
    })
    body
  }
}

/// Section written by hand: `#cv-section("Experience")[#cv-entry(..)]`.
/// The title hangs in columns 1–3, the entries follow the page grid.
/// Example: #cv-section("Experience")[#cv-entry(date: "2021–2024", title: "Designer", org: "Muster AG")]
#let cv-section(title, body) = context {
  let t = theme.get()
  cv-section-with(t, title, hang: true, {
    theme.update((..t, columns: t.columns - _title-columns))
    body
    theme.update(t)
  })
}

// Render one section given as YAML dictionary. With hang, `t` is the token
// set of the page and the entries get the columns right of the title.
#let _section(t, s, split: 2, side: false, hang: false, rule: true) = {
  let te = if hang { (..t, columns: t.columns - _title-columns) } else { t }
  let content = {
    if "text" in s {
      if side { block(below: line-gap(t, 0.5), md(s.text)) }
      // Text without dates starts right after the title, like the profile.
      else { block(below: line-gap(t, 1), md(s.text)) }
    }
    for e in s.at("entries", default: ()) {
      if side { _side-entry(t, e) } else { cv-entry-with(te, e, split: split) }
    }
  }
  cv-section-with(t, s.at("title", default: ""), content, hang: hang, rule: rule)
}

// ---- Header ---------------------------------------------------------------

// Contact as a stacked list (sidebar layout).
#let _contact-stack(t, contact) = {
  if contact == none or contact.len() == 0 { return none }
  let pairs = pairs-of("cv", "contact", contact)
  set text(hyphenate: false)
  for (k, v) in pairs {
    block(above: 0pt, below: line-gap(t, 0.5), {
      set par(leading: leading(t, "small"))
      text(size: t.size.small, fill: t.gray, k)
      linebreak()
      auto-link(v)
    })
  }
}

// Contact for the single-column header: label over value, flowing through
// columns 4–12 in cells of three page columns. A value too wide for its cell
// is set on several lines at its commas, or else takes six columns. A YAML
// list as value gives the lines directly.
#let _contact-grid(t, contact, total) = {
  if contact == none or contact.len() == 0 { return none }
  let pairs = pairs-of("cv", "contact", contact)
  let cell-w = span-width(t, 3, total)
  let fits(lines) = lines.all(l => measure(text(size: t.size.body, hyphenate: false, md(l))).width <= cell-w)
  let cells = pairs.map(((k, v)) => {
    let lines = if type(v) == array { v } else { (v,) }
    let span = 3
    if not fits(lines) {
      let parts = if type(v) == str { v.split(", ") } else { lines }
      if fits(parts) { lines = parts } else { span = 6 }
    }
    grid.cell(colspan: span, {
      set text(hyphenate: false)
      set par(leading: leading(t, "body"))
      // The small label in a line box as tall as a body line's.
      text(size: t.size.small, fill: t.gray, top-edge: t.cap * t.size.body, k)
      linebreak()
      lines.map(l => auto-link(if type(l) == str { l } else { md(l) })).join(linebreak())
    })
  })
  grid(
    columns: (1fr,) * (t.columns - _title-columns),
    column-gutter: t.gutter,
    // One empty body line between rows.
    row-gutter: line-gap(t, 1),
    ..cells,
  )
}

// The accent rule across the top, as every document opens; below it the photo in columns 1–3 and beside
// it the name (bold) over the role (grey), both large, at the photo's top
// edge, and the contact ending at its bottom edge.
#let _header(t, data, photo) = {
  let name = data.at("name", default: "")
  let role = data.at("role", default: none)
  let total = page-width() - t.margin.left - t.margin.right
  hrule-with(t, strength: "heavy", color: t.accent)
  v(u(t, 2))
  let p = _photo(t, photo)
  let head = block(below: 0pt, _on-grid(t, "large", {
    set text(hyphenate: false)
    text(weight: "bold", md(name))
    if role != none {
      linebreak()
      text(fill: t.gray, md(role))
    }
  }))
  let contact = _contact-grid(t, data.at("contact", default: none), total)
  let main = if p != none {
    // Height of the photo: three columns wide, 4:5, on the grid.
    let h = _photo-height(t, span-width(t, _title-columns, total))
    let w = span-width(t, t.columns - _title-columns, total)
    let need = measure(width: w, { head; v(line-gap(t, 1)); contact }).height
    block(height: calc.max(h, need), width: 100%, { head; v(1fr); contact })
  } else {
    head
    if contact != none { v(line-gap(t, 2.5)) }
    contact
  }
  span-row-with(t, (_title-columns, p), (t.columns - _title-columns, main), breakable: false)
}

// Single-column layout: header across, labels in columns 1–3.
#let _single(t, data, photo, side-sections, split, profile-size) = {
  _header(t, data, photo)
  // Weak, so it merges with the space above the first section.
  v(line-gap(t, 1.5), weak: true)

  let profile = data.at("profile", default: none)
  if profile != none {
    hrule-with(t, strength: "hair", below: u(t, 1))
    label-row-with(
      t,
      _title(t, data.at("profile-title", default: str-for(t, "profile"))),
      _on-grid(t, profile-size, text(hyphenate: false, md(profile))),
      label-style: "plain",
      split: _title-columns,
      gap: line-gap(t, 1.5),
    )
  }

  for s in data.at("sections", default: ()) + side-sections {
    _section(t, s, split: split, hang: true)
  }
}

// ---- Skill levels ---------------------------------------------------------

#let _levels = 5

// A level from 1 to 5 as five small squares, ink for the level, the rest
// grey; smaller than the cap height of the text, standing on its baseline.
#let _squares(t, level) = {
  let side = u(t, 0.5)
  box(baseline: 0pt, stack(dir: ltr, spacing: u(t, 0.25),
    ..range(_levels).map(k => box(width: side, height: side, fill: if k < level { t.ink } else { t.rule }))))
}

// The entries with a `level`: checked, and with skills-style "squares" the
// squares put before their text. "text" leaves the level out.
#let _with-levels(t, sections, style) = sections.map(s => {
  if type(s) != dictionary or "entries" not in s { return s }
  (..s, entries: s.entries.map(e => {
    if type(e) != dictionary or "level" not in e { return e }
    let level = e.level
    if type(level) != int or level < 1 or level > _levels {
      panic("cv: level must be a whole number from 1 to " + str(_levels) + ", got " + repr(level)
        + (if "label" in e { " (at " + repr(e.label) + ")" } else { "" }))
    }
    let e = e
    let _ = e.remove("level")
    if style == "squares" {
      let body = e.at("text", default: none)
      // The squares take two grid columns, the text starts on the third and
      // keeps to it when it wraps; the zero-width space puts the squares on
      // the baseline of the text's first line. In a column of four or fewer
      // (the sidebar) the squares stand above the text.
      e.text = if body == none { _squares(t, level) } else {
        context box(width: 1fr, layout(size => {
          let column = span-width(t, 1, page-width() - t.margin.left - t.margin.right) + t.gutter
          if size.width < 5 * column - t.gutter {
            _squares(t, level)
            linebreak()
            md(body)
          } else {
            grid(columns: (2 * column, 1fr), [#_squares(t, level)#"\u{200B}"], md(body))
          }
        }))
      }
    }
    e
  }))
})

// ---- Template -------------------------------------------------------------

/// Curriculum vitae from a data dictionary, usually yaml("data.yaml").
///
/// - data: dictionary, usually `yaml("data.yaml")`. Keys: name, role,
///   contact (dict or list of {label, value}), profile, sections
///   (list of {title, text?, entries?}).
/// - photo: none | path("photo.jpg") | image(..) | bytes
/// - tokens: partial token dictionary, merged over the defaults
/// - accent: shortcut for tokens.accent
/// - footer: auto (name, role and page x/y, only when multi-page) | none |
///   (left:, middle:, right:, first:) slots | content (replaces name and role)
/// - header: none (default) | slots | content; from the second page unless
///   first: true
/// - sidebar-side: "left" (default) | "right" | none. Where the data's `sidebar`
///   sections go (photo and contact move there too); none puts them after
///   the other sections in a single column.
/// - sidebar-columns: grid columns of the sidebar, including the empty
///   columns of sidebar-gap (4–8, default 4)
/// - sidebar-gap: 1 (default) | 0 | 2. Empty grid columns between the
///   sidebar and the main part; they count in sidebar-columns
/// - label-columns: auto | int. Grid columns for dates and labels; auto
///   takes 2, or 3 when the widest date does not fit in 2.
/// - dates: "column" (default) | "inline". inline sets each date on the grey
///   line under its title and label rows as one line, all in one column:
///   for upload forms whose text extraction (ATS) mixes up columns.
/// - profile-size: "large" (default) | "body". "body" for a longer profile.
/// - anonymous: false (default) | true. Leaves out the photo, the name and
///   the contact details: for an anonymous application; the role takes the
///   name's place.
/// - skills-style: "text" (default) | "squares". How an entry's `level`
///   (1–5) shows: "text" leaves it out, "squares" sets five small squares
///   before the text, as many black as the level.
/// - one-page: false (default) | true. Stops the build when the CV takes
///   more than one page.
/// - before: (internal) content placed at the start of the first page (the
///   dossier puts its bookmark there)
/// - ..body: extra content appended after the generated sections
/// - sidebar: (old name) stops the build with the new name
#let cv(
  data: (:),
  photo: none,
  tokens: (:),
  accent: auto,
  footer: auto,
  header: none,
  sidebar-side: "left",
  sidebar-columns: 4,
  sidebar-gap: 1,
  label-columns: auto,
  dates: "column",
  profile-size: "large",
  anonymous: false,
  skills-style: "text",
  one-page: false,
  before: none,
  sidebar: auto,
  ..body,
) = {
  old-name("cv", "sidebar", sidebar, "`sidebar-side: \"left\"` or `\"right\"`")
  // ..body takes the content after the sections; a named argument there is
  // a setting the CV does not have, which would otherwise pass silently.
  let unknown = body.named().keys()
  if unknown.len() > 0 {
    panic("cv: unknown setting " + unknown.map(k => "`" + k + "`").join(", ") + " (see the settings in the docs)")
  }
  let t = resolve(tokens, accent: accent)
  one-of("cv", "anonymous", anonymous, (false, true))
  one-of("cv", "skills-style", skills-style, ("text", "squares"))
  one-of("cv", "one-page", one-page, (false, true))
  if type(data) != dictionary { panic("cv: data must be a dictionary, usually yaml(\"data.yaml\"), got " + repr(data)) }
  // Anonymous: no photo, no name, no contact; the role stands in for the
  // name, or "Curriculum vitae" without one.
  let data = data
  let photo = photo
  if anonymous {
    let role = data.at("role", default: none)
    data.name = if role != none { role } else { str-for(t, "cv") }
    data.role = none
    let _ = data.remove("contact", default: none)
    photo = none
  }
  for key in ("sections", "sidebar") {
    if type(data.at(key, default: none)) == array { data.insert(key, _with-levels(t, data.at(key), skills-style)) }
  }
  set document(
    title: data.at("name", default: "CV"),
    author: if anonymous { () } else { data.at("name", default: "") },
  )
  set page(
    header: page-band(t, kind: "header", spans: (left: 6, right: 2), slots(header, (:), who: "cv", kind: "header")),
    footer: page-band(t, hide-single: true, spans: (left: 6, right: 2), slots(footer, (
      left: data.at("name", default: none),
      middle: data.at("role", default: none),
      right: number(t),
    ), who: "cv", keep: "right")),
  )
  show: base.with(t)
  // swiss count: the CV's text is its data, every text in it
  let words-of(v) = if type(v) == str { v } else if type(v) == array { v.map(words-of).join(" ") }
    else if type(v) == dictionary { v.values().map(words-of).join(" ") } else if type(v) in (int, float) { str(v) } else { "" }
  count-mark(words-of(data), "data")
  // No hyphenation: a split word ("environ-ment") is lost to the keyword
  // search of application tracking systems.
  set text(hyphenate: false)
  before
  [#metadata(none)<swiss-cv-start>]

  let side-sections = data.at("sidebar", default: ())
  if side-sections == none { side-sections = () }
  one-of("cv", "sidebar-side", sidebar-side, ("left", "right", none))
  if type(sidebar-columns) != int or sidebar-columns < 4 or sidebar-columns > t.columns - 4 {
    panic("cv: sidebar-columns must be between 4 and " + str(t.columns - 4) + ", got " + repr(sidebar-columns))
  }
  one-of("cv", "sidebar-gap", sidebar-gap, (0, 1, 2))
  if dates not in ("column", "inline") {
    panic("cv: dates must be \"column\" or \"inline\", got " + repr(dates))
  }
  if profile-size not in ("large", "body") {
    panic("cv: profile-size must be \"large\" or \"body\", got " + repr(profile-size))
  }
  let has-side = sidebar-side != none and side-sections.len() > 0
  if label-columns != auto and (type(label-columns) != int or label-columns < 1 or label-columns > 4) {
    panic("cv: label-columns must be auto or 1–4, got " + repr(label-columns))
  }
  // auto: two columns for the dates, three when the widest date needs them.
  // Sidebar sections only count when they join the main column.
  let date-texts = (data.at("sections", default: ()) + if has-side { () } else { side-sections })
    .map(s => s.at("entries", default: ()).map(e => e.at("date", default: e.at("label", default: none))))
    .flatten()
    .filter(d => d != none)

  context {
  let split = if dates == "inline" { 0 } else if label-columns != auto { label-columns } else {
    let total = page-width() - t.margin.left - t.margin.right
    let widest = calc.max(0pt, ..date-texts.map(d => measure(text(number-width: "tabular", md(d))).width))
    if widest > span-width(t, 2, total) { 3 } else { 2 }
  }
  _split.update(split)
  if has-side {
    // Two columns, both aligned to the page grid: the inner tokens get the
    // column count of their part, so every inner column is a page column.
    let n = sidebar-columns
    let g = sidebar-gap
    let tm = (..t, columns: t.columns - n)
    // The sidebar takes n - g columns: g empty columns separate it from
    // the main part.
    let ts = (..t, columns: n - g)
    let side = {
      let p = _photo(t, photo)
      if p != none {
        span-row-with(ts, (n - g, p))
        v(u(t, 2))
      }
      _contact-stack(t, data.at("contact", default: none))
      for s in side-sections { _section(ts, s, side: true) }
    }
    let main = {
      set text(hyphenate: false)
      type-size-with(t, "display", weight: "bold", md(data.at("name", default: "")))
      let role = data.at("role", default: none)
      if role != none {
        v(u(t, 1), weak: true)
        type-size-with(t, "large", fill: t.gray, md(role))
      }
      v(u(t, 3))
      let profile = data.at("profile", default: none)
      if profile != none {
        hrule-with(t, strength: "heavy", below: u(t, 1))
        _title(t, data.at("profile-title", default: str-for(t, "profile")))
        v(u(t, 1), weak: true)
        block(below: u(t, 1), type-size-with(t, profile-size, text(hyphenate: false, md(profile))))
      }
      for s in data.at("sections", default: ()) { _section(tm, s, split: split) }
    }
    let cells = if sidebar-side == "left" {
      ((x: 1, span: n - g, body: side), (x: n + 1, span: t.columns - n, body: main))
    } else {
      ((x: 1, span: t.columns - n, body: main), (x: t.columns - n + 1 + g, span: n - g, body: side))
    }
    span-row-with(t, ..cells)
  } else {
    _single(t, data, photo, side-sections, split, profile-size)
  }
  }

  body.pos().join()
  // one-page: the CV must end on the page it started on.
  if one-page {
    context {
      let first = query(selector(<swiss-cv-start>).before(here())).last().location().page()
      let pages = here().page() - first + 1
      if pages > 1 {
        panic("cv: one-page is set, but the CV takes " + str(pages) + " pages; shorten it, or try profile-size: \"body\" or a sidebar")
      }
    }
  }
}
