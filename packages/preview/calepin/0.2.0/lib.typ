// The Calepin library. The CLI copies these files into a project's `.calepin`
// directory, and the `calepin` package on Typst Universe contains the same
// files. Only `active.typ`, which says where to find results, differs.

#import "reader/notebook.typ"
#import "core/assets.typ" as assets
#import "core/config.typ" as runtimeconfig
#import "core/results.typ": _read-results
#import "core/pages.typ" as pagesmod
#import "core/target.typ" as target
#import "core/store.typ" as storemod
#import "notebook/chunk-support.typ" as chunksupport
// Documents set the size of code with `calepin.chrome._calepin-body-size`.
#import "notebook/chrome.typ" as chrome
#import "notebook/code.typ" as code
#import "notebook/defaults.typ" as defaults
#import "notebook/render.typ" as render
#import "notebook/options.typ" as options
#import "notebook/chunk.typ" as chunks
#import "elements/mod.typ" as elementmod

#let pages = pagesmod.pages
#let url = pagesmod.url
#let setup = options.setup
#let chunk = chunks.chunk
#let inline = chunks.inline
#let results = chunks.results
#let store = storemod
// Calepin puts these calls around the fences of the documents it compiles.
// `lang` is the full tag, because Typst reads `julia-1.2` as `julia-1`. A label
// written after a fence becomes the chunk's label.
#let _fence(lang, it, label: none) = {
  let header = if label == none { () } else { ("#| label: " + repr(label),) }
  raw((..header, it.text).join("\n"), block: true, lang: lang)
}
// A block that this document does not run is rendered here, with Calepin's
// palette. Handing it back untouched, for a package such as codly to style,
// needs a flag that depends on layout, and such a document never converges.
#let _fenced-chunk(engine, it, label: none) = {
  chunks._fenced-chunk(none, engine, _fence(engine, it, label: label))
}
#let elements = elementmod

// A reference to a panel reports both numbers: `@fig-x-2` reads "Figure 1b",
// the form Quarto and LaTeX subcaption use. The panel caption itself is
// rendered by a rule the grid installs.
// A panel's own supplement is suppressed so its caption reads "(a) ...", so a
// reference borrows the enclosing figure's. Typst resolves the localized default
// for `auto` at layout and does not expose it, hence the literal fallback.
#let _subfigure-supplement(it, location) = {
  if it.supplement != auto and it.supplement != none {
    return it.supplement
  }
  let parents = query(figure.where(kind: image).before(location))
  if parents.len() > 0 and parents.last().supplement not in (auto, none) {
    return parents.last().supplement
  }
  [Figure]
}

#let _subfigure-ref = it => {
  let el = it.element
  if el == none or el.func() != figure or el.kind != render._subfigure-kind {
    return it
  }
  context {
    let parent = counter(figure.where(kind: image)).at(el.location()).first()
    let sub = render._subfigure-number(el.location())
    link(el.location())[#_subfigure-supplement(it, el.location()) #parent#sub]
  }
}

// Runs the fences that are not at the top level of the compiled document, such
// as those in included files, lists and function arguments.
//
// Which languages run is decided by `_fenced-chunk` alone, from the document's
// own `fenced-chunks` setting. Any other condition here could differ between
// the query and render passes, which would desynchronise the `chunk-N` counter
// (issue #108).
#let _running-fences(config, body) = {
  show raw.where(block: true, theme: auto): it => {
    let lang = if it.has("lang") { it.lang } else { none }
    if chunks._disable-raw-chunk-transforms.get() {
      code._html-themed-raw-block(it)
    } else if lang in ("typ", "typst") {
      chunksupport._without-raw-chunk-transforms(() => code._html-themed-raw-block(it))
    } else if lang != none {
      chunksupport._outside-raw(() => chunks._fenced-chunk(config, lang, it))
    } else {
      code._html-themed-raw-block(it)
    }
  }
  body
}

// `results` names a saved notebook, so that plain Typst can show it. Under
// Calepin the results of the current build always win.
#let _document(config, results: none, body) = {
  runtimeconfig._check-path(results, "calepin.document.with(results: ")
  if results != none and not target._is-managed() {
    runtimeconfig._document-config.update((results: results, shared: true))
  }
  show ref: _subfigure-ref
  show: _running-fences.with(config)
  chunksupport._recording-style(body)
}

#let document(results: none, body) = _document(none, results: results, body)

#let _default-chunk-chrome = chrome._default-chunk-chrome

// Calepin applies this to every document it compiles. `chrome` is off for the
// `typst` theme, which leaves the look of chunks to the document.
#let _entry(chrome: true, generation: none, body) = {
  let config = runtimeconfig._runtime-config()
  let results = config.at("results", default: none)
  if generation != none and results not in (none, "") {
    if _read-results(results).metadata.calepin.at("generation", default: none) != generation {
      panic("Calepin results changed while this render was starting; Typst will retry with the completed build")
    }
  }
  // Chapters that import the Typst package read the same results.
  for (key, value) in config {
    if key != "source-dir" and type(value) == str and value != "" { config.insert(key, path(value)) }
  }
  runtimeconfig._document-config.update(config)

  // HTML export drops a heading's label. Calepin reads this marker to set the
  // heading's `id`, then removes it.
  show heading: it => {
    if target._is-html() and "label" in it.fields() {
      std.html.elem("calepin-heading-anchor", attrs: (data-id: str(it.label)))
    }
    it
  }
  show: _running-fences.with(none)
  if chrome { _default-chunk-chrome(body) } else { body }
}

// `target()` tells a document which format it is compiled to.
#let _target-name() = if target._is-html() { "html" } else { "paged" }

#let _bind(config) = {
  let config = runtimeconfig._runtime-config(bound: config)
  (
    pages: pagesmod.pages,
    setup: options.setup,
    chunk: (..args) => chunks._chunk(config, ..args),
    inline: (engine, body, ..args) => chunks._inline(config, engine, body, ..args),
    results: (..args) => chunks._results(config, ..args),
    elements: elementmod._bind(config),
    _resolve-asset-href: (path) => assets._resolve-asset-href(path, config: config),
    _resolve-asset-path: (path) => assets._resolve-asset-path(path, config: config),
    document: (results: none, body) => _document(config, results: results, body),
  )
}

#let _mode = target._mode
#let _is-html = target._is-html
#let _is-paged = target._is-paged
#let _is-query = target._is-query
#let _is-render = target._is-render
#let _call-defaults = defaults._call-defaults
#let _resolve-options = options._resolve-options
#let _html-themed-raw-block = code._html-themed-raw-block
#let _resolve-asset-href = assets._resolve-asset-href
#let _resolve-asset-path = assets._resolve-asset-path
