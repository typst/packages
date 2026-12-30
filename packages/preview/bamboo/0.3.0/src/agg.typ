#import "frame.typ": fail, type-name, check-col-arg, numeric, sortable, expect-columns, all-missing, int-lo, int-hi
#import "dist.typ": t-quantile

// An aggregation for `group-by`: the column it reads (`none`: the whole group)
// and how it reduces a group's values. `needs` limits the column types it accepts.
// `gives` is the result type: a type, "same" (the column's type) or none (unknown);
// `group-by` uses it when every result is missing, e.g. when there are no groups.
// `col` is a column name; with `multi: true`, an array of names (the aggregation then gets
// one array of values per row, see `input-of`); with `rows: true`, none (it gets row numbers).
#let make-agg(fn, col, reduce, needs: none, gives: none, multi: false, rows: false) = {
  if not multi { check-col-arg(fn, col) }
  if multi { for c in col { if type(c) != str { fail(fn, "the column names must be strings, found " + type-name(c)) } } }
  else if type(col) != str and not (rows and col == none) { fail(fn, "the column name must be a string, found " + type-name(col)) }
  // a result with no defined value (NaN, e.g. the mean of ∞ and −∞) is missing
  let reduce-defined(vs) = { let r = reduce(vs); if type(r) == float and r != r { none } else { r } }
  (__agg: true, fn: fn, col: col, reduce: reduce-defined, needs: needs, gives: gives, multi: multi)
}

// The positional arguments of an aggregation, checked: `names` lists them, e.g. ("col", "q").
#let agg-args(fn, args, ..names) = {
  let names = names.pos()
  for x in args.pos() { check-col-arg(fn, x) }
  if args.named().len() > 0 or args.pos().len() != names.len() {
    let what = (col: "a column name", q: "a quantile from 0 to 1", weights: "a column of weights", f: "a function of the values")
    let example = (col: "\"x\"", q: "0.9", weights: "\"w\"", f: "vs => vs.len()")
    fail(fn, "expected " + names.map(n => what.at(n, default: n)).join(" and ") + if args.named().len() > 0 { ", without names" } else { "" } + ", e.g. " + fn + "(" + names.map(n => example.at(n, default: "…")).join(", ") + ")")
  }
  args.pos()
}

#let is-agg(x) = type(x) == dictionary and x.at("__agg", default: false) == true

// Checks the column(s) an aggregation or column operation reads, and their types.
#let expect-input(fn, t, a) = if a.col != none {
  let cols = if type(a.col) == array { a.col } else { (a.col,) }
  expect-columns(fn, t, cols)
  for c in cols {
    let ty = t.schema.at(c)
    // an all-missing column is typed str but stands for any type
    if a.needs != none and ty not in a.needs and not all-missing(t.cols.at(c)) {
      fail(fn, a.fn + "(" + cols.map(repr).join(", ") + ") needs " + if cols.len() > 1 { "columns" } else { "a column" } + " of type " + a.needs.map(repr).join(" or ") + ", but " + repr(c) + " has type " + repr(ty))
    }
  }
}

// What an aggregation or column operation reads, one value per row: its column; for one
// that reads several columns, an array of their values per row; for none, the row numbers.
#let input-of(t, a) = if a.col == none { range(t.n) } else if type(a.col) == array {
  if a.col.len() == 1 { t.cols.at(a.col.first()).map(v => (v,)) } else { array.zip(..a.col.map(c => t.cols.at(c))) }
} else { t.cols.at(a.col) }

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
  // equal (finite) values have no spread, even when rounding in their float mean would
  // leave about 1e-34, which a t-test or z-score then divides by
  if calc.min(..p) == calc.max(..p) and calc.abs(p.first()) < float.inf { return 0.0 }
  let m = p.sum() / p.len()
  let ss = 0.0
  for v in p { ss += (v - m) * (v - m) }
  ss / (p.len() - 1)
}

/// Number of rows in the group, or of present values in `col`.
#let count(..col) = {
  if col.named().len() > 0 or col.pos().len() > 1 { fail("count", "expected at most one column name") }
  let c = col.pos().at(0, default: none)
  make-agg("count", c, vs => if c == none { vs.len() } else { present(vs).len() }, gives: int, rows: true)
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
    fail("quantile", "q must be a number from 0 to 1, found " + repr(q))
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

/// Mean of `col` weighted by `weights`, over the rows where both are present, e.g.
/// `weighted-mean("price", "units")` for the average price per unit sold. `none` when
/// the weights add up to 0.
#let weighted-mean(..args) = {
  let (col, w) = agg-args("weighted-mean", args, "col", "weights")
  if type(w) != str { fail("weighted-mean", "the weights column name must be a string, found " + type-name(w)) }
  make-agg("weighted-mean", (col, w), pairs => {
    let (sw, swx) = (0.0, 0.0)
    for (x, wt) in pairs {
      if x == none or wt == none { continue }
      sw += wt
      swx += float(wt) * x
    }
    if sw == 0 { none } else { swx / sw }
  }, needs: numeric, gives: float, multi: true)
}

/// Most common present value; of equally common ones, the smallest (the first seen if the
/// values can't be sorted). Like `min` and `max`, it ignores levels.
#let mode(..args) = make-agg("mode", agg-args("mode", args, "col").first(), vs => {
  let (counts, firsts) = ((:), (:))
  for v in vs {
    if v == none { continue }
    let k = repr(if type(v) == float { v + 0.0 } else { v })
    if k in counts { counts.at(k) += 1 } else { counts.insert(k, 1); firsts.insert(k, v) }
  }
  if counts.len() == 0 { return none }
  let top = calc.max(..counts.values())
  // a loop, not a closure over `counts`: each call would hash the whole dictionary
  let best = ()
  for (k, c) in counts { if c == top { best.push(firsts.at(k)) } }
  // a column holds one type (or ints and floats), so the values sort if the first does
  if type(best.first()) in sortable { best.sorted().first() } else { best.first() }
}, gives: "same")

/// Standard error of the mean: sd / √n; `none` for fewer than two values.
#let se(..args) = make-agg("se", agg-args("se", args, "col").first(), vs => {
  let v = variance-of(vs)
  if v == none { none } else { calc.sqrt(v / present(vs).len()) }
}, needs: numeric, gives: float)

/// Interquartile range: the third quartile minus the first (type 7).
#let iqr(..args) = make-agg("iqr", agg-args("iqr", args, "col").first(), vs => {
  let p = present(vs).sorted()
  if p.len() == 0 { none } else { quantile-sorted(p, 0.75) - quantile-sorted(p, 0.25) }
}, needs: numeric, gives: float)

// The mean and the central moments m2, m3, m4 of present values, as floats. Equal values
// give 0 exactly (their float mean can be off by a rounding error, leaving m2 ≈ 1e-34).
#let moments(vs) = {
  let p = present(vs).map(float)
  let n = p.len()
  if n > 0 and calc.min(..p) == calc.max(..p) and calc.abs(p.first()) < float.inf { return (n: n, m2: 0.0, m3: 0.0, m4: 0.0) }
  let m = p.sum(default: 0.0) / calc.max(n, 1)
  let (m2, m3, m4) = (0.0, 0.0, 0.0)
  for v in p { let d = v - m; m2 += d * d; m3 += d * d * d; m4 += d * d * d * d }
  (n: n, m2: m2 / calc.max(n, 1), m3: m3 / calc.max(n, 1), m4: m4 / calc.max(n, 1))
}

/// Skewness, adjusted for sample size as pandas' `skew` (0 for symmetric data, positive
/// for a long right tail); `none` for fewer than three values, 0 when they're all equal.
#let skew(..args) = make-agg("skew", agg-args("skew", args, "col").first(), vs => {
  let (n, m2, m3) = moments(vs)
  if n < 3 { return none }
  if m2 == 0 { return 0.0 }
  if m2 != m2 or m2 == float.inf { return none } // infinities leave no defined value
  calc.sqrt(n * (n - 1)) / (n - 2) * m3 / calc.pow(m2, 1.5)
}, needs: numeric, gives: float)

/// Excess kurtosis, adjusted for sample size as pandas' `kurt` (0 for a normal
/// distribution, positive for heavy tails); `none` for fewer than four values, 0 when they're
/// all equal.
#let kurtosis(..args) = make-agg("kurtosis", agg-args("kurtosis", args, "col").first(), vs => {
  let (n, m2, m4) = moments(vs)
  if n < 4 { return none }
  if m2 == 0 { return 0.0 }
  if m2 != m2 or m2 == float.inf { return none } // infinities leave no defined value
  let g2 = m4 / (m2 * m2) - 3
  ((n + 1) * g2 + 6) * (n - 1) / ((n - 2) * (n - 3))
}, needs: numeric, gives: float)

// The ends of a confidence interval for the mean: mean ∓ t × se, with t from Student's t
// distribution (n − 1 degrees of freedom).
#let ci-end(fn, args, level, sign) = {
  let (col,) = agg-args(fn, args, "col")
  if type(level) not in numeric or not (level > 0 and level < 1) { fail(fn, "level must be a number between 0 and 1, e.g. 0.95") }
  make-agg(fn, col, vs => {
    let p = present(vs)
    let v = variance-of(p)
    if v == none { return none }
    let m = p.map(float).sum() / p.len()
    m + sign * t-quantile(1 - level, p.len() - 1) * calc.sqrt(v / p.len())
  }, needs: numeric, gives: float)
}

/// Lower end of a confidence interval for the mean, at `level` (default 0.95), from
/// Student's t distribution; `none` for fewer than two values.
#let ci-low(..args, level: 0.95) = ci-end("ci-low", args, level, -1)

/// Upper end of a confidence interval for the mean (see `ci-low`).
#let ci-high(..args, level: 0.95) = ci-end("ci-high", args, level, 1)

/// Compound growth rate per row from the first present value to the last (in row order,
/// so sort first): `(last / first)^(1 / rows between them) − 1`. With one row per year,
/// the compound annual growth rate (CAGR). `none` unless the first value is above 0 and the
/// last at least 0.
#let cagr(..args) = make-agg("cagr", agg-args("cagr", args, "col").first(), vs => {
  let (i, j) = (none, none)
  for (k, v) in vs.enumerate() { if v != none { if i == none { i = k }; j = k } }
  if i == none or i == j { return none }
  let (a, b) = (vs.at(i), vs.at(j))
  if not (a > 0 and b >= 0) { return none }
  calc.pow(float(b) / a, 1 / (j - i)) - 1
}, needs: numeric, gives: float)

/// A custom aggregation: `f` gets the group's values of `col` (including `none`).
#let agg(..args) = {
  let (col, f) = agg-args("agg", args, "col", "f")
  if type(f) != function { fail("agg", "expected a function of the group's values") }
  make-agg("agg", col, f)
}
