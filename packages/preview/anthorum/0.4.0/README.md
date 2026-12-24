# Anthorum

Write a note as a normal Typst document, and mark its links, tags, dates,
tasks and quotes so that any tool can read them back as data. The text prints
as usual; behind it, each mark is a small record you can query.

![A printed journal page with a date, links, tags, a quote and three tasks](examples/journal.png)

The source of this page is [`examples/journal.typ`](examples/journal.typ).

## Start

```typ
#import "@preview/anthorum:0.4.0" as anthorum

#show: anthorum.note.with(
  id: "field-trip",
  title: "Field trip",
  date: "2026-05-14",
  tags: ("garden",),
)

= Field trip

With #anthorum.ref-note("ada-example")[Ada], see also
#anthorum.ref-note("iris-notes", heading: "Bearded irises")[my iris notes].

#anthorum.task(
  id: "send-list",
  text: "Send the plant list to Ada",
  priority: "high",
  due: "2026-05-16",
)
```

## Read it back

List the open tasks of a file from the command line:

```sh
typst eval 'query(<anthorum-task>).map(t => t.value).filter(t => t.status == "todo")' --in field-trip.typ
```

Or inside the document itself:

```typ
#import "@preview/anthorum:0.4.0" as anthorum

#anthorum.task(id: "a", text: "Sort the photos", status: "done")
#anthorum.task(id: "b", text: "Book the greenhouse")

#context {
  let open = query(<anthorum-task>).filter(t => t.value.status != "done")
  [Still to do: #open.len()]
}
```

## Functions

| Function | What it marks | Label |
| --- | --- | --- |
| `note(id:, title:, kind:, date:, tags:, aliases:, project:, properties:, transform:, body)` | the whole document; use it with `#show:` | `<anthorum-note>` |
| `ref-note(target, heading:, label:)[text]` | a link to another note, or to a section or passage of it | `<anthorum-link>` |
| `tag(name, view:)` | a tag in the text | `<anthorum-tag>` |
| `date-ref(date)[text]` | a date, such as `"2026-05-14"` | `<anthorum-date>` |
| `attachment(path, kind:)[text]` | a file that belongs to the note | `<anthorum-attachment>` |
| `passage(id:, page:, quote:, prefix:, suffix:, comment:)` | a quote from a PDF with its page number | `<anthorum-passage>` |
| `task(id:, text:, status:, priority:, due:, scheduled:, …)` | a task | `<anthorum-task>` |
| `document(body, paper:, margin:, font:, size:, heading-numbering:)` | nothing; a plain page style, for `note`'s `transform:` | none |

- A task's `status` is `todo`, `doing`, `done` or `cancelled`; its `priority`
  is `low`, `normal`, `high` or `urgent`. It also takes `project`, `remind`,
  `timezone`, `recurrence`, `dependencies`, `assignees`, `tags`, `completed`
  and `properties`.
- `ref-note` stores the link as data and shows its text unchanged. It does not
  make a clickable link, because the other note is another file.
- Change how tags and tasks look with `view:`. A tag's view gets the name; a
  task's view gets the text, the status and the priority:

```typ
#import "@preview/anthorum:0.4.0" as anthorum

#let task = anthorum.task.with(
  view: (body, status, priority) => [- #body (#status)],
)

#task(id: "c", text: "Water the seedlings", status: "doing")
```

## The app

This is the note format of [Anthorum](https://anthorum.org), a free, local
journal and notes app that keeps everything as Typst files. The package works
on its own; you don't need the app.

It was called `tylog` before. `@preview/tylog:0.3.0` stays available and
keeps working. To move a file, change the import and the `tylog.` prefix; the
records are the same, and their labels now start with `anthorum-`.

License: [MIT](LICENSE).
