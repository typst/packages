#import "../labels.typ": cover-labels
#import "../state.typ": section, sections
#import "../utils.typ": filled, prefixed, styled

#let top-space-cm = 2cm
#let min-share-cm = 0.5cm
#let title-gap-cm = 0.6cm
#let detail-gap-cm = 0.6cm
#let people-gap-cm = 0.5cm
#let institution-gap-cm = 0.25cm
#let student-column-gutter-em = 1.5em
#let student-grid-gap-em = 1em
#let student-cell-inset-pt = 4pt
#let auto-columns = (1, 2, 3)

#let visible(value) = filled(value) and value != []

#let text-line(style, value, words, cols) = styled(style, value)

#let details(style, rows, words, cols) = stack(
  spacing: detail-gap-cm,
  ..rows.map(((label, value)) => (
    (
      if visible(label) { text(size: style.size, label) },
      if visible(value) { styled(style, value) },
    )
      .filter(visible)
      .join(linebreak())
  )),
)

#let logo(style, value, words, cols) = {
  set image(width: style.width)
  value
}

#let with-label(size, label, body) = if visible(label) {
  context stack(spacing: par.leading, text(size: size, label), body)
} else { body }

#let course(style, value, words, cols) = with-label(
  style.size,
  words.label,
  styled(style, value),
)

#let person-name-and-id(style, person, label) = {
  let name = if visible(person.name) { styled(style, person.name) }
  let id = person.at("id", default: none)
  if visible(id) {
    id = text(size: style.size, if visible(label) { [#label #id] } else {
      [#id]
    })
  } else { id = none }
  (name, id)
}

#let lecturers(style, people, words, cols) = with-label(
  style.size,
  words.label,
  people
    .map(p => {
      let (name, id) = person-name-and-id(style, p, words.id-label)
      (name, id)
        .filter(visible)
        .join(if words.id-pos == "below" { linebreak() } else { [ ] })
    })
    .join(linebreak()),
)

#let students(style, people, words, cols) = context {
  let cols = calc.min(cols, people.len())
  let beside = words.id-pos == "right"
  let rows = calc.ceil(people.len() / cols)
  let cells = range(rows * cols).map(j => {
    let i = calc.rem(j, cols) * rows + calc.quo(j, cols)
    let pair = if i < people.len() {
      person-name-and-id(style, people.at(i), words.id-label)
    } else { (none, none) }
    if beside { pair.map(x => if x == none { [] } else { x }) } else {
      [#pair.filter(visible).join(linebreak())]
    }
  })
  with-label(style.size, words.label, align(center, grid(
    columns: (auto,) * (if beside { 2 * cols } else { cols }),
    column-gutter: if beside {
      range(2 * cols - 1).map(g => if calc.odd(g) {
        student-column-gutter-em
      } else { 0pt })
    } else { student-grid-gap-em },
    row-gutter: if beside { par.leading } else { student-grid-gap-em },
    align: if beside { (left, right) * cols } else { center },
    inset: (x: student-cell-inset-pt),
    ..if beside { cells.flatten() } else { cells },
  )))
}

// if a line is too wide, break after its label. A break elsewhere can leave one word alone.
#let institution-line(style, value, words, cols) = {
  if not visible(words.label) { return styled(style, value) }
  let row = styled(style, prefixed(words.label, value))
  layout(size => if measure(row).width <= size.width { row } else {
    styled(style, prefixed(words.label, value, sep: linebreak()))
  })
}

#let blocks = (
  title: ("titles", title-gap-cm, text-line),
  kind: ("titles", title-gap-cm, text-line),
  subtitle: ("titles", detail-gap-cm, text-line),
  cover-details: ("titles", detail-gap-cm, details),
  logo: ("logo", min-share-cm, logo),
  course: ("people", people-gap-cm, course),
  lecturers: ("people", people-gap-cm, lecturers),
  students: ("people", people-gap-cm, students),
  university: ("institution", institution-gap-cm, text-line),
  faculty: ("institution", institution-gap-cm, institution-line),
  department: ("institution", institution-gap-cm, institution-line),
  program: ("institution", institution-gap-cm, institution-line),
  year: ("institution", institution-gap-cm, text-line),
)

/// Prepare cover blocks before layout measures their height.
///
/// - cover: Options for cover blocks and their order.
/// - info: Values to show on a cover.
/// - lang: Language code for automatic cover labels.
///
/// Return visible blocks and paths for any missing labels.
#let cover-layout(cover, info, lang) = {
  let entries = ()
  let missing = ()
  let previous-group = none
  let gap = 0pt
  let labels = cover-labels.at(lang, default: (:))
  for name in cover.order {
    if type(name) == content {
      if visible(name) {
        entries.push((
          above: if entries.len() == 0 { top-space-cm } else { gap },
          draw: cols => name,
        ))
      }
      continue
    }

    let value = info.at(name)
    if name == "cover-details" {
      value = value.filter(row => row.any(visible))
    }
    if name in ("lecturers", "students") {
      value = value.filter(p => (
        visible(p.name) or visible(p.at("id", default: none))
      ))
    }
    if not visible(value) or value == () { continue }

    let (group, same-gap, render) = blocks.at(name)
    let style = cover.at(name)
    let above = style.remove("above")
    if above == auto {
      above = if entries.len() == 0 { top-space-cm } else if (
        previous-group != none and previous-group != group
      ) {
        auto
      } else { same-gap }
    }
    if name == "students" { let _ = style.remove("columns") }
    let pos = style.remove("id-pos", default: none)
    let words = (:)
    for key in ("label", "id-label") {
      let word = style.remove(key, default: none)
      if word == auto {
        let path = name + "." + key
        if (
          key == "label" or value.any(p => visible(p.at("id", default: none)))
        ) {
          if path not in labels { missing.push("cover." + path) }
          word = labels.at(path, default: none)
        } else { word = none }
      }
      words.insert(key, word)
    }
    entries.push((
      above: above,
      draw: cols => render(style, value, words + (id-pos: pos), cols),
    ))
    previous-group = group
    gap = same-gap
  }
  (entries: entries, missing: missing)
}

#let check-cover-height(excess) = assert(
  excess <= 0pt,
  message: "jilid: cover exceeds one page by "
    + repr(excess)
    + ". Reduce block sizes, `cover.logo.width` or `above` gaps, or increase `cover.students.columns`.",
)

#let fit-cover(entries, cols, size) = {
  let gaps = entries.map(e => e.above)
  let n = gaps.filter(g => g == auto).len()
  let fr = gaps.filter(g => type(g) == fraction).sum(default: 0fr) / 1fr
  let compose(gaps, bodies) = stack(..gaps.zip(bodies).flatten())
  let fixed = gaps.map(g => if g == auto or type(g) == fraction { 0pt } else {
    g
  })
  let least-excess = none
  for count in if cols == auto { auto-columns } else { (cols,) } {
    let bodies = entries.map(e => align(center, (e.draw)(count)))
    let used = measure(width: size.width, compose(fixed, bodies)).height
    let free = size.height - used
    let excess = min-share-cm * n - free
    if excess <= 0pt {
      let share = if n + fr > 0 { free / (n + fr) } else { 0pt }
      let unit = if n > 0 and share < min-share-cm and fr > 0 {
        (free - min-share-cm * n) / fr
      } else { share }
      return compose(
        gaps.map(g => if g == auto {
          calc.max(share, min-share-cm)
        } else if type(g) == fraction { unit * (g / 1fr) } else { g }),
        bodies,
      )
    }
    least-excess = if least-excess == none { excess } else {
      calc.min(least-excess, excess)
    }
  }
  check-cover-height(least-excess)
}

/// Render a cover on a single page.
///
/// - cfg: Resolved options and document information.
/// - entries: Visible blocks from `cover-layout` for a standard cover.
///
/// Return a cover without a header, footer, or page number.
#let cover-page(cfg, entries) = {
  let cover = cfg.cover
  let data = cfg.info
  let body = if cover.render == auto {
    set par(justify: false, first-line-indent: 0pt)
    layout(size => fit-cover(entries, cover.students.columns, size))
  } else {
    let body = (cover.render)(data)
    layout(size => {
      check-cover-height(measure(width: size.width, body).height - size.height)
      body
    })
  }
  page(numbering: none, header: none, footer: none)[
    #section.update(sections.cover)
    #body
  ]
}
