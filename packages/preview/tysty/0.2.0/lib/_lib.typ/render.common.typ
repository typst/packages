#import "util.typ": _match
#import "doc.typ": current, documents
#import "indexer.typ": _lookup

#import "state.typ": _mkstate
#let file_base = _mkstate(
  "c88ae13e-b0cd-4f84-b3e8-759903558a3d",
  "",
)

#let set-base(p) = context {
  (file_base.update)(
    _ => p,
  )
}

// HTML and PDF share the rendered-document sequence.
#let entities() = query(<tysty-rendered-document>).map(item => item.value)

#let _authors(doc) = (
  doc
    .authors
    .map(a => {
      if _match(str, a) { a } else if a.home == "" { a.name } else { link(a.home, a.name) }
    })
    .join(", ")
)

#let _details(doc) = {
  let parts = ()
  if doc.authors.len() > 0 { parts.push(_authors(doc)) }
  let date = doc.date.display("[year]-[month]-[day]")
  parts.push(date)
  if doc.tags.len() > 0 {
    parts.push(doc.tags.map(t => t.name).join(", "))
  }
  parts.join(" · ")
}

// Find the document whose rendered marker precedes this native heading.
#let _heading-document(it) = {
  let marker = query(selector(<tysty-rendered-document>).before(it.location())).find(item => {
    query(selector(heading).after(item.location())).first().location() == it.location()
  })
  if marker == none { none } else { documents().find(doc => doc.id == marker.value) }
}

// Intersect the caller's target with this document group. Let Typst handle
// entry formatting, numbering, depth, links, and HTML/PDF rendering.
#let _document-outline(docs, title: none, target: heading, ..options) = {
  if docs.len() > 0 {
    let ids = docs.map(doc => doc.id)
    let locations = query(<tysty-rendered-document>)
      .filter(item => item.value in ids)
      .map(item => query(selector(heading).after(item.location())).first().location())
    let selected = selector(locations.first()).or(..locations.slice(1))
    outline(title: title, target: selector(heading).and(selected, target), ..options)
  }
}

#let _render-children(..options) = context {
  let doc = (current.get)()
  let ids = entities()
  let children = documents().filter(d => d.parent-id == doc.id and d.id != doc.id and d.id in ids)
  _document-outline(children, ..options)
}

// Keep the tag hierarchy; each node's document group is a native outline.
#let _render-tags(tree, ..options) = context {
  let ids = entities()
  let docs = documents().filter(doc => doc.id in ids)
  let render-node(node) = {
    let children = node.children.values().map(render-node)
    let tagged = docs.filter(doc => doc.tags.any(tag => tag.id == node.tag.id))
    list.item(
      strong(node.tag.name)
        + _document-outline(tagged, ..options)
        + if children.len() > 0 { list(..children) } else { [] },
    )
  }
  list(render-node(tree))
}

// Validate ancestry before constructing any breadcrumb content.
#let _breadcrumb-path(doc) = {
  let docs = documents()
  let limit = docs.len()
  let path = ()
  let node = doc
  while true {
    path.push(node)
    if path.len() > limit {
      panic("Breadcrumb path exceeds rendered document count: " + doc.id)
    }
    if node.parent-id == node.id { break }
    let parent-id = node.parent-id
    let parent = docs.find(doc => doc.id == node.parent-id)
    assert(
      parent != none,
      message: "document " + "\"" + node.id + "\"" + " references undefined parent" + "\"" + node.parent-id + "\"",
    )
    node = parent
  }
  path.rev()
}

// Both renderers attach the caller's document when one has been declared.
// The underlying indexer remains usable without document metadata.
#let lookup(label, content) = context {
  let doc = (current.get)()
  _lookup(label, content, doc_id: doc.at("id", default: auto))
}
