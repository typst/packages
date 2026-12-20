// SPDX-License-Identifier: CC0-1.0

#import "numerado-vars.typ": format-functions, system-list

/// Auxiliary wrapper around type comparison.
/// Needed just for the sake of readability.
/// - obj (any): input object.
/// - typ (type, array): a type or a set of types to chech.
/// -> bool
#let of-type(obj, typ) = {
  let typ = (typ,).flatten()
  typ.any(x => type(obj) == x)
}

/// Auxiliary function to check the format of system field.
/// `sys` can be either solo string or array of "fixed" and integer.
/// - sys (str, array): a system field to check.
/// -> bool
#let is-system-ok(sys) = {
  sys in system-list or (of-type(sys, array) and sys.len() == 2 and sys.at(0) == "fixed" and of-type(sys.at(1), int))
}

/// Auxiliary function to check the format of range field.
/// - rng (array): an array field to check.
/// -> bool
#let is-range-ok(rng) = {
  of-type(rng, array) and rng.len() == 2 and rng.all(n => of-type(n, int) or n == "inf")
}

/// Auxiliary function to check the format of symbol pairs.
/// - sym (array): a pair of integer and string to check.
/// -> bool
#let is-symbol-ok(sym) = (
  of-type(sym, array) and sym.len() == 2 and of-type(sym.at(0), int) and of-type(sym.at(1), (str, content))
)

/// Auxiliary function to get head and tail of array.
/// - If nums is longer than n returns first n elements as head and the rest as tail.
/// - If nums if shorter than n returns nums as head and () as tail.
///
/// - nums (array): array to split.
/// - n (int):
/// -> array
#let get-head-tail(nums, n) = {
  assert(n >= 0, message: "head length should be non-negative")
  if nums.len() < n {
    (nums, ())
  } else {
    (nums.slice(0, n), nums.slice(n))
  }
}

/// Auxiliary function to apply `f` to all values of `dict`.
/// - output keys are the same as in the input dictionary,
/// - output values are the results of application the input function `f` to the values of input dictionary.
///
/// - dict (dictionary): a dictionary to process.
/// - f (function): a function to apply.
/// -> dictionary
#let map-dictionary(dict, f) = {
  let d = (:)
  for (k, v) in dict.pairs() { d.insert(k, f(v)) }
  d
}

/// Auxiliary function to get a style specification given an id.
/// - id (str): an ID of a style.
/// - styles (dictionary): a dictionary with IDs as keys and styles as values.
/// -> dictionary
#let get-style-by-id(id, styles) = {
  assert(id in styles, message: "Unknown style: " + id + ".")
  styles.at(id)
}

/// Format a number using a given style descriptor.
/// - style (dictionary): a style to format number.
/// - n (int): a number to process.
/// -> content
#let format-number(style, n) = {
  assert(of-type(n, int), message: "only integer can be formatted")
  let fallback() = format-number(get-style-by-id(style.fallback, builtin-styles), n)

  let m = if style.negative != none { calc.abs(n) } else { n }
  if m < style.min or m > style.max { return fallback() }
  let s = format-functions.at(style.system)(style, m)
  if s == false { return fallback() }
  if n < 0 { style.negative + s } else { s }
}
