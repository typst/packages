// Cut lists for boards, pipes and profiles: which part comes from which piece of stock.

/// Assign parts to pieces of stock, longest part first, each into the first piece with room for it.
/// All lengths are plain numbers in one unit of your choice, for example millimetres.
///
/// - stock (int, float): length of one piece of stock.
/// - kerf (int, float): width of the saw cut, lost between two parts.
/// - trim (int, float): length cut off one end of every piece before use.
/// - parts (dictionary): `(name: "Leg", length: 720, quantity: 4)`; `quantity` defaults to 1.
/// -> array
#let plan-cuts(stock: 2400, kerf: 3, trim: 0, ..parts) = {
  assert(stock > 0 and kerf >= 0 and trim >= 0, message: "stock must be positive, kerf and trim cannot be negative")
  let usable = stock - trim
  let queue = ()
  for part in parts.pos() {
    let quantity = part.at("quantity", default: 1)
    assert(part.length > 0, message: "part \"" + part.name + "\" needs a positive length")
    assert(part.length <= usable, message: "part \"" + part.name + "\" is longer than the stock")
    queue += ((name: part.name, length: part.length),) * quantity
  }
  let pieces = ()
  for part in queue.sorted(key: p => -p.length) {
    let target = pieces.position(p => p.left >= part.length)
    if target == none {
      pieces.push((parts: (), left: usable))
      target = pieces.len() - 1
    }
    pieces.at(target).parts.push(part)
    // The cut after the part is lost too, unless the part ends exactly at the end of the piece.
    pieces.at(target).left = calc.max(0, pieces.at(target).left - part.length - kerf)
  }
  pieces
}

/// Colours given to the parts in the order in which they are listed.
#let palette = (
  rgb("#f3c677"), rgb("#a9c5b4"), rgb("#e7a98b"), rgb("#b9c6de"),
  rgb("#d9cf9a"), rgb("#cdb4d0"), rgb("#9fc9cf"), rgb("#d6c2ae"),
)

/// Draw every piece of stock to scale with its parts, saw cuts and leftover.
/// Takes the arguments of `plan-cuts` and these:
///
/// - unit (str): unit written after the lengths.
/// - height (length): height of a drawn piece.
/// - colors (array): fill colours of the parts.
/// -> content
#let cut-diagram(stock: 2400, kerf: 3, trim: 0, unit: "mm", height: 8mm, colors: palette, ..parts) = {
  let names = parts.pos().map(p => p.name)
  let pieces = plan-cuts(stock: stock, kerf: kerf, trim: trim, ..parts)
  layout(size => {
    let scale-to(value) = value / stock * size.width
    for (index, piece) in pieces.enumerate() {
      block(breakable: false, above: 1em, below: 0pt, {
        text(size: 0.8em)[*#(index + 1)* #h(1fr) left over: #calc.round(piece.left, digits: 1) #unit]
        v(0.35em, weak: true)
        box(width: 100%, height: height, stroke: 0.5pt + luma(150), clip: true, {
          place(rect(width: scale-to(trim), height: 100%, fill: luma(210)))
          let start = trim
          for part in piece.parts {
            let width = scale-to(part.length)
            let label = [#part.name #part.length]
            let color = colors.at(calc.rem(names.position(n => n == part.name), colors.len()))
            place(dx: scale-to(start), rect(
              width: width, height: 100%, inset: 0pt, fill: color, stroke: 0.5pt + luma(90),
              align(center + horizon, context {
                set text(size: 0.75em, fill: black)
                if measure(label).width < width - 2pt { label }
              }),
            ))
            start += part.length + kerf
          }
        })
      })
    }
  })
}

/// Table of the parts, with the pieces of stock needed and the share of the stock used.
/// Takes the arguments of `plan-cuts` and these:
///
/// - unit (str): unit written in the heading.
/// - headings (array): headings of the three columns.
/// -> content
#let cut-table(stock: 2400, kerf: 3, trim: 0, unit: "mm", headings: ("Part", "Length", "Quantity"), ..parts) = {
  let pieces = plan-cuts(stock: stock, kerf: kerf, trim: trim, ..parts)
  let used = parts.pos().map(p => p.length * p.at("quantity", default: 1)).sum(default: 0)
  let share = if pieces.len() == 0 { 0 } else { calc.round(used / (stock * pieces.len()) * 100) }
  table(
    columns: (1fr, auto, auto),
    align: (left, right, right),
    stroke: (x, y) => (bottom: 0.5pt + luma(if y == 0 { 90 } else { 210 })),
    table.header(strong(headings.at(0)), strong[#headings.at(1), #unit], strong(headings.at(2))),
    ..parts.pos().map(p => ([#p.name], [#p.length], [#p.at("quantity", default: 1)])).flatten(),
    table.cell(colspan: 3, stroke: none)[#pieces.len() × #stock #unit of stock, #share % used],
  )
}
