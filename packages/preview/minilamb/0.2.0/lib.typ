#let _base = plugin("minilamb_typst.wasm")

#let _resolve-mod(session) = {
  if session == none {
    _base
  } else if type(session) == dictionary and "__minilamb_mod" in session {
    session.__minilamb_mod
  } else {
    panic("expected a minilamb session created with `session()` or `none`")
  }
}

#let _unpack-session-and-arg(first, args, session) = {
  let pos = args.pos()
  if type(first) == dictionary and "__minilamb_mod" in first {
    if pos.len() != 1 {
      panic("expected expression or script argument after session")
    }
    (first, pos.at(0))
  } else {
    if pos.len() > 0 {
      panic("unexpected positional argument")
    }
    (session, first)
  }
}

#let _as-script(src) = {
  if type(src) == array {
    src.map(item => _as-script(item)).join("\n")
  } else if type(src) == content and src.func() == raw {
    src.text
  } else {
    src
  }
}

#let _build-req(
  extra: (:),
  defs: none,
  prelude: auto,
  jets: auto,
  sharing: auto,
  limit: auto,
  depth-limit: auto,
  notation: "ascii",
  numerals: true,
) = {
  let req = extra + (notation: notation, numerals: numerals)
  if defs != none {
    let joined = if type(defs) == array { defs.join("\n") } else { defs }
    req.insert("defs", joined)
  }
  if prelude != auto {
    req.insert("prelude", prelude)
  }
  if jets != auto {
    req.insert("jets", jets)
  }
  if sharing != auto {
    req.insert("sharing", sharing)
  }
  if limit != auto {
    req.insert("max_steps", limit)
  }
  if depth-limit != auto {
    req.insert("max_depth", depth-limit)
  }
  req
}

#let _render-math-fragment(src) = {
  let chars = src.clusters()
  let n = chars.len()
  let i = 0
  let out = ()
  while i < n {
    let ch = chars.at(i)
    if ch == "\\" or ch == "λ" {
      out.push(sym.lambda)
      i += 1
    } else if ch == "." {
      out.push[.]
      i += 1
      if i < n and chars.at(i) == " " {
        out.push(h(0.2em))
        i += 1
      }
    } else if ch == " " {
      out.push(h(0.2em))
      i += 1
    } else if ch == "(" or ch == ")" {
      out.push([#ch])
      i += 1
    } else if ch.match(regex("[0-9]")) != none {
      let start = i
      while i < n and chars.at(i).match(regex("[0-9]")) != none {
        i += 1
      }
      out.push([#chars.slice(start, i).join()])
    } else if ch.match(regex("[A-Za-z_]")) != none {
      let start = i
      while i < n and chars.at(i).match(regex("[A-Za-z0-9_']")) != none {
        i += 1
      }
      let ident = chars.slice(start, i).join()
      out.push(math.italic(ident))
    } else {
      out.push([#ch])
      i += 1
    }
  }
  out.join()
}

/// Converts a lambda calculus string into inline Typst math content.
#let to-math(src, redex: none, highlight-color: rgb("#b8332a")) = {
  let body = if redex == none {
    _render-math-fragment(src)
  } else {
    let (start, end) = redex.redex
    let before = src.slice(0, start)
    let mid = src.slice(start, end)
    let after = src.slice(end)
    _render-math-fragment(before)
    math.underline(text(fill: highlight-color, _render-math-fragment(mid)))
    _render-math-fragment(after)
  }
  math.equation(block: false, body)
}

/// Creates a stateful session handle backed by `plugin.transition`.
#let session(
  prelude: true,
  jets: true,
  sharing: true,
  limit: 500000,
  depth-limit: 256,
  notation: "ascii",
  numerals: true,
) = {
  let opts = (
    prelude: prelude,
    jets: jets,
    sharing: sharing,
    max_steps: limit,
    max_depth: depth-limit,
    notation: notation,
    numerals: numerals,
  )
  (__minilamb_mod: plugin.transition(_base.session_init, cbor.encode(opts)))
}

/// Returns a new session with definitions or `:commands` applied.
#let define(s, code) = {
  let mod = _resolve-mod(s)
  let script = _as-script(code)
  (__minilamb_mod: plugin.transition(mod.session_exec, bytes(script)))
}

/// Evaluates a lambda calculus expression.
/// Accepts `eval(code, ..)` or `eval(session, code, ..)`.
/// `format`: `"text"` (default), `"math"`, or `"data"`.
#let eval(
  first,
  session: none,
  defs: none,
  prelude: auto,
  jets: auto,
  sharing: auto,
  limit: auto,
  depth-limit: auto,
  format: "text",
  notation: "ascii",
  numerals: true,
  aliases: false,
  include-ast: false,
  ..args,
) = {
  let (s, code) = _unpack-session-and-arg(first, args, session)
  let mod = _resolve-mod(s)
  let req = _build-req(
    extra: (code: code, include_ast: include-ast),
    defs: if defs == none { none } else { _as-script(defs) },
    prelude: prelude,
    jets: jets,
    sharing: sharing,
    limit: limit,
    depth-limit: depth-limit,
    notation: notation,
    numerals: numerals,
  )
  let data = cbor(mod.eval(cbor.encode(req)))
  if format == "data" {
    data
  } else if format == "math" {
    to-math(data.output)
  } else if format == "text" {
    if aliases and data.aliases.len() > 0 {
      data.output + "  -- " + data.aliases.join(", ")
    } else {
      data.output
    }
  } else {
    panic("unknown eval format: " + repr(format))
  }
}

/// Shorthand for `eval(..., format: "math", ..)`.
#let math-eval(first, ..args) = {
  eval(first, format: "math", ..args)
}

/// Runs a multi-statement `.lc` script and returns structured item dictionaries.
/// Accepts `run(script, ..)` or `run(session, script, ..)`.
#let run(
  first,
  session: none,
  defs: none,
  prelude: auto,
  jets: auto,
  sharing: auto,
  limit: auto,
  depth-limit: auto,
  notation: "ascii",
  numerals: true,
  ..args,
) = {
  let (s, raw_script) = _unpack-session-and-arg(first, args, session)
  let mod = _resolve-mod(s)
  let req = _build-req(
    extra: (script: _as-script(raw_script)),
    defs: if defs == none { none } else { _as-script(defs) },
    prelude: prelude,
    jets: jets,
    sharing: sharing,
    limit: limit,
    depth-limit: depth-limit,
    notation: notation,
    numerals: numerals,
  )
  cbor(mod.run(cbor.encode(req)))
}

/// Formats a `.lc` script as a REPL transcript code block.
#let repl(
  first,
  session: none,
  defs: none,
  prelude: auto,
  jets: auto,
  sharing: auto,
  limit: auto,
  depth-limit: auto,
  notation: "ascii",
  numerals: true,
  stats: false,
  aliases: true,
  ..args,
) = {
  let items = run(
    first,
    session: session,
    defs: defs,
    prelude: prelude,
    jets: jets,
    sharing: sharing,
    limit: limit,
    depth-limit: depth-limit,
    notation: notation,
    numerals: numerals,
    ..args,
  )
  let lines = ()
  for item in items {
    lines.push("> " + item.statement)
    if item.kind == "evaluated" {
      let out = item.output
      if aliases and item.aliases.len() > 0 {
        out += "  -- " + item.aliases.join(", ")
      }
      lines.push(out)
      if stats {
        let st = item.stats
        lines.push("-- " + str(st.beta_steps) + " beta steps, " + str(st.jet_hits) + " jet hits, " + str(st.memo_hits) + " shared")
      }
    } else if item.kind == "command" {
      lines.push(item.output)
    }
  }
  raw(lines.join("\n"), block: true)
}

/// Traces normal-order beta reduction step by step.
/// Accepts `trace(expr, ..)` or `trace(session, expr, ..)`.
/// `mode`: `"named"` (default) or `"canonical"`.
#let trace(
  first,
  session: none,
  defs: none,
  prelude: auto,
  mode: "named",
  limit: 100,
  notation: "ascii",
  numerals: true,
  highlight: true,
  ..args,
) = {
  let (s, expr) = _unpack-session-and-arg(first, args, session)
  let mod = _resolve-mod(s)
  let req = _build-req(
    extra: (
      code: expr,
      mode: mode,
      max_steps: limit,
      highlight: highlight,
    ),
    defs: if defs == none { none } else { _as-script(defs) },
    prelude: prelude,
    notation: notation,
    numerals: numerals,
  )
  cbor(mod.trace(cbor.encode(req)))
}

/// Renders a step-by-step beta-reduction derivation in math or text mode.
/// Accepts `derivation(expr, ..)` or `derivation(session, expr, ..)`.
#let derivation(
  first,
  session: none,
  defs: none,
  prelude: auto,
  mode: "named",
  limit: 100,
  numerals: true,
  highlight: true,
  format: "math",
  highlight-color: rgb("#b8332a"),
  ..args,
) = {
  let data = trace(
    first,
    session: session,
    defs: defs,
    prelude: prelude,
    mode: mode,
    limit: limit,
    notation: if format == "math" { "unicode" } else { "ascii" },
    numerals: numerals,
    highlight: highlight,
    ..args,
  )
  if format == "text" {
    let lines = data.steps.enumerate().map(((idx, st)) => {
      let prefix = if idx == 0 { "  " } else { "-> " }
      prefix + st.output
    })
    if not data.completed {
      lines.push("... (step limit reached)")
    }
    return raw(lines.join("\n"), block: true)
  }
  let rows = data.steps.enumerate().map(((idx, st)) => {
    let redex = if highlight { st.at("redex", default: none) } else { none }
    let arrow = if idx == 0 { [] } else { math.equation(block: false, math.attach(sym.arrow.r, br: sym.beta)) }
    let term = to-math(st.output, redex: redex, highlight-color: highlight-color)
    (arrow, term)
  })
  block({
    grid(
      columns: (auto, auto),
      column-gutter: 0.6em,
      row-gutter: 0.65em,
      align: (right + horizon, left + horizon),
      ..rows.flatten(),
    )
    if not data.completed {
      text(size: 0.85em, style: "italic", [(step limit reached)])
    }
  })
}

/// Lists definitions in the current or given session.
/// Accepts `env()` or `env(s)` or `env(session: s)`.
#let env(session: none, defs: none, prelude: auto, include-prelude: false, ..args) = {
  let pos = args.pos()
  let resolved = if pos.len() > 0 { pos.at(0) } else { session }
  let mod = _resolve-mod(resolved)
  let req = _build-req(
    extra: (include_prelude: include-prelude),
    defs: if defs == none { none } else { _as-script(defs) },
    prelude: prelude,
  )
  cbor(mod.env(cbor.encode(req)))
}

/// Parses (and optionally normalizes) an expression into a structured AST dictionary.
/// Accepts `ast(code, ..)` or `ast(session, code, ..)`.
#let ast(first, session: none, defs: none, prelude: auto, normalize: false, ..args) = {
  let (s, code) = _unpack-session-and-arg(first, args, session)
  let mod = _resolve-mod(s)
  let req = _build-req(
    extra: (code: code, normalize: normalize),
    defs: if defs == none { none } else { _as-script(defs) },
    prelude: prelude,
  )
  cbor(mod.ast(cbor.encode(req)))
}
