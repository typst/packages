#import "../utils/core.typ"
#import "../utils/style.typ" as edition
#import "../utils/utils.typ"
#import "../utils/lang.typ"

/// Notices that licenses and policies ask you to print, by name, for
/// `credits-page(legal: ..)`. Their wording is set by the licensor: keep it
/// as is, and check it against the source before publishing.
/// `title` is the name of your work (for "fan-content").
#let legal-notices = (
  // Creative Commons attribution asked by the SRD 5.1
  "srd-5.1": title => [This work includes material taken from the System Reference Document 5.1 (“SRD 5.1”) by Wizards of the Coast LLC and available at #link("https://dnd.wizards.com/resources/systems-reference-document"). The SRD 5.1 is licensed under the Creative Commons Attribution 4.0 International License available at #link("https://creativecommons.org/licenses/by/4.0/legalcode").],
  // Creative Commons attribution asked by the SRD 5.2.1
  "srd-5.2.1": title => [This work includes material from the System Reference Document 5.2.1 (“SRD 5.2.1”) by Wizards of the Coast LLC, available at #link("https://www.dndbeyond.com/srd"). The SRD 5.2.1 is licensed under the Creative Commons Attribution 4.0 International License, available at #link("https://creativecommons.org/licenses/by/4.0/legalcode").],
  // the notice asked by the Wizards of the Coast Fan Content Policy
  "fan-content": title => [#title is unofficial Fan Content permitted under the Fan Content Policy. Not approved/endorsed by Wizards. Portions of the materials used are property of Wizards of the Coast. ©Wizards of the Coast LLC.],
)

/// The credits page, as page 2 of a book: a page of its own, without footer.
/// Looks in `theme.credits-page`.
///
/// - title (auto, content, none): the page title; `auto`: "Credits" in the document's language.
/// - credits (array, dictionary): `(role: names)` (one group), or an array of groups
///   (dictionaries), of `(role, names)` pairs, of `(role:, names:, sep:)` credits
///   (`sep` between them; `auto`: a colon in the role's style; e.g. `linebreak()`), of content (a group
///   title) and of `none` (a break between groups). Names: content, a string or an array of them.
/// - cover (content, none): about the cover art, after an "On the Cover" label.
/// - disclaimer (content, none): after a "Disclaimer" label.
/// - legal (content, str, array): at the bottom of the page: your own text, the
///   name of a notice in `legal-notices` ("srd-5.1", "srd-5.2.1", "fan-content"), or an array of those.
/// - work (auto, content): the name of the work in the notices; `auto`: the document's `title`.
/// - body (content): optional, anything else after the credits.
#let credits-page(
  config: (:),
  style: auto,
  title: auto,
  credits: (),
  cover: none,
  disclaimer: none,
  legal: (),
  work: auto,
  ..body,
) = core.fn-wrapper(self => {
  let cfg = edition.group(self, "credits-page", style: style, config: config)
  assert(
    cfg.layout in ("run-in", "stacked"),
    message: "credits-page: layout must be \"run-in\" or \"stacked\", got " + repr(cfg.layout),
  )
  let styled(c, body) = text(..c.text, utils.maybe-apply-style(c.at("text-style", default: none), body))
  let names-of(n) = if type(n) == array { n.map(x => [#x]).join(", ") } else { [#n] }

  // Credits come in groups, with space between them: a dictionary is a
  // group; in an array, a `(role, names)` pair or a `(role:, names:, sep:)`
  // dictionary is a credit, any other dictionary a group, content a group
  // title, `none` a break between groups.
  let groups = ((),)
  let new-group() = if groups.last().len() > 0 { groups.push(()) }
  let items = if type(credits) == dictionary { (credits,) } else { credits }
  for e in items {
    if e == none {
      if groups.last().len() > 0 { groups.push(()) }
    } else if type(e) == dictionary and "role" in e {
      groups.last().push(e)
    } else if type(e) == dictionary {
      if groups.last().len() > 0 { groups.push(()) }
      groups.last() += e.pairs().map(((r, n)) => (role: r, names: n))
      groups.push(())
    } else if type(e) == array {
      assert(e.len() == 2, message: "credits-page: each credit is a (role, names) pair, got " + repr(e))
      groups.last().push((role: e.at(0), names: e.at(1)))
    } else {
      if groups.last().len() > 0 { groups.push(()) }
      groups.last().push((title: e))
    }
  }
  let groups = groups.filter(g => g.len() > 0)

  let entry(e) = {
    if "title" in e { return block(sticky: true, below: cfg.spacing, styled(cfg.role, e.title)) }
    let role = [#e.role]
    let names = styled(cfg.names, names-of(e.names))
    if cfg.layout == "run-in" {
      // `auto`: a colon, styled as the role
      let sep = e.at("sep", default: auto)
      let head = if sep == auto { styled(cfg.role, [#role:]) + [ ] } else { styled(cfg.role, role) + sep }
      block(below: cfg.spacing, par(hanging-indent: cfg.indent, justify: false, leading: cfg.spacing, head + names))
    } else {
      block(below: cfg.spacing + 0.3em, breakable: false, {
        block(below: 0.2em, styled(cfg.role, role))
        names
      })
    }
  }
  let credits-body = groups.map(g => block(below: cfg.group-spacing, g.map(entry).join())).join()

  // balanced columns: the credits flow from one into the next (a credit can
  // continue in the next column, as in printed books)
  let n = calc.max(1, cfg.columns)
  let credits-block = if groups.len() == 0 { none } else if n == 1 { credits-body } else {
    layout(size => {
      let col-width = (size.width - (n - 1) * cfg.gutter) / n
      let total = measure(block(width: col-width, credits-body)).height
      // a column can end up to a line taller than the average
      let line = measure(text(..cfg.text, [Xg])).height * 1.6
      let h = total / n + line
      if h > size.height {
        // longer than a page: let the columns flow across pages
        return columns(n, gutter: cfg.gutter, credits-body)
      }
      block(height: h, width: 100%, columns(n, gutter: cfg.gutter, credits-body))
    })
  }

  let work = if work != auto { work } else if self.title != none { self.title } else { [This work] }
  let legal = if type(legal) == array { legal } else { (legal,) }
  let notice(it) = if type(it) == str {
    assert(
      it in legal-notices,
      message: "credits-page: unknown notice " + repr(it) + "; known: " + legal-notices.keys().map(repr).join(", ") + " (or give your own text)",
    )
    legal-notices.at(it)(work)
  } else { it }

  page(footer: none, header: none)[
    #set text(..cfg.text)
    #set par(justify: true)
    #let page-title = if title == auto { lang.tr("credits") } else { title }
    #if page-title != none { block(below: 1em, styled(cfg.title, page-title)) }
    #credits-block
    #if cover != none {
      block(above: 1.4em)[#styled(cfg.label, [#lang.tr("on-the-cover"):]) #cover]
    }
    #if disclaimer != none {
      block(above: 1.2em)[#styled(cfg.label, [#lang.tr("disclaimer"):]) #disclaimer]
    }
    #body.pos().join()
    #if legal.len() > 0 {
      v(1fr)
      set text(..cfg.legal.text)
      set par(justify: true, spacing: cfg.legal.spacing)
      legal.map(notice).map(p => par(p)).join()
    }
  ]
})
