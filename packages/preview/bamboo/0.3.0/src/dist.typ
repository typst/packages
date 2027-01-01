// Probability distributions for p-values and confidence intervals.

// ln Γ(x) for x ≥ 0.5 (Lanczos, g = 7, n = 9: about 15 significant digits).
#let lanczos = (0.99999999999980993, 676.5203681218851, -1259.1392167224028, 771.32342877765313,
  -176.61502916214059, 12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7)
#let ln-gamma(x) = {
  let z = x - 1
  let s = lanczos.first()
  for i in range(1, 9) { s += lanczos.at(i) / (z + i) }
  let w = z + 7.5
  0.5 * calc.ln(2 * calc.pi) + (z + 0.5) * calc.ln(w) - w + calc.ln(s)
}

// ln(1 + z), accurate also for tiny z (where 1 + z rounds): the rounding error of 1 + z
// cancels in the quotient.
#let log1p(z) = { let w = 1 + z; if w == 1 { z } else { calc.ln(w) * z / (w - 1) } }

// ln Γ(a + ½) − ln Γ(a). For large a the two logarithms are huge and nearly equal, so their
// difference would lose digits; Stirling's series for the difference keeps them.
#let ln-gamma-half-step(a) = {
  if a < 100 { return ln-gamma(a + 0.5) - ln-gamma(a) }
  // (a − ½)·ln a and a·ln(a + ½) from Stirling's ln Γ(z) = (z − ½) ln z − z + ½ ln 2π
  // + 1/(12z) − 1/(360z³) + …, with ln(a + ½) = ln a + log1p(1/(2a))
  let b = a + 0.5
  0.5 * calc.ln(a) + a * log1p(0.5 / a) - 0.5 + (1 / b - 1 / a) / 12 - (1 / (b * b * b) - 1 / (a * a * a)) / 360
}

// The continued fraction of the incomplete beta function (modified Lentz, as in
// Numerical Recipes' betacf); it converges in about √max(a, b) steps.
// (Tiny values are clamped inline: a helper closure here costs a memoised call each time.)
#let beta-cf(a, b, x) = {
  let tiny = 1e-300
  let c = 1.0
  let d = 1 - (a + b) * x / (a + 1)
  if calc.abs(d) < tiny { d = tiny }
  d = 1 / d
  let h = d
  for m in range(1, 100000) {
    let aa = m * (b - m) * x / ((a - 1 + 2 * m) * (a + 2 * m))
    d = 1 + aa * d
    if calc.abs(d) < tiny { d = tiny }
    d = 1 / d
    c = 1 + aa / c
    if calc.abs(c) < tiny { c = tiny }
    h *= d * c
    aa = -(a + m) * (a + b + m) * x / ((a + 2 * m) * (a + 1 + 2 * m))
    d = 1 + aa * d
    if calc.abs(d) < tiny { d = tiny }
    d = 1 / d
    c = 1 + aa / c
    if calc.abs(c) < tiny { c = tiny }
    h *= d * c
    if calc.abs(d * c - 1) < 1e-15 { break }
  }
  h
}

// The regularized incomplete beta function I_x(a, b), with y = 1 − x passed in so that
// x close to 1 keeps its precision.
#let beta-inc(a, b, x, y) = {
  if x <= 0 { return 0.0 }
  if y <= 0 { return 1.0 }
  // ln B(a, b), keeping its digits when one argument is ½ and the other large (the t case)
  let ln-beta = if b == 0.5 { ln-gamma(0.5) - ln-gamma-half-step(a) } else if a == 0.5 { ln-gamma(0.5) - ln-gamma-half-step(b) }
    else { ln-gamma(a) + ln-gamma(b) - ln-gamma(a + b) }
  // the logarithm of a value close to 1 from the small one beside it
  let ln-x = if x > 0.5 { log1p(-y) } else { calc.ln(x) }
  let ln-y = if y > 0.5 { log1p(-x) } else { calc.ln(y) }
  let front = calc.exp(a * ln-x + b * ln-y - ln-beta)
  if x < (a + 1) / (a + b + 2) { front * beta-cf(a, b, x) / a } else { 1 - front * beta-cf(b, a, y) / b }
}

// Two-sided p-value of a t statistic with `df` degrees of freedom.
#let t-p-value(t, df) = {
  let t2 = t * t
  if t2 == float.inf { return 0.0 }
  calc.min(1.0, calc.max(0.0, beta-inc(df / 2, 0.5, df / (df + t2), t2 / (df + t2))))
}

// The standard normal quantile (Acklam's rational approximation, relative error about
// 1e-9), used only as a starting point.
#let normal-quantile(q) = {
  let a = (-3.969683028665376e+01, 2.209460984245205e+02, -2.759285104469687e+02, 1.383577518672690e+02, -3.066479806614716e+01, 2.506628277459239e+00)
  let b = (-5.447609879822406e+01, 1.615858368580409e+02, -1.556989798598866e+02, 6.680131188771972e+01, -1.328068155288572e+01)
  let c = (-7.784894002430293e-03, -3.223964580411365e-01, -2.400758277161838e+00, -2.549732539343734e+00, 4.374664141464968e+00, 2.938163982698783e+00)
  let d = (7.784695709041462e-03, 3.224671290700398e-01, 2.445134137142996e+00, 3.754408661907416e+00)
  let tail(r) = (((((c.at(0) * r + c.at(1)) * r + c.at(2)) * r + c.at(3)) * r + c.at(4)) * r + c.at(5)) / ((((d.at(0) * r + d.at(1)) * r + d.at(2)) * r + d.at(3)) * r + 1)
  if q < 0.02425 { tail(calc.sqrt(-2 * calc.ln(q))) }
  else if q > 1 - 0.02425 { -tail(calc.sqrt(-2 * calc.ln(1 - q))) }
  else {
    let u = q - 0.5
    let r = u * u
    (((((a.at(0) * r + a.at(1)) * r + a.at(2)) * r + a.at(3)) * r + a.at(4)) * r + a.at(5)) * u / (((((b.at(0) * r + b.at(1)) * r + b.at(2)) * r + b.at(3)) * r + b.at(4)) * r + 1)
  }
}

// Upper-tail p-value of an F statistic with `d1` and `d2` degrees of freedom: P(F ≥ f).
#let f-p-value(f, d1, d2) = {
  if f == float.inf { return 0.0 }
  if f <= 0 { return 1.0 }
  let w = d2 + d1 * f
  calc.min(1.0, calc.max(0.0, beta-inc(d2 / 2, d1 / 2, d2 / w, d1 * f / w)))
}

// The t value with two-sided p-value `p` (e.g. 0.05 for a 95% interval): Newton's method
// on `t-p-value`, whose slope is −2 × the t density, from the Cornish-Fisher estimate, kept
// inside a bracket that shrinks with every step (doubling or bisecting when a step would
// leave it).
#let t-quantile(p, df) = {
  if p >= 1 { return 0.0 } // e.g. level: 1e-17, where 1 − level rounds to 1
  let ln-c = ln-gamma-half-step(df / 2) - 0.5 * calc.ln(df * calc.pi)
  let z = calc.abs(normal-quantile(p / 2))
  let x = z + (z * z * z + z) / (4 * df) + (5 * calc.pow(z, 5) + 16 * z * z * z + 3 * z) / (96 * df * df)
  if not (x > 0 and x < float.inf) { x = 1.0 }
  let (lo, hi) = (0.0, float.inf)
  for _ in range(2000) {
    let g = t-p-value(x, df) - p
    if g > 0 { lo = x } else { hi = x }
    let slope = -2 * calc.exp(ln-c - (df + 1) / 2 * log1p(x * x / df))
    let next = if slope < 0 { x - g / slope } else { -1.0 }
    if not (next > lo and next < hi) { next = if hi == float.inf { 2 * x } else { (lo + hi) / 2 } }
    if calc.abs(next - x) <= 1e-15 * x { x = next; break }
    x = next
  }
  x
}

// The regularized upper incomplete gamma function Q(a, x): a series below a + 1, a
// continued fraction above (Numerical Recipes' gser and gcf).
#let gamma-q(a, x) = {
  if x <= 0 { return 1.0 }
  let front = calc.exp(-x + a * calc.ln(x) - ln-gamma(a))
  if x < a + 1 {
    let (ap, sum, del) = (a, 1 / a, 1 / a)
    for _ in range(100000) {
      ap += 1
      del *= x / ap
      sum += del
      if calc.abs(del) < calc.abs(sum) * 1e-16 { break }
    }
    1 - sum * front
  } else {
    let tiny = 1e-300
    let b = x + 1 - a
    let c = 1 / tiny
    let d = 1 / b
    let h = d
    for i in range(1, 100000) {
      let an = -i * (i - a)
      b += 2
      d = an * d + b
      if calc.abs(d) < tiny { d = tiny }
      c = b + an / c
      if calc.abs(c) < tiny { c = tiny }
      d = 1 / d
      let del = d * c
      h *= del
      if calc.abs(del - 1) < 1e-16 { break }
    }
    front * h
  }
}

// Upper-tail p-value of a chi-square statistic with `df` degrees of freedom.
#let chisq-p-value(x, df) = calc.min(1.0, calc.max(0.0, gamma-q(df / 2, x / 2)))

// The z value with two-sided normal p-value `p2` (P(|Z| > z) = p2), to about 15 digits:
// Acklam's estimate, refined by Newton steps on gamma-q(½, z²/2), which is that p-value.
#let z-quantile(p2) = {
  let z = calc.abs(normal-quantile(p2 / 2))
  for _ in range(3) {
    let density = calc.exp(-z * z / 2) / calc.sqrt(2 * calc.pi)
    if density == 0 { break }
    z += (gamma-q(0.5, z * z / 2) - p2) / (2 * density)
  }
  z
}
