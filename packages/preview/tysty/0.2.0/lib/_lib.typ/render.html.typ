#import "doc.typ": current, documents
#import "indexer.typ": indexers, mkindex
#import "render.common.typ": (
  _authors, _breadcrumb-path, _heading-document, _render-children, _render-tags, entities, file_base, lookup,
)
#import "embed.typ": _embed
#import "state.typ": _mkstate

#let embed(offset: false, body) = _embed(body, offset: offset)

// This module uses Typst's built-in html; the public html namespace wraps it.
#let stylesheet = _mkstate("65a385a6-f057-42f1-b30c-a9c08aea855c", read("render.html.css"))

#let _details(doc) = {
  let parts = ()
  if doc.authors.len() > 0 { parts.push(_authors(doc)) }
  parts.push(html.time(datetime: doc.date, doc.date.display("[year]-[month]-[day]")))
  if doc.tags.len() > 0 { parts.push(doc.tags.map(t => t.name).join(", ")) }
  parts.join(" · ")
}

#let doc-heading(body, details: _details) = {
  show heading: it => context {
    let doc = _heading-document(it)
    if doc == none { return it }
    let source = html.span(class: "node-id", link((file_base.get)() + doc.file-path, "[" + doc.id + "]"))
    html.div(class: "heading-title", it + source)
    if details != none { html.div(class: "details", details(doc)) }
  }
  body
}

// Navigation uses plain links: rendering a menu must not create backlinks.
#let _navigation(doc) = context {
  let entries = indexers()
  let ids = entities()
  let pos = ids.position(id => id == doc.id)
  let links = ()
  if pos != none and pos > 0 {
    links.push(link(entries.find(index => index.label == ids.at(pos - 1)).loc, [Previous]))
  }
  if doc.parent-id != doc.id and entries.any(index => index.label == doc.parent-id) {
    links.push(link(entries.find(index => index.label == doc.parent-id).loc, [Parent]))
  }
  if pos != none and pos + 1 < ids.len() {
    links.push(link(entries.find(index => index.label == ids.at(pos + 1)).loc, [Next]))
  }
  if links.len() > 0 {
    html.nav(class: "nav", aria-label: "Note navigation", links.join(" · "))
  } else {
    []
  }
}

#let _breadcrumbs(doc) = context {
  let entries = indexers()
  let docs = documents()
  let path = _breadcrumb-path(doc)
  let crumbs = path.map(node => {
    if entries.any(index => index.label == node.id) {
      link(entries.find(index => index.label == node.id).loc, node.title)
    } else { node.title }
  })
  html.nav(class: "breadcrumbs", aria-label: "Breadcrumb", crumbs.join(" / "))
}

// Covers are presentation only, outside the primary-index reading sequence.
#let mkcover() = context {
  let doc = (current.get)()
  html.header(class: "cover", mkindex(doc.id, [
    #if doc.cover_image.variant in ("path", "data") {
      image(doc.cover_image.payload, alt: "Cover image")
    }
    #heading(doc.title)
    #if doc.abstract != "" { html.p(class: "abstract", doc.abstract) }
  ]))
}

// new-page is accepted for shared PDF/HTML source; HTML flows continuously.
#let mkdoc(new-page: true, cover: false, ssg: false, content) = context {
  let scope = here()
  let doc = (current.get)()
  [#metadata(doc.id) <tysty-rendered-document>]
  let article = html.article(class: "node", [
    #if cover {
      mkcover()
    } else {
      mkindex(doc.id, heading(doc.title))
    }
    #if not ssg { _navigation(doc) }
    #if not ssg { _breadcrumbs(doc) }
    #content
  ])
  if ssg {
    html.div(class: "page", [
      #html.header(class: "topbar", [#_navigation(doc) #_breadcrumbs(doc)])
      #html.div(class: "layout", [
        #article
        #html.aside(class: "page-outline", outline(
          title: none,
          target: heading.where(outlined: true).within(scope),
        ))
      ])
    ])
  } else {
    article
  }
}

#let render-children(..options) = {
  html.section(class: "children", _render-children(..options))
}

#let render-tags(tree, ..options) = {
  html.section(class: "tags", _render-tags(tree, ..options))
}

// Inline CSS makes single-file HTML portable. Bundle pages link the shared asset.
#let chrome(body, title: "Notebook", lang: "en", css: none, css-href: none) = {
  if css != none { (stylesheet.update)(css) }
  context {
    html.html(lang: lang, [
      #html.head([
        #html.meta(charset: "utf-8")
        #html.meta(name: "viewport", content: "width=device-width, initial-scale=1")
        #html.title(title)
        #if css-href == none {
          html.style((stylesheet.final)())
        } else {
          html.link(rel: "stylesheet", href: css-href)
        }
      ])
      #html.body(html.main(class: "tysty", body))
    ])
  }
}

// Paths are relative to the output bundle, independent of document IDs.
// Each page restores the caller's current-document scope.
#let page(path, body, title: "Notebook", lang: "en") = {
  assert(
    path.ends-with(".html")
      and not path.starts-with("/")
      and path.split("/").all(p => p != ".." and p != "." and p != ""),
    message: "HTML page path must be a relative .html path without dot segments",
  )
  let css-href = "../" * (path.split("/").len() - 1) + "tysty.css"
  document(path, title: title)[
    #(current.enter)()
    #chrome(body, title: title, lang: lang, css-href: css-href)
    #(current.leave)()
  ]
}

// Use as #show: html.bundle with --features html,bundle --format bundle.
#let bundle(body) = context {
  asset("tysty.css", bytes((stylesheet.final)()))
  body
}
#import "render.html.calendar.typ": mkagenda, mkcalendar, mktimeline
