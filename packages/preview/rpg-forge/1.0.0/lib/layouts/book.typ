#import "../themes/plain/theme.typ": plain
#import "../i18n/i18n.typ": translate, format-numbering
#import "../utils.typ": join-names, font-args
#import "../checks/check-book.typ": check-book
#import "common.typ": themed-document, page-background
#import "paper.typ": check-paper, paper-args
#import "../components/ornaments.typ": separator-ornament

// Places `body` across all the columns of the page, at the top or bottom of
// the current page (a float). Useful for wide tables or maps in a 2-column book.
#let full-width(placement: top, body) = place(
  placement, scope: "parent", float: true, clearance: 1em, body,
)

// Default title page content: title, theme separator, subtitle, authors, date.
// `info` is a dictionary with the keys title, subtitle, authors and date.
#let default-title-page(theme, info) = align(center + horizon, {
  set par(justify: false)
  if info.title != none {
    text(..font-args(theme, "display"), size: theme.sizes.title, fill: theme.colors.primary, weight: "bold", info.title)
  }
  block(above: 1.2em, below: 1.2em, width: 100%, separator-ornament(theme))
  if info.subtitle != none {
    text(size: theme.sizes.subtitle, fill: theme.colors.secondary, style: "italic", info.subtitle)
  }
  if info.authors.len() > 0 {
    v(2.5em)
    context text(size: theme.sizes.subtitle * 0.85, join-names(info.authors, translate("author-and")))
  }
  if info.date != none {
    v(0.6em)
    text(fill: theme.colors.muted, if type(info.date) == datetime { info.date.display() } else { info.date })
  }
})

// Title page, without header, footer or columns. A theme can draw its own
// with `components: (title-page: (theme, info) => ...)`.
#let _title-page(theme, info) = page(header: none, footer: none, columns: 1, {
  let custom = theme.at("components", default: (:)).at("title-page", default: none)
  if custom != none { custom(theme, info) } else { default-title-page(theme, info) }
  // The title page is not numbered: the next page is page 1.
  counter(page).update(0)
})

// Layout for supplements and scenarios. Use it with `#show: book.with(...)`.
#let book(
  theme: plain,
  title: none,
  subtitle: none,
  authors: (),
  date: none,
  lang: none,           // e.g. "fr"; none uses text.lang, then "en"
  custom-i18n: none,    // e.g. (fr: (npc: "Personnage")): see update-translation
  columns: 1,
  title-page: true,
  toc: false,
  paper: "a4",          // a paper name, or (width: 20cm, height: 25cm)
  orientation: auto,    // "portrait", "landscape", or auto: as the paper is
  body,
) = {
  let authors = if type(authors) == array { authors } else { (authors,) }
  check-book(theme, title, subtitle, authors, date, lang, custom-i18n, columns, title-page, toc)
  check-paper(paper, orientation)

  let colors = theme.colors

  set document(title: title, author: authors.filter(a => type(a) == str)) if type(title) == str

  set page(
    ..paper-args(paper, orientation),
    margin: theme.page.margin,
    columns: columns,
    fill: colors.paper,
    // A theme may give a function (theme => content) to follow `customize`.
    background: page-background(theme),
    header: context {
      if title != none {
        set text(size: 0.8em, fill: colors.muted)
        align(end, title)
        if theme.page.at("header-rule", default: true) {
          v(-0.6em)
          line(length: 100%, stroke: 0.4pt + colors.muted)
        }
      }
    },
    footer: context {
      set text(size: 0.85em, fill: colors.muted)
      align(center, format-numbering(translate("page-numbering"), "page", counter(page).get().first()))
    },
  )
  set std.columns(gutter: theme.page.column-gutter)

  show: themed-document.with(theme, lang: lang, custom-i18n: custom-i18n)

  if title-page {
    _title-page(theme, (title: title, subtitle: subtitle, authors: authors, date: date))
  }
  if toc {
    // Always on one column, even in a multi-column book.
    page(columns: 1, context outline(title: translate("contents")))
  }
  body
}
