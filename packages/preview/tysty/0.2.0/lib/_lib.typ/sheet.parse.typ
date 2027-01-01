#import "util.typ": _match
#import "record.typ": record

#let _column-formula = record(target: int, source: str, deps: array)
#let _reference = record(source: str, deps: array)

// Only @column references are rewritten. Typst parses all other expressions.
// Strings, raw literals and comments are copied without interpreting @.
#let _references(source, headers) = {
  let chars = source.clusters()
  let output = ""
  let deps = ()
  let i = 0
  while i < chars.len() {
    let ch = chars.at(i)
    let next = chars.at(i + 1, default: "")
    if ch == "\"" {
      output += ch
      i += 1
      while i < chars.len() {
        let ch = chars.at(i)
        output += ch
        i += 1
        if ch == "\\" and i < chars.len() {
          output += chars.at(i)
          i += 1
        } else if ch == "\"" { break }
      }
    } else if ch == "/" and next == "/" {
      while i < chars.len() and chars.at(i) != "\n" {
        output += chars.at(i)
        i += 1
      }
    } else if ch == "/" and next == "*" {
      let depth = 1
      output += "/*"
      i += 2
      while i < chars.len() and depth > 0 {
        let pair = chars.at(i) + chars.at(i + 1, default: "")
        if pair == "/*" or pair == "*/" {
          depth += if pair == "/*" { 1 } else { -1 }
          output += pair
          i += 2
        } else {
          output += chars.at(i)
          i += 1
        }
      }
    } else if ch == "`" {
      let start = i
      while i < chars.len() and chars.at(i) == "`" { i += 1 }
      let delimiter = "`" * (i - start)
      output += delimiter
      while i < chars.len() {
        if chars.at(i) == "`" {
          let begin = i
          while i < chars.len() and chars.at(i) == "`" { i += 1 }
          let closing = "`" * (i - begin)
          output += closing
          if closing == delimiter { break }
        } else {
          output += chars.at(i)
          i += 1
        }
      }
    } else if ch == "@" {
      i += 1
      assert(i < chars.len() and chars.at(i).match(regex("^[A-Za-z_]$")) != none,
        message: "expected column name after @")
      let name = ""
      while i < chars.len() and chars.at(i).match(regex("^[A-Za-z_0-9]$")) != none {
        name += chars.at(i)
        i += 1
      }
      let column = headers.position(header => header == name)
      assert(column != none, message: "unknown column: " + name)
      if not (column in deps) { deps.push(column) }
      output += "(_tysty-columns.at(" + str(deps.position(item => item == column)) + "))"
    } else if ch.match(regex("^[A-Za-z_]$")) != none {
      let name = ""
      while i < chars.len() and chars.at(i).match(regex("^[A-Za-z_0-9-]$")) != none {
        name += chars.at(i)
        i += 1
      }
      assert(name != "_tysty-columns", message: "_tysty-columns is reserved for column references")
      output += name
    } else {
      output += ch
      i += 1
    }
  }
  (_reference.new)(source: output, deps: deps)
}

#let _compile-columns(headers, formulas) = {
  let names = ()
  for name in headers {
    assert(_match(str, name), message: "headers must be strings")
    assert(not (name in names), message: "duplicate header: " + name)
    names.push(name)
  }
  let compiled = ()
  for source in formulas {
    assert(_match(str, source), message: "column formulas must be strings")
    let assignment = source.match(regex("^\\s*@([A-Za-z_][A-Za-z_0-9]*)\\s*="))
    assert(assignment != none, message: "expected @column = expression")
    let name = assignment.captures.first()
    let target = headers.position(header => header == name)
    assert(target != none, message: "unknown target column: " + name)
    assert(not compiled.any(item => item.target == target), message: "duplicate column formula: " + name)
    let expression = source.slice(assignment.end)
    assert(expression.trim() != "", message: "expected expression")
    let parsed = _references(expression, headers)
    compiled.push((_column-formula.new)(target: target, source: parsed.source, deps: parsed.deps))
  }
  compiled
}
