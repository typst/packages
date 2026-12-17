#import "icons.typ": contact-icon

#let tag-list(theme, items) = {
  if items.len() == 0 { return none }
  items.map(item => box(
    fill: theme.accent.lighten(theme.tag-lighten),
    radius: 0.2em,
    inset: theme.tag-inset,
    text(size: 0.86em, fill: theme.accent, weight: "medium", item),
  )).join(h(0.4em, weak: true))
}

#let entry-label(theme, name, subtitle, location, subtitle-size, location-icon, wrap-subtitle) = {
  set par(justify: false)
  let sub = if subtitle != none {
    text(fill: theme.secondary, size: subtitle-size, weight: "medium", subtitle)
  }
  let city = if location != none {
    box(text(size: 0.9em, fill: theme.secondary, {
      if location-icon and theme.icons != none {
        contact-icon("location", theme.icons, theme.secondary)
        h(0.28em)
      }
      location
    }))
  }
  let row = {
    name
    if sub != none {
      h(0.82em, weak: true)
      box({
        box(height: 0.8em, width: 0.6pt, fill: theme.secondary.lighten(55%))
        h(0.82em)
        sub
      })
    }
  }
  let with-city(line) = {
    line
    if city != none { h(1fr); city }
  }
  if not wrap-subtitle or sub == none { return with-city(row) }

  // 一行放不下时，副标题单独成行，行首不留分隔线。
  layout(region => {
    let room = region.width
    if city != none { room -= measure(city).width + 0.82em.to-absolute() }
    if measure(row).width <= room {
      with-city(row)
    } else if measure(name).width <= room {
      with-city(name)
      v(theme.spacing * 0.7, weak: true)
      sub
    } else {
      name
      v(theme.spacing * 0.7, weak: true)
      with-city(sub)
    }
  })
}

#let linked-title(theme, item, title-size, weight: "bold", arrow-size: 0.86em) = {
  let (title, link, ..) = item
  let name = text(size: title-size, weight: weight, fill: theme.strong, title)
  if link != none {
    name = std.link(link, {
      name
      if theme.icons != none {
        h(0.32em)
        text(size: arrow-size, fill: theme.accent)[↗]
      }
    })
  }
  name
}

// 内置主题可选择复用这组细节。外部主题的 entry 始终拿到原始字段。
#let parts(theme, item, title-size: 1.13em, period-size: 0.9em, subtitle-size: 0.97em,
  location-icon: false, wrap-subtitle: false) = {
  let (subtitle, period, location, tags, ..) = item
  let date = if period != none {
    text(
      size: period-size, weight: "medium",
      fill: theme.secondary, number-width: "tabular", period,
    )
  }
  let name = linked-title(theme, item, title-size)
  let label = entry-label(theme, name, subtitle, location, subtitle-size, location-icon, wrap-subtitle)
  (date, label, tag-list(theme, tags))
}

#let tagged(line, tags, theme) = {
  set par(justify: false)
  line
  if tags != none {
    v(theme.spacing * 0.87, weak: true)
    set par(leading: theme.leading * theme.tag-leading) if theme.tag-leading != auto
    tags
  }
}

// 仅将标题与首段保持在一起，让正文能自然跨页。
#let stack(label, body, gap) = {
  block(sticky: body != none, below: gap, label)
  body
}

// 日期在标题右侧，正文使用整行宽度。
#let inline-entry(theme, item) = {
  let (period, label, tags) = parts(theme, item)
  let label = tagged(label, tags, theme)
  let row = if period == none {
    label
  } else {
    grid(
      columns: (1fr, auto),
      column-gutter: 1em,
      label,
      align(right, pad(top: 0.08em, period)),
    )
  }
  block(above: theme.spacing * 1.4, below: theme.spacing, breakable: true,
    stack(row, item.body, theme.spacing * 0.8),
  )
}
