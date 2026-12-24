// Checks of the arguments that users pass.

/// Panic unless `value` is one of `allowed`, which holds types, `none` and
/// `auto`. `name` is how the user knows the value.
#let expect(name, value, ..allowed) = {
  let allowed = allowed.pos()
  assert(
    type(value) in allowed or value in (none, auto) and value in allowed,
    message: "arxiv: `"
      + name
      + "` must be "
      + allowed.map(repr).join(", ", last: " or ")
      + ", got "
      + repr(value),
  )
}
