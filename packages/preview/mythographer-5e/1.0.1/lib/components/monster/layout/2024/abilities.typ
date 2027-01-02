// The 2024 ability table: two rows of three abilities (two a row in a
// narrow column), each with its score, MOD and SAVE, on shaded cells.
#import "../../../../utils/utils.typ": call-if-fn, to-string
#import "../../utils.typ": capitalize, tls
#import "../../data/enum.typ"

#let mod-of(n) = calc.floor((n - 10) / 2)
#let signed(n) = if n >= 0 { "+" + str(n) } else { str(n) }

/// The ability table: two rows of three abilities, each with score, MOD and SAVE.
#let render-abilities-2024(cfg, body) = {
  let names = enum.ability-modifier-names
  if not names.all(a => a in body) { return }
  let saves = body.at("save", default: none)
  if saves == none { saves = (:) }
  let ab = cfg.abilities
  let head = (
    text(..ab.header.text, tracking: 0.05em, tls("mod-2024")),
    text(..ab.header.text, tracking: 0.05em, tls("save-2024")),
  )
  let group(a) = {
    let score = body.at(a)
    let (score-text, mod, save) = if type(score) == int {
      let m = mod-of(score)
      (str(score), signed(m), if a in saves { saves.at(a) } else { signed(m) })
    } else { (to-string(score.at("special", default: "—")), "—", "—") }
    (
      table.cell(fill: ab.score-fill)[#text(..ab.name.text, call-if-fn(
        ab.name.at("text-style", default: none),
        capitalize(tls(a, t: "short")),
      ))],
      table.cell(fill: ab.score-fill)[#score-text],
      table.cell(fill: ab.mod-fill)[#mod],
      table.cell(fill: ab.mod-fill)[#save],
    )
  }
  // three abilities per row as in the book: from `three-from` wide, and only
  // when they fit (their natural width, all columns `auto`); else two
  let space = ab.at("spacing", default: 0.6em)
  let table-of(per-row, columns) = table(
    columns: columns * per-row,
    column-gutter: (0pt, 0pt, ab.at("mod-gutter", default: 2pt), ab.gutter) * per-row,
    row-gutter: ab.at("row-gutter", default: 1pt),
    stroke: none,
    inset: ab.at("inset", default: (x: 3pt, y: 1.5pt)),
    align: (left, ab.at("score-align", default: center), center, center) * per-row,
    table.header(..range(per-row).map(_ => ([], [], ..head)).flatten().map(c => table.cell(fill: none, c))),
    ..names.map(group).flatten(),
  )
  layout(size => {
    let fits = measure(table-of(3, (auto,) * 4)).width <= size.width
    let per-row = if size.width >= ab.at("three-from", default: 8cm) and fits { 3 } else { 2 }
    block(above: space, below: space, table-of(per-row, ab.at("columns", default: (auto, auto, 1fr, 1fr))))
  })
}
