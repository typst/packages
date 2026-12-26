#import "design.typ": *
#import "options.typ": present, date-text
#import "labels.typ": labelled
#import "cover.typ": logo-box
#import "page.typ": assignment-instance
#import "ast.typ": has-context
#import "sanitize.typ": capture-contexts
#let titleblock(o) = {
  set text(top-edge: compact-top-edge, bottom-edge: zero)
  set par(justify: false, leading: title-leading)
  v(first-page-top - margin-top, weak: false)
  metadata((monash-title-page: true))
  let items = ()
  if present(o.author) {
    let author = if has-context(o.author) {
      context capture-contexts(("author", assignment-instance(here())), o.author)
    } else { o.author }
    items.push(text(weight: "bold", fill: monash-black, author))
  }
  if present(o.student-id) {
    let sid = if has-context(o.student-id) {
      context capture-contexts(("student-id", assignment-instance(here())), o.student-id)
    } else { o.student-id }
    items.push(sid)
  }
  if present(o.tutor) { items.push(labelled(o.labels.tutor, o.tutor)) }
  if present(o.date) { items.push(date-text(o.date)) }
  items += o.info.filter(present)
  if present(o.logo) or present(o.unit) or present(o.semester) {
    block(width: full, below: title-gap)[
      #grid(
        columns: (1fr, 1fr), align: bottom,
        block(height: assignment-logo-height, if present(o.logo) {
          logo-box(o.logo, assignment-logo-height)
        }),
        align(right, text(
          top-edge: body-top-edge, bottom-edge: furniture-bottom-edge, hyphenate: false,
          font: o.heading-font, size: furniture-size, fill: monash-grey,
          (o.unit, o.semester).filter(present).join(linebreak()),
        )),
      )
    ]
  }
  block(
    above: zero, inset: (top: assignment-title-inset),
    below: if items.len() > 0 { byline-gap } else { zero },
    text(
      top-edge: title-top-edge, bottom-edge: title-bottom-edge, hyphenate: false,
      font: o.heading-font, size: assignment-title-size, weight: light-weight,
      fill: o.accent, o.title,
    ),
  )
  if items.len() > 0 {
    block(above: zero, below: zero, text(
      top-edge: body-top-edge, bottom-edge: body-bottom-edge,
      font: o.heading-font, size: byline-size, fill: monash-grey, items.join([ · ]),
    ))
  }
  v(rule-gap)
  notch-rule()
  v(first-question-gap - notch-depth - question-above)
}
