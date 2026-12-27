#import "config.typ": _runtime-config
#import "../reader/media.typ"
#import "../reader/record.typ"

#let _read-results(file) = {
  let book = record.parse(read(file, encoding: none))
  assert(book.dialect == "calepin",
    message: "Unsupported Calepin notebook. Recompile the source with Calepin.")
  book
}

#let _results-document(config: none) = {
  let file = _runtime-config(bound: config).at("results", default: none)
  if file == none or file == "" { return none }
  _read-results(file)
}

// Each chunk must occupy its original position. A mismatch stays invalid,
// and comparing the final count also catches a deletion at the end.
#let _matched = state("calepin-matched-cells", 0)

#let _check-cell(index) = {
  _matched.update(count => if count != none and count == index { count + 1 })
}

// A false flag marks an override. A partial override leaves the other
// fields of a dictionary subject to the same check.
#let _matches-input(check, saved, current) = {
  if check == false { return true }
  if type(current) != type(saved) { return false }
  if check == true { return current == saved }
  if type(current) != dictionary or current.len() != check.len() { return false }
  for (key, field) in check {
    if key not in current or not _matches-input(field, saved.at(key, default: none), current.at(key)) {
      return false
    }
  }
  true
}

#let _outdated(config) = {
  if not config.at("shared", default: false) { return false }
  let book = _results-document(config: config)
  if _matched.final() != book.cells.len() { return true }

  // A store initializer can affect any cell, even one before the declaration.
  let expected = book.metadata.calepin.at("initializers", default: none)
  if expected == none { return true }
  let declarations = query(<calepin-store-initializer>)
  if declarations.len() != expected.len() { return true }
  for item in declarations {
    let (key, value) = (item.value.key, item.value.value)
    if key not in expected { return true }
    if not _matches-input(expected.remove(key), book.store.at(key, default: none), value) { return true }
  }
  false
}

// Turn one saved output into the item the renderer expects.
#let _output-item(saved, diagnostic: none) = {
  let output = record.output(saved)
  let kind = output.output_type
  if diagnostic != none {
    assert(kind == "stream", message: "Invalid Calepin diagnostic")
    return (type: "diagnostic", level: diagnostic, text: output.text.trim(at: end))
  }
  if kind == "stream" {
    return (type: "stream", name: output.name, text: output.text.trim(at: end))
  }
  if kind == "error" {
    let trace = output.at("traceback", default: ()).join("\n")
    return (type: "error", message: if trace in (none, "") { output.evalue } else { trace })
  }
  let data = output.data
  if "text/plain" in data and "text/x-typst" not in data and media.select(data, false) == none {
    return (type: "stream", name: "stdout", text: data.at("text/plain"))
  }
  (type: if kind == "execute_result" { "result" } else { "display" },
    metadata: output.metadata, data: data)
}

#let _items(cell) = {
  let events = cell.metadata.calepin.at("events", default: none)
  if events == none { return cell.outputs.map(_output-item) }
  let next = 0
  let items = ()
  for event in events {
    if "source" in event {
      items.push((type: "source", text: event.source))
    } else {
      assert(event.output == next, message: "Invalid Calepin output order")
      items.push(_output-item(cell.outputs.at(next), diagnostic: event.at("diagnostic", default: none)))
      next += 1
    }
  }
  assert(next == cell.outputs.len(), message: "Incomplete Calepin output order")
  items
}

// Preview and echo need source and options even for hidden chunks. Only
// materialize presentation items when a renderer actually requests them.
#let _result-chunk(label, config: none, render: false) = {
  let book = _results-document(config: config)
  if book == none { return none }
  let found = book.labels.at(label, default: ())
  if found.len() == 0 { return none }
  assert(found.len() == 1, message: "Duplicate Calepin label: " + label)
  let cell = book.cells.at(found.first())
  let chunk = cell.metadata.calepin + (index: cell.index, source: cell.source, silent: cell.outputs.len() == 0)
  if render { chunk.insert("items", _items(cell)) }
  chunk
}
