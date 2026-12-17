// The page, type and title block of a document, installed with `#show: report.with(...)`, and the
// appendix rule. In HTML the title block, abstract and contents become an <article class="ep-doc">
// with a <header>, a section and a <nav>; page and type settings are left to web/epiphany.css.

#import "theme.typ": default-theme, theme, theme-state, web
#import "environments.typ": environment-rules
#import "lists.typ": figure-list, list-entry

/// The web version's address, for the links under `live` figures in the PDF; set by
/// `report(url: ...)`.
#let url-state = state("epiphany-url", none)

// A colour as CSS, for the custom properties a document's theme overrides on the web.
#let css-colour(c) = if type(c) == color { c.to-hex() } else { str(c) }

/// The document: title block, abstract and contents, then `body`.
///
/// - `authors`: an array of `(name: ..., affiliation: ...)`; `affiliation` is optional.
/// - `theme`: overrides entries of `default-theme`, e.g. `(accent: rgb("#5b3f8c"))`. In HTML the
///   overridden entries become CSS custom properties (`--ep-accent`), so the web version follows.
/// - `fonts`: the body, math and mono font families, e.g. `(body: "Hanken Grotesk")`. The PDF is
///   set in them; on the web they lead the CSS font stacks (the reader's browser needs the fonts).
/// - `lists`: the lists that follow the contents, as `(kind, title)` pairs, e.g.
///   `((image, [Figures]), (table, [Tables]), ("algorithm", [Algorithms]))`. In the PDF they share
///   a page of their own, in two columns; on the web they fold away under the contents. Each entry
///   shows its figure's short title (`brief`).
/// - `url`: the web version's address; each `live` figure in the PDF links to it.
/// - `web`: options for HTML output. `standalone` (default `true`) puts the package's stylesheet
///   and live-figure runtime into the document, so the HTML file works on its own; a site that
///   styles documents itself passes `false` and includes web/epiphany.css and web/live.js.
///   `pdf` is the address of the PDF version, offered as a download under the title. `styles`
///   and `scripts` are addresses of more stylesheets and module scripts (a document's live
///   figures).
#let report(
  title: none,
  subtitle: none,
  authors: (),
  date: none,
  abstract: none,
  theme: (:),
  fonts: (:),
  lists: (),
  url: none,
  web: (:),
  body,
) = {
  let t = default-theme + theme
  let f = (body: "Libertinus Serif", math: "New Computer Modern Math", mono: "DejaVu Sans Mono") + fonts
  let w = (standalone: true, pdf: none, styles: (), scripts: ()) + web
  theme-state.update(t)
  url-state.update(url)
  // The PDF's author metadata takes plain strings; names may be given as content.
  let plain(it) = if type(it) == str { it } else if it.has("text") { it.text } else { "" }
  // No build timestamp in the PDF, so an unchanged source compiles to identical bytes.
  set document(title: title, author: authors.map(a => plain(a.name)), date: none)
  set heading(numbering: "1.1")
  show figure: environment-rules
  // A table's caption goes above it, where a reader looks first and where it stays with the
  // table's start when the table runs onto the next page.
  show figure.where(kind: table): set figure.caption(position: top)

  context if target() == "html" {
    if w.standalone {
      html.elem("style", read("../web/epiphany.css"))
      html.elem("script", attrs: (type: "module"), read("../web/live.js"))
    }
    for href in w.styles { html.elem("link", attrs: (rel: "stylesheet", href: href)) }
    for src in w.scripts { html.elem("script", attrs: (type: "module", src: src)) }
    // Only what the document overrides becomes a custom property; the stylesheet's own values,
    // light and dark, stand for the rest.
    let props = theme.pairs().map(((k, v)) => "--ep-" + k + ": " + css-colour(v))
    props += fonts.pairs().map(((k, v)) => "--ep-font-" + k + ": \"" + v + "\"")
    let attrs = (class: "ep-doc")
    if props.len() > 0 { attrs.insert("style", props.join("; ")) }
    html.elem("article", attrs: attrs, {
      html.elem("header", attrs: (class: "ep-head"), {
        html.elem("h1", attrs: (class: "ep-title"), title)
        if subtitle != none { html.elem("p", attrs: (class: "ep-subtitle"), subtitle) }
        html.elem("p", attrs: (class: "ep-byline"), {
          authors.map(a => [#a.name#if "affiliation" in a [, #a.affiliation]]).join([ · ])
          if date != none [ · #date]
        })
        if w.pdf != none {
          html.elem("p", attrs: (class: "ep-actions"),
            html.elem("a", attrs: (class: "ep-button ep-pdf", href: w.pdf, download: ""))[Download PDF])
        }
      })
      if abstract != none { html.elem("section", attrs: (class: "ep-abstract"), abstract) }
      html.elem("nav", attrs: (class: "ep-toc"), outline(depth: 1))
      if lists.len() > 0 {
        html.elem("details", attrs: (class: "ep-lists"), {
          html.elem("summary", lists.map(((_, list-title)) => list-title).join[, ])
          for (kind, list-title) in lists { figure-list(kind, list-title) }
        })
      }
      body
    })
  } else {
    set page(
      paper: "a4",
      margin: (x: 2.4cm, top: 2.6cm, bottom: 2.4cm),
      numbering: "1",
      header: context {
        if counter(page).get().first() > 1 {
          set text(8pt, fill: t.muted)
          title
          h(1fr)
          counter(page).display()
        }
      },
      footer: [],
    )
    set text(font: f.body, size: 10.5pt, lang: "en")
    set par(justify: true, leading: 0.6em, spacing: 1em)
    show math.equation: set text(font: f.math)
    show raw: set text(font: f.mono, size: 0.88em)
    show link: set text(fill: t.accent)
    show ref: set text(fill: t.accent)

    show heading: set block(above: 1.4em, below: 0.7em)
    show heading.where(level: 1): set text(13.5pt, fill: t.accent)
    show heading.where(level: 2): set text(11pt, fill: t.accent)

    set table(stroke: (x, y) => if y == 0 { (bottom: 0.7pt) } else { (bottom: 0.3pt + luma(200)) })
    show table.cell.where(y: 0): set text(weight: "bold")
    show table.cell: set par(justify: false)
    show table.cell: set text(hyphenate: false)
    show figure.caption: set text(9pt)
    show figure: set block(breakable: true)

    align(center)[
      #set par(justify: false)
      #set text(hyphenate: false)
      #text(19pt, weight: "bold", title)
      #if subtitle != none {
        v(0.2em)
        text(11.5pt, fill: t.muted, subtitle)
      }
      #v(0.8em)
      #authors.map(a => [#a.name #if "affiliation" in a [\ #text(9pt, fill: t.muted, a.affiliation)]]).join(h(3em))
      #if date != none {
        v(0.4em)
        text(9pt, fill: t.muted, date)
      }
    ]
    if abstract != none {
      v(0.6em)
      block(inset: (x: 2em))[
        #set text(9.5pt)
        #text(weight: "bold")[Abstract.] #abstract
      ]
    }
    v(0.4em)
    set outline.entry(fill: text(fill: luma(185), repeat(gap: 0.3em)[.]))
    block(inset: (x: 2em))[
      #set text(9.5pt)
      #show outline.entry: list-entry
      #outline(depth: 1, indent: 0pt)
    ]
    if lists.len() > 0 {
      pagebreak(weak: true)
      set text(9pt)
      show heading: set block(above: 0.2em, below: 0.6em)
      columns(2, gutter: 1.8em, for (kind, list-title) in lists {
        figure-list(kind, list-title)
        v(0.8em)
      })
      pagebreak(weak: true)
    }
    body
  }
}

/// Makes every later section an appendix: lettered (A, A.1) and referred to as "Appendix A".
/// Install it with `#show: appendix` after the main text.
#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  body
}
