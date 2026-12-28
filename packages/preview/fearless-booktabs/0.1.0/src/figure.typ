// Helpers for tables inside `figure`.

/// Allows page breaks inside tables that are placed in a `figure`.
///
/// By default Typst sets a `figure` as an unbreakable block; a long table then
/// jumps to the next page as a whole and leaves the previous page partly empty.
/// Usage: `#show: breakable-tables` at the start of the document (or in a scope).
#let breakable-tables(body) = {
  show figure.where(kind: table): set block(breakable: true)
  body
}
