// value: a result alone, in the text.
#import "api.typ": *

/// The result of an expression alone, where the text needs it: what `$U =>$` shows
/// after its `=`. Calculated with the worksheet's definitions at this point, which
/// it leaves as they are.
///
/// ```typ
/// #show: math
/// #import units: kΩ, mA, mV, Ω
/// $R := 4.7 kΩ$, $I := 2 mA$, $U := R I$, $f(x: #Ω) := 2 x$
/// The voltage is #value($U$) (#value($U => mV$)), and #value($f(3 #Ω)$) for 3 Ω.
/// ```
///
/// A clause picks the unit or number-form as after `=`: `#value($U => mV, digits(2)$)`; a
/// trailing `->` shows the symbolic result. A function's name alone shows its body.
/// It shows one expression and defines nothing: definitions go in the worksheet.
///
/// - expr (content): The expression as math: `$U$`, `$f(2)$` or `$U / 2 => mV$`.
/// -> content
#let value(expr) = context {
  let cf = _cf.get() + (block: false)
  if type(expr) != content or expr.func() != std.math.equation { return _errc("value: an expression as math, got " + _tn(expr), cf) }
  let parts = if expr.body.has("children") { expr.body.children } else { () }
  if parts.any(c => c.func() == linebreak) { return _errc("value: one expression per value – a #value for each line", cf) }
  let src = _src(expr.body)
  if _E(src) { return _errc("value: can't read the expression", cf) }
  let r = _call(_p.value, _env(_st.get()), (src: src, cfg: _req-cfg(cf), listed: false))
  if "err" in r { return _errc("value: " + r.err, cf) + _err-notes(none, (r.err,), src) }
  _eqn(_m(r.value, cf), cf)
}

/// A Typst value as math, the other way round: numbers, arrays and arrays of arrays calculated in Typst code
/// (a shift register, a table, `calc`) handed to a worksheet.
///
/// A number becomes that number, an array a vector, an array of arrays a matrix with each inner array a column
/// (vectors side by side); content stays as it is. Floats keep their digits; a power of ten becomes
/// `dot 10^(…)`.
///
/// ```typ
/// #let bits = (1, 0, 0, 1, 1)
/// #let N = 31
/// #let O = 16
/// #show: math
/// $b := #literal(bits)$, $B := #literal(((1, 0), (0, 1), (1, 1)))$
/// $k := 0..4$ $c[k] := 1 - 2 b[k]$
/// $sqrt(#literal(N * O)) =>$
/// ```
///
/// A Typst number goes into math as `#N`, which shows it; where a math function takes the result of code as
/// its argument, Typst passes the number itself and stops: `$sqrt(#(N * O))$` is Typst's error "expected
/// content, found integer". `literal` (or writing the product in math, `$sqrt(#N dot #O)$`) gives it content.
///
/// - value (int, float, array, content): A number, an array of numbers (a vector), or an array of equally long
///   arrays (the columns of a matrix).
/// -> content
#let literal(value) = {
  let number(x) = {
    if type(x) == content { return x }
    if type(x) == bool { return [#int(x)] }
    if type(x) == decimal { return [#str(x)] }
    if type(x) not in (int, float) { panic("literal: numbers, arrays of numbers or arrays of columns, got " + str(type(x))) }
    if type(x) == float and (calc.abs(x) == calc.inf or x != x) { panic("literal: " + repr(x) + " has no value") }
    let s = repr(x)
    if not s.contains("e") { return [#s] }
    let (m, e) = s.split("e")
    $#m dot 10^(#e)$
  }
  if type(value) != array { return number(value) }
  if value.len() > 0 and value.all(c => type(c) == array) {
    let rows = value.at(0).len()
    if rows == 0 { panic("literal: the columns of a matrix need at least one number") }
    if value.any(c => c.len() != rows) { panic("literal: the columns of a matrix need the same length") }
    return std.math.mat(..range(rows).map(r => value.map(c => number(c.at(r)))))
  }
  std.math.vec(..value.map(number))
}
