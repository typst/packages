#import "design.typ": *
#import "options.typ": present
#import "labels.typ": default-labels
#import "inline.typ": word-groups, render-groups
#import "sanitize.typ": sanitize-head
#let config = state("unofficial-monash-report-config", none)
#let in-outline = state("unofficial-monash-report-outline", false)
#let title-pages() = {
  query(metadata)
    .filter(m => type(m.value) == dictionary and m.value.at("monash-title-page", default: false))
    .map(m => m.location().page())
}
#let assignment-instance(location) = title-pages().filter(p => p <= location.page()).len()
#let current-config() = {
  let value = config.get()
  if value == none {
    (
      mode: "assignment", accent: monash-blue,
      labels: default-labels, show-marks: true, question-box: true,
      heading-font: resolve-font(auto, heading-fonts),
      math-font: resolve-font(auto, math-fonts),
    )
  } else { value }
}
// Character-level fallback when a single text word overflows `width`.
#let truncate-single(group, width) = {
  if group.any(token => token.text == none) { return none }
  let total = group.map(token => token.text.clusters().len()).sum(default: 0)
  let render(count) = {
    let left = count
    let out = ()
    for token in group {
      if left <= 0 { break }
      let clusters = token.text.clusters()
      let take = calc.min(left, clusters.len())
      out.push((token.wrap)(clusters.slice(0, take).join(default: "")))
      left -= take
    }
    out.join()
  }
  let fits(count) = measure(render(count) + "…").width <= width
  let (low, high) = (0, total)
  while low < high {
    let middle = calc.ceil((low + high) / 2)
    if fits(middle) { low = middle } else { high = middle - 1 }
  }
  if low > 0 { render(low) + "…" } else { none }
}
// Fit furniture text on one line of `width`, preserving inline formatting and maths.
// Overlong content is cut after a whole word (or a character for one long word) with
// an ellipsis; unbreakable non-text content is clipped instead.
#let one-line(body, width) = {
  let natural = measure(body).width
  if natural <= width { return body }
  let groups = word-groups(body)
  if groups.len() == 0 { return box(width: width, clip: true, box(width: natural, body)) }
  let fits(count) = measure(render-groups(groups.slice(0, count)) + "…").width <= width
  let (low, high) = (0, groups.len())
  while low < high {
    let middle = calc.ceil((low + high) / 2)
    if fits(middle) { low = middle } else { high = middle - 1 }
  }
  if low > 0 {
    render-groups(groups.slice(0, low)) + "…"
  } else {
    let partial = truncate-single(groups.first(), width)
    if partial != none { partial } else {
      box(width: width, clip: true, box(width: natural, body))
    }
  }
}
#let furniture(
  o, left-text, right-text, top-rule: false, left-prefix: none,
  left-hloc: none, right-hloc: none, left-keep-ctx: false, right-keep-ctx: false,
) = {
  set text(
    top-edge: compact-top-edge, bottom-edge: zero, font: o.heading-font,
    size: furniture-size, fill: monash-grey, hyphenate: false,
  )
  show math.equation: set text(font: o.at("math-font", default: resolve-font(auto, math-fonts)))
  set par(justify: false, leading: zero)
  show linebreak: [ ]
  show footnote: none
  let left-clean = sanitize-head(left-text, hloc: left-hloc, keep-context: left-keep-ctx)
  let right-clean = sanitize-head(right-text, hloc: right-hloc, keep-context: right-keep-ctx)
  let prefix-clean = if left-prefix != none { sanitize-head(left-prefix) } else { none }
  // Each side keeps to one line. A side shorter than half the width leaves the rest
  // to the other side; otherwise both get half.
  let row = layout(size => {
    let available = size.width - furniture-gap
    let left-full = if prefix-clean != none { [#prefix-clean#left-clean] } else { [#left-clean] }
    let left-width = measure(left-full).width
    let right-width = measure([#right-clean]).width
    let widths = if left-width + right-width <= available or left-width <= available / 2 {
      (left-width, available - left-width)
    } else if right-width <= available / 2 {
      (available - right-width, right-width)
    } else { (available / 2, available / 2) }
    let left-cell = if prefix-clean == none or left-width <= widths.first() {
      one-line(left-full, widths.first())
    } else {
      let prefix-width = measure([#prefix-clean]).width
      if widths.first() - prefix-width > measure("…").width {
        [#prefix-clean#one-line([#left-clean], widths.first() - prefix-width)]
      } else {
        one-line(left-full, widths.first())
      }
    }
    grid(
      columns: widths, column-gutter: furniture-gap,
      align(left, left-cell),
      align(right, one-line([#right-clean], widths.last())),
    )
  })
  let rule = line(length: full, stroke: hairline + monash-grey-mid)
  if top-rule {
    stack(spacing: furniture-gap, rule, row)
  } else {
    stack(spacing: furniture-gap, row, rule)
  }
}
// The level-1 heading named in the running head at `location`: the first on that
// page, else the last before it. Outline titles (such as "Contents") are skipped.
#let current-chapter(location) = {
  let headings = query(heading.where(level: 1))
    .filter(item => item.location().page() <= location.page())
    .filter(item => not in-outline.at(item.location()))
  let on-page = headings.filter(item => item.location().page() == location.page())
  if on-page.len() > 0 { on-page.first() } else { headings.at(-1, default: none) }
}
#let running-head(o) = context {
  if o.mode == "assignment" {
    let pages = title-pages()
    if here().page() > 1 and here().page() not in pages {
      let inst = pages.filter(p => p <= here().page()).len()
      let author-clean = sanitize-head(o.author, hloc: ("author", inst))
      let id-clean = sanitize-head(o.student-id, hloc: ("student-id", inst))
      let author = if present(o.author) and present(o.student-id) {
        [#author-clean (#id-clean)]
      } else if present(o.author) {
        author-clean
      } else if present(o.student-id) {
        id-clean
      }
      furniture(o, o.short-title, author, left-keep-ctx: true)
    }
  } else {
    let item = current-chapter(here())
    let prefix = if item != none and item.numbering != none {
      [#numbering(item.numbering, ..counter(heading).at(item.location()))#h(number-gap)]
    }
    let current = if item != none { item.body }
    let hloc = if item != none { item.location() }
    furniture(
      o, current, o.short-title, left-prefix: prefix, left-hloc: hloc, right-keep-ctx: true,
    )
  }
}
#let footer(o) = context furniture(
  o, o.short-title, counter(page).display(), top-rule: true, left-keep-ctx: true,
)
#let page-style(o, body) = {
  set page(
    paper: o.paper, margin: (x: margin-x, top: margin-top, bottom: margin-bottom),
    numbering: "1", number-align: right,
    header-ascent: header-ascent, footer-descent: footer-descent,
    header: running-head(o), footer: footer(o),
  )
  show outline: it => {
    in-outline.update(true)
    it
    in-outline.update(false)
  }
  body
}
