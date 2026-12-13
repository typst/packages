// Run a file with pipes in it, and the files it includes or imports.

#import "rewrite.typ": bindings, rewrite, scan, split

#let folder-of(location) = location.match(regex("^(.*)/[^/]*$")).captures.first()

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

#let _name(location) = location.trim("/", at: start)

// Whether a file has to be run with `eval`: it, or anything it includes or
// imports, uses the pipe or an alias. `find(location)` makes the path of a
// project file. `skip` lists files that are left to Typst as they are. Each file
// is looked at once: following every chain of imports doubles the time with
// each layer of shared files.
#let _needs-run(location, find, skip, source: none) = {
  if location in skip { return false }
  let graph = (:)
  let changes = false
  let next = (location,)
  while next.len() > 0 {
    let todo = next
    next = ()
    for at in todo {
      if at in graph { continue }
      let text = if at == location and source != none { source } else { read(find(at)) }
      let found = scan(text, file: _name(at))
      changes = changes or found.changes
      // An include that may never run is looked at when it does.
      changes = changes or found.links.any(link => link.lazy)
      let targets = found.links.filter(link => not link.lazy).map(link => _resolve(link.path, folder-of(at))).filter(target => target not in skip)
      graph.insert(at, targets)
      next += targets
    }
  }
  // Take away files that include nothing left; what stays is in a circle.
  let left = graph
  while left.len() > 0 {
    let free = left.pairs().filter(((_, targets)) => targets.all(target => target not in left)).map(((at, _)) => at)
    if free.len() == 0 {
      let at = if location in left { location } else { left.keys().first() }
      let visited = ()
      for _ in range(left.len() + 1) {
        if at in visited { break }
        visited.push(at)
        at = left.at(at).find(target => target in left)
      }
      assert(false, message: "plumbing: " + _name(at) + " includes itself")
    }
    for at in free { let _ = left.remove(at) }
  }
  changes
}

// The names that `#import <from>: *` brings in: a file's, a package's, or
// those of one of Typst's own modules.
#let _names-from(from, location, find, skip) = {
  // `#sub` after the source is a module inside it.
  let (source, ..inside) = from.split("#")
  if not source.ends-with(".typ") {
    let module = if source.starts-with("@") {
      eval("{ import " + repr(source) + " as module; module }")
    } else if source == "std" {
      std
    } else {
      dictionary(std).at(source, default: none)
    }
    for field in inside {
      if module != none { module = dictionary(module).at(field, default: none) }
    }
    return if module == none { () } else { dictionary(module).keys() }
  }
  let target = _resolve(from, folder-of(location))
  let found = bindings(read(find(target)), piped: target not in skip)
  let names = found.names
  for inner in found.stars { names += _names-from(inner, target, find, skip) }
  names.dedup()
}

// The loaders that a file, or one it takes all the names of, has under another
// name, as in `#let img = image.with(..)`.
#let _loaders-of(target, find, skip, depth: 0) = {
  let found = bindings(read(find(target)), piped: target not in skip)
  let loaders = (:)
  for from in found.stars {
    if from.ends-with(".typ") and depth < 8 {
      loaders += _loaders-of(_resolve(from, folder-of(target)), find, skip, depth: depth + 1)
    }
  }
  loaders + found.loaders
}

// What replaces an `include` or `import` of a file that has to be run, or
// `none` to leave the statement to Typst.
#let _link(location, find, skip, link) = {
  let target = _resolve(link.path, folder-of(location))
  if link.lazy { return (target: target, lazy: true, names: none) }
  if not _needs-run(target, find, skip) { return none }
  if link.kind == "include" { return (target: target, names: none) }

  let here = "plumbing: " + _name(location) + ": "
  let path = link.path
  assert(not link.nested, message: here + "move the import of \"" + path + "\" to the top of the file, outside `#{ }`")
  assert(
    link.items != none,
    message: here + "name what you import from \"" + path + "\", as in `#import \"" + path + "\": a, b`",
  )
  if link.alias != none {
    assert(false, message: here + "remove `as " + link.alias + "`: from a file with pipes only names can be imported")
  }
  if link.items != "*" {
    let found = bindings(read(find(target)))
    // Only when all the file's names can be told from its source.
    if not found.unknown and found.stars.len() == 0 {
      for (name, _) in link.items {
        let first = name.split(".").first()
        assert(first in found.names, message: here + _name(target) + " has no `" + first + "`")
      }
    }
  }
  let names = if link.items == "*" { _names-from(link.path, location, find, skip).map(name => (name, name)) } else { link.items }
  (target: target, names: names)
}

#let _find-exports(it) = {
  // Level by level: content nests deeper than a function may call itself.
  let next = (it,)
  while next.len() > 0 {
    let level = next
    next = ()
    for it in level {
      if it.func() == metadata and type(it.value) == dictionary and "_pipe_exports" in it.value {
        return it.value._pipe_exports
      }
      // A template from a show rule can put the content in any field.
      next += it.fields().values().flatten().filter(part => type(part) == content)
    }
  }
}

// Typst reports an error in `eval` where `eval` was called, so each piece of a
// file is run by the call on the line of `lines.typ` that has its number. A
// piece that defines something hands the values back for the pieces after it. A
// piece that sets a rule runs them from inside itself, so that the rule reaches
// them; only that nests, as Typst's stack has room for only so much of it.
#let _run-pieces(pieces, from, scope, ending, names-from) = {
  import "lines.typ": at-line
  let scope = scope
  let out = ()
  for i in range(from, pieces.len()) {
    let piece = pieces.at(i)
    let names = piece.names
    for star in piece.stars { names += names-from(star) }
    names = names.dedup()
    if not piece.rules and names.len() == 0 {
      out.push(at-line(piece.line, piece.code, scope))
      continue
    }
    // Ignoring spaces after it, the code has to end a line.
    let code = piece.code + "\n" * int(piece.code.match(regex("\n[ \t]*$")) == none)
    let values = "(" + names.map(name => name + ",").join("", default: "") + ")"
    if piece.rules {
      let rest(values) = {
        let inner = scope
        for (name, value) in names.zip(values) { inner.insert(name, value) }
        _run-pieces(pieces, i + 1, inner, ending, names-from)
      }
      out.push(at-line(piece.line, code + "#_pipe_next(" + values + ")", scope + (_pipe_next: rest)))
      return out.join()
    }
    let done = at-line(piece.line, code + "#std.metadata((_pipe_names: " + values + "))", scope)
    let parts = if done.has("children") { done.children } else { (done,) }
    let at = parts.position(part => part.func() == metadata and type(part.value) == dictionary and "_pipe_names" in part.value)
    for (name, value) in names.zip(parts.at(at).value._pipe_names) { scope.insert(name, value) }
    // What it printed, without the values.
    let _ = parts.remove(at)
    out.push(parts.join())
  }
  if ending != "" { out.push(eval(ending, mode: "markup", scope: scope)) }
  out.join()
}

// Run the file at `location`, counted from the project root. `ending` is
// added to its source, and `scope` hands it variables. `given` is the file's own
// path, when the caller has it.
#let evaluate(location, find, given: none, scope: (:), ending: "", skip: ()) = {
  // A byte order mark would otherwise hide a heading on the first line.
  let text = read(if given == none { find(location) } else { given }).trim("\u{feff}", at: start, repeat: false)
  // `std` holds Typst's own names, so taking all of it changes nothing.
  let taken = scan(text, file: _name(location)).stars.filter(from => from != "std")
  let bound = scope.keys() + taken.map(from => _names-from(from, location, find, skip)).flatten()
  let found = scan(text, file: _name(location), bound: bound)
  let loaders = (:)
  for link in found.links {
    if link.kind != "import" or link.items == none { continue }
    let there = _loaders-of(_resolve(link.path, folder-of(location)), find, skip)
    if link.items == "*" {
      loaders += there
    } else {
      for (name, here) in link.items {
        if name in there { loaders.insert(here, there.at(name)) }
      }
    }
  }
  let source = rewrite(
    text,
    folder: folder-of(location),
    file: _name(location),
    links: found.links.map(link => _link(location, find, skip, link)),
    aliases: true,
    bound: bound,
    loaders: loaders,
    keep-lines: true,
  )
  let helpers = (
    _file: find,
    // A path put together while running, counted from the file it is in.
    _pipe_path: (folder, value) => {
      let resolve(value) = if type(value) == str and not value.starts-with("@") { find(_resolve(value, folder)) } else { value }
      if type(value) == array { value.map(resolve) } else { resolve(value) }
    },
    _pipe_maybe: target => if _needs-run(target, find, skip) { evaluate(target, find, skip: skip) } else { include find(target) },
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
  import "lines.typ": line-count
  let parts = split(source)
  if parts.whole or source.split("\n").len() > line-count {
    eval(source + ending, mode: "markup", scope: helpers + scope)
  } else {
    let names-from(from) = _names-from(from, location, find, skip)
    // Typst's trace of an error lists the functions it was called through, so
    // one named after the file says which file the line is in.
    let name = "in-" + _name(location).replace(regex("[^\p{L}\p{N}_-]"), "-")
    let run() = _run-pieces(parts.pieces, 0, helpers + scope, ending, names-from)
    eval("#let " + name + "(run) = run()\n#" + name + "(run)", mode: "markup", scope: (run: run))
  }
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
      and not _needs-run(location, find, skip, source: source)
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
  let code = rewrite(source, file: _name(location), aliases: true)
  let files = if code == source { () } else { ((_name(location), code),) }
  for link in scan(source, file: _name(location)).links {
    files += listing(_resolve(link.path, folder-of(location)), load, skip, seen: seen + (location,))
  }
  files.dedup()
}
