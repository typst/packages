#import "frame.typ": fail, type-name, is-frame, expect-frame, expect-columns, build, numeric, near-names, column-list
#import "formula.typ": is-formula, code-of, token-re, ident-re
#import "load.typ": wasm-plugin
#import "stats.typ": floats, expect-numeric, expect-level, t-result

/// Fits a curve to the data by least squares: `fit(t, "y ~ a * exp(-b * x)", start: (a: 1, b: 0.1))`
/// finds the parameters named in `start`, searching from the values given there; the other
/// names are columns. Uses the rows where every value is present. The formula takes numbers,
/// + - * / ^ and exp, ln, log10, sqrt, pow, abs and the trigonometric functions; `expr` passes
/// in constants. Returns a dictionary:
/// - coef, summary, n: as `ols` gives them, with a term per parameter; standard errors and
///   intervals come from the curve's slopes at the fit, as R's `nls` and SciPy's `curve_fit`;
/// - sigma: the residual standard error;
/// - predict: a function giving the curve's values, for a number or array of numbers (when
///   the curve uses one column) or a frame with its columns; NaN where there is none.
/// Fails when the search doesn't settle on a best fit. As with any such fit, it can settle on
/// one that is only the best nearby, so plot the curve over the data.
#let fit(t, formula, start: none, level: 0.95) = {
  let fail = fail.with("fit")
  expect-frame("fit", t)
  if not is-formula(formula) { fail("expected a formula such as \"y ~ a * exp(-b * x)\", found " + type-name(formula)) }
  let (code, vars) = if type(formula) == dictionary { (formula.code, formula.vars) } else { (code-of("fit", formula), (:)) }
  if code.matches("~").len() != 1 { fail("write the formula as column ~ curve, e.g. \"y ~ a * exp(-b * x)\"") }
  let (y, curve) = code.split("~").map(str.trim)
  if y not in t.cols and y.contains(regex("[(^*/]")) { fail("the left side of ~ must be a column, found " + repr(y) + "; make one with mutate first") }
  expect-columns("fit", t, (y,))
  if type(start) != dictionary or start.len() == 0 { fail("start must give each parameter a value to search from, e.g. start: (a: 1, b: 0.1)") }
  expect-level("fit", level)
  for (what, values) in (("start value", start), ("value passed to expr", vars)) {
    for (k, v) in values {
      if type(v) not in numeric or v != v or calc.abs(v) == float.inf { fail("the " + what + " of " + repr(k) + " must be a finite number, found " + repr(v)) }
      if k in t.cols { fail(repr(k) + " is both a column and a " + what + "; rename one") }
      if k in start and k in vars { fail(repr(k) + " is both a parameter and a value passed to expr") }
    }
  }

  // the names it uses, leaving out functions and calc
  let used = curve.matches(token-re).filter(m => m.text.match(ident-re) != none and curve.slice(m.end).trim().first(default: "") != "(").map(m => m.text).dedup()
  let xs = used.filter(k => k in t.cols)
  // a column such as 2x reads as a number with something after it, and x² as x and a sign
  let digit = curve.matches(token-re).map(m => m.text).filter(k => k.match(regex("^[0-9]")) != none and k.match(regex("^[0-9]+([eE][0-9]+)?$")) == none)
  let odd = t.cols.keys().find(c => c in digit or (c.match(ident-re) == none and c.match(regex("[^\\x00-\\x7F]")) != none and c in curve))
  if odd != none { fail("a curve can't use the name " + repr(odd) + "; rename that column") }
  for k in used {
    if k in t.cols or k in start or k in vars or k in ("calc", "pi") { continue }
    let known = t.cols.keys() + start.keys() + vars.keys()
    let near = near-names(k, known)
    let odd = t.cols.keys().filter(c => c.match(ident-re) == none and k in c.split(regex("[^\\p{XID_Continue}-]+")))
    fail("the curve uses " + repr(k) + ", which is not a column or a parameter in start."
      + if "-" in k { " Typst reads a name with - in it as one name; to subtract, put spaces around the minus." }
      + if near.len() > 0 { " Did you mean " + near.map(repr).join(" or ") + "?" }
      + if odd.len() > 0 { " A curve can't use the name " + repr(odd.first()) + "; rename that column." }
      + " The columns are " + column-list(t.cols.keys()) + ".")
  }
  if y in xs { fail("the column " + repr(y) + " is on both sides of ~") }
  expect-numeric("fit", t, (y,) + xs)

  let cols = ((y,) + xs).map(c => floats("fit", c, t.cols.at(c)))
  if cols.any(c => none in c) {
    let keep = array.zip(..cols).filter(row => none not in row)
    cols = range(cols.len()).map(j => keep.map(row => row.at(j)))
  }
  let (yv, ..xv) = cols
  let n = yv.len()
  let named(d) = d.pairs().map(((k, v)) => (k, float(v)))
  let (est, se, sigma) = cbor(wasm-plugin.fit_curve(cbor.encode(((curve, xs.zip(xv), named(start), named(vars)), yv))))
  let tests = est.zip(se).map(((b, s)) => t-result(b, s, n - est.len(), 0, level))
  let summary = build("fit", (
    term: start.keys(),
    estimate: est,
    std-error: se,
    t-value: tests.map(r => r.statistic),
    p-value: tests.map(r => r.p-value),
    ci-low: tests.map(r => r.ci-low),
    ci-high: tests.map(r => r.ci-high),
  ), est.len())
  for c in ("t-value", "p-value") { summary.schema.insert(c, float) }

  let predict(at) = {
    let f = if is-frame(at) { at } else {
      if xs.len() > 1 { fail("predict needs a frame with the columns the curve uses (" + column-list(xs) + ")") }
      let values = if type(at) == array { at } else { (at,) }
      if values.any(v => v != none and type(v) not in numeric) { fail("predict takes a number, an array of numbers or a frame, found " + if type(at) == array { "an array with other values" } else { type-name(at) }) }
      build("fit", xs.map(x => (x, values)).to-dict(), values.len())
    }
    expect-columns("fit", f, xs)
    expect-numeric("fit", f, xs)
    // a missing value has no point on the curve; NaN is a gap in a Lilaq plot
    let gaps = ()
    for x in xs { for (i, v) in f.cols.at(x).enumerate() { if v == none { gaps.push(i) } } }
    let values = xs.map(x => (x, floats("fit", x, f.cols.at(x)).map(v => if v == none { 0.0 } else { v })))
    let out = cbor(wasm-plugin.curve_values(cbor.encode(((curve, values, start.keys().zip(est), named(vars)), f.n))))
    for i in gaps { out.at(i) = float.nan }
    if is-frame(at) or type(at) == array { out } else { out.first() }
  }
  (coef: start.keys().zip(est).to-dict(), summary: summary, sigma: sigma, n: n, predict: predict)
}
