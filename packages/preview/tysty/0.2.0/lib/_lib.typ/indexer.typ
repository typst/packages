// typst-mode: indexer.typ
// Index / lookup: `mkindex` records a label at the current location in the
// document; `lookup` turns that label back into a clickable link to the
// spot. This powers things like an index or cross-references.

#import "record.typ": impl_record, record
#import "enum.typ": enumerator

#let _ctx = enumerator(
  doc: str,
  null: record(),
)
#let _ctx = (
  _ctx
    + (
      null: (_ctx.null)(),
    )
)

#let _backlink = record(
  label: str,
  loc: location,
  content: content,
  ctx: _ctx,
)

#let _indexer = record(
  label: str,
  loc: location,
  content: content,
)

#let _indexer = impl_record(
  _indexer,
  // Build a link to the recorded location, shown as `content`.
  lookup: (self, content) => context {
    link(self.loc, content)
  },
)

#let mkindex(label, content) = {
  context {
    let loc = here()
    let index = (_indexer.new)(
      label: label,
      loc: loc,
      content: content,
    )

    [#metadata(index) <typst-mode-index-label>]
    content
  }
  context {
    let matches = query(<typst-mode-index-label>).filter(x => x.value.label == label)
    assert(matches.len() <= 1, message: "ERROR: duplicate label: `" + label + "`")
  }
}

// Look up a previously registered label and render a link to it.
#let _lookup(label, content, doc_id: auto) = context {
  let loc = here()
  let matches = query(<typst-mode-index-label>).filter(x => x.value.label == label)
  assert(matches.len() > 0, message: "ERROR: unknown label: `" + label + "`")
  let cont = matches.first().value

  let backlink = (_backlink.new)(
    label: label,
    loc: loc,
    content: content,
    ctx: if doc_id == auto { _ctx.null } else { (_ctx.doc)(doc_id) },
  )
  [#metadata(backlink)<tysty-index-lookup>]

  (cont.lookup)(content)
}

#let backlinks() = {
  query(<tysty-index-lookup>).map(item => item.value)
}

#let backlinkref(label) = {
  query(<tysty-index-lookup>).map(item => item.value).filter(x => x.label == label)
}

// Return index records in document order.
#let indexers() = {
  query(<typst-mode-index-label>).map(item => item.value)
}
