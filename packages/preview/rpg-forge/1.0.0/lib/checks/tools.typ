// Generic parameter checks, shared by all the check-*.typ files.
// They fail with a message that names the parameter and what was expected.

#let check-type(name, value, expected-types, with-none: false) = {
  let display = expected-types.map(str).join(" or ")
  if with-none { display = "none or " + display }

  let ok = (with-none and value == none) or expected-types.any(t => type(value) == t)
  assert(ok, message:
    "Invalid parameter `" + name + "`.\n" +
    "  Received : " + str(type(value)) + " (" + repr(value) + ")\n" +
    "  Expected : " + display
  )
}

#let check-required-keys(name, value, required-keys) = {
  for key in required-keys {
    assert(key in value, message: "`" + name + "` must contain the key \"" + key + "\"")
  }
}

// `allowed-keys` is a dictionary (key: array of accepted types).
#let check-allowed-keys(name, value, allowed-keys) = {
  for (key, val) in value {
    assert(key in allowed-keys,
      message: "`" + name + "` contains unexpected key \"" + key + "\". Allowed keys: "
        + allowed-keys.keys().join(", "))
    let expected-types = allowed-keys.at(key)
    assert(expected-types.any(t => type(val) == t),
      message: "`" + name + "." + key + "` must be of type "
        + expected-types.map(str).join(" or ") + ", received: " + str(type(val)))
  }
}
