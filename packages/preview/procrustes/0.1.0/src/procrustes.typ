// procrustes: flush-bottom pages and columns for Typst (LaTeX's \flushbottom).
//
// LaTeX fills every completed page or column down to the last baseline by
// stretching the glue on it, in proportion to the "plus" parts of the skips.
// Typst's weak fractional spacing (0.15+) shares leftover space in proportion
// to the fr weights in the same way. procrustes puts such spacing exactly where
// the LaTeX class has stretchable glue, declared as `glue(12pt, plus: 2pt)`,
// with the weight equal to the glue's stretch in points.
//
// Two ways to place the stretch, which can be combined:
//
// - Automatic: with `flush-bottom(paragraphs: ..., headings: ...)`, every gap
//   between paragraphs and the space around every heading stretch. Whether a
//   gap lies inside a completed column is found by introspection (paragraph
//   start and end markers, one or two columns with a centred gutter).
// - At chosen points: the template calls `stretch-before(kind)`,
//   `stretch-after(kind)` or `run-in-start(kind)` around its own elements
//   (displays, lists, theorems, ...). The glue of each kind is declared once
//   in `flush-bottom(stretch: (kind: glue(12pt, plus: 2pt), ...))`.
//
// The last page of the document and pages that end in an explicit page break
// stay ragged.

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

// Stretch only inside flush-bottom() (which sets this to its `enabled`).
#let flush-enabled = state("procrustes-enabled", false)
// Inside nested layouts, procrustes sets an otherwise unused style (the
// indent of an outline, which only an outline inside a footnote, a figure
// or the like would show) to a value of its own. Unlike a state, a style is
// known in the very first layout pass, and it also reaches into floating
// figures, whose content comes where it is placed.
// (Typst lays out footnote entries and the inside of figures with the
// styles from where they were made, so there the style is not seen. For
// these, a state counts the nesting as well: it is known from the second
// layout pass on.)
#let flush-nesting = state("procrustes-nesting", 0)
#let nested-flag = 0.000123pt
#let nested() = outline.indent == nested-flag or flush-nesting.get() > 0
// The glue of each named kind of space, as declared in flush-bottom().
#let flush-stretch = state("procrustes-stretch", (:))

// ---------------------------------------------------------------------------
// Glue
// ---------------------------------------------------------------------------

/// LaTeX-style glue: a natural size that can stretch by `plus` and shrink by
/// `minus`, e.g. `glue(12pt, plus: 2pt)` for TeX's `12pt plus 2pt` (in Typst
/// points). Each part is a length; em-relative lengths are resolved where the
/// space is placed. Wherever glue is expected, a plain length is the glue
/// with no stretch or shrink, as in TeX.
#let glue(natural, plus: 0pt, minus: 0pt) = {
  for (name, value) in (natural: natural, plus: plus, minus: minus) {
    assert(type(value) == length, message: "procrustes: glue(...): " + name
      + " must be a length, not " + repr(value))
  }
  (procrustes-glue: true, natural: natural, plus: plus, minus: minus)
}

// A glue, from a glue or a length.
#let to-glue(value) = {
  if type(value) == length { return glue(value) }
  assert(type(value) == dictionary and value.at("procrustes-glue", default: false),
    message: "procrustes: expected glue(...) or a length, not " + repr(value))
  value
}

// A glue, or (above: glue, below: glue) for space before and after an
// element. A single glue is used on both sides.
#let to-sides(value) = {
  if type(value) == dictionary and ("above" in value or "below" in value) {
    (above: to-glue(value.at("above", default: 0pt)), below: to-glue(value.at("below", default: 0pt)))
  } else {
    let g = to-glue(value)
    (above: g, below: g)
  }
}

// The glue of a declared kind (a name from flush-bottom's `stretch`) or a
// glue given directly, on the side "above" or "below". Call from a context.
#let glue-of(kind, side: "above") = {
  if type(kind) == str {
    let table = flush-stretch.get()
    assert(kind in table, message: "procrustes: unknown kind \"" + kind
      + "\"; declare it in flush-bottom(stretch: (" + kind + ": glue(12pt, plus: 2pt)))")
    table.at(kind).at(side)
  } else {
    to-sides(kind).at(side)
  }
}

/// The natural size of a kind's glue (or of a glue), as an absolute length,
/// e.g. for an element's own `above` or `below`. Call from a context.
#let natural(kind, side: "above") = glue-of(kind, side: side).natural.to-absolute()

// The fr weight of a glue: its stretch in points. Weights only matter
// relative to each other. Call from a context.
#let weight-of(kind, side: "above") = glue-of(kind, side: side).plus.to-absolute() / 1pt

// ---------------------------------------------------------------------------
// Building blocks
// ---------------------------------------------------------------------------

// Typst's fractional spacing swallows any adjacent weak spacing, so a fixed
// skip and the stretch next to it are kept apart by a zero-height block.
#let separator = block(height: 0pt, above: 0pt, below: 0pt)

// Stretch is used only in the main flow. The decision depends on state alone
// (never on the layout position), so that it converges immediately.
#let open-here() = flush-enabled.get() and not nested()

// A huge fractional fill that keeps a page ragged: before an explicit page
// break and at the end of the document it absorbs practically all leftover
// space, so the stretches on that page get (almost) nothing.
#let ragged-fill = context {
  if open-here() { v(100000fr) }
}

// The page margin on `side` as an absolute length (also for `auto`,
// relative and per-side margins). Call from a context.
#let margin-of(side) = {
  let margin = page.margin
  if type(margin) == dictionary {
    margin = margin.at(side, default: margin.at(if side in ("top", "bottom") { "y" } else { "x" }, default: margin.at("rest", default: auto)))
  }
  if margin == auto { return 2.5 / 21 * calc.min(page.width, page.height) }
  if type(margin) == relative { margin.length.to-absolute() + margin.ratio * page.height } else { margin.to-absolute() }
}

// The column of the page that a position lies in: by `page.columns`, or,
// for columns made with the `columns` function, by where the paragraphs on
// that page start (a paragraph that starts far to the right of the leftmost
// one is in a further column). Call from a context.
#let column-of(position) = {
  let left = margin-of("left")
  let width = page.width - left - margin-of("right")
  let n = page.columns
  if n > 1 { return calc.clamp(int((position.x - left) / (width / n)), 0, n - 1) }
  // Two columns of the `columns` function: some paragraph of the document
  // starts in the right half of the text area. (On a single page, the
  // right column may hold no start of a paragraph.) The columns are then
  // told apart by the middle of the text area, which lies in the gutter.
  // (Not by where the right column starts: a paragraph that starts there
  // may be indented by more than the gutter is wide, while the lines of
  // the left column end at its right edge.)
  let middle = left + width / 2
  // (On at least two pages: a title page may have, e.g., author names
  // side by side.)
  let two = query(<procrustes-par-start>).map(m => m.location().position())
    .filter(p => p.x > middle + 1pt).map(p => p.page).dedup().len() >= 2
  if two and position.x >= middle { 1 } else { 0 }
}

#let at-top() = here().position().y <= margin-of("top") + 0.5pt

// Marks paragraphs so that the automatic paragraph rule leaves them alone.
#let tagged(it) = {
  let children = it.body.fields().at("children", default: ())
  if children.len() == 0 or children.first().func() != metadata { return false }
  let value = children.first().value
  value == "procrustes:skip" or (
    type(value) == dictionary and value.at("kind", default: none) == "procrustes"
  )
}

/// Natural spacing only: no stretch inside `body` (footnotes, floats, the
/// bibliography, nested layouts).
#let no-flush(body, heading: false) = {
  flush-nesting.update(n => n + 1)
  set outline(indent: nested-flag)
  // (Paragraphs inside a heading are labelled, see auto-flow. Paragraphs
  // in other nested text are recognized by `nested`: a show rule for
  // paragraphs here would end the paragraph around an inline box.)
  if heading {
    show par: it => if tagged(it) { it } else {
      let fields = it.fields()
      let inner = fields.remove("body")
      let original-label = fields.remove("label", default: none)
      [#par(..fields, [#metadata("procrustes:skip")<procrustes-heading-par>#inner])#original-label]
    }
    body
  } else {
    body
  }
  flush-nesting.update(n => n - 1)
}

// ---------------------------------------------------------------------------
// Stretch at chosen points
// ---------------------------------------------------------------------------

/// The glue of `kind` (its `above` side) before the next element: the
/// natural size (plus `adjust`, e.g. a baseline correction) as weak spacing,
/// like the element's own `above`, then the stretch. No stretch at the top of
/// a page, where LaTeX discards the glue. The element's own `above` is
/// swallowed by the stretch, so it should not exceed the natural size.
#let stretch-before(kind, adjust: 0pt) = {
  context v(natural(kind) + adjust, weak: true)
  context if open-here() and not at-top() {
    separator
    v(weight-of(kind) * 1fr, weak: true)
  }
}

/// Put this at the very end of an element that is followed by
/// `stretch-after()`: it records where the element ends.
#let end-mark = [#metadata(none)<procrustes-end>]

/// The stretch of `kind` (its `below` side) after the preceding element. The
/// natural size is the element's own `below` (see `natural(kind, side:
/// "below")`), which is kept; the stretch swallows the next element's `above`. Typst keeps fractional spacing at the
/// end of a page or column when the following paragraph does not fit there
/// any more, so no stretch is inserted when less than `need` is left below the
/// end of the element (marked with `end-mark`; footnotes are not counted).
#let stretch-after(kind, need: 40pt) = context {
  if not open-here() { return }
  let marks = query(selector(<procrustes-end>).before(here()))
  if marks.len() == 0 { return }
  let end = marks.last().location().position()
  if page.height - margin-of("bottom") - end.y >= need {
    separator
    v(weight-of(kind, side: "below") * 1fr, weak: true)
  }
}

/// Start of a run-in heading: the glue of `kind` (natural size plus
/// `adjust`, e.g. the paragraph spacing, then the stretch); the heading text that follows begins
/// the next paragraph. The zero-height block in front fixes the position on
/// which the decision is based, so that it does not depend on the decision.
#let run-in-start(kind, adjust: 0pt, need: 40pt) = {
  context v(natural(kind) + adjust, weak: true)
  context {
    separator
    // (at the top of a page, the skip is discarded like in LaTeX)
    if open-here() and not at-top() and page.height - margin-of("bottom") - here().position().y >= need {
      v(weight-of(kind) * 1fr, weak: true)
      separator
    }
  }
}

// ---------------------------------------------------------------------------
// Automatic stretch between paragraphs and around headings
// ---------------------------------------------------------------------------

// Whether the gap at `here()` lies inside a completed column and can absorb
// spare height. Returns none while the layout is not settled. Call from a
// context. Columns are told apart by the page's vertical centre line.
// Where the flow (or its part up to the next explicit break) ends: at the
// end of its last paragraph or element. (Not at the marker after the flow:
// when the last column is full, Typst puts that marker at the top of the
// next column, which would make the last column look completed.) Call from
// a context.
#let flow-final(scope) = {
  let ends = selector.or(<procrustes-par-end>, <procrustes-x-end>)
  let breaks = query(selector(<procrustes-flow-break>).after(here())).filter(it => it.value.scope == scope)
  let found = query(if breaks.len() > 0 { ends.before(breaks.first().location()) } else { ends })
    .filter(it => it.value.at("scope", default: none) == scope)
  if found.len() == 0 {
    let document-end = query(<procrustes-document-end>).filter(it => it.value.scope == scope)
    return if document-end.len() > 0 { document-end.last().location().position() }
  }
  let positions = found.slice(calc.max(0, found.len() - 30)).map(it => it.location().position())
  positions.sorted(key: p => (p.page, column-of(p), p.y.to-absolute() / 1pt)).last()
}

#let open-gap(scope) = {
  let preceding = query(selector(<procrustes-par-end>).before(here())).filter(it => it.value.scope == scope)
  let following = query(selector(<procrustes-par-start>).after(here())).filter(it => it.value.scope == scope)
  let document-end = query(<procrustes-document-end>).filter(it => it.value.scope == scope)
  let document-start = query(<procrustes-document-start>).filter(it => it.value.scope == scope)
  if following.len() == 0 or document-end.len() == 0 or document-start.len() == 0 { return none }
  let end = if preceding.len() > 0 {
    preceding.last().location().position()
  } else {
    // No ordinary paragraph precedes (e.g. a heading right after the
    // abstract), so the gap starts here, unless that is the very top of the
    // flow, where a stretch must not move the text down.
    let start = document-start.first().location().position()
    let here-position = here().position()
    if here-position.page == start.page and calc.abs(here-position.y - start.y) < 1pt { return none }
    here-position
  }
  let next-location = following.first().location()
  let next = next-location.position()
  let same-column = column-of(end) == column-of(next)
  let final = flow-final(scope)
  if final == none { return none }
  // A used right column means the left one is complete, even on the
  // last page. Only the actual final column remains unstretched.
  let completed = end.page < final.page or (
    end.page == final.page and column-of(end) < column-of(final)
  )
  (
    open: end.page == next.page and same-column and completed,
    heading-between: query(selector(heading).after(here()).before(next-location)).len() > 0,
  )
}

// The elements of the flow that procrustes tells apart: paragraphs (by their
// markers), headings, and other block-level elements. Floating figures and
// footnotes do not count.
#let flow-elements(marker) = selector.or(
  marker, <procrustes-block>, heading, list, enum, terms, table,
  figure.where(placement: none), image, outline,
  math.equation.where(block: true), raw.where(block: true), quote.where(block: true),
)

#let is-marker-label(it, label) = it.func() == metadata and it.has("label") and it.label == label

// The next element of the flow after `here()` (or with `before`, the last
// one before it), or none. A paragraph is represented by its start (or with
// `before`, its end) marker. Call from a context.
#let neighbor(scope, before: false, self: none) = {
  let marker = if before { <procrustes-par-end> } else { <procrustes-par-start> }
  let found = query(if before { flow-elements(marker).before(here()) } else { flow-elements(marker).after(here()) })
    .filter(it => it.func() != metadata or it.value.at("scope", default: none) == scope)
    // (Not an element inside a figure, a footnote or another element, e.g.
    // a table in a floating figure.)
    .filter(it => it.func() == metadata or flush-nesting.at(it.location()) == 0)
    // (Not a block in a floating figure, e.g. a caption that a template
    // sets in a block: the last figure, paragraph or heading in front of it
    // is the floating figure.)
    .filter(it => not is-marker-label(it, <procrustes-block>) or {
      let before = query(selector.or(figure, <procrustes-par-start>, <procrustes-par-end>, heading).before(it.location()))
      before.len() == 0 or before.last().func() != figure or before.last().placement == none
    })
    // (The element whose show rule asks may come up itself.)
    .filter(it => self == none or it.func() == metadata or it.location() != self)
  if found.len() == 0 { none } else if before { found.last() } else { found.first() }
}

#let is-marker(it, label) = it != none and it.func() == metadata and it.has("label") and it.label == label

// Whether the next element of the flow after `here()` (or with `before`,
// the last one before it) is a paragraph of the flow `scope`, and not, e.g.,
// a list, an equation, a table or a heading. A fractional space replaces the
// spacing between two elements, which procrustes restores only where it knows
// it. Call from a context.
#let neighbor-is-paragraph(scope, before: false, self: none) = is-marker(
  neighbor(scope, before: before, self: self), if before { <procrustes-par-end> } else { <procrustes-par-start> })

// Whether a space between the positions `a` and `b` lies inside a completed
// column: both in the same column, which is not the last one of the flow
// (or of its part before an explicit break). Call from a context.
// Whether a position is at the bottom of its column. A marker in front of
// an element that does not fit any more stays there, while the element goes
// on to the next column. Call from a context.
#let at-bottom(position) = position.y >= page.height - margin-of("bottom") - 0.5pt

// Whether something of the height `h` (in pt) that starts at `position`
// ends inside its column. Call from a context.

#let open-between(scope, a, b) = {
  let document-end = query(<procrustes-document-end>).filter(it => it.value.scope == scope)
  if document-end.len() == 0 { return false }
  let final = flow-final(scope)
  if final == none { return false }
  let completed = a.page < final.page or (a.page == final.page and column-of(a) < column-of(final))
  a.page == b.page and column-of(a) == column-of(b) and completed and not at-bottom(b)
}

// Whether the column in which `a` lies is completed and has a floating
// figure at its bottom, while `b` (the next element) is in a later column:
// then the space at the end of the column, above the figure, can stretch,
// like LaTeX's \textfloatsep. (Floats leave a marker where they land, see
// auto-flow.) Call from a context.
#let float-below(scope, a, b) = {
  if a == none or b == none { return false }
  if a.page == b.page and column-of(a) == column-of(b) { return false }
  if at-bottom(a) { return false }
  let final = flow-final(scope)
  if final == none { return false }
  let completed = a.page < final.page or (a.page == final.page and column-of(a) < column-of(final))
  completed and query(<procrustes-float>).any(m => {
    let p = m.location().position()
    p.page == a.page and p.y > a.y and p.y > page.height / 2 and (m.value.wide or column-of(p) == column-of(a))
  })
}


// The distances from the baseline to the top and bottom edge of the text
// here, in pt. Call from a context.
#let ascent() = measure(text(bottom-edge: "baseline")[Xg]).height / 1pt
#let descent() = measure(text(top-edge: "baseline")[Xg]).height / 1pt

#let next-is-paragraph(scope) = neighbor-is-paragraph(scope)

// The automatic rules: `paragraphs` is the glue between paragraphs (or
// none); `headings` maps a heading level to (above: glue, below: glue) (or
// none). Only the stretch of these glues is added here; the natural sizes are
// the template's (see `natural`). As in LaTeX, the paragraph glue is added
// above a heading and below it, on top of the heading's own glue.
#let auto-flow(body, paragraphs, headings, blocks, floats) = context {
  let scope = here()
  // The stretch at the end of a column above a floating figure (see
  // float-below), after a paragraph: it replaces the paragraph's spacing,
  // which a zero-height block below it restores, so the natural layout and
  // the break stay the same.
  let float-weight = if floats == none { 0 } else { weight-of(floats) }
  let float-stretch-after-par(next, self: none) = context {
    let previous = neighbor(scope, before: true, self: self)
    if float-weight > 0 and is-marker(previous, <procrustes-par-end>) and next() != none and float-below(scope, previous.location().position(), next()) {
      v(float-weight * 1fr, weak: true)
      block(height: 0pt, above: 0pt, below: par.spacing)
    }
  }
  // Explicit breaks end a flow segment; do not stretch its short final column.
  show pagebreak: it => [#metadata((scope: scope))<procrustes-flow-break>#it]
  show colbreak: it => [#metadata((scope: scope))<procrustes-flow-break>#it]

  // Lists, equations, figures, ... in the flow, with stretchable space
  // before them (after a paragraph or another such element) and after them
  // (before a paragraph). A fractional space swallows the spacing next to
  // it, so the element is framed by zero-height blocks: made in the
  // element's show rule, they get the spacing that the template gives the
  // element (by its show-set rules) and keep it, with the stretch between
  // them and the element. So the natural layout stays exactly as it is,
  // whether a space stretches or not. The block in front is sticky, so that
  // it goes on with the element when the column breaks in front of it.
  let is-element(x) = x != none and (x.func() in (list, enum, terms, table, figure, math.equation, raw, quote) or is-marker(x, <procrustes-block>))
  let element(it, marker: false) = context {
    if nested() or blocks == none { return no-flush(it) }
    // (Blocks have no location of their own; they leave a marker in front
    // of them, for neighbor.)
    let self = if marker { none } else { it.location() }
    // (A piece of a list split into items: between the pieces goes the
    // spacing of the items.)
    let piece = if it.has("label") and str(it.label).starts-with("procrustes-piece-") { str(it.label).slice("procrustes-piece-".len()) }
    // (Read here, in the element's own show rule, where the template's
    // show-set rules for the element apply.)
    let spacing = if piece != none {
      let sp = it.at("spacing", default: auto)
      if sp == auto { sp = (it.func().spacing) }
      if sp == auto { sp = if it.at("tight", default: true) { par.leading } else { par.spacing } }
      sp
    } else { auto }
    // The frames carry markers: where the element starts (the frame in
    // front, which goes on with the element when the column breaks there)
    // and where it ends.
    let frame(sticky, inside, body) = {
      if inside and spacing != auto {
        block(height: 0pt, above: spacing, below: spacing, sticky: sticky, body)
      } else if it.func() == block {
        // (A block's own spacing, which may be given in the block itself.)
        block(height: 0pt, above: it.at("above", default: auto), below: it.at("below", default: auto), sticky: sticky, body)
      } else {
        block(height: 0pt, sticky: sticky, body)
      }
    }
    let inner = no-flush(it)
    let w = weight-of(blocks)
    // Whether the element ends in the column in which it starts.
    let whole(start, end) = {
      let (a, b) = (start.location().position(), end.location().position())
      a.page == b.page and column-of(a) == column-of(b) and not at-bottom(a)
    }
    // (Above a floating figure at the end of the previous column.)
    float-stretch-after-par(() => {
      let starts = query(selector(<procrustes-x-start>).after(here()))
      if starts.len() > 0 { starts.first().location().position() }
    }, self: self)
    frame(true, piece in ("middle", "last"), [#metadata((scope: scope))<procrustes-x-start>])
    // After a paragraph, a heading or another element. (Each part has its own
    // context, so that `here()` is where it is.)
    context {
      let previous = neighbor(scope, before: true, self: self)
      let start = query(selector(<procrustes-x-start>).before(here()))
      let end = query(selector(<procrustes-x-end>).after(here()))
      let open = (is-marker(previous, <procrustes-par-end>) or is-element(previous) or (previous != none and previous.func() == heading)) and start.len() > 0 and end.len() > 0 and whole(start.last(), end.first()) and {
        // (Where the previous paragraph or element ends.)
        let a = if is-element(previous) {
          let ends = query(selector(<procrustes-x-end>).before(here()))
          if ends.len() > 0 { ends.last().location().position() }
        } else { previous.location().position() }
        a != none and open-between(scope, a, start.last().location().position())
      }
      v((if open { w } else { 0 }) * 1fr, weak: true)
    }
    if marker [#metadata((scope: scope))<procrustes-block>]
    inner
    // Before a paragraph or a heading.
    context {
      let next = neighbor(scope, self: self)
      let start = query(selector(<procrustes-x-start>).before(here()))
      let end = query(selector(<procrustes-x-end>).after(here()))
      let open = (is-marker(next, <procrustes-par-start>) or (next != none and next.func() == heading)) and start.len() > 0 and end.len() > 0 and whole(start.last(), end.first()) and {
        let p = next.location().position()
        let top = if next.func() == heading { p } else { (page: p.page, x: p.x, y: p.y - ascent() * 1pt) }
        open-between(scope, end.first().location().position(), top)
      }
      // (Or above a floating figure at the end of the column.)
      let below-float = not open and float-weight > 0 and next != none and end.len() > 0 and float-below(scope, end.first().location().position(), next.location().position())
      v((if open { w } else if below-float { float-weight } else { 0 }) * 1fr, weak: true)
    }
    frame(false, piece in ("first", "middle"), [#metadata((scope: scope))<procrustes-x-end>])
  }
  // A list, enumeration or term list that breaks across columns gets the
  // whole rest of the first column, so that space above it cannot stretch.
  // So it is split into one list per item, which Typst puts one after the
  // other, breaking between them. Between them goes the spacing of the
  // items (`spacing`, or par.leading for a tight list and par.spacing
  // otherwise) and, inside a completed column, the stretch.
  let split-list(it) = {
    if it.children.len() <= 1 or nested() or blocks == none or it.at("reversed", default: false) == true {
      return element(it)
    }
    let fields = it.fields()
    let children = fields.remove("children")
    let _ = fields.remove("label", default: none)
    let number = it.at("start", default: auto)
    if number == auto { number = 1 }
    if it.func() == enum and not it.at("full", default: enum.full) {
      // Typst sets the numbers of an enumeration in a column as wide as the
      // widest of them ("(iii)" vs. "(i)", "10." vs. "9."), aligned by
      // `number-align`. A piece with one item would only be as wide as its
      // own number, so every number gets the width of the widest one.
      let format = it.at("numbering", default: enum.numbering)
      let numbers = ()
      let n = number
      for child in children {
        if child.at("number", default: auto) not in (auto, none) { n = child.number }
        numbers.push(n)
        n += 1
      }
      let width = calc.max(..numbers.map(n => measure(numbering(format, n)).width))
      let align-x = it.at("number-align", default: enum.number-align).x
      if align-x == none { align-x = end }
      fields.insert("numbering", (..n) => box(width: width, align(align-x, numbering(format, ..n))))
    }
    for (k, child) in children.enumerate() {
      let label = label("procrustes-piece-" + if k == 0 { "first" } else if k == children.len() - 1 { "last" } else { "middle" })
      let piece = if it.func() == enum {
        if child.at("number", default: auto) not in (auto, none) { number = child.number }
        let f = fields
        f.insert("start", number)
        number += 1
        enum(..f, child)
      } else {
        (it.func())(..fields, child)
      }
      [#piece#label]
    }
  }
  show figure: it => if it.placement == none { element(it) } else { no-flush(it) }
  show footnote.entry: it => no-flush(it)
  show list: it => context split-list(it)
  show enum: it => context split-list(it)
  show terms: it => context split-list(it)
  show table: element
  show math.equation.where(block: true): element
  show raw.where(block: true): element
  show quote.where(block: true): element
  // (Blocks and other elements that cannot be queried leave a marker, for
  // next-is-paragraph.)
  // An explicit block in which a template wraps one of these elements
  // (e.g. `block(above: 12pt, below: 7pt, it)` in a show rule for figures)
  // is the element in the flow, so it is framed instead of the element.
  // Other blocks are left alone: they may belong to a footnote entry, a
  // figure's caption or the like, which a template wraps in a block outside
  // of procrustes's reach.
  let wraps-element(c, depth: 3) = {
    if depth == 0 or type(c) != content { return false }
    if c.func() == figure { return c.placement == none }
    if c.func() in (list, enum, terms, table, quote) { return true }
    if c.func() in (math.equation, raw) { return c.block }
    if c.func() in (block, footnote, footnote.entry, figure.caption) { return false }
    let children = if c.has("children") { c.children } else if c.has("body") { (c.body,) } else if c.has("child") { (c.child,) } else { () }
    children.any(x => wraps-element(x, depth: depth - 1))
  }
  let holds-float(c, depth: 3) = {
    if depth == 0 or type(c) != content { return false }
    if c.func() == figure { return c.placement != none }
    let children = if c.has("children") { c.children } else if c.has("body") { (c.body,) } else if c.has("child") { (c.child,) } else { () }
    children.any(x => holds-float(x, depth: depth - 1))
  }
  // (Typst makes a block around the body and caption of every figure.)
  let holds-caption(c, depth: 3) = {
    if depth == 0 or type(c) != content { return false }
    if c.func() == figure.caption { return true }
    let children = if c.has("children") { c.children } else if c.has("body") { (c.body,) } else if c.has("child") { (c.child,) } else { () }
    children.any(x => holds-caption(x, depth: depth - 1))
  }
  show block: it => if it.height != 0pt and wraps-element(it.at("body", default: none)) and not holds-caption(it.at("body", default: none)) { element(it, marker: true) } else if it.height == 0pt { no-flush(it) } else {
    // (Not a block around a floating figure, which is not in the flow.)
    [#context if not nested() and not holds-float(it.at("body", default: none)) [#metadata((scope: scope))<procrustes-block>]#no-flush(it)]
  }
  // (Not for shapes, grids and the like, which are mostly inside figures:
  // the nesting state does not reach into a floating figure, whose content
  // comes where it is placed.)
  show box: it => no-flush(it)
  // Floating figures (and other floats) leave a marker where they land.
  show place: it => {
    let body = it.body
    let marked = body.func() == [].func() and body.children.len() > 0 and is-marker-label(body.children.first(), <procrustes-float>)
    if not it.float or marked { return it }
    let fields = it.fields()
    let _ = fields.remove("body")
    let alignment = fields.remove("alignment", default: start)
    place(alignment, ..fields, [#metadata((wide: it.at("scope", default: "column") == "parent"))<procrustes-float>#body])
  }

  // Headings carry stretchable space above and below, only inside a
  // completed column. A weak fractional space replaces the weak spaces next
  // to it, which would drop the natural skips (the heading's block spacing
  // and the paragraph spacing). A zero-height block between it and the
  // heading keeps the heading's own skip, so the natural skip and the stretch
  // add up. The separator below is sticky like the heading, so that a heading
  // is never stranded at the bottom of a column. (A sticky separator above
  // makes the layout oscillate.)
  let separator(sticky) = block(height: 0pt, above: 0pt, below: 0pt, sticky: sticky)
  // (A level without glue, e.g. a run-in heading, gets no stretch.)
  let heading-spec(level) = if headings == none { none } else if type(headings) == function { headings(level) } else { headings.at(str(level), default: none) }
  // Some templates set a heading as a paragraph of text (not as a block),
  // with spacing of their own around it. Typst then treats it like a
  // paragraph, e.g. indents the paragraph after it. Separators around
  // such a heading would change both, so it gets no stretch. (Paragraphs
  // inside a heading are labelled, see no-flush.) Call from a context: in
  // front of the heading at `location` (`before`) or after it.
  let par-like(location, before) = {
    let kinds = selector.or(<procrustes-heading-par>, <procrustes-par-start>, heading)
    let is-mark(x) = x.func() == metadata and x.has("label") and x.label == <procrustes-heading-par>
    if before {
      // (This heading itself may come first.)
      let found = query(kinds.after(here())).filter(x => x.func() != heading or x.location() != location)
      found.len() > 0 and is-mark(found.first())
    } else {
      let found = query(kinds.before(here()))
      found.len() > 0 and is-mark(found.last())
    }
  }
  let extra() = if paragraphs == none { 0 } else { weight-of(paragraphs) }
  // The stretch above a heading comes in front of it. The stretch below it
  // comes in front of the next paragraph (see below).
  show heading: it => {
    let spec = heading-spec(it.level)
    if spec == none { return no-flush(it, heading: true) }
    context {
      let gap = open-gap(scope)
      // (The heading itself comes before here: its show rule makes this.)
      let on = gap != none and gap.open and neighbor-is-paragraph(scope, before: true, self: it.location()) and not par-like(it.location(), true)
      if on {
        v((weight-of(to-sides(spec)) + extra()) * 1fr, weak: true)
        separator(false)
      }
    }
    // (No stretch above a floating figure at the end of the previous
    // column here: Typst moves the zero-height block that keeps the spacing
    // on to the next column with the sticky heading.)
    no-flush(it, heading: true)
  }

  // The stretch after a paragraph or a heading goes in front of the next
  // paragraph, not right after them. Typst decides where a floating figure
  // goes (top or bottom, this column or the next) with the height that is
  // left when it comes to the figure, without the weak spacing that is still
  // pending there. Spacing fixed between a paragraph (or a heading) and a
  // figure that follows it in the text would change that decision.
  let stretch-in-front() = context {
    let previous = neighbor(scope, before: true)
    if is-marker(previous, <procrustes-par-end>) and paragraphs != none {
      // Only between two paragraphs: the spacing in front of other elements
      // (lists, equations, figures, ...) is their own, and a fractional
      // space would replace it.
      let gap = open-gap(scope)
      if gap != none and gap.open and not gap.heading-between {
        // Weak fractional space suppresses the natural par.spacing.
        // Restore that minimum explicitly, only for an internal gap.
        v(par.spacing)
        v(weight-of(paragraphs) * 1fr, weak: true)
      }
    } else if previous != none and previous.func() == heading {
      let spec = heading-spec(previous.level)
      let gap = if spec != none { open-gap(scope) }
      if gap != none and gap.open and not par-like(previous.location(), false) {
        separator(true)
        v((weight-of(to-sides(spec), side: "below") + extra()) * 1fr, weak: true)
      }
    }
  }

  show par: it => {
    // The inline marker also guards against applying this transformation again
    // when Typst sees the reconstructed paragraph. Keep original par labels.
    if tagged(it) {
      it
    } else {
      // (Paragraphs in footnotes, figures, boxes and other nested text keep
      // their spacing.)
      context if nested() { it } else {
        let fields = it.fields()
        let original = fields.remove("body")
        let original-label = fields.remove("label", default: none)
        stretch-in-front()
        // Above a floating figure at the end of the previous column. The
        // zero-height block in front would drop the first-line indent of a
        // paragraph after a paragraph, so the indent is kept explicitly.
        let next = () => {
          let starts = query(selector(<procrustes-par-start>).after(here()))
          if starts.len() > 0 { starts.first().location().position() }
        }
        let previous = neighbor(scope, before: true)
        let after-float = float-weight > 0 and is-marker(previous, <procrustes-par-end>) and next() != none and float-below(scope, previous.location().position(), next())
        if after-float {
          v(float-weight * 1fr, weak: true)
          block(height: 0pt, above: 0pt, below: par.spacing)
          let indent = fields.at("first-line-indent", default: par.first-line-indent)
          if type(indent) == dictionary and not indent.at("all", default: false) and indent.amount != 0pt {
            fields.insert("first-line-indent", (amount: indent.amount, all: true))
          }
        }
        [#par(..fields, [#metadata((kind: "procrustes", scope: scope))<procrustes-par-start>#original#metadata((kind: "procrustes", scope: scope))<procrustes-par-end>])#original-label]
      }
    }
  }
  [#metadata((scope: scope))<procrustes-document-start>]
  body
  [#metadata((scope: scope))<procrustes-document-end>]
}

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

/// Flush-bottom layout for the body. Use as `#show: flush-bottom.with(...)`.
///
/// - `stretch`: the glue of each named kind of space that the template
///   places with `stretch-before`, `stretch-after` and `run-in-start`, e.g.
///   `(display: glue(12pt, plus: 2pt), proof: glue(6pt, plus: 6pt))`. A kind
///   can have different glue above and below: `(above: glue(14pt, plus:
///   2pt), below: glue(12pt, plus: 2pt))`. A plain length is rigid glue.
/// - `paragraphs`: the glue between consecutive paragraphs (LaTeX's
///   `\parskip`, e.g. `glue(0pt, plus: 1pt)`), or none for no stretch there.
/// - `headings`: the glue around headings, as a function from a heading
///   level to `(above: glue, below: glue)` or a dictionary with the levels as
///   keys ("1", "2", ...), or none. Only for templates that do not place
///   heading stretch themselves.
/// - `blocks`: the glue between a paragraph and a list, enumeration, term
///   list, display equation, code block, block quote, table or figure in the
///   flow (and between two of them), or none. Its natural size replaces the
///   spacing that Typst or the template gives them. By default, the stretch
///   of `paragraphs` with `par.spacing` as the natural size.
/// - `enabled`: false gives natural spacing everywhere.
#let flush-bottom(body, enabled: true, stretch: (:), paragraphs: none, headings: none, blocks: auto, floats: auto) = {
  assert(sys.version >= version(0, 15, 0),
    message: "procrustes needs Typst 0.15 or newer (weak fractional spacing).")
  flush-enabled.update(enabled)
  flush-stretch.update(stretch.pairs().map(((kind, value)) => (kind, to-sides(value))).to-dict())
  if paragraphs != none { paragraphs = to-glue(paragraphs) }
  // (By default, the stretch of the paragraph glue, with par.spacing as
  // the natural size.)
  if blocks == auto { blocks = if paragraphs == none { none } else { (..paragraphs, par-spacing: true) } } else if blocks != none { blocks = to-glue(blocks) }
  // (By default, twice the stretch of the paragraph glue, as in LaTeX:
  // \textfloatsep has 2pt of stretch, \parskip 1pt.)
  if floats == auto { floats = if paragraphs == none { none } else { (..paragraphs, plus: 2 * paragraphs.plus) } } else if floats != none { floats = to-glue(floats) }
  if enabled and (paragraphs != none or headings != none or blocks != none) {
    // The automatic rules find the completed columns by introspection, so
    // the last column and columns before a break never get stretch anyway.
    auto-flow(body, paragraphs, headings, blocks, floats)
  } else {
    // Only the stretch at chosen points: a huge fill keeps the last page and
    // pages ending in a page break ragged.
    show pagebreak: it => { ragged-fill; it }
    body
    ragged-fill
  }
  flush-enabled.update(false)
}
