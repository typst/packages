#import "base.typ": defaults, document, flow, heading-block, sans
#import "../shared/components.typ": contact, portrait, inline-items, wrap-words
#import "../shared/entries.typ": linked-title, stack

#let style-document(theme, body) = {
  set list(
    marker: box(baseline: -0.26em, circle(radius: 0.115em, fill: theme.accent)),
    body-indent: 0.6em, spacing: theme.leading * 1.05,
  )
  set par(linebreaks: "optimized")
  show strong: set text(fill: theme.accent)
  document(theme, body)
}

// 分栏只依赖章节 id。两栏分别跨页，标题与条目沿用公开的渲染函数。
#let layout-resume(theme, data, render) = {
  let side = data.sections.filter(s => s.id in theme.sidebar-sections)
  let main = data.sections.filter(s => s.id not in theme.sidebar-sections)
  let summary = if data.summary not in (none, "", []) {
    block(above: theme.spacing * 1.65, below: theme.spacing * 2.1, layout(region => {
      // 只有略超一行的简介才缩小字号，避免末尾一两个字单独成行。
      let lead(size) = text(size: size, weight: 500, fill: theme.strong, data.summary)
      let width = measure(lead(1.32em)).width
      let fit = region.width < width and width <= region.width * 1.15
      set par(leading: 1.08em, justify: false)
      lead(if fit { 1.32em * (region.width / width) } else { 1.32em })
    }))
  }
  layout(region => {
    let width = theme.sidebar-width
    if type(width) == fraction {
      width = (region.width - theme.gutter.to-absolute()) * (width / (width + 1fr))
    } else {
      width = measure(box(width: width), width: region.width).width
    }
    if (
      (data.profile == none and side.len() == 0) or (summary == none and main.len() == 0)
      or width < 10em.to-absolute() or region.width - width - theme.gutter.to-absolute() < 20em.to-absolute()
    ) {
      return flow(theme, (..data, summary: summary), render)
    }
    grid(
      columns: (width, 1fr), column-gutter: theme.gutter,
      grid.cell(breakable: true, {
        set par(justify: false)
        (render.profile)(data.profile)
        for section in side { (render.section)(section) }
      }),
      grid.cell(breakable: true, {
        summary
        for section in main { (render.section)(section) }
      }),
    )
  })
}

// 姓名的 UTF-8 字节给出初值。为五行各生成三个色块，再沿中轴镜像。
#let avatar(theme, name) = {
  let key = if type(name) == str { name } else if name.func() == text { name.text } else { repr(name) }
  let seed = array(bytes(key)).fold(5381, (n, b) => calc.rem(n * 33 + b, 65536))
  let shades = (92%, 92%, 56%, 24%, 0%).map(level => theme.accent.lighten(level))
  let tiles = ()
  for _ in range(15) {
    seed = calc.rem(seed * 25173 + 13849, 65536)
    tiles.push(shades.at(calc.quo(seed * shades.len(), 65536)))
  }
  grid(columns: 5, gutter: 0.07em, ..range(25).map(i => {
    let x = calc.rem(i, 5)
    let fill = tiles.at(3 * calc.quo(i, 5) + calc.min(x, 4 - x))
    square(size: 0.64em, radius: 0.09em, fill: fill)
  }))
}

#let condensed-fonts = ("Glow Sans SC", ..sans)

// 仅为默认展示字体选择窄体字宽，保留自定义字体的原始宽度。
#let display-text(font, ..args) = {
  set text(stretch: 75%) if font == condensed-fonts
  text(font: font, ..args)
}

#let identity-block(theme, person) = {
  let (name, role, details, ..) = person
  let display(size) = display-text(theme.display-font, size: size, weight: 900, fill: theme.strong, {
    show regex("\\p{Han}+"): set text(tracking: theme.name-tracking)
    name
  })
  layout(region => {
    let natural = measure(display(theme.name-size)).width
    let fit(width) = {
      if natural <= width { return display(theme.name-size) }
      let size = theme.name-size * calc.max(0.54, width / natural)
      par(linebreaks: "simple", leading: theme.leading * 0.65, wrap-words(width, display(size)))
    }
    if person.photo == none and theme.icons != none and theme.avatar != none {
      let mark = (theme.avatar)(theme, name)
      let room = region.width - measure(mark).width - 1.15em.to-absolute()
      // 不为图案挤压长姓名。宽页头中让图案紧随姓名。
      if room >= natural * 0.75 {
        let first = if region.width >= 24em.to-absolute() { auto } else { 1fr }
        return grid(columns: (first, auto), align: left + horizon, column-gutter: 1.15em, fit(room), mark)
      }
    }
    fit(region.width)
  })
  if role != none {
    v(theme.spacing * 1.75, weak: true)
    display-text(theme.display-font, size: 1.29em, weight: 600, tracking: theme.role-tracking, fill: theme.strong, role)
  }
  if details.len() > 0 {
    v(theme.spacing * 1.56, weak: true)
    inline-items(theme, details)
  }
}

#let contact-list(theme, items) = {
  for item in items {
    block(spacing: theme.spacing * 1.22, layout(region => {
      let value = contact(theme, item)
      if measure(value).width <= region.width { return value }
      // 地址过长时优先在分隔符后折行，并让续行与图标右侧的文字对齐。
      let icon = type(item) == dictionary and item.at("icon", default: none) != none and theme.icons != none
      let indent = if icon { theme.icon-width } else { 0pt }
      show regex("[/@._-]"): it => it + "\u{200b}"
      par(hanging-indent: indent, linebreaks: "simple", wrap-words(region.width - indent.to-absolute(), value))
    }))
  }
}

#let header(theme, person) = layout(region => {
  set par(justify: false, leading: theme.leading * 0.8)
  show link: set text(fill: theme.ink)
  let wide = region.width >= 24em.to-absolute()
  let theme = if person.photo != none and not wide { (..theme, spacing: theme.spacing * 0.7) } else { theme }
  let photo = if person.photo != none {
    let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
    block(width: width, portrait(person.photo))
  }
  let identity = identity-block(theme, person)
  let contacts = contact-list(theme, person.contacts)
  let gap = theme.spacing * 1.65
  // 手写正文或退回单栏时，充足的横向空间可容纳照片、姓名和联系方式。
  let info = if photo == none { identity } else if wide {
    grid(columns: (auto, 1fr), column-gutter: gap, align: left + horizon, photo, identity)
  } else {
    block(below: gap, breakable: false, sticky: true, photo)
    identity
  }
  if person.contacts.len() == 0 {
    info
  } else if region.width >= 42em.to-absolute() {
    grid(columns: (1fr, 34%), column-gutter: gap, align: left + horizon, info, contacts)
  } else {
    info
    v(theme.spacing * 1.75, weak: true)
    line(length: 100%, stroke: 0.5pt + theme.rule)
    v(theme.spacing * 1.72, weak: true)
    contacts
  }
})

#let section(theme, title) = {
  let label = display-text(
    theme.heading-font, fill: theme.strong, size: 1.5em, weight: 800, tracking: 0.035em, title,
  )
  heading-block(theme, layout(region => {
    set par(justify: false)
    label
    v(1.05em, weak: true)
    let width = calc.min(region.width, measure(label).width)
    grid(columns: (width, 1fr), align: horizon,
      line(length: 100%, stroke: 2pt + theme.accent),
      line(length: 100%, stroke: 0.6pt + theme.rule),
    )
  }), above: 2.62, below: 1.52)
}

// 每个关键词独立换行。超过整栏宽度的词在标签内折行。
#let tag-list(theme, items, width) = {
  let tag = box.with(fill: theme.accent.lighten(theme.tag-lighten), radius: 0.38em, inset: theme.tag-inset)
  items.map(item => {
    let value = text(fill: theme.accent, size: 0.92em, weight: 550, item)
    if measure(tag(value)).width <= width { return tag(value) }
    tag(width: 100%, layout(area => wrap-words(area.width, value)))
  }).join(h(0.4em, weak: true))
}

#let entry-title(theme, item) = layout(region => {
  set par(justify: false, leading: theme.leading * 0.83)
  let name = linked-title(theme, item, 1.32em)
  let width = measure(name).width
  let date = if item.period != none {
    text(font: ("Sarasa Mono SC", "DejaVu Sans Mono", theme.font).flatten(), size: 0.92em,
      fill: theme.secondary, number-width: "tabular", item.period)
  }
  let gap = theme.spacing * 0.88
  if width > region.width { wrap-words(region.width, name) } else { name }
  if date != none {
    if width + measure(date).width + 1em.to-absolute() <= region.width {
      h(1fr)
    } else { v(gap, weak: true) }
    date
  }
  let details = (item.subtitle, item.location).filter(value => value != none)
  let meta = if details.len() > 0 {
    text(fill: theme.secondary, details.join((theme.separator)(theme)))
  }
  if meta != none {
    v(gap, weak: true)
    meta
  }
  if item.tags.len() > 0 {
    let tags = tag-list(theme, item.tags, region.width)
    if meta != none and measure(meta).width + measure(tags).width + 1em.to-absolute() <= region.width {
      h(1em)
    } else { v(gap, weak: true) }
    tags
  }
})

#let entry(theme, item) = block(
  above: theme.spacing * 1.75, below: theme.spacing * 2.55,
  stack(entry-title(theme, item), item.body, theme.spacing * 1.08),
)

#let skills(theme, group) = {
  set par(justify: false)
  let label = text(fill: theme.strong, size: 1.08em, weight: "bold", group.category)
  let values = if type(group.items) == array {
    layout(region => {
      set par(leading: theme.leading * 0.66)
      tag-list(theme, group.items, region.width)
    })
  } else { group.items }
  block(above: theme.spacing * 2, layout(region => {
    if group.width == auto and region.width < 24em.to-absolute() {
      stack(label, values, theme.spacing * 0.86)
    } else {
      let width = if group.width == auto { theme.side-width } else { group.width }
      grid(columns: (width, 1fr), column-gutter: 1em, label, values)
    }
  }))
}

#let pine = (
  ..defaults,
  accent: rgb("#13743b"), secondary: rgb("#576370"), rule: rgb("#cbd3d9"),
  ink: rgb("#303942"), strong: rgb("#18212a"),
  font: ("Sarasa UI SC", ..sans), display-font: condensed-fonts,
  size: 10pt, margin: (x: 1.52cm, top: 2.16cm, bottom: 1.64cm),
  leading: 1.12em, spacing: 1.3em, justify: true,
  name-size: 3.48em, name-tracking: 0.055em, role-tracking: 0.02em,
  side-width: 6em, sidebar-width: 27%, sidebar-sections: ("skills",), gutter: 2.45em, avatar: avatar,
  tag-inset: (x: 0.48em, y: 0.3em), tag-lighten: 89%,
  icon-width: 1.57em, decorate-icon: (theme, icon) => box(width: theme.icon-width, icon),
  separator: theme => h(0.58em) + [·] + h(0.58em),
  document: style-document, layout: layout-resume, header: header, section: section, entry: entry, skills: skills,
)
