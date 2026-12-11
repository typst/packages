#import "/core/util.typ": handle
#import "/core/reading/output.typ": outputs
#import "plain.typ"

// Inset, used in particular in blocks with background color
#let inset = 0.5em

// Gutter between prompt and code
#let gutter = 0.5em

// Styled block with inset on all sides
// (to align content with that of code/error blocks that have background color)
#let inset-block = block.with(
  width: 100%,
  inset: inset,
)

// Styled block for error items (error outputs or stderr streams)
#let error-block = inset-block.with(
  fill: red.lighten(90%),
)

// Styled block for cell input
#let source-block = inset-block.with(
  fill: luma(240),
)

// Make whole prompt
#let prompt(prefix, count) = {
  let count-str = if count == none { " " } else { str(count) }
  let prompt-str = prefix + "[" + count-str + "]:"
  if count in (none, "?") or count < 10 {
    // Single-character counter: pad right with an extra space
    prompt-str += " "
  }
  raw(prompt-str)
}

// Handler for code cell input
#let code-cell-input(cell, ctx: none, block-args: none, ..args) = {
  let body = grid(
    columns: 2,
    column-gutter: gutter,
    inset: (inset, 0pt),
    // First column: prompt
    prompt("In ", cell.execution_count),
    // Second column: source
    source-block(
      handle(cell.source, mime: "source-code-generic", ctx: ctx, lang: ctx.lang),
    ),
  )

  if ctx.output and outputs(cell, ..ctx.cfg).len() > 0 {
    // This is part of a code cell rendering that will also show outputs
    block-args = (below: 0pt) + block-args
  }

  // Wrapper block with styling that includes proper spacing to possible output
  block(width: 100%, ..block-args, body)
}

// Handler for whole cell output
#let code-cell-output(cell, ctx: none, ..args) = {
  let outs = outputs(cell, ..ctx.cfg, result: "dict")
  if outs.len() == 0 { return }

  let _prompt = prompt("Out", cell.execution_count)

  let rows = outs.map(out => (
    // First column: prompt but hidden except for result items
    if out.type == "result" { _prompt } else { hide(_prompt) },
    // Second column: rendered output
    out.value,
  ))

  let body = grid(
    columns: 2,
    column-gutter: gutter,
    inset: (inset, 0pt),
    ..rows.join(),
  )

  // No spacing above if this is part of a code cell rendering that showed
  // the input
  let block-args = if ctx.input { (above: 0pt) }

  // Wrapper block with proper spacing to possible input
  block(width: 100%, ..block-args, body)
}

// Handler for input placeholder derived from cell source
#let placeholder-input-from-source(source, ctx: none, ..args) = {
  let cell = (
    source: source,
    execution_count: "?", // special value for "maybe set but unknown"
  )
  let block-args = (stroke: (dash: "dashed"))
  ctx.output = false
  return code-cell-input(cell, ctx: ctx, block-args: block-args)
}

// Handler for raw cells
#let raw-cell(cell, ctx: none, ..args) = source-block(
  handle(cell.source, mime: "source-code-generic", ctx: ctx, lang: ctx.raw-lang),
)

// Handler for outputs other than errors
#let display-result(data, ctx: none, ..args) = {
  let body = handle(data, mime: "rich-output-generic", ctx: ctx, ..args)
  // Add inset only on top, to separate from cell input our previous output
  block( inset: (top: inset), body)
}

// Handler for errors
#let error(data, ctx: none, ..args) = {
  let txt = data.traceback.join("\n")
  let body = handle(txt, mime: "text-console-block", ctx: ctx, ..args)
  error-block(body)
}

// Handler for streams of all kinds
#let stream-any(data, ctx: none, block: inset-block, ..args) = {
  let body = handle(data, mime: "stream-generic", ctx: ctx, ..args)
  return block(body)
}

// Theme dictionary
#let theme = plain.theme + (
  raw-cell: raw-cell,
  result: display-result,
  display: display-result,
  error: error,
  stream-stderr: stream-any.with(block: error-block),
  stream-stdout: stream-any,
  stream-merged: stream-any,
  code-cell-input: code-cell-input,
  code-cell-output: code-cell-output,
  placeholder-input-from-source: placeholder-input-from-source,
)
