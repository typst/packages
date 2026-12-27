// A read-only view. No notebook content is evaluated as Typst or HTML.
#import "media.typ"
#import "codec.typ"
#import "record.typ"
#import "../core/config.typ": _check-path, _packaged

#let load(document) = {
  let raw = if type(document) == bytes { document } else { bytes(json.encode(document)) }
  let book = record.parse(raw)
  (raw: raw, dialect: book.dialect, store: book.store)
}

// Call with path("file.ipynb") for paths relative to the importing document.
#let open(file) = {
  if _packaged { _check-path(file, "calepin.notebook.open(") }
  load(read(file, encoding: none))
}
#let metadata(book, key: none) = {
  if key == none { record.parse(book.raw).metadata } else { record.find(book.raw, key).metadata }
}
#let source(book, key) = record.find(book.raw, key).source
#let _outputs(book, key) = record.find(book.raw, key).outputs.map(record.output)

#let _describe(book, cell) = {
  let field(from, key) = if type(from) == dictionary { from.at(key, default: none) }
  let about = record.parse(book.raw).metadata
  let language = field(field(about, "language_info"), "name")
  if type(language) != str { language = field(field(about, "kernelspec"), "language") }
  let description = (
    index: cell.index, position: cell.position, id: cell.at("id", default: none),
    execution_count: cell.at("execution_count", default: none), kind: "cell",
    language: language, engine: none, label: none, status: none, options: (:),
    outputs: cell.outputs.len(),
  )
  let details = cell.metadata.at("calepin", default: none)
  if book.dialect == "calepin" and type(details) == dictionary {
    for key in ("label", "engine", "status", "options", "crossref-labels") {
      if key in details { description.insert(key, details.at(key)) }
    }
    description.language = description.engine
    if field(description.options, "inline-output") == true { description.kind = "inline" }
  }
  description
}
#let list(book) = record.parse(book.raw).cells.map(cell => _describe(book, cell))
#let describe(book, key) = _describe(book, record.find(book.raw, key))

// Calepin queries raw.where(block: true) as executable fences. Put inline
// raw text in an ordinary block so imported code is always inert.
#let _literal(text, lang: none) = {
  let clean = codec.plain(text)
  if clean.trim() != "" { block(raw(clean, block: false, lang: lang)) }
}

#let code(book, key, lang: auto) = {
  _literal(source(book, key),
    lang: if lang == auto { describe(book, key).language } else { lang })
}

#let value(book, name, ..args) = book.store.at(name, ..args)

#let _at(items, index, key) = {
  assert(type(index) == int and index >= 0 and index < items.len(),
    message: "Invalid index " + repr(index) + " for " + repr(key) + " (" + str(items.len()) + " available)")
  items.at(index)
}

#let _data(bundle, mime) = {
  assert(mime in bundle, message: "Missing " + mime + ". Available formats " + repr(bundle.keys()))
  bundle.at(mime)
}

#let data(book, key, index: 0, mime: "application/json") = {
  let item = _at(_outputs(book, key), index, key)
  let value = _data(item.at("data", default: (:)), mime)
  if type(value) == bytes { str(value) } else { value }
}

#let _preferred(output) = output.metadata.at("calepin_mime", default: none)

#let image(book, key, index: 0, width: 100%, alt: none) = {
  let images = _outputs(book, key).filter(output => {
    "data" in output and media.select(output.data, false) != none
  })
  let output = _at(images, index, key)
  context {
    let web = target() == "html"
    let mime = media.select(output.data, web, preferred: _preferred(output))
    assert(mime != none, message: "PDF image needs a static HTML fallback")
    media.render(mime, output.data.at(mime), web, width, alt)
  }
}

#let _render(items, mime, key, web) = {
  for item in items {
    let kind = item.output_type
    if mime != auto and "data" not in item { panic("MIME selection requires a rich output") }
    if kind == "stream" {
      _literal(item.text)
    } else if kind == "error" {
      _literal(item.ename + ": " + item.evalue)
    } else {
      let bundle = item.data
      let selected = if mime != auto { mime } else { media.select(bundle, web, preferred: _preferred(item)) }
      let safe = ("text/plain", "application/json", "text/x-typst", "text/markdown")
      if selected == none { selected = safe.find(k => k in bundle) }
      assert(selected != none and (selected in safe or selected in media.formats),
        message: "No static representation for " + repr(key) + ". Available formats " + repr(bundle.keys()))
      let v = _data(bundle, selected)
      if selected in media.formats {
        assert(not web or selected != "application/pdf", message: "PDF image cannot render in HTML")
        media.render(selected, v, web, 100%, none)
      } else {
        _literal(if selected == "application/json" { repr(v) } else { v })
      }
    }
  }
}

#let output(book, key, index: auto, mime: auto) = {
  let items = _outputs(book, key)
  assert(index != auto or mime == auto, message: "Specify an output index for a MIME override")
  if index != auto { items = (_at(items, index, key),) }
  context _render(items, mime, key, target() == "html")
}
