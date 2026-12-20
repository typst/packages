// Vector arithmetic. Vectors are arrays of numbers, e.g. (1, 2, 3).

#let check-lengths(u, v) = assert(
  u.len() == v.len(),
  message: "vectors must have the same length, got "
    + repr(u) + " and " + repr(v),
)

/// Sum u + v.
#let vec-add(u, v) = {
  check-lengths(u, v)
  u.zip(v).map(((a, b)) => a + b)
}

/// Difference u - v.
#let vec-sub(u, v) = {
  check-lengths(u, v)
  u.zip(v).map(((a, b)) => a - b)
}

/// Vector v multiplied by the number k.
#let vec-scale(v, k) = v.map(x => x * k)

#let dot-product(u, v) = {
  check-lengths(u, v)
  u.zip(v).map(((a, b)) => a * b).sum()
}

#let cross-product(u, v) = (
  u.at(1) * v.at(2) - u.at(2) * v.at(1),
  u.at(2) * v.at(0) - u.at(0) * v.at(2),
  u.at(0) * v.at(1) - u.at(1) * v.at(0),
)

/// Length (magnitude) of v.
#let norm(v) = calc.sqrt(dot-product(v, v))

/// Unit vector in the direction of v.
#let normalize(v) = {
  let len = norm(v)
  assert(len != 0, message: "the zero vector has no direction")
  v.map(x => x / len)
}

/// Rotates v around an axis through the origin (Rodrigues' formula).
#let rotate-around(v, axis, angle) = {
  let k = normalize(axis)
  let c = calc.cos(angle)
  let s = calc.sin(angle)
  vec-add(
    vec-add(vec-scale(v, c), vec-scale(cross-product(k, v), s)),
    vec-scale(k, dot-product(k, v) * (1 - c)),
  )
}

/// Displays v as a column vector in math mode, e.g. $arrow(v) = #col(v)$.
///
/// - digits: numbers are rounded to this many decimal places
/// Entries that are not numbers, such as $a$, are shown unchanged.
#let col(v, digits: 2) = math.vec(..v.map(x => {
  if type(x) in (int, float) { str(calc.round(x, digits: digits)) } else { x }
}))

// Relative tolerance for "parallel" and "lies on" decisions.
#let eps = 1e-9

#let is-parallel(u, v) = (
  norm(cross-product(u, v)) <= eps * norm(u) * norm(v)
)
