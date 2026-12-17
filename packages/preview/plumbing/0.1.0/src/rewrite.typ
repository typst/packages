// The plugin that reads Typst source, built from `plugin/` on Typst's own
// parser. Nothing here or elsewhere in the package parses Typst itself.

#let _plugin = plugin("plumbing.wasm")

#let _call(function, source, options) = json(function(bytes(source), bytes(json.encode(options))))

// The source with each pipe turned into a call: `value |> #f[a]` becomes
// `#f(value, a);`. `file` is named in error messages.
#let desugar(source, file: none, keep-lines: false) = {
  if "|>" not in source { return source }
  _call(_plugin.desugar, source, (file: file, keep_lines: keep-lines))
}

// The files a source refers to, and whether it has to be run. Most files can
// be answered without the plugin.
#let _worth-scanning = regex("\\b(include|import|bold|italics)\\b")
#let scan(source, file: none, bound: ()) = {
  // The same call `rewrite` makes to run a file, so Typst does the work once.
  let plain = desugar(source, file: file, keep-lines: true)
  let found = if plain.match(_worth-scanning) == none { (aliased: false, links: (), stars: ()) } else {
    _call(_plugin.scan, plain, (bound: bound))
  }
  (changes: plain != source or found.aliased, links: found.links, stars: found.stars)
}

// The names a file defines at its top level, and in `stars` the files and
// modules whose names it takes all of. A file that is left to Typst has no
// pipes to apply: `piped: false`.
#let bindings(source, piped: true) = _call(_plugin.bindings, if piped { desugar(source) } else { source }, (:))

// Pipes turned into calls, and the rest of what a file needs in order to be run
// with `eval`. When there is a `folder`, file paths become `_file(..)` calls,
// counted from it. With `aliases`, `bold` and `italics` become `strong` and
// `emph` unless the file or `bound` defines them. `links` says what replaces
// each `include` and `import` that `scan` found.
#let _worth-rewriting = regex("\\b(include|import|bold|italics|image|read|csv|json|yaml|toml|xml|cbor|bibliography|plugin|path)\\b|\\.(csl|tmTheme|tmtheme|sublime-syntax)\"")
#let rewrite(source, folder: none, file: none, links: (), aliases: false, bound: (), loaders: (:), keep-lines: false) = {
  let plain = desugar(source, file: file, keep-lines: keep-lines)
  if plain.match(_worth-rewriting) == none { return plain }
  _call(_plugin.rewrite, plain, (folder: folder, links: links, aliases: aliases, bound: bound, loaders: loaders))
}

// A rewritten file cut into pieces, each with the line it starts on.
#let split(source) = _call(_plugin.split, source, (:))
