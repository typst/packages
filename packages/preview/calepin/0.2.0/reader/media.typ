#import "codec.typ"

#let formats = (
  "image/svg+xml": "svg",
  "image/png": "png",
  "image/jpeg": "jpg",
  "application/pdf": "pdf",
)

#let select(data, web, preferred: none) = {
  let keys = formats.keys()
  if preferred in keys { keys = (preferred,) + keys }
  keys.find(key => key in data and not (web and key == "application/pdf"))
}

// `text` is a string or the same text as bytes.
#let source(mime, text, web) = {
  if mime == "image/svg+xml" {
    return if web { "data:image/svg+xml;base64," + codec.encode(text) } else { bytes(text) }
  }
  // The decoder checks the image. HTML receives the text as it is.
  if not web { return codec.decode(text) }
  let payload = str(text).replace(regex("[ \\t\\r\\n]+"), "")
  assert(payload != "" and calc.rem(payload.len(), 4) == 0 and
    payload.match(regex("^[A-Za-z0-9+/]+={0,2}$")) != none, message: "Invalid base64 image")
  "data:" + mime + ";base64," + payload
}

#let render(mime, value, web, width, alt) = {
  let src = source(mime, value, web)
  if web {
    html.elem("img", attrs: (src: src, alt: if alt == none { "" } else { alt },
      style: "max-width:100%;height:auto" + if type(width) in (ratio, length) { ";width:" + repr(width) } else { "" }))
  } else {
    image(src, format: formats.at(mime), width: width, alt: alt)
  }
}
