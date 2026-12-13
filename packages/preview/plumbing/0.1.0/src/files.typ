// Run a file with pipes in it, and the files it includes or imports.

#import "rewrite.typ": bindings, rewrite
#import "syntax.typ": strip-comments

// The names `bold` and `italics` work in every file that is run.
#let aliases = "#let bold = strong\n#let italics = emph\n"

#let folder-of(location) = location.match(regex("^(.*)/[^/]*$")).captures.first()

// `"a.typ" as m: x, y as z` after `import` or `include`, or `none` when the path is
// not written out as a local `.typ` file.
#let _statement = regex("(?s)^\s*\"([^\"@][^\"]*\.typ)\"\s*(?:as\s+([^\s:]+)\s*)?(?::\s*(.*?))?\s*$")

// A comment in or after the statement is not part of it.
#let _parse(text) = strip-comments(text).match(_statement)

// One spelling for each file, so that `exclude` and the self-include check
// recognise it however it is reached.
#let normalize(location) = {
  let parts = ()
  for part in location.split("/") {
    if part == ".." and parts.len() > 0 and parts.last() != ".." {
      let _ = parts.pop()
    } else if part not in ("", ".") {
      parts.push(part)
    }
  }
  "/" + parts.join("/", default: "")
}

#let _resolve(path, folder) = normalize(if path.starts-with("/") { path } else { folder + "/" + path })

#let _context(location, link) = (file: location.trim("/", at: start), link: link)

// What does not count when looking for a name: math, raw text, and strings in
// code, where a `$` is only a character.
#let _not-code = regex("\\\\.|([=(:,+]\s*)\"(?:\\\\.|[^\"\\\\\n])*\"|\$(?:\\\\.|[^$\\\\])*\$|```(?s:.*?)```|`[^`]*`")
// Where `bold` or `italics` could mean the alias.
#let _alias = regex("\\b(show|set)\\s+(bold|italics)\\b|(=>?|[#:(,{;])[ \t]*(bold|italics)\\b|\\b(bold|italics)[\\[(]")
#let _uses-alias(source) = strip-comments(source).replace(_not-code, m => if m.captures.first() == none { " " } else { m.captures.first() }).match(_alias) != none

// Whether a file has to be run with `eval`: it, or anything it includes or
// imports, uses the pipe or an alias. `find(location)` makes the path of a
// project file. `skip` lists files that are left to Typst as they are.
#let _needs-run(location, seen, find, skip, source: none) = {
  if location in skip { return false }
  assert(location not in seen, message: "plumbing: " + location.trim("/", at: start) + " includes itself")
  if source == none { source = read(find(location)) }
  let link(kind, text) = {
    let found = _parse(text)
    if found == none { return none }
    let target = _resolve(found.captures.first(), folder-of(location))
    if _needs-run(target, seen + (location,), find, skip) { "run" }
  }
  rewrite(source, ctx: _context(location, link)) != source or _uses-alias(source)
}

// The names a file hands to `#import "it": *`.
#let _names(location, find) = {
  let names = ()
  for name in bindings(read(find(location))) {
    if name.starts-with("*") {
      names += _names(_resolve(name.slice(1), folder-of(location)), find)
    } else if name != "_" {
      names.push(name)
    }
  }
  names.dedup()
}

// The code that replaces an `include` or `import` of a file that uses the pipe,
// or `none` to leave the statement to Typst.
#let _link(location, find, skip, kind, text) = {
  let found = _parse(text)
  if found == none { return none }
  let (path, alias, list) = found.captures
  let target = _resolve(path, folder-of(location))
  if not _needs-run(target, (location,), find, skip) { return none }
  if kind == "include" { return "_pipe_include(" + repr(target) + ")" }

  let here = "plumbing: " + location.trim("/", at: start) + ": "
  assert(kind == "import", message: here + "move the import of \"" + path + "\" to the top of the file, outside `#{ }`")
  assert(
    list != none,
    message: here + "name what you import from \"" + path + "\", as in `#import \"" + path + "\": a, b`",
  )
  if alias != none {
    assert(false, message: here + "remove `as " + alias + "`: from a file with pipes only names can be imported")
  }
  let pairs = if list == "*" {
    _names(target, find).map(name => (name, name))
  } else {
    list.trim(regex("[()]")).split(",").map(str.trim).filter(item => item != "").map(item => {
      let words = item.split(regex("\s+as\s+"))
      (words.first(), words.last())
    })
  }
  let listing(items) = "(" + items.map(item => item + ",").join(" ", default: "") + ")"
  "let " + listing(pairs.map(p => p.last())) + " = _pipe_import(" + repr(target) + ", " + listing(pairs.map(p => repr(p.first()))) + ")"
}

#let _find-exports(it) = {
  if it.func() == metadata and type(it.value) == dictionary and "_pipe_exports" in it.value {
    return it.value._pipe_exports
  }
  // A template from a show rule can put the content in any field.
  for part in it.fields().values().flatten() {
    if type(part) != content { continue }
    let found = _find-exports(part)
    if found != none { return found }
  }
}

// Run the file at `location`, counted from the project root. `ending` is
// added to its source, and `scope` hands it variables. `given` is the file's own
// path, when the caller has it.
#let evaluate(location, find, given: none, scope: (:), ending: "", skip: ()) = {
  let link = _link.with(location, find, skip)
  let text = read(if given == none { find(location) } else { given })
  let source = rewrite(text, ctx: _context(location, link), folder: folder-of(location))
  let helpers = (
    _file: find,
    _pipe_include: target => evaluate(target, find, skip: skip),
    // Imports see the file's definitions, not its printed content.
    _pipe_import: (target, names) => {
      let listed = names.map(n => repr(n) + ": " + n + ", ").join("", default: "")
      let exports = _find-exports(evaluate(target, find, skip: skip, ending: "\n#metadata((_pipe_exports: (:" + listed + ")))\n"))
      assert(
        exports != none,
        message: "plumbing: " + target.trim("/", at: start) + ": cannot import from it, because a show rule in it hides its definitions",
      )
      names.map(n => exports.at(n))
    },
  )
  eval(aliases + source + ending, mode: "markup", scope: helpers + scope)
}

// Run one of the files handed to `pipeset`. Typst's own errors give no line in
// a file that is run with `eval`, so one that needs nothing from that is left to
// Typst: no pipe or alias in it or in what it includes, and no variable.
#let run(location, find, given: none, scope: (:), skip: ()) = {
  let file = if given == none { find(location) } else { given }
  if location in skip { return include file }
  let source = read(file)
  let plain = (
    scope == (:) and not source.contains("|>")
      and not _needs-run(location, (), find, skip, source: source)
  )
  if plain { include file } else {
    evaluate(location, find, given: given, scope: scope, skip: skip)
  }
}

// What `debug` shows: the file at `location` and the ones it reaches, as
// `(name, code)` for each that pipes, with the pipes turned into calls. Nothing
// is run. `load` gives a file's source.
#let listing(location, load, skip, seen: ()) = {
  if location in skip or location in seen { return () }
  let source = load(location)
  // Leave each statement as it is, followed by the file it names.
  let link(kind, text) = {
    let found = _parse(text)
    if found == none { return none }
    let keyword = if kind == "include" { "include" } else { "import" }
    let gap = if text.starts-with(" ") { "" } else { " " }
    keyword + gap + text + "\u{E002}" + _resolve(found.captures.first(), folder-of(location)) + "\u{E002}"
  }
  let code = rewrite(source, ctx: _context(location, link))
  let marker = regex("\u{E002}([^\u{E002}]*)\u{E002}")
  let targets = code.matches(marker).map(m => m.captures.first())
  code = code.replace(marker, "")
  let files = ()
  if code != source {
    if _uses-alias(code) { code = aliases + code }
    files.push((location.trim("/", at: start), code))
  }
  for target in targets { files += listing(target, load, skip, seen: seen + (location,)) }
  files.dedup()
}
