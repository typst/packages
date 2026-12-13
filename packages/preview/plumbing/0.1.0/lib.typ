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
#import "src/files.typ": evaluate, normalize

// Compile a document with pipes in it. `scope` hands it variables. A plain
// name is counted from the project folder. For a main file anywhere else, pass
// `path("doc.typ")`, which is counted from that file.
//
// Takes one file or a list of them, such as one imported from another file.
// Each file in a list is run on its own, like `#include`. Files that these
// include or import get their pipes applied too, except the ones named in
// `exclude`, which are left to Typst as they are.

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

#let pipeset(files, scope: (:), exclude: (), find: _here) = {
  let listed = if type(files) == array { files } else { (files,) }
  let skip = if type(exclude) == array { exclude } else { (exclude,) }
  let skip = skip.map(_location)
  for file in listed {
    let location = _location(file)
    let given = if type(file) == path { file }
    if location in skip {
      include if given == none { find(location) } else { given }
    } else {
      evaluate(location, find, given: given, scope: scope, skip: skip)
    }
  }
}
