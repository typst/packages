// Minutes of a meeting: who met when and where, the agenda, and for each
// item what was said, decided and who does what by when.
//
// The agenda items are the level-1 headings, numbered, with the number in
// the margin column (as in the report). Decisions and action items carry
// their label in that column; all action items are collected in one table
// at the end.

#import "../tokens.typ": resolve, theme, u, leading, line-gap
#import "../grid.typ": span-width
#import "../components.typ": base, content-rules, type-size-with, md, check-flags, as-list, pairs-of
#import "../i18n.typ": str-for, format-date
#import "../longform.typ": longform, layout, geometry, side-row, full, page-margin, running-header, running-footer, header-slots, footer-slots, _to-unit
#import "../band.typ": slots

// The margin column: labels, agenda numbers, the agenda item of an action.
#let _hang = 3

// A label in the margin column beside `body`; inline before it when the
// document has no margin column (a decision used outside the minutes).
#let _labelled(t, label, body) = context {
  let lab = text(weight: "bold", fill: t.accent, label)
  block(above: par.spacing, below: par.spacing, breakable: true, width: 100%,
    if geometry(t, layout.get()).hang == 0pt { [#lab #body] } else { side-row(t, lab, body) })
}

// The people of an action item, joined with commas.
#let _people(who, value) = {
  if value == none { return none }
  if type(value) not in (str, content, array) {
    panic(who + ": person must be a name or a list of names, e.g. \"A. Meier\" or (\"A. Meier\", \"B. Rossi\"), got " + repr(value))
  }
  as-list(who, "person", value).map(md).join(", ")
}

#let _due(who, value) = {
  if value != none and type(value) not in (datetime, str, content) {
    panic(who + ": due must be a date, e.g. datetime(year: 2027, month: 1, day: 31), or text, got " + repr(value))
  }
  value
}

/// A decision of the meeting, its label in the margin column.
///   #decision[The budget for 2027 is approved.]
/// Example: #decision[The budget for 2027 is approved.]
#let decision(body) = context {
  let t = theme.get()
  _labelled(t, str-for(t, "decision"), body)
}

/// An action item: the task, who does it and by when. Also listed in the
/// table of action items at the end of the minutes.
///   #action(person: "A. Meier", due: datetime(year: 2027, month: 1, day: 31))[Send the offer.]
/// - person: none (default) | name | array of names
/// - due: none (default) | datetime | content
/// Example: #action(person: "A. Meier", due: datetime(year: 2027, month: 1, day: 31))[Send the offer.]
#let action(person: none, due: none, body) = {
  let people = _people("action", person)
  let due = _due("action", due)
  [#metadata((task: body, person: people, due: due))<swiss-action>]
  context {
    let t = theme.get()
    let when = format-date(t, due)
    let by = (
      if people != none { text(weight: "bold", people) },
      if when != none { text(fill: t.gray, when) },
    ).filter(x => x != none)
    _labelled(t, str-for(t, "action"), {
      body
      if by.len() > 0 { linebreak(); by.join([ · ]) }
    })
  }
}

// The agenda items: the level-1 headings, except the head of the table of
// action items.
#let _items() = query(heading.where(level: 1)).filter(h => not (h.has("label") and h.label == <swiss-actions>))

// The agenda item an action item belongs to, as "2 Budget", linked.
#let _item-of(t, loc) = {
  let before = _items().filter(h => h.location().page() < loc.page()
    or (h.location().page() == loc.page() and h.location().position().y <= loc.position().y))
  if before.len() == 0 { return none }
  let item = before.last()
  let n = if item.numbering != none { numbering(item.numbering, ..counter(heading).at(item.location())) }
  link(item.location(), {
    if n != none { text(weight: "bold", fill: t.accent, n); h(0.6em) }
    item.body
  })
}

// The table of every action item: the agenda item in the margin column,
// then task, person and due date on the page grid.
#let _actions-table(t) = context {
  let all = query(<swiss-action>)
  if all.len() == 0 { return }
  [#heading(level: 1, numbering: none, str-for(t, "actions"))<swiss-actions>]
  full(t, std.layout(size => {
    // Every column but the last takes its gutter as the cell's right inset.
    let w(n) = span-width(t, n, size.width) + t.gutter
    table(
      columns: (w(3), w(4), w(2), 1fr),
      table.header(
        str-for(t, "item"), str-for(t, "task"), str-for(t, "responsible"), str-for(t, "due"),
      ),
      ..all.map(m => (
        _item-of(t, m.location()),
        m.value.task,
        // names and dates break at spaces only
        text(hyphenate: false, if m.value.person == none { [–] } else { m.value.person }),
        text(hyphenate: false, if m.value.due == none { [–] } else { format-date(t, m.value.due) }),
      )).flatten(),
    )
  }))
}

/// Minutes of a meeting.
///
/// - title: auto (default, "Minutes" in the document language) | content,
///   e.g. "Steering committee, meeting 4"
/// - short-title: auto (default, the title) | content; the title in the
///   running head
/// - date: auto (default, today) | datetime | content | none
/// - time: none (default) | content, e.g. "14:00–15:30"
/// - place: none (default) | content, e.g. "Zurich, room 3.14"
/// - attendees: () (default). The people present, a list of names
/// - absent: () (default). The people excused, a list of names
/// - meta: () (default). More rows for the head, ((label, value), ..) or
///   (label: value, ..), e.g. (Chair: "A. Meier", Minutes: "B. Rossi")
/// - agenda: auto (default, the level-1 headings) | none | false | array of items
/// - actions-list: true (default) | false. The table of all action items
///   at the end
/// - numbering: heading numbering, default "1.1"; the agenda items are the
///   level-1 headings
/// - header: auto (title, agenda item) | none | (left:, middle:, right:,
///   first:) slots | content; from the second page unless first: true
/// - footer: auto (page number) | none | slots | content
/// - logo: none | path("logo.svg") | image(..). Shown as `logo` in a header
///   or footer slot
/// - tokens, accent: design overrides
#let minutes(
  title: auto,
  short-title: auto,
  date: auto,
  time: none,
  place: none,
  attendees: (),
  absent: (),
  meta: (),
  agenda: auto,
  actions-list: true,
  numbering: "1.1",
  header: auto,
  footer: auto,
  logo: none,
  tokens: (:),
  accent: auto,
  body,
) = {
  check-flags("minutes", (actions-list: actions-list,))
  // false as in slides: no agenda
  if agenda == false { agenda = none }
  if agenda not in (auto, none) and type(agenda) != array {
    panic("minutes: agenda must be auto (the level-1 headings), none (or false) or a list of items, got " + repr(agenda))
  }
  if type(numbering) not in (str, function) {
    panic("minutes: numbering must be a numbering pattern, e.g. \"1.1\", got " + repr(numbering))
  }
  let attendees = as-list("minutes", "attendees", attendees)
  let absent = as-list("minutes", "absent", absent)
  let meta = pairs-of("minutes", "meta", meta)
  let t = resolve(tokens, accent: accent, logo: logo)
  let title = if title == auto { str-for(t, "minutes") } else { title }

  set document(title: if type(title) == str { title } else { none })
  show: base.with(t)
  set page(
    margin: page-margin(t, _hang, false),
    header: running-header(t, slots(header, header-slots(t, if short-title == auto { title } else { short-title }), who: "minutes", kind: "header")),
    footer: running-footer(t, slots(footer, footer-slots(t), who: "minutes", keep: "right")),
  )
  show: content-rules.with(t)
  show: longform.with(t, (
    hang: _hang,
    two-sided: false,
    footnotes: "page",
    draft: false,
    status: none,
    who: "minutes",
    figure-placement: none,
    numbering: numbering,
    heading-style: "rule",
    citation-style: "ieee",
    abbreviations: (:),
  ))

  // ---- Head: the accent rule, the title over all columns
  {
  set text(hyphenate: false)
  full(t, {
    block(above: 0pt, below: u(t, 2), line(length: 100%, stroke: t.stroke.heavy + t.accent))
    let head-title = type-size-with(t, "display", weight: "bold", par(md(title)))
    block(above: 0pt, below: 0pt, head-title)
    // Display lines are not whole units high: round up to the grid.
    std.layout(size => v(_to-unit(t, measure(block(width: size.width, head-title)).height)))
  })

  // Date, place and the people, one label row each.
  let when = (format-date(t, date), md(time)).filter(x => x != none)
  let rows = (
    (str-for(t, "date"), when.join(", ")),
    (str-for(t, "place"), md(place)),
    (str-for(t, "attendees"), if attendees.len() > 0 { attendees.map(md).join(", ") }),
    (str-for(t, "absent"), if absent.len() > 0 { absent.map(md).join(", ") }),
  ) + meta.map(((k, v)) => (k, md(v)))
  let rows = rows.filter(r => r.at(1) not in (none, []))
  // three empty lines under the title, then one line after another
  if rows.len() > 0 or agenda != none { v(u(t, 3)) }
  for (label, value) in rows {
    block(above: leading(t, "body"), below: leading(t, "body"),
      side-row(t, text(weight: "bold", label), value))
  }

  // The agenda: the numbered items, linked to their place in the minutes.
  if agenda != none {
    let agenda-list = if agenda == auto {
      context {
        let items = _items()
        if items.len() == 0 { return }
        grid(columns: (auto, 1fr), column-gutter: t.gutter, row-gutter: leading(t, "body"),
          ..items.map(h => {
            let n = if h.numbering != none { std.numbering(h.numbering, ..counter(heading).at(h.location())) }
            (link(h.location(), text(weight: "bold", fill: t.accent, n)), link(h.location(), h.body))
          }).flatten())
      }
    } else {
      grid(columns: (auto, 1fr), column-gutter: t.gutter, row-gutter: leading(t, "body"),
        ..agenda.enumerate().map(((i, a)) => (text(weight: "bold", fill: t.accent, str(i + 1)), md(a))).flatten())
    }
    block(above: if rows.len() > 0 { line-gap(t, 1) } else { leading(t, "body") }, below: 0pt,
      side-row(t, text(weight: "bold", str-for(t, "agenda")), agenda-list))
  }
  }

  body

  if actions-list { _actions-table(t) }
}
