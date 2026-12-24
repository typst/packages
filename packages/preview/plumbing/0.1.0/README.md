# plumbing

R-style pipes for Typst: `x |> #f[a]` calls `f(x, a)`. Works with any function,
built-in or your own, with nothing to define or wrap.

```typ no-run
`hello` |> #text[fill: red] |> #emph[] |> #box[inset: 4pt, stroke: 1pt]
```

Requires Typst 0.15.0 or later.

## Installing

Import `@preview/plumbing:0.1.0`, as below, and Typst downloads it for you.

To import it by file path instead, copy this repository into a folder in your
project, say `plumbing/`, and use `#import "plumbing/lib.typ": pipeset`.

## Usage

Write your document as usual in `doc.typ`, with pipes. Then compile a `main.typ`
that hands it to plumbing:

```typ no-run
#import "@preview/plumbing:0.1.0": pipeset
#let pipeset = pipeset.with(find: p => path(p))
#pipeset("doc.typ")
```

- **Keep the `find` line when you import plumbing as a package.** A package
  cannot open your files by name, and without it you get "file not found"
  pointing inside the package. Leave it out when you import plumbing by file.
- **Compile and preview `main.typ`, not `doc.typ`.** `doc.typ` on its own is
  still valid Typst, so it compiles without an error but prints the pipes as
  text.
- Files that `doc.typ` includes or imports get their pipes applied too.

## Syntax at a glance

| You write                        | It runs                       |
| -------------------------------- | ----------------------------- |
| `` `hi` \|> #upper[] ``           | `upper("hi")`                 |
| `#x \|> #f[3pt, fill: red]`       | `f(x, 3pt, fill: red)`        |
| `#x \|> #f[[some text]]`          | `f(x, [some text])`           |
| `#x \|> #card[8pt, fill: .]`      | `card(8pt, fill: x)`          |
| `#let y = x \|> upper()`          | `#let y = upper(x)`           |

Arguments in a step are written as code, even in `[...]`. All the rules are in
[Syntax](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/docs/syntax.md).

## Documentation

- [Syntax](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/docs/syntax.md): how pipes are written and what they turn into.
- [Projects with several files](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/docs/files.md): file lists, `exclude`, `scope`,
  paths and imports.
- [Troubleshooting](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/docs/troubleshooting.md): reading errors, `debug: true`, and
  finding slow lines.
- [How it works](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/docs/how-it-works.md): the rewriting, the WebAssembly parser,
  and building it from source.

## License

[MIT](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/LICENSE). The plugin, `src/plumbing.wasm`, also contains `typst-syntax`,
under Apache-2.0, and other Rust crates under their own licenses, all given in
[THIRD-PARTY-LICENSES](https://github.com/112345brian/typst-plumbing/blob/82d8551c45c8a363a5cc566dc8dad1d5032cd92d/THIRD-PARTY-LICENSES).
