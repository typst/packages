#import "pages.typ": _site-root-prefix
#import "config.typ": _packaged, _runtime-config

// Quote a value for an inline JavaScript string. JSON encoding handles quotes,
// backslashes, and control characters; escaping `<` additionally prevents an
// embedded `</script>` sequence from terminating the HTML script element.
#let _js-string-literal(value) = json.encode(value).replace("<", "\\u003c")

#let _resolve-asset-href(path, config: none) = {
  let base = sys.inputs.at("calepin-assets", default: "")
  if base != "" and path.starts-with("/") {
    base + path
  } else if sys.inputs.at("calepin-current-href", default: "") != "" and path.starts-with("/") {
    _site-root-prefix() + path.slice(1)
  } else {
    path
  }
}

#let _resolve-asset-path(path, config: none) = {
  let source-dir = _runtime-config(bound: config).at("source-dir", default: "")
  if path.starts-with("/") or path.starts-with("data:") or path.contains("://") {
    return path
  }
  if source-dir == "" {
    "/" + path
  } else {
    "/" + source-dir + "/" + path
  }
}

#let _image-meta-entry(path, config: none) = {
  let image-meta-path = _runtime-config(bound: config).at("image-meta", default: none)
  if image-meta-path == none or image-meta-path == "" {
    return none
  }
  let images = json(image-meta-path).at("images", default: (:))
  let entry = images.at(path, default: none)
  if entry == none and path.starts-with("/") {
    entry = images.at(path.slice(1), default: none)
  }
  entry
}

// A package cannot open a project file from a text path, so the Typst package
// shows where the image goes.
#let _project-image(src, width: auto, alt: none) = {
  if not _packaged or type(src) != str {
    return image(src, width: width, alt: alt)
  }
  block(width: 100%, stroke: 0.5pt + gray, radius: 2pt, inset: 0.5em)[
    #raw(src.trim("/", at: start)) #h(1fr) #text(size: 0.8em, fill: gray)[image]
  ]
}
