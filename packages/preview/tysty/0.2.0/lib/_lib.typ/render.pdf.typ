#import "doc.typ": _core_doc, current, documents
#import "types.typ": author
#import "indexer.typ": backlinks, indexers, mkindex
#import "state.typ": _mkstate
#import "util.typ": _match
#import "embed.typ": _embed
#import "render.common.typ": (
  _breadcrumb-path, _details, _heading-document,
  _render-children as render-children, _render-tags as render-tags, entities, file_base, lookup,
)

#let embed(offset: true, body) = _embed(body, offset: offset)

#let _meta-color = rgb("#999")
#let _nav-color = rgb("#555")
#let _taxon-color = rgb("#555")

#let doc-heading(body, details: _details) = {
  show heading: it => context {
    let doc = _heading-document(it)
    if doc == none { return it }
    let source = h(0.5em) + text(size: 0.9em, fill: rgb("#888"), underline(
      stroke: (thickness: 0.5pt, dash: ("dot", 1pt)),
      link((file_base.get)() + doc.file-path, "[" + doc.id + "]"),
    ))
    block({
      show block: item => item.body
      it + source
    })
    if details != none {
      block(above: 0.3em, below: 0.6em, text(size: 8pt, fill: _meta-color, details(doc)))
    }
  }
  body
}

#let _content-to-text(body) = {
  if _match(str, body) {
    return body
  }
  if body.has("text") {
    return body.text
  }
  if body.has("children") {
    return body.children.map(_content-to-text).join("")
  }
  ""
}

#let _truncate-middle(body, max: 20) = {
  let chars = _content-to-text(body).clusters()
  if chars.len() <= max {
    return body
  }
  let left = calc.ceil((max - 1) / 2)
  let right = max - 1 - left
  chars.slice(0, left).join() + "…" + chars.slice(chars.len() - right).join()
}

// Render using metadata already resolved by the caller.
#let _cover(doc, body: auto) = {
  assert("id" in doc, message: "Call meta before mkcover")
  pagebreak(weak: true)
  mkindex(doc.id, align(center)[
    #if body == auto {
      [
        #v(1fr)
        #if doc.cover_image.variant in ("path", "data") {
          image(doc.cover_image.payload, width: 60%)
          v(1em)
        }
        #heading(doc.title)
        #v(1em)
        #if doc.abstract != "" { block(above: 2em, doc.abstract) }
        #v(1fr)

      ]
    } else if _match(content, body) {
      body
    } else {
      panic("Must provide body content")
    }

    #set document(
      title: doc.title,
      author: doc.authors.map(v => if _match(str, v) {
        v
      } else {
        v.name
      }),
      date: doc.date,
      description: doc.description,
      keywords: doc.keywords,
    )
  ])
  pagebreak(weak: true)
}

#let mkcover() = context { _cover((current.get)()) }

// Render the current note and register its id as a global index label.
#let mkdoc(new-page: true, cover: false, content) = context {
  let doc = (current.get)()
  [#metadata(doc.id) <tysty-rendered-document>]
  assert("id" in doc, message: "Call meta before mkheading")
  if new-page { pagebreak(weak: true) }
  if cover {
    _cover(doc)
  } else {
    mkindex(doc.id, heading(doc.title))
  }
  content
}

#let chrome(body) = {
  set page(
    paper: "a4",
    margin: (
      x: 2em,
      top: 4em,
      bottom: 3em,
    ),
    header: context {
      let doc = (current.get)()
      if _match(_core_doc, doc) {
        let entries = indexers()
        let ids = entities()
        let pos = ids.position(id => id == doc.id)

        let nav = ()
        let tocs = query(outline)
        if tocs.len() > 0 {
          nav.push(link(tocs.first().location(), "[toc]"))
        }
        if pos != none and pos > 0 {
          nav.push(link(entries.find(index => index.label == ids.at(pos - 1)).loc, "[prev]"))
        }
        if pos != none and pos + 1 < ids.len() {
          nav.push(link(entries.find(index => index.label == ids.at(pos + 1)).loc, "[next]"))
        }

        let parts = (doc.title, doc.date.display("[year]-[month]-[day]"))

        let path = _breadcrumb-path(doc)
        let breadcrumbs = path.map(node => {
          let title = _truncate-middle(node.title)
          if entries.any(index => index.label == node.id) {
            link(entries.find(index => index.label == node.id).loc, title)
          } else {
            title
          }
        })

        grid(
          columns: (auto, 1fr),
          gutter: 1em,
          row-gutter: 4pt,
          text(size: 9pt, fill: _nav-color, align(left, nav.join(" "))),
          text(size: 9pt, fill: _meta-color, align(right, parts.join(" · "))),

          grid.cell(
            colspan: 2,
            text(size: 7pt, fill: _meta-color, breadcrumbs.join(" > ")),
          ),
        )
      }
    },
  )
  body
}
#import "render.pdf.calendar.typ": mkagenda, mkcalendar, mktimeline
