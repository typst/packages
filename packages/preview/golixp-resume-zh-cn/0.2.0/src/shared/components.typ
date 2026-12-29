#import "icons.typ": contact-icon

#let contact(theme, item) = {
  if type(item) == dictionary {
    let name = item.at("icon", default: none)
    if theme.icons != none and name != none {
      let icon = contact-icon(name, theme.icons, theme.accent)
      (theme.decorate-icon)(theme, icon)
    }
    let url = item.at("link", default: none)
    if url == none { item.content } else { link(url, item.content) }
  } else {
    item
  }
}

// 页头优先保持单行，其次均分两行。单项过长时允许邮箱或网址在分隔符后折行。
#let balanced-row(items, separator, first-align: right) = layout(region => {
  let row = items.join(separator)
  if measure(row).width <= region.width { return row }
  // 两行各两项时，共用一条分隔轴。
  if items.len() == 4 {
    let pairs = grid(
      columns: 3, row-gutter: 0.85em, align: (first-align + horizon, center + horizon, left + horizon),
      items.at(0), separator, items.at(1),
      items.at(2), separator, items.at(3),
    )
    if measure(pairs).width <= region.width { return pairs }
  }
  if items.len() > 2 {
    let rows = items.chunks(calc.ceil(items.len() / 2)).map(group => group.join(separator))
    if rows.all(row => measure(row).width <= region.width) { return rows.join(v(0.85em, weak: true)) }
  }
  items.map(item => {
    if measure(item).width <= region.width { return box(item) }
    show regex("[/@_-]"): it => it + "\u{200b}"
    block(width: 100%, item)
  }).join(h(1.25em, weak: true))
})

// 先为联系方式留足空间，再选择能完整放下的个人信息版式。
#let profile-block(theme, identity, contacts, wide) = {
  if contacts.len() == 0 and wide == none { return identity }
  let items = contacts.map(item => box(contact(theme, item)))
  let contact-text = text.with(size: 0.94em, fill: theme.secondary)
  let choices = if items.len() < 4 { (1,) }
    else if items.len() > 4 { () }
    else { theme.four-contact-columns }
  layout(region => {
    let fit(width) = if wide != none and measure(wide).width <= width { wide } else { identity }
    if items.len() == 0 { return fit(region.width) }
    for columns in choices {
      let group = contact-text(grid(
        columns: columns, column-gutter: theme.contact-columns,
        row-gutter: theme.spacing * theme.contact-rows, ..items,
      ))
      let room = region.width - measure(group).width - 2em.to-absolute()
      if measure(identity).width <= room {
        return grid(columns: (1fr, auto), align: horizon, column-gutter: 2em, fit(room), group)
      }
    }
    fit(region.width)
    v(theme.spacing, weak: true)
    contact-text(items.join(h(1.2em, weak: true)))
  })
}

// 只有无法整词放下一行的连续字母、数字才允许在字符间换行。
#let wrap-words(width, body) = {
  show regex("[\\p{Latin}0-9]+"): it => context {
    if measure(it).width <= width { return it }
    // 项目名优先在驼峰词边界断开，单个词仍放不下时才允许逐字换行。
    let words = it.text.replace(regex("([a-z0-9])([A-Z])"), m => m.captures.join("\u{200b}"))
    words.split("\u{200b}").map(word => {
      if measure(word).width <= width { word } else { word.clusters().join("\u{200b}") }
    }).join("\u{200b}")
  }
  body
}

// 补充信息和技能短语共用分隔点。多行时改用空白，避免行首或行尾出现分隔点。
#let inline-items(theme, items) = {
  let row = items.map(item => {
    assert(type(item) in (str, content), message: "每项请填写字符串或 Typst 内容")
    box(item)
  })
  let separator = (theme.separator)(theme)
  layout(region => {
    let inline = row.join(separator)
    if measure(inline).width <= region.width { return inline }
    row.enumerate().map(((i, cell)) => {
      if measure(cell).width <= region.width { cell }
      else { wrap-words(region.width, items.at(i)) }
    }).join(h(1.25em, weak: true))
  })
}

#let portrait(photo) = if type(photo) == path { image(photo, width: 100%) } else { photo }

#let header-block(theme, person, identity, wide: none) = {
  let (contacts, photo, photo-width, ..) = person
  let width = if photo-width == auto { theme.photo-width } else { photo-width }
  set par(justify: false)
  show link: set text(fill: theme.secondary)
  let info = profile-block(theme, identity, contacts, wide)
  block(width: 100%, breakable: false, {
    if photo == none {
      info
    } else {
      grid(
        columns: (1fr, width), column-gutter: theme.photo-gap, align: horizon,
        info,
        portrait(photo),
      )
    }
    v(theme.spacing * (if photo == none { theme.divider-gap } else { 0.82 }), weak: true)
    (theme.divider)(theme)
  })
}

#let header(theme, person) = {
  let (name, role, details, ..) = person
  let identity = {
    text(
      font: theme.display-font, size: theme.name-size, tracking: theme.name-tracking,
      weight: 900, fill: theme.strong, name,
    )
    if role != none {
      v(theme.spacing * theme.role-gap, weak: true)
      text(size: 1.12em, fill: theme.accent, tracking: theme.role-tracking, weight: "medium", role)
    }
    if details.len() > 0 {
      v(theme.spacing * 0.85, weak: true)
      text(size: 0.94em, fill: theme.secondary, inline-items(theme, details))
    }
  }
  header-block(theme, person, identity)
}

#let skills(theme, group) = {
  let (category, items, width) = group
  let width = if width == auto { theme.side-width } else { width }
  set par(justify: false)
  let gap = theme.spacing * 0.9
  let values = if type(items) == array { inline-items(theme, items) } else { items }
  block(above: gap, below: gap, grid(
    columns: (width, 1fr), column-gutter: 2em,
    text(fill: theme.secondary, weight: "bold", category), values,
  ))
}
