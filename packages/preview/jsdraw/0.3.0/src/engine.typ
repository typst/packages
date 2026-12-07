// Low-level adapter around plugin/jsdraw.wasm.
// Everything above this file talks to the engine only through `run-js`.

#let _plugin = plugin("../plugin/jsdraw.wasm")

/// Extract source text from a string or a raw block.
#let code-text(code) = {
  if type(code) == str { return code }
  if type(code) == content and code.func() == raw { return code.text }
  panic("jsdraw: `code` must be a string or a raw block, got " + str(type(code)))
}

/// Format an engine error as a readable message.
/// `line-offset` is added to the reported line (e.g. when the code sits inside a larger file).
#let format-error(err, code: "", line-offset: 0) = {
  let msg = "jsdraw: JavaScript " + err.name + ": " + err.message
  if err.limit == "steps" {
    msg = "jsdraw: execution limit exceeded (infinite loop? raise `max-steps`)"
  } else if err.limit == "memory" {
    msg = "jsdraw: out of memory (raise `memory-mb`)"
  }
  if err.file == "figure.js" and err.line > 0 {
    let lines = code.split("\n")
    let src = if err.line <= lines.len() { lines.at(err.line - 1).trim() } else { "" }
    msg += "\n  at line " + str(err.line + line-offset)
    if err.column > 0 { msg += ", column " + str(err.column) }
    if src != "" { msg += ":  " + src }
  } else if err.file != "" and err.line > 0 {
    msg += "\n  (inside " + err.file + " line " + str(err.line) + ")"
  }
  msg
}

/// Run JS code and return the decoded JSON result.
/// - prelude: JS evaluated before the user code (the shim)
/// - data: any JSON-encodable Typst value, exposed as global `input`
/// - opts: dictionary, exposed as global `__jsdraw_opts` (also: max_steps, memory_mb)
#let run-js(code, data: none, prelude: "", opts: (:), line-offset: 0) = {
  let src = code-text(code)
  let res = cbor(_plugin.run(
    bytes(prelude),
    bytes(src),
    bytes(json.encode(data, pretty: false)),
    bytes(json.encode(opts, pretty: false)),
  ))
  if not res.ok {
    assert(false, message: format-error(res.error, code: src, line-offset: line-offset))
  }
  res.value
}
