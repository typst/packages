#import "config.typ"
#import "utils/core.typ"
#import "utils/style.typ" as edition
#import "utils/utils.typ"
#import "utils/flex-heading.typ"
#import "utils/lang.typ"

#import "template/heading.typ": setup-heading-rules
#import "template/table.typ": setup-table-rules
#import "template/figure.typ": setup-figure-rules
#import "template/outline.typ": setup-outline-rules
#import "template/footer.typ": setup-footer-rules

#import "external.typ"
#import "components/area.typ": area-ref

/// The template with its resolved config `self`.
#let apply-template(self, is-first, body) = {
  // Authors may be given as str, content, a dictionary with a `name` (as in
  // `title-page`), or an array of those. PDF metadata needs strings.
  let author-name(a) = utils.to-string(if type(a) == dictionary { a.at("name", default: "") } else { a })
  let authors = if self.author == none {
    none
  } else if type(self.author) == array {
    self.author.map(author-name)
  } else {
    (author-name(self.author),)
  }

  set document(
    ..(
      if type(self.title) in (str, content) {
        (title: self.title)
      }
    ),
    ..(
      if authors != none {
        (author: authors)
      }
    ),
    ..(
      if type(self.date) in (datetime,) {
        (date: self.date)
      }
    ),
  )

  set page(
    ..self.page,
    footer: setup-footer-rules(self, body),
    footer-descent: -100pt,
  ) if is-first

  lang.setup-transl-lang(self.lang)
  set text(..self.theme.text, lang: self.lang)
  // Gillius ADF marks "oe" / "ae" as required ligatures: without this,
  // "goes" prints as "gœs" in every box, table and statblock
  set text(features: (rlig: 0))

  set heading(numbering: "1.")
  show <flex-heading>: flex-heading.show-flex-heading
  show ref: area-ref
  show: body => setup-heading-rules(self, body)
  show: body => setup-outline-rules(self, body)
  show: body => setup-table-rules(self, body)
  show: body => setup-figure-rules(self, body)

  core.with-config(self, body)
}

#let dnd-template(
  is-first: true,
  title-page: none,
  ..args,
  body,
) = {
  assert(
    args.named().len() == 0,
    message: "dnd-template: configs must be positional dictionaries, e.g. `dnd-template.with(default-config-14, (lang: \"it\"))`; got named argument(s) "
      + args.named().keys().join(", "),
  )
  // The edition presets, then each dict's overrides, left to right. A nested
  // block (`is-first: false`) starts from the defaults (2024) as well: it
  // can't inherit the document's edition, because reading it needs a
  // `context` around the block, and Typst 0.15 lays out what follows a page
  // break inside a `context` with a stale result (a chapter heading inside
  // the block would get the wrong edition). Nested blocks set their `style`.
  apply-template(edition.resolve(..args.pos()), is-first, body)
}
