# plumbing

R-style pipes for Typst: `x |> #f[a]` calls `f(x, a)`.

Write your document as usual in `doc.typ`:

```typ no-run
`hello` |> #text[fill: red] |> #emph[] |> #box[inset: 4pt, stroke: 1pt]
```

Compile it through a `main.typ` that hands it to the package:

```typ no-run
#import "@preview/plumbing:0.1.0": pipeset
#let pipeset = pipeset.with(find: p => path(p))
#pipeset("doc.typ")
```

Files that your document includes or imports get their pipes applied too, so you
only list the files you want printed.

The second line is needed because a Typst package cannot open your files by
name: `find` is how `plumbing` asks your project for them. Without it you get "file
not found" pointing inside the package. It needs Typst 0.15.0 or later.

The examples below leave that line out.

## Leaving files alone

Everything your document includes or imports is scanned. To leave some files to
plain Typst, name them:

```typ no-run
#pipeset("doc.typ", exclude: ("notes.typ", "vendor.typ"))
```

An excluded file is not scanned and nothing it includes is followed, so any `|>`
in it is not applied. Names are counted like the ones `pipeset` prints.

## Several files

`pipeset` also takes a list, which you can keep in its own file:

```typ no-run
// files.typ
#let files = (path("intro.typ"), path("results.typ"))
```

```typ no-run
// main.typ
#import "@preview/plumbing:0.1.0": pipeset
#import "files.typ": files
#pipeset(files)
```

Each file runs on its own, like `#include`, so a `#let` or `#set` in one does not
reach the next. `path("...")` counts from the file it is written in. A plain name
in the list counts from the project folder.

Any function works, built-in or your own, with nothing to define or wrap.

## Finding errors

A file with no pipes, including no piped files, is handed to Typst as it is, so
its errors give the file and line. (Passing `scope:`, or using `bold` or
`italics`, keeps a file from being handed over.)

A file with pipes is run with `eval`, and Typst's errors from it give no line.
To find one, ask for the rewritten code:

```typ no-run
#pipeset("doc.typ", debug: true)
```

Nothing is run. You get a page for each file that pipes, with the pipes turned
into ordinary calls. Paste it into a `.typ` file beside the original and compile
that: Typst then points at the line. Line numbers shift where a pipe ran over
several lines.

## Rules

- The value is the first argument. `.` puts it elsewhere: `#card[8pt, .]` or `fill: .`.
- Arguments go in `[...]` or `(...)`, written as code: `#f[3pt, fill: red]`.
  To pass content, give it its own brackets: `#f[[some text]]`.
- On the left: `` `text` `` for a string, or any `#call`, such as `#text[hello]`.
  Plain words are an error, so you never pipe more or less than you meant.
- Variables work anywhere: `#name |> #upper[]`, `` `a` |> #text[fill: c] ``.
  Keep a result with `#let y = x |> upper()`, where the `#` before a step is optional.
- Pipes work in code too, such as `#{ ... }` blocks, where the `#` before a step is
  optional. The value is the whole expression before `|>`, so `a + b |> f()` is `f(a + b)`.
- To hand variables from the main file, use `#pipeset("doc.typ", scope: (title: "Report"))`.
- A chain can run over several lines, with comments between steps. A blank line ends it.
- `|>` not followed by `#` is printed as written, as are pipes in raw text, math and comments.
- `bold` and `italics` are aliases for `strong` and `emph`.

## Limits

- Files with no pipe, include, import or file path are not scanned, so they cost
  about the same as plain Typst.
- A plain name such as `"doc.typ"` is looked up in the project folder. If `main.typ`
  is in a subfolder of the project, write `#pipeset(path("doc.typ"))`.
- `pipeset` finds relative paths in `#import`, `#include`, `image`, the data loaders,
  and `style:`, `theme:` and `syntaxes:` files, when they are written out in the call,
  not held in a variable.
- To hold a path in a variable, make it with `path`: `#let logo = path("logo.svg")`.
  A plain string in a variable is not found, nor are paths listed in an array, as in
  `bibliography(("a.bib", "b.bib"))`.
- Errors from Typst in a file with pipes give no line; see "Finding errors". The
  pipe's own errors do.
- From a file that uses pipes, name what you import (`: a, b` or `: *`).
  `#import "it.typ"` or `as` stops with an error, and so does an import inside `#{ }`.
  `: *` gives the names the file defines outside any block.
- Includes and imports whose path is held in a variable are not followed.
- Your editor may mark `#f[...]` steps as mistakes in `doc.typ`; preview `main.typ`.

## License

[MIT](LICENSE)
