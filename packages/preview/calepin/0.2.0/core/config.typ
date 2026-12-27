#import "../active.typ": config as active-config, packaged as _packaged

// A package cannot open project files from a text path, only from a `path`
// value, so a document compiled by plain Typst names its own results:
//
//   #show: calepin.document.with(results: path("paper.ipynb"))
//
// The state also reaches chapters that import another copy of the library.
#let _document-config = state("calepin-config", none)

#let _empty-config = (
  results: none,
  store: none,
  "image-meta": none,
  "source-dir": "",
)

// Typst would look for a text path inside the package, and say that a file is
// missing that the author can see.
#let _check-path(file, call) = {
  assert(type(file) != str,
    message: "Write `" + call + "path(" + repr(file) + "))`. A Typst package cannot open a file from a text path.")
}

// Calepin always supplies a results input when it runs Typst, so its presence
// selects the complete configuration from `sys.inputs`. Editors supply none,
// and get the notebook that was rendered last.
#let _runtime-config(bound: none) = {
  if bound != none {
    bound
  } else if not _packaged and sys.inputs.at("calepin-results", default: none) != none {
    (
      results: sys.inputs.at("calepin-results"),
      store: sys.inputs.at("calepin-store", default: none),
      "image-meta": sys.inputs.at("calepin-image-meta", default: none),
      "source-dir": sys.inputs.at("calepin-source-dir", default: ""),
    )
  } else if active-config != none {
    active-config
  } else {
    _empty-config
  }
}

// The same, for callers with a context: the document's own choice comes first
// unless the configuration was already settled elsewhere.
#let _context-config(bound: none) = {
  let config = _runtime-config(bound: bound)
  if config.at("results", default: none) in (none, "") {
    let chosen = _document-config.get()
    if chosen != none { return _empty-config + chosen }
  }
  config
}
