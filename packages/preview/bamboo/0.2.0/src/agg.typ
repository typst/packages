#import "frame.typ": fail, type-name, numeric, sortable, expect-columns, all-missing, int-lo, int-hi

// An aggregation for `group-by`: the column it reads (`none`: the whole group)
// and how it reduces a group's values. `needs` limits the column types it accepts.
// `gives` is the result type: a type, "same" (the column's type) or none (unknown);
// `group-by` uses it when every result is missing, e.g. when there are no groups.
#let make-agg(fn, col, reduce, needs: none, gives: none) = {
  // only `count` may go without a column (it then counts rows)
  if type(col) != str and not (fn == "count" and col == none) { fail(fn, "the column name must be a string, found " + type-name(col)) }
  // a result with no defined value (NaN, e.g. the mean of ∞ and −∞) is missing
  let reduce-defined(vs) = { let r = reduce(vs); if type(r) == float and r != r { none } else { r } }
  (__agg: true, fn: fn, col: col, reduce: reduce-defined, needs: needs, gives: gives)
}

// The positional arguments of an aggregation, checked: `names` lists them, e.g. ("col", "q").
#let agg-args(fn, args, ..names) = {
  let names = names.pos()
  if args.named().len() > 0 or args.pos().len() != names.len() {
    fail(fn, "expected " + names.join(" and ") + " as unnamed argument" + if names.len() > 1 { "s" } else { "" } + ", e.g. " + fn + "(\"x\"" + if names.len() > 1 { ", …" } else { "" } + ")")
  }
  args.pos()
}

#let is-agg(x) = type(x) == dictionary and x.at("__agg", default: false) == true

// Checks the column an aggregation or column operation reads, and its type.
#let expect-input(fn, t, a) = if a.col != none {
  expect-columns(fn, t, (a.col,))
  let ty = t.schema.at(a.col)
  // an all-missing column is typed str but stands for any type
  if a.needs != none and ty not in a.needs and not all-missing(t.cols.at(a.col)) {
    fail(fn, a.fn + "(" + repr(a.col) + ") needs a column of type " + a.needs.map(repr).join(" or ") + ", but it has type " + repr(ty))
  }
}

#let present(vs) = { let p = (); for v in vs { if v != none { p.push(v) } }; p }

// Quantile q of a sorted array without missing values; none if it's empty.
// Type 7 (NumPy's and R's default): linear between the closest ranks.
#let quantile-sorted(p, q) = {
  if p.len() == 0 { return none }
  let h = (p.len() - 1) * q
  let lo = calc.floor(h)
  let hi = calc.min(lo + 1, p.len() - 1)
  let (a, b) = (float(p.at(lo)), float(p.at(hi))) // floats: an int difference could overflow
  let f = h - lo
  // on a rank exactly, or between equal values, the value itself; next to an infinity the
  // usual form would give 0 × ∞ or −∞ + ∞ (NaN), so weight the ends instead
  if f == 0 or a == b { a }
  // (also when b − a overflows, for huge values of opposite sign)
  else if calc.abs(b - a) == float.inf { (1 - f) * a + f * b }
  // NumPy's form: from the nearer end, so a value meant to land on b doesn't round below it
  else if f >= 0.5 { b - (1 - f) * (b - a) } else { a + f * (b - a) }
}

#let quantile-of(vs, q) = quantile-sorted(present(vs).sorted(), q)

#let variance-of(vs) = {
  let p = present(vs).map(float) // floats: int squares and sums could overflow
  if p.len() < 2 { return none }
  let m = p.sum() / p.len()
  let ss = 0.0
  for v in p { ss += (v - m) * (v - m) }
  ss / (p.len() - 1)
}

/// Number of rows in the group, or of present values in `col`.
#let count(..col) = {
  if col.named().len() > 0 or col.pos().len() > 1 { fail("count", "expected at most one column name") }
  let c = col.pos().at(0, default: none)
  make-agg("count", c, vs => if c == none { vs.len() } else { present(vs).len() }, gives: int)
}

/// Sum of present values (0 for none).
#let sum(..args) = {
  let (col,) = agg-args("sum", args, "col")
  make-agg("sum", col, vs => {
    let p = present(vs)
    // An int sum past 64 bits, even part-way, stops Typst with a raw error. Count times the
    // largest size bounds every partial sum, so only when that's large is each step checked.
    // (A column's values are all ints or all floats; floats can't overflow.)
    if p.len() == 0 or int not in p.map(type) { return p.sum(default: 0) }
    if p.len() * calc.max(calc.abs(float(calc.min(..p))), calc.abs(float(calc.max(..p)))) < 9.2e18 { return p.sum() }
    // Add the most negative value left while the sum is positive, otherwise the largest:
    // each step then adds a value of the opposite sign or moves straight towards the
    // total, so a step overflows only if the total does.
    // (`for`, not `while`: Typst stops a while loop after 10,000 rounds.)
    let q = p.sorted()
    let (i, j) = (0, q.len() - 1)
    let s = 0
    for _ in q {
      let v = if s > 0 { q.at(i) } else { q.at(j) }
      if s > 0 { i += 1 } else { j -= 1 }
      if (v > 0 and s > int-hi - v) or (v < 0 and s < int-lo - v) {
        fail("sum", "the sum of " + repr(col) + " is too large for an integer; convert the column to float first")
      }
      s += v
    }
    s
  }, needs: numeric, gives: "same")
}

/// Mean of present values (`none` for none).
#let mean(..args) = {
  let (col,) = agg-args("mean", args, "col")
  make-agg("mean", col, vs => {
    let p = present(vs)
    if p.len() == 0 { none } else { p.map(float).sum() / p.len() }
  }, needs: numeric, gives: float)
}

/// Quantile `q` (0 to 1) of present values, type 7 (NumPy's and R's default).
#let quantile(..args) = {
  let (col, q) = agg-args("quantile", args, "col", "q")
  if type(q) not in numeric or (type(q) == float and q != q) or q < 0 or q > 1 {
    fail("quantile", "q must be a number from 0 to 1")
  }
  make-agg("quantile", col, vs => quantile-of(vs, float(q)), needs: numeric, gives: float)
}

/// Median of present values.
#let median(..args) = make-agg("median", agg-args("median", args, "col").first(), vs => quantile-of(vs, 0.5), needs: numeric, gives: float)

/// Sample variance (n − 1) of present values; `none` for fewer than two.
#let var(..args) = make-agg("var", agg-args("var", args, "col").first(), variance-of, needs: numeric, gives: float)

/// Sample standard deviation (n − 1) of present values; `none` for fewer than two.
#let sd(..args) = make-agg("sd", agg-args("sd", args, "col").first(), vs => {
  let v = variance-of(vs)
  if v == none { none } else { calc.sqrt(v) }
}, needs: numeric, gives: float)

/// Smallest present value.
#let min(..args) = make-agg("min", agg-args("min", args, "col").first(), vs => present(vs).sorted().at(0, default: none), needs: sortable, gives: "same")

/// Largest present value.
#let max(..args) = make-agg("max", agg-args("max", args, "col").first(), vs => present(vs).sorted().at(-1, default: none), needs: sortable, gives: "same")

/// Number of distinct present values (-0.0 and 0.0 count as one).
// via dictionary keys (`dedup` compares every pair, which is quadratic). A column holds one
// type, and dates are already unified with datetimes, so `repr` tells values apart.
#let n-unique(..args) = make-agg("n-unique", agg-args("n-unique", args, "col").first(), vs => {
  let ks = present(vs).map(repr)
  let u = ks.zip(ks).to-dict()
  u.len() - if "0.0" in u and "-0.0" in u { 1 } else { 0 }
}, gives: int)

/// First present value.
#let first(..args) = make-agg("first", agg-args("first", args, "col").first(), vs => present(vs).at(0, default: none), gives: "same")

/// Last present value.
#let last(..args) = make-agg("last", agg-args("last", args, "col").first(), vs => present(vs).at(-1, default: none), gives: "same")

/// A custom aggregation: `f` gets the group's values of `col` (including `none`).
#let agg(..args) = {
  let (col, f) = agg-args("agg", args, "col", "f")
  if type(f) != function { fail("agg", "expected a function of the group's values") }
  make-agg("agg", col, f)
}
