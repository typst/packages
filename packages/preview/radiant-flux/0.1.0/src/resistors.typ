#let round(x, digits: 2) = calc.round(x, digits: digits)

#let e24-bases = (
  1.0,
  1.1,
  1.2,
  1.3,
  1.5,
  1.6,
  1.8,
  2.0,
  2.2,
  2.4,
  2.7,
  3.0,
  3.3,
  3.6,
  3.9,
  4.3,
  4.7,
  5.1,
  5.6,
  6.2,
  6.8,
  7.5,
  8.2,
  9.1,
)

#let el-setup = state("el-setup", (digits: 2, e-base: e24-bases))

#let si-prefixes = (
  (1e-15, "f"),
  (1e-12, "p"),
  (1e-9, "n"),
  (1e-6, "µ"),
  (1e-3, "m"),
  (1e0, ""),
  (1e3, "k"),
  (1e6, "M"),
  (1e9, "G"),
  (1e12, "T"),
)

#let units = (
  r: sym.Omega,
  ohm: sym.Omega,
  omega: sym.Omega,
  v: [V],
  volt: [V],
  i: [A],
  a: [A],
  amp: [A],
  c: [C$degree$],
  f: [F$degree$],
  farad: [F],
  l: [H],
  h: [H],
  henry: [H],
  p: [W],
  w: [W],
  watt: [W],
  hz: [Hz],
  freq: [Hz],
  t: [s],
  s: [s],
  time: [s],
  j: [J],
  si: [S],
  wh: [Wh],
)

#let format-number(x) = {
  let r = calc.round(x, digits: 8)
  if r == 0 { return "0" }
  if calc.abs(r - calc.round(r)) < 1e-10 {
    str(int(calc.round(r)))
  } else {
    str(r).trim("0", at: end).trim(".", at: end)
  }
}

// format(value, kind)
// Formats a number (int/float) to a number that can be shown in documents.
// Example:
//  #let u=1500
//  #let i=10
//  #let p=15*10
//  The power requirement for #format(u, "v") at #format(i, "i") is #format(p, "w").
//
// That returns:
//  The power requirement for 1.5kV at 10A is 15kA.
#let format(value, kind) = {
  assert(type(value) == int or type(value) == float, message: "value must be a number")
  let key = lower(str(kind))
  // "f" is farad if you pass F/C; frequency is "hz" or "freq"
  let unit = if key == "f" and kind == "F" {
    [F]
  } else if key in units {
    units.at(key)
  } else {
    panic("unsupported electrical kind: " + str(kind))
  }

  if value == 0 {
    return [0#unit]
  }

  // let test=round(value, digits: el-setup.digits)
  let mag = calc.abs(value)
  let chosen = si-prefixes.at(0)
  for prefix in si-prefixes {
    if mag >= prefix.at(0) {
      chosen = prefix
    }
  }

  // let temp = value / chosen.at(0)
  context {
    let digits = el-setup.get().digits
    let scaled = calc.round(value / chosen.at(0), digits: digits)
    [#format-number(scaled)#chosen.at(1)#unit]
  }
}

#let e-base = (
  E24: e24-bases,
)

#let el-round(digits: auto) = {
  if digits != auto {
    el-setup.update(s => s + (digits: digits))
  }
}

#let val(x) = {
  if type(x) == dictionary and "value" in x {
    x.value
  } else if type(x) == int or type(x) == float {
    x
  } else {
    panic("expected a number or qty")
  }
}

#let qty(value, kind) = {
  let v = val(value)
  (
    value: v,
    kind: kind,
    display: format(v, kind),
  )
}

#let round-to-e(base, r) = {
  assert(e-base.values().contains(base), message: "base: must be a supported E-series base")
  assert(r > 0, message: "resistance must be positive")
  let exp = calc.floor(calc.log(r))
  let mant = r / calc.pow(10, exp)
  let candidates = base + (10.0,)
  let closest-mant = candidates.reduce((a, b) => {
    if calc.abs(a - mant) <= calc.abs(b - mant) { a } else { b }
  })
  if closest-mant == 10.0 {
    qty(calc.pow(10, exp + 1), "R")
  } else {
    qty(closest-mant * calc.pow(10, exp), "R")
  }
}
