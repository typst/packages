// Interlinear glossed examples with automatic numbering
// Creates aligned word-by-word glosses; wrap text in {} for small-caps
//
// Generates numbered glossed examples that share the (1), (2)... sequence with eg().
//
// Arguments:
// - body (content): List items — all but last are alignment lines, last is free translation
// - per (int or none): Lines per sub-gloss group (none = single gloss)
// - labels (array): Optional labels for sub-glosses (e.g., (<gl-a>, <gl-b>))
// - caption (string): Caption for outline (hidden in document; optional)
// - spacing (length): Vertical spacing between gloss lines (default: 0.75em)
// - title (content or none): Title line shown above the gloss (not space-parsed)
// - escape (array): Indices of alignment lines that span all columns untokenized
// - indent (length): Space before the example number (default: 0em)
// - num-width (length): Width of the number column (default: 2em)
// - num-gap (auto | length): Space after the number column
//     (default: auto = 1.25em with sub-glosses, 0.75em otherwise)
// - label-width (length): Width of the sub-gloss letter column, i.e. from the
//     start of the letter to the first word (default: 2.25em)
// - word-gap (length): Horizontal space between aligned words (default: 0.75em)
// - row-gap (auto | length): Vertical space between sub-glosses
//     (default: auto = 2 × spacing)
// - judgments (str | content | array): Grammaticality judgments, placed in a
//     right-aligned column before the first line, so the words below stay
//     aligned. An array gives one judgment per sub-gloss ("" or none for no
//     mark); a single str/content marks a single gloss.
// - judgment-width (auto | length): Width reserved for judgments. auto: as wide
//     as the widest mark, and no column without marks. A length (e.g. 1em)
//     reserves that width in every gloss, judged or not, so words line up
//     across examples; a wider mark still widens its own gloss.
//
// Returns: Numbered glossed example that can be labeled and referenced
//
// Single gloss:
//   #gloss()[
//     - eu gosto de maçã
//     - I like-{1sg.prs} of apple
//     - 'I like apples'
//   ] <eg-pt>
//
// With title:
//   #gloss(title: [Inuktitut])[
//     - Qasuiirsarvigssarsingitluinarnarpuq
//     - tired not cause-to-be place-for suitable ...
//     - 'Someone did not find a completely suitable resting place.'
//   ]
//
// Sub-glosses:
//   #gloss(per: 3, labels: (<gl-a>, <gl-b>))[
//     - eu gosto de maçã
//     - I like-{1sg.prs} of apple
//     - 'I like apples'
//     - elle aime les pommes
//     - she like.{3sg.prs} the.{pl} apple.{pl}
//     - 'She likes apples'
//   ] <eg-multi>

#import "eg.typ": _check-nonneg, _judgment-cell, example-counter, letters, subex-counter

// Extract list items from body (may be nested in a sequence)
#let _extract-items(body) = {
  if body.func() == list.item { return (body,) }
  if body.has("children") {
    return body.children.filter(c => c.func() == list.item)
  }
  ()
}

// Recursively convert Typst content to a plain string
// Handles text nodes, sequences, and spaces
#let _content-to-string(c) = {
  if type(c) == str { return c }
  if c.has("text") { return c.text }
  if c.has("children") {
    let result = ""
    for child in c.children {
      if child.has("text") { result += child.text } else if child.has("children") {
        for grandchild in child.children {
          if grandchild.has("text") { result += grandchild.text } else { result += " " }
        }
      } else { result += " " }
    }
    return result
  }
  " "
}

// Format a single gloss token: text inside {} gets small-capped
// "like-{1prs.sg}" → like- + sc(1prs.sg)
#let _format-gloss-token(token) = {
  if not token.contains("{") { return [#token] }
  // Split by { and } to find small-cap regions
  let result = []
  let remaining = token
  while remaining.contains("{") {
    let open = remaining.position("{")
    let before = remaining.slice(0, open)
    remaining = remaining.slice(open + 1)
    if remaining.contains("}") {
      let close = remaining.position("}")
      let sc-text = remaining.slice(0, close)
      remaining = remaining.slice(close + 1)
      result = result + [#before] + smallcaps[#sc-text]
    } else {
      // No closing brace, treat { as literal
      result = result + [#before\{#remaining]
      remaining = ""
    }
  }
  if remaining != "" {
    result = result + [#remaining]
  }
  result
}

// Tokenize alignment lines into arrays of tokens
#let _tokenize-lines(line-strings) = {
  line-strings.map(line => line.split(regex("\\s+")).filter(s => s != ""))
}

// Build a full gloss grid: prefix columns (number/letter) + optional judgment
// column + aligned tokens + free translation row.
// prefix-widths / prefix-gaps: width of each prefix column and the gap after it
// prefix-cells: flat array of cells to prepend to each row (prefix-widths.len() per row)
// judged: whether the judgment column exists (kept for every group of a gloss so
//   sub-glosses stay aligned); judgment: the mark for this group's first line
#let _build-full-gloss(
  items,
  spacing,
  title: none,
  prefix-widths: (),
  prefix-gaps: (),
  prefix-cells: (),
  escape: (),
  word-gap: 0.75em,
  judged: false,
  judgment: none,
  judgment-width: auto,
) = {
  let prefix-cols = prefix-widths.len()
  let n = items.len()
  let align-items = items.slice(0, n - 1)
  let free-trans = items.last().body

  let line-strings = align-items.map(it => _content-to-string(it.body))
  let tokenized = _tokenize-lines(line-strings)
  // Escaped lines don't contribute to column count (they span all columns)
  let non-escaped-tokens = tokenized.enumerate().filter(((i, _)) => i not in escape).map(((_, t)) => t)
  let max-token-cols = if non-escaped-tokens.len() > 0 {
    calc.max(..non-escaped-tokens.map(t => t.len()))
  } else {
    1
  }

  let cells = ()

  // Title row (spans judgment + token columns; steals first alignment row's prefix cells)
  if title != none {
    for p in range(prefix-cols) {
      if p < prefix-cells.len() {
        cells.push(prefix-cells.at(p))
      } else {
        cells.push([])
      }
    }
    let span = max-token-cols + if judged { 1 } else { 0 }
    cells.push(grid.cell(colspan: span, align: left + bottom, title))
  }

  // Alignment rows
  for (row-idx, row) in tokenized.enumerate() {
    // Prefix cells for this row (skip first row's prefix if title already used them)
    let base = row-idx * prefix-cols
    for p in range(prefix-cols) {
      if title != none and row-idx == 0 {
        cells.push([])
      } else if base + p < prefix-cells.len() {
        cells.push(prefix-cells.at(base + p))
      } else {
        cells.push([])
      }
    }
    // Judgment cell: the mark on the first line only
    if judged {
      cells.push(if row-idx == 0 and judgment != none { judgment } else { [] })
    }
    // Token cells (escaped lines span all token columns without tokenization)
    if row-idx in escape {
      cells.push(grid.cell(colspan: max-token-cols, align-items.at(row-idx).body))
    } else {
      for col in range(max-token-cols) {
        if col < row.len() {
          cells.push(_format-gloss-token(row.at(col)))
        } else {
          cells.push([])
        }
      }
    }
  }

  // Free translation row (spans all token columns)
  for _ in range(prefix-cols) { cells.push([]) }
  if judged { cells.push([]) }
  cells.push(grid.cell(colspan: max-token-cols, free-trans))

  let col-spec = ()
  let gutters = ()
  let aligns = ()
  for (p, w) in prefix-widths.enumerate() {
    col-spec.push(w)
    gutters.push(prefix-gaps.at(p))
    aligns.push(left + bottom)
  }
  if judged {
    col-spec.push(judgment-width)
    gutters.push(0.1em)
    aligns.push(right + bottom)
  }
  // The last word column takes the rest of the line (1fr), so spanning cells
  // (title, escaped lines, free translation) never wrap just because the
  // words are narrower than they are. Words keep their natural widths.
  // In an auto-width container (e.g. `page(width: auto)`) there is no "rest of
  // the line": 1fr would collapse to zero, so the column stays auto there.
  let last = col-spec.len() + max-token-cols - 1
  for c in range(max-token-cols) {
    col-spec.push(auto)
    gutters.push(word-gap)
    aligns.push(left + bottom)
  }
  let _ = gutters.pop() // no gap after the last column

  layout(size => {
    let cols = col-spec
    if size.width != float.inf * 1pt { cols.at(last) = 1fr }
    grid(
      columns: cols,
      column-gutter: gutters,
      row-gutter: spacing,
      align: aligns,
      ..cells,
    )
  })
}

// Main gloss function
#let gloss(
  per: none,
  labels: (),
  caption: none,
  spacing: 0.75em,
  title: none,
  escape: (),
  indent: 0em,
  num-width: 2em,
  num-gap: auto,
  label-width: 2.25em,
  word-gap: 0.75em,
  row-gap: auto,
  judgments: none,
  judgment-width: auto,
  body,
) = {
  _check-nonneg("gloss", (
    spacing: spacing,
    indent: indent,
    num-width: num-width,
    num-gap: num-gap,
    label-width: label-width,
    word-gap: word-gap,
    row-gap: row-gap,
    judgment-width: judgment-width,
  ))

  let items = _extract-items(body)
  let sub-mode = per != none and items.len() > per

  if sub-mode and judgments != none and type(judgments) != array {
    panic("gloss(): with sub-glosses, `judgments` must be an array with one entry per sub-gloss, e.g. (\"\", \"*\").")
  }
  // One judgment per group (a single gloss is one group)
  let group-judgments = if judgments == none {
    ()
  } else if type(judgments) == array {
    judgments.map(_judgment-cell)
  } else {
    (_judgment-cell(judgments),)
  }
  // The judgment column exists when a mark is given or its width is fixed
  let judged = group-judgments.any(j => j != none) or judgment-width != auto
  let judgment-at(gi) = if gi < group-judgments.len() { group-judgments.at(gi) } else { none }

  // Sub-glosses are separate grids: give their judgment columns one shared
  // width (the widest mark) so the words line up across sub-glosses.
  let build(jcol) = if sub-mode {
    // Sub-glosses mode: chunk items into groups of `per`
    let groups = ()
    let i = 0
    while i + per <= items.len() {
      groups.push(items.slice(i, i + per))
      i += per
    }
    if i < items.len() {
      groups.push(items.slice(i))
    }

    // Build each sub-gloss as a flat grid, then stack them
    let sub-blocks = ()
    for (gi, group) in groups.enumerate() {
      // Build prefix cells: number (first row only) + letter (first row only)
      let n-align-lines = group.len() - 1 // all but free translation
      let prefix = ()
      for row in range(n-align-lines) {
        if row == 0 {
          // Number cell
          if gi == 0 {
            prefix.push(context {
              subex-counter.update(0)
              example-counter.step()
              [(#(example-counter.get().first() + 1))]
            })
          } else {
            prefix.push([])
          }
          // Letter cell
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
          let letter-cell = if labels != () and gi < labels.len() {
            [#letter-fig#labels.at(gi)]
          } else {
            letter-fig
          }
          prefix.push(letter-cell)
        } else {
          prefix.push([]) // empty number
          prefix.push([]) // empty letter
        }
      }

      let group-title = if gi == 0 { title } else { none }
      sub-blocks.push(_build-full-gloss(
        group,
        spacing,
        title: group-title,
        prefix-widths: (num-width, label-width),
        prefix-gaps: (if num-gap == auto { 1.25em } else { num-gap }, 0em),
        prefix-cells: prefix,
        escape: escape,
        word-gap: word-gap,
        judged: judged,
        judgment: judgment-at(gi),
        judgment-width: jcol,
      ))
    }

    stack(dir: ttb, spacing: if row-gap == auto { spacing * 2 } else { row-gap }, ..sub-blocks)
  } else {
    // Single gloss mode: number in prefix column
    let n-align-lines = items.len() - 1
    let prefix = ()
    for row in range(n-align-lines) {
      if row == 0 {
        prefix.push(context {
          subex-counter.update(0)
          example-counter.step()
          [(#(example-counter.get().first() + 1))]
        })
      } else {
        prefix.push([])
      }
    }

    _build-full-gloss(
      items,
      spacing,
      title: title,
      prefix-widths: (num-width,),
      prefix-gaps: (if num-gap == auto { 0.75em } else { num-gap },),
      prefix-cells: prefix,
      escape: escape,
      word-gap: word-gap,
      judged: judged,
      judgment: judgment-at(0),
      judgment-width: jcol,
    )
  }

  // Judgment column width: the widest mark, and at least `judgment-width`
  let content = if judged {
    context {
      let widths = group-judgments.filter(j => j != none).map(j => measure(j).width)
      if judgment-width != auto { widths.push(judgment-width.to-absolute()) }
      build(calc.max(..widths))
    }
  } else {
    build(auto)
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
