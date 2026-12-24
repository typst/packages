// plumbing: R-style pipes for a Typst document. In your main file:
//
//   #import "lib.typ": pipeset
//   #pipeset("doc.typ")
//
// Installed as a package, it can only open your files through paths your own
// project makes, so hand it a finder:
//
//   #import "@preview/plumbing:0.1.0": pipeset
//   #let pipeset = pipeset.with(find: p => path(p))
//   #pipeset("doc.typ")

#import "src/rewrite.typ": rewrite
#import "src/files.typ": listing, normalize, run

// Compile a document with pipes in it. `scope` hands it variables. A plain
// name is counted from the project folder. For a main file anywhere else, pass
// `path("doc.typ")`, which is counted from that file.
//
// Takes one file or a list of them, such as one imported from another file.
// Each file in a list is run on its own, like `#include`. Files that these
// include or import get their pipes applied too, except the ones named in
// `exclude`, which are left to Typst as they are.
//
// Typst's errors from a file with pipes name its line and file. `debug: true`
// runs nothing and shows each such file with its pipes turned into calls.

// Where a file is, counted from the project root.
#let _location(file) = if type(file) == path {
  // A path prints as `path("/folder/doc.typ")`.
  repr(file).match(regex("^path\\(\"(.*)\"\\)$")).captures.first()
} else {
  normalize(file)
}

// This resolves in the project `lib.typ` is in, which is yours only when the
// package is imported by file path.
#let _here(location) = path(location)

// A page as wide as its longest line, so that copied code has no added breaks.
#let _show-code((name, code)) = page(width: auto, height: auto, margin: 1cm)[
  *#name* #raw(code, block: true, lang: "typ")
]

#let pipeset(files, scope: (:), exclude: (), find: _here, debug: false) = {
  let listed = if type(files) == array { files } else { (files,) }
  let skip = if type(exclude) == array { exclude } else { (exclude,) }
  let skip = skip.map(_location)
  // A name that is mistyped would be left out without a word.
  for location in skip { let _ = read(find(location), encoding: none) }
  let shown = ()
  for file in listed {
    let location = _location(file)
    let given = if type(file) == path { file }
    if debug {
      let load(target) = read(if target == location and given != none { given } else { find(target) })
      let note = if scope == (:) { "" } else { "// Defined by scope: " + scope.keys().join(", ") + "\n" }
      shown += listing(location, load, skip).map(((name, code)) => (name, note + code))
    } else {
      run(location, find, given: given, scope: scope, skip: skip)
    }
  }
  if debug {
    if shown == () [plumbing: no pipes found]
    for file in shown.dedup() { _show-code(file) }
  }
}
