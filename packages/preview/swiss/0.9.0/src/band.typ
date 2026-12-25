// Headers and footers: one shared band with three slots on the grid.
//
// Every template describes its header and footer as slots, left, middle
// and right, and passes the document's `header:` / `footer:` argument
// through `slots()`:
//   auto        the template's own header or footer
//   none        no header or footer
//   (..)        a dictionary that replaces only the slots it names, e.g.
//               (left: logo, right: [Acme AG]); `first: true` also shows it
//               on the first page
//   content     replaces the text; the page number stays
//
// The values below (`logo`, `page-number`, …) can go into any slot, alone
// or inside text: `right: [Page #page-number of #page-count]`.

#import "tokens.typ": theme, u, leading
#import "grid.typ": span-row-with
#import "components.typ": hrule-with, md
#import "i18n.typ": format-date

// ---- Logo -------------------------------------------------------------------

/// The logo as an image: none | path(..) (scaled to `height`) | content
/// (used as it is). `who` names the template in the error message.
#let logo-image(logo, height, who: "swiss") = {
  if logo == none { none }
  else if type(logo) == content { logo }
  else if type(logo) == str {
    panic(who + ": pass the logo as path(\"" + logo + "\") or image(..), not as a string")
  }
  else { image(logo, height: height, alt: "Logo") }
}

/// The document's logo (the template's `logo:` or `tokens.logo`), one unit
/// tall, its top on the cap height of the text around it.
#let logo = context {
  let t = theme.get()
  if t.at("logo", default: none) == none { return }
  let img = logo-image(t.logo, u(t, 1))
  let h = measure(img).height
  box(baseline: h - t.cap * 1em, img)
}

// ---- Values for the slots -------------------------------------------------

/// The current page number, in the page numbering of the document.
#let page-number = context counter(page).display()

/// The number of pages.
#let page-count = context str(counter(page).final().first())

/// The title of the current chapter (the last level-1 heading so far).
#let chapter = context {
  let pg = here().page()
  // parts (`part[..]`) group chapters; the running head names the chapter
  let all = query(heading.where(level: 1)).filter(h => h.outlined and not (h.has("label") and h.label == <swiss-part>))
  let on-page = all.filter(h => h.location().page() == pg)
  let before = all.filter(h => h.location().page() < pg)
  if on-page.len() > 0 { on-page.first().body }
  else if before.len() > 0 { before.last().body }
}

/// The document title.
#let doc-title = context document.title

/// Today's date, in the document language.
#let today = context format-date(theme.get(), auto)

// ---- Slots --------------------------------------------------------------------

#let _keys = ("left", "middle", "right", "first")

/// Resolve a template's `header:` / `footer:` argument against its default
/// slots. Returns none (no band) or a dictionary with all four keys.
///   value:   auto | none | dictionary | content (see the top of the file)
///   default: the template's own slots, e.g. (left: title, right: number)
///   keep:    the slot plain content leaves in place ("right" for footers
///            with a page number)
#let slots(value, default, who: "swiss", kind: "footer", keep: none) = {
  let base = (left: none, middle: none, right: none, first: kind == "footer") + default
  if value == auto { return base + (custom: false) }
  if value == none or value == false { return none }
  if type(value) == dictionary {
    for key in value.keys() {
      if key not in _keys {
        panic(who + ": " + kind + " has no slot " + repr(key) + "; use left, middle, right or first")
      }
    }
    return base + value + (custom: true)
  }
  if type(value) in (content, str) {
    let out = (left: none, middle: none, right: none, first: base.first, custom: true)
    if kind == "header" { out.middle = md(value) } else { out.left = md(value) }
    if keep != none { out.insert(keep, base.at(keep)) }
    return out
  }
  panic(who + ": " + kind + " must be auto, none, a dictionary of slots (left, middle, right, first) or content, got " + repr(value))
}

// ---- Drawing ----------------------------------------------------------------

/// Draw a band. `spans`: grid columns of the left and the right slot; the
/// middle slot takes the rest. An empty slot lends its columns to the slot
/// before it. `mirror` swaps the slots (two-sided documents).
///   rule:  "hair" | "regular" | none; the rule sits on the side of the text
///   gap:   space between rule and text
///   fill:  text colour (default grey)
#let band(t, s, spans: (left: 3, right: 2), kind: "footer", mirror: false,
          rule: "hair", gap: auto, fill: auto) = {
  if s == none { return none }
  let gap = if gap == auto { u(t, 0.5) } else { gap }
  let total = t.columns
  let cells = (
    (span: spans.left, body: md(s.left), pos: "left"),
    (span: total - spans.left - spans.right, body: md(s.middle), pos: "middle"),
    (span: spans.right, body: md(s.right), pos: "right"),
  )
  // Lend the columns of empty slots to the slot before them.
  let kept = ()
  for c in cells {
    if c.body == none and kept.len() > 0 {
      kept.last().span += c.span
    } else {
      kept.push(c)
    }
  }
  if kept.all(c => c.body == none) { return none }
  // The right slot sits flush with the outer edge; mirrored, the left one.
  let outer = if mirror { "left" } else { "right" }
  if mirror { kept = kept.rev() }
  let row = span-row-with(t, ..kept.map(c => (
    c.span,
    // Typst sets headers at the bottom: hang every slot from the top, so
    // first lines line up even next to a logo or a second line.
    if c.body == none { none } else { align(top + if c.pos == outer { end } else { start }, c.body) },
  )))
  set text(size: t.size.small, fill: if fill == auto { t.gray } else { fill }, hyphenate: false)
  set par(leading: leading(t, "small"))
  if kind == "header" {
    row
    if rule != none { hrule-with(t, strength: rule, above: gap) }
  } else {
    if rule != none { hrule-with(t, strength: rule, below: gap) }
    row
  }
}

/// Whether a band shows on the current page: not on page 1 unless `first`.
#let on-page(s) = s != none and (s.first or counter(page).get().first() > 1)

/// The page number the templates put in their footers: bold, in ink.
///   style: "1 / 1" (with the number of pages) | "1" | "display" (in the
///   page numbering, e.g. roman in a front matter) | none
#let number(t, style: "1 / 1") = if style == none { none } else {
  text(fill: t.ink, weight: "bold", context {
    let n = counter(page).get().first()
    if style == "1 / 1" [#n / #counter(page).final().first()]
    else if style == "display" { counter(page).display() }
    else [#n]
  })
}

/// A header or footer for `set page(..)`: the band `s`, drawn on the pages
/// where it shows. `hide-single`: the template's own band is left out of
/// one-page documents. `when`: an extra test, called in context.
#let page-band(t, s, kind: "footer", hide-single: false, when: none, ..args) = {
  if s == none { return none }
  context {
    if not on-page(s) { return }
    if hide-single and not s.custom and counter(page).final().first() <= 1 { return }
    if when != none and not when() { return }
    band(t, s, kind: kind, ..args)
  }
}
