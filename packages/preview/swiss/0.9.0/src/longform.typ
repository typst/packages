// Shared engine for long documents (report, thesis).
//
// Body text runs next to a margin column of `hang` grid columns. In
// one-sided mode the margin column is on the left; in two-sided mode it is
// on the outside of each spread (right on odd pages, left on even pages).
// Heading numbers, captions, sidenotes and running heads use that column.

#import "tokens.typ": theme, u, leading, line-gap
#import "grid.typ": span-width, hang-relative, hang-width, page-width, page-height
#import "components.typ": hrule-with, type-size-with, md, label-row-with, one-of
#import "band.typ": band, on-page, number, chapter
#import "i18n.typ": str-for, format-date
#import "blocks.typ": chapter-number

// Active long-form layout, written by the templates on entry.
//   hang: columns of the margin column (0 = none)
//   two-sided: mirror margins for printing
//   footnotes: "page" | "margin"
//   draft: show todos, line numbers, draft footer
//   status: none | "draft" | "review" | "final"
#let layout = state("swiss-layout", (hang: 0, two-sided: false, footnotes: "page", draft: false, status: none))

// ---- Status -----------------------------------------------------------------

/// The stage of a document and what follows from it. `status` says where
/// the document stands; `draft` (the review aids: line numbers, visible
/// todos, the note in the footer) and `todos` follow it unless set:
///   status   draft (auto)   todos (auto)
///   none     off            "hide"
///   "draft"  on             "hide"
///   "review" on             "hide"
///   "final"  off            "error"   (a final document has no todos left)
/// Returns (status:, draft:, todos:); a final document with draft: true
/// stops the build.
#let review-state(who, status, draft, todos) = {
  one-of(who, "status", status, (none, "draft", "review", "final"))
  one-of(who, "draft", draft, (auto, true, false))
  one-of(who, "todos", todos, (auto, "hide", "error"))
  if status == "final" and draft == true {
    panic(who + ": a document with status: \"final\" has no draft aids; leave out draft: true, or set status: \"review\"")
  }
  (
    status: status,
    draft: if draft == auto { status in ("draft", "review") } else { draft },
    todos: if todos == auto { if status == "final" { "error" } else { "hide" } } else { todos },
  )
}

/// The status in words ("Draft", "Entwurf"), or none.
#let status-label(t, status) = if status != none { str-for(t, "status-" + status) }

/// The status for a title page: draft and review in bold accent, so they
/// are not mistaken for the final document; final in plain text.
#let status-mark(t, status) = if status == none { none } else if status == "final" {
  status-label(t, status)
} else { text(weight: "bold", fill: t.accent, status-label(t, status)) }

// ---- Geometry -------------------------------------------------------------

/// Page margins for a long-form layout.
/// The tokens with room for the binding: `offset` added to the inner
/// margin (the left one, which two-sided pages mirror to the inside).
/// The 12 columns share what is left, so the grid stays whole.
#let bind(who, t, offset, two-sided) = {
  if type(offset) != length or offset.em != 0 or offset.abs < 0pt {
    panic(who + ": binding-offset must be a length in mm or pt, 0pt or more, e.g. 8mm, got " + repr(offset))
  }
  if offset == 0pt { return t }
  if not two-sided {
    panic(who + ": binding-offset needs two-sided: true; a one-sided document has its inner margin on the left already, widen the left margin instead, tokens: (margin: (left: 30mm))")
  }
  t.margin.left += offset
  t
}

/// Stop unless the margin column is a whole number of grid columns, 0 to 8:
/// the text column keeps at least 4 of the 12.
#let check-hang(who, hang) = {
  if type(hang) != int or hang < 0 or hang > 8 {
    panic(who + ": hang is the margin column in whole grid columns, 0 to 8, got " + repr(hang))
  }
}

#let page-margin(t, hang, two-sided) = {
  let h = hang-relative(t, hang)
  if two-sided {
    (inside: t.margin.left, outside: t.margin.right + h, top: t.margin.top, bottom: t.margin.bottom)
  } else {
    t.margin + (left: t.margin.left + h)
  }
}

/// Margin-column geometry on the current page (needs context).
/// Returns (side: "left" | "right", hang: width incl. gutter,
/// x: absolute x of the column, width: column width).
#let geometry(t, l) = {
  let pw = page-width()
  let h = if l.hang > 0 { hang-width(t, l.hang, pw) } else { 0pt }
  let w = h - t.gutter
  // Typst puts odd physical pages on the right of a spread.
  let side = if l.two-sided and calc.odd(here().page()) { "right" } else { "left" }
  let x = if side == "right" {
    pw - t.margin.right - w
  } else if l.two-sided {
    t.margin.right
  } else {
    t.margin.left
  }
  (side: side, hang: h, x: x, width: w)
}

/// `side` in the margin column next to `body` (captions, heading numbers).
#let side-row(t, side, body) = context {
  let g = geometry(t, layout.get())
  if g.hang == 0pt { return body }
  if g.side == "left" {
    pad(left: -g.hang, grid(columns: (g.width, 1fr), column-gutter: t.gutter, side, body))
  } else {
    pad(right: -g.hang, grid(columns: (1fr, g.width), column-gutter: t.gutter, body, side))
  }
}

/// Extend `body` over the margin column (full 12-column width).
// The spacing around it is given here, not to `body`: pad keeps none of
// the spacing of what it holds, so a rule's `below` would be lost.
#let full(t, body, above: none, below: none) = context {
  let g = geometry(t, layout.get())
  let inner = if g.hang == 0pt { body }
    else if g.side == "left" { pad(left: -g.hang, body) }
    else { pad(right: -g.hang, body) }
  if above == none and below == none { inner } else {
    block(above: if above == none { 0pt } else { above }, below: if below == none { 0pt } else { below }, inner)
  }
}

// Space that rounds a height up to whole units: content of height `h`
// that starts on the grid ends on it, and the text after it stays there.
#let _to-unit(t, h) = {
  let rest = calc.rem(h / t.unit, 1)
  if rest < 0.001 or rest > 0.999 { 0pt } else { (1 - rest) * t.unit }
}

/// A page turned to landscape for what is too wide for the text column,
/// e.g. `#landscape-page[#figure(table(..))]`. It keeps the margins,
/// the margin column, sidenotes and running heads of the document, and in
/// a two-sided document its side of the spread; the 12 columns span the
/// longer edge. The text before it goes on, after it, on the next page.
/// Example: #landscape-page[#table(columns: 6, [A], [B], [C], [D], [E], [F])]
#let landscape-page(body) = page(flipped: true, body)

// ---- Margin notes ---------------------------------------------------------

// Every margin note records its natural position and height. A note's
// final position is derived from the natural positions of the notes before
// it on the same page, which keeps the layout stable between iterations.
#let _stack(notes, gap) = {
  let bottom = none
  for n in notes {
    let y = if bottom == none { n.y } else { calc.max(n.y, bottom + gap) }
    bottom = y + n.h
  }
  bottom
}

// Place `note` in the margin column, aligned with the current line.
#let _margin-place(t, note, fallback: true) = context {
  let l = layout.get()
  let g = geometry(t, l)
  if g.hang == 0pt {
    // No margin column: fall back to a regular footnote (never from inside
    // the footnote show rule, which would recurse).
    return if fallback { footnote(note) }
  }
  let pos = here().position()
  let styled = block(width: g.width, {
    set text(size: t.size.small, hyphenate: false)
    set par(leading: leading(t, "small"), spacing: leading(t, "small") + u(t, 0.5))
    set par.line(numbering: none)
    note
  })
  let height = measure(styled).height
  let gap = u(t, 0.75)
  // Baseline of the note's first line on the baseline of the text line.
  let natural = pos.y - t.cap * t.size.small
  let earlier = query(selector(<swiss-note>).before(here(), inclusive: false))
    .map(m => m.value)
    .filter(v => v.page == pos.page)
  let bottom = _stack(earlier, gap)
  let y = if bottom == none { natural } else { calc.max(natural, bottom + gap) }
  let limit = page-height() - t.margin.bottom - height
  if y > limit { y = limit }
  box(width: 0pt, place(top + left, dx: g.x - pos.x, dy: y - pos.y, styled))
  [#metadata((page: pos.page, y: natural, h: height))<swiss-note>]
}

// Number marker in the text and in the note.
#let _note-number(t, n) = text(weight: "bold", fill: t.accent, n)

// The number in the text, the note beside it in the margin column: a
// sidenote, and a footnote with footnotes: "margin".
#let _margin-footnote(t, body) = context {
  let n = counter(footnote).display()
  super(_note-number(t, n))
  _margin-place(t, [#_note-number(t, n)#h(0.5em)#body], fallback: false)
}

/// Numbered note in the margin column. Shares its numbering with
/// footnotes, so mixing both keeps one sequence.
/// Example: #sidenote[A numbered note in the margin.]
#let sidenote(body) = context {
  let t = theme.get()
  // Without a margin column (hang: 0) the note is a footnote: one number,
  // counted once, like any other footnote.
  if geometry(t, layout.get()).hang == 0pt { return footnote(body) }
  counter(footnote).step()
  _margin-footnote(t, body)
}

/// Unnumbered note in the margin column.
/// Example: #margin-note[A note beside the text.]
#let margin-note(body) = context _margin-place(theme.get(), body)

// The equations with a label (the ones a reader can be pointed to), for
/// equations-list: those without a label are not listed.
#let _labelled-equation(e) = (
  e.numbering != none and e.has("label") and e.label != <swiss-unnumbered>
)

/// List of the labelled equations, or none while there are none.
#let equations-outline(t) = {
  let found = query(math.equation.where(block: true)).filter(_labelled-equation)
  if found.len() == 0 { return none }
  show outline.entry: it => if _labelled-equation(it.element) { it }
  outline(title: str-for(t, "equations"), target: math.equation.where(block: true))
}

/// A to-do note: shown in the margin in draft mode, invisible otherwise.
/// Every todo leaves a marker, so a hidden one is not forgotten: `swiss
/// build` reports them, and `todos: "error"` stops the build.
/// Example: #todo[Check this figure.]
#let todo(body) = context {
  let t = theme.get()
  let shown = layout.get().draft
  if shown {
    _margin-place(t, block(
      fill: t.accent, inset: u(t, 0.5), width: 100%,
      text(fill: white, weight: "bold", body),
    ))
  }
  [#metadata((page: here().page(), shown: shown, body: body))<swiss-todo>]
}

/// A review comment in the margin column, only in draft mode:
///   #comment(author: "MM")[Is this still true?]
/// The author stands in bold before the text. Outside the draft nothing
/// is left of it. Without a margin column it becomes a footnote.
/// - author: none (default) | str. Initials or a name, set in bold before the text
/// Example: #comment(author: "MM")[Is this still true?]
#let comment(author: none, body) = context {
  if author != none and type(author) not in (str, content) {
    panic("comment: author must be a name, e.g. author: \"MM\", got " + repr(author))
  }
  if layout.get().draft {
    let t = theme.get()
    _margin-place(t, [#if author != none { text(weight: "bold", fill: t.accent, md(author)) + h(0.5em) }#body])
  }
}

/// Text added in this revision. In draft mode it is underlined in the
/// accent colour; outside the draft it is plain text.
/// Example: #added[A sentence added in this revision.]
#let added(body) = {
  // for swiss count: what is added counts, though it is set in a context
  [#metadata(body)<swiss-added>]
  context {
    let t = theme.get()
    if layout.get().draft { underline(stroke: t.stroke.regular + t.accent, evade: true, body) } else { body }
  }
}

/// Text taken out in this revision. In draft mode it is grey and struck
/// through with a hair line; outside the draft it is gone.
/// Example: #removed[A sentence taken out.]
#let removed(body) = context {
  let t = theme.get()
  if layout.get().draft { strike(stroke: t.stroke.hair + t.gray, text(fill: t.gray, body)) }
}

/// The list of todos for the front matter, in draft mode: each todo with
/// its page, linked. None outside the draft or while there are none.
#let todos-outline(t) = {
  let found = query(<swiss-todo>)
  if not layout.get().draft or found.len() == 0 { return none }
  heading(numbering: none, outlined: false, str-for(t, "todos"))
  for m in found {
    let loc = m.location()
    let style = loc.page-numbering()
    let page = numbering(if style == none { "1" } else { style }, ..counter(page).at(loc))
    block(above: line-gap(t, 0), below: 0pt, link(loc, grid(
      columns: (1fr, 3em),
      column-gutter: t.gutter,
      m.value.body,
      align(end, text(number-width: "tabular", page)),
    )))
  }
}

/// The page background with a watermark: `text` in bold, display size and
/// the tint grey, upright and flush left on column 1, once on each page,
/// on the baseline nearest the middle of the page: on a title page that is
/// the white space between the title and the names. The text is set over it.
#let watermark-layer(t, mark) = context {
  let m = t.margin
  let (pw, ph) = if page.flipped { (page.height, page.width) } else { (page.width, page.height) }
  // Two-sided pages mirror the margins: a left-hand page starts at the
  // narrow one (as the grid overlay).
  let mirrored = type(page.margin) == dictionary and page.margin.at("inside", default: auto) != auto
  let x0 = if mirrored and calc.even(here().page()) { m.right } else { m.left }
  let size = t.size.display
  let line = text(size: size, weight: "bold", fill: t.tint, hyphenate: false,
    top-edge: "cap-height", bottom-edge: "baseline", mark)
  // One line: more would cover the page in a pattern and fight the text.
  let first = m.top + t.cap * t.size.body
  let y = first + calc.round((ph / 2 - first) / u(t, 1)) * u(t, 1)
  place(dx: x0, dy: y - t.cap * size, box(width: pw - x0 - m.right, line))
}

/// What the `watermark` setting draws: none, the status while the
/// document is in draft (auto), or the given text.
#let watermark-text(t, who, watermark, draft, status) = {
  if watermark == none { return none }
  if watermark == auto {
    if not draft { return none }
    return status-label(t, if status in ("draft", "review") { status } else { "draft" })
  }
  if type(watermark) not in (str, content) {
    panic(who + ": watermark must be none, auto or a text, e.g. watermark: \"Confidential\", got " + repr(watermark))
  }
  md(watermark)
}

// `todos: "error"` outside the draft: stop when any todo is left, with
// their pages.
#let _todo-check(who, cfg) = context {
  if cfg.at("todos", default: "hide") != "error" or cfg.draft { return }
  let pages = query(<swiss-todo>).map(m => m.location().page()).dedup()
  let n = query(<swiss-todo>).len()
  if n > 0 {
    panic(who + ": " + str(n) + if n == 1 { " todo is" } else { " todos are" } + " left, on "
      + (if pages.len() == 1 { "page " } else { "pages " }) + pages.map(str).join(", ") + " of the PDF. Finish them, or "
      + if cfg.at("status", default: none) == "final" { "set status: \"review\" to see them." } else { "build with draft: true to see them." })
  }
}

// ---- Figures --------------------------------------------------------------

// As the captions of the other templates (content-rules), with a line break
// after the number: the margin column is narrow. `inline`: on one line
// with the number, for a caption over the width of the text.
#let _caption(t, it, inline: false) = {
  set text(size: t.size.small, fill: t.gray, hyphenate: false)
  set par(leading: leading(t, "small"))
  if it.caption != none {
    text(weight: "bold", fill: t.ink, [#it.supplement #context it.counter.display(it.numbering)])
    if inline [ ] else { linebreak() }
    it.caption.body
  }
}

/// Figure layout: caption in the margin column (or below when `wide`),
/// floating if the figure has a placement.
#let figure-layout(t, it, wide: false, chapter-pages: false) = {
  // subfigures sit in the grid of their figure, captions under them
  if it.kind == "subfigure" { return it }
  // study blocks set themselves (components.typ)
  if type(it.kind) == str and it.kind.starts-with("swiss-") { return it }
  let inner = block(above: line-gap(t, 1), below: line-gap(t, 1), breakable: it.kind == table, {
    set align(start + top)
    if wide {
      full(t, {
        it.body
        if it.caption != none {
          v(u(t, 0.75))
          block(width: 50%, _caption(t, it))
        }
      })
    } else {
      context if geometry(t, layout.get()).hang == 0pt {
        // No margin column: the caption above (tables) or below the figure.
        let cap = if it.caption != none { block(width: 100%, _caption(t, it, inline: true)) }
        let parts = if it.kind == table { (cap, it.body) } else { (it.body, cap) }
        // a grid, not a stack: a long table may break across pages
        grid(row-gutter: u(t, 0.75), ..parts.filter(p => p != none))
      } else {
        side-row(t, _caption(t, it), it.body)
      }
    }
  })
  if it.placement == none { return inner }
  if it.placement == auto and chapter-pages {
    // Never float above a chapter opening: use the bottom on those pages.
    context {
      let opening = query(<swiss-chapter-break>).any(m => m.location().page() == here().page())
      place(if opening { bottom } else { auto }, float: true, scope: it.scope, clearance: u(t, 2), inner)
    }
  } else {
    place(it.placement, float: true, scope: it.scope, clearance: u(t, 2), inner)
  }
}

/// Use the full width including the margin column:
///   #wide(figure(image(..), caption: [..]))   or   #wide[any content]
/// Example: #wide[Across the margin column too.]
#let wide(body) = context {
  let t = theme.get()
  show figure: it => figure-layout(t, it, wide: true)
  if type(body) == content and body.func() == figure { body } else { full(t, body) }
}

// ---- Page breaks ------------------------------------------------------------

// Markers around a break let `blank-page` find empty filler pages.
#let break-start = [#metadata(none)<swiss-before-break>]
#let break-end = [#metadata(none)<swiss-chapter-break>]

/// Page break that may insert an empty filler page (`to: "odd"`); the
/// filler page gets no running head or page number.
#let break-to(to) = {
  break-start
  pagebreak(weak: true, to: to)
  break-end
}

// ---- Headings -------------------------------------------------------------

// True between the appendix title and the first heading after it.
#let _after-part = state("swiss-after-part", false)

#let _part-counter = counter("swiss-part")

/// A part, which groups the chapters after it: `#part[Foundations]`.
/// It opens a page of its own, in the style of a chapter opening, with
/// "Part I" above its title; chapters keep their numbers across parts.
/// Example: #part[Foundations]
#let part(title) = {
  if type(title) not in (str, content) {
    panic("part: give the title as text, e.g. #part[Foundations], got " + repr(type(title)))
  }
  _part-counter.step()
  [#heading(level: 1, numbering: none, outlined: true, title)<swiss-part>]
}

#let is-part(it) = it.func() == heading and it.has("label") and it.label == <swiss-part>

/// "Part II" (needs context).
#let part-label(t, loc) = str-for(t, "part") + " " + numbering("I", .._part-counter.at(loc))

/// `style`: "rule" (report: rule + hanging number) or "opening" (thesis:
/// chapters start on a new page with a large number).
#let heading-layout(t, it, style: "rule", inline: false, two-sided: false) = {
  let num = if it.numbering != none { counter(heading).display(it.numbering) }
  set text(hyphenate: false)
  // Inline, an unnumbered heading keeps its empty number cell (it holds
  // the line on the baseline grid) but not the gutter after it, which
  // would move the title off the text edge.
  let pair(n, title) = if inline {
    if n == none { title } else {
      grid(columns: (auto, 1fr), column-gutter: if num == none { 0pt } else { t.gutter }, n, title)
    }
  } else {
    side-row(t, n, title)
  }

  if it.level == 1 and is-part(it) {
    // A page of its own: on the right in a two-sided document, the page
    // behind it left blank. "Part I" stands above the title in every
    // layout: as a word, it may not fit the margin column.
    break-to(if two-sided { "odd" })
    block(above: 0pt, below: 0pt, {
      v(u(t, 6))
      full(t, hrule-with(t, strength: "heavy", color: t.accent), below: u(t, 2))
      block(above: 0pt, below: u(t, 1),
        type-size-with(t, "display", weight: "bold", fill: t.accent, context part-label(t, here())))
      block(above: 0pt, below: 0pt, type-size-with(t, "display", weight: "bold", it.body))
    })
    break-to(if two-sided { "odd" })
  } else if it.level == 1 and style == "opening" {
    break-to(if two-sided { "odd" })
    block(above: 0pt, below: u(t, 5), sticky: true, {
      v(u(t, 6))
      full(t, hrule-with(t, strength: "heavy", color: t.accent), below: u(t, 2))
      // The title is display size, whose lines are not whole units high:
      // the space after it is rounded up so the text below stays on the grid.
      let title = type-size-with(t, "display", weight: "bold", it.body)
      if inline {
        if num != none {
          block(above: 0pt, below: u(t, 1), type-size-with(t, "display", weight: "bold", fill: t.accent, num))
        }
        block(above: 0pt, below: 0pt, title)
      } else {
        block(above: 0pt, below: 0pt, side-row(t,
          type-size-with(t, "display", weight: "bold", fill: t.accent, num),
          title,
        ))
      }
      std.layout(size => {
        let h = measure(block(width: size.width, title)).height
        if inline and num != none { h += measure(type-size-with(t, "display", weight: "bold", num)).height + u(t, 1) }
        block(above: 0pt, below: 0pt, v(_to-unit(t, h)))
      })
    })
  } else if it.level == 1 {
    block(above: u(t, 4), below: line-gap(t, 1), sticky: true, {
      // no rule right under the appendix title, which has one
      context if not _after-part.get() { full(t, hrule-with(t, strength: "regular"), below: u(t, 1)) }
      _after-part.update(false)
      pair(
        type-size-with(t, "large", weight: "bold", fill: t.accent, num),
        type-size-with(t, "large", weight: "bold", it.body),
      )
    })
  } else if it.level == 2 and style == "opening" {
    block(above: u(t, 4), below: line-gap(t, 1), sticky: true, {
      full(t, hrule-with(t, strength: "hair"), below: u(t, 1))
      pair(
        type-size-with(t, "large", weight: "bold", fill: t.accent, num),
        type-size-with(t, "large", weight: "bold", it.body),
      )
    })
  } else {
    let level-2 = it.level == 2 or (it.level == 3 and style == "opening")
    block(above: u(t, 2.5), below: line-gap(t, 0.5), sticky: true, pair(
      text(weight: "bold", fill: if level-2 { t.ink } else { t.gray }, num),
      text(weight: "bold", it.body),
    ))
  }
}

// ---- Outline ----------------------------------------------------------------

#let outline-entry(t, it) = {
  let is-heading = it.element.func() == heading
  let top = is-heading and it.level == 1
  let weight = if top { "bold" } else { "regular" }
  let part = is-heading and is-part(it.element)
  let num = text(weight: weight, fill: if top { t.accent } else { t.gray },
    if part { part-label(t, it.element.location()) } else { it.prefix() })
  let rest = grid(
    columns: (1fr, 3em),
    column-gutter: t.gutter,
    // an equation has no caption: the entry shows the equation itself
    text(weight: weight, if it.element.func() == math.equation {
      math.equation(it.element.body, block: false)
    } else { it.body() }),
    align(end, text(number-width: "tabular", it.page())),
  )
  // Numbers ("1.2", "Figure 3") stand in the margin column, as the heading
  // numbers in the body do; without one they hang left of the text edge.
  block(above: if top { u(t, 1.5) } else { line-gap(t, 0) }, below: 0pt,
    link(it.element.location(), context {
      let g = geometry(t, layout.get())
      if g.hang > 0pt { side-row(t, num, rest) }
      // "Part I" is too wide to hang left of the text: it leads the line
      else if part { grid(columns: (auto, 1fr), column-gutter: t.gutter, num, rest) }
      else {
        let w = if is-heading { 3em } else { 6em }
        pad(left: -w, grid(columns: (w, 1fr), num, rest))
      }
    }),
  )
}

/// The sections of the chapter whose heading comes just before: the
/// level-2 headings up to the next chapter, as entries of the contents,
/// an empty line before the text. None in a chapter without sections.
#let mini-toc(t) = context {
  let here = here()
  let next = query(heading.where(level: 1).after(here)).filter(h => h.location() != here)
  let target = heading.where(level: 2).after(here)
  if next.len() > 0 { target = target.before(next.first().location()) }
  if query(target).filter(h => h.outlined).len() == 0 { return }
  block(below: line-gap(t, 1), outline(title: none, target: target))
}

// ---- Running heads ----------------------------------------------------------

/// True on pages left empty by `pagebreak(to: "odd")` before a chapter
/// (needs context).
#let blank-page() = {
  let p = here().page()
  let before = query(<swiss-before-break>)
  let after = query(<swiss-chapter-break>)
  range(calc.min(before.len(), after.len())).any(i => (
    before.at(i).location().page() < p and p < after.at(i).location().page()
  ))
}

/// The default header slots: the title in the margin column, then the chapter.
#let header-slots(t, title) = (left: text(weight: "bold", fill: t.ink, md(title)), middle: chapter)

/// The default footer slots: a draft note, the page number on the outer edge.
#let footer-slots(t) = (
  left: context {
    let l = layout.get()
    // the status while the document is in the works, else "Draft"
    let label = status-label(t, if l.at("status", default: none) in ("draft", "review") { l.status } else { "draft" })
    if l.draft { text(fill: t.accent, weight: "bold")[#label · #format-date(t, auto)] }
  },
  right: number(t, style: "display"),
)

/// Running header (`s` from `slots`): the left slot follows the margin
/// column, on the outside in two-sided documents.
#let running-header(t, s, hide-on-chapter: false) = {
  if s == none { return none }
  context {
    if not on-page(s) { return }
    if blank-page() { return }
    let pg = here().page()
    let openings = query(heading.where(level: 1)).filter(h => h.location().page() == pg)
    if openings.any(is-part) { return }
    if hide-on-chapter and openings.len() > 0 { return }
    let l = layout.get()
    let g = geometry(t, l)
    // A chapter at the top of the page brings its own rule: the header
    // leaves its rule out instead of stacking two.
    let top = page.margin.top + u(t, 6)
    let opens = query(heading.where(level: 1)).any(h => {
      let p = h.location().position()
      p.page == pg and p.y < top
    })
    full(t, band(t, s, kind: "header", spans: (left: calc.max(l.hang, 3), right: 2), mirror: g.side == "right",
      rule: if opens { none } else { "hair" }))
  }
}

/// Running footer: the page number on the outer edge (and a draft note).
#let running-footer(t, s) = {
  if s == none { return none }
  context {
    if not on-page(s) { return }
    if blank-page() { return }
    let l = layout.get()
    let g = geometry(t, l)
    full(t, band(t, s, spans: (left: calc.max(l.hang, 3), right: 2), mirror: l.two-sided and g.side == "left"))
  }
}

// ---- Abbreviations and glossary ----------------------------------------------
// One mechanism for both: a table of entries (key: text) given to the
// template, a reference in the text that links to the entry, and a list
// of label rows on the grid, sorted by key. `abbr("UI")` writes the long
// form on its first use; `term("Grid")` writes the term.

#let _entries = state("swiss-entries", (abbreviations: (:), glossary: (:)))

// Sort keys as a reader looks them up: case and accents do not count.
#let _fold = (
  "ä": "a", "à": "a", "á": "a", "â": "a", "ö": "o", "ô": "o", "ó": "o", "ò": "o",
  "ü": "u", "ù": "u", "ú": "u", "û": "u", "é": "e", "è": "e", "ê": "e", "ë": "e",
  "ï": "i", "î": "i", "í": "i", "ì": "i", "ç": "c", "ß": "ss", "ñ": "n",
)
#let sort-key(s) = lower(s).clusters().map(c => _fold.at(c, default: c)).join()

#let _anchor(kind, key) = label("swiss-" + kind + ":" + key)

// A link to an entry of a list, when the list is in the document. It
// keeps the look of the text around it: a reference, not a web link.
#let _entry-link(kind, key, body) = {
  if query(_anchor(kind, key)).len() == 0 { return body }
  [#link(_anchor(kind, key), body)<swiss-quiet-link>]
}

/// Abbreviation: the first use prints "Long Form (KEY)", later uses "KEY",
/// linked to the list of abbreviations. Define the table with the
/// template's `abbreviations:` argument.
/// Example: #abbr("UI")
#let abbr(key) = context {
  let long = _entries.get().abbreviations.at(key, default: none)
  let earlier = query(selector(<swiss-abbr>).before(here())).filter(m => m.value == key)
  if long == none { key }
  else { _entry-link("abbreviations", key, if earlier.len() > 0 { key } else [#md(long) (#key)]) }
  [#metadata(key)<swiss-abbr>]
}

/// A term of the glossary, linked to its definition: `term("Grid")`, or
/// `term("Grid")[grids]` for other words in the text. Define the terms
/// with the template's `glossary:` argument.
/// Example: #term("Grid")
#let term(key, ..text) = context {
  let glossary = _entries.get().glossary
  if key not in glossary {
    panic("term: \"" + key + "\" is not in the glossary; add it to glossary: (\"" + key + "\": [..]) or check the spelling")
  }
  if text.named().len() > 0 or text.pos().len() > 1 {
    panic("term: give the key and at most the words to show, e.g. term(\"Grid\")[grids]")
  }
  _entry-link("glossary", key, text.pos().at(0, default: key))
  [#metadata(key)<swiss-term>]
}

// Entries as label rows, sorted, each with an anchor for the links.
#let _entry-list(t, kind, table, title, gap) = {
  heading(numbering: none, title)
  for key in table.keys().sorted(key: sort-key) {
    label-row-with(t, [#metadata(key)#_anchor(kind, key)#key], md(table.at(key)), gap: gap)
  }
}

/// List of abbreviations as label rows, sorted by key; none while empty.
#let abbreviation-list(t, table, title: auto) = {
  if table.len() == 0 { return none }
  _entry-list(t, "abbreviations", table, if title == auto { str-for(t, "abbreviations") } else { title }, line-gap(t, 0))
}

/// The glossary as label rows, sorted by term, an empty line between the
/// definitions; none while empty.
#let glossary-list(t, table, title: auto) = {
  if table.len() == 0 { return none }
  _entry-list(t, "glossary", table, if title == auto { str-for(t, "glossary") } else { title }, line-gap(t, 1))
}

/// Check an entry table (abbreviations, glossary): key: text pairs.
#let check-entries(who, setting, table) = {
  if type(table) != dictionary {
    panic(who + ": " + setting + " must be pairs of key: text, e.g. (" + setting + ": (\"Grid\": [..])), got " + repr(type(table)))
  }
  for (key, value) in table {
    if type(value) not in (str, content) {
      panic(who + ": " + setting + " entry " + repr(key) + " must be text or content, got " + repr(type(value)))
    }
  }
}

// ---- Index -----------------------------------------------------------------

/// Index entries at this place in the text: `#index("Grid")`, or several
/// at once, `#index("Grid", "Baseline grid")`. Invisible; with the
/// template's `index: true` they make an index with page numbers at the
/// end of the document.
/// Example: #index("Grid")
#let index(..terms) = {
  if terms.named().len() > 0 or terms.pos().len() == 0 {
    panic("index: give one or more terms, e.g. index(\"Grid\") or index(\"Grid\", \"Type\")")
  }
  for term in terms.pos() {
    if type(term) != str or term.trim() == "" {
      panic("index: a term is text in quotes, e.g. index(\"Grid\"), got " + repr(term))
    }
    [#metadata(term.trim())<swiss-index>]
  }
}

// The page of a location as the reader sees it ("iv", "12").
#let _page-label(loc) = {
  let style = loc.page-numbering()
  let n = counter(page).at(loc)
  if style == none { str(loc.page()) } else { numbering(style, ..n) }
}

/// The index: the terms grouped by letter, sorted without regard to case
/// and accents, each with the pages it is on, linked. In columns of four
/// page columns each (two in a text column of eight, three in one of
/// twelve). None while the document has no index entries.
#let index-list(t, title: auto) = context {
  let marks = query(<swiss-index>)
  if marks.len() == 0 { return }
  // term -> pages, each page once, in the order of the document
  let entries = (:)
  for m in marks {
    let pages = entries.at(m.value, default: ())
    let p = _page-label(m.location())
    if pages.all(e => e.label != p) { pages.push((label: p, loc: m.location())) }
    entries.insert(m.value, pages)
  }
  let groups = ()
  for term in entries.keys().sorted(key: sort-key) {
    let letter = upper(sort-key(term).clusters().first())
    if groups.len() == 0 or groups.last().letter != letter { groups.push((letter: letter, terms: ())) }
    groups.last().terms.push(term)
  }
  heading(numbering: none, if title == auto { str-for(t, "index") } else { title })
  std.layout(size => {
    // Whole page columns: k in the text area, n index columns of k / n.
    let col = (page-width() - t.margin.left - t.margin.right - (t.columns - 1) * t.gutter) / t.columns
    let k = calc.max(1, calc.round((size.width + t.gutter) / (col + t.gutter)))
    let n = calc.max(1, calc.floor(k / 4))
    let width = n * calc.floor(k / n) * (col + t.gutter) - t.gutter
    block(width: width, columns(n, gutter: t.gutter, {
      set par(hanging-indent: t.unit)
      for (i, g) in groups.enumerate() {
        block(above: if i == 0 { 0pt } else { line-gap(t, 1) }, below: line-gap(t, 0), sticky: true,
          text(weight: "bold", fill: t.accent, g.letter))
        for term in g.terms {
          block(above: line-gap(t, 0), below: line-gap(t, 0), {
            term
            h(t.gutter / 2)
            text(fill: t.gray, entries.at(term).map(e => link(e.loc, e.label)).join(", "))
          })
        }
      }
    }))
  })
}

// ---- Tables of entries -------------------------------------------------------
// AI tools, the revision history and the list of symbols: entries given as
// dictionaries, checked field by field, set as a table whose columns are
// whole grid columns measured on the page.

// A field as content: markup strings, numbers, dates, or a list joined
// with commas.
#let _field(t, value) = if value == none { none } else if type(value) == array {
  value.map(md).join(", ")
} else if type(value) == datetime { format-date(t, value) } else { md(value) }

/// Entries as a table: `fields` the dictionary keys in column order,
/// `heads` their column heads, `spans` the grid columns of all but the last
/// (which runs to the text edge), `required` the field every entry needs.
/// `entries`: one dictionary or a list of them; () or none gives none.
#let entry-table(t, entries, who: "report", setting: "", fields: (), heads: (), spans: (), required: none, example: "") = {
  if entries == none or entries == () { return none }
  if type(entries) == dictionary { entries = (entries,) }
  if type(entries) != array {
    panic(who + ": " + setting + " must be a list of " + example + ", got " + repr(type(entries)))
  }
  for (i, entry) in entries.enumerate() {
    let n = str(i + 1)
    if type(entry) != dictionary or (required != none and required not in entry) {
      panic(who + ": " + setting + " entry " + n + " needs at least a " + required + ": " + example)
    }
    for key in entry.keys() {
      if key not in fields {
        panic(who + ": " + setting + " entry " + n + " has no field " + repr(key) + "; use "
          + fields.slice(0, -1).join(", ") + " and " + fields.last())
      }
    }
  }
  context {
    // Columns on the grid: whole grid columns measured on the page, the
    // last one up to the text edge.
    let total = page-width() - t.margin.left - t.margin.right
    let cols(n) = span-width(t, n, total) + t.gutter
    table(
      columns: spans.map(cols) + (1fr,),
      table.header(..heads),
      ..entries.map(e => fields.map(k => _field(t, e.at(k, default: none)))).flatten(),
    )
  }
}

/// The AI tools used for a document, as a table under its own heading:
/// tool in two grid columns, purpose in four, the sections in the rest.
/// `tools`: (name:, purpose:, sections:) or a list of them; () or none
/// prints nothing. `who` names the template in error messages.
#let ai-tools-table(t, tools, who: "report") = {
  let table = entry-table(t, tools, who: who, setting: "ai-tools",
    fields: ("name", "purpose", "sections"), required: "name", spans: (2, 4),
    heads: (str-for(t, "ai-tool"), str-for(t, "ai-purpose"), str-for(t, "ai-sections")),
    example: "(name: \"ChatGPT\", purpose: \"Language editing\", sections: \"2, 3\")")
  if table == none { return none }
  heading(numbering: none, outlined: true, str-for(t, "ai-tools"))
  table
}

/// The versions of a document, oldest first, as a table under its own
/// heading: version, date, author and change.
#let revision-table(t, entries, who: "report") = {
  let table = entry-table(t, entries, who: who, setting: "revision-history",
    fields: ("version", "date", "author", "change"), required: "version", spans: (1, 2, 2),
    heads: (str-for(t, "version"), str-for(t, "date"), str-for(t, "author"), str-for(t, "change")),
    example: "(version: \"1.0\", date: datetime(..), author: \"Max Muster\", change: \"First release\")")
  if table == none { return none }
  heading(numbering: none, outlined: false, str-for(t, "revision-history"))
  table
}

/// The symbols of a document as a table under its own heading: symbol,
/// unit and meaning, in the order given.
#let symbols-table(t, entries, who: "report") = {
  let table = entry-table(t, entries, who: who, setting: "symbols",
    fields: ("symbol", "unit", "meaning"), required: "symbol", spans: (2, 2),
    heads: (str-for(t, "symbol"), str-for(t, "unit"), str-for(t, "meaning")),
    example: "(symbol: $v$, unit: \"m/s\", meaning: [Speed])")
  if table == none { return none }
  heading(numbering: none, str-for(t, "symbols"))
  table
}

/// The version a document shows: the template's `version`, or with auto
/// the version of the last revision-history entry (none without one).
#let current-version(version, history) = {
  if version != auto { return version }
  if history == none or history == () { return none }
  let last = if type(history) == dictionary { history } else { history.last() }
  if type(last) == dictionary { last.at("version", default: none) }
}

// ---- Appendix ---------------------------------------------------------------

/// Switch to appendix numbering: `#show: appendix`. Headings become A, A.1.
/// - title: auto (default) | none | content. A heading before the appendix, in the contents; auto: "Appendix" in the document language
/// - pagebreak: true (default) | false. The appendix starts on a new page
/// Example: #show: appendix
#let appendix(body, title: auto, pagebreak: true) = context {
  let t = theme.get()
  if pagebreak { std.pagebreak(weak: true) }
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: str-for(t, "appendix"))
  let tl = if title == auto { str-for(t, "appendix") } else { title }
  if tl != none {
    heading(numbering: none, outlined: true, tl)
    _after-part.update(true)
  }
  body
}

// ---- Setup --------------------------------------------------------------------

/// Apply the long-form rules. `cfg` keys: hang, two-sided, footnotes,
/// draft, todos ("hide" | "error"), who (the template), figure-placement,
/// figure-numbering ("continuous" | "chapter"), numbering, heading-style ("rule" | "opening"),
/// citation-style, abbreviations; optional chapter-pages (chapters open
/// pages, so floats stay below their headings; default: opening style).
#let longform(t, cfg, body) = {
  let l = (
    hang: cfg.hang,
    two-sided: cfg.two-sided,
    footnotes: cfg.footnotes,
    draft: cfg.draft,
    status: cfg.at("status", default: none),
  )
  layout.update(l)
  let mark = cfg.at("watermark", default: none)
  set page(background: watermark-layer(t, mark)) if mark != none
  _entries.update((abbreviations: cfg.abbreviations, glossary: cfg.at("glossary", default: (:))))
  // In two-sided mode heading numbers would land in the right margin on
  // odd pages; set them inline instead.
  let inline = cfg.two-sided or cfg.hang == 0

  // Headings
  set heading(numbering: cfg.numbering)
  show heading: it => heading-layout(t, it, style: cfg.heading-style, inline: inline, two-sided: cfg.two-sided)

  // Figures
  set figure(gap: 0pt, placement: cfg.figure-placement)
  show figure: it => figure-layout(t, it,
    chapter-pages: cfg.at("chapter-pages", default: cfg.heading-style == "opening"))
  show figure.where(kind: table): set figure.caption(position: top)
  // Figure numbers by chapter: 2.1, 2.2, then 3.1; A.1 in the appendix.
  let by-chapter = cfg.at("figure-numbering", default: "continuous") == "chapter"
  show figure.where(kind: image): set figure(numbering: chapter-number(image)) if by-chapter
  show figure.where(kind: table): set figure(numbering: chapter-number(table)) if by-chapter
  show figure.where(kind: raw): set figure(numbering: chapter-number(raw)) if by-chapter

  // Footnotes in the margin column
  show footnote: it => if cfg.footnotes == "margin" and cfg.hang > 0 {
    _margin-footnote(t, it.body)
  } else { it }
  show footnote.entry: it => if cfg.footnotes == "margin" and cfg.hang > 0 { none } else { it }
  set footnote.entry(separator: none) if cfg.footnotes == "margin" and cfg.hang > 0

  // Draft: line numbers for review
  // Line numbers go to the side without the margin column where possible.
  set par.line(
    numbering: if cfg.draft { n => text(size: t.size.small, fill: t.gray, str(n)) },
    number-margin: if cfg.two-sided or cfg.hang == 0 { start } else { end },
    number-clearance: t.gutter / 2,
  )

  // Outlines
  set outline(indent: 0pt)
  show outline.entry: it => outline-entry(t, it)

  // Bibliography
  set std.bibliography(style: cfg.citation-style, title: str-for(t, "bibliography"))
  show std.bibliography: set text(size: t.size.small)
  show std.bibliography: set par(leading: leading(t, "small"))
  show std.bibliography: it => {
    // titles stay regular: no italic in this style, and no accent colour here
    show emph: e => e.body
    it
  }
  body
  _todo-check(cfg.at("who", default: "report"), cfg)
}
