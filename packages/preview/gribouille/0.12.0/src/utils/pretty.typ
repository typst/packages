// Pretty axis breaks, inspired by R's base pretty().
// Picks breaks of the form c * 10^k for c in {1, 2, 5}.
//
// `integer` forces a whole-number step, for scales whose trained values are
// all whole numbers (years, counts, epoch days): without it a narrow range
// such as 2020..2023 lands on step 0.5 and labels half-years.

#let pretty(lo, hi, n: 5, integer: false) = {
  if lo == hi {
    let step = if integer { 1.0 } else if lo == 0 { 1.0 } else {
      calc.abs(lo) * 0.1
    }
    return (lo - step, lo, lo + step)
  }
  let (lo, hi) = if lo > hi { (hi, lo) } else { (lo, hi) }
  let raw-step = (hi - lo) / n
  let exponent = calc.floor(calc.log(raw-step, base: 10))
  let mag = calc.pow(10.0, exponent)
  let r = raw-step / mag
  let nice = if r < 1.5 { 1.0 } else if r < 3.5 { 2.0 } else if r < 7.5 {
    5.0
  } else { 10.0 }
  // Every `nice * mag` with `mag >= 1` is already whole, so only a sub-unit
  // step needs lifting; `start` then snaps to a whole number on its own.
  let step = if integer { calc.max(1.0, nice * mag) } else { nice * mag }
  let start = calc.floor(lo / step) * step
  let tol = step * 1e-6
  let breaks = ()
  let b = start
  while b <= hi + tol {
    if b >= lo - tol {
      breaks.push(b)
    }
    b = b + step
  }
  breaks
}

// Powers-of-10 breaks within `[lo, hi]`. Falls back to linear pretty when the
// log domain is undefined (lo <= 0). When fewer than three decade ticks fit,
// emits the 2x and 5x sub-decade breaks within range, capped near eight ticks.
#let pretty-log10(lo, hi) = {
  if lo <= 0 { return pretty(lo, hi, n: 5) }
  let (lo, hi) = if lo > hi { (hi, lo) } else { (lo, hi) }
  let tol-lo = lo * (1 - 1e-9)
  let tol-hi = hi * (1 + 1e-9)
  let k-lo = int(calc.floor(calc.log(lo, base: 10)))
  let k-hi = int(calc.ceil(calc.log(hi, base: 10)))
  let decades = ()
  let k = k-lo
  while k <= k-hi {
    let v = calc.pow(10.0, k)
    if v >= tol-lo and v <= tol-hi { decades.push(v) }
    k = k + 1
  }
  if decades.len() >= 3 { return decades }
  let breaks = ()
  let kk = k-lo
  while kk <= k-hi {
    for c in (1.0, 2.0, 5.0) {
      let v = c * calc.pow(10.0, kk)
      if v >= tol-lo and v <= tol-hi { breaks.push(v) }
    }
    kk = kk + 1
  }
  if breaks.len() <= 8 { return breaks }
  decades
}

// Square-rooted-domain pretty breaks: linear pretty on (sqrt(lo), sqrt(hi))
// with each break squared back. Falls back to linear pretty when the sqrt
// domain is undefined (lo < 0).
#let pretty-sqrt(lo, hi) = {
  if lo < 0 { return pretty(lo, hi, n: 5) }
  let (lo, hi) = if lo > hi { (hi, lo) } else { (lo, hi) }
  let s-lo = calc.sqrt(lo)
  let s-hi = calc.sqrt(hi)
  let raw = pretty(s-lo, s-hi, n: 5)
  raw.map(b => b * b)
}

// The pseudo-log of `x`: near-linear within a few `sigma` of zero, and close to
// the signed logarithm in `base` beyond.
#let symlog(x, sigma: 1, base: 10) = {
  calc.asinh(x / (2 * sigma)) / calc.ln(base)
}

// Breaks for an axis that is near-linear within a few `sigma` of zero and
// logarithmic beyond: zero, then signed powers of `base`. Powers thin out as
// the span grows, and the ones too close to zero to label drop out. `none` when
// the range is mostly in the near-linear part, where linear breaks read better.
#let pretty-symlog(lo, hi, sigma: 1, base: 10) = {
  let (lo, hi) = if lo > hi { (hi, lo) } else { (lo, hi) }
  if lo == hi { return none }
  let enough(breaks) = if breaks.len() >= 3 { breaks } else { none }
  if base == 10 and lo >= sigma { return enough(pretty-log10(lo, hi)) }
  if base == 10 and hi <= -sigma {
    return enough(pretty-log10(-hi, -lo).rev().map(b => -b))
  }
  let far = calc.max(calc.abs(lo), calc.abs(hi))
  if far <= 10 * sigma { return none }
  let decades = symlog.with(sigma: sigma, base: base)
  let gap = (decades(hi) - decades(lo)) / 8
  let step = calc.max(1, int(calc.ceil(gap)))
  let tol = 1e-9
  let exponent = int(calc.floor(calc.log(far * (1 + tol), base: base)))
  let power(k) = calc.pow(float(base), k)
  let powers = ()
  while decades(power(exponent)) >= gap / 2 {
    powers.push(power(exponent))
    exponent -= step
  }
  let slack = far * tol
  enough(
    (powers.map(p => -p) + (0.0,) + powers.rev()).filter(b => (
      b >= lo - slack and b <= hi + slack
    )),
  )
}
