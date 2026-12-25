// Shared helpers: blank-page handling, outline state and small user functions.

// True while the table of contents, a list of figures etc. or a page header
// is typeset. Used to switch to short captions and to ignore acronyms there.
#let in-outline = state("uni-weimar-in-outline", false)

#let outline-mode(body) = {
  in-outline.update(true)
  body
  in-outline.update(false)
}

// Like LaTeX's \cleardoublepage: continue on the next right-hand page. The two
// markers allow the page header and footer to recognize the blank page.
#let clear-to-right-page() = {
  [#metadata(none)<uni-weimar-blank-from>]
  pagebreak(weak: true, to: "odd")
  [#metadata(none)<uni-weimar-blank-to>]
}

// Whether the given physical page was only inserted by `clear-to-right-page`.
#let is-blank-page(page) = {
  let from = query(<uni-weimar-blank-from>)
  let to = query(<uni-weimar-blank-to>)
  from.zip(to).any(((a, b)) => (
    a.location().page() < page and page < b.location().page()
  ))
}

// The formatted page number at a location, e.g. "iv" or "12".
#let page-number-at(loc) = {
  let pattern = loc.page-numbering()
  if pattern == none { pattern = "1" }
  numbering(pattern, ..counter(page).at(loc))
}

// Dotted line between an entry and its page number.
#let dot-leaders = box(
  width: 1fr,
  inset: (left: 0.5em, right: 0.3em),
  align(right, repeat(gap: 0.5em, justify: false)[.]),
)

/// Caption with a short version for the list of figures, tables or listings.
#let short-caption(short, long) = context {
  if in-outline.get() { short } else { long }
}

/// Places the content on its own landscape page(s) without a page header.
#let landscape(body) = page(
  flipped: true,
  margin: (top: 30mm, bottom: 25mm, x: 30mm),
  header: none,
  body,
)
