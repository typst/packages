// Argument checks. Every message has the form
//
//     classmates.<function>: <what is wrong> – <how to fix it>
//
// and is raised only through fail(). No wrong input is passed over silently.

/// Aborts with `<package>.<function>: <message>`.
#let fail(package, function, message) = panic(package + "." + function + ": " + message)

/// Levenshtein distance of two strings.
#let edit-distance(first, second) = {
  let a = first.clusters()
  let b = second.clusters()
  let previous = range(b.len() + 1)
  for (i, ca) in a.enumerate() {
    let current = (i + 1,)
    for (j, cb) in b.enumerate() {
      current.push(calc.min(
        previous.at(j + 1) + 1,
        current.at(j) + 1,
        previous.at(j) + if ca == cb { 0 } else { 1 },
      ))
    }
    previous = current
  }
  previous.last()
}

/// The closest candidate, if it is at most `max(2, length / 3)` edits away.
#let nearest(name, candidates) = {
  let name = lower(name).replace("_", "-")
  let length = name.clusters().len()
  let best = none
  let best-distance = calc.max(2, calc.floor(length / 3)) + 1
  for candidate in candidates {
    if type(candidate) != str { continue }
    let distance = edit-distance(name, candidate)
    if distance < best-distance and distance < length {
      best = candidate
      best-distance = distance
    }
  }
  best
}

/// A value as it would be written in a document, shortened.
#let show-value(value) = {
  let text = repr(value).clusters()
  if text.len() > 40 { text.slice(0, 39).join() + "…" } else { text.join() }
}

#let show-names(names) = names.map(n => "`" + n + "`").join(", ")

/// Rejects every named argument that is not in `allowed`.
#let check-named(package, function, named-args, allowed: ()) = {
  let given = if type(named-args) == arguments { named-args.named() } else { named-args }
  for key in given.keys() {
    if key in allowed { continue }
    let hit = nearest(key, allowed)
    let help = if hit != none { "did you mean `" + hit + "`?" } else { "allowed: " + show-names(allowed) }
    fail(package, function, "unknown parameter `" + key + "` – " + help)
  }
}

/// Checks the value of a choice. `allowed` holds values and types.
#let check-value(package, function, name, value, allowed) = {
  for entry in allowed {
    if value == entry and type(value) == type(entry) { return }
    if type(entry) == type and type(value) == entry { return }
  }
  let words = allowed.filter(entry => type(entry) == str)
  let hit = if type(value) == str { nearest(value, words) }
  let list = allowed.map(entry => if type(entry) == type { repr(entry) } else { "`" + repr(entry) + "`" }).join(", ")
  fail(package, function,
    "`" + name + ": " + show-value(value) + "` is not a valid value – "
      + if hit != none { "did you mean `" + repr(hit) + "`? " } + "allowed: " + list)
}

/// Checks the type of a value. `expected` is a type or an array of types.
#let check-type(package, function, name, value, expected, example: none) = {
  let types = if type(expected) == array { expected } else { (expected,) }
  types = types.map(entry => if type(entry) == type { entry } else { type(entry) })
  if type(value) in types { return }
  let words = (
    "length": "a length", "int": "an integer", "float": "a number", "str": "a string",
    "array": "an array", "color": "a colour", "none": "`none`", "auto": "`auto`",
  )
  let type-name(entry) = if entry == type(none) { "none" } else if entry == type(auto) { "auto" } else { repr(entry) }
  let wanted = types.map(entry => words.at(type-name(entry), default: "`" + type-name(entry) + "`")).join(" or ")
  fail(package, function,
    "`" + name + "` expects " + wanted + ", got `" + show-value(value) + "` (" + type-name(type(value)) + ")"
      + if example != none { " – for example `" + example + "`" } else { "" })
}

/// Rejects surplus positional arguments.
#let check-positional(package, function, positional-args, max: 0, hint: none) = {
  let given = if type(positional-args) == arguments { positional-args.pos() } else { positional-args }
  if given.len() > max {
    let counted = str(given.len()) + if given.len() == 1 { " positional argument" } else { " positional arguments" }
    let limit = if max == 0 { "none allowed" } else { "at most " + str(max) + " allowed" }
    fail(package, function, counted + ", " + limit + " – " + if hint != none { hint } else { "write the values as named arguments" })
  }
}
