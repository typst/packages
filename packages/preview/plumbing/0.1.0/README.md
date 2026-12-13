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
`italics` as names, keeps a file from being handed over.)

A file with pipes is run with `eval`, and Typst reports an error in `eval` where
`eval` was called. So plumbing calls it from a numbered line of its own, and the
note on that line is yours:

```text
error: unknown variable: uper
  ┌─ @preview/plumbing:0.1.0/src/lines.typ:60:18
60 │   (s, c) => eval(s, ...), // <-- the error is on line 57 of your document
```

- The line is where the statement or paragraph starts. There is no column.
- The file is in the list under the error: ``while calling `in-ch-two-typ` `` is
  `ch/two.typ`. The first such entry is the file the line is in.

`#pipeset("doc.typ", debug: true)` runs nothing and prints each file that pipes,
with the pipes turned into ordinary calls.

## Finding what is slow

[`tools/slow.py`](https://github.com/112345brian/typst-plumbing/blob/c55444eae393a6e03606ed00fae2ff7c3d48af22/tools/slow.py)
lists the files and lines that take longest to run, to show what is worth
rewriting. It is not part of the package; download that one file and run it on
your main file (it needs Python 3):

```sh
python3 slow.py main.typ
```

```text
Slowest places (a statement, or a paragraph):
     0.108 s  doc.typ:13  #slow(90000)
     0.027 s  sub/chapter.typ:7  #{ let t = 0; for i in range(200000) { ...
```

It reads Typst's own `--timings` report. It times the running of your code, not
page layout, and files with no pipes count toward the line that includes them.

## Rules

- The value is the first argument. `.` puts it elsewhere, even deep inside one
  (`f(g(.))` is `f(g(x))`, not `f(x, g(x))`): `#card[8pt, .]`,
  `fill: .`, or inside an expression, as in `. + 1` and `.len()`.
- Arguments go in `[...]` or `(...)`, written as code: `#f[3pt, fill: red]`.
  To pass content, give it its own brackets: `#f[[some text]]`. Brackets right after
  others add to them: `#f(a)[b]` is `#f(a, b)`.
- On the left: `` `text` `` for a string, or any `#call`, such as `#text[hello]`.
  Plain words are an error, so you never pipe more or less than you meant.
- Variables work anywhere: `#name |> #upper[]`, `` `a` |> #text[fill: c] ``.
  Keep a result with `#let y = x |> upper()`, where the `#` before a step is optional.
- Pipes work in code too, such as `#{ ... }` blocks, where the `#` before a step is
  optional. The value is the whole expression before `|>`, so `a + b |> f()` is `f(a + b)`.
- To hand variables from the main file, use `#pipeset("doc.typ", scope: (title: "Report"))`.
  Files it includes or imports do not see them.
- A chain can run over several lines, with comments between steps. A blank line ends it.
- `|>` not followed by `#` is printed as written, as are pipes in raw text, math and
  comments. So in text every step of a chain needs its `#`. After a statement, a line
  starting `|>` carries it on only if a `#` or a call follows, as in `|> upper()`.
- `bold` and `italics` are other names for `strong` and `emph`, unless you define them
  yourself. In math, `bold` and `italic` are still math's own.

## Limits

- Files with no pipes, includes or imports of piped files, or `bold`/`italics` names
  are handed to Typst as they are, so they cost about the same as plain Typst.
- A plain name such as `"doc.typ"` is looked up in the project folder. If `main.typ`
  is in a subfolder of the project, write `#pipeset(path("doc.typ"))`.
- `pipeset` finds relative paths in `#import`, `#include`, `image`, the data
  loaders, and `style:`, `theme:` and `syntaxes:` files. A path held in a variable
  or a parameter's default is found too, counted from the file that loads it.
- `style:`, `theme:` and `syntaxes:` paths must be written out in the call.
- A loader under another name, as in `#let img = image.with(width: 2cm)`, is found
  where it is defined and where it is imported by name or with `: *`.
- An include inside a function, `if` or loop is opened only if it runs.
- Errors from Typst in a file with pipes give the file and line, but no column;
  see "Finding errors". A file over 6000 lines gets no line, and
  after 100 `set` or `show` rules the rest of a file counts as one statement.
- A very long single expression, some hundreds of `+`, methods or `else if`s, is
  refused with its line. Split it with `#let`.
- A function kept in a dictionary cannot be a step: `x |> d.f()`.
- From a file that uses pipes, name what you import (`: a, b` or `: *`).
  `#import "it.typ"` or `as` stops with an error, and so does an import inside `#{ }`.
  `: *` gives the names the file defines outside any block.
- Includes and imports whose path is held in a variable or put together while
  running are not followed, so pipes in those files are not applied.
- Your editor may mark `#f[...]` steps as mistakes in `doc.typ`; preview `main.typ`.

## How it works

Typst packages cannot add operators, so plumbing rewrites the files you hand to
`pipeset`, and the ones they include or import, then runs the result, a statement
or paragraph at a time, so that errors can give a line. Nothing else in your
project or in Typst changes.

Reading the source is done by Typst's own parser
([`typst-syntax`](https://crates.io/crates/typst-syntax)), packaged as a small
WebAssembly plugin, `src/plumbing.wasm`. Typst runs plugins in a sandbox with no
access to files or the network. Its source is in
[`plugin/`](https://github.com/112345brian/typst-plumbing/tree/c55444eae393a6e03606ed00fae2ff7c3d48af22/plugin);
`sh plugin/build.sh` rebuilds it, which needs Rust. You do not need Rust to use
plumbing.

A [check on GitHub](https://github.com/112345brian/typst-plumbing/actions/workflows/plugin.yml)
rebuilds the plugin from that source and fails unless it matches
`src/plumbing.wasm` byte for byte.

The parser is the one from Typst 0.15.1. Newer syntax elsewhere in a file is
passed through untouched, but newer syntax right beside a `|>` may need a newer
plumbing.

## License

[MIT](LICENSE). The plugin includes `typst-syntax`, under Apache-2.0, and other
Rust crates under their own licenses.
