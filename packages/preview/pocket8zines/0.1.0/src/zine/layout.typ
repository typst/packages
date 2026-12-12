/// Layout utilities for~zines.

#let panel-size-state = state("8zines-panel-size", (width: 0pt, height: 0pt))

/// Return value based on~direction.
#let directional(direction, ..args) = {
  let dir = repr(direction)
  let axis = direction.axis()
  return args.at(dir, default: args.at(axis, default: args.at("rest", default: none)))
}

/// Get number of~panel columns for~layout direction.
#let columns-for-direction(direction) = directional(direction, horizontal: 4, vertical: 2)

/// Get number of~panel rows for~layout direction.
#let rows-for-direction(direction) = directional(direction, horizontal: 2, vertical: 4)

/// Custom `layout` that~provides panel size of~a~zine laid~out inside parent container.
#let panel-layout(direction, fn) = layout(size => {
  let panel-size = (
    width: size.width / columns-for-direction(direction),
    height: size.height / rows-for-direction(direction),
  )

  panel-size-state.update(_ => panel-size)

  fn(panel-size)
})

/// Wrap fragments with~panel-sized boxes and~lay~them~out in~linear‑space.
#let fragments-paged(..fragments, panel-size: none, start: 0) = {
  assert(panel-size != none)

  let fragments = fragments.pos()
  assert(
    fragments.len() <= 8,
    message: "Pass at most 8 fragments. " + str(fragments.len()) + " were given.",
  )

  let end = start + 8

  return fragments
    .enumerate()
    .map(((i, fragment)) => (
      start: start + i,
      span: 1,
      fragment: box(width: panel-size.width, height: panel-size.height, fragment),
    ))
}

/// Lay~fragments~out in~linear‑space.
#let fragments-continuous(..fragments, direction: ltr, panel-size: none, start: 0) = {
  assert(panel-size != none)
  let fragments = fragments.pos()

  let end = start + 8

  return fragments
    // Lay out fragments on a continuous roll.
    .fold((start, ()), ((start, roll), it) => {
      let fragment-size = measure(it)
      let span = directional(
        direction,
        horizontal: fragment-size.width / panel-size.width,
        vertical: fragment-size.height / panel-size.height,
      )
      return (
        start + span,
        (..roll, (start: start, span: span, fragment: it)),
      )
    })
    .at(1)
    // Trim the excess.
    .filter(it => it.start < end)
    .map(it => (..it, span: calc.min(end, it.start + it.span) - it.start))
}

/// Convert spans to~two~runs of~4~panels, one~for~each half of~the~page.
#let spans-to-runs(spans) = {
  let spans = spans
    // Shift spans by one to avoid split after 7 and convert to 0..8.
    .map(it => (..it, start: calc.rem-euclid(it.start + 1, 8)))
    // Sort spans by start.
    .sorted(by: (left, right) => left.start <= right.start)

  // If last span overlaps into the front, clone it to the front.
  let spans = {
    let last = spans.at(-1, default: (start: 0, span: 0))
    if last.start + last.span > 8 { ((..last, start: last.start - 8), ..spans) } else { spans }
  }

  // Split spans into two runs.
  let run1 = spans.filter(it => it.start < 4)
  let run2 = spans.filter(it => it.start + it.span > 4 or it.start >= 4)

  return (run1, run2)
}
