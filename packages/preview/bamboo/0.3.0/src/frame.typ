// A frame is an opaque value: only this package reads its fields, so the layout
// can change (for example to a native custom type) without breaking user code.
#let tag = "bamboo-frame/1"

/// Whether `x` is a frame.
#let is-frame(x) = type(x) == dictionary and x.at("__bamboo", default: none) == tag

// A value's type for messages: `int`, `str`, `none`, as the code would spell it.
#let type-name(x) = if x == none { "none" } else if is-frame(x) { "frame" } else { repr(type(x)) }

#let fail(fn, msg) = panic("bamboo." + fn + ": " + msg)

#let numeric = (int, float)
#let int-lo = -9223372036854775807 - 1
#let int-hi = 9223372036854775807
#let sortable = (int, float, str, bool, datetime)

#let no-named(fn, args) = if args.named().len() > 0 {
  fail(fn, "unexpected argument " + repr(args.named().keys().first()))
}

// `names` is a short list of argument names, so `dedup` (quadratic) is fine here.
#let expect-unique(fn, names, what: "a column") = if names.dedup().len() != names.len() { fail(fn, what + " is listed twice") }

// The column-name argument of an aggregation or column operation, checked for two common
// slips: a frame first (as in pandas), or the function itself given to mutate, which then
// calls it with a row.
#let check-col-arg(fn, x) = {
  if is-frame(x) {
    fail(fn, "takes a column name, not a frame: bamboo." + fn + "(\"x\") describes the column, and a verb such as group-by or mutate applies it to a frame")
  }
  if type(x) == dictionary and "__agg" not in x and "__bamboo-op" not in x {
    // given uncalled to mutate or filter, which then call it with a row
    let example = if fn in ("quantile", "weighted-mean", "agg", "cut", "qcut", "period", "clip") { "(\"x\", …)" } else if fn in ("row-sum", "row-mean") { "(\"x\", \"y\")" } else { "(\"x\")" }
    fail(fn, "got a row of values instead of a column name; call it with its column: bamboo." + fn + example + ", not bamboo." + fn)
  }
}

#let expect-frame(fn, x) = if not is-frame(x) {
  fail(fn, "expected frame, found " + type-name(x))
}

// The number of single-character edits between two short strings (for "did you mean"),
// counting two neighbouring characters swapped (`prcie`) as one edit.
#let edits(a, b) = {
  let (a, b) = (a.clusters(), b.clusters())
  let (prev, row) = (none, range(b.len() + 1))
  for (i, x) in a.enumerate() {
    let next = (i + 1,)
    for (j, y) in b.enumerate() {
      let d = calc.min(row.at(j + 1) + 1, next.at(j) + 1, row.at(j) + if x == y { 0 } else { 1 })
      if i > 0 and j > 0 and x == b.at(j - 1) and a.at(i - 1) == y { d = calc.min(d, prev.at(j - 1) + 1) }
      next.push(d)
    }
    (prev, row) = (row, next)
  }
  row.last()
}

// The names close to a mistyped one: the same but for case, `-`, `_` and spaces, or a
// letter or two off.
#let near-names(name, names) = {
  let squash(x) = lower(x).replace(regex("[-_ ]"), "")
  names.filter(c => squash(c) == squash(name) or edits(c, name) <= calc.min(2, calc.quo(name.len(), 3)))
}

// Column names for a message, quoted; a wide frame's list is cut short.
#let column-list(cols) = {
  let shown = cols.slice(0, calc.min(cols.len(), 30)).map(repr).join(", ", default: "none")
  if cols.len() > 30 { shown + " and " + str(cols.len() - 30) + " more" } else { shown }
}

#let expect-columns(fn, t, names) = for n in names {
  if type(n) != str { fail(fn, "column names must be strings, found " + type-name(n) + if type(n) == array { "; to pass an array of names, spread it: " + fn + "(t, ..names)" } else { "" }) }
  if n not in t.cols {
    let near = near-names(n, t.cols.keys())
    fail(fn, "no column named " + repr(n) + if near.len() > 0 { "; did you mean " + near.map(repr).join(" or ") + "?" } else { "" }
      + " (columns: " + column-list(t.cols.keys()) + ")")
  }
}

// Whether a datetime value is a plain date (no time part).
#let is-date(v) = v.hour() == none

#let midnight(v) = datetime(year: v.year(), month: v.month(), day: v.day(), hour: 0, minute: 0, second: 0)

// Whether a datetime value is a time of day only (no date part).
#let is-time(v) = v.year() == none

// Typst can't compare times of day with dates, so a column must not mix them.
#let check-times(fn, name, values) = {
  if values.any(v => type(v) == datetime and is-time(v)) and values.any(v => type(v) == datetime and not is-time(v)) {
    fail(fn, "column " + repr(name) + " mixes times of day with dates")
  }
}

// A datetime column must not mix plain dates and datetimes (Typst can't compare
// them), so when it does, the dates become midnight datetimes.
#let unify-dates(values) = {
  if values.any(v => type(v) == datetime and is-date(v)) and values.any(v => type(v) == datetime and not is-date(v)) {
    values.map(v => if type(v) == datetime and is-date(v) { midnight(v) } else { v })
  } else { values }
}

// The type of a column: the one type of its present values, float for a mix of
// int and float, str when every value is missing. Typst gives dates and datetimes
// the same type; a column mixing them holds datetimes (see `build`).
// NaN is rejected: it can't be compared, so it would break sort, group-by and min.
#let infer-type(fn, name, values) = {
  let types = ()
  for v in values {
    if v == none { continue }
    if type(v) == float and v != v { fail(fn, "column " + repr(name) + " contains NaN (not a number, e.g. from infinity minus infinity); use none for missing values") }
    let ty = type(v)
    if ty not in types { types.push(ty) }
  }
  if datetime in types { check-times(fn, name, values) }
  if types.len() == 0 { str }
  else if types.len() == 1 { types.first() }
  else if types.len() == 2 and int in types and float in types { float }
  else {
    // the first row of each type, so the odd value can be found
    let firsts = ()
    for (i, v) in values.enumerate() {
      if v != none and type(v) not in firsts.map(((ty, _)) => ty) { firsts.push((type(v), "row " + str(i + 1) + ": " + repr(v))) }
    }
    fail(fn, "column " + repr(name) + " mixes " + types.map(repr).join(" and ") + " (" + firsts.map(((_, s)) => s).join(", ") + ")"
      + if fn == "replace" { "; values not in the mapping are kept, so map every value or convert the column first" } else { "" })
  }
}

// A row's key as a string, for grouping and joining. -0.0 is the same key as 0.0,
// and a plain date the same key as midnight on that day.
#let key-of(kv) = repr(kv.map(v => if type(v) == float { v + 0.0 } else if type(v) == datetime and is-date(v) { midnight(v) } else { v }))

// Each row's key (over the named columns) as a string, built with native `repr` rather
// than a closure per row; float and datetime columns are normalised first, as in `key-of`.
#let key-ids(t, names) = {
  let cols = names.map(n => {
    let (c, ty) = (t.cols.at(n), t.schema.at(n))
    if ty != float and ty != datetime { return c }
    let out = ()
    for v in c { out.push(if v == none { v } else if ty == float { v + 0.0 } else if is-date(v) { midnight(v) } else { v }) }
    out
  })
  if cols.len() == 1 { cols.first().map(repr) } else { array.zip(..cols).map(repr) }
}

// Row numbers per group of equal key values, groups in first-seen order.
#let groups-of(t, keys) = {
  let groups = (:)
  for (i, id) in key-ids(t, keys).enumerate() {
    if id in groups { groups.at(id).push(i) } else { groups.insert(id, (i,)) }
  }
  groups.values()
}

// A value as a column or group name: text as is, numbers via str, dates displayed,
// content as its plain text where it has one, anything else via repr.
#let label-of(k) = {
  let plain(c) = if c.has("text") { c.text } else if c.has("body") { plain(c.body) }
    else if c.has("children") { c.children.map(plain).join(default: "") } else if c.has("child") { plain(c.child) } else if c.func() in ([ ].func(), linebreak) { " " }
    else if c.func() == smartquote { if c.at("double", default: true) { "\"" } else { "'" } } else { repr(c) }
  // str() writes negative numbers with "−" (U+2212); labels use "-" so they can be typed
  if type(k) == str { k } else if type(k) in (int, float) { str(k).replace("−", "-") } else if type(k) == datetime { k.display() }
  else if type(k) == content { plain(k).replace(regex(" {2,}"), " ") } else { repr(k) }
}

// Whether every value of a column is missing (such a column is typed str but stands for any type).
#let all-missing(values) = values.all(v => v == none)

// `levels` gives some columns an order for their values (see `levels` in verbs.typ);
// only the entries for columns in `cols` are kept.
#let make(schema, cols, n, levels: (:)) = {
  let lv = (:)
  for (k, l) in levels { if k in cols { lv.insert(k, l) } }
  (__bamboo: tag, schema: schema, cols: cols, n: n, levels: lv)
}

// A value's key, as `key-ids` keys a column's values: -0.0 as 0.0, a plain date as midnight.
#let value-key(v) = repr(if type(v) == float { v + 0.0 } else if type(v) == datetime and is-date(v) { midnight(v) } else { v })

// A number in a column's number type, so 1 finds 1.0 in a float column and 2.0 finds 2 in an int one.
#let in-type(ty, v) = {
  if ty == float and type(v) == int { float(v) }
  else if ty == int and type(v) == float and calc.fract(v) == 0 and calc.abs(v) < 9e18 { int(v) } else { v }
}

// Each level's position, by its key.
#let level-pos(levels) = {
  let pos = (:)
  for (i, l) in levels.enumerate() { pos.insert(value-key(l), i) }
  pos
}

// Whether every present value is one of the levels.
#let fits-levels(levels, values) = {
  let pos = level-pos(levels)
  for v in values { if v != none and value-key(v) not in pos { return false } }
  true
}

// A level column's values as their positions (missing values stay none), for sorting.
#let level-positions(t, name) = {
  let pos = level-pos(t.levels.at(name))
  let out = ()
  for (v, id) in t.cols.at(name).zip(key-ids(t, (name,))) { out.push(if v == none { none } else { pos.at(id) }) }
  out
}

// The levels of `t` that still hold after the columns of `new` replace its own.
#let merge-levels(t, new) = {
  let lv = (:)
  for (k, l) in t.levels { if k not in new.cols or fits-levels(l, new.cols.at(k)) { lv.insert(k, l) } }
  lv
}

// Builds a frame from equal-length columns, inferring each column's type.
#let build(fn, cols, n, types: (:)) = {
  let schema = (:)
  let out = (:)
  for (name, values) in cols {
    // columns copied from a typed frame keep their type without a pass over the values
    if name in types { schema.insert(name, types.at(name)); out.insert(name, values); continue }
    let t = infer-type(fn, name, values)
    schema.insert(name, t)
    out.insert(name, if t == float and int in values.map(type) { values.map(v => if type(v) == int { float(v) } else { v }) }
      else if t == datetime { unify-dates(values) } else { values })
  }
  make(schema, out, n)
}

// Keeps the rows at `idx`, in that order.
// A `for` loop, not `idx.map(i => v.at(i))`: Typst memoises every closure call, so a
// closure per cell costs time and, above all, memory.
#let take(t, idx) = {
  let cols = (:)
  for (k, v) in t.cols {
    let out = ()
    for i in idx { out.push(v.at(i)) }
    cols.insert(k, out)
  }
  make(t.schema, cols, idx.len(), levels: t.levels)
}

/// Builds a frame from a dictionary of equal-length arrays: `(x: (1, 2), y: (3.5, none))`.
#let from-cols(cols) = {
  if type(cols) != dictionary or is-frame(cols) {
    fail("from-cols", "expected a dictionary of columns, found " + if is-frame(cols) { "frame" } else { type-name(cols) })
  }
  for (name, values) in cols {
    if type(values) != array { fail("from-cols", "column " + repr(name) + " must be an array, found " + type-name(values)) }
  }
  let lens = cols.values().map(c => c.len()).dedup()
  if lens.len() > 1 {
    fail("from-cols", "columns have different lengths (" + cols.pairs().map(((k, v)) => k + ": " + str(v.len())).join(", ") + ")")
  }
  build("from-cols", cols, lens.at(0, default: 0))
}

/// Builds a frame from an array of dictionaries. Columns appear in first-seen
/// order; a key missing from a row becomes `none`.
#let from-rows(rows) = {
  if type(rows) != array { fail("from-rows", "expected an array of dictionaries, found " + type-name(rows)) }
  let names = ()
  for (i, r) in rows.enumerate() {
    if type(r) != dictionary { fail("from-rows", "row " + str(i + 1) + " is " + type-name(r) + ", not a dictionary") }
    for k in r.keys() { if k not in names { names.push(k) } }
  }
  build("from-rows", names.map(n => (n, rows.map(r => r.at(n, default: none)))).to-dict(), rows.len())
}

/// Column names, in order.
#let names(t) = { expect-frame("names", t); t.cols.keys() }

/// Column types as a dictionary of name to type, e.g. `(id: int, when: datetime)`.
#let schema(t) = { expect-frame("schema", t); t.schema }

/// Number of rows.
#let nrow(t) = { expect-frame("nrow", t); t.n }

/// A column's values as an array: `col(t, "x")`. Given an array of names, one array per
/// name (also for one name), ready to spread into a plot. `missing` is what missing values
/// become (default `none`); Lilaq leaves `float.nan` out, so plot with
/// `lq.plot(..col(t, ("x", "y"), missing: float.nan))`.
#let col(t, ..args, missing: none) = {
  expect-frame("col", t)
  if args.named().len() > 0 or args.pos().len() != 1 or type(args.pos().first()) not in (str, array) {
    fail("col", "expected a column name or an array of names, e.g. col(t, \"x\") or col(t, (\"x\", \"y\"))")
  }
  let name = args.pos().first()
  let names = if type(name) == str { (name,) } else { name }
  expect-columns("col", t, names)
  let out = names.map(n => if missing == none { t.cols.at(n) } else {
    let c = ()
    for v in t.cols.at(n) { c.push(if v == none { missing } else { v }) }
    c
  })
  if type(name) == str { out.first() } else { out }
}

/// The rows as an array of dictionaries, e.g. for CeTZ-Plot or keisen.
#let rows(t) = {
  expect-frame("rows", t)
  let names = t.cols.keys()
  if names.len() == 0 { return range(t.n).map(_ => (:)) }
  array.zip(..t.cols.values()).map(vals => names.zip(vals).to-dict())
}
