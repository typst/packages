#import "../state.typ": (
  appendix-group-start, bibliography-start, footer-text, page-format, section,
  sections,
)
#import "../utils.typ": styled
#import "breaks.typ": is-blank

#let footer-gap-em = 0.2em
#let footer-line-gap-em = 0.6em
#let footer-line = 0.5pt + luma(160)

/// Select a number position for a page in context.
///
/// - cfg: Document options with resolved page number settings.
/// - sec: Document part at this page.
///
/// Return an alignment, or `none` if this page has no printed number.
#let number-position(cfg, sec) = {
  let opts = cfg.page-numbers
  if sec == sections.cover { return none }
  if sec == sections.front { return opts.front }
  let pos = if sec == sections.back and opts.appendix != auto {
    opts.appendix
  } else { opts.body }
  if pos == opts.chapter-start { return pos }
  let page = here().page()
  let opens = if sec == sections.back and opts.appendix != auto {
    query(appendix-group-start).any(m => m.location().page() == page)
  } else {
    query(heading.where(level: 1).or(bibliography-start)).any(m => (
      m.location().page() == page
    ))
  }
  if opens { opts.chapter-start } else { pos }
}

#let page-number(cfg, sec, size: auto) = text(
  size: if size == auto { cfg.text.size } else { size },
  numbering(page-format(cfg, sec), counter(page).get().first()),
)

#let page-header(cfg) = context {
  if is-blank(cfg) { return none }
  let sec = section.get()
  let pos = number-position(cfg, sec)
  if pos != none and pos.y == top {
    let x = if pos.x == none { center } else { pos.x }
    let num = page-number(cfg, sec)
    let edge = cfg.page-numbers.edge
    if edge == auto { align(x, num) } else {
      place(top + x, dy: edge, num)
    }
  }
}

// a bottom number joins the text row if its place there is free. Otherwise it goes below.
#let default-footer(style, pos, it, row-number) = {
  let style = style
  let with-line = style.remove("line")
  let x = if pos == none or pos.x == none { center } else { pos.x }
  let slots = ((left, it.left), (center, it.center), (right, it.right))
  let has-text = slots.any(((_, val)) => val != none)
  let joins = it.number != none and has-text and (x, none) in slots
  if joins {
    slots = slots.map(((at, val)) => (
      at,
      if at == x { row-number } else { val },
    ))
  }

  if with-line and (has-text or it.number != none) {
    line(length: 100%, stroke: footer-line)
    v(footer-line-gap-em, weak: true)
  }
  if has-text {
    let has-center = slots.at(1).last() != none
    let used = slots.filter(((_, val)) => has-center or val != none)
    grid(
      columns: used.map(((at, _)) => if at == x and joins { auto } else {
        1fr
      }),
      align: used.map(((at, _)) => at + bottom),
      ..used.map(((_, val)) => [#styled(style, val)]),
    )
  }
  if it.number != none and not joins {
    if has-text { v(footer-gap-em) }
    align(x, it.number)
  }
}

#let page-footer(cfg) = context {
  let sec = section.get()
  if sec == sections.cover or is-blank(cfg) { return none }
  set par(first-line-indent: 0pt)

  let pos = number-position(cfg, sec)
  let style = cfg.footer
  let hook = style.remove("render")
  let left = style.remove("left")
  let val = footer-text.get()
  let args = (
    number: if pos != none and pos.y == bottom { page-number(cfg, sec) },
    left: if val == none { left } else { val },
    center: style.remove("center"),
    right: style.remove("right"),
    part: sec,
  )
  let row-number = if args.number != none {
    page-number(cfg, sec, size: style.size)
  }
  let body = if hook == auto {
    default-footer(style, pos, args, row-number)
  } else {
    hook(args)
  }
  let edge = cfg.page-numbers.edge
  if hook != auto or edge == auto or args.number == none { body } else {
    place(bottom, dy: -edge, block(width: 100%, spacing: 0pt, body))
  }
}
