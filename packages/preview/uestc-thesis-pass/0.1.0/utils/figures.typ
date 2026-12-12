#import "metrics.typ": texpt

#let caption-line(body, graduate) = layout(size => {
  let inset = if graduate { 0pt } else { 42 * texpt }
  let long = measure(body).width > size.width - 2 * inset
  if graduate and long { inset = 4 * 10.5pt }
  block(width: 100%, inset: (x: inset), above: 0pt, below: 0pt)[
    #set align(if long { left } else { center })
    #set par(justify: long, first-line-indent: 0pt, hanging-indent: 0pt)
    #body
  ]
})

#let render-caption(config, caption) = context {
  set block(above: 0pt, below: 0pt)
  let data = caption.body
  let graduate = config.doctype != "bachelor"
  let number = if caption.numbering == none { [] } else {
    caption.counter.display(caption.numbering)
  }
  let prefix = if caption.numbering == none { [] } else {
    [#caption.supplement#h(0.25em)#number#caption.separator]
  }
  if (
    data.func() == metadata
      and type(data.value) == dictionary
      and data.value.at("kind", default: none) == "uestc-caption"
  ) {
    let value = data.value
    if value.title != none { caption-line([#prefix#value.title], graduate) }
    if value.english != none {
      let prefix = if caption.numbering == none { [] } else {
        [#value.prefix#h(0.25em)#number#caption.separator]
      }
      caption-line([#prefix#value.english], graduate)
    }
  } else { caption-line([#prefix#data], graduate) }
}

// Both captions share a counter; references and outlines use the Chinese title.
#let bilingual-figure(
  kind,
  body,
  caption: none,
  caption-en: none,
  label: none,
  ..args,
) = {
  let is-table = kind == table
  let title = metadata((
    kind: "uestc-caption",
    title: caption,
    english: caption-en,
    prefix: if is-table { "Table" } else { "Figure" },
  ))
  let result = figure(
    body,
    kind: kind,
    supplement: if is-table { [表] } else { [图] },
    caption: if caption != none or caption-en != none {
      figure.caption(position: if is-table { top } else { bottom }, title)
    },
    ..args,
  )
  if label != none { [#result#label] } else { result }
}

#let thesis-figure = bilingual-figure.with(image)
#let thesis-table = bilingual-figure.with(table)

#let three-line-table(columns: 3, header: (), doctype: "master", ..args) = {
  set table(
    stroke: none,
    inset: if doctype == "bachelor" { (x: 6 * texpt, y: 2.05 * texpt) } else {
      (x: 8pt, y: 3pt)
    },
    align: center + horizon,
  )
  let outer = if doctype == "bachelor" { 0.9 * texpt } else { 1.5pt }
  let inner = if doctype == "bachelor" { 0.5 * texpt } else { 0.75pt }
  table(
    columns: columns,
    table.hline(stroke: outer),
    table.header(..header, table.hline(stroke: inner)),
    ..args, table.hline(stroke: outer)
  )
}
