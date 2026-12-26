// What Typst cannot do itself.
#let _plugin = plugin("reader.wasm")
#let decode(text) = _plugin.decode64(bytes(text))
#let encode(text) = str(_plugin.encode64(bytes(text)))
#let plain(text) = str(_plugin.plain(bytes(text)))
