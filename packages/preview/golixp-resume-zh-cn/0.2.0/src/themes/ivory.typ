#import "base.typ": defaults, document, heading-block, sans, serif
#import "../shared/components.typ": header, contact, portrait, inline-items, wrap-words
#import "../shared/entries.typ": parts, stack, tagged

// 图形以字高为单位，颜色由强调色派生。章节可以改名或调换顺序。
#let section-icon(theme, id) = {
  let accent = theme.accent
  let pale = accent.lighten(36%)
  let mid = accent.lighten(17%)
  if id == "experience" {
    grid(columns: 3, column-gutter: 0.08em, ..(accent, mid, pale).map(fill => rect(
      width: 0.4em, height: 1.2em, radius: (top-left: 100%, bottom-right: 100%), fill: fill,
    )))
  } else if id == "skills" {
    let tile = square.with(size: 0.55em)
    grid(columns: 2, gutter: 0.1em,
      tile(fill: mid, radius: (top-left: 100%)), tile(fill: pale, radius: 50%),
      tile(fill: accent), tile(fill: mid, radius: (bottom-right: 100%)),
    )
  } else if id == "education" {
    let leaf(fill) = curve(
      fill: fill, stroke: none,
      curve.move((0em, 0em)),
      curve.cubic((0.27em, 0em), (0.46em, 0.055em), (0.65em, 0.23em)),
      curve.line((0.65em, 1.2em)),
      curve.cubic((0.46em, 1.025em), (0.27em, 0.97em), (0em, 0.97em)),
      curve.line((0em, 0em)),
    )
    grid(columns: 2, column-gutter: 0.09em, leaf(accent), scale(x: -100%, leaf(pale)))
  } else {
    grid(columns: 1, row-gutter: 0.08em, ..(pale, accent).map(fill => rect(
      width: 1.36em, height: 0.56em, radius: (top-left: 100%, bottom-right: 100%), fill: fill,
    )))
  }
}

#let style-document(theme, body) = {
  set list(
    marker: box(baseline: -0.28em, circle(radius: 0.12em, fill: theme.accent)),
    body-indent: 0.56em, spacing: theme.leading * 1.08,
  )
  show strong: set text(fill: theme.strong)
  document(theme, body)
}

#let contact-list(theme, contacts) = {
  set text(size: 0.95em, fill: theme.ink)
  show link: set text(fill: theme.ink)
  let items = contacts.map(item => box(contact(theme, item)))
  layout(region => {
    let gap = theme.contact-columns.to-absolute()
    let widest = calc.max(..items.map(item => measure(item).width))
    for columns in (items.len(), 2) {
      if widest * columns + gap * (columns - 1) <= region.width {
        return grid(
          columns: (1fr,) * columns, column-gutter: gap, row-gutter: theme.spacing,
          align: left + horizon, ..items,
        )
      }
    }
    items.join(h(1.5em, weak: true))
  })
}

// 姓名与简介按一比二分栏。空间不够或用户定制了页头时，简介另起一段。
#let intro(theme, data, render) = {
  let person = data.profile
  if data.summary in (none, "", []) { return (render.profile)(person) }
  let lead(size) = {
    set par(leading: theme.leading * 0.84, linebreaks: "optimized")
    text(font: theme.summary-font, size: size, weight: 400, fill: theme.strong, data.summary)
  }
  let stacked() = {
    (render.profile)(person)
    block(above: theme.spacing * 1.45, lead(1.16em))
  }
  if person == none or theme.header != header { return stacked() }

  let (photo, photo-width, contacts, ..) = person
  let identity = header(theme, (..person, photo: none, contacts: ()))
  let summary = lead(1.58em)
  if photo != none {
    let width = if photo-width == auto { theme.photo-width } else { photo-width }
    summary = grid(columns: (1fr, width), column-gutter: theme.photo-gap, align: horizon,
      summary, portrait(photo))
  }
  layout(region => {
    let gap = theme.contact-columns / 2
    let width = (region.width - gap.to-absolute()) / 3
    let row = grid(columns: (1fr, 2fr), column-gutter: gap, align: left + horizon, identity, summary)
    if (
      width < 12em.to-absolute()
      or measure(identity, width: width).height > measure(identity, width: region.width).height
      or measure(row, width: region.width).height > 11em.to-absolute()
    ) {
      return stacked()
    }
    block(width: 100%, breakable: false, {
      row
      if contacts.len() > 0 {
        v(theme.spacing * 1.9, weak: true)
        contact-list(theme, contacts)
      }
    })
  })
}

#let section-label(theme, title) = text(
  font: theme.heading-font, size: 1.12em, weight: 500, fill: theme.strong, tracking: 0.01em, title,
)

// 四种图形宽度不同，为它们预留相同的空间，让各节标题的首字对齐。
#let icon-space(theme) = if theme.icons == none { 0pt } else { 1.87em }
#let section-row(theme, id, title) = {
  if theme.icons == none { return title }
  grid(columns: (icon-space(theme), 1fr), align: left + top,
    move(dy: -0.14em, text(size: 0.95em, section-icon(theme, id))), title)
}

#let section-limit(theme) = if theme.section-width == auto { 8em + icon-space(theme) } else { theme.section-width }

#let section(theme, title) = {
  set text(size: theme.size)
  set par(justify: false, leading: theme.leading * 0.7)
  let label = section-label(theme, title)
  heading-block(theme, layout(region => {
    // 分栏时图标和横线由整节布局提供。手写标题和窄版简历使用通栏标题。
    if region.width > section-limit(theme).to-absolute() {
      return block(
        width: 100%, stroke: (top: 0.6pt + theme.rule), inset: (top: theme.spacing),
        section-row(theme, none, label),
      )
    }
    let natural = measure(label).width
    if natural <= region.width { return label }
    // 只多一个字时略缩标题，避免末字单独占一行。
    if natural <= region.width * 1.15 { return text(size: 1em * (region.width / natural), label) }
    wrap-words(region.width, label)
  }), above: 2.3, below: 1.4)
}

#let layout-resume(theme, data, render) = context {
  intro(theme, data, render)
  // 所有章节共用同一栏宽。手动指定的宽度已包含图标和间距。
  let width = section-limit(theme).to-absolute()
  if theme.section-width == auto and theme.section == section {
    let widths = data.sections.map(group => measure(section-label(theme, group.title)).width)
    let label-width = calc.max(4.2em.to-absolute(), ..widths)
    width = calc.min(width, label-width + icon-space(theme).to-absolute())
  }
  for group in data.sections {
    block(above: theme.spacing * 2.25, layout(region => {
      if region.width < width + 28em.to-absolute() {
        return (render.section)(group)
      }
      // 只固定左栏的图形和标题。固定整个单元格会阻止右栏的长经历跨页。
      let side = block(breakable: false, section-row(theme, group.id, heading(level: 1, group.title)))
      let main = {
        for value in group.items {
          (render.item)(value)
          parbreak()
        }
      }
      block(
        width: 100%, stroke: (top: 0.6pt + theme.rule), inset: (top: theme.spacing * 2),
        grid(columns: (width, 1fr), column-gutter: 1.45em, side, main),
      )
    }))
  }
}

#let entry(theme, item) = {
  let (period, label, tags) = parts(
    theme, item, title-size: 1.22em, period-size: 0.88em, subtitle-size: 0.98em, wrap-subtitle: true,
  )
  let row = if period == none { label } else {
    grid(columns: (1fr, auto), column-gutter: 1.1em,
      label, pad(top: 0.12em, text(font: ("DejaVu Sans Mono", theme.font).flatten(), period)),
    )
  }
  block(above: theme.spacing * 2, below: theme.spacing,
    stack(tagged(row, tags, theme), item.body, theme.spacing * 1.05),
  )
}

#let skills(theme, group) = {
  set par(justify: false)
  set text(size: 0.94em)
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  let width = if group.width == auto { theme.side-width } else { group.width }
  block(above: theme.spacing * 1.3, grid(
    columns: (width, 1fr), column-gutter: 1.1em,
    text(fill: theme.strong, weight: "medium", group.category), values,
  ))
}

#let ivory = (
  ..defaults,
  accent: rgb("#141413"), secondary: rgb("#5e5d59"), rule: rgb("#dedcd1"),
  ink: rgb("#30302e"), strong: rgb("#141413"), background: rgb("#faf9f5"),
  display-font: serif(), heading-font: sans, summary-font: serif("LXGW Neo ZhiSong"),
  margin: (x: 1.75cm, top: 2cm, bottom: 1.4cm), leading: 0.91em, spacing: 1.06em,
  name-size: 3.55em, name-tracking: 0.055em, role-gap: 1.28, role-tracking: 0.06em, photo-gap: 2em,
  four-contact-columns: (2, 1), contact-columns: 2.25em, contact-rows: 1.0,
  section-width: auto, side-width: 5.1em,
  decorate-icon: (theme, icon) => { icon; h(0.55em) },
  tag-lighten: 92%, tag-inset: (x: 0.62em, y: 0.26em),
  layout: layout-resume, document: style-document, section: section, entry: entry, skills: skills,
  divider: theme => none,
)
