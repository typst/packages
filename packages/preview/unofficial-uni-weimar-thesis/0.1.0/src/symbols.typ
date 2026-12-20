// List of symbols: symbols are registered where they are introduced.

#import "utils.typ": dot-leaders, in-outline, page-number-at

/// Registers a symbol for the list of symbols and prints it in the text.
///
/// `body` is printed instead of `symbol` if it is given:
/// `newsym($chi_S$, [Sears admittance function], body: $chi_S (k)$)`
#let newsym(symbol, description, body: auto) = {
  [#metadata((symbol: symbol, description: description))<uni-weimar-symbol>]
  if body == auto { symbol } else { body }
}

#let symbol-list() = context {
  let rows = ()
  for entry in query(<uni-weimar-symbol>) {
    let loc = entry.location()
    // Skip the copies of headings and captions in lists and page headers.
    if in-outline.at(loc) { continue }
    rows.push(entry.value.symbol)
    rows.push(link(loc, {
      entry.value.description
      dot-leaders
      box(width: 1.55em, align(right, page-number-at(loc)))
    }))
  }
  if rows.len() > 0 {
    block(inset: (left: 1.5em), grid(
      columns: (auto, 1fr),
      column-gutter: 1em,
      row-gutter: 6.1pt,
      ..rows,
    ))
  }
}
