// Formulas: Typst code over column names, run once per row, e.g. "price * qty".
#import "frame.typ": fail, type-name, near-names, column-list

#let formula-tag = "bamboo-formula/1"

// Typst words that can't name a variable, so a column with one of these names isn't usable in a formula.
#let keywords = ("none", "auto", "true", "false", "not", "and", "or", "let", "set", "show", "context",
  "if", "else", "for", "in", "while", "break", "continue", "return", "import", "include", "as")
#let ident-re = regex("^[\p{XID_Start}_][\p{XID_Continue}-]*$")
// A name with any dot before it (so a field or method such as `.len` is one token and not a
// name), a number with its unit (`2pt`), or a spread `..`; only bare names are kept.
#let token-re = regex("\.\.|\.?[\p{XID_Start}_][\p{XID_Continue}-]*|\p{XID_Continue}+")
#let word-re = regex("[\p{XID_Continue}-]+")
#let key-re = regex("^\s*:")
#let pair-start-re = regex("[(,]\s*$")
#let newlines = ("\n", "\r", "\u{0B}", "\u{0C}", "\u{85}", "\u{2028}", "\u{2029}")

// Splits the code for finding the columns it uses. Up to the first content block (`[`) or
// math (`$`), the code is read exactly, with strings, comments and raw text (which can't use
// a column) turned into spaces. Content and math are too intricate to read exactly, so the
// rest is returned as is and every word in it counts as a possible use: counting too many is
// safe (at worst it blanks rows with a missing value), counting too few is not.
// A scan, not a regex, because block comments nest. (So the operator and name checks don't
// see code after the first content block or math; Typst's own errors cover it.)
#let split-code(code) = {
  let cs = code.codepoints()
  let out = ""
  // inside a string, comment or raw text
  let (state, depth, ticks, skip) = (none, 0, 0, 0)
  for (j, c) in cs.enumerate() {
    if skip > 0 { skip -= 1; out += " "; continue }
    let next = cs.at(j + 1, default: "")
    let run = 0 // the number of backticks starting here
    if c == "`" { for d in cs.slice(j) { if d == "`" { run += 1 } else { break } } }
    if state == "str" {
      if c == "\\" { skip = 1 } else if c == "\"" { state = none }
      c = " "
    } else if state == "line" {
      if c in newlines { state = none } else { c = " " }
    } else if state == "block" {
      if c == "/" and next == "*" { depth += 1; skip = 1 }
      else if c == "*" and next == "/" { depth -= 1; skip = 1; if depth == 0 { state = none } }
      c = " "
    } else if state == "raw" {
      // exactly `ticks` backticks close it; any more start a new raw text
      if run >= ticks { state = none; skip = ticks - 1 }
      c = " "
    } else if c == "`" {
      // two backticks are an empty raw text
      if run != 2 { state = "raw"; ticks = run }
      skip = run - 1
      c = " "
    } else if c == "[" or c == "$" {
      return (out, cs.slice(j).join())
    } else if c == "\"" { state = "str"; c = " " }
    else if c == "/" and next == "/" { state = "line"; skip = 1; c = " " }
    else if c == "/" and next == "*" { state = "block"; depth = 1; skip = 1; c = " " }
    out += c
  }
  (out, "")
}

#let is-formula(x) = (
  type(x) == str
    or (type(x) == content and x.func() == raw)
    or (type(x) == dictionary and x.at("__bamboo-formula", default: none) == formula-tag)
)

#let code-of(fn, code) = {
  if type(code) == str { code }
  else if type(code) == content and code.func() == raw { code.text }
  else { fail(fn, "a formula must be a string or raw text, found " + type-name(code)) }
}

/// A formula that uses values from your document, passed by name:
/// `expr(`price * rate`, rate: 1.2)`.
#let expr(..args) = {
  if args.pos().len() != 1 { fail("expr", "expected one formula, then values by name, e.g. expr(`price * rate`, rate: 1.2)") }
  (__bamboo-formula: formula-tag, code: code-of("expr", args.pos().first()), vars: args.named())
}

// Operators from other languages that Typst doesn't have, and what to write instead; Typst's
// own error would only point into bamboo's code. (`50%` is a ratio, so `%` after a digit is
// left alone.)
#let foreign-operators = (
  (regex("&&"), "&&", "and"),
  (regex("\\|\\|"), "||", "or"),
  (regex("![^=]|!$"), "!", "not, e.g. not x"),
  (regex("(^|[^0-9.])%"), "%", "calc.rem(a, b) for the remainder"),
  (regex("\\*\\*|\\^"), "** or ^", "calc.pow(a, b)"),
  (regex("\\?"), "? :", "if c { a } else { b }"),
)
#let check-operators(fn, exact) = {
  for (re, op, instead) in foreign-operators {
    if exact.match(re) != none { fail(fn, "the formula uses " + op + ", which Typst doesn't have; write " + instead + " (a formula is Typst code)") }
  }
  if exact.match(regex("<[\\p{XID_Continue}-]")) != none {
    fail(fn, "Typst reads < right before a name or number as the start of a label; put a space after it, e.g. price < 10")
  }
}

// Fails, naming the column, when the formula uses a name that is no column, no value passed
// to expr and nothing Typst defines; otherwise Typst's "unknown variable" error would point
// into bamboo's code.
// shortcut: formulas that bind names of their own (let, for, import, closures) aren't
// checked and get Typst's own error; parse their bindings if that proves common.
#let check-names(fn, t, exact, code-names, vars) = {
  if exact.match(regex("\b(let|for|import)\b|=>")) != none { return }
  let known = dictionary(std)
  for name in code-names.dedup() {
    if name in t.cols or name in vars or name in known or name in keywords or name in ("_", "std") { continue }
    let cols = t.cols.keys()
    let parts = name.split("-")
    // `w-score` or `qty-1` is one name to Typst; starting with a column, a subtraction was meant
    let minus = parts.len() > 1 and (parts.first() in t.cols or parts.first() in vars) and parts.slice(1).enumerate().all(((i, x)) => x in t.cols or x in vars or x.match(regex("^[0-9]+$")) != none or (x == "" and i == parts.len() - 2))
    let near = if minus { () } else { near-names(name, cols + vars.keys()) }
    let msg = "the formula uses " + repr(name) + ", which is not a column" + if vars.len() > 0 { " or a value passed to expr" } else { "" } + "."
    // text written without double quotes, as in SQL (`'N'`) or by mistake (`region == N`)
    let text-col = t.cols.keys().find(c => t.schema.at(c) == str and name in t.cols.at(c))
    if text-col != none or exact.contains("'") {
      msg += " To compare with text, quote it with double quotes" + if text-col != none and text-col.match(ident-re) != none { ", e.g. " + text-col + " == \"" + name + "\"" } else { "" } + "."
    }
    if minus { msg += " Typst reads a name with - in it as one name; to subtract, put spaces around the minus: " + parts.map(x => if x == "" { "…" } else { x }).join(" - ") + if parts.last() == "" { "" } else { "." } }
    // names from other languages
    let low = lower(name)
    let tip = if name in dictionary(calc) { "Typst's maths is in calc: calc." + name + if type(dictionary(calc).at(name)) == function { "(…)" } else { "" } }
      else if low in keywords and low != name { "Typst's words are lowercase: " + low }
      else if low in ("null", "nil") { "A missing value is none" }
      else if low == "nan" { "Not-a-number is float.nan" }
      else if low in ("len", "length", "size") { "A length is a method: x.len()" }
    if tip != none { msg += " " + tip + "." }
    if near.len() > 0 { msg += " Did you mean " + near.map(repr).join(" or ") + "?" }
    // a name with a space or a Typst word in it can only be reached from a function
    let odd = cols.filter(c => c.match(ident-re) == none or c in keywords)
    let part = odd.filter(c => name in c.split(regex("[^\\p{XID_Continue}-]+")))
    if part.len() > 0 {
      let c = part.first()
      msg += " A column named " + repr(c) + " can't be used in a formula; use a function such as r => r.at(" + repr(c) + ")."
    }
    msg += if cols.len() == 0 { " The frame has no columns." } else { " The columns are " + column-list(cols) + "." }
    if vars.len() == 0 and near.len() == 0 and part.len() == 0 and not minus and tip == none and text-col == none and not exact.contains("'") { msg += " To use a value from your document, pass it with expr, e.g. expr(`x * rate`, rate: 1.2)." }
    fail(fn, msg)
  }
}

// Evaluates a formula for every row and returns the values. A row with a missing value in any
// column the formula names gives `missing`. One closure, built by `eval`, is mapped over only
// the columns the formula names, which is cheaper than the per-row dictionaries of `rows`.
#let eval-formula(fn, t, f, missing: none) = {
  let (code, vars) = if type(f) == dictionary { (f.code, f.vars) } else { (code-of(fn, f), (:)) }
  if code.trim() == "" { fail(fn, "the formula is empty") }
  let (exact, rest) = split-code(code)
  // labels such as <intro> name no variable; blanked to the same length, so positions hold
  exact = exact.replace(regex("<[\p{XID_Continue}_.:-]+>"), m => " " * m.text.len())
  check-operators(fn, exact)
  // in code, a name right after `(` or `,` and before a colon is an argument name or dictionary
  // key, not a variable (elsewhere, e.g. `show name: ...` or `(a + name: 1)`, it is a use)
  let is-key(m) = exact.slice(m.end).match(key-re) != none and exact.slice(0, m.start).match(pair-start-re) != none
  let code-names = exact.matches(token-re).filter(m => m.text.match(ident-re) != none and not is-key(m)).map(m => m.text)
  // in content and math, every word and every part of one (math splits names at `-` and `_`,
  // and `2x` is 2 times x) may be a name
  let words = ()
  for m in rest.matches(word-re) {
    words.push(m.text)
    for p in m.text.split(regex("[-_]")) { words.push(p); words.push(p.replace(regex("^[0-9]+"), "")) }
  }
  let tokens = (code-names + words).dedup()
  let usable = t.cols.keys().filter(k => k.match(ident-re) != none and k not in keywords and k != "_")
  let used = usable.filter(k => k in tokens)
  for k in used {
    if k in vars { fail(fn, repr(k) + " is both a column and a value passed to expr; rename one") }
  }
  check-names(fn, t, exact, code-names, vars)
  if t.n == 0 { return () }
  // a closure, as below, so `return` works the same with or without columns
  if used.len() == 0 { return (eval("() => {" + code + "\n}", scope: vars)(),) * t.n }
  let cols = used.map(k => t.cols.at(k))
  let params = used.join(", ") + ","
  // the none check is left out when nothing is missing
  let body = if cols.any(c => none in c) { "if none in (" + params + ") { " + repr(missing) + " } else {" + code + "\n}" } else { "{" + code + "\n}" }
  array.zip(..cols).map(eval("((" + params + ")) => " + body, scope: vars))
}
