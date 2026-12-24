// Anthorum Format v1 semantic and visual API.

#let identity(body) = body

#let default-tag-view(name) = text(fill: gray)[#name]

#let default-task-view(text-value, status, priority) = block(
  width: 100%,
  inset: (x: 0.65em, y: 0.45em),
  radius: 0.35em,
  fill: if status == "done" { luma(96%) } else { luma(98%) },
  stroke: (left: 2pt + if priority == "high" { red } else { luma(70%) }),
)[
  #box(width: 1.4em)[#if status == "done" { sym.checkmark } else if status == "cancelled" { sym.times } else { sym.ballot }]
  #if status == "done" { strike(text-value) } else { text-value }
]

#let document(
  body,
  paper: "a4",
  margin: 2cm,
  font: "Libertinus Serif",
  size: 11pt,
  heading-numbering: "1.1",
) = {
  set page(paper: paper, margin: margin)
  set text(font: font, size: size)
  set heading(numbering: heading-numbering)
  body
}

#let note(
  id: none,
  title: none,
  kind: "note",
  date: none,
  tags: (),
  aliases: (),
  project: none,
  properties: (:),
  transform: identity,
  body,
) = [
  #metadata((
    schema: 1,
    entity: "note",
    id: id,
    title: title,
    kind: kind,
    date: date,
    tags: tags,
    aliases: aliases,
    project: project,
    properties: properties,
  )) <anthorum-note>
  #transform(body)
]

// The inline functions add no space of their own, so a comma or full stop can
// follow them directly.
#let ref-note(target, heading: none, label: none, body) = [#metadata((
    schema: 1,
    entity: "link",
    target: target,
    ..if heading != none { (heading: heading) },
    ..if label != none { (label: label) },
    text: repr(body),
  )) <anthorum-link>#body]

#let tag(name, view: default-tag-view) = [#metadata((schema: 1, entity: "tag", name: name)) <anthorum-tag>#view(name)]

#let date-ref(date, body) = [#metadata((schema: 1, entity: "date", date: date, text: repr(body))) <anthorum-date>#body]

#let attachment(path, kind: "file", body) = [#metadata((
    schema: 1,
    entity: "attachment",
    path: if path.starts-with("/") { path.slice(1) } else { path },
    kind: kind,
    title: repr(body),
  )) <anthorum-attachment>#body]

#let passage-quote = quote

#let passage(
  id: none,
  page: none,
  quote: "",
  prefix: "",
  suffix: "",
  comment: none,
) = [
  #metadata((
    schema: 1,
    entity: "passage",
    id: id,
    page: page,
    quote: quote,
    prefix: prefix,
    suffix: suffix,
    comment: comment,
  )) <anthorum-passage>
  #block(width: 100%)[
    p. #page
    #passage-quote[ #quote ]
    #if comment != none { linebreak(); comment }
  ]
]

#let task(
  id: none,
  text: none,
  status: "todo",
  priority: "normal",
  project: none,
  scheduled: none,
  due: none,
  remind: none,
  timezone: none,
  recurrence: none,
  dependencies: (),
  assignees: (),
  tags: (),
  completed: (),
  // Time tracking lives in `properties` under the "clocked" key: a list of
  // `(start, end)` ISO-8601 pairs, `end` none while a session runs. A dict
  // tolerates keys an older package has never heard of, whereas an unknown
  // named argument is a hard compile error — and this package syncs between
  // devices that may be on different builds.
  properties: (:),
  view: default-task-view,
) = [
  #metadata((
    schema: 1,
    entity: "task",
    id: id,
    text: text,
    status: status,
    priority: priority,
    project: project,
    scheduled: scheduled,
    due: due,
    remind: remind,
    timezone: timezone,
    recurrence: recurrence,
    dependencies: dependencies,
    assignees: assignees,
    tags: tags,
    completed: completed,
    properties: properties,
  )) <anthorum-task>
  #view(text, status, priority)
]
