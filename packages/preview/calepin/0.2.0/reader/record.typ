// Reads nbformat 4 notebooks, both for `calepin.notebook` and for the results
// of the document itself.
#import "media.typ"

// Version of `metadata.calepin` that this library understands.
#let _schema = 1

// Jupyter saves text as one string or as an array of lines.
#let lines(value) = {
  if type(value) == str { return value }
  assert(type(value) == array and value.all(line => type(line) == str),
    message: "Expected text or an array of lines")
  ("", ..value).join()
}

// Figures as bytes. Typst hashes a string again each time it is passed on, which
// takes longer than drawing the figure, but remembers the hash of bytes.
#let _figures(output) = {
  if type(output) != dictionary { return output }
  let data = output.at("data", default: none)
  if type(data) != dictionary { return output }
  for mime in media.formats.keys() {
    if mime in data { output.data.insert(mime, bytes(lines(data.at(mime)))) }
  }
  output
}

// Call this with bytes, not with a parsed notebook. Typst remembers the hash of
// bytes, so all callers share one parsed copy without comparing its figures.
#let parse(raw) = {
  let book = json(raw)
  assert(type(book) == dictionary and book.at("nbformat", default: none) == 4 and
    type(book.at("cells", default: none)) == array and
    type(book.at("metadata", default: none)) == dictionary,
    message: "Expected an nbformat 4 notebook")
  let extension = book.metadata.at("calepin", default: none)
  let own = type(extension) == dictionary and extension.at("schema", default: none) == _schema
  let store = if own { extension.at("store", default: none) }
  let (cells, ids, labels) = ((), (:), (:))
  for (position, cell) in book.cells.enumerate() {
    let kind = if type(cell) == dictionary { cell.at("cell_type", default: none) }
    if kind in ("markdown", "raw") { continue }
    assert(kind == "code", message: "Unknown cell type at position " + str(position))
    let index = cells.len()
    let metadata = cell.at("metadata", default: none)
    assert(type(metadata) == dictionary, message: "Expected metadata for code cell " + str(index))
    assert(type(cell.at("outputs", default: none)) == array,
      message: "Missing outputs for code cell " + str(index))
    cell.source = lines(cell.at("source", default: none))
    cell.outputs = cell.outputs.map(_figures)
    let id = cell.at("id", default: none)
    if type(id) == str {
      assert(id not in ids, message: "Duplicate notebook cell ID " + id)
      ids.insert(id, index)
    }
    let details = metadata.at("calepin", default: none)
    let label = if own and type(details) == dictionary { details.at("label", default: none) }
    if type(label) == str { labels.insert(label, labels.at(label, default: ()) + (index,)) }
    cells.push(cell + (index: index, position: position))
  }
  (dialect: if own { "calepin" } else { "jupyter" }, metadata: book.metadata,
    store: if type(store) == dictionary { store } else { (:) },
    cells: cells, ids: ids, labels: labels)
}

// The code cell with this index, `(id: "...")` or Calepin label. IDs and labels
// are separate, and indices count code cells only.
#let find(raw, key) = {
  let book = parse(raw)
  let index = key
  if type(key) == dictionary and "id" in key {
    assert(key.id in book.ids, message: "Missing notebook cell ID " + repr(key.id))
    index = book.ids.at(key.id)
  } else if type(key) == str {
    let found = book.labels.at(key, default: ())
    assert(found.len() > 0, message: "Missing notebook label " + key)
    assert(found.len() == 1,
      message: "Ambiguous label " + key + ". Use an index from " + repr(found))
    index = found.first()
  }
  assert(type(index) == int and index >= 0 and index < book.cells.len(),
    message: "Invalid code index " + repr(key) + " for " + str(book.cells.len()) + " cells")
  book.cells.at(index)
}

// One saved output with its text joined. JSON arrays hold values, not lines.
#let output(saved) = {
  let kind = saved.at("output_type", default: none)
  if kind == "stream" {
    saved.text = lines(saved.at("text", default: none))
  } else if kind == "error" {
    assert(type(saved.at("ename", default: none)) == str and
      type(saved.at("evalue", default: none)) == str, message: "Invalid notebook error")
  } else {
    assert(kind in ("display_data", "execute_result"), message: "Unknown notebook output " + repr(kind))
    assert(type(saved.at("data", default: none)) == dictionary, message: "Expected a MIME bundle")
    for (mime, value) in saved.data {
      if type(value) != str and mime.starts-with("text/") {
        saved.data.insert(mime, lines(value))
      }
    }
    if type(saved.at("metadata", default: none)) != dictionary { saved.insert("metadata", (:)) }
  }
  saved
}
