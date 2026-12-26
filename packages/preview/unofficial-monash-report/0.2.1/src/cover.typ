#import "design.typ": *
#import "options.typ": present, date-text
#let balanced(body) = layout(size => {
  let height = measure(block(width: size.width, body)).height
  let low = size.width / 2
  let high = size.width
  for _ in range(12) {
    let middle = (low + high) / 2
    if measure(block(width: middle, body)).height <= height {
      high = middle
    } else { low = middle }
  }
  block(width: high + hairline, body)
})
// The logo at `height`, or narrower when that would overflow its column.
#let logo-box(logo, height) = layout(size => {
  let natural = measure(logo)
  if natural.height > zero and natural.width > zero {
    let ratio = calc.min(height / natural.height, size.width / natural.width)
    scale(x: ratio * full, y: ratio * full, reflow: true, logo)
  } else { logo }
})
#let cover(o) = {
  let fields = ()
  if o.authors.len() == 0 {
    fields += ((o.labels.author, o.author), (o.labels.student-id, o.student-id))
  }
  fields += (
    (o.labels.supervisor, o.supervisor), (o.labels.date, date-text(o.date)),
    (o.labels.word-count, o.word-count),
  )
  fields += o.info
  fields = fields.filter(pair => present(pair.last()))
  let make-bottom(table-scale) = [
    #set text(size: field-size)
    #set par(leading: body-leading)
    #if o.authors.len() > 0 {
      let ids = o.authors.any(person => present(person.at("student-id", default: none)))
      let contributions = o.authors.any(person => present(person.at("contribution", default: none)))
      let cell-size = field-size * table-scale
      let header-inset = (x: table-header-inset.x, y: table-header-inset.y * table-scale)
      let body-inset = (x: table-body-inset.x, y: table-body-inset.y * table-scale)
      let cell(person, key) = {
        let value = person.at(key, default: none)
        text(size: cell-size, if present(value) { value } else { [] })
      }
      let cells = ()
      for person in o.authors {
        cells.push(text(size: cell-size, person.name))
        if ids { cells.push(cell(person, "student-id")) }
        if contributions { cells.push(cell(person, "contribution")) }
      }
      let headers = (o.labels.author,)
      if ids { headers.push(o.labels.student-id) }
      if contributions { headers.push(o.labels.contribution) }
      table(
        align: left, columns: (1fr,) * headers.len(),
        inset: (x, y) => if y == 0 { header-inset } else { body-inset },
        table.header(..headers.map(h => text(size: cell-size, emph(h)))),
        ..cells,
      )
      if fields.len() > 0 { v(group-gap) }
    }
    #if fields.len() > 0 {
      grid(
        columns: (field-label-width, 1fr),
        column-gutter: field-gap, row-gutter: field-row-gap,
        ..fields.map(pair => (
          block(
            above: zero, below: zero, inset: (bottom: field-row-bottom),
            text(style: "italic", fill: monash-grey, pair.first()),
          ),
          block(above: zero, below: zero, inset: (bottom: field-row-bottom), [#pair.last()]),
        )).flatten(),
      )
    }
  ]
  let title-block = [
    #set par(leading: cover-title-leading, justify: false, linebreaks: "optimized")
    #set text(hyphenate: false)
    #if present(o.unit) {
      let unit = text(
        font: o.heading-font, size: unit-size, weight: "bold", fill: o.accent,
        tracking: unit-tracking, upper(o.unit),
      )
      // At least the mock's one-line height; a wrapped unit pushes the title down.
      block(below: cover-gap, layout(size => {
        let height = measure(block(width: size.width, unit)).height
        block(height: calc.max(height, cover-unit-height), unit)
      }))
    }
    #block(inset: (top: cover-title-inset), balanced(text(
      font: o.heading-font, size: cover-title-size, weight: light-weight, fill: o.accent,
      o.title,
    )))
    #if present(o.subtitle) {
      v(cover-gap)
      block(text(size: subtitle-size, style: "italic", fill: monash-grey, o.subtitle))
    }
    #v(cover-gap + cover-rule-gap)
    #notch-rule()
    #if present(o.doc-type) { v(cover-gap); block(text(size: doc-type-size, o.doc-type)) }
  ]
  page(
    paper: o.paper, margin: (x: margin-x, top: cover-top, bottom: margin-bottom),
    header: none, footer: none, numbering: none,
    background: align(bottom, rect(
      width: full, height: cover-band, fill: o.accent, stroke: none,
    )),
    [
      #set par(justify: false)
      #set text(top-edge: compact-top-edge, bottom-edge: zero)
      #if present(o.logo) or present(o.faculty) or present(o.semester) {
        place(top + left, grid(
          columns: (1fr, 1fr), align: bottom,
          if present(o.logo) { logo-box(o.logo, cover-logo-height) },
          align(right, text(
            font: o.heading-font, size: furniture-size, fill: monash-grey,
            (o.faculty, o.semester).filter(present).join(linebreak()),
          )),
        ))
      }
      #layout(size => {
        let title-height = measure(block(width: size.width, title-block)).height
        let lowest = cover-logo-height + cover-gap
        let max-bottom = size.height - lowest - title-height - group-gap
        let chosen = make-bottom(1.0)
        let fields-height = measure(block(width: size.width, chosen)).height
        if fields-height > max-bottom and o.authors.len() > 0 and max-bottom > zero {
          let smallest = make-bottom(cover-table-min-scale)
          if measure(block(width: size.width, smallest)).height <= max-bottom {
            let (low, high) = (cover-table-min-scale, 1.0)
            for _ in range(8) {
              let mid = (low + high) / 2
              if measure(block(width: size.width, make-bottom(mid))).height <= max-bottom {
                low = mid
              } else { high = mid }
            }
            chosen = make-bottom(low)
            fields-height = measure(block(width: size.width, chosen)).height
          } else {
            chosen = smallest
            fields-height = measure(block(width: size.width, chosen)).height
          }
        }
        let free = size.height - title-height - fields-height - group-gap
        if free >= lowest {
          block(width: full, height: size.height, {
            let title-y = calc.min(cover-title-top - cover-top, free)
            place(top + left, dy: title-y, block(width: full, title-block))
            place(top + left, dy: size.height - fields-height, block(width: full, chosen))
          })
        } else {
          // Even at the minimum readable table scale, the details cannot share the cover:
          // flow them after the title onto a following page instead of colliding.
          v(lowest)
          block(width: full, below: group-gap, title-block)
          block(width: full, chosen)
        }
      })
    ],
  )
}
