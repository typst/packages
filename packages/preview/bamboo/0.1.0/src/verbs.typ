#import "frame.typ": fail, is-frame, expect-frame, expect-columns, make, build, take, rows, key-of, key-ids, all-missing, unify-dates, label-of, type-name, check-times, numeric, sortable, no-named, expect-unique
#import "agg.typ": is-agg

// Makes a verb usable both ways: `verb(t, ..args)` applies it now;
// `verb(..args)` without a frame returns a step for `pipe`.
#let verb(name, impl) = (..args) => {
  let pos = args.pos()
  if pos.len() > 0 and is-frame(pos.first()) { impl(..args) }
  // a step's first argument is a column name, function or count; anything else is a misplaced frame
  else if pos.len() > 0 and type(pos.first()) not in (str, function) and not (type(pos.first()) == int and name in ("head", "tail")) {
    if type(pos.first()) != dictionary {
      let step = if name in ("head", "tail") { "a row count" } else { "a column name or function" }
      fail(name, "expected a frame (or, for a pipe step, " + step + "), found " + type-name(pos.first()))
    }
    expect-frame(name, pos.first())
  }
  else { t => { expect-frame(name, t); impl(t, ..args) } }
}

/// Applies steps in order: `pipe(t, filter(r => r.x > 0), sort("x"))`.
#let pipe(t, ..steps) = {
  expect-frame("pipe", t)
  no-named("pipe", steps)
  for (i, f) in steps.pos().enumerate() {
    if type(f) != function { fail("pipe", "step " + str(i + 1) + " is " + type-name(f) + ", not a function") }
    t = f(t)
    if not is-frame(t) { fail("pipe", "step " + str(i + 1) + " returned " + type-name(t) + ", not a frame") }
  }
  t
}

/// Keeps only the named columns, in the given order.
#let select = verb("select", (t, ..names) => {
  no-named("select", names)
  let names = names.pos()
  expect-columns("select", t, names)
  expect-unique("select", names)
  make(names.map(n => (n, t.schema.at(n))).to-dict(), names.map(n => (n, t.cols.at(n))).to-dict(), t.n)
})

/// Removes the named columns.
#let drop = verb("drop", (t, ..names) => {
  no-named("drop", names)
  let names = names.pos()
  expect-columns("drop", t, names)
  select(t, ..t.cols.keys().filter(n => n not in names))
})

/// Renames columns, written `new: "old"`. Column order is kept.
#let rename = verb("rename", (t, ..pairs) => {
  if pairs.pos().len() > 0 { fail("rename", "write renames as new: \"old\"") }
  let mapping = (:)
  for (new, old) in pairs.named() {
    expect-columns("rename", t, (old,))
    if old in mapping { fail("rename", "column " + repr(old) + " is renamed twice") }
    mapping.insert(old, new)
  }
  let names = t.cols.keys().map(k => mapping.at(k, default: k))
  if names.dedup().len() != names.len() { fail("rename", "the new names would duplicate a column") }
  make(
    t.schema.keys().zip(names).map(((k, n)) => (n, t.schema.at(k))).to-dict(),
    t.cols.keys().zip(names).map(((k, n)) => (n, t.cols.at(k))).to-dict(),
    t.n,
  )
})

/// Keeps the rows for which `pred(row)` is true; `row` is a dictionary of the row's values.
#let filter = verb("filter", (t, ..args) => {
  no-named("filter", args)
  let pred = args.pos().at(0, default: none)
  if type(pred) != function or args.pos().len() != 1 { fail("filter", "expected one function, e.g. r => r.x > 0") }
  let keep = ()
  for (i, r) in rows(t).enumerate() {
    let ok = pred(r)
    if type(ok) != bool { fail("filter", "the function must return true or false, but returned " + type-name(ok)) }
    if ok { keep.push(i) }
  }
  take(t, keep)
})

/// Adds or replaces columns, written `name: row => value` (or `name: array` of values).
/// Every function sees the original row, so a new column can't use another one made in the same call.
#let mutate = verb("mutate", (t, ..cols) => {
  if cols.pos().len() > 0 { fail("mutate", "write new columns as name: row => value") }
  let all = if cols.named().values().any(f => type(f) == function) { rows(t) } else { () }
  let added = (:)
  for (name, f) in cols.named() {
    added.insert(name, if type(f) == function { all.map(f) }
      else if type(f) == array and f.len() == t.n { f }
      else { fail("mutate", "column " + repr(name) + " must be a function or an array of " + str(t.n) + " values") })
  }
  // only new and replaced columns are typed again; the rest keep their types
  let new = build("mutate", added, t.n)
  make(t.schema + new.schema, t.cols + new.cols, t.n)
})


/// Sorts rows by one or more columns, ascending or with `desc: true` descending; give one
/// direction per key to mix them, e.g. `sort(t, "region", "units", desc: (false, true))`.
/// Missing values go last either way; equal rows keep their order.
#let sort = verb("sort", (t, ..keys, desc: false) => {
  no-named("sort", keys)
  let keys = keys.pos()
  if keys.len() == 0 { fail("sort", "name at least one column to sort by") }
  let descs = if type(desc) == bool { keys.map(_ => desc) } else { desc }
  if type(descs) != array or descs.len() != keys.len() or descs.any(d => type(d) != bool) {
    fail("sort", "desc must be true, false or one of them per key, e.g. desc: (false, true)")
  }
  expect-columns("sort", t, keys)
  for k in keys {
    if t.schema.at(k) not in sortable { fail("sort", "column " + repr(k) + " has type " + repr(t.schema.at(k)) + ", which can't be sorted") }
  }
  let cols = keys.map(k => t.cols.at(k))
  // Each row sorts by a flat key (flag, value, flag, value, …, ±index, index); flat
  // arrays compare about 100× faster than nested ones. Descending sorts ascending
  // with flags and index flipped, then reverses: values descend, missing values
  // still come last, and ties keep their original order.
  // With mixed directions, each descending column becomes minus its rank among the
  // column's distinct values (equal values, such as 0.0 and -0.0, share a rank), and the
  // whole sort runs ascending.
  let all-desc = descs.all(d => d)
  let mixed = not all-desc and descs.any(d => d)
  let neg-ranks(c) = {
    let distinct = (:)
    for x in c { if x != none { distinct.insert(repr(x), x) } }
    let rank = (:)
    let (r, prev) = (0, none)
    for (i, x) in distinct.values().sorted().enumerate() {
      if i == 0 or x != prev { r += 1 }
      rank.insert(repr(x), -r)
      prev = x
    }
    let out = ()
    for x in c { out.push(if x == none { none } else { rank.at(repr(x)) }) }
    out
  }
  let (present, missing, sign) = if all-desc { (1, 0, -1) } else { (0, 1, 1) }
  // a column without missing values needs no flag, so its key part is the column itself
  let parts = ()
  for (c, d) in cols.zip(descs) {
    if mixed and d { c = neg-ranks(c) }
    if none not in c { parts.push(c); continue }
    let (f, v) = ((), ())
    for x in c { if x == none { f.push(missing); v.push(0) } else { f.push(present); v.push(x) } }
    parts += (f, v)
  }
  let order = ()
  for k in array.zip(..parts, range(0, sign * t.n, step: sign), range(t.n)).sorted() { order.push(k.last()) }
  take(t, if all-desc { order.rev() } else { order })
})

#let count-arg(fn, n) = {
  if n.pos().len() > 1 { fail(fn, "expected at most one row count") }
  let n = n.pos().at(0, default: 5)
  if type(n) != int or n < 0 { fail(fn, "the row count must be a non-negative integer") }
  n
}

/// The first `n` rows (default 5).
#let head = verb("head", (t, ..n) => {
  no-named("head", n)
  take(t, range(calc.min(count-arg("head", n), t.n)))
})

/// The last `n` rows (default 5).
#let tail = verb("tail", (t, ..n) => {
  no-named("tail", n)
  take(t, range(calc.max(0, t.n - count-arg("tail", n)), t.n))
})

// group-by, reporting errors as `fn` (pivot uses it too).
#let group-impl(fn, t, keys, aggs) = {
  if keys.any(is-agg) { fail(fn, "aggregations need names, e.g. n: bamboo.count()") }
  expect-columns(fn, t, keys)
  expect-unique(fn, keys, what: "a key column")
  if aggs.len() == 0 { fail(fn, "name at least one aggregation, e.g. total: bamboo.sum(\"x\")") }
  for (name, a) in aggs {
    if not is-agg(a) { fail(fn, repr(name) + " must be an aggregation such as bamboo.sum(\"x\"), found " + type-name(a)) }
    if name in keys { fail(fn, repr(name) + " is already a key column") }
    if a.col != none {
      expect-columns(fn, t, (a.col,))
      let ty = t.schema.at(a.col)
      // an all-missing column is typed str but stands for any type
      if a.needs != none and ty not in a.needs and not all-missing(t.cols.at(a.col)) {
        fail(fn, a.fn + "(" + repr(a.col) + ") needs a column of type " + a.needs.map(repr).join(" or ") + ", but it has type " + repr(ty))
      }
    }
  }

  // Rows per group, in first-seen order; groups are told apart by the repr of their key values.
  // Keys are built with zip: passing whole columns to a function called per row
  // would make Typst hash each column on every call (quadratic time).
  let key-cols = keys.map(k => t.cols.at(k))
  let groups = (:)
  if keys.len() > 0 {
    for (i, id) in key-ids(t, keys).enumerate() {
      if id in groups { groups.at(id).push(i) } else { groups.insert(id, (i,)) }
    }
  }
  let members = if keys.len() == 0 { (range(t.n),) } else { groups.values() }

  let out = (:)
  for (k, c) in keys.zip(key-cols) { out.insert(k, members.map(m => c.at(m.first()))) }
  for (name, a) in aggs {
    let vals = if a.col == none { members } else {
      let c = t.cols.at(a.col)
      // a loop, not `m.map(i => c.at(i))`: a new closure per group would capture,
      // and so hash, the whole column each time (quadratic in the number of groups)
      members.map(m => { let vs = (); for i in m { vs.push(c.at(i)) }; vs })
    }
    out.insert(name, vals.map(a.reduce))
  }
  let result = build(fn, out, members.len())
  for k in keys { result.schema.insert(k, t.schema.at(k)) } // keep key types even if every key is missing
  for (name, a) in aggs {
    if a.gives == none or not all-missing(result.cols.at(name)) { continue }
    result.schema.insert(name, if a.gives == "same" { t.schema.at(a.col) } else { a.gives })
  }
  // `sum` gives 0 for a group with no values; in a float column that should be 0.0
  for (name, a) in aggs {
    if a.gives == "same" and t.schema.at(a.col) == float and result.schema.at(name) == int {
      result.schema.insert(name, float)
      result.cols.insert(name, result.cols.at(name).map(v => if v == none { none } else { float(v) }))
    }
  }
  if keys.len() > 0 and keys.all(k => t.schema.at(k) in sortable) { sort(result, ..keys) } else { result }
}

/// Groups rows by the named key columns and computes one row per group,
/// e.g. `group-by(t, "region", total: sum("revenue"), n: count())`.
/// Groups are sorted by their keys (missing keys last) when every key column can be
/// sorted (int, float, str, bool, datetime); otherwise they keep first-seen order.
/// With no keys, the whole frame is one group.
#let group-by = verb("group-by", (t, ..args) => group-impl("group-by", t, args.pos(), args.named()))

/// Spreads long data into a wide table: one row per combination of the `index`
/// columns, one new column per distinct value of `columns` (named after it), each
/// cell the `value` aggregation over the matching rows. Combinations with no rows get
/// `fill`, which must have the same type as the values (numbers may mix).
/// e.g. `pivot(t, "region", columns: "year", value: sum("sales"), fill: 0)`.
#let pivot = verb("pivot", (t, ..index, columns: none, value: none, fill: none) => {
  no-named("pivot", index)
  let index = index.pos()
  if type(columns) != str { fail("pivot", "columns must name the column whose values become new columns, e.g. columns: \"year\"") }
  if not is-agg(value) { fail("pivot", "value must be an aggregation, e.g. value: bamboo.sum(\"sales\")") }
  expect-columns("pivot", t, index + (columns,))
  if columns in index { fail("pivot", repr(columns) + " can't be both an index column and the columns column") }
  expect-unique("pivot", index, what: "an index column")
  if none in t.cols.at(columns) { fail("pivot", "column " + repr(columns) + " has missing values; filter or replace them first") }
  // the values' column while grouping, named so errors read well and it can't clash
  let vname = "value"
  while vname in index or vname == columns { vname += "_" }
  let g = group-impl("pivot", t, index + (columns,), ((vname): value))

  // new columns, in sorted order of their values when those can be sorted
  let col-keys = (:)
  for k in t.cols.at(columns) { let id = key-of((k,)); if id not in col-keys { col-keys.insert(id, k) } }
  let ids = col-keys.keys()
  if col-keys.values().all(k => type(k) in sortable) { ids = ids.sorted(key: id => col-keys.at(id)) }
  let labels = ids.map(id => label-of(col-keys.at(id)))
  let seen = index.map(k => (k, none)).to-dict()
  for l in labels {
    if l in seen { fail("pivot", "two output columns would both be named " + repr(l)) }
    seen.insert(l, none)
  }
  let pos = ids.enumerate().map(((i, id)) => (id, i)).to-dict()

  // walk the grouped rows; each new index combination starts a row of `fill`
  let rows-of = (:)
  let index-out = index.map(_ => ())
  let cells = ids.map(_ => ())
  let (gk, gc, gv) = (index.map(k => g.cols.at(k)), g.cols.at(columns), g.cols.at(vname))
  for i in range(g.n) {
    let kv = gk.map(c => c.at(i))
    let rid = key-of(kv)
    if rid not in rows-of {
      rows-of.insert(rid, rows-of.len())
      for (j, v) in kv.enumerate() { index-out.at(j).push(v) }
      for j in range(cells.len()) { cells.at(j).push(fill) }
    }
    cells.at(pos.at(key-of((gc.at(i),)))).at(rows-of.at(rid)) = gv.at(i)
  }
  let n = rows-of.len()
  let vty = g.schema.at(vname)
  if fill != none and not all-missing(gv) and type(fill) != vty and not (type(fill) in numeric and vty in numeric) {
    fail("pivot", "fill has type " + type-name(fill) + ", but the values have type " + repr(vty))
  }
  let out = index.zip(index-out).to-dict() + labels.zip(cells).to-dict()
  let result = build("pivot", out, n)
  for k in index { result.schema.insert(k, t.schema.at(k)) }
  for l in labels { if all-missing(result.cols.at(l)) { result.schema.insert(l, g.schema.at(vname)) } }
  result
})

/// Removes the rows with a missing value in any of the named columns (all columns by default).
#let drop-missing = verb("drop-missing", (t, ..names) => {
  no-named("drop-missing", names)
  let names = if names.pos().len() == 0 { t.cols.keys() } else { names.pos() }
  expect-columns("drop-missing", t, names)
  if names.len() == 0 { return t }
  let keep = ()
  for (i, vals) in array.zip(..names.map(n => t.cols.at(n))).enumerate() {
    if none not in vals { keep.push(i) }
  }
  take(t, keep)
})

/// Replaces missing values, written `column: value`, e.g. `fill-missing(t, price: 0, note: "")`.
/// The value must have the column's type (numbers may mix; a column whose values are all
/// missing takes the value's type, and one with no rows keeps its type).
#let fill-missing = verb("fill-missing", (t, ..fills) => {
  if fills.pos().len() > 0 { fail("fill-missing", "write fills as column: value") }
  let fills = fills.named()
  expect-columns("fill-missing", t, fills.keys())
  let added = (:)
  for (name, value) in fills {
    if value == none { fail("fill-missing", "the fill value for " + repr(name) + " is none") }
    let (ty, vt) = (t.schema.at(name), type(value))
    if vt != ty and not (vt in numeric and ty in numeric) and not all-missing(t.cols.at(name)) {
      fail("fill-missing", "column " + repr(name) + " has type " + repr(ty) + ", but the fill value has type " + type-name(value))
    }
    // a column with nothing to fill keeps its values and type (also with zero rows)
    if none not in t.cols.at(name) { continue }
    added.insert(name, t.cols.at(name).map(v => if v == none { value } else { v }))
  }
  let new = build("fill-missing", added, t.n)
  make(t.schema + new.schema, t.cols + new.cols, t.n)
})

/// Keeps the first row of each distinct combination of the named columns (all columns by
/// default), in their original order. All columns are kept.
#let distinct = verb("distinct", (t, ..names) => {
  no-named("distinct", names)
  let names = if names.pos().len() == 0 { t.cols.keys() } else { names.pos() }
  expect-columns("distinct", t, names)
  if names.len() == 0 { return take(t, range(calc.min(1, t.n))) }
  let seen = (:)
  let keep = ()
  for (i, id) in key-ids(t, names).enumerate() {
    if id not in seen { seen.insert(id, none); keep.push(i) }
  }
  take(t, keep)
})

/// Turns columns into rows (the inverse of `pivot`): each named column becomes one row per
/// input row, with its name in `names-to` and its value in `values-to`; the other columns are
/// repeated. Rows come in input order, each followed by its columns in the order named (as
/// tidyr's `pivot_longer`; pandas' `melt` lists column by column instead).
/// e.g. `unpivot(t, "2024", "2025", names-to: "year", values-to: "sales")`.
#let unpivot = verb("unpivot", (t, ..cols, names-to: "name", values-to: "value") => {
  no-named("unpivot", cols)
  let cols = cols.pos()
  if cols.len() == 0 { fail("unpivot", "name the columns to turn into rows") }
  expect-columns("unpivot", t, cols)
  expect-unique("unpivot", cols)
  for (arg, v) in (names-to: names-to, values-to: values-to) {
    if type(v) != str { fail("unpivot", arg + " must be a column name") }
  }
  let ids = t.cols.keys().filter(k => k not in cols)
  for n in (names-to, values-to) {
    if n in ids { fail("unpivot", repr(n) + " is already a column; choose another name") }
  }
  if names-to == values-to { fail("unpivot", "names-to and values-to must differ") }
  // with no rows every column is empty, so the schema is all there is to go on
  let types = cols.filter(c => t.n == 0 or not all-missing(t.cols.at(c))).map(c => t.schema.at(c)).dedup()
  if types.len() > 1 and not types.all(ty => ty in numeric) {
    fail("unpivot", "the columns have different types (" + types.map(repr).join(", ") + ")")
  }
  // each input row's index once per named column; zip + join interleave without a per-row closure
  let rep = array.zip(..cols.map(_ => range(t.n))).join(default: ())
  let out = take(t, rep).cols
  for c in cols { _ = out.remove(c) }
  out.insert(names-to, cols * t.n)
  out.insert(values-to, array.zip(..cols.map(c => t.cols.at(c))).join(default: ()))
  let result = build("unpivot", out, rep.len(), types: ids.map(k => (k, t.schema.at(k))).to-dict() + ((names-to): str))
  if all-missing(result.cols.at(values-to)) and types.len() > 0 {
    result.schema.insert(values-to, if types.len() == 1 { types.first() } else { float })
  }
  result
})

#let join-impl(left, right, on: none, how: "inner", suffix: "_right") = {
  expect-frame("join", right)
  let on = if type(on) == str { (on,) } else if type(on) == array and on.len() > 0 { on } else {
    fail("join", "on must name the key column(s), e.g. on: \"id\" or on: (\"a\", \"b\")")
  }
  if how not in ("inner", "left", "full", "semi", "anti") {
    fail("join", "how must be \"inner\", \"left\", \"full\", \"semi\" or \"anti\", found " + repr(how))
  }
  if type(suffix) != str or suffix == "" { fail("join", "suffix must be a non-empty string") }
  expect-columns("join", left, on)
  expect-columns("join", right, on)
  for k in on {
    let (a, b) = (left.schema.at(k), right.schema.at(k))
    // an all-missing column is typed str but stands for any type, so it can join anything
    if a != b and not (all-missing(left.cols.at(k)) or all-missing(right.cols.at(k))) {
      fail("join", "key " + repr(k) + " is " + repr(a) + " on the left but " + repr(b) + " on the right")
    }
  }

  // Index the right rows by key. Missing keys never match (as in SQL). Keys are
  // built with zip, never by passing whole columns to a per-row function.
  let ids(t) = {
    let out = ()
    for (kv, id) in array.zip(..on.map(k => t.cols.at(k))).zip(key-ids(t, on)) { out.push(if none in kv { none } else { id }) }
    out
  }
  let lids = ids(left)
  let index = (:)
  for (j, id) in ids(right).enumerate() {
    if id == none { continue }
    if id in index { index.at(id).push(j) } else { index.insert(id, (j,)) }
  }

  if how in ("semi", "anti") {
    let keep = ()
    for (i, id) in lids.enumerate() { if (id != none and id in index) == (how == "semi") { keep.push(i) } }
    return take(left, keep)
  }

  // Row index pairs; `none` marks the side without a match.
  let (li, ri) = ((), ())
  let used = (:)
  for (i, id) in lids.enumerate() {
    let ms = if id == none { () } else { index.at(id, default: ()) }
    for j in ms { li.push(i); ri.push(j) }
    if ms.len() == 0 and how != "inner" { li.push(i); ri.push(none) }
    if how == "full" { for j in ms { used.insert(str(j), true) } }
  }
  if how == "full" {
    for j in range(right.n) { if str(j) not in used { li.push(none); ri.push(j) } }
  }

  let pick(col, idx) = { let o = (); for i in idx { o.push(if i == none { none } else { col.at(i) }) }; o }
  let schema = (:)
  let cols = (:)
  for (k, c) in left.cols {
    // a full join's key values may all come from the right when the left keys are all missing
    let from-right = k in on and how == "full" and all-missing(c) and not all-missing(right.cols.at(k))
    schema.insert(k, if from-right { right.schema.at(k) } else { left.schema.at(k) })
    // Unmatched right rows (full join) take their key values from the right.
    // a date-only key joined to a datetime key would mix the two, so dates become midnight
    let vals = pick(c, li)
    if k in on and how == "full" { let rc = right.cols.at(k); for (n, (i, j)) in li.zip(ri).enumerate() { if i == none { vals.at(n) = rc.at(j) } } }
    if k in on and schema.at(k) == datetime { check-times("join", k, vals); vals = unify-dates(vals) }
    cols.insert(k, vals)
  }
  for (k, c) in right.cols {
    if k in on { continue }
    let name = if k in left.cols { k + suffix } else { k }
    if name in cols { fail("join", "column " + repr(name) + " would appear twice; choose another suffix") }
    schema.insert(name, right.schema.at(k))
    cols.insert(name, pick(c, ri))
  }
  make(schema, cols, li.len())
}

/// Joins two frames on key columns: `join(left, right, on: "id", how: "left")`.
/// - how: "inner" (matching rows), "left" (all left rows), "full" (all rows),
///   "semi" (left rows with a match), "anti" (left rows without one).
/// - Right columns whose names clash get `suffix` (default "_right").
/// Missing key values never match. In `pipe`, write `join(right, on: "id")`.
#let join(..args) = {
  for k in args.named().keys() {
    if k not in ("on", "how", "suffix") { fail("join", "unexpected argument " + repr(k)) }
  }
  let pos = args.pos()
  if pos.len() == 2 and is-frame(pos.first()) {
    expect-frame("join", pos.last())
    join-impl(..args)
  } else if pos.len() == 1 {
    expect-frame("join", pos.first())
    t => { expect-frame("join", t); join-impl(t, ..args) }
  } else {
    fail("join", "expected two frames, e.g. join(left, right, on: \"id\")")
  }
}

#let concat-impl(frames) = {
  let first = frames.first()
  let names = first.cols.keys()
  for (i, f) in frames.enumerate() {
    let fn = f.cols.keys()
    if fn.len() != names.len() or fn.any(n => n not in names) {
      fail("concat", "frame " + str(i + 1) + " has columns " + fn.map(repr).join(", ", default: "none") + ", but frame 1 has " + names.map(repr).join(", ", default: "none"))
    }
  }
  let schema = (:)
  let cols = (:)
  for n in names {
    // the type from the frames where the column has values; ints and floats make floats
    // loops, not closures over frames: a closure call hashes its frame argument
    let (types, vals) = ((), ())
    for f in frames {
      let c = f.cols.at(n)
      if not all-missing(c) and f.schema.at(n) not in types { types.push(f.schema.at(n)) }
      vals += c
    }
    let ty = if types.len() == 0 { first.schema.at(n) }
      else if types.len() == 1 { types.first() }
      else if types.all(t => t in numeric) { float }
      else { fail("concat", "column " + repr(n) + " has different types (" + types.map(repr).join(", ") + ")") }
    if ty == float and int in vals.map(type) { vals = vals.map(v => if type(v) == int { float(v) } else { v }) }
    if ty == datetime { check-times("concat", n, vals); vals = unify-dates(vals) }
    schema.insert(n, ty)
    cols.insert(n, vals)
  }
  make(schema, cols, frames.map(f => f.n).sum())
}

/// Stacks frames with the same columns (in any order; the first frame's order is kept):
/// `concat(jan, feb, mar)`, or `concat(..parts)` for an array of frames (one frame is
/// returned as is). Integers and floats in one column become floats. It is not a pipe step.
#let concat(..frames) = {
  no-named("concat", frames)
  let frames = frames.pos()
  if frames.len() == 0 { fail("concat", "expected frames to stack, e.g. concat(a, b)") }
  if frames.len() == 1 and type(frames.first()) == array { fail("concat", "spread an array of frames: concat(..frames)") }
  for f in frames { expect-frame("concat", f) }
  if frames.len() == 1 { frames.first() } else { concat-impl(frames) }
}
