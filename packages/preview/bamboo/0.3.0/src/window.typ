// Column operations for `mutate`: each sees a whole column (one group at a time with
// `by:`), in row order, and gives one value per row.
#import "frame.typ": fail, type-name, check-col-arg, numeric, sortable, label-of, int-lo, int-hi
#import "agg.typ": is-agg, agg-args, quantile-sorted, present, variance-of

#let op-tag = "bamboo-column-op/1"

// `compute` maps a group's values, in row order, to one result each. `needs` and
// `gives` are as for aggregations (see agg.typ). `fn` names the operation in type errors,
// `name` (default `fn`) everywhere else. `levels` orders the result's values (see `levels`).
// `multi` and `rows` are as for `make-agg`: an array of names, or none for row numbers.
#let make-op(fn, col, compute, needs: none, gives: none, name: none, levels: none, multi: false, rows: false) = {
  if not multi { check-col-arg(fn, col) }
  if multi { for c in col { if type(c) != str { fail(fn, "the column names must be strings, found " + type-name(c)) } } }
  else if type(col) != str and not (rows and col == none) { fail(fn, "the column name must be a string, found " + type-name(col)) }
  (__bamboo-op: op-tag, fn: fn, name: if name == none { fn } else { name }, col: col, compute: compute, needs: needs, gives: gives, levels: levels)
}

#let is-op(x) = type(x) == dictionary and x.at("__bamboo-op", default: none) == op-tag

// A column name and an optional row count (default 1), e.g. lag("x") or lag("x", 2).
#let col-and-n(fn, args) = {
  let pos = args.pos()
  for x in pos { check-col-arg(fn, x) }
  if args.named().len() > 0 or pos.len() not in (1, 2) {
    fail(fn, "expected a column name and optionally a row count, e.g. " + fn + "(\"x\") or " + fn + "(\"x\", 2)")
  }
  let n = pos.at(1, default: 1)
  if type(n) != int or n < 1 { fail(fn, "the row count must be a positive integer, found " + repr(n)) }
  (pos.first(), n)
}

// The values `n` rows earlier, none for the first `n` rows.
#let lag-of(vs, n) = (none,) * calc.min(n, vs.len()) + vs.slice(0, calc.max(0, vs.len() - n))

/// Running total; a missing value gives `none`, and the total carries on past it. Once
/// infinities cancel (∞ + −∞), the total has no value, so the rest are `none`.
#let cumsum(..args) = {
  let (col,) = agg-args("cumsum", args, "col")
  make-op("cumsum", col, vs => {
    let (s, out) = (none, ())
    for v in vs {
      if v == none { out.push(none); continue }
      if s != none and type(v) == int and ((v > 0 and s > int-hi - v) or (v < 0 and s < int-lo - v)) {
        fail("cumsum", "the running total of " + repr(col) + " is too large for an integer; convert the column to float first")
      }
      s = if s == none { v } else { s + v }
      out.push(if s != s { none } else { s })
    }
    out
  }, needs: numeric, gives: "same")
}

/// The value `n` rows earlier (default 1); `none` for the first `n` rows.
#let lag(..args) = {
  let (col, n) = col-and-n("lag", args)
  make-op("lag", col, vs => lag-of(vs, n), gives: "same")
}

/// The value `n` rows later (default 1); `none` for the last `n` rows.
#let lead(..args) = {
  let (col, n) = col-and-n("lead", args)
  make-op("lead", col, vs => vs.slice(calc.min(n, vs.len())) + (none,) * calc.min(n, vs.len()), gives: "same")
}

/// The value minus the one `n` rows earlier (default 1).
#let diff(..args) = {
  let (col, n) = col-and-n("diff", args)
  make-op("diff", col, vs => {
    let out = ()
    for (v, p) in vs.zip(lag-of(vs, n)) {
      if v == none or p == none { out.push(none); continue }
      if type(v) == int and ((p < 0 and v > int-hi + p) or (p > 0 and v < int-lo + p)) {
        fail("diff", "a difference in " + repr(col) + " is too large for an integer; convert the column to float first")
      }
      let d = v - p
      out.push(if d != d { none } else { d }) // ∞ − ∞ has no value
    }
    out
  }, needs: numeric, gives: "same")
}

/// The relative change from the value `n` rows earlier (default 1): 0.1 for a rise of 10%.
/// `none` when the earlier value is 0.
#let pct-change(..args) = {
  let (col, n) = col-and-n("pct-change", args)
  make-op("pct-change", col, vs => {
    let out = ()
    for (v, p) in vs.zip(lag-of(vs, n)) {
      // v / p − 1, as pandas computes it (but none from 0, where pandas gives infinity)
      let r = if v == none or p == none or p == 0 { none } else { float(v) / p - 1 }
      out.push(if r != r { none } else { r })
    }
    out
  }, needs: numeric, gives: float)
}

/// Each value's rank, 1 for the smallest (largest with `desc: true`); missing values get `none`.
/// Ties: "average" (default, a float), "min", "max", "dense" (no gaps) or "first" (row order).
#let rank(..args, desc: false, method: "average") = {
  let (col,) = agg-args("rank", args, "col")
  if type(desc) != bool { fail("rank", "desc must be true or false") }
  let methods = ("average", "min", "max", "dense", "first")
  if method not in methods { fail("rank", "method must be " + methods.map(repr).join(", ", last: " or ") + ", found " + repr(method)) }
  make-op("rank", col, vs => {
    let pairs = ()
    for (i, v) in vs.enumerate() { if v != none { pairs.push((v, i)) } }
    // runs of equal values, smallest first; each run's rows in row order
    let (runs, prev) = ((), none)
    for (k, (v, i)) in pairs.sorted().enumerate() {
      if k > 0 and v == prev { runs.last().push(i) } else { runs.push((i,)) }
      prev = v
    }
    if desc { runs = runs.rev() }
    let out = (none,) * vs.len()
    let pos = 0
    for (d, run) in runs.enumerate() {
      for (j, i) in run.enumerate() {
        out.at(i) = if method == "average" { pos + (run.len() + 1) / 2 } else if method == "min" { pos + 1 }
          else if method == "max" { pos + run.len() } else if method == "dense" { d + 1 } else { pos + j + 1 }
      }
      pos += run.len()
    }
    out
  }, needs: sortable, gives: if method == "average" { float } else { int })
}

/// An aggregation over a moving window of `n` rows, ending at each row:
/// `rolling(mean("price"), 3)`. The first `n − 1` rows get `none`. The aggregation skips
/// missing values as in `group-by` (so `sum` of a window with none gives 0). Time grows
/// with rows × window size.
#let rolling(..args) = {
  let pos = args.pos()
  if args.named().len() > 0 or pos.len() != 2 or not is-agg(pos.first()) {
    fail("rolling", "expected an aggregation and a window size, e.g. rolling(bb.mean(\"x\"), 3)" + if type(pos.at(0, default: none)) == function { "; call the aggregation: mean(\"x\"), not mean" } else { "" })
  }
  let (a, n) = pos
  if a.col == none { fail("rolling", "the aggregation must name a column, e.g. count(\"x\")") }
  if type(n) != int or n < 1 { fail("rolling", "the window size must be a positive integer") }
  make-op(a.fn, a.col, vs => {
    let out = ()
    for i in range(vs.len()) { out.push(if i + 1 < n { none } else { (a.reduce)(vs.slice(i + 1 - n, i + 1)) }) }
    out
  }, needs: a.needs, gives: a.gives, name: "rolling", multi: a.multi)
}

/// Fills each missing value with the last present value before it.
#let fill-forward(..args) = {
  let (col,) = agg-args("fill-forward", args, "col")
  make-op("fill-forward", col, vs => {
    let (last, out) = (none, ())
    for v in vs { if v != none { last = v }; out.push(last) }
    out
  }, gives: "same")
}

/// Fills each missing value with the next present value after it.
#let fill-backward(..args) = {
  let (col,) = agg-args("fill-backward", args, "col")
  make-op("fill-backward", col, vs => {
    let (next, out) = (none, ())
    for v in vs.rev() { if v != none { next = v }; out.push(next) }
    out.rev()
  }, gives: "same")
}

/// Puts each number into a bin between ascending `edges`, e.g. `cut("age", (0, 18, 65, float.inf))`.
/// Bins include their start; the last also includes its end (as `hist`). The result is the
/// bin's label, `"[0, 18)"` or one of `labels`; values outside the edges give `none`.
/// The labels become the column's levels, so sorting and grouping keep the bins in order.
#let cut(..args, labels: auto) = {
  let pos = args.pos()
  for x in pos { check-col-arg("cut", x) }
  if args.named().len() > 0 or pos.len() != 2 {
    fail("cut", "expected a column name and an array of bin edges, e.g. cut(\"age\", (0, 18, 65))")
  }
  let (col, edges) = pos
  if type(edges) != array or edges.len() < 2 or edges.any(e => type(e) not in numeric or e != e) {
    fail("cut", "the bin edges must be an array of at least two numbers")
  }
  for i in range(1, edges.len()) { if edges.at(i) <= edges.at(i - 1) { fail("cut", "bin edges must be strictly increasing") } }
  let nb = edges.len() - 1
  let labels = if labels == auto {
    range(nb).map(i => "[" + label-of(edges.at(i)) + ", " + label-of(edges.at(i + 1)) + if i == nb - 1 { "]" } else { ")" })
  } else if type(labels) == array and labels.len() == nb { labels }
  else { fail("cut", "labels must be an array with one label per bin (" + str(nb) + ")") }
  make-op("cut", col, vs => {
    let out = ()
    for v in vs {
      if v == none or v < edges.first() or v > edges.last() { out.push(none); continue }
      // binary search for the last edge <= v; the top edge belongs to the last bin
      let (lo, hi) = (0, nb)
      while hi - lo > 1 {
        let mid = calc.quo(lo + hi, 2)
        if edges.at(mid) <= v { lo = mid } else { hi = mid }
      }
      out.push(labels.at(lo))
    }
    out
  }, needs: numeric, gives: if labels.all(l => type(l) == str) { str } else { none },
    // repeated labels merge bins; levels need one type, so labels that mix types give none
    // (types first: dedup takes 1 and 1.0 for one value)
    levels: { let l = labels.filter(l => l != none); if l.len() > 0 and l.map(type).dedup().len() == 1 { l.dedup() } })
}

// A running min or max: `keep(a, b)` is true when the new value `a` replaces the old `b`.
#let running(fn, col, keep) = make-op(fn, col, vs => {
  let (best, out) = (none, ())
  for v in vs {
    if v == none { out.push(none); continue }
    if best == none or keep(v, best) { best = v }
    out.push(best)
  }
  out
}, needs: sortable, gives: "same")

/// Running minimum; a missing value gives `none`, and the minimum carries on past it.
#let cummin(..args) = running("cummin", agg-args("cummin", args, "col").first(), (a, b) => a < b)

/// Running maximum; a missing value gives `none`, and the maximum carries on past it.
#let cummax(..args) = running("cummax", agg-args("cummax", args, "col").first(), (a, b) => a > b)

/// Running product; a missing value gives `none`, and the product carries on past it.
#let cumprod(..args) = {
  let (col,) = agg-args("cumprod", args, "col")
  make-op("cumprod", col, vs => {
    let (p, out) = (none, ())
    for v in vs {
      if v == none { out.push(none); continue }
      // an int product past 64 bits stops Typst with a raw error; the float product tells
      // when it's far from the limit, and close to it, integer division decides exactly
      if p != none and type(v) == int {
        let f = calc.abs(float(p) * v)
        // times ±1 only −1 · −2^63 overflows; past that, both |p| and |v| are ≥ 2 and below
        // 4.7e18, so negating them is safe
        let over = if f >= 9.3e18 { true } else if f < 9.1e18 or v in (1, -1) or p in (1, -1) {
          (v == -1 and p == int-lo) or (p == -1 and v == int-lo)
        } else {
          let (ap, av) = (if p < 0 { -p } else { p }, if v < 0 { -v } else { v })
          let q = calc.quo(int-hi, av)
          // over the limit, unless the product is exactly int-lo: |p| = q + 1 with remainder av − 1
          ap > q and not ((p < 0) != (v < 0) and ap == q + 1 and calc.rem(int-hi, av) == av - 1)
        }
        if over { fail("cumprod", "the running product of " + repr(col) + " is too large for an integer; convert the column to float first") }
      }
      p = if p == none { v } else { p * v }
      out.push(if p != p { none } else { p }) // 0 × ∞ has no value
    }
    out
  }, needs: numeric, gives: "same")
}

/// Each row's number within its group (with `mutate`'s `by:`), counting from 1 in row order:
/// after sorting by date, `row-number()` is 1 on each customer's first order.
#let row-number(..args) = {
  if args.pos().len() > 0 or args.named().len() > 0 { fail("row-number", "expected no arguments, e.g. n: row-number()") }
  make-op("row-number", none, vs => range(1, vs.len() + 1), gives: int, rows: true)
}

/// Fills missing numbers in a straight line between the present values on either side, by
/// row position. Missing values before the first or after the last present one stay `none`.
/// The result is float.
#let interpolate(..args) = {
  let (col,) = agg-args("interpolate", args, "col")
  make-op("interpolate", col, vs => {
    let out = ()
    for v in vs { out.push(if v == none { none } else { float(v) }) }
    let prev = none
    for i in range(out.len()) {
      if out.at(i) == none { continue }
      if prev != none and i - prev > 1 {
        let (a, b) = (out.at(prev), out.at(i))
        for k in range(prev + 1, i) {
          let r = a + (b - a) * (k - prev) / (i - prev)
          out.at(k) = if r != r { none } else { r } // between infinities there is no value
        }
      }
      prev = i
    }
    out
  }, needs: numeric, gives: float)
}

/// Puts each number into one of `q` bins holding about equally many values (quantile bins),
/// e.g. `qcut("income", 4)` for quartiles: 1 for the lowest quarter up to 4 for the highest.
/// `q` may also be an array of fractions, e.g. `(0, 0.1, 0.5, 0.9, 1)`. Bins hold values above
/// their start up to their end, and the first also its start (as pandas' `qcut`). `labels`
/// names the bins and becomes the column's levels, as in `cut`.
#let qcut(..args, labels: auto) = {
  let pos = args.pos()
  for x in pos { check-col-arg("qcut", x) }
  if args.named().len() > 0 or pos.len() != 2 {
    fail("qcut", "expected a column name and a number of bins, e.g. qcut(\"x\", 4)")
  }
  let (col, q) = pos
  let probs = if type(q) == int and q >= 1 { range(q + 1).map(i => i / q) }
    else if type(q) == array and q.len() >= 2 and q.all(p => type(p) in numeric and p >= 0 and p <= 1) { q.map(float) }
    else { fail("qcut", "the bins must be a positive integer or an array of fractions from 0 to 1, e.g. 4 or (0, 0.5, 1)") }
  for i in range(1, probs.len()) { if probs.at(i) <= probs.at(i - 1) { fail("qcut", "the fractions must be strictly increasing") } }
  let nb = probs.len() - 1
  let labels = if labels == auto { range(1, nb + 1) } else if type(labels) == array and labels.len() == nb { labels }
    else { fail("qcut", "labels must be an array with one label per bin (" + str(nb) + ")") }
  make-op("qcut", col, vs => {
    let p = present(vs).map(float).sorted()
    if p.len() == 0 { return (none,) * vs.len() }
    let edges = ()
    for pr in probs { edges.push(quantile-sorted(p, pr)) }
    for i in range(1, edges.len()) {
      if edges.at(i) <= edges.at(i - 1) {
        fail("qcut", "column " + repr(col) + " has too many equal values to make " + str(nb) + " different bins (with mutate's by:, in one of the groups); use fewer bins")
      }
    }
    let out = ()
    for v in vs {
      if v == none or v < edges.first() or v > edges.last() { out.push(none); continue }
      // binary search for the first edge >= v (after the first edge): its bin ends there
      let (lo, hi) = (1, nb)
      while lo < hi {
        let mid = calc.quo(lo + hi, 2)
        if edges.at(mid) >= v { hi = mid } else { lo = mid + 1 }
      }
      out.push(labels.at(lo - 1))
    }
    out
  }, needs: numeric, gives: if labels.all(l => type(l) == int) { int } else if labels.all(l => type(l) == str) { str } else { none },
    levels: if labels == range(1, nb + 1) { none } else { let l = labels.filter(l => l != none); if l.len() > 0 and l.map(type).dedup().len() == 1 { l.dedup() } })
}

/// Limits numbers to `lower` and `upper` (either may be left out): values below `lower`
/// become `lower`, values above `upper` become `upper`.
#let clip(..args, lower: none, upper: none) = {
  let (col,) = agg-args("clip", args, "col")
  for (n, b) in (lower: lower, upper: upper) {
    if b != none and (type(b) not in numeric or b != b) { fail("clip", n + " must be a number or none") }
  }
  if lower == none and upper == none { fail("clip", "give lower, upper or both, e.g. clip(\"x\", lower: 0)") }
  if lower != none and upper != none and lower > upper { fail("clip", "lower must not be above upper") }
  // a whole-number float bound keeps an int column int
  let as-int(b) = if type(b) == float and calc.fract(b) == 0 and calc.abs(b) < 9e18 { int(b) } else { b }
  let (lo-i, hi-i) = (as-int(lower), as-int(upper))
  make-op("clip", col, vs => {
    let out = ()
    for v in vs {
      out.push(if v == none { none } else if lower != none and v < lower { if type(v) == int { lo-i } else { lower } }
        else if upper != none and v > upper { if type(v) == int { hi-i } else { upper } } else { v })
    }
    out
  }, needs: numeric, gives: "same")
}

/// Exponentially weighted moving average (as pandas' `ewm(...).mean()`): each row's value
/// is a weighted mean of it and the rows before, with weights shrinking by `1 − alpha` per
/// row. Give `span` (about the number of rows that matter; `alpha = 2 / (span + 1)`) or
/// `alpha` (from 0 to 1). A missing value gives `none` (pandas repeats the last average),
/// but its row still counts for the weights. The result is float.
#let ewm(..args, span: none, alpha: none) = {
  let (col,) = agg-args("ewm", args, "col")
  if (span == none) == (alpha == none) { fail("ewm", "give span or alpha, e.g. ewm(\"x\", span: 3)") }
  let a = if span != none {
    if type(span) not in numeric or not (span >= 1) { fail("ewm", "span must be a number of at least 1") }
    2 / (span + 1)
  } else {
    if type(alpha) not in numeric or not (alpha > 0 and alpha <= 1) { fail("ewm", "alpha must be a number above 0, up to 1") }
    float(alpha)
  }
  make-op("ewm", col, vs => {
    let (num, den, out) = (0.0, 0.0, ())
    for v in vs {
      num *= 1 - a
      den *= 1 - a
      if v == none { out.push(none); continue }
      num += v
      den += 1
      let r = num / den
      out.push(if r != r { none } else { r }) // after ∞ − ∞ there is no value
    }
    out
  }, needs: numeric, gives: float)
}

#let units = ("year", "quarter", "month", "week", "day")

/// The calendar period of a date as text that sorts in time order: `"2025"` for a year,
/// `"2025-Q1"`, `"2025-03"`, `"2025-W09"` (ISO 8601 weeks, Monday to Sunday) or `"2025-03-04"`
/// for a day (also dropping a datetime's time). e.g. `mutate(month: period("date", "month"))`
/// and then group by `"month"`.
#let period(..args) = {
  let pos = args.pos()
  for x in pos { check-col-arg("period", x) }
  if args.named().len() > 0 or pos.len() != 2 {
    fail("period", "expected a column name and a unit, e.g. period(\"date\", \"month\")")
  }
  let (col, unit) = pos
  if unit not in units { fail("period", "the unit must be " + units.map(repr).join(", ", last: " or ") + ", found " + repr(unit)) }
  let two(n) = if n < 10 { "0" + str(n) } else { str(n) }
  make-op("period", col, vs => {
    let out = ()
    for v in vs {
      if v == none { out.push(none); continue }
      if v.year() == none { fail("period", "column " + repr(col) + " holds times of day, which have no date") }
      out.push(if unit == "year" { v.display("[year]") }
        else if unit == "quarter" { v.display("[year]") + "-Q" + str(calc.quo(v.month() - 1, 3) + 1) }
        else if unit == "month" { v.display("[year]-[month]") }
        else if unit == "day" { v.display("[year]-[month]-[day]") }
        else {
          // the ISO week belongs to the year of its Thursday
          let thu = v + duration(days: 4 - v.weekday())
          thu.display("[year]") + "-W" + two(calc.quo(thu.ordinal() - 1, 7) + 1)
        })
    }
    out
  }, needs: (datetime,), gives: str)
}

/// The same aggregation or column operation for several columns, to spread into `group-by`
/// or `mutate`: `group-by(t, "region", ..each(("a", "b"), mean))` is
/// `group-by(t, "region", a: mean("a"), b: mean("b"))`. `suffix` is added to the names, so
/// several can be combined: `..each(cols, mean), ..each(cols, sd, suffix: "-sd")`.
#let each(..args, suffix: "") = {
  let pos = args.pos()
  if args.named().len() > 0 or pos.len() != 2 or type(pos.last()) != function {
    fail("each", "expected an array of column names and an aggregation, e.g. each((\"a\", \"b\"), bb.mean)")
  }
  let (cols, f) = pos
  if type(cols) == str { cols = (cols,) }
  if type(cols) != array or cols.any(c => type(c) != str) { fail("each", "the columns must be an array of names") }
  if type(suffix) != str { fail("each", "suffix must be text") }
  let out = (:)
  for c in cols {
    let a = f(c)
    if not (is-agg(a) or is-op(a)) { fail("each", "the function must give an aggregation or column operation for a column name, e.g. bb.mean") }
    if c + suffix in out { fail("each", repr(c) + " is listed twice") }
    out.insert(c + suffix, a)
  }
  out
}

// Column names for a row-wise op: at least one, as separate arguments.
#let row-cols(fn, args) = {
  let cols = args.pos()
  for x in cols { check-col-arg(fn, x) }
  if args.named().len() > 0 or cols.len() == 0 or cols.any(c => type(c) != str) {
    fail(fn, "expected column names, e.g. " + fn + "(\"q1\", \"q2\", \"q3\") (spread an array with ..)")
  }
  if cols.dedup().len() != cols.len() { fail(fn, "a column is listed twice") }
  cols
}

/// Sum across columns, row by row, skipping missing values (0 when all are missing), e.g.
/// `total: row-sum("q1", "q2", "q3", "q4")`; spread an array of names with `..`.
#let row-sum(..args) = {
  let cols = row-cols("row-sum", args)
  make-op("row-sum", cols, rows => {
    let out = ()
    for r in rows {
      // a row with a float sums in floats, so the order of the columns doesn't matter
      let s = 0
      for v in r { if type(v) == float { s = 0.0; break } }
      for v in r {
        if v == none { continue }
        if type(v) == int and type(s) == int and ((v > 0 and s > int-hi - v) or (v < 0 and s < int-lo - v)) {
          fail("row-sum", "a sum is too large for an integer; convert the columns to float first")
        }
        s += v
      }
      out.push(if s != s { none } else { s }) // ∞ + −∞ has no value
    }
    out
  }, needs: numeric, gives: "same", multi: true)
}

/// Mean across columns, row by row, of the present values (`none` when all are missing).
#let row-mean(..args) = {
  let cols = row-cols("row-mean", args)
  make-op("row-mean", cols, rows => {
    let out = ()
    for r in rows {
      let (s, n) = (0.0, 0)
      for v in r { if v != none { s += v; n += 1 } }
      let m = if n == 0 { none } else { s / n }
      out.push(if m != m { none } else { m })
    }
    out
  }, needs: numeric, gives: float, multi: true)
}

/// Each value's share of the column's total (of its group's, with `by:`): 0.25 for a
/// quarter. `none` when the total is 0.
#let share(..args) = {
  let (col,) = agg-args("share", args, "col")
  make-op("share", col, vs => {
    let total = 0.0
    for v in vs { if v != none { total += v } }
    let out = ()
    for v in vs {
      let r = if v == none or total == 0 { none } else { v / total }
      out.push(if r != r { none } else { r })
    }
    out
  }, needs: numeric, gives: float)
}

/// Standard scores: how many standard deviations (n − 1) each value is from the mean of the
/// column (of its group, with `by:`). `none` with fewer than two values or no spread.
#let zscore(..args) = {
  let (col,) = agg-args("zscore", args, "col")
  make-op("zscore", col, vs => {
    let v = variance-of(vs)
    let p = present(vs)
    let out = ()
    if v == none or v != v or v == 0 { return (none,) * vs.len() } // no spread
    let (m, sd) = (p.map(float).sum() / p.len(), calc.sqrt(v))
    for x in vs {
      let z = if x == none { none } else { (x - m) / sd }
      out.push(if z != z { none } else { z })
    }
    out
  }, needs: numeric, gives: float)
}

/// Rescales numbers to run from 0 (the smallest) to 1 (the largest) in the column (or its
/// group, with `by:`). `none` when all values are equal.
#let rescale(..args) = {
  let (col,) = agg-args("rescale", args, "col")
  make-op("rescale", col, vs => {
    let p = present(vs)
    if p.len() == 0 { return (none,) * vs.len() }
    let (lo, hi) = (float(calc.min(..p)), float(calc.max(..p)))
    let out = ()
    for x in vs {
      let r = if x == none or hi == lo { none } else { (x - lo) / (hi - lo) }
      out.push(if r != r { none } else { r })
    }
    out
  }, needs: numeric, gives: float)
}

/// An index against the first present value (of each group, with `by:`), in row order:
/// `rebase("price")` makes the first value 100 and the others relative to it, e.g. 110
/// for 10% higher. `base` sets the starting value. `none` when the first value is 0.
#let rebase(..args, base: 100) = {
  let (col,) = agg-args("rebase", args, "col")
  if type(base) not in numeric or base != base { fail("rebase", "base must be a number, e.g. 100") }
  make-op("rebase", col, vs => {
    let first = none
    for v in vs { if v != none { first = v; break } }
    let out = ()
    for v in vs {
      let r = if v == none or first == none or first == 0 { none } else { v / first * base }
      out.push(if r == none or r != r { none } else { float(r) })
    }
    out
  }, needs: numeric, gives: float)
}
