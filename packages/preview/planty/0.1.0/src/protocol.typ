// The wasm's ABI (wasm/engine/examples/ABI.md): `render` takes nine byte blobs,
// in this order: source, date, resources, fonts, seeds, locale, format, cli,
// env. An empty blob means the default. Keymaps, lists and seeds are
// little-endian, length-prefixed.

#let _wasm = plugin("/wasm/plantuml.wasm")

#let _u32(n) = n.to-bytes(endian: "little", size: 4)

// Strings become UTF-8; bytes pass through; a path (Typst 0.15) is read.
#let _bytes(v) = {
  if type(v) == bytes { v }
  else if type(v) == str { bytes(v) }
  else if type(v) == path { read(v, encoding: none) }
  else { panic("expected a string, bytes or a path, got " + repr(type(v))) }
}

// An empty collection is sent as an empty blob: the default.
#let _keymap(map) = {
  if map.len() == 0 { return bytes(()) }
  let out = _u32(map.len())
  for (k, v) in map {
    let key = bytes(k)
    let value = _bytes(v)
    out += _u32(key.len()) + key + _u32(value.len()) + value
  }
  out
}

#let _list(items) = {
  if items.len() == 0 { return bytes(()) }
  let out = _u32(items.len())
  for v in items {
    let b = _bytes(v)
    out += _u32(b.len()) + b
  }
  out
}

#let _seeds(seeds) = {
  if seeds.len() == 0 { return bytes(()) }
  let out = _u32(seeds.len())
  for s in seeds { out += s.to-bytes(endian: "little", size: 8) }
  out
}

// Calls the wasm. Every argument is already validated by the caller. A
// failure of the module itself (a malformed argument, a refused CLI option)
// stops the compilation with the module's message.
#let call(source, date, resources, fonts, seeds, locale, format, cli, env) = _wasm.render(
  source,
  bytes(date),
  _keymap(resources),
  _list(fonts),
  _seeds(seeds),
  bytes(locale),
  bytes(format),
  _list(cli),
  _keymap(env),
)

#let to-bytes = _bytes
