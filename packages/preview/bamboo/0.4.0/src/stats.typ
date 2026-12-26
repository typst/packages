#import "frame.typ": fail, expect-frame, expect-columns, make, build, key-of, key-ids, all-missing, label-of, numeric, sortable, no-named, expect-unique, take
#import "agg.typ": present, quantile-sorted, variance-of
#import "dist.typ": t-p-value, t-quantile, chisq-p-value, f-p-value, z-quantile
#import "verbs.typ": verb, split, concat

#let expect-numeric(fn, t, names) = for n in names {
  if t.schema.at(n) not in numeric and not all-missing(t.cols.at(n)) {
    fail(fn, "column " + repr(n) + " has type " + repr(t.schema.at(n)) + ", but a number column is needed")
  }
}

// A number column's values as floats (missing values kept as none), rejecting
// infinities and NaN, which have no place in these statistics.
// Frames never hold NaN (`build` rejects it), so only infinities are looked for.
#let floats(fn, name, values) = {
  for x in (float.inf, -float.inf) {
    if x in values { fail(fn, "column " + repr(name) + " contains " + repr(x) + "; statistics need finite numbers") }
  }
  if int not in values.map(type) { return values }
  let out = ()
  for v in values { out.push(if v == none { v } else { float(v) }) }
  out
}

#let mean-of(p) = {
  if p.len() == 0 { return none }
  let m = p.sum() / p.len()
  // the sum can overflow for values near the float limit; dividing first avoids that
  if calc.abs(m) == float.inf { p.map(v => v / p.len()).sum() } else { m }
}

#let describe-impl(t, names) = {
  expect-columns("describe", t, names)
  expect-unique("describe", names)
  let stats = ("column", "type", "count", "missing", "unique", "mean", "sd", "min", "q1", "median", "q3", "max")
  let out = stats.map(s => (s, ())).to-dict()
  for n in names {
    let p = present(t.cols.at(n))
    let ty = t.schema.at(n)
    let s = if ty in numeric { p.map(float).sorted() } else { () }
    if s.len() > 0 and calc.max(-s.first(), s.last()) == float.inf {
      fail("describe", "column " + repr(n) + " contains " + repr(if s.last() == float.inf { s.last() } else { s.first() }) + "; statistics need finite numbers")
    }
    // distinct values via native repr keys; -0.0 and 0.0 are one value
    let ks = p.map(repr)
    let uniq = ks.zip(ks).to-dict()
    let var = variance-of(s)
    let row = (
      column: n,
      type: repr(ty),
      count: p.len(),
      missing: t.n - p.len(),
      unique: uniq.len() - if "0.0" in uniq and "-0.0" in uniq { 1 } else { 0 },
      mean: mean-of(s),
      sd: if var == none { none } else { calc.sqrt(var) },
      min: s.at(0, default: none),
      q1: quantile-sorted(s, 0.25),
      median: quantile-sorted(s, 0.5),
      q3: quantile-sorted(s, 0.75),
      max: s.at(-1, default: none),
    )
    for k in stats { out.at(k).push(row.at(k)) }
  }
  let result = build("describe", out, names.len())
  // fixed types, also when a statistic is missing for every column (or there are none)
  for (k, ty) in (column: str, type: str, count: int, missing: int, unique: int) { result.schema.insert(k, ty) }
  for k in stats.slice(5) { result.schema.insert(k, float) }
  result
}

/// Summary statistics, one row per column: type, count of present and missing
/// values, number of distinct values and, for number columns, mean, sd (n − 1),
/// min, quartiles (type 7) and max. Names columns to describe, or all by default.
/// With `by:` (a column or an array of columns), the statistics of each group, with the
/// group's key columns first.
#let describe = verb("describe", (t, ..names, by: none) => {
  no-named("describe", names)
  let by = if by == none { () } else if type(by) == str { (by,) } else if type(by) == array { by }
    else { fail("describe", "by must name the column(s) to group by, e.g. by: \"region\"") }
  expect-columns("describe", t, by)
  // the key columns aren't described
  let names = if names.pos().len() == 0 { t.cols.keys().filter(n => n not in by) } else { names.pos() }
  if by.len() == 0 { return describe-impl(t, names) }
  for k in by {
    if k in names { fail("describe", repr(k) + " is a by column, so it can't be described too") }
    if k in ("column", "type", "count", "missing", "unique", "mean", "sd", "min", "q1", "median", "q3", "max") {
      fail("describe", "the by column " + repr(k) + " clashes with a statistic's column; rename it first")
    }
  }
  expect-columns("describe", t, names)
  expect-unique("describe", names)
  // computed once: a closure over `t` called per group would hash the whole frame each time
  let key-schema = (:)
  let key-levels = (:)
  for k in by {
    key-schema.insert(k, t.schema.at(k))
    if k in t.levels { key-levels.insert(k, t.levels.at(k)) }
  }
  let parts = ()
  for (key, f) in split(t, ..by) {
    let d = describe-impl(f, names)
    let key = if by.len() == 1 { (key,) } else { key }
    let keys = (:)
    for (k, v) in by.zip(key) { keys.insert(k, (v,) * d.n) }
    parts.push(make(key-schema + d.schema, keys + d.cols, d.n, levels: key-levels))
  }
  if parts.len() == 0 { // no rows, so no groups: the columns alone
    let d = describe-impl(take(t, ()), names)
    let empty = (:)
    for k in by + d.cols.keys() { empty.insert(k, ()) }
    return make(key-schema + d.schema, empty, 0)
  }
  concat(..parts)
})

// Pearson correlation of two float arrays (none for missing), over the rows where
// both are present; two passes over centred values, so large offsets don't lose precision.
#let pearson(x, y, fn: "corr") = {
  let (a, b) = ((), ())
  for (u, v) in x.zip(y) { if u != none and v != none { a.push(u); b.push(v) } }
  if a.len() < 2 { return none }
  // checked exactly: a centred constant like 0.1 can be 1e-17 instead of 0
  if a.all(v => v == a.first()) or b.all(v => v == b.first()) { return none }
  let (ma, mb) = (mean-of(a), mean-of(b))
  let (saa, sbb, sab) = (0.0, 0.0, 0.0)
  for (u, v) in a.zip(b) {
    let (du, dv) = (u - ma, v - mb)
    saa += du * du; sbb += dv * dv; sab += du * dv
  }
  if saa == float.inf or sbb == float.inf { fail(fn, "values are too large to correlate (their squares overflow)") }
  if saa <= 0 or sbb <= 0 { return none }
  calc.max(-1.0, calc.min(1.0, sab / (if saa * sbb < float.inf { calc.sqrt(saa * sbb) } else { calc.sqrt(saa) * calc.sqrt(sbb) })))
}

// Sample covariance (n − 1) of two float arrays over the rows where both are present.
#let covariance(x, y) = {
  let (a, b) = ((), ())
  for (u, v) in x.zip(y) { if u != none and v != none { a.push(u); b.push(v) } }
  if a.len() < 2 { return none }
  let (ma, mb) = (mean-of(a), mean-of(b))
  let s = 0.0
  for (u, v) in a.zip(b) { s += (u - ma) * (v - mb) }
  if calc.abs(s) == float.inf or s != s { fail("cov", "values are too large (their products overflow)") }
  s / (a.len() - 1)
}

// A symmetric matrix of `f` over pairs of number columns, as a frame with a `column` column.
#let pair-matrix(fn, t, names, f) = {
  let names = if names.pos().len() == 0 { t.cols.keys().filter(n => t.schema.at(n) in numeric) } else { names.pos() }
  expect-columns(fn, t, names)
  expect-unique(fn, names)
  expect-numeric(fn, t, names)
  if "column" in names { fail(fn, "a column named \"column\" clashes with the label column; rename it first") }
  let cols = names.map(n => floats(fn, n, t.cols.at(n)))
  // the matrix is symmetric: compute each pair once
  let k = names.len()
  let m = range(k).map(_ => range(k).map(_ => none))
  for i in range(k) {
    for j in range(i, k) {
      let v = f(cols.at(i), cols.at(j), i == j)
      m.at(i).at(j) = v
      m.at(j).at(i) = v
    }
  }
  let out = (column: names) + names.zip(m).to-dict()
  let result = build(fn, out, names.len())
  for n in names { result.schema.insert(n, float) }
  result
}

// Average ranks (1 for the smallest, ties sharing the mean of their ranks).
// (Sorted as (value, row) pairs: a sort key closure would capture, and hash, the column.)
#let average-ranks(xs) = {
  let pairs = ()
  for (i, x) in xs.enumerate() { pairs.push((x, i)) }
  // runs of equal values, smallest first
  let (runs, prev) = ((), none)
  for (k, (x, i)) in pairs.sorted().enumerate() {
    if k > 0 and x == prev { runs.last().push(i) } else { runs.push((i,)) }
    prev = x
  }
  let out = (0.0,) * xs.len()
  let pos = 0
  for run in runs {
    for i in run { out.at(i) = pos + (run.len() + 1) / 2 }
    pos += run.len()
  }
  out
}

/// Correlations between number columns (all of them by default), as a frame with a
/// `column` column and one column per variable. Each pair uses the rows where both values
/// are present; `none` when there are fewer than two or a column doesn't vary.
/// - method: "pearson" (default, linear) or "spearman" (Pearson's on the values' ranks,
///   for any steadily rising or falling relation).
#let corr = verb("corr", (t, ..names, method: "pearson") => {
  no-named("corr", names)
  if method not in ("pearson", "spearman") { fail("corr", "method must be \"pearson\" or \"spearman\", found " + repr(method)) }
  pair-matrix("corr", t, names, (x, y, same) => {
    let v = if method == "pearson" { pearson(x, y) } else {
      let (a, b) = ((), ())
      for (u, w) in x.zip(y) { if u != none and w != none { a.push(u); b.push(w) } }
      pearson(average-ranks(a), average-ranks(b))
    }
    if same and v != none { 1.0 } else { v }
  })
})

/// Sample covariances (n − 1) between number columns (all of them by default), laid out
/// as `corr`. Each pair uses the rows where both values are present; `none` when there are
/// fewer than two.
#let cov = verb("cov", (t, ..names) => {
  no-named("cov", names)
  pair-matrix("cov", t, names, (x, y, same) => covariance(x, y))
})

// Mean, sample variance and count of present floats.
// `group` (or none) names the group in errors.
#let sample-of(fn, col, group, values) = {
  let p = present(floats(fn, col, values))
  if p.len() < 2 { fail(fn, "needs at least two values in " + repr(col) + if group != none { " of group " + repr(group) } else { "" }) }
  let v = variance-of(p)
  if v != v or v == float.inf { fail(fn, "values are too large to compare (their squares overflow)") }
  (m: mean-of(p), v: v, n: p.len())
}

#let expect-level(fn, level) = if type(level) not in numeric or not (level > 0 and level < 1) { fail(fn, "level must be a number between 0 and 1, e.g. 0.95") }

// A t statistic, its p-value and a confidence interval, from an estimate's distance `est`
// from `mu` and its standard error.
#let t-result(est, se, df, mu, level) = {
  let stat = if se == 0 { none } else { est / se }
  let half = if se == 0 { 0.0 } else { t-quantile(1 - level, df) * se }
  let center = est + mu // the mean, or the difference of means
  (
    statistic: stat,
    df: df,
    p-value: if stat == none { none } else { t-p-value(stat, df) },
    estimate: center,
    ci-low: center - half,
    ci-high: center + half,
  )
}

// The standard error and degrees of freedom of the difference of two samples' means, without
// assuming equal variances (Welch).
#let welch(a, b) = {
  let (qa, qb) = (a.v / a.n, b.v / b.n)
  let q = qa + qb
  // from each one's share of q, as squares of q itself could overflow or vanish
  let df = if q == 0 { a.n + b.n - 2 } else { 1 / (calc.pow(qa / q, 2) / (a.n - 1) + calc.pow(qb / q, 2) / (b.n - 1)) }
  (calc.sqrt(q), df)
}

/// Student's t-test of a number column's mean, as a dictionary with `statistic`, `df`,
/// `p-value` (two-sided), `estimate` and a confidence interval `ci-low`, `ci-high` at `level`.
/// `statistic` and `p-value` are `none` when the values have no spread.
/// - Without `by`, against `mu` (default 0): `estimate` is the mean. For paired values,
///   test their differences: `t-test(mutate(t, d: "after - before"), "d")`.
/// - With `by`, a column with exactly two groups (rows with a missing group are left out):
///   `estimate` is the first group's mean minus the second's, in `group-by`'s order, tested
///   against a difference of `mu`, and `groups` names them. Welch's test by default;
///   `equal-var: true` for Student's pooled one.
#let t-test(t, col, by: none, mu: 0, equal-var: false, level: 0.95) = {
  expect-frame("t-test", t)
  expect-columns("t-test", t, (col,))
  expect-numeric("t-test", t, (col,))
  if type(mu) not in numeric or mu != mu { fail("t-test", "mu must be a number") }
  if type(equal-var) != bool { fail("t-test", "equal-var must be true or false") }
  expect-level("t-test", level)
  let (est, se, df, groups) = if by == none {
    let (m, v, n) = sample-of("t-test", col, none, t.cols.at(col))
    (m - mu, calc.sqrt(v / n), n - 1, none)
  } else {
    if type(by) != str { fail("t-test", "by must name one column, e.g. by: \"group\"") }
    expect-columns("t-test", t, (by,))
    let parts = split(t, by).filter(((k, f)) => k != none)
    if parts.len() != 2 { fail("t-test", "by needs exactly two groups, but " + repr(by) + " has " + str(parts.len())) }
    let ((k1, f1), (k2, f2)) = parts
    let a = sample-of("t-test", col, k1, f1.cols.at(col))
    let b = sample-of("t-test", col, k2, f2.cols.at(col))
    let (se, df) = if equal-var {
      let df = a.n + b.n - 2
      // divided before adding, so the sum can't overflow
      let pooled = (a.n - 1) / df * a.v + (b.n - 1) / df * b.v
      (calc.sqrt(pooled * (1 / a.n + 1 / b.n)), df)
    } else { welch(a, b) }
    (a.m - b.m - mu, se, df, (k1, k2))
  }
  let out = t-result(est, se, df, mu, level)
  if groups != none { out.insert("groups", groups) }
  out
}

/// One-way analysis of variance: whether a number column's mean differs between the groups
/// of `by` (rows with a missing group or value are left out), as a dictionary with
/// `statistic` (F), `df-between`, `df-within`, `p-value` and `groups`, as SciPy's `f_oneway`
/// and R's `aov`. Needs at least two groups and more values than groups. When no group has
/// any spread, `statistic` is infinite and `p-value` 0 if the means differ, else both `none`.
#let anova(t, col, by: none) = {
  expect-frame("anova", t)
  expect-columns("anova", t, (col,))
  expect-numeric("anova", t, (col,))
  if type(by) != str { fail("anova", "by must name the column whose groups are compared, e.g. by: \"region\"") }
  expect-columns("anova", t, (by,))
  let groups = ()
  for (k, f) in split(t, by) {
    if k == none { continue }
    let p = present(floats("anova", col, f.cols.at(col)))
    if p.len() > 0 { groups.push((k, p)) }
  }
  let n = groups.map(((_, p)) => p.len()).sum(default: 0)
  let kn = groups.len()
  if kn < 2 { fail("anova", "needs at least two groups with values in " + repr(col) + ", but " + repr(by) + " has " + str(kn)) }
  if n <= kn { fail("anova", "needs more values than groups (" + str(n) + " values in " + str(kn) + " groups)") }
  let grand = groups.map(((_, p)) => p.sum()).sum() / n
  let (between, within) = (0.0, 0.0)
  for (_, p) in groups {
    let m = p.sum() / p.len()
    between += p.len() * (m - grand) * (m - grand)
    // equal values have no spread, even when rounding in their mean says otherwise
    if calc.min(..p) != calc.max(..p) { for v in p { within += (v - m) * (v - m) } }
  }
  if between == float.inf or within == float.inf or between != between { fail("anova", "values are too large to compare (their squares overflow)") }
  let (d1, d2) = (kn - 1, n - kn)
  // no spread within groups: infinitely clear if the means differ (as SciPy), else no answer
  let stat = if within > 0 { (between / d1) / (within / d2) } else if between > 0 { float.inf } else { none }
  (
    statistic: stat,
    df-between: d1,
    df-within: d2,
    p-value: if stat == none { none } else { f-p-value(stat, d1, d2) },
    groups: groups.map(((k, _)) => k),
  )
}

/// Which groups of `by` differ in a number column's mean, e.g. after an `anova`: a t-test of
/// every pair, as a frame with columns `group-1`, `group-2`, `estimate` (the first group's
/// mean minus the second's), `ci-low`, `ci-high`, `statistic`, `df` and `p-value`. Rows with a
/// missing group or value are left out, and so are groups with no values; the others need two.
/// - adjust: how p-values allow for the number of comparisons: `"holm"` (the default),
///   `"bonferroni"` (stricter), or `none`. Unless it is `none`, the intervals are
///   Bonferroni's, which hold together at `level`.
/// - equal-var: `false` for Welch's tests, `true` to pool the variance of all the groups, as
///   `anova` does.
#let pairwise(t, col, by: none, adjust: "holm", equal-var: false, level: 0.95) = {
  expect-frame("pairwise", t)
  expect-columns("pairwise", t, (col,))
  expect-numeric("pairwise", t, (col,))
  if type(by) != str { fail("pairwise", "by must name the column whose groups are compared, e.g. by: \"region\"") }
  expect-columns("pairwise", t, (by,))
  if adjust not in ("holm", "bonferroni", none) { fail("pairwise", "adjust must be \"holm\", \"bonferroni\" or none, found " + repr(adjust)) }
  if type(equal-var) != bool { fail("pairwise", "equal-var must be true or false") }
  expect-level("pairwise", level)
  let groups = split(t, by).filter(((k, f)) => k != none and not all-missing(f.cols.at(col)))
    .map(((k, f)) => (k, sample-of("pairwise", col, k, f.cols.at(col))))
  let kn = groups.len()
  if kn < 2 { fail("pairwise", "needs at least two groups with values in " + repr(col) + ", but " + repr(by) + " has " + str(kn)) }
  let within = groups.map(((_, s)) => s.n - 1).sum()
  let pooled = groups.map(((_, s)) => (s.n - 1) / within * s.v).sum()
  let m = calc.quo(kn * (kn - 1), 2)
  let ci-level = if adjust == none { level } else { 1 - (1 - level) / m }

  let cols = (group-1: (), group-2: (), estimate: (), ci-low: (), ci-high: (), statistic: (), df: (), p-value: ())
  for (i, (k1, a)) in groups.enumerate() {
    for (k2, b) in groups.slice(i + 1) {
      let (se, df) = if equal-var { (calc.sqrt(pooled * (1 / a.n + 1 / b.n)), within) } else { welch(a, b) }
      let row = (group-1: k1, group-2: k2) + t-result(a.m - b.m, se, float(df), 0, ci-level)
      for c in cols.keys() { cols.at(c).push(row.at(c)) }
    }
  }
  if adjust == "bonferroni" { cols.p-value = cols.p-value.map(p => if p == none { p } else { calc.min(1.0, m * p) }) }
  if adjust == "holm" {
    // the smallest p-value times m, the next times m − 1, …, never below the one before
    let most = 0.0
    let order = cols.p-value.enumerate().filter(((_, p)) => p != none).sorted(key: ((_, p)) => p)
    for (rank, (i, p)) in order.enumerate() {
      most = calc.max(most, calc.min(1.0, (m - rank) * p))
      cols.p-value.at(i) = most
    }
  }
  let out = build("pairwise", cols, m)
  for c in ("estimate", "ci-low", "ci-high", "statistic", "df", "p-value") { out.schema.insert(c, float) }
  if by in t.levels { for c in ("group-1", "group-2") { out.levels.insert(c, t.levels.at(by)) } }
  out
}

/// Whether two number columns are correlated, over the rows where both are present, as a
/// dictionary with `estimate` (the correlation), `statistic` (t), `df` (n − 2), `p-value`
/// (two-sided) and `n`, as SciPy's `pearsonr` and `spearmanr`. For Pearson's correlation it
/// also gives a confidence interval `ci-low`, `ci-high` at `level` (Fisher's z; needs four
/// rows); `method: "spearman"` correlates ranks. `estimate`, `statistic` and `p-value` are
/// `none` when either column is constant.
#let corr-test(t, x, y, method: "pearson", level: 0.95) = {
  expect-frame("corr-test", t)
  expect-columns("corr-test", t, (x, y))
  expect-numeric("corr-test", t, (x, y))
  if method not in ("pearson", "spearman") { fail("corr-test", "method must be \"pearson\" or \"spearman\", found " + repr(method)) }
  expect-level("corr-test", level)
  let (a, b) = ((), ())
  for (u, v) in floats("corr-test", x, t.cols.at(x)).zip(floats("corr-test", y, t.cols.at(y))) {
    if u != none and v != none { a.push(u); b.push(v) }
  }
  let n = a.len()
  if n < 3 { fail("corr-test", "needs at least three rows where " + repr(x) + " and " + repr(y) + " are both present, found " + str(n)) }
  let r = if method == "pearson" { pearson(a, b, fn: "corr-test") } else { pearson(average-ranks(a), average-ranks(b), fn: "corr-test") }
  let df = n - 2
  let stat = if r == none { none } else if calc.abs(r) == 1 { r * float.inf } else { r * calc.sqrt(df / (1 - r * r)) }
  let out = (estimate: r, statistic: stat, df: df, p-value: if stat == none { none } else { t-p-value(stat, df) }, n: n)
  if method == "pearson" {
    let (lo, hi) = if r == none or n < 4 { (none, none) } else if calc.abs(r) == 1 { (r, r) } else {
      let z = calc.ln((1 + r) / (1 - r)) / 2
      let h = z-quantile(1 - level) / calc.sqrt(n - 3)
      let th(v) = { let e = calc.exp(2 * v); (e - 1) / (e + 1) }
      (th(z - h), th(z + h))
    }
    out.insert("ci-low", lo)
    out.insert("ci-high", hi)
  }
  out
}

/// Pearson's chi-square test of whether two columns are independent, from the counts of
/// their combinations (rows with a missing value in either are left out), as a dictionary
/// with `statistic`, `df` and `p-value`. A 2 × 2 table gets Yates' continuity correction, as
/// in SciPy and R, unless `correction: false`.
#let chisq-test(t, row, col, correction: true) = {
  expect-frame("chisq-test", t)
  expect-columns("chisq-test", t, (row, col))
  if row == col { fail("chisq-test", "give two different columns") }
  if type(correction) != bool { fail("chisq-test", "correction must be true or false") }
  let (counts, rs, cs, n) = ((:), (:), (:), 0)
  for ((v, w), (a, b)) in array.zip(t.cols.at(row), t.cols.at(col)).zip(array.zip(key-ids(t, (row,)), key-ids(t, (col,)))) {
    if v == none or w == none { continue }
    let k = a + "\u{0}" + b
    counts.insert(k, counts.at(k, default: 0) + 1)
    rs.insert(a, rs.at(a, default: 0) + 1)
    cs.insert(b, cs.at(b, default: 0) + 1)
    n += 1
  }
  if rs.len() < 2 or cs.len() < 2 { fail("chisq-test", "each column needs at least two different values") }
  let df = (rs.len() - 1) * (cs.len() - 1)
  let stat = 0.0
  for (a, ra) in rs {
    for (b, cb) in cs {
      let e = ra * cb / n
      let d = counts.at(a + "\u{0}" + b, default: 0) - e
      if correction and df == 1 { d = calc.max(0, calc.abs(d) - 0.5) }
      stat += d * d / e
    }
  }
  (statistic: stat, df: df, p-value: chisq-p-value(stat, df))
}

// Solves the symmetric positive semi-definite system `a x = b` by Gauss-Jordan
// elimination; returns the solution and the inverse of `a`, or none if `a` is
// singular. No row swaps are needed for such matrices, so each pivot can be checked
// against its own diagonal entry: a tiny ratio means that predictor is almost
// entirely explained by the ones before it.
#let solve(a, b) = {
  let k = a.len()
  let m = range(k).map(i => a.at(i) + range(k).map(j => if i == j { 1.0 } else { 0.0 }) + (b.at(i),))
  for c in range(k) {
    let pivot = m.at(c).at(c)
    if pivot <= 1e-12 * a.at(c).at(c) or a.at(c).at(c) <= 0 { return none }
    m.at(c) = m.at(c).map(v => v / pivot)
    for i in range(k) {
      if i == c { continue }
      let f = m.at(i).at(c)
      if f != 0 { m.at(i) = m.at(i).zip(m.at(c)).map(((u, v)) => u - f * v) }
    }
  }
  (x: m.map(row => row.last()), inverse: m.map(row => row.slice(k, 2 * k)))
}

/// Ordinary least squares: `ols(t, "y", "x1", "x2")` fits y = intercept + b1 x1 + b2 x2
/// on the rows where every value is present. A text or boolean predictor stands for its
/// categories: each but the first (in `group-by`'s order, so `levels` choose it) gets a term
/// named like `feed: Compost`, its difference from the first. Without an intercept the first
/// such predictor gets a term for every category, as in R. Returns a dictionary:
/// - coef: the estimates by name, e.g. `fit.coef.x1`, `fit.coef.at("feed: Compost")` (and
///   `fit.coef.intercept`);
/// - summary: a frame with columns term, estimate, std-error, t-value, p-value
///   (two-sided, from Student's t with n − k degrees of freedom), and ci-low and ci-high (a
///   confidence interval at `level`);
/// - r2, adj-r2: the (adjusted) coefficient of determination (`none` for a constant y
///   when there is an intercept, or a y of all zeros without one);
///   without an intercept they use the uncentred total sum of squares, as R does;
/// - sigma: the residual standard error; n: the rows used.
#let ols(t, y, ..xs, intercept: true, level: 0.95) = {
  expect-frame("ols", t)
  no-named("ols", xs)
  let xs = xs.pos()
  if type(intercept) != bool { fail("ols", "intercept must be true or false") }
  expect-level("ols", level)
  if xs.len() == 0 { fail("ols", "name at least one predictor column, e.g. ols(t, \"y\", \"x\")") }
  expect-columns("ols", t, (y,) + xs)
  if y in xs { fail("ols", "a column is listed twice") }
  expect-unique("ols", xs)
  expect-numeric("ols", t, (y,))
  let is-cat = xs.map(n => t.schema.at(n) in (str, bool) and not all-missing(t.cols.at(n)))
  for (n, cat) in xs.zip(is-cat) {
    if not cat and t.schema.at(n) not in numeric and not all-missing(t.cols.at(n)) { fail("ols", "predictor " + repr(n) + " has type " + repr(t.schema.at(n)) + ", but a number, text or boolean column is needed") }
  }
  if "intercept" in xs and intercept { fail("ols", "a predictor named \"intercept\" clashes with the intercept term") }

  // the complete rows, column by column (loops, not per-row closures: see CONTRIBUTING.md)
  let ycol = floats("ols", y, t.cols.at(y))
  let xcols = xs.zip(is-cat).map(((n, cat)) => if cat { t.cols.at(n) } else { floats("ols", n, t.cols.at(n)) })
  let keep = ()
  for (i, row) in array.zip(ycol, ..xcols).enumerate() { if none not in row { keep.push(i) } }
  let gather(c) = { let o = (); for i in keep { o.push(c.at(i)) }; o }
  let (yv, xv) = (gather(ycol), xcols.map(gather))
  let n = keep.len()
  // the categories of each text or boolean predictor that get a term (none for a number)
  let cats = ()
  let every = not intercept // whether the next one gets a term for its first category too
  for (j, name) in xs.enumerate() {
    if not is-cat.at(j) { cats.push(none); continue }
    let seen = xv.at(j).dedup()
    let all = if name in t.levels { t.levels.at(name).filter(l => l in seen) } else { seen.sorted() }
    if all.len() == 1 and not every { fail("ols", "predictor " + repr(name) + " has only the value " + repr(all.first()) + " in the rows used, so there is nothing to compare") }
    cats.push(if every { all } else { all.slice(calc.min(1, all.len())) })
    every = false
  }
  let p = cats.map(c => if c == none { 1 } else { c.len() }).sum()
  let k = p + if intercept { 1 } else { 0 }
  if n <= k { fail("ols", "needs more complete rows (" + str(n) + ") than terms (" + str(k) + ")") }
  // checked exactly, for the same reason as in `pearson`
  let constant(vs) = calc.min(..vs) == calc.max(..vs)
  if intercept {
    for (j, name) in xs.enumerate() {
      if not is-cat.at(j) and constant(xv.at(j)) { fail("ols", "predictor " + repr(name) + " is constant, so it can't be told apart from the intercept") }
    }
  }
  let y-constant = constant(yv)
  // one column of numbers per term: a category's is 1 in its rows and 0 elsewhere
  let terms = ()
  let columns = ()
  for (name, (c, v)) in xs.zip(cats.zip(xv)) {
    if c == none { terms.push(name); columns.push(v); continue }
    for k in c {
      terms.push(name + ": " + label-of(k))
      columns.push(v.map(u => if u == k { 1.0 } else { 0.0 }))
    }
  }
  xv = columns
  expect-unique("ols", terms, what: "a term")

  // With an intercept, centre y and the predictors first: the same fit, but far
  // better conditioned when values sit far from zero (years, timestamps).
  let ybar = if intercept { mean-of(yv) } else { 0.0 }
  let xbar = xv.map(c => if intercept { mean-of(c) } else { 0.0 })
  let centre(c, m) = { let o = (); for v in c { o.push(v - m) }; o }
  let dot(a, b) = { let s = 0.0; for (u, v) in a.zip(b) { s += u * v }; s }
  let dy = centre(yv, ybar)
  let dx = xv.zip(xbar).map(((c, m)) => centre(c, m))
  // symmetric, so only one half is worked out
  // shortcut: rows × terms² steps, seconds from about 100 categories; count per category if that matters
  let half = dx.enumerate().map(((i, a)) => dx.slice(0, i + 1).map(b => dot(a, b)))
  let xtx = range(p).map(i => range(p).map(j => if j <= i { half.at(i).at(j) } else { half.at(j).at(i) }))
  let xty = dx.map(c => dot(c, dy))
  if range(p).any(j => xtx.at(j).at(j) == float.inf) { fail("ols", "values are too large to fit (their squares overflow)") }
  let sol = solve(xtx, xty)
  if sol == none { fail("ols", "the predictors are collinear (or one is constant), so the fit is not unique") }
  let beta = sol.x
  let b0 = ybar - beta.zip(xbar).map(((b, m)) => b * m).sum()

  let rss = 0.0
  for (i, yi) in yv.enumerate() {
    let fit = 0.0
    for j in range(p) { fit += xv.at(j).at(i) * beta.at(j) }
    let e = yi - b0 - fit
    rss += e * e
  }
  let tss = dot(dy, dy)
  if (rss, tss).any(v => v != v or v == float.inf) { fail("ols", "values are too large to fit (their squares overflow)") }
  let sigma2 = rss / (n - k)
  let se = range(p).map(j => calc.sqrt(calc.max(0.0, sigma2 * sol.inverse.at(j).at(j))))
  let est = beta
  if intercept {
    // var(b0) = σ²(1/n + x̄ᵀ S⁻¹ x̄)
    let q = range(p).map(a => range(p).map(b => xbar.at(a) * sol.inverse.at(a).at(b) * xbar.at(b)).sum()).sum()
    terms = ("intercept",) + terms
    est = (b0,) + beta
    se = (calc.sqrt(calc.max(0.0, sigma2 * (1 / n + q))),) + se
  }
  let r2 = if tss > 0 and not (intercept and y-constant) { 1 - rss / tss } else { none }
  let dof = if intercept { n - 1 } else { n }
  let tv = est.zip(se).map(((b, s)) => if s > 0 { b / s } else { none })
  let q = t-quantile(1 - level, n - k)
  let summary = build("ols", (
    term: terms,
    estimate: est,
    std-error: se,
    t-value: tv,
    p-value: tv.map(v => if v == none { none } else { t-p-value(v, n - k) }),
    ci-low: est.zip(se).map(((b, s)) => b - q * s),
    ci-high: est.zip(se).map(((b, s)) => b + q * s),
  ), k)
  for c in ("estimate", "std-error", "t-value", "p-value", "ci-low", "ci-high") { summary.schema.insert(c, float) }
  (
    coef: terms.zip(est).to-dict(),
    summary: summary,
    r2: r2,
    adj-r2: if r2 == none { none } else { 1 - (1 - r2) * dof / (n - k) },
    sigma: calc.sqrt(sigma2),
    n: n,
  )
}

/// Histogram counts of a number column, as a frame with columns start, end and count.
/// - bins: a number of equal-width bins between the smallest and largest value
///   (default 10; a constant column gets bins over value ± 0.5, as in NumPy, wider
///   for very large values), or an
///   ascending array of bin edges. Bins include their start; the last also includes
///   its end. Values outside the edges and missing values are not counted.
/// Plot with Lilaq: `lq.bar(..bb.col(h, ("start", "count")), align: left, width: w)`,
/// where `w` is the bin width.
#let hist = verb("hist", (t, ..args, bins: 10) => {
  no-named("hist", args)
  if args.pos().len() != 1 { fail("hist", "name one column, e.g. hist(t, \"price\")") }
  let name = args.pos().first()
  expect-columns("hist", t, (name,))
  expect-numeric("hist", t, (name,))
  let vals = present(floats("hist", name, t.cols.at(name)))
  let edges = if type(bins) == int {
    if bins < 1 { fail("hist", "bins must be at least 1") }
    if vals.len() == 0 { () } else {
      let (lo, hi) = (calc.min(..vals), calc.max(..vals))
      // ± 0.5, unless that vanishes in rounding (huge values): then relative to the magnitude
      if lo == hi {
        let half = if lo - 0.5 == lo or hi + 0.5 == hi { calc.abs(lo) * 1e-9 } else { 0.5 }
        // kept finite at the float limit, where the widening would overflow
        (lo, hi) = (calc.max(lo - half, -1.7976931348623157e308), calc.min(hi + half, 1.7976931348623157e308))
      }
      let width = hi - lo
      range(bins + 1).map(i => if i == bins { hi }
        else if width != float.inf { i * (width / bins) + lo } // as NumPy's linspace, so counts match
        else { lo * (1 - i / bins) + hi * (i / bins) }) // the range overflows near the float limit
    }
  } else if type(bins) == array {
    if bins.len() < 2 or bins.any(e => type(e) not in numeric or e != e or calc.abs(e) == float.inf) {
      fail("hist", "bins must be a number or an array of at least two finite numbers")
    }
    for i in range(1, bins.len()) { if bins.at(i) <= bins.at(i - 1) { fail("hist", "bin edges must be strictly increasing") } }
    bins.map(float)
  } else { fail("hist", "bins must be a whole number of bins or an array of edges, found " + repr(bins)) }

  let nb = calc.max(0, edges.len() - 1)
  let counts = range(nb).map(_ => 0)
  for v in vals {
    if nb == 0 or v < edges.first() or v > edges.last() { continue }
    // binary search for the last edge <= v; the top edge belongs to the last bin
    let (lo, hi) = (0, nb)
    while hi - lo > 1 {
      let mid = calc.quo(lo + hi, 2)
      if edges.at(mid) <= v { lo = mid } else { hi = mid }
    }
    counts.at(lo) += 1
  }
  make((start: float, end: float, count: int), (start: edges.slice(0, nb), end: edges.slice(calc.min(1, edges.len())), count: counts), nb)
})

// Box statistics of a sorted, non-empty array, with Lilaq's key names. Whiskers
// never end inside the box (Tukey's definition, as matplotlib and Lilaq draw it).
#let box-of(s, whisker) = {
  let (q1, q3) = (quantile-sorted(s, 0.25), quantile-sorted(s, 0.75))
  // whisker 0 reaches 0 and whisker ∞ reaches everything, even when the box's width is
  // ∞ or 0 (0 × ∞ is NaN)
  // (a width that overflows is halved first, so a whisker below 1 still reaches a finite
  // distance; halving otherwise would lose bits for tiny subnormal values)
  let w = q3 - q1
  let reach = if whisker == 0 { 0.0 } else if whisker == float.inf { float.inf }
    else if w == float.inf { whisker * (q3 / 2 - q1 / 2) * 2 } else { whisker * w }
  let (lo, hi) = (q1 - reach, q3 + reach)
  // one loop, not filters: a closure call per value costs memory (see CONTRIBUTING)
  let (inside, outliers) = ((), ())
  for v in s { if v < lo or v > hi { outliers.push(v) } else { inside.push(v) } }
  (
    median: quantile-sorted(s, 0.5),
    q1: q1,
    q3: q3,
    whisker-low: calc.min(q1, inside.at(0, default: q1)),
    whisker-high: calc.max(q3, inside.at(-1, default: q3)),
    mean: mean-of(s),
    outliers: outliers,
  )
}

/// Box-plot statistics of a number column (type-7 quartiles; whiskers reach the
/// furthest values within `whisker` × IQR of the box), in the form `lq.boxplot` accepts.
/// Without `by`, returns one dictionary: `lq.boxplot(bb.box-stats(t, "price"))`.
/// With `by`, returns a dictionary of group label to statistics, sorted by group when
/// the groups can be sorted (otherwise in first-seen order):
/// `let b = bb.box-stats(t, "price", by: "region")`, then `lq.boxplot(..b.values())`.
/// Rows with a missing group or value are left out, so groups without values don't appear.
#let box-stats(t, name, by: none, whisker: 1.5) = {
  expect-frame("box-stats", t)
  expect-columns("box-stats", t, (name,))
  expect-numeric("box-stats", t, (name,))
  if type(whisker) not in numeric or whisker != whisker or whisker < 0 { fail("box-stats", "whisker must be a non-negative number") }
  let col = floats("box-stats", name, t.cols.at(name))
  let no-values() = fail("box-stats", "column " + repr(name) + " has no values")
  if by == none {
    let s = present(col).sorted()
    if s.len() == 0 { no-values() }
    return box-of(s, whisker)
  }
  expect-columns("box-stats", t, (by,))
  // group the values by key in one pass, then label groups in sorted key order
  let groups = (:)
  let keys = (:)
  for (k, v, id) in array.zip(t.cols.at(by), col, key-ids(t, (by,))) {
    if k == none or v == none { continue }
    if id in groups { groups.at(id).push(v) } else { groups.insert(id, (v,)); keys.insert(id, k) }
  }
  if groups.len() == 0 { no-values() }
  let ids = groups.keys()
  if keys.values().all(k => type(k) in sortable) { ids = ids.sorted(key: id => keys.at(id)) }
  let out = (:)
  for id in ids {
    let l = label-of(keys.at(id))
    if l in out { fail("box-stats", "two groups would both be labelled " + repr(l)) }
    out.insert(l, box-of(groups.at(id).sorted(), whisker))
  }
  out
}
