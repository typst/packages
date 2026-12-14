#import "base.typ": defaults, document, flow, heading-block, sans
#import "../shared/components.typ": balanced-row, contact, inline-items, portrait, wrap-words
#import "../shared/entries.typ": linked-title, stack

// text.font 返回小写的族名。仅对默认组合中的中文调整 MiSans VF 的字重轴，
// 让 Inter 和回退的静态 Noto 仍按原有的 text.weight 选字。
#let default-fonts = ((name: "inter", covers: "latin-in-cjk"), "misans", ..sans.map(lower))
#let chinese-text = regex("[\\p{Han}，。！？、：；（）《》【】]+")
#let apply-misans-weight(it, bold: false) = context {
  if text.font != default-fonts or "wght" in text.variations { return it }
  let weights = (regular: 330, medium: 450, semibold: 520, bold: 630)
  let weight = if bold { weights.bold } else { weights.at(str(text.weight), default: none) }
  if weight == none { it } else { text(variations: (wght: weight), it) }
}

#let style-document(theme, body) = {
  set page(footer: context {
    if counter(page).final().first() > 1 {
      align(right, text(font: theme.font, size: theme.size * 0.86, fill: theme.secondary, number-width: "tabular",
        counter(page).display("1 / 1", both: true)))
    }
  })
  set list(
    marker: box(baseline: -0.24em, circle(radius: 0.125em, fill: theme.ink)),
    body-indent: 0.62em, spacing: theme.leading * 1.07,
  )
  show strong: set text(fill: theme.strong)
  show chinese-text: apply-misans-weight
  // strong 的字重增量不体现在上下文的 text.weight 中。
  show strong: it => {
    show chinese-text: apply-misans-weight.with(bold: true)
    it
  }
  document(theme, body)
}

// 只对略超一行的短标题和简介微调字号，避免单字、城市或外链箭头单独成行。
#let fit-text(width, value) = {
  let natural = measure(value).width
  if natural <= width { value }
  else if natural <= width * 1.1 { text(size: 1em * (width / natural), value) }
  else { wrap-words(width, value) }
}

// 姓名和求职方向共用基线。空间不足时，先让补充信息换行，再让职位换行。
#let identity-block(theme, person) = layout(region => {
  let (name, role, details, photo, ..) = person
  let display(size) = text(size: size, font: theme.display-font, weight: 700, fill: theme.strong, name)
  let scale = if photo == none { 1 } else { 0.89 }
  let size = theme.name-size * scale
  let line = display(size)
  let width = measure(line).width
  if width > region.width {
    line = wrap-words(region.width, display(size * calc.max(0.6, region.width / width)))
  }
  if role != none {
    let job(size) = text(size: size, fill: theme.secondary, role)
    let both = line + h(theme.spacing * theme.role-gap) + job(theme.role-size * scale)
    if measure(both).width <= region.width {
      line = both
    } else {
      line
      v(theme.spacing, weak: true)
      line = wrap-words(region.width, job(1.52em))
    }
  }
  line
  if details.len() == 0 { return }
  let facts = text(size: 0.95em, fill: theme.secondary, details.join((theme.separator)(theme)))
  if measure(line).width + measure(facts).width + 1.2em.to-absolute() <= region.width {
    h(1fr)
    facts
  } else {
    v(theme.spacing * 0.97, weak: true)
    text(size: 0.95em, fill: theme.secondary, inline-items(theme, details))
  }
})

// 圆角底色表示整项可点击。长地址在分隔符后折行，续行与文字对齐。
#let contact-list(theme, contacts) = {
  set text(size: 0.93em, fill: theme.ink)
  set par(leading: 0.74em)
  show link: set text(fill: theme.ink)
  layout(region => {
    let items = contacts.map(item => {
      let url = if type(item) == dictionary { item.at("link", default: none) }
      let value = contact(theme, if url == none { item } else { (..item, link: none) })
      let pill = box.with(fill: if url != none { theme.surface },
        inset: if url != none { (x: 1em, y: 0.54em) } else { 0pt })
      let label = pill(radius: 100%, value)
      if measure(label).width > region.width {
        let icon = type(item) == dictionary and item.at("icon", default: none) != none and theme.icons != none
        let indent = if icon { theme.icon-width } else { 0pt }
        label = pill(width: 100%, radius: 0.85em, layout(area => {
          show regex("[/@._-]"): it => it + "\u{200b}"
          par(hanging-indent: indent, linebreaks: "simple", wrap-words(area.width - indent.to-absolute(), value))
        }))
      }
      if url == none { label } else { link(url, label) }
    })
    balanced-row(items, h(theme.contact-columns), first-align: left)
  })
}

#let header(theme, person, summary: none) = {
  set par(justify: false, leading: 0.68em)
  let photo = person.photo
  let info = {
    identity-block(theme, person)
    if summary not in (none, [], "") {
      v(theme.spacing * (if photo == none { 1.62 } else { 1.12 }), weak: true)
      if photo == none { layout(region => fit-text(region.width, text(size: 1.14em, summary))) }
      else { summary }
    }
    if person.contacts.len() > 0 {
      v(theme.spacing * (if photo == none { 1.4 } else { 1.12 }), weak: true)
      contact-list(theme, person.contacts)
    }
  }
  if photo == none { return info }
  let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
  layout(region => {
    let actual = measure(box(width: width), width: region.width).width
    if actual + (theme.photo-gap + 22em).to-absolute() > region.width {
      block(width: calc.min(actual, region.width), sticky: true, below: theme.spacing, portrait(photo))
      info
    } else {
      grid(columns: (1fr, width), align: left + horizon, column-gutter: theme.photo-gap, info, portrait(photo))
    }
  })
}

#let layout-resume(theme, data, render) = {
  if data.profile == none or theme.header != header { return flow(theme, data, render) }
  header(theme, data.profile, summary: data.summary)
  for section in data.sections { (render.section)(section) }
}

#let section(theme, title) = {
  let label = text(font: theme.heading-font, size: 1.64em, weight: 600, fill: theme.strong, title)
  heading-block(theme, label, above: 2.76, below: 1.81)
}

// 职务、日期和技能分类共用一条左边界，正文至少留出二十个汉字宽。
#let side-width(theme, width) = {
  let side = measure(box(width: theme.side-width), width: width).width
  if side >= 8em.to-absolute() and side + (theme.gutter + 20em).to-absolute() <= width { side }
}

#let entry-title(theme, item) = layout(region => {
  set par(justify: false, leading: theme.leading * 0.85)
  let title = linked-title(theme, item, 1.29em, weight: 500, arrow-size: 1.08em)
  if item.location != none {
    let city = text(fill: theme.secondary, size: 0.96em, item.location)
    let label = if measure(city).width <= region.width { box(city) } else { city }
    title += h(0.87em, weak: true) + label
  }
  fit-text(region.width, title)
})

#let entry-row(theme, item, width) = {
  let side = if item.period != none { side-width(theme, width) }
  let title = entry-title(theme, item)
  let gap = theme.spacing * 1.04
  let role = if item.subtitle != none { text(weight: 500, fill: theme.strong, item.subtitle) }
  let date = if item.period != none {
    show regex("\\d{4} *年 *\\d{1,2} *月"): it => box(text(spacing: 0.15em, it))
    text(size: 0.94em, number-width: "tabular", fill: theme.secondary, item.period)
  }
  let tags = if item.tags.len() > 0 {
    text(size: 0.94em, fill: theme.secondary, inline-items(theme, item.tags))
  }
  if role != none and side != none { role = fit-text(side, role) }
  let details = (role, date).filter(x => x != none)
  if side == none {
    if date == none and tags != none {
      details += item.tags.map(it => text(size: 0.94em, fill: theme.secondary, it))
      tags = none
    }
    let meta = if details.len() > 0 { inline-items(theme, details) }
    let labels = (title, meta, tags).filter(x => x != none)
    return stack(labels.join(v(theme.spacing * 0.8, weak: true)), item.body, gap)
  }

  // 只把能完整放下一行的标签放入索引列，较长的技术栈随标题排版。
  if tags != none {
    let line = text(size: 0.94em, item.tags.join((theme.separator)(theme)))
    if measure(line).width <= side and item.body != none { details.push(tags) }
    else { title += v(theme.spacing * 0.82, weak: true) + tags }
  }
  let meta = {
    set par(justify: false, leading: theme.leading * 0.78)
    details.join(v(theme.spacing * 1.1, weak: true))
  }
  grid(columns: (side, 1fr), column-gutter: theme.gutter,
    block(inset: (top: 0.2em), breakable: false, meta),
    stack(title, item.body, gap))
}

// 只有上一条经历紧邻本条、且在同一页时才在留白中间画线。
#let entry-end = state("golixp-resume-zh-cn.graphite.end")
#let entry(theme, item) = {
  let gap = theme.spacing * 1.35
  block(above: gap, below: gap * 2, {
    context {
      let prev = entry-end.get()
      let pos = here().position()
      if prev == none or prev.page != pos.page or prev.x != pos.x { return }
      if calc.abs(pos.y - prev.y - 2 * gap.to-absolute()) < 0.1pt {
        place(top + left, dy: -gap, line(length: 100%, stroke: 0.5pt + theme.rule))
      }
    }
    layout(region => entry-row(theme, item, region.width))
    context entry-end.update(here().position())
  })
}

#let skills(theme, group) = {
  let name = layout(area => fit-text(area.width, text(weight: 500, fill: theme.strong, group.category)))
  let value = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(spacing: theme.spacing * 1.14, layout(region => {
    let width = if group.width == auto { side-width(theme, region.width) } else { group.width }
    if width == none { stack(name, value, theme.spacing * 0.66) }
    else { grid(columns: (width, 1fr), column-gutter: theme.gutter, name, value) }
  }))
}

#let graphite = (
  ..defaults, font: default-fonts, display-font: default-fonts,
  margin: (x: 1.68cm, top: 1.94cm, bottom: 1.4cm), leading: 0.96em, spacing: 1.02em,
  name-size: 3.36em, role-size: 1.87em, role-gap: 1.08,
  accent: rgb("#1a1a1a"), ink: rgb("#262626"), strong: rgb("#111111"),
  secondary: rgb("#656565"), rule: rgb("#dedede"), surface: rgb("#f3f3f3"),
  side-width: 23%, gutter: 1.3em, contact-columns: 0.78em, icon-width: 1.52em,
  separator: t => h(0.55em) + text(fill: t.secondary, [·]) + h(0.55em),
  decorate-icon: (t, icon) => box(width: t.icon-width, icon),
  document: style-document, layout: layout-resume, header: header, section: section, entry: entry, skills: skills,
)
