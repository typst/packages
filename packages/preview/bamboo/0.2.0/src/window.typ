// Column operations for `mutate`: each sees a whole column (one group at a time with
// `by:`), in row order, and gives one value per row.
#import "frame.typ": fail, type-name, numeric, sortable, label-of, int-lo, int-hi
#import "agg.typ": is-agg, agg-args

#let op-tag = "bamboo-column-op/1"

// `compute` maps a group's values, in row order, to one result each. `needs` and
// `gives` are as for aggregations (see agg.typ). `fn` names the operation in type errors,
// `name` (default `fn`) everywhere else. `levels` orders the result's values (see `levels`).
#let make-op(fn, col, compute, needs: none, gives: none, name: none, levels: none) = {
  if type(col) != str { fail(fn, "the column name must be a string, found " + type-name(col)) }
  (__bamboo-op: op-tag, fn: fn, name: if name == none { fn } else { name }, col: col, compute: compute, needs: needs, gives: gives, levels: levels)
}

#let is-op(x) = type(x) == dictionary and x.at("__bamboo-op", default: none) == op-tag

// A column name and an optional row count (default 1), e.g. lag("x") or lag("x", 2).
#let col-and-n(fn, args) = {
  let pos = args.pos()
  if args.named().len() > 0 or pos.len() not in (1, 2) {
    fail(fn, "expected a column name and optionally a row count, e.g. " + fn + "(\"x\") or " + fn + "(\"x\", 2)")
  }
  let n = pos.at(1, default: 1)
  if type(n) != int or n < 1 { fail(fn, "the row count must be a positive integer") }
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
    fail("rolling", "expected an aggregation and a window size, e.g. rolling(bb.mean(\"x\"), 3)")
  }
  let (a, n) = pos
  if a.col == none { fail("rolling", "the aggregation must name a column, e.g. count(\"x\")") }
  if type(n) != int or n < 1 { fail("rolling", "the window size must be a positive integer") }
  make-op(a.fn, a.col, vs => {
    let out = ()
    for i in range(vs.len()) { out.push(if i + 1 < n { none } else { (a.reduce)(vs.slice(i + 1 - n, i + 1)) }) }
    out
  }, needs: a.needs, gives: a.gives, name: "rolling")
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
