#let supplementary-heading(title) = {
  set heading(numbering: none, outlined: false, bookmarked: true)
  show heading: it => block(
    width: 100%,
    above: 1.8em,
    below: 1.2em,
    sticky: true,
    align(center, text(size: 0.86em, weight: "bold", upper(it.body))),
  )
  heading(title)
}

#let top-rule(stroke: 0.8pt + black, ..args) = table.hline(stroke: stroke, ..args)
#let mid-rule(stroke: 0.5pt + black, ..args) = table.hline(stroke: stroke, ..args)
#let bottom-rule = top-rule
#let cmid-rule(stroke: 0.35pt + black, ..args) = table.hline(stroke: stroke, ..args)

#let is-element(value, element) = type(value) == content and value.func() == element

#let booktabs-table(
  columns: auto,
  align: auto,
  inset: auto,
  column-gutter: 1em,
  row-gutter: 0pt,
  stroke: none,
  ..args,
) = {
  let cells = args.pos()
  if cells.len() == 0 { return none }

  let ruled(value) = is-element(value, table.hline)
  // Keep both rules inside the header so they repeat on subsequent pages.
  if is-element(cells.first(), table.header) {
    let options = cells.first().fields()
    let header = options.remove("children")
    if header.len() > 0 {
      if not ruled(header.first()) { header.insert(0, top-rule()) }
      if not ruled(header.last()) and not ruled(cells.at(1, default: none)) {
        header.push(mid-rule())
      }
    }
    cells.first() = table.header(..options, ..header)
  } else if not ruled(cells.first()) {
    cells.insert(0, top-rule())
  }

  if is-element(cells.last(), table.footer) {
    let options = cells.last().fields()
    let footer = options.remove("children")
    if footer.len() > 0 and not ruled(footer.last()) { footer.push(bottom-rule()) }
    cells.last() = table.footer(..options, ..footer)
  } else if not ruled(cells.last()) {
    cells.push(bottom-rule())
  }

  set par(first-line-indent: 0pt, justify: false, leading: 0.4em)
  table(
    columns: columns, align: align,
    inset: if inset == auto { (x: 0pt, y: 0.43em) } else { inset },
    column-gutter: column-gutter, row-gutter: row-gutter, stroke: stroke,
    ..args.named(), ..cells,
  )
}

#let table-note(body, width: 100%) = {
  block(width: width, above: 0.6em, below: 0pt, {
    set text(size: 0.88em)
    set par(first-line-indent: 0pt, leading: 0.5em, spacing: 0.5em, justify: false)
    align(left, body)
  })
}

#let figure-note = table-note

#let statements = (
  "Theorem",
  "Proposition",
  "Lemma",
  "Corollary",
  "Assumption",
  "Definition",
  "Remark",
)
#let theorem-kinds = statements.map(name => "crisp-econ-" + lower(name))

// A distinct figure kind gives each environment its own native counter and label.
#let statement(name, title: none, numbered: true, body) = {
  let kind = "crisp-econ-" + lower(name)
  figure(
    kind: kind,
    supplement: name,
    outlined: false,
    numbering: if numbered { "1" },
    {
      let label = [#name#if numbered { [~#context counter(figure.where(kind: kind)).display("1")] }]
      let style = if name == "Remark" { emph } else { strong }
      let head = [#style(label)#if title != none { [ (#title)] }#style[.]]
      let italic = name in ("Theorem", "Proposition", "Lemma", "Corollary")
      [#head#h(0.45em)#if italic { emph(body) } else { body }]
    },
  )
}

#let theorem = statement.with("Theorem")
#let proposition = statement.with("Proposition")
#let lemma = statement.with("Lemma")
#let corollary = statement.with("Corollary")
#let assumption = statement.with("Assumption")
#let definition = statement.with("Definition")
#let remark = statement.with("Remark")

#let proof(title: none, qed: sym.square.stroked, body) = {
  block(width: 100%, above: 0.85em, below: 1.2em, {
    let title = if title == none { [Proof] } else { title }
    let end = if qed != none { [#h(1fr)#box(qed)] }
    [#emph[#title.]#h(0.45em)#body#end]
  })
}
