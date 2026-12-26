#import "frame.typ": fail, is-date, midnight, is-frame, expect-frame, expect-columns, make, build, take, rows, key-of, key-ids, groups-of, all-missing, unify-dates, label-of, type-name, check-times, numeric, sortable, no-named, expect-unique, value-key, in-type, level-pos, fits-levels, level-positions, merge-levels
#import "agg.typ": is-agg, expect-input, input-of, count, make-agg
#import "formula.typ": is-formula, eval-formula, split-code
#import "window.typ": is-op
#import "load.typ": parse-as, kinds, no-match

// Result types from aggregations' and column operations' `gives`: a result column whose
// values are all missing gets that type, and `sum`'s 0 (no values) is 0.0 for a float column.
#let typed-results(t, result, specs) = {
  for (name, a) in specs {
    if a.gives == none { continue }
    // "same" for several columns: float if any of them is, else the first one's type
    let src = if type(a.col) == str { t.schema.at(a.col) } else if type(a.col) == array {
      let ty = t.schema.at(a.col.first())
      for c in a.col { if t.schema.at(c) == float { ty = float } }
      ty
    }
    if all-missing(result.cols.at(name)) {
      result.schema.insert(name, if a.gives == "same" { src } else { a.gives })
    } else if a.gives == "same" and src == float and result.schema.at(name) == int {
      result.schema.insert(name, float)
      result.cols.insert(name, result.cols.at(name).map(v => if v == none { none } else { float(v) }))
    }
  }
  result
}

// Makes a verb usable both ways: `verb(t, ..args)` applies it now;
// `verb(..args)` without a frame returns a step for `pipe`.
#let verb(name, impl) = (..args) => {
  let pos = args.pos()
  if pos.len() > 0 and is-frame(pos.first()) { impl(..args) }
  // a step's first argument is a column name, function or count; anything else is a misplaced frame
  else if pos.len() > 0 and type(pos.first()) not in (str, function) and not (name == "filter" and is-formula(pos.first())) and not (type(pos.first()) == int and name in ("head", "tail")) {
    if type(pos.first()) != dictionary {
      let step = if name in ("head", "tail") { "a row count" } else if name == "filter" { "a formula or function" } else { "a column name or function" }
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

// The named columns, then (in frame order) those of one of `types` or whose name matches
// `matches` (a regex, or text the name contains).
#let pick-columns(fn, t, names, types, matches) = {
  no-named(fn, names)
  let names = names.pos()
  expect-columns(fn, t, names)
  expect-unique(fn, names)
  if types == none and matches == none { return names }
  let types = if std.type(types) == std.type { (types,) } else { types }
  if types != none and (std.type(types) != array or types.any(x => std.type(x) != std.type)) {
    fail(fn, "types must be a type or an array of types, e.g. types: (int, float)")
  }
  if matches != none and std.type(matches) not in (str, regex) { fail(fn, "matches must be text or a regex, e.g. matches: regex(\"^q[0-9]$\")") }
  let out = names
  for n in t.cols.keys() {
    if n in out { continue }
    let ok-type = types == none or t.schema.at(n) in types
    let ok-name = matches == none or n.contains(matches)
    if ok-type and ok-name { out.push(n) }
  }
  out
}

/// Keeps only the named columns, in the given order, then the other columns (in frame order)
/// of one of `types` (e.g. `types: (int, float)`) and whose name matches `matches` (a regex,
/// e.g. `regex("^q[0-9]$")`, or text the name contains).
#let select = verb("select", (t, ..names, types: none, matches: none) => {
  let names = pick-columns("select", t, names, types, matches)
  make(names.map(n => (n, t.schema.at(n))).to-dict(), names.map(n => (n, t.cols.at(n))).to-dict(), t.n, levels: t.levels)
})

/// Removes the named columns, and those of one of `types` and whose name matches `matches`
/// (as in `select`).
#let drop = verb("drop", (t, ..names, types: none, matches: none) => {
  let names = pick-columns("drop", t, names, types, matches)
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
  if names.dedup().len() != names.len() {
    let clash = names.filter(n => names.filter(m => m == n).len() > 1).first()
    let from = t.cols.keys().filter(k => mapping.at(k, default: k) == clash and k != clash)
    fail("rename", "renaming " + from.map(repr).join(" and ") + " to " + repr(clash) + " would give two columns named " + repr(clash) + if clash in t.cols and clash not in mapping { "; drop or rename " + repr(clash) + " first" } else { "" })
  }
  make(
    t.schema.keys().zip(names).map(((k, n)) => (n, t.schema.at(k))).to-dict(),
    t.cols.keys().zip(names).map(((k, n)) => (n, t.cols.at(k))).to-dict(),
    t.n,
    levels: t.levels.pairs().map(((k, l)) => (mapping.at(k, default: k), l)).to-dict(),
  )
})

#let set-levels(t, named) = {
  if named.len() == 0 { fail("levels", "name the columns to order, e.g. levels(size: (\"S\", \"M\", \"L\"))") }
  expect-columns("levels", t, named.keys())
  let lv = t.levels
  for (name, values) in named {
    if values == none { _ = lv.remove(name, default: none); continue }
    if type(values) != array or values.len() == 0 {
      fail("levels", "the levels of " + repr(name) + " must be a non-empty array of values, e.g. (\"S\", \"M\", \"L\"), or none")
    }
    let (ty, c) = (t.schema.at(name), t.cols.at(name))
    let vals = ()
    for v in values {
      // a fraction can't be a value of an int column
      let fraction = ty == int and type(v) == float and calc.fract(v) != 0
      if v == none or fraction or (type(v) != ty and not (type(v) in numeric and ty in numeric) and not all-missing(c)) {
        fail("levels", "column " + repr(name) + " has type " + repr(ty) + ", but the level " + repr(v) + " has type " + type-name(v))
      }
      vals.push(in-type(ty, v))
    }
    if vals.map(type).dedup().len() > 1 { fail("levels", "the levels of " + repr(name) + " must all have one type") }
    let pos = level-pos(vals)
    if pos.len() != vals.len() { fail("levels", "the levels of " + repr(name) + " list a value twice") }
    for (v, id) in c.zip(key-ids(t, (name,))) {
      if v != none and id not in pos { fail("levels", "column " + repr(name) + " has the value " + repr(v) + ", which is not one of its levels") }
    }
    lv.insert(name, vals)
  }
  make(t.schema, t.cols, t.n, levels: lv)
}

/// Orders a column's values, written `column: (value, …)`, e.g.
/// `levels(t, size: ("S", "M", "L"))`: `sort`, `group-by` and `pivot` then follow that
/// order, and `value-counts` within equal counts. Every present value must be a level. `column: none` removes
/// the order. Given only a frame, returns its levels as a dictionary.
#let levels(..args) = {
  let pos = args.pos()
  if pos.len() == 1 and is-frame(pos.first()) {
    if args.named().len() == 0 { pos.first().levels } else { set-levels(pos.first(), args.named()) }
  } else if pos.len() == 0 {
    if args.named().len() == 0 { fail("levels", "expected a frame, or for a pipe step the columns to order") }
    t => { expect-frame("levels", t); set-levels(t, args.named()) }
  } else { fail("levels", "expected a frame, then levels written column: (value, …)") }
}

/// Keeps the rows for which a condition is true: a formula such as `"units > 10"`, or a
/// function `r => r.units > 10` of the row's values as a dictionary. A row where the formula
/// uses a missing value is left out.
#let filter = verb("filter", (t, ..args) => {
  no-named("filter", args)
  let pred = args.pos().at(0, default: none)
  if args.pos().len() != 1 or not (type(pred) == function or is-formula(pred)) {
    fail("filter", "expected one formula or function, e.g. \"x > 0\" or r => r.x > 0")
  }
  let keep = ()
  if type(pred) == function {
    for (i, r) in rows(t).enumerate() {
      let ok = pred(r)
      if type(ok) != bool { fail("filter", "the function must return true or false, but returned " + type-name(ok) + " for row " + str(i + 1)) }
      if ok { keep.push(i) }
    }
  } else {
    // a row with a missing input gives false: none here means the formula itself gave none
    for (i, ok) in eval-formula("filter", t, pred, missing: false).enumerate() {
      if ok == true { keep.push(i) }
      else if ok != false {
        let code = if type(pred) == dictionary { pred.code } else if type(pred) == str { pred } else { pred.text }
        // `price = 2` assigns (and gives none) where a comparison was meant
        let exact = split-code(code).first() // without strings and comments
        let assigns = ok == none and not exact.contains("let") and exact.match(regex("(^|[^=!<>+*/-])=($|[^=>])")) != none
        fail("filter", "the formula must return true or false, but returned " + type-name(ok) + " for row " + str(i + 1) + if assigns { "; to compare, write == (a single = assigns)" } else { "" })
      }
    }
  }
  take(t, keep)
})

/// Adds or replaces columns, written `name: formula` (e.g. `total: "price * qty"`),
/// `name: row => value`, `name: array` of values, an aggregation (its value on every row,
/// e.g. `total: sum("x")`) or a column operation (e.g. `prev: lag("x")`). With `by:`,
/// aggregations and column operations work within each group of the named column(s).
/// Every column is computed from the original frame, so a new column can't use another
/// one made in the same call.
#let mutate = verb("mutate", (t, ..cols, by: none) => {
  if cols.pos().len() > 0 { fail("mutate", "write new columns as name: formula, e.g. total: \"price * qty\"") }
  let by = if by == none { () } else if type(by) == str { (by,) } else if type(by) == array { by }
    else { fail("mutate", "by must name the column(s) to group by, e.g. by: \"region\" (to make a column named \"by\", use rename afterwards)") }
  for k in by {
    if type(k) == str and k not in t.cols {
      fail("mutate", "by: names the column(s) to group by, and there is no column named " + repr(k) + " (to make a column named \"by\", use rename afterwards)")
    }
  }
  expect-columns("mutate", t, by)
  if by.len() > 0 and not cols.named().values().any(f => is-agg(f) or is-op(f)) {
    fail("mutate", "by: only groups aggregations and column operations, e.g. total: bamboo.sum(\"x\"); formulas, functions and arrays work row by row (to make a column named \"by\", use rename afterwards)")
  }
  expect-unique("mutate", by, what: "a by column")
  let members = if by.len() > 0 { groups-of(t, by) } else { () }
  // `f` maps a group's values, in row order, to one result each
  let per-group(vals, f) = {
    if by.len() == 0 { return f(vals) }
    let out = (none,) * t.n
    for m in members {
      let vs = ()
      for i in m { vs.push(vals.at(i)) }
      for (i, r) in m.zip(f(vs)) { out.at(i) = r }
    }
    out
  }
  let all = if cols.named().values().any(f => type(f) == function) { rows(t) } else { () }
  let added = (:)
  for (name, f) in cols.named() {
    added.insert(name, if type(f) == function { all.map(f) }
      else if is-formula(f) { eval-formula("mutate", t, f) }
      else if is-agg(f) or is-op(f) {
        expect-input("mutate", t, f)
        per-group(input-of(t, f), if is-op(f) { f.compute } else { vs => ((f.reduce)(vs),) * vs.len() })
      }
      else if type(f) == array and f.len() == t.n { f }
      else {
        let found = if type(f) == array { "an array of " + str(f.len()) + " values" }
          else if type(f) == dictionary and f.len() > 0 and f.keys().all(k => type(f.at(k)) == dictionary and (is-agg(f.at(k)) or is-op(f.at(k)))) { "a dictionary of operations (spread each() into mutate: mutate(t, ..each(...)))" }
          else if type(f) in (int, float, str, bool, none) { type-name(f) + " " + repr(f) }
          else { type-name(f) }
        let hint = if type(f) in (int, float, str, bool, content) { "; for one value on every row, use a formula such as " + (if name.match(regex("^[\p{XID_Start}_][\p{XID_Continue}-]*$")) != none { name } else { "new" }) + ": \"1\"" } else { "" }
        fail("mutate", "column " + repr(name) + " must be a formula, a function, an aggregation, a column operation or an array of " + str(t.n) + " values, found " + found + hint)
      })
  }
  // only new and replaced columns are typed again; the rest keep their types
  let new = typed-results(t, build("mutate", added, t.n), cols.named().pairs().filter(((_, f)) => is-agg(f) or is-op(f)))
  // a replaced column keeps its levels while its values fit them; `cut` gives its bins as levels
  let lv = merge-levels(t, new)
  for (name, f) in cols.named() { if is-op(f) and f.levels != none { lv.insert(name, f.levels) } }
  make(t.schema + new.schema, t.cols + new.cols, t.n, levels: lv)
})

/// Sorts rows by one or more columns, ascending or with `desc: true` descending; give one
/// direction per key to mix them, e.g. `sort(t, "region", "units", desc: (false, true))`.
/// Missing values go last either way; equal rows keep their order. A column with levels
/// sorts in the order of its levels.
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
    if t.schema.at(k) not in sortable and k not in t.levels { fail("sort", "column " + repr(k) + " has type " + repr(t.schema.at(k)) + ", which can't be sorted") }
  }
  let cols = keys.map(k => if k in t.levels { level-positions(t, k) } else { t.cols.at(k) })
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
  if type(n) != int or n < 0 { fail(fn, "the row count must be a non-negative integer, found " + repr(n)) }
  n
}

// The rows `pick(group rows, n)` keeps from each group of the `by` columns, in their
// original order.
#let pick-per-group(fn, t, by, n, pick) = {
  let by = if type(by) == str { (by,) } else if type(by) == array { by }
    else { fail(fn, "by must name the column(s) to group by, e.g. by: \"region\"") }
  expect-columns(fn, t, by)
  expect-unique(fn, by, what: "a by column")
  if by.len() == 0 { return take(t, pick(range(t.n), n)) }
  let keep = ()
  for m in groups-of(t, by) { keep += pick(m, n) }
  take(t, keep.sorted())
}

#let first-n(rows, n) = rows.slice(0, calc.min(n, rows.len()))
#let last-n(rows, n) = rows.slice(calc.max(0, rows.len() - n))

/// The first `n` rows (default 5); with `by:`, of each group, e.g. after sorting,
/// `head(t, 3, by: "region")` keeps the top three of each region. Rows keep their order.
#let head = verb("head", (t, ..n, by: none) => {
  no-named("head", n)
  let n = count-arg("head", n)
  if by == none { take(t, range(calc.min(n, t.n))) } else { pick-per-group("head", t, by, n, first-n) }
})

/// The last `n` rows (default 5); with `by:`, of each group. Rows keep their order.
#let tail = verb("tail", (t, ..n, by: none) => {
  no-named("tail", n)
  let n = count-arg("tail", n)
  if by == none { take(t, range(calc.max(0, t.n - n), t.n)) } else { pick-per-group("tail", t, by, n, last-n) }
})

// group-by, reporting errors as `fn` (pivot uses it too).
#let group-impl(fn, t, keys, aggs) = {
  if keys.any(is-agg) { fail(fn, "aggregations need names, e.g. n: bamboo.count()") }
  expect-columns(fn, t, keys)
  expect-unique(fn, keys, what: "a key column")
  if aggs.len() == 0 { fail(fn, "name at least one aggregation, e.g. total: bamboo.sum(\"x\")") }
  for (name, a) in aggs {
    if is-op(a) { fail(fn, repr(name) + ": " + a.name + " is a column operation, which gives one value per row; use it in mutate") }
    if not is-agg(a) {
      if name == "by" and type(a) in (str, array) { fail(fn, fn + " takes the key columns without a name: " + fn + "(t, \"region\", n: count()), not by: \"region\"") }
      fail(fn, repr(name) + " must be an aggregation such as bamboo.sum(\"x\"), found " + type-name(a) + if type(a) == function { " (call it: " + repr(a) + "(\"x\"), not " + repr(a) + ")" } else { "" })
    }
    if name in keys { fail(fn, repr(name) + " is already a key column") }
    expect-input(fn, t, a)
  }

  // Rows per group, in first-seen order; groups are told apart by the repr of their key values.
  // Keys are built with zip: passing whole columns to a function called per row
  // would make Typst hash each column on every call (quadratic time).
  let key-cols = keys.map(k => t.cols.at(k))
  let members = if keys.len() == 0 { (range(t.n),) } else { groups-of(t, keys) }

  let out = (:)
  for (k, c) in keys.zip(key-cols) { out.insert(k, members.map(m => c.at(m.first()))) }
  for (name, a) in aggs {
    // (`count()` reads no column, so it gets the row numbers)
    let c = input-of(t, a)
    // a loop, not `m.map(i => c.at(i))`: a new closure per group would capture,
    // and so hash, the whole column each time (quadratic in the number of groups)
    let vals = members.map(m => { let vs = (); for i in m { vs.push(c.at(i)) }; vs })
    out.insert(name, vals.map(a.reduce))
  }
  let result = typed-results(t, build(fn, out, members.len()), aggs)
  for k in keys { result.schema.insert(k, t.schema.at(k)) } // keep key types even if every key is missing
  for k in keys { if k in t.levels { result.levels.insert(k, t.levels.at(k)) } }
  if keys.len() > 0 and keys.all(k => t.schema.at(k) in sortable or k in t.levels) { sort(result, ..keys) } else { result }
}

/// Groups rows by the named key columns and computes one row per group,
/// e.g. `group-by(t, "region", total: sum("revenue"), n: count())`.
/// Groups are sorted by their keys (missing keys last) when every key column can be
/// sorted (int, float, str, bool, datetime) or has levels, which set the order; otherwise
/// they keep first-seen order.
/// With no keys, the whole frame is one group.
#let group-by = verb("group-by", (t, ..args) => group-impl("group-by", t, args.pos(), args.named()))

/// Splits a frame into one frame per group of the named key columns, as an array of
/// `(key, frame)` pairs in `group-by`'s order. The key is the group's value, or an array of
/// values for several key columns. e.g. one plot line per region:
/// `for (region, f) in split(t, "region") { lq.plot(..col(f, ("month", "units")), label: region) }`
#let split = verb("split", (t, ..keys) => {
  no-named("split", keys)
  let keys = keys.pos()
  if keys.len() == 0 { fail("split", "name at least one column to split by, e.g. split(t, \"region\")") }
  // each group's row numbers, as an aggregation over the row numbers (`input-of` gives them
  // for an aggregation without a column)
  // (named so no column can clash: the group-by result also holds the key columns)
  let g = group-impl("split", t, keys, ("bamboo:rows": make-agg("split", none, rows => rows, rows: true)))
  let out = ()
  for (i, rows) in g.cols.at("bamboo:rows").enumerate() {
    let key = ()
    for k in keys { key.push(g.cols.at(k).at(i)) }
    if keys.len() == 1 { key = key.first() }
    // `take`, inlined: a call with the whole frame would hash it once per group
    let cols = (:)
    for (k, v) in t.cols {
      let c = ()
      for r in rows { c.push(v.at(r)) }
      cols.insert(k, c)
    }
    out.push((key, make(t.schema, cols, rows.len(), levels: t.levels)))
  }
  out
})

/// Spreads long data into a wide table: one row per combination of the `index`
/// columns, one new column per distinct value of `columns` (named after it), each
/// cell the `value` aggregation over the matching rows. Combinations with no rows get
/// `fill`, which must have the same type as the values (numbers may mix).
/// e.g. `pivot(t, "region", columns: "year", value: sum("sales"), fill: 0)`.
/// - totals: adds a "Total" column and a "Total" row (labelled in the first index column,
///   which must hold text; with no index columns, only the Total column), each the `value`
///   aggregation over all the matching rows. With levels on the first index column, the
///   Total row sorts last (first when descending); otherwise it sorts like any value.
/// - normalize: "all", "rows" or "columns" divides every cell by the sum of all cells, of
///   its row or of its column (totals left out of the sums), giving shares. It is meant
///   for `sum` and `count` values.
#let pivot = verb("pivot", (t, ..index, columns: none, value: none, fill: none, totals: false, normalize: none) => {
  no-named("pivot", index)
  let index = index.pos()
  if type(columns) != str { fail("pivot", "columns must name the column whose values become new columns, e.g. columns: \"year\"") }
  if not is-agg(value) { fail("pivot", "value must be an aggregation, e.g. value: bamboo.sum(\"sales\"), found " + type-name(value) + if type(value) == function { " (call it: " + repr(value) + "(\"sales\"), not " + repr(value) + ")" } else { "" }) }
  expect-columns("pivot", t, index + (columns,))
  if columns in index { fail("pivot", repr(columns) + " can't be both an index column and the columns column") }
  expect-unique("pivot", index, what: "an index column")
  if none in t.cols.at(columns) { fail("pivot", "column " + repr(columns) + " has missing values; filter or replace them first") }
  if type(totals) != bool { fail("pivot", "totals must be true or false") }
  if normalize not in (none, "all", "rows", "columns") { fail("pivot", "normalize must be none, \"all\", \"rows\" or \"columns\", found " + repr(normalize)) }
  if totals and index.len() > 0 {
    let first = index.first()
    if t.schema.at(first) != str and not all-missing(t.cols.at(first)) {
      fail("pivot", "the totals row is labelled \"Total\" in the first index column, so " + repr(first) + " must hold text; convert it first, e.g. mutate(" + first + ": \"str(" + first + ")\")")
    }
    if "Total" in t.cols.at(first) or "Total" in t.levels.at(first, default: ()) {
      fail("pivot", "the index column " + repr(first) + " already has a value or level \"Total\"")
    }
  }
  // the values' column while grouping, named so errors read well and it can't clash
  let vname = "value"
  while vname in index or vname == columns { vname += "_" }
  let g = group-impl("pivot", t, index + (columns,), ((vname): value))

  // new columns, in sorted order of their values when those can be sorted
  let col-keys = (:)
  for k in t.cols.at(columns) { let id = key-of((k,)); if id not in col-keys { col-keys.insert(id, k) } }
  let ids = col-keys.keys()
  if columns in t.levels { let pos = level-pos(t.levels.at(columns)); ids = ids.sorted(key: id => pos.at(value-key(col-keys.at(id)))) }
  else if col-keys.values().all(k => type(k) in sortable) { ids = ids.sorted(key: id => col-keys.at(id)) }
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
  let nv = labels.len() // value columns, before any totals
  if totals {
    if "Total" in seen { fail("pivot", "a column would be named \"Total\" twice; rename the column or value first") }
    // each total is the aggregation over the original rows, not a sum of cells
    let agg-by(keys) = {
      let r = group-impl("pivot", t, keys, ((vname): value))
      let ks = keys.map(k => r.cols.at(k))
      let out = (:)
      for (i, v) in r.cols.at(vname).enumerate() { out.insert(key-of(ks.map(c => c.at(i))), v) }
      out
    }
    let by-row = agg-by(index)
    let rt = ()
    if index.len() == 0 { rt = (by-row.at(key-of(())),) * n }
    else { for kv in array.zip(..index-out) { rt.push(by-row.at(key-of(kv))) } }
    cells.push(rt)
    labels.push("Total")
    if n > 0 and index.len() > 0 {
      let by-col = agg-by((columns,))
      for (j, id) in ids.enumerate() { cells.at(j).push(by-col.at(id)) }
      cells.last().push(agg-by(()).values().first())
      index-out.first().push("Total")
      for j in range(1, index.len()) { index-out.at(j).push(none) }
    }
  }
  let nr = n // rows, before the totals row
  if normalize != none {
    if vty not in numeric and not all-missing(gv) { fail("pivot", "normalize needs number values, but they have type " + repr(vty)) }
    // loops, not closures over the cells (a closure call hashes what it captures)
    let rows = cells.at(0, default: ()).len()
    // float sums: shares are floats, and int sums could overflow
    let row-sum = (0.0,) * rows
    for j in range(nv) { for (i, v) in cells.at(j).enumerate() { if v != none { row-sum.at(i) += float(v) } } }
    let col-sum = ()
    for c in cells { let s = 0.0; for v in c.slice(0, nr) { if v != none { s += float(v) } }; col-sum.push(s) }
    let all = col-sum.slice(0, nv).sum(default: 0.0)
    for j in range(cells.len()) {
      let out = ()
      for (i, v) in cells.at(j).enumerate() {
        let d = if normalize == "all" { all } else if normalize == "rows" { row-sum.at(i) } else { col-sum.at(j) }
        let r = if v == none or d == 0 { none } else { v / d }
        out.push(if r != r { none } else { r }) // ∞ / ∞ has no value
      }
      cells.at(j) = out
    }
  }
  let out = index.zip(index-out).to-dict() + labels.zip(cells).to-dict()
  let result = build("pivot", out, cells.at(0, default: index-out.at(0, default: ())).len())
  for k in index { result.schema.insert(k, t.schema.at(k)) }
  if totals and index.len() > 0 { result.schema.insert(index.first(), str) }
  for k in index { if k in t.levels { result.levels.insert(k, t.levels.at(k)) } }
  // the totals row sorts last (ascending) in an index with levels too
  if totals and index.len() > 0 and index.first() in result.levels { result.levels.at(index.first()).push("Total") }
  for l in labels { if all-missing(result.cols.at(l)) { result.schema.insert(l, if normalize != none { float } else { g.schema.at(vname) }) } }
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
  make(t.schema + new.schema, t.cols + new.cols, t.n, levels: merge-levels(t, new))
})

/// Replaces values, written `column: mapping`: a dictionary from text to new values, e.g.
/// `replace(t, region: (N: "North", S: "South"))`, or, for values of any type and for
/// missing values, an array of `(old, new)` pairs, e.g. `replace(t, code: ((1, 10), (none, 0)))`.
/// Other values are kept, so the new values must keep the column one type (numbers may mix).
#let replace = verb("replace", (t, ..maps) => {
  if maps.pos().len() > 0 { fail("replace", "write replacements as column: mapping, e.g. region: (N: \"North\")") }
  let maps = maps.named()
  expect-columns("replace", t, maps.keys())
  let added = (:)
  for (name, m) in maps {
    let (ty, c) = (t.schema.at(name), t.cols.at(name))
    let pairs = if type(m) == dictionary {
      if ty != str and not all-missing(c) {
        fail("replace", "column " + repr(name) + " has type " + repr(ty) + ", so give (old, new) pairs, e.g. ((1, \"one\"),)")
      }
      m.pairs()
    } else if type(m) == array and m.all(p => type(p) == array and p.len() == 2) { m }
    else { fail("replace", "the mapping for " + repr(name) + " must be a dictionary, e.g. (N: \"North\"), or an array of (old, new) pairs, e.g. ((1, \"one\"),)") }
    let lookup = (:)
    for (old, new) in pairs {
      if old != none and type(old) != ty and not (type(old) in numeric and ty in numeric) and not all-missing(c) {
        fail("replace", "column " + repr(name) + " has type " + repr(ty) + ", but " + repr(old) + " has type " + type-name(old))
      }
      let old = in-type(ty, old)
      let k = value-key(old)
      if k in lookup { fail("replace", repr(old) + " is replaced twice in column " + repr(name)) }
      lookup.insert(k, new)
    }
    let (out, changed) = ((), false)
    for (v, id) in c.zip(key-ids(t, (name,))) {
      if id in lookup { out.push(lookup.at(id)); changed = true } else { out.push(v) }
    }
    // a column with nothing replaced keeps its type (also with zero rows)
    if changed { added.insert(name, out) }
  }
  let new = build("replace", added, t.n)
  make(t.schema + new.schema, t.cols + new.cols, t.n, levels: merge-levels(t, new))
})

/// Keeps the first row (with `keep: "last"`, the last) of each distinct combination of the
/// named columns (all columns by default), in their original order. All columns are kept.
#let distinct = verb("distinct", (t, ..names, keep: "first") => {
  no-named("distinct", names)
  if keep not in ("first", "last") { fail("distinct", "keep must be \"first\" or \"last\", found " + repr(keep)) }
  let names = if names.pos().len() == 0 { t.cols.keys() } else { names.pos() }
  expect-columns("distinct", t, names)
  if names.len() == 0 { return take(t, if keep == "first" { range(calc.min(1, t.n)) } else { range(calc.max(0, t.n - 1), t.n) }) }
  // each key's row: the first seen, or the last (each later row replaces it)
  let rows-of = (:)
  for (i, id) in key-ids(t, names).enumerate() {
    if keep == "last" or id not in rows-of { rows-of.insert(id, i) }
  }
  take(t, rows-of.values().sorted())
})

/// Counts the rows of each distinct combination of the named columns (all columns by
/// default), most common first; ties are sorted as `group-by` sorts groups. The counts are in
/// a column named "count", or with `normalize: true` their shares of all rows (0 to 1) in a
/// column named "share". Missing values are counted like any other value.
#let value-counts = verb("value-counts", (t, ..names, normalize: false) => {
  no-named("value-counts", names)
  if std.type(normalize) != bool { fail("value-counts", "normalize must be true or false") }
  let names = if names.pos().len() == 0 { t.cols.keys() } else { names.pos() }
  let out = if normalize { "share" } else { "count" }
  if out in names { fail("value-counts", "the result goes in a column named " + repr(out) + ", so rename the column " + repr(out) + " first") }
  // counted under a name no column can have, then renamed
  let r = sort(group-impl("value-counts", t, names, ("bamboo:n": count())), "bamboo:n", desc: true)
  let r = rename(r, ..((out): "bamboo:n"))
  if not normalize { return r }
  let shares = ()
  for c in r.cols.at(out) { shares.push(c / t.n) }
  r.cols.insert(out, shares)
  r.schema.insert(out, float)
  r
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
  for k in ids { if k in t.levels { result.levels.insert(k, t.levels.at(k)) } }
  result
})

#let join-impl(left, right, on: none, how: "inner", suffix: "_right") = {
  expect-frame("join", right)
  // a dictionary pairs differently named keys, left: "right"
  let (on, ron) = if type(on) == str { ((on,), (on,)) } else if type(on) == array and on.len() > 0 { (on, on) }
    else if type(on) == dictionary and on.len() > 0 and on.values().all(v => type(v) == str) { (on.keys(), on.values()) }
    else { fail("join", "on must name the key column(s), e.g. on: \"id\", on: (\"a\", \"b\") or on: (id: \"customer\")") }
  if how not in ("inner", "left", "full", "semi", "anti") {
    fail("join", "how must be \"inner\", \"left\", \"full\", \"semi\" or \"anti\", found " + repr(how))
  }
  if type(suffix) != str or suffix == "" { fail("join", "suffix must be a non-empty string") }
  expect-columns("join", left, on)
  expect-columns("join", right, ron)
  expect-unique("join", ron, what: "a key column")
  let rkey = on.zip(ron).to-dict()
  for (k, rk) in rkey {
    let (a, b) = (left.schema.at(k), right.schema.at(rk))
    // an all-missing column is typed str but stands for any type, so it can join anything
    if a != b and not (all-missing(left.cols.at(k)) or all-missing(right.cols.at(rk))) {
      fail("join", "key " + repr(k) + " is " + repr(a) + " on the left but " + (if rk != k { repr(rk) + " is " } else { "" }) + repr(b) + " on the right")
    }
  }

  // Index the right rows by key. Missing keys never match (as in SQL). Keys are
  // built with zip, never by passing whole columns to a per-row function.
  let ids(t, on) = {
    let out = ()
    for (kv, id) in array.zip(..on.map(k => t.cols.at(k))).zip(key-ids(t, on)) { out.push(if none in kv { none } else { id }) }
    out
  }
  let lids = ids(left, on)
  let index = (:)
  for (j, id) in ids(right, ron).enumerate() {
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
  let lv = (:)
  for (k, c) in left.cols {
    // a full join's key values may all come from the right when the left keys are all missing
    let from-right = k in on and how == "full" and all-missing(c) and not all-missing(right.cols.at(rkey.at(k)))
    schema.insert(k, if from-right { right.schema.at(rkey.at(k)) } else { left.schema.at(k) })
    // Unmatched right rows (full join) take their key values from the right.
    // a date-only key joined to a datetime key would mix the two, so dates become midnight
    let vals = pick(c, li)
    if k in on and how == "full" { let rc = right.cols.at(rkey.at(k)); for (n, (i, j)) in li.zip(ri).enumerate() { if i == none { vals.at(n) = rc.at(j) } } }
    if k in on and schema.at(k) == datetime { check-times("join", k, vals); vals = unify-dates(vals) }
    cols.insert(k, vals)
    // a full join's keys from the right may fall outside the left's levels
    if k in left.levels and (k not in on or fits-levels(left.levels.at(k), vals)) { lv.insert(k, left.levels.at(k)) }
  }
  for (k, c) in right.cols {
    if k in ron { continue }
    let name = if k in left.cols { k + suffix } else { k }
    if name in cols { fail("join", "column " + repr(name) + " would appear twice; choose another suffix") }
    schema.insert(name, right.schema.at(k))
    cols.insert(name, pick(c, ri))
    if k in right.levels { lv.insert(name, right.levels.at(k)) }
  }
  make(schema, cols, li.len(), levels: lv)
}

/// Joins two frames on key columns: `join(left, right, on: "id", how: "left")`. Keys with
/// different names are paired as `on: (id: "customer")` (left: "right"); the result keeps the
/// left name.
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
  // the first frame's levels (in the stacked column's type), where every stacked value fits them
  let lv = (:)
  for (k, l) in first.levels {
    let l = l.map(v => in-type(schema.at(k), v))
    if fits-levels(l, cols.at(k)) { lv.insert(k, l) }
  }
  make(schema, cols, frames.map(f => f.n).sum(), levels: lv)
}

/// Stacks frames with the same columns (in any order; the first frame's order is kept, and
/// its levels where every stacked value fits them):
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

/// Adds the missing combinations of the named columns' values, as tidyr's `complete`: e.g.
/// a row for every region and month, so lines and grouped bars line up. Each column's values
/// are its distinct present values (sorted), its levels if it has them, or the array given
/// by name: `complete(t, "region", month: range(1, 13))`. Combinations that have rows keep
/// them; new rows get the combination, `fill` for the columns named there (e.g.
/// `fill: (units: 0)`) and `none` elsewhere. The result is in combination order (the first
/// column varies slowest), then rows whose values aren't among the combinations (such as
/// a missing value) in their order. `fill` only sets added rows; use `fill-missing` for
/// missing values that were already there.
#let complete = verb("complete", (t, ..args, fill: (:)) => {
  let pos = args.pos()
  let given = args.named()
  let keys = pos + given.keys()
  if keys.len() == 0 { fail("complete", "name the columns to complete, e.g. complete(t, \"region\", \"month\")") }
  expect-columns("complete", t, keys)
  expect-unique("complete", keys, what: "a column")
  if type(fill) != dictionary { fail("complete", "fill must be a dictionary of column to value, e.g. fill: (units: 0)") }
  expect-columns("complete", t, fill.keys())
  for (name, v) in fill {
    if name in keys { fail("complete", repr(name) + " is a column being completed, so fill can't set it") }
    let ty = t.schema.at(name)
    if v != none and type(v) != ty and not (ty in numeric and type(v) in numeric) and not all-missing(t.cols.at(name)) {
      fail("complete", "fill for " + repr(name) + " must be " + repr(ty) + ", like the column, found " + type-name(v))
    }
    if name in t.levels and v != none and not fits-levels(t.levels.at(name), (v,)) {
      fail("complete", "fill for " + repr(name) + " is " + repr(v) + ", which isn't one of the column's levels")
    }
  }
  // each column's values, in order, without repeats
  let values = keys.map(k => {
    let ty = t.schema.at(k)
    let vs = if k in given {
      let g = given.at(k)
      if type(g) != array { fail("complete", "give the values of " + repr(k) + " as an array, e.g. " + k + ": range(1, 13)") }
      if k in t.levels { fail("complete", repr(k) + " has levels, which are its values; change the levels instead") }
      for v in g {
        if v == none or (type(v) != ty and not (ty in numeric and type(v) in numeric) and not all-missing(t.cols.at(k))) {
          fail("complete", "the values given for " + repr(k) + " must be " + repr(ty) + ", like the column, found " + type-name(v))
        }
      }
      g.map(v => in-type(ty, v))
    } else if k in t.levels { t.levels.at(k) }
    else {
      let seen = (:)
      for v in t.cols.at(k) { if v != none and value-key(v) not in seen { seen.insert(value-key(v), v) } }
      if ty in sortable { seen.values().sorted() } else { seen.values() }
    }
    let unique = (:)
    for v in vs { if value-key(v) not in unique { unique.insert(value-key(v), v) } }
    unique.values()
  })
  let size = values.fold(1, (acc, vs) => acc * vs.len())
  if size > 1000000 { fail("complete", "the combinations would make " + str(size) + " rows; complete fewer columns") }
  // each combination with its key normalised as key-ids does, so its id is a plain repr
  // (a function call per combination would be memoised: slow and memory-hungry)
  let combos = (((), ()),)
  for vs in values {
    let next = ()
    for (c, nc) in combos {
      for v in vs {
        let nv = if type(v) == float { v + 0.0 } else if type(v) == datetime and is-date(v) { midnight(v) } else { v }
        next.push((c + (v,), nc + (nv,)))
      }
    }
    combos = next
  }
  // the rows of each combination already present (ids as key-ids makes them)
  let ids = key-ids(t, keys)
  let rows-of = (:)
  for (i, id) in ids.enumerate() { if id in rows-of { rows-of.at(id).push(i) } else { rows-of.insert(id, (i,)) } }
  // each output row: a row number, or a combination to add
  let entries = ()
  let used = (:)
  for (c, nc) in combos {
    let id = if keys.len() == 1 { repr(nc.first()) } else { repr(nc) }
    if id in rows-of { entries += rows-of.at(id); used.insert(id, true) } else { entries.push(c) }
  }
  for (i, id) in ids.enumerate() { if id not in used { entries.push(i) } }
  let cols = (:)
  for (name, c) in t.cols {
    let j = keys.position(k => k == name)
    let fv = fill.at(name, default: none)
    let out = ()
    for e in entries { out.push(if type(e) == int { c.at(e) } else if j != none { e.at(j) } else { fv }) }
    cols.insert(name, out)
  }
  let keep = (:)
  for (name, ty) in t.schema { if name not in given and name not in fill { keep.insert(name, ty) } }
  let result = build("complete", cols, entries.len(), types: keep)
  for k in keys { if all-missing(cols.at(k)) { result.schema.insert(k, t.schema.at(k)) } }
  result.levels = t.levels
  result
})

// int, float, bool, date and datetime, as read-csv reads them (with its default options)
#let plain-rules = (thousands: none, decimal: ".", thousands-re: none, fmt: none)

/// Splits a text column into several, as tidyr's `separate`: e.g. "Smith, John" into
/// `last` and `first` with `separate(t, "name", into: ("last", "first"), sep: ", ")`. The new
/// columns take the old one's place. `sep` is text, or a `regex(...)`; a value with fewer
/// pieces gets `none` for the rest. A value with more pieces fails, unless `extra: "drop"`
/// (drop them) or `extra: "merge"` (keep them, with their separators, in the last column).
/// Give `none` in `into` to drop a piece. `convert: true` reads the pieces as numbers, true/false
/// or dates when every piece in a column fits, as `read-csv` does.
#let separate = verb("separate", (t, col, into: none, sep: ",", extra: "error", convert: false) => {
  if type(col) != str { fail("separate", "expected one column name, e.g. separate(t, \"name\", into: (\"last\", \"first\"))") }
  expect-columns("separate", t, (col,))
  if t.schema.at(col) != str and not all-missing(t.cols.at(col)) {
    fail("separate", "column " + repr(col) + " has type " + repr(t.schema.at(col)) + "; separate splits text (convert it with a formula, e.g. str(x))")
  }
  if type(into) != array or into.len() == 0 or into.any(n => n != none and type(n) != str) {
    fail("separate", "into must be an array of new column names, e.g. into: (\"last\", \"first\")")
  }
  let named = into.filter(n => n != none)
  if named.len() == 0 { fail("separate", "into names no column to keep") }
  expect-unique("separate", named, what: "a new column")
  for n in named { if n in t.cols and n != col { fail("separate", "there is already a column named " + repr(n) + "; rename or drop it first") } }
  if not ((type(sep) == str and sep != "") or type(sep) == regex) { fail("separate", "sep must be non-empty text or a regex, e.g. sep: \", \"") }
  if extra not in ("error", "drop", "merge") { fail("separate", "extra must be \"error\", \"drop\" or \"merge\", found " + repr(extra)) }
  if type(convert) != bool { fail("separate", "convert must be true or false") }
  let k = into.len()
  let pieces = into.map(_ => ())
  for (i, s) in t.cols.at(col).enumerate() {
    if s == none { for j in range(k) { pieces.at(j).push(none) }; continue }
    let ms = s.matches(sep)
    for m in ms { if m.start == m.end { fail("separate", "sep matches empty text; give a separator that is at least one character") } }
    if ms.len() > k - 1 and extra == "error" {
      fail("separate", "row " + str(i + 1) + " splits into " + str(ms.len() + 1) + " pieces, " + repr(s) + ", but into names " + str(k) + "; use extra: \"merge\" or extra: \"drop\", or name more columns")
    }
    let start = 0
    let out = ()
    for m in ms.slice(0, calc.min(ms.len(), k - 1)) { out.push(s.slice(start, m.start)); start = m.end }
    out.push(if ms.len() > k - 1 and extra == "drop" { s.slice(start, ms.at(k - 1).start) } else { s.slice(start) })
    for j in range(k) { pieces.at(j).push(out.at(j, default: none)) }
  }
  if convert {
    // loops, not closures: a closure call per value is memoised, which costs time and memory
    for (j, vs) in pieces.enumerate() {
      for kind in kinds.keys() {
        let out = ()
        for v in vs {
          let p = if v == none or v == "" { none } else { parse-as(v, kind, plain-rules) }
          if p == no-match { out = none; break }
          out.push(p)
        }
        if out != none { pieces.at(j) = out; break }
      }
    }
  }
  let cols = (:)
  let keep = (:)
  for (name, c) in t.cols {
    if name == col {
      for (n, vs) in into.zip(pieces) { if n != none { cols.insert(n, vs) } }
    } else { cols.insert(name, c); keep.insert(name, t.schema.at(name)) }
  }
  let result = build("separate", cols, t.n, types: keep)
  for n in named { if all-missing(cols.at(n)) { result.schema.insert(n, str) } }
  result.levels = t.levels.pairs().filter(((k, _)) => k != col).to-dict()
  result
})
