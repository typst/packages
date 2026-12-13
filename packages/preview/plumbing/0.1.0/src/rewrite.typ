// Walk a document's source and turn each pipe into an ordinary call.

#import "syntax.typ": *
#import "step.typ": arguments-for

// After `#`, these start a statement that runs to the end of its line.
#let _keywords = ("let", "set", "show", "import", "include", "context", "if", "for", "while", "return")
#let _closing = ("(": ")", "[": "]", "{": "}")

#let _blank(x) = x in (" ", "\t", "\n", "\r")

// Past the blanks and comments from `i`. `gap` says that a blank line is among
// them.
#let _skip(c, i) = {
  let lines = 0
  let gap = false
  for _ in (c.all)() {
    let x = at(c, i)
    if _blank(x) {
      if x == "\n" {
        lines += 1
        if lines > 1 { gap = true }
      }
      i += 1
    } else {
      let after = if x == "/" { comment-end(c, i) }
      if after == none { break }
      lines = 0
      i = after
    }
  }
  (end: i, gap: gap)
}

// Whether the next line carries on a statement with `|>`.
#let _continues(c, i) = {
  let next = _skip(c, i)
  not next.gap and at(c, next.end) == "|" and at(c, next.end + 1) == ">"
}

// In a code block, a `.method` or an `else` on a later line carries on too.
#let _carries-on(c, i) = {
  let j = _skip(c, i).end
  if at(c, j) == "." and at(c, j + 1).match(regex("^\p{L}$")) != none { return true }
  if slice(c, j, j + 4) == "else" and name-end(c, j) == j + 4 { return true }
  _continues(c, i)
}

// Marks in the source, until `rewrite` knows the document's folder: the path of
// an `include` or `import` (the second for one with no names, which then needs a
// name of its own), a path string inside an argument that names a file, the ends
// of that argument, and math's own `bold`.
#let _here = "\u{E000}"
#let _bare = "\u{E001}"
#let _part = "\u{E003}"
#let _open = "\u{E004}"
#let _close = "\u{E005}"
#let _math-own = "\u{E007}"
#let _loaders = ("image", "read", "csv", "json", "yaml", "toml", "xml", "cbor", "bibliography", "plugin", "path")
// Named arguments that can name a file, and the files that they name.
#let _file-arguments = (bibliography: ("style",), cite: ("style",), raw: ("theme", "syntaxes"))
#let _file-types = "\.(csl|tmTheme|tmtheme|sublime-syntax)\""
// The name of a function at the end of some code: not a method, as in
// `x.read`, though `std.read` and `..read` still count.
#let _called = regex("(?:^|[^\p{L}\p{N}_.-]|\.\.|(?:^|[^\p{L}\p{N}_.-])std\.)([\p{L}\p{N}_-]+)$")
#let _trivia = regex("^(?:\s|//[^\n]*\n|/\*(?s:.*?)\*/)*")
#let _key = regex("^([\p{L}_][\p{L}\p{N}_-]*)\s*:\s*")

// The end of the code in `text`, before any blanks and comments that follow it.
#let _code-end(text) = {
  let c = reader(text)
  let i = 0
  let end = 0
  for _ in (c.all)() {
    if not (i < c.len) { break }
    let x = at(c, i)
    let after = if x == "/" { comment-end(c, i) }
    if after != none {
      i = after
      continue
    }
    let next = if x == "\"" { string-end(c, i) } else if x == "`" { raw(c, i).end } else { i + 1 }
    if not _blank(x) { end = next }
    i = next
  }
  (slice(c, 0, end), slice(c, end, c.len))
}

// Mark the arguments of a call to `name` that name one of the project's files.
// `own` are the names the document has taken for itself.
#let _mark(name, args, own: ()) = {
  if name in own { return args }
  if name in ("import", "include") {
    let mark = if name == "import" and args.match(regex("^\s*\"[^\"]*\"[ \t]*($|\n|;|\]|\}|//|/\*)")) != none { _bare } else { _here }
    return args.replace(regex("^(\s*)\"([^@\"])"), m => m.captures.first() + "\"" + mark + m.captures.last(), count: 1)
  }
  let named = _file-arguments.at(name, default: ())
  if name not in _loaders and named == () { return args }
  let parts = split-top(args, ",")
  // A loader's file is its first argument that has no name.
  let path-to-come = name in _loaders
  for (k, part) in parts.enumerate() {
    let lead = part.match(_trivia).text
    let value = part.slice(lead.len())
    let key = value.match(_key)
    let is-path = false
    if key != none {
      lead += key.text
      value = value.slice(key.end)
      is-path = key.captures.first() in named and value.match(regex(_file-types)) != none
    } else if path-to-come and value != "" {
      path-to-come = false
      is-path = true
    }
    if is-path and value.match(regex("^\"[^@\"]")) != none {
      let (code, rest) = _code-end(value)
      parts.at(k) = lead + _open + "\"" + _part + code.slice(1) + _close + rest
    }
  }
  parts.join(",")
}

// Math is copied as it is, but for two things: a `#image(..)` names a file like
// any other, and `bold(..)` is math's own, which the alias would hide.
#let _math(chunk, own) = {
  if "bold" not in own {
    chunk = chunk.replace(regex("\"(?:\\\\.|[^\"\\\\])*\"|\\bbold\\("), m => {
      if m.text.starts-with("\"") { return m.text }
      let before = chunk.slice(0, m.start).clusters()
      if before.len() > 0 and before.last() in ("#", ".", "-") { m.text } else { _math-own + m.text }
    })
  }
  chunk.replace(regex("#(" + _loaders.join("|") + ")(\(\s*\")([^@\"])"), m => {
    let (name, paren, first) = m.captures
    "#" + name + paren + if name in own { "" } else { _here } + first
  })
}

// The names bound by a `let` or `import` statement. `import "a.typ": *` gives
// `*a.typ`, for the names that file has.
#let _binds(statement) = {
  let found = statement.match(regex("^let\s+([\p{L}_][\p{L}\p{N}_-]*)"))
  if found != none { return found.captures }
  let found = statement.match(regex("^let\s*\(([^)]*)\)"))
  let names = ()
  let list = none
  if found != none {
    list = found.captures.first()
  } else {
    let found = statement.match(regex("(?s)^import\s*(\"[^\"]*\"|[^\s:\"]+)(?:\s+as\s+([^\s:;]+))?\s*(?::(.*))?"))
    if found == none { return () }
    let (from, alias, listed) = found.captures
    list = listed
    if alias != none { names.push(alias) }
    // `import "a/b.typ"` binds `b`, and a package its name.
    if alias == none and list == none and from.starts-with("\"") {
      names.push(from.trim("\"").split("/").last().split(":").first().replace(regex("\.typ$"), ""))
    }
    if list != none and list.trim().starts-with("*") {
      let file = from.match(regex("^\"([^@\"]+\.typ)\"$"))
      return names + if file != none { ("*" + file.captures.first(),) }
    }
  }
  if list == none { return names }
  list = list.replace(regex("//[^\n]*|/\*(?s:.*?)\*/"), "")
  names + list.split(",").map(item => item.trim(regex("[\s().;]")).split(regex("[\s:.]+")).last()).filter(n => n != "")
}

// The names a statement takes from the loaders: `#let image = image.with(..)`
// is still Typst's `image`, only styled.
#let _takes(statement) = {
  let styled = statement.match(regex("^let\s+([\p{L}\p{N}_-]+)\s*=\s*(?:std\.)?([\p{L}\p{N}_-]+)\.with\b"))
  if styled != none and styled.captures.first() == styled.captures.last() { return () }
  _binds(statement)
}

// The name of the function a `let` defines, if it does: `j` is just after the
// keyword. A function can call itself, so its name counts at once.
#let _function(c, j) = {
  while _blank(at(c, j)) { j += 1 }
  let end = name-end(c, j)
  if end > j and at(c, end) == "(" { (slice(c, j, end),) } else { () }
}

// The start of an error message: which file and line.
#let _where(file, c, i) = {
  let name = if file == none { "" } else { file + ", " }
  "plumbing: " + name + "line " + str(line-of(c, i)) + ": "
}

// Read what follows an expression that ends before `i`: `(...)`, `[...]` and
// `.name`, as far as they go. A `.` before anything but a letter is punctuation.
// `name` is the function the expression names, if that is all it is, so that a
// file it reads is marked. Methods are never marked.
#let _chain(c, i, scan, name: none, own: ()) = {
  let text = ""
  let letter = regex("^\p{L}$")
  for _ in (c.all)() {
    if not (at(c, i) in ("(", "[") or (at(c, i) == "." and at(c, i + 1).match(letter) != none)) { break }
    let open = at(c, i)
    if open == "." {
      let end = name-end(c, i + 1)
      text += slice(c, i, end)
      i = end
      continue
    }
    let inner = scan(c, i + 1, _closing.at(open), open == "[")
    let args = if open == "(" and text == "" and name != none { _mark(name, inner.text, own: own) } else { inner.text }
    text += open + args + at(c, inner.end)
    i = inner.end + 1
  }
  (text: text, end: i)
}

// `line` is a function: counting lines is too slow to do for every pipe.
#let _require(ok, line, message) = if not ok { assert(false, message: line() + message) }

// Read the step that starts at the name at `i` and put `value` into it.
// `scan` rewrites what is inside its brackets. `own` is as for `_mark`.
#let _step(c, i, value, line, scan, own) = {
  let end = name-end(c, i)
  let name = slice(c, i, end)
  _require(name.match(regex("^\p{L}|^_")) != none, line, "the step after `|>` must be a function")
  _require(name not in _keywords, line, "`" + name + "` cannot be a step")
  let args = ()
  for _ in (c.all)() {
    if at(c, end) not in ("(", "[") { break }
    let open = at(c, end)
    let inner = scan(c, end + 1, _closing.at(open), false)
    args += split-arguments(inner.text)
    end = inner.end + 1
  }
  let methods = _chain(c, end, scan, own: own)
  let call = name + "(" + _mark(name, arguments-for(value, args).join(", ", default: ""), own: own) + ")"
  (call: call + methods.text, end: methods.end)
}

#let _is-comment(piece) = piece.starts-with("//") or piece.starts-with("/*")

// Words that come before an expression and are not part of it.
#let _prefix = regex("^(return\s|if\s|else\s+if\s|while\s|context\s|for\s+(\([^)]*\)|[\p{L}\p{N}_-]+)\s+in\s)\s*")
// A `#for` is read from after the `for`.
#let _for-header = regex("^(\([^)]*\)|[\p{L}\p{N}_-]+)\s+in\s+")

// Whether `pieces` of code hold the body of an `if` or `for`, which makes them
// the whole expression and not its header.
#let _has-body(pieces) = pieces.enumerate().any(((k, piece)) => {
  if k == 0 or not (piece.starts-with("{") or piece.starts-with("[")) { return false }
  if piece.starts-with("[") and not _blank(pieces.at(k - 1)) { return false }
  not pieces.slice(0, k).join("").trim().ends-with(regex("[=<>+*/-]|(^|[^\p{L}\p{N}_.-])(and|or|not|in|if)"))
})

// Whether the `=` or `:` at `i` ends what comes before an expression.
#let _assigns(c, i) = {
  let x = at(c, i)
  if x == ":" { return true }
  if x == ">" { return i > 0 and at(c, i - 1) == "=" }
  x == "=" and at(c, i + 1) not in ("=", ">") and (i == 0 or at(c, i - 1) not in ("=", "!", "<", ">"))
}

// A pipe in code, at `i`. The value is the whole expression since `from`.
// Returns where in `out` the value began and the call to put there instead.
#let _code-pipe(ctx, c, i, out, from, scan, header: false) = {
  let line = () => _where(ctx.file, c, i)
  let first = from
  for _ in out { if not (first < out.len() and (_blank(out.at(first)) or _is-comment(out.at(first)))) { break }; first += 1 }
  let pieces = out.slice(first).filter(piece => not _is-comment(piece))
  let value = pieces.join("", default: "").trim()
  let prefix = ""
  let found = value.match(_prefix)
  if found == none and header { found = value.match(_for-header) }
  if found != none and not (found.text.match(regex("^(if|else|while|for)\b")) != none and _has-body(pieces)) {
    prefix = found.text
    value = value.slice(found.end)
  }
  _require(value != "", line, "nothing to pipe. Put a value before `|>`")
  // `backticked` text is a string here too.
  let chars = reader(value)
  if at(chars, 0) == "`" {
    let inline = raw(chars, 0)
    if inline.text != none and inline.end == chars.len { value = repr(inline.text) }
  }
  let j = _skip(c, i + 2).end
  if at(c, j) == "#" { j += 1 }
  let step = _step(c, j, value, line, scan, ctx.own)
  (start: first, call: prefix + step.call, end: step.end)
}

// Statements after which markup carries on: at the end of their block, or for
// `context` of one expression.
#let _blocks = ("if", "for", "while", "context")

// Whether `else` comes next, after any blanks and comments.
#let _else-follows(c, i) = {
  for _ in (c.all)() {
    if not (_blank(at(c, i)) or comment-end(c, i) != none) { break }
    i = if _blank(at(c, i)) { i + 1 } else { comment-end(c, i) }
  }
  i < c.len and slice(c, i, i + 4) == "else" and name-end(c, i) == i + 4
}

// Whether the `[` or `{` at `i` is a statement's block, not part of the
// expression before it, which is `header`.
#let _opens-block(header, c, i) = {
  let before = header.filter(piece => not _is-comment(piece)).join("", default: "").trim()
  if before.ends-with(regex("(^|[^\p{L}\p{N}_.-])else")) { return true }
  if before == "" or before.ends-with(regex("[=<+*/-]|(^|[^\p{L}\p{N}_.-])(and|or|not|in|if)")) { return false }
  // `>` compares, unless it closes a `<label>`.
  if before.ends-with(">") and not before.ends-with(regex("<[\p{L}\p{N}_.:-]+>")) { return false }
  // `f[..]` is a call. `/` is the end of a comment.
  at(c, i) == "{" or _blank(at(c, i - 1)) or at(c, i - 1) == "/"
}

// The expression after a `context` keyword that ends at `i`: its rewritten
// text and where it stopped, or `none` when it cannot be told apart from the
// rest of the line.
#let _context-body(c, i, scan) = {
  let end = i
  while _blank(at(c, end)) { end += 1 }
  let text = slice(c, i, end)
  let x = at(c, end)
  if x in _closing {
    let inner = scan(c, end + 1, _closing.at(x), x == "[")
    return (text: text + x + inner.text + at(c, inner.end), end: inner.end + 1)
  }
  if x in ("\"", "`", "$") {
    let stop = if x == "\"" { string-end(c, end) } else if x == "`" { raw(c, end).end } else { math-end(c, end) }
    return (text: text + slice(c, end, stop), end: stop)
  }
  let stop = name-end(c, end)
  let word = slice(c, end, stop)
  if word == "context" {
    let inner = _context-body(c, stop, scan)
    if inner != none { return (text: text + word + inner.text, end: inner.end) }
  } else if word in ("if", "for", "while") {
    let inner = scan(c, stop, if word == "while" { "block" } else { word }, false)
    return (text: text + word + inner.text, end: inner.end)
  } else if word != "" and word not in _keywords {
    return (text: text + word, end: stop)
  }
}

// Where an `#if`, `#for`, `#while` or `#context` really ends, given what was
// read of it: calls, fields and methods written right against it belong to it.
// `none` means that it runs to the end of the line after all, as in
// `#context x |> f()`.
#let _statement-end(c, name, found, scan, own: ()) = {
  if found == none { return none }
  let (text, end) = found
  for _ in (c.all)() {
    let x = at(c, end)
    if x in ("(", "[") {
      let inner = scan(c, end + 1, _closing.at(x), x == "[")
      let called = text.match(_called)
      let args = if x == "(" and called != none { _mark(called.captures.first(), inner.text, own: own) } else { inner.text }
      text += x + args + at(c, inner.end)
      end = inner.end + 1
    } else if x == "." and at(c, end + 1).match(regex("^\p{L}$")) != none {
      let stop = name-end(c, end + 1)
      text += slice(c, end, stop)
      end = stop
    } else { break }
  }
  // A pipe with no `#` right after `context x` is code, inside the context.
  if name == "context" and _continues(c, end) {
    let pipe = _skip(c, end).end
    if at(c, _skip(c, pipe + 2).end) != "#" { return none }
  }
  (text: text, end: end)
}

// Read from `i` up to `closer` and return the rewritten text and where it
// stopped. `markup` says whether this is markup or code. The closer "\n"
// means "to the end of this statement", and "if" or "block" mean "to the end
// of this statement's block".
#let _scan(ctx, c, i, closer, markup) = {
  let out = ()
  // The latest thing a pipe could take: where it is in `out`, and its code.
  let last = none
  // In code: where in `out` the current expression began.
  let from = 0
  // `ctx.own` grows as names are defined, and so lasts as long as this block.
  let ctx = ctx
  // In code: where in `out` an unfinished `let` or `import` began.
  let binding = none
  // In markup: the names this level defines.
  let names = ()
  for _ in (c.all)() {
    if not (i < c.len) { break }
    let x = at(c, i)
    if closer in ("\n", "if", "block", "for") {
      if x in (";", "]", ")", "}") or (
        x == "\n" and not _continues(c, i) and not (closer == "if" and _else-follows(c, i))
      ) { break }
    } else if x == closer { break }

    if not markup and x in ("l", "i") and (i == 0 or at(c, i - 1).match(regex("[\p{L}\p{N}_.-]")) == none) {
      let keyword = slice(c, i, i + 6).match(regex("^(let\b|import\b)"))
      if keyword != none {
        binding = out.len()
        if keyword.text == "let" { ctx.own += _function(c, i + 3) }
      }
    }

    let skip = if x == "/" { comment-end(c, i) }
    if skip == none and x == "$" { skip = math-end(c, i) }
    if skip == none and x == "\\" and markup { skip = i + 2 }
    if skip == none and x == "\"" and not markup { skip = string-end(c, i) }
    if skip != none {
      let chunk = slice(c, i, skip)
      if x == "$" { chunk = _math(chunk, ctx.own) }
      // `include "file"` inside a code block.
      if x == "\"" and not markup {
        let before = out.slice(calc.max(0, out.len() - 16)).join("", default: "")
        let word = before.match(regex("\b(import|include)\s+$"))
        if word != none {
          let keyword = word.captures.first()
          let code = (ctx.link)(if keyword == "include" { "include" } else { "import-inside" }, chunk)
          if code == none {
            chunk = _mark(keyword, chunk)
          } else {
            // Take back the keyword that was already written.
            for _ in (c.all)() { if not (_blank(out.last())) { break }; let _ = out.pop() }
            out = out.slice(0, out.len() - keyword.len())
            chunk = code
          }
        }
      }
      out.push(chunk)
      i = skip
    } else if not markup and x == "|" and at(c, i + 1) == ">" {
      // Only the current expression is handed over: `out` can be long.
      let piped = _code-pipe(ctx, c, i, out.slice(from), 0, _scan.with(ctx), header: closer == "for")
      for _ in range(out.len() - from - piped.start) { let _ = out.pop() }
      out.push(piped.call)
      i = piped.end
    } else if x == "`" {
      let found = raw(c, i)
      let start = out.len()
      out.push(slice(c, i, found.end))
      if found.text != none { last = (start: start, end: start + 1, expr: repr(found.text)) }
      i = found.end
    } else if x == "[" or (not markup and x in ("(", "{")) {
      let inner = _scan(ctx, c, i + 1, _closing.at(x), x == "[")
      let text = inner.text
      if x == "(" and not markup {
        // The name just before the parenthesis.
        let before = out.slice(calc.max(0, out.len() - 24)).join("", default: "")
        let name = before.match(_called)
        if name != none { text = _mark(name.captures.first(), text, own: ctx.own) }
      }
      let body = closer in ("if", "block", "for") and x != "(" and _opens-block(out.slice(from), c, i)
      out.push(x + text + at(c, inner.end))
      i = inner.end + 1
      if body {
        if closer != "if" or not _else-follows(c, i) { break }
        // What comes after `else` is a new expression.
        from = out.len()
      }
    } else if markup and x == "#" {
      let next = at(c, i + 1)
      let end = name-end(c, i + 1)
      let name = slice(c, i + 1, end)
      if name in _blocks {
        // Scanned from here, not from a helper, to save on Typst's call depth.
        let read = if name == "context" {
          _context-body(c, end, _scan.with(ctx))
        } else {
          _scan(ctx, c, end, if name == "while" { "block" } else { name }, false)
        }
        let found = _statement-end(c, name, read, _scan.with(ctx), own: ctx.own)
        if found != none {
          let semicolon = if at(c, found.end) == ";" { ";" } else { "" }
          let start = out.len()
          out.push("#" + name + found.text + semicolon)
          last = (start: start, end: start + 1, expr: name + found.text)
          i = found.end + semicolon.len()
          continue
        }
      }
      if name in _keywords {
        if name == "let" { ctx.own += _function(c, end) }
        let rest = _scan(ctx, c, end, "\n", false)
        if name in ("let", "import") {
          names += _binds(name + rest.text)
          ctx.own += _takes(name + rest.text)
        }
        let code = if name in ("include", "import") { (ctx.link)(name, rest.text) }
        out.push("#" + if code != none { code } else { name + _mark(name, rest.text) })
        i = rest.end
        continue
      }
      let expr = name
      if next in _closing {
        let inner = _scan(ctx, c, i + 2, _closing.at(next), next == "[")
        expr = next + inner.text + at(c, inner.end)
        end = inner.end + 1
      } else if next == "\"" {
        end = string-end(c, i + 1)
        expr = slice(c, i + 1, end)
      }
      if expr == "" {
        out.push("#")
        i += 1
        continue
      }
      let rest = _chain(c, end, _scan.with(ctx), name: if expr == name { name }, own: ctx.own)
      expr += rest.text
      end = rest.end
      let semicolon = if at(c, end) == ";" { ";" } else { "" }
      let start = out.len()
      out.push("#" + expr + semicolon)
      last = (start: start, end: start + 1, expr: expr)
      i = end + semicolon.len()
    } else if markup and x == "|" and at(c, i + 1) == ">" {
      // A pipe is `|>` followed by `#`. Anything else is printed as written.
      let next = _skip(c, i + 2)
      let j = next.end
      if at(c, j) != "#" or next.gap {
        out.push(x)
        i += 1
        continue
      }
      let line = () => _where(ctx.file, c, i)
      // The value is the call or `text` just before, on this line or the last.
      let value = if last != none {
        // Only blanks and comments may lie between, and no blank line.
        let between = out.slice(last.end).map(piece => if _is-comment(piece) { "\u{E006}" } else { piece }).join("", default: "")
        if between.match(regex("^[\s\u{E006}]*$")) != none and between.match(regex("\n[ \t\r]*\n")) == none { last }
      }
      _require(value != none, line, "nothing to pipe. Put `text` or a #call before `|>`")
      let step = _step(c, j + 1, value.expr, line, _scan.with(ctx), ctx.own)
      let end = step.end
      if at(c, end) == ";" { end += 1 }
      let call = step.call
      // The call replaces the value and the pipe.
      for _ in range(out.len() - value.start) { let _ = out.pop() }
      out.push("#" + call + ";")
      last = (start: value.start, end: out.len(), expr: call)
      i = end
    } else {
      // The names of a `let` or `import` count once its statement is over.
      if binding != none and (x == ";" or (x == "\n" and not _carries-on(c, i))) {
        ctx.own += _takes(out.slice(binding).join("", default: ""))
        binding = none
      }
      out.push(x)
      // A new expression starts after these. A newline only counts in a block,
      // and not when the next line carries on with `|>`.
      if not markup and (
        x in (";", ",") or (x in (":", ">", "=") and _assigns(c, i)) or (x == "\n" and closer == "}" and not _carries-on(c, i))
      ) { from = out.len() }
      i += 1
    }
  }
  (text: out.join("", default: ""), end: i, names: names)
}

// A file needs reading only if it has a pipe, something to do with other
// files (those paths must be found, and included files may have pipes), or
// math that the aliases would change.
#let _needs-scan = regex("\\|>|#\\s*(include|import)\\b|\\b(include|import)\\s+\"|\\b(" + _loaders.join("|") + ")\\s*\\(|\\bbold\\(|" + _file-types)

// Finish the marks. With a `folder`, a path becomes a `_file(..)` call counted
// from it, and math gets its own `bold` back. Without one, all is as written.
#let _resolve-marks(text, folder) = {
  if folder == none { return text.replace(regex("[\u{E000}\u{E001}\u{E003}\u{E004}\u{E005}\u{E007}]"), "") }
  text.replace(
    regex("\"([\u{E000}\u{E001}\u{E003}])((?:\\\\.|[^\"\\\\])*)\""),
    m => {
      let (mark, path) = m.captures
      let full = "\"" + if path.starts-with("/") { path } else { folder + "/" + path } + "\""
      if mark == _part { return full }
      let code = "_file(" + full + ")"
      if mark == _bare {
        code += " as " + path.split("/").last().replace(regex("\.typ$"), "")
      }
      code
    },
  ).replace(_open, "_file(").replace(_close, ")").replace(_math-own, "std.math.")
}

// The names a file defines at its top level. See `_binds` for `*`.
#let bindings(source) = _scan((file: none, link: (kind, text) => none, own: ()), reader(source), 0, none, true).names

// `value |> #f[a]` becomes `#f(value, a);`. When there is a `folder`, file paths
// become `_file(..)` calls, counted from it.
//
// `ctx.file` is named in error messages. `ctx.link(kind, statement)` may
// return code to use instead of an `include` or `import`.
#let rewrite(source, folder: none, ctx: (file: none, link: (kind, text) => none)) = {
  if source.match(_needs-scan) == none { return source }
  _resolve-marks(_scan(ctx + (own: ()), reader(source), 0, none, true).text, folder)
}
