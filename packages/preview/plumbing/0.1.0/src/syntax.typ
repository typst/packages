// How to step over the pieces of Typst source. This changes when Typst's
// syntax does. `c` is a `reader`
// over the source.

// Typst stops a `while` loop after 10,000 turns, so loops over source are
// `for` loops over the source itself: each turn moves at least one item.

// Typst hashes every argument of a function written in Typst on each call, so
// handing over the whole source costs time in proportion to its length. `at` is
// built in, which skips that. Elsewhere, check the character before calling.
// Typst fingerprints a function's arguments on every call, so handing the whole
// text around costs time on every call. These functions hold it instead.
#let reader(source) = {
  let chars = source.codepoints()
  (
    len: chars.len(),
    get: i => chars.at(i, default: ""),
    slice: (from, to) => chars.slice(from, calc.min(to, chars.len())).join("", default: ""),
    lines-before: i => chars.slice(0, i).filter(x => x == "\n").len(),
    all: () => chars,
  )
}

#let at(c, i) = (c.get)(i)

#let slice(c, from, to) = (c.slice)(from, to)

#let line-of(c, i) = (c.lines-before)(i) + 1

// The index after the string that opens at `i`.
#let string-end(c, i) = {
  let j = i + 1
  for _ in (c.all)() {
    if not (j < c.len and at(c, j) != "\"") { break }
    j += if at(c, j) == "\\" { 2 } else { 1 }
  }
  calc.min(j + 1, c.len)
}

// The raw text that opens at `i`: where it ends, and its text if it is inline.
#let raw(c, i) = {
  let ticks = 1
  for _ in (c.all)() { if not (at(c, i + ticks) == "`") { break }; ticks += 1 }
  if ticks == 2 { return (end: i + 2, text: none) }
  let j = i + ticks
  let run = 0
  for _ in (c.all)() {
    if not (j < c.len and run < ticks) { break }
    run = if at(c, j) == "`" { run + 1 } else { 0 }
    j += 1
  }
  let text = if ticks == 1 and run == 1 { slice(c, i + 1, j - 1) }
  (end: j, text: text)
}

// The index after the comment that opens at `i`, or `none`.
#let comment-end(c, i) = {
  if at(c, i) != "/" { return none }
  if at(c, i + 1) == "/" {
    // `https://` is a link, not a comment.
    if i > 0 and at(c, i - 1) == ":" { return none }
    let j = i + 2
    for _ in (c.all)() { if not (j < c.len and at(c, j) != "\n") { break }; j += 1 }
    return j
  }
  if at(c, i + 1) == "*" {
    // Block comments nest.
    let j = i + 2
    let depth = 1
    for _ in (c.all)() {
      if not (j < c.len and depth > 0) { break }
      if at(c, j) == "*" and at(c, j + 1) == "/" { depth -= 1; j += 2 }
      else if at(c, j) == "/" and at(c, j + 1) == "*" { depth += 1; j += 2 }
      else { j += 1 }
    }
    return calc.min(j, c.len)
  }
}

// `source` with its comments blanked out, keeping line breaks. Strings, raw
// text and links keep their `//`. A regex, so that a long file is no problem.
#let _token = regex("\\\\.|\"(?:\\\\.|[^\"\\\\\\n])*\"|```(?s:.*?)```|`[^`]*`|://|//[^\\n]*|/\\*(?s:.*?)(?:\\*/|$)")

#let strip-comments(source) = source.replace(_token, m => {
  if not (m.text.starts-with("//") or m.text.starts-with("/*")) { return m.text }
  let breaks = m.text.matches("\n").len()
  if breaks == 0 { " " } else { "\n" * breaks }
})

#let math-end(c, i) = {
  let j = i + 1
  for _ in (c.all)() {
    if not (j < c.len and at(c, j) != "$") { break }
    j += if at(c, j) == "\\" { 2 } else if at(c, j) == "\"" { string-end(c, j) - j } else { 1 }
  }
  calc.min(j + 1, c.len)
}

// The index after the name (`card`, `calc.round`) that starts at `i`.
// Compiling a regex is slow too, so these are made once.
#let _letter = regex("^\p{L}$")
#let _name-char = regex("^[\p{L}\p{N}_-]$")

#let name-end(c, i) = {
  let j = i
  for _ in (c.all)() {
    if not (j < c.len) { break }
    let x = at(c, j)
    if x.match(_name-char) != none { j += 1 }
    else if x == "." and j > i and at(c, j + 1).match(_letter) != none { j += 1 }
    else { break }
  }
  j
}

// Split code at a separator ("," or "|>") that is not inside brackets,
// strings, raw text or comments.
#let split-top(source, separator) = {
  let c = reader(source)
  let mark = separator.codepoints()
  let parts = ()
  let open = ()
  let start = 0
  let i = 0
  for _ in (c.all)() {
    if not (i < c.len) { break }
    let x = at(c, i)
    // Inside `[...]` it is markup, where only brackets and raw text matter.
    let markup = open.len() > 0 and open.last() == "]"
    let skip = if x == "`" { raw(c, i).end }
      else if x == "\\" { i + 2 }
      else if markup { none }
      else if x == "\"" { string-end(c, i) }
      else { comment-end(c, i) }
    if skip != none {
      i = skip
      continue
    }
    if x == "[" { open.push("]") }
    else if not markup and x == "(" { open.push(")") }
    else if not markup and x == "{" { open.push("}") }
    else if open.len() > 0 and x == open.last() { let _ = open.pop() }
    else if open.len() == 0 and x == mark.first() and slice(c, i, i + mark.len()) == separator {
      parts.push(slice(c, start, i))
      i += mark.len()
      start = i
      continue
    }
    i += 1
  }
  parts.push(slice(c, start, c.len))
  parts
}

#let split-arguments(source) = split-top(source, ",").map(str.trim).filter(part => part != "")
