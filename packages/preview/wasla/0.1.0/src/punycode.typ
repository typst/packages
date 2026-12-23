// Punycode, as RFC 3492 describes it: one label of a domain name, in ASCII and back.

#let digits = "abcdefghijklmnopqrstuvwxyz0123456789"
#let first-point = 128
#let first-bias = 72

#let adapt(delta, count, first) = {
  let delta = calc.quo(delta, if first { 700 } else { 2 })
  delta += calc.quo(delta, count)
  let k = 0
  while delta > 455 {
    delta = calc.quo(delta, 35)
    k += 36
  }
  k + calc.quo(36 * delta, delta + 38)
}

#let threshold(k, bias) = calc.clamp(k - bias, 1, 26)

// "موقع" -> "4gbrim"
#let encode(label) = {
  let points = label.codepoints().map(str.to-unicode)
  let out = ""
  let done = 0
  for point in points {
    if point < first-point {
      out += str.from-unicode(point)
      done += 1
    }
  }
  if done > 0 { out += "-" }

  let (n, delta, bias, first) = (first-point, 0, first-bias, true)
  while done < points.len() {
    let next = calc.min(..points.filter(point => point >= n))
    delta += (next - n) * (done + 1)
    n = next
    for point in points {
      if point < n { delta += 1 }
      if point == n {
        let q = delta
        let k = 36
        let t = threshold(k, bias)
        while q >= t {
          out += digits.at(t + calc.rem(q - t, 36 - t))
          q = calc.quo(q - t, 36 - t)
          k += 36
          t = threshold(k, bias)
        }
        out += digits.at(q)
        done += 1
        bias = adapt(delta, done, first)
        first = false
        delta = 0
      }
    }
    delta += 1
    n += 1
  }
  out
}

// "4gbrim" -> "موقع", or none when the text is not Punycode
#let decode(text) = {
  let parts = lower(text).split("-")
  let rest = parts.pop().codepoints()
  let out = parts.join("-", default: "").codepoints()

  let (n, i, bias, first) = (first-point, 0, first-bias, true)
  while rest.len() > 0 {
    let (start, weight, k, more) = (i, 1, 36, true)
    while more {
      if rest.len() == 0 { return none }
      let digit = digits.position(rest.remove(0))
      if digit == none { return none }
      i += digit * weight
      // no name of 63 letters comes near this
      if i > 100000000 { return none }
      let t = threshold(k, bias)
      more = digit >= t
      weight *= 36 - t
      k += 36
    }
    let count = out.len() + 1
    bias = adapt(i - start, count, first)
    first = false
    n += calc.quo(i, count)
    i = calc.rem(i, count)
    if n > 0x10FFFF or (n >= 0xD800 and n <= 0xDFFF) { return none }
    out.insert(i, str.from-unicode(n))
    i += 1
  }
  out.join("", default: "")
}
