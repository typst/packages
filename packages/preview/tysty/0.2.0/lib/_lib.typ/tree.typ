#import "util.typ": _match
#let flatten(items) = {
  assert(_match(array, items), message: "flatten expects an array")
  let result = ()
  for item in items {
    if _match(array, item) {
      result += flatten(item)
    } else {
      result.push(item)
    }
  }
  result
}

// Transform bullet-list items while preserving the surrounding content.
// visit(item, depth) returns a list.item; root depth is 0. Returning item
// unchanged preserves it. Parents are visited before their descendants.
#let walk-list(body, visit) = {
  let _walk-list(body, visit, depth) = {
    let func = body.func()
    if func == list.item {
      let item = visit(body, depth)
      assert(_match(content, item) and item.func() == list.item, message: "walk-list callback must return a list.item")
      if item == body {
        let nested = _walk-list(body.body, visit, depth + 1)
        if nested == body.body { return body }
        return list.item(nested)
      }
      return list.item(_walk-list(item.body, visit, depth + 1))
    }
    if body.has("children") {
      let children = body.children.map(child => _walk-list(child, visit, depth))
      if children == body.children { return body }
      if func == list {
        let fields = body.fields()
        let original = fields.remove("children")
        return list(..fields, ..children)
      }
      // Content sequences concatenate their children without changing layout.
      assert(func == [].func(), message: "unsupported children container in walk-list")
      return children.join([])
    }
    if body.has("body") {
      let nested = _walk-list(body.body, visit, depth)
      if nested == body.body { return body }
      let fields = body.fields()
      let original = fields.remove("body")
      return func(nested, ..fields)
    }
    body
  }
  assert(_match(content, body), message: "walk-list expects content")
  assert(_match(function, visit), message: "walk-list expects a callback")
  _walk-list(body, visit, 0)
}

