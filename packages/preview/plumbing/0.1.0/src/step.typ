// What a pipe step means. Nothing here reads Typst source.

// The arguments of the call: the value goes where a `.` is, and otherwise first.
#let _named = regex("^([\p{L}\p{N}_-]+)\s*:\s*\.$")

#let arguments-for(value, args) = {
  let marked = args.any(arg => arg == "." or arg.match(_named) != none)
  if not marked { return (value,) + args }
  args.map(arg => {
    if arg == "." { return value }
    let named = arg.match(_named)
    if named == none { arg } else { named.captures.first() + ": " + value }
  })
}
