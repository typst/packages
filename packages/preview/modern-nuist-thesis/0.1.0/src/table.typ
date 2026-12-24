#import "numbering.typ": figure-number

#let in-table-figure = state("nuist-in-table-figure", false)

#let continued-note = context {
  if not in-table-figure.get() { return }
  let fig = query(selector(figure.where(kind: table)).before(here())).last()
  let loc = fig.location()
  let start = query(selector(<nuist-table-header>).after(loc)).first().location()
  if here().page() <= start.page() or fig.numbering == none { return }
  let number = figure-number(table, fig.counter.at(loc).first(), loc)
  let note = if text.lang == "en" [Table #number (continued)] else [续表#number]
  // 不参与列宽计算，窄表中也不折行
  let size = measure(note)
  block(width: 100%, height: size.height + 0.5em, place(top + right, box(width: size.width, note)))
}


#let three-line-table(columns: 1, header: (), align: center + horizon, ..args) = {
  let n = if type(columns) == int { columns } else { columns.len() }
  let thick = 1.5pt + black
  let thin = 0.75pt + black
  table(
    columns: columns,
    align: align,
    stroke: none,
    ..args.named(),
    table.header(
      table.cell(colspan: n, inset: 0pt, align: right)[#metadata(none)<nuist-table-header>#continued-note],
      table.hline(stroke: thick),
      ..header,
      table.hline(stroke: thin),
    ),
    ..args.pos(),
    table.footer(
      table.hline(stroke: thick),
      table.cell(colspan: n, inset: 0pt)[],
    ),
  )
}
