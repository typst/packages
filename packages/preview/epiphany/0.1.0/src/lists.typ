// The contents' entry style, and lists of figures, tables and algorithms with a short title per
// entry (`brief`). `report` draws the contents and, with `report(lists: ...)`, the lists after it.

#import "theme.typ": theme, web

// True while the entries of a list are laid out, so that `brief` shows its short form there.
#let in-list = state("epiphany-in-list", false)

/// A caption with a short form for the lists, `caption: brief([Short title], [The full caption.])`:
/// the figure shows the full caption, and the list of figures (or tables, or algorithms) the short
/// title. Without `brief`, a list shows the whole caption.
#let brief(short, long) = context if in-list.get() { short } else { long }

// One entry of the contents or of a list in the PDF: the number in the accent colour in a column of
// its own, the title in the body colour, a faint leader and the page in the muted colour. HTML keeps
// Typst's own entries (a link in a list item), which web/epiphany.css styles.
#let list-entry(it) = context if web() { it } else {
  let t = theme()
  let el = it.element
  let number = if el.func() == heading { it.prefix() } else { numbering(el.numbering, ..el.counter.at(el.location())) }
  // The document tints every link; in an entry only the number is tinted.
  show link: set text(fill: black)
  link(el.location(), grid(
    columns: (1.9em, 1fr),
    text(fill: t.accent, weight: "semibold", number),
    [#it.body() #box(width: 1fr, it.fill) #text(fill: t.muted, it.page())],
  ))
}

// The list of every captioned figure of `kind` (`image`, `table`, `"algorithm"`), under `title`.
#let figure-list(kind, title) = {
  in-list.update(true)
  show outline.entry: list-entry
  outline(title: title, target: figure.where(kind: kind), indent: 0pt)
  in-list.update(false)
}
