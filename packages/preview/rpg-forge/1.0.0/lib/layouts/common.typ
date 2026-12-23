// Styles shared by every layout (book, gm-screen): text, paragraphs, tables,
// headings, language and active theme. Page settings stay in each layout.
#import "../theme/state.typ": set-theme
#import "../utils.typ": font-args
#import "../i18n/i18n.typ": set-language, update-translation
#import "../components/tables.typ": table-style

#let themed-document(theme, lang: none, custom-i18n: none, body) = {
  let colors = theme.colors

  set text(font: theme.fonts.body, size: theme.sizes.body, fill: colors.ink)
  set text(lang: lang) if lang != none
  set par(justify: true, leading: 0.6em, spacing: 0.9em)
  show raw: set text(font: theme.fonts.mono)

  // Plain tables get the theme look (striped rows, no lines).
  set table(..table-style(theme))

  // Lists: a theme can replace the bullets (content, one per nesting level,
  // e.g. SVG images) and the numbers of numbered lists.
  let ornaments = theme.at("ornaments", default: (:))
  let resolve(value) = if type(value) == function { value(theme) } else { value }
  let markers = resolve(ornaments.at("list-markers", default: auto))
  let numbering = resolve(ornaments.at("enum-numbering", default: auto))
  show: body => {
    set list(marker: markers) if markers != auto
    set enum(numbering: numbering) if numbering != auto
    body
  }

  // Term lists (`/ Term: description`): a theme can style the term, the
  // separator after it and the hanging indent of the following lines.
  //   ornaments: (terms: (term: t => text(fill: red, t), separator: [ — ]))
  // Missing keys keep the default: the term in the heading font and primary colour.
  let terms-style = (
    term: t => text(font: theme.fonts.heading, fill: colors.primary, t),
    separator: h(0.6em),
    indent: 0pt,
    hanging-indent: 1.2em,
  ) + resolve(ornaments.at("terms", default: (:)))
  set terms(separator: terms-style.separator, indent: terms-style.indent,
    hanging-indent: terms-style.hanging-indent)
  // The styled item carries a label so that the rule does not apply to it again.
  show terms.item: it => if it.at("label", default: none) == <rpg-forge-term> { it } else {
    [#terms.item((terms-style.term)(it.term), it.description)<rpg-forge-term>]
  }

  // Headings
  show heading: set text(..font-args(theme, "heading"), fill: colors.primary)
  show heading: set par(justify: false)
  show heading.where(level: 1): set text(size: theme.sizes.h1)
  show heading.where(level: 2): set text(size: theme.sizes.h2)
  show heading.where(level: 3): set text(size: theme.sizes.h3, fill: colors.secondary)
  show heading.where(level: 1): it => block(
    width: 100%, above: 1.6em, below: 1em, sticky: true,
    inset: (bottom: 0.25em),
    stroke: if theme.ornaments.at("heading-rule", default: false) { (bottom: 0.7pt + colors.primary) },
    it.body,
  )
  // A theme can draw its own headings: components: (heading: (theme, it) => ...).
  // The set rules above (font, colour, size) still apply.
  let custom-heading = theme.at("components", default: (:)).at("heading", default: none)
  show heading: it => if custom-heading != none { custom-heading(theme, it) } else { it }

  set-language(lang)
  if custom-i18n != none { update-translation(custom-i18n) }
  set-theme(theme)

  body
}

// The page background of a theme: `page.background`, then `page.border` (the
// frame of the page). Each is a function theme => content, content, or none.
// With a `backdrop` fill, the backdrop is drawn between the two, in the shape
// given by `page.backdrop-shape` (a function (theme, fill) => content), or by
// default as a rounded rectangle just outside the margins.
#let page-background(theme, backdrop: none, margin: 1.5cm) = {
  let layer(value) = if type(value) == function { value(theme) } else { value }
  layer(theme.page.background)
  if backdrop != none {
    let shape = theme.page.at("backdrop-shape", default: none)
    if shape != none { shape(theme, backdrop) } else {
      let edge = calc.max(0pt, margin - 0.5cm)
      place(top + left, dx: edge, dy: edge, rect(width: 100% - 2 * edge, height: 100% - 2 * edge,
        radius: 4pt, fill: backdrop, stroke: none))
    }
  }
  layer(theme.page.at("border", default: none))
}
