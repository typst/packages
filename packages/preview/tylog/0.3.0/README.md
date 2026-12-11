# TyLog for Typst

TyLog `0.3.0` emits the stable metadata labels used by the TyLog Flutter app
and repository CLI. It is deliberately small: `note`, `ref-note`, `tag`,
`date-ref`, `attachment`, `passage` and `task` provide semantics; `document` and the
configurable task/tag views provide presentation.

```typst
#import "@preview/tylog:0.3.0" as tylog
#show: tylog.note.with(id: "hello", title: "Hello")

= Hello

#tylog.task(id: "first", text: "Try TyLog")
```

TyLog vaults also ship a vendored copy for offline compilation, so the app
does not need the registry.

`ref-note` takes optional `heading:` (a section title) and `label:` (a passage id)
to link to part of a page, e.g. `#tylog.ref-note("chapter-2", heading: "Memory models")[2.3]`.
`passage(id:, page:, quote:, prefix:, suffix:, comment:)` records a marked passage from a PDF
(`<tylog-passage>` metadata) and shows it as a quote with its page number.

See [`spec/tylog-format-v1.md`](https://github.com/berlogabob/TypstSeq/blob/6fc135f6/spec/tylog-format-v1.md) for the metadata
contract and compatibility rules.

License: [MIT](LICENSE).
