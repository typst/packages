#import "colors.typ"

#let fau-palette = state("fau-palette", colors.palette("FAU"))

// The title and body are emitted as labeled content; `fau-theme` styles them
// with `show` rules that close over the deck palette. Keeping the body in the
// direct content tree (instead of inside a `context` in this function) is what
// allows touying overlay marks (`#pause`, `#uncover`, ...) inside block bodies.
#let fau-block(title, body) = [
  #title<fau-block-title>
  #body<fau-block-body>
]

#let fau-list-markers = ([•], [○])
