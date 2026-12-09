// Linguistic example environment with automatic numbering
// Similar to linguex's \ex. command in LaTeX
//
// Create a numbered linguistic example
//
// Generates numbered examples (1), (2), etc. similar to linguex in LaTeX.
//
// Arguments:
// - body (content): The example content
// - number-dy (length): Vertical offset for the number (optional; default: 0.4em)
// - caption (string): Caption for outline (hidden in document; optional)
// - title (content): Optional title shown on the same line as the number
// - labels (array): Optional labels for sub-examples in list mode (e.g., (<s1a>, <s1b>))
// - indent (length): Space before the example number (default: 0em)
// - num-width (auto | length): Width of the number column
//     (default: auto = 2.5em with sub-examples, natural width otherwise)
// - num-gap (auto | length): Space between the number column and what follows
//     (default: auto = 0em with sub-examples, 0.75em otherwise)
// - label-width (length): Width of the sub-example letter column, i.e. from the
//     start of the letter to the start of the text (default: 1.5em)
// - row-gap (length): Vertical space between sub-examples, and between the
//     title and the body when `title` is given (default: 1em)
// - judgments (str | content | array): Grammaticality judgments placed in their
//     own right-aligned column before the text, so sentences stay aligned.
//     An array gives one judgment per sub-example ("" or none for no mark);
//     a single str/content marks a single-item example.
//     e.g., judgments: ("", "*", "??")
// - judgment-width (auto | length): Width reserved for judgments. auto: as wide
//     as the widest mark, and no column without marks. A length (e.g. 1em)
//     reserves that width in every example, judged or not, so text lines up
//     across examples; a wider mark still widens its own example.
//
// Returns: Numbered example that can be labeled and referenced
//
// Smart modes — detected automatically from body content:
//
// Single item (auto-numbered):
//   #eg[#move("[CP Who ...]", arrows: (...))] <eg-wh>
//
// Sub-examples with list syntax (auto-lettered):
//   #eg[
//     - Who do you think saw Mary?
//     - #move("[CP Who ...]", arrows: (...))
//   ] <eg-wh>
//
// Sub-examples with labels:
//   #eg(labels: (<s1a>, <s1b>))[
//     - Who do you think saw Mary?
//     - #move("[CP Who ...]", arrows: (...))
//   ] <eg-wh>
//
// Legacy table mode (when body is a table — backward compatible):
//   #eg()[
//     #table(
//       columns: 3,
//       stroke: none,
//       align: (left + bottom, left + bottom, left + top),
//       [#eg-num-label()<eg-syn1>], [#subex-label()<eg-a>], [sentence a],
//       [],                         [#subex-label()<eg-b>], [sentence b],
//     )
//   ]

// Counters
#let example-counter = counter("linguistic-example")
#let subex-counter = counter("linguistic-subexample")

// Alphabet for sub-example lettering (a, b, c...)
#let letters = "abcdefghijklmnopqrstuvwxyz"

// Classify body content to determine rendering mode
// Typst's `- item` syntax creates list.item elements in a sequence (not wrapped in a list)
#let _classify-body(body) = {
  if body.func() == list.item { return "list" }
  if body.func() == table { return "legacy" }
  if body.has("children") {
    for child in body.children {
      if child.func() == list.item { return "list" }
      if child.func() == table { return "legacy" }
    }
  }
  "single"
}

// Extract list items from body (may be nested in a sequence)
#let _extract-items(body) = {
  if body.func() == list.item { return (body,) }
  if body.has("children") {
    return body.children.filter(c => c.func() == list.item)
  }
  ()
}

// Reject negative spacing: it makes lines overlap. A length mixing em and pt
// (e.g. 1em - 2pt) is only rejected when neither part is positive.
// Shared by eg() and gloss(); `fname` names the caller in the error.
#let _check-nonneg(fname, args) = {
  for (name, value) in args {
    // Split into length and ratio parts; auto and fr values are not checked
    let (len, rat) = if type(value) == relative {
      (value.length, value.ratio)
    } else if type(value) == length {
      (value, 0%)
    } else if type(value) == ratio {
      (0pt, value)
    } else {
      continue
    }
    if rat < 0% or (len.abs < 0pt and len.em <= 0) or (len.em < 0 and len.abs <= 0pt) {
      panic(fname + "(): `" + name + "` can't be negative (got " + repr(value) + ").")
    }
  }
}

// Normalize a judgment value to content (none when there is no mark)
#let _judgment-cell(j) = {
  if j == none or j == "" or j == [] { return none }
  if type(j) == str { text(j) } else { j }
}

// A judgment cell. With a fixed `judgment-width`, a zero-height strut keeps the
// column at least that wide (a wider mark still widens it, so nothing overlaps).
#let _jcell(j, judgment-width) = {
  let mark = if j == none { [] } else { j }
  if judgment-width == auto { mark } else {
    stack(dir: ttb, box(width: judgment-width, height: 0pt), mark)
  }
}

// True when any judgment is given
#let _has-judgments(judgments) = {
  if judgments == none { return false }
  if type(judgments) == array {
    return judgments.any(j => _judgment-cell(j) != none)
  }
  _judgment-cell(judgments) != none
}

// Build a grid from list items with auto numbering and lettering
#let _build-subex-grid(
  items,
  labels,
  numbered: true,
  num-width: auto,
  num-gap: auto,
  label-width: 1.5em,
  row-gap: 1em,
  judgments: none,
  judgment-width: auto,
) = {
  if judgments != none and type(judgments) != array {
    panic("eg(): with sub-examples, `judgments` must be an array with one entry per sub-example, e.g. (\"\", \"*\").")
  }
  // The judgment column exists when a mark is given or its width is fixed
  let judged = _has-judgments(judgments) or judgment-width != auto
  let cells = ()
  for (i, item) in items.enumerate() {
    // Column 1: example number on first row only (skip when title handles numbering)
    if numbered {
      let num-cell = if i == 0 {
        context {
          subex-counter.update(0)
          example-counter.step()
          [(#(example-counter.get().first() + 1))]
        }
      } else { [] }
      cells.push(num-cell)
    }

    // Column 2: sub-example letter (a., b., c.)
    let letter-fig = figure(
      // align(left): a figure centres its body, which centred the letter in its column
      align(left, box(baseline: 0pt, context {
        set par(first-line-indent: 0em)
        subex-counter.step()
        let n = subex-counter.get().first()
        [#letters.at(n).]
      })),
      kind: "linguistic-subexample",
      supplement: none,
      numbering: none,
    )
    // Attach label if provided (label must immediately follow figure, no whitespace)
    let letter-cell = if labels != () and i < labels.len() {
      [#letter-fig#labels.at(i)]
    } else {
      letter-fig
    }

    cells.push(letter-cell)
    if judged {
      let j = if judgments != none and i < judgments.len() {
        _judgment-cell(judgments.at(i))
      } else { none }
      cells.push(_jcell(j, judgment-width))
    }
    cells.push(item.body)
  }

  let cols = ()
  let gutters = ()
  let aligns = ()
  if numbered {
    cols.push(if num-width == auto { 2.5em } else { num-width })
    gutters.push(if num-gap == auto { 0em } else { num-gap })
    aligns.push(left + top)
  }
  cols.push(label-width)
  aligns.push(left + top)
  if judged {
    gutters.push(0em)
    cols.push(auto)
    aligns.push(right + top)
    gutters.push(0.1em)
  } else {
    gutters.push(0em)
  }
  cols.push(1fr)
  aligns.push(left + top)

  grid(
    columns: cols,
    column-gutter: gutters,
    row-gutter: row-gap,
    align: aligns,
    ..cells,
  )
}

// Main example function
#let eg(
  number-dy: 0.4em,
  caption: none,
  title: none,
  labels: (),
  indent: 0em,
  num-width: auto,
  num-gap: auto,
  label-width: 1.5em,
  row-gap: 1em,
  judgments: none,
  judgment-width: auto,
  body,
) = {
  _check-nonneg("eg", (
    judgment-width: judgment-width,
    indent: indent,
    num-width: num-width,
    num-gap: num-gap,
    label-width: label-width,
    row-gap: row-gap,
  ))

  let grid-opts = (
    num-width: num-width,
    num-gap: num-gap,
    label-width: label-width,
    row-gap: row-gap,
    judgments: judgments,
    judgment-width: judgment-width,
  )

  // Single-item judgment: one mark placed right before the body
  let single-judgment = if judgments == none {
    none
  } else if type(judgments) == array {
    if judgments.len() > 0 { _judgment-cell(judgments.first()) } else { none }
  } else {
    _judgment-cell(judgments)
  }

  // Number column and gap for single/title modes
  let single-num-col = if num-width == auto { auto } else { num-width }
  let single-gap = if num-gap == auto { 0.75em } else { num-gap }

  // Single-item and title layouts: number | (judgment) | body.
  // The judgment gets its own column in the same grid rather than a nested
  // grid, so document-level `show grid` rules can't separate it from the number.
  let single-judged = single-judgment != none or judgment-width != auto
  let single-jcell = _jcell(single-judgment, judgment-width)
  let single-cols = if single-judged {
    (single-num-col, auto, 1fr)
  } else {
    (single-num-col, 1fr)
  }
  let single-gutters = if single-judged { (single-gap, 0.1em) } else { (single-gap,) }
  let single-aligns = if single-judged {
    (left + top, right + top, left + top)
  } else {
    (left + top, left + top)
  }
  // A row of the single layout: num, then content spanning judgment + body
  let _span-row(first, rest) = if single-judged {
    (first, grid.cell(colspan: 2, align: left + top, rest))
  } else {
    (first, rest)
  }

  let content = if title != none {
    // Title case: (num | title) / ([] | smart body)
    let num = context {
      subex-counter.update(0)
      example-counter.step()
      [(#(example-counter.get().first() + 1))]
    }
    let body-row = if _classify-body(body) == "list" {
      let items = _extract-items(body)
      _span-row([], _build-subex-grid(items, labels, numbered: false, ..grid-opts))
    } else if single-judged {
      ([], single-jcell, body)
    } else {
      ([], body)
    }
    grid(
      columns: single-cols,
      column-gutter: single-gutters,
      row-gutter: row-gap,
      align: single-aligns,
      .._span-row(num, title),
      ..body-row,
    )
  } else {
    let mode = _classify-body(body)
    if mode == "list" {
      // List mode: auto number + auto letter sub-examples
      let items = _extract-items(body)
      _build-subex-grid(items, labels, ..grid-opts)
    } else if mode == "single" {
      // Single-item mode: auto number to the left
      let num = context {
        subex-counter.update(0)
        example-counter.step()
        [(#(example-counter.get().first() + 1))]
      }
      grid(
        columns: single-cols,
        column-gutter: single-gutters,
        align: single-aligns,
        num, ..(if single-judged { (single-jcell,) } else { () }), body,
      )
    } else {
      // Legacy table mode: user manages numbering via eg-num-label() / subex-label()
      let step = context {
        subex-counter.update(0)
        example-counter.step()
        []
      }
      grid(
        columns: (auto, 1fr),
        column-gutter: 0pt,
        align: (left + top, left + top),
        step, body,
      )
    }
  }
  let content = if indent != 0em { pad(left: indent, content) } else { content }
  figure(
    align(left, content),
    caption: if caption != none { caption } else { none },
    outlined: caption != none,
    kind: "linguistic-example",
    supplement: none,
    numbering: "(1)",
    placement: none,
    gap: 0pt,
  )
}

// Display the current example number inside an eg() body.
//
// Use as the first-column cell of a 3-column table (num | sub-label | content)
// when no title is provided. Because it lives in the same table, it can share
// bottom alignment with the sub-example labels and the sentence text.
//
// Example:
//   #eg(caption: "Example")[
//     #table(
//       columns: 3,
//       stroke: none,
//       align: (left + bottom, left + bottom, left + top),
//       [#eg-num-label()<eg-1>], [#subex-label()<eg-1a>], [sentence a],
//       [],                      [#subex-label()<eg-1b>], [sentence b],
//     )
//   ]
#let eg-num-label() = {
  // No figure wrapper — a plain box behaves consistently with subex-label()
  // in table cells without requiring explicit bottom alignment.
  box(baseline: 0pt, context {
    set par(first-line-indent: 0em)
    let n = example-counter.get().first()
    [(#n)]
  })
}

// Create a sub-example label for use in tables
//
// Generates automatic lettering (a., b., c., ...) for table rows.
// Place in the first column of each row and attach a label after it.
//
// Returns: Labelable letter marker (a., b., c., ...)
//
// Example:
//   #eg(caption: "A syntax example")[
//     #table(
//       columns: 4,
//       stroke: none,
//       align: left,
//       [#subex-label()<eg-a>], [sentence a],
//       [#subex-label()<eg-b>], [sentence b],
//     )
//   ] <eg-syn>
//
//   See @eg-syn, @eg-a, and @eg-b.
#let subex-label() = {
  // Figure must be outermost so labels attach to it (not to context)
  // Box with baseline ensures proper vertical alignment in table cells
  // Reset first-line-indent to avoid misalignment in documents with paragraph indentation
  figure(
    box(baseline: 0pt, context {
      set par(first-line-indent: 0em)
      subex-counter.step()
      let n = subex-counter.get().first()
      // get() returns value BEFORE step, so n=0,1,2... gives a,b,c...
      [#letters.at(n).]
    }),
    kind: "linguistic-subexample",
    supplement: none,
    numbering: none,
  )
}

// Show rules for linguistic examples
//
// Apply this to enable proper reference formatting for eg() and subex-label().
// References render as (1), (1a), (1b), etc.
//
// Usage: #show: eg-rules
#let eg-rules(doc) = {
  show ref: it => {
    let el = it.element
    if el != none and el.func() == figure {
      if el.kind == "linguistic-example" {
        // Reference to main example: (1)
        // at() returns value before step, so add 1
        link(el.location(), context {
          let loc = el.location()
          let num = example-counter.at(loc).first() + 1
          [(#num)]
        })
      } else if el.kind == "linguistic-subexample" {
        // Reference to sub-example: (1a)
        // Subex is inside parent eg, so example-counter already stepped (no +1)
        // Subex counter: at() returns value before step (0,1,2...)
        link(el.location(), context {
          let loc = el.location()
          let parent-num = example-counter.at(loc).first()
          let letter-num = subex-counter.at(loc).first()
          let letter = letters.at(letter-num)
          [(#parent-num#letter)]
        })
      } else {
        it
      }
    } else {
      it
    }
  }
  // Hide captions in document (they still appear in outline)
  show figure.where(kind: "linguistic-example"): it => it.body
  show figure.where(kind: "linguistic-subexample"): it => it.body
  doc
}
