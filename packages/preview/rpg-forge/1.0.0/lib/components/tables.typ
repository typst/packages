// Themed tables: reference-table and random-table.
#import "themed.typ": themed
#import "../utils.typ": font-args
#import "dice.typ": entry-weights, dice-ranges, entry-result
#import "../i18n/i18n.typ": translate
#import "../checks/tools.typ": check-type
#import "../frames/backdrop.typ": check-backdrop

// Common settings of all tables of a theme (also applied to plain `table`s by
// the layouts): no lines, striped rows. With `header: true`, the first row is
// the coloured header and the stripes start after it.
#let table-style(theme, header: false) = (
  stroke: none,
  inset: (x: 6pt, y: 4pt),
  fill: (_, y) => {
    if header and y == 0 { theme.colors.primary }
    else if calc.even(y + (if header { 0 } else { 1 })) { theme.colors.table-stripe }
  },
)

#let _table-title(theme, title) = block(below: 0.5em, sticky: true,
  text(..font-args(theme, "heading"), weight: "bold", fill: theme.colors.primary, size: 1.1em, title))

#let _reference-table(theme, title: none, columns: auto, header: none, align: auto, breakable: true, cells) = {
  let style = table-style(theme, header: header != none)
  block(width: 100%, above: 1em, below: 1em, breakable: breakable, {
    if title != none { _table-title(theme, title) }
    let head = if header != none {
      (table.header(..header.map(h => text(..font-args(theme, "heading"), weight: "bold", fill: theme.colors.on-primary, h))),)
    } else { () }
    table(columns: columns, align: align, ..style, ..head, ..cells)
  })
}

// A styled reference table.
//   #reference-table(
//     title: "Difficulties", columns: (auto, 1fr),
//     header: ("DC", "Task"),
//     [10], [Easy], [15], [Hard],
//   )
// `breakable: false` keeps the whole table in one column or page.
#let reference-table(title: none, columns: auto, header: none, align: auto, breakable: true, backdrop: auto, ..cells) = {
  check-type("reference-table.title", title, (str, content), with-none: true)
  check-type("reference-table.header", header, (array,), with-none: true)
  assert(cells.named().len() == 0,
    message: "`reference-table` got unexpected arguments: " + cells.named().keys().join(", "))
  check-backdrop("reference-table.backdrop", backdrop)
  let columns = if columns == auto and header != none { header.len() } else { columns }
  themed("reference-table", _reference-table,
    arguments(title: title, columns: columns, header: header, align: align, breakable: breakable, cells.pos()),
    backdrop: backdrop, framed: false)
}

#let _random-table(theme, dice: "1d6", title: none, breakable: false, entries) = {
  let labels = dice-ranges(dice, entry-weights(dice, entries))
  let rows = labels.zip(entries.map(entry-result)).map(((label, result)) => (strong(label), result)).flatten()
  _reference-table(theme,
    title: title,
    columns: (auto, 1fr),
    header: (dice, translate("result")),
    align: (center, start),
    breakable: breakable,
    rows,
  )
}

// A random table: the dice ranges are computed from the entries.
//   #random-table(dice: "1d6", title: "Encounters",
//     ("Rats", "Skeleton", (2, "Nothing"), "Ghoul", "The lich"))
// An entry is a result, or `(weight, result)` to cover several faces.
// The table is kept in one piece unless `breakable: true`.
#let random-table(dice: "1d6", title: none, breakable: false, backdrop: auto, entries) = {
  check-type("random-table.dice", dice, (str,))
  check-type("random-table.title", title, (str, content), with-none: true)
  check-type("random-table.entries", entries, (array,))
  let _ = entry-weights(dice, entries) // fails early with a clear message
  check-type("random-table.breakable", breakable, (bool,))
  check-backdrop("random-table.backdrop", backdrop)
  themed("random-table", _random-table, arguments(dice: dice, title: title, breakable: breakable, entries),
    backdrop: backdrop, framed: false)
}
