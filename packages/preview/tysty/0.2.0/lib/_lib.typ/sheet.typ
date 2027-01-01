#import "record.typ": impl_record, record
#import "enum.typ": enumerator
#import "util.typ": _match
#import "sheet.parse.typ": _compile-columns

#let coord = record(
  x: int,
  y: int,
)

#let _cell-cont = enumerator(
  inum: int,
  dec: decimal,
  real: float,
  text: content,
  logic: bool,
  error: int,
  pending: record(),
  formula: record(deps: array, fun: function),
)

// Normalize constants and formula results using the same value types.
#let _wrap-value(value) = {
  if _match(_cell-cont, value) { return value }
  if _match(int, value) { return (_cell-cont.inum)(value) }
  if _match(float, value) { return (_cell-cont.real)(value) }
  if _match(decimal, value) { return (_cell-cont.dec)(value) }
  if _match(bool, value) { return (_cell-cont.logic)(value) }
  if _match(str, value) { return (_cell-cont.text)([#value]) }
  assert(_match(content, value), message: "expected content, a string, integer, float, decimal, boolean, or cell value")
  (_cell-cont.text)(value)
}

#let cell = record(
  ctnt: _cell-cont,
  x: int,
  y: int,
)

#let sheet = record(
  headers: array, // array(str)
  cells: array,
  formulas: array, // array(expression), structural formula
)

#let _expand-columns(self, scope) = {
  assert(_match(dictionary, scope), message: "formula scope must be a dictionary")
  assert(not ("_tysty-columns" in scope), message: "_tysty-columns is reserved for column references")
  let compiled = _compile-columns(self.headers, self.formulas)
  self.cells.map(node => {
    let formula = compiled.find(item => item.target == node.x)
    if formula == none {
      assert(node.ctnt.variant != "pending", message: "auto cell has no column formula")
      node
    } else {
      assert(node.ctnt.variant == "pending", message: "column formula requires auto cells")
      (cell.new)(x: node.x, y: node.y, ctnt: (_cell-cont.formula)(
        deps: formula.deps.map(x => (coord.new)(x: x, y: node.y)),
        fun: args => eval(
          formula.source,
          mode: "code",
          scope: scope + (_tysty-columns: args.map(value => value.payload)),
        ),
      ))
    }
  })
}

// Coordinates identify cells; array indices identify graph edges.
#let _node-index(nodes, position) = nodes.position(node => node.x == position.x and node.y == position.y)

// All arrays share nodes' input order. deps retains argument order and
// duplicates; users contains each dependent only once.
#let graph = record(
  nodes: array,
  deps: array,
  users: array,
  order: array,
)
#let graph = impl_record(
  graph,
  evaluate: self => {
    let values = self.nodes.map(node => node.ctnt)
    for index in self.order {
      let value = values.at(index)
      if value.variant == "formula" {
        let args = self.deps.at(index).map(target => values.at(target))
        let errors = args.filter(arg => arg.variant == "error")
        value = if errors.len() > 0 { errors.first() } else { _wrap-value((value.payload.fun)(args)) }
        assert(not (value.variant in ("formula", "pending")), message: "formula cannot return a formula")
      }
      values.at(index) = value
    }
    values
  },
)

#let _resolve(self, scope: (:)) = {
  let nodes = ()
  for node in _expand-columns(self, scope) {
    assert(_match(cell, node), message: "sheet cells must be cell instances")
    assert(_node-index(nodes, node) == none, message: "duplicate cell coordinate: " + repr((node.x, node.y)))
    nodes.push(node)
  }
  let deps = nodes.map(node => ())
  let users = nodes.map(node => ())
  let remaining = nodes.map(node => 0)
  for (index, node) in nodes.enumerate() {
    if node.ctnt.variant != "formula" { continue }
    let targets = ()
    let unique = ()
    for reference in node.ctnt.payload.deps {
      assert(_match(coord, reference), message: "dependencies must be coord instances")
      let target = _node-index(nodes, reference)
      assert(target != none, message: "missing dependency: " + repr((reference.x, reference.y)))
      targets.push(target)
      if not (target in unique) {
        unique.push(target)
        users.at(target) = users.at(target) + (index,)
      }
    }
    deps.at(index) = targets
    remaining.at(index) = unique.len()
  }
  let queue = range(nodes.len()).filter(index => remaining.at(index) == 0)
  let order = ()
  let cursor = 0
  while cursor < queue.len() {
    let index = queue.at(cursor)
    cursor += 1
    order.push(index)
    for user in users.at(index) {
      remaining.at(user) -= 1
      if remaining.at(user) == 0 { queue.push(user) }
    }
  }
  let blocked = range(nodes.len())
    .filter(index => remaining.at(index) > 0)
    .map(index => (nodes.at(index).x, nodes.at(index).y))
  assert(blocked.len() == 0, message: "cyclic dependencies; blocked cells: " + repr(blocked))
  (graph.new)(nodes: nodes, deps: deps, users: users, order: order)
}

#let sheet = impl_record(
  sheet,
  resolve: _resolve,
  evaluate: (self, scope: (:)) => {
    let resolved = (self.resolve)(scope: scope)
    (resolved.evaluate)()
  },
)

// Plain table entries become constants; enum entries can also be formulas.
#let _table-value(value) = {
  if value == auto { return (_cell-cont.pending)() }
  if _match(_cell-cont, value) { return value }
  // Formula dictionaries use coordinate pairs instead of record constructors.
  if _match(dictionary, value) and "deps" in value and "fun" in value {
    assert(_match(array, value.deps), message: "formula deps must be an array of (x, y) pairs")
    let deps = value.deps.map(pair => {
      assert(_match(array, pair), message: "formula dependency must be an (x, y) pair")
      assert(pair.len() == 2, message: "formula dependency must contain exactly x and y")
      (coord.new)(x: pair.at(0), y: pair.at(1))
    })
    value.insert("deps", deps)
    return (_cell-cont.formula)(..value)
  }
  _wrap-value(value)
}

#let _display-value(value) = {
  if value.variant == "text" {
    value.payload
  } else if value.variant == "error" {
    [#text("#ERROR(" + str(value.payload) + ")")]
  } else {
    [#str(value.payload)]
  }
}

// Returns header contents followed by row-major data contents for table(..result).
#let mksheet(columns: auto, headers: auto, formulas: auto, scope: (:), format-value: _display-value, ..entries) = {
  assert(entries.named().len() == 0, message: "pass table styling options to the native table")
  let headers = if headers == auto { () } else { headers }
  let formulas = if formulas == auto { () } else { formulas }
  assert(_match(array, headers) and _match(array, formulas), message: "headers and formulas must be arrays or auto")
  assert(formulas.len() == 0 or headers.len() > 0, message: "column formulas require headers")
  if columns == auto { columns = if headers.len() > 0 { headers.len() } else { 1 } }
  assert(_match(int, columns) or _match(array, columns), message: "columns must be auto, an integer or track array")
  let width = if _match(int, columns) { columns } else { columns.len() }
  assert(width > 0, message: "mksheet requires at least one column")
  assert(headers.len() == 0 or headers.len() == width, message: "headers and columns must have the same width")
  assert(calc.rem(entries.pos().len(), width) == 0, message: "each row must contain one entry per column")
  let cells = entries
    .pos()
    .enumerate()
    .map(((index, value)) => {
      (cell.new)(x: calc.rem(index, width), y: calc.floor(index / width), ctnt: _table-value(value))
    })
  let source = (sheet.new)(headers: headers, formulas: formulas, cells: cells)
  let values = (source.evaluate)(scope: scope)
  headers.map(name => [#name]) + values.map(format-value)
}
