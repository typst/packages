#import "context.typ": dark-page

#let error-location(details, source) = {
  if details == none { return none }
  let diagnostic = details.at("diagnostic", default: none)
  if diagnostic == none { return none }
  let span = diagnostic.at("span", default: none)
  if span == none { return none }
  let offset = span.at("start", default: none)
  if type(offset) != int or offset < 0 or offset > source.len() { return none }

  let encoded = bytes(source)
  while offset > 0 {
    let byte = encoded.at(offset, default: 0)
    if byte < 128 or byte >= 192 { break }
    offset -= 1
  }
  let prefix = source.slice(0, offset)
  let lines = prefix.trim("\u{feff}", at: start, repeat: false).split(regex("\r\n|\n|\r"))
  (line: lines.len(), column: lines.last().codepoints().len() + 1)
}

#let error-message(result) = {
  let message = if result.message == none { result.code_name } else { result.message }
  let location = result.at("location", default: none)
  if location == none { return message }
  str(location.line) + ":" + str(location.column) + ": " + message
}

#let validate-error-mode(error-mode) = {
  if not ("panic", "text", "placeholder").contains(error-mode) {
    panic("unknown merman error-mode: " + str(error-mode))
  }
  error-mode
}

#let diagram-error(result, error-mode, width) = {
  if error-mode == "text" {
    context {
      let fill = if dark-page(page.fill, text.fill) { rgb("#fca5a5") } else { rgb("#b91c1c") }
      text(fill: fill)[merman: #error-message(result)]
    }
  } else if error-mode == "placeholder" {
    block(
      width: width,
      inset: 8pt,
      fill: rgb("#fff7f7"),
      stroke: rgb("#ef4444"),
    )[
      #set text(fill: rgb("#b91c1c"))
      #strong[merman diagram error]
      #linebreak()
      #error-message(result)
    ]
  } else {
    panic("unknown merman error-mode: " + str(error-mode))
  }
}
