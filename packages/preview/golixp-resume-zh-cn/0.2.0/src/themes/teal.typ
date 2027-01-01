#import "base.typ": defaults, document, heading-block, sans
#import "../shared/components.typ": header-block, inline-items
#import "../shared/entries.typ": parts, tagged, stack

#let style-document(theme, body) = {
  set list(
    marker: box(baseline: -0.23em, circle(radius: 0.125em, fill: theme.accent)),
    body-indent: 0.68em, spacing: theme.leading * 1.1,
  )
  show strong: set text(fill: theme.accent)
  document(theme, body)
}

// 职位、章节横线、经历正文和技能内容共用同一个起点。
#let body-start(theme) = theme.side-width + 2 * theme.gutter

#let absolute-width(width, region) = {
  let rel = width + 0% + 0pt
  rel.ratio * region.width + rel.length.to-absolute()
}

// 正文列不足十二个汉字宽时，日期和分类改排在内容上方。
#let is-narrow(theme, region) = absolute-width(body-start(theme) + 12em, region) > region.width

#let header(theme, person) = {
  let (name, role, details, ..) = person
  let display(size) = {
    set par(leading: 0.45em)
    text(font: theme.display-font, size: size, weight: 900, fill: theme.strong, {
      show regex("\\p{Han}+"): set text(tracking: theme.name-tracking)
      name
    })
  }
  let bio = {
    if role != none {
      text(size: 1.32em, fill: theme.accent, tracking: theme.role-tracking, weight: "bold", role)
    }
    if details.len() > 0 {
      v(theme.spacing * 0.94, weak: true)
      text(size: 0.96em, fill: theme.secondary, inline-items(theme, details))
    }
  }
  layout(region => {
    let start = absolute-width(body-start(theme), region)
    // 先适度缩小长姓名，仍然过长时允许折行。
    let natural = measure(display(theme.name-size)).width
    let fit(width) = {
      let ratio = if natural > width { calc.max(0.7, width / natural) } else { 1 }
      display(theme.name-size * ratio)
    }
    let stacked = {
      layout(area => fit(area.width))
      v(theme.spacing * theme.role-gap, weak: true)
      bio
    }
    let wide = if not is-narrow(theme, region) and natural <= start and (role != none or details.len() > 0) {
      grid(columns: (start, auto), align: left + horizon, fit(start - 1.5em.to-absolute()), bio)
    }
    header-block(theme, person, stacked, wide: wide)
  })
  v(theme.spacing * 1.35, weak: true)
}

#let rule(theme, length, thickness) = grid(
  columns: (length, 1fr), align: horizon,
  line(length: 100%, stroke: thickness + theme.accent),
  line(length: 100%, stroke: 0.6pt + theme.rule),
)

#let divider(theme) = layout(region => {
  let length = if is-narrow(theme, region) { 25% } else { body-start(theme) }
  rule(theme, length, 2pt)
})

// 长标题按实际宽度延后横线。空间不足时只保留标题。
#let section(theme, title) = {
  let label = text(
    font: theme.heading-font, fill: theme.accent, weight: 700,
    size: 1.42em, tracking: 0.035em, title,
  )
  heading-block(theme, layout(region => {
    let start = measure(label).width + 1em.to-absolute()
    if not is-narrow(theme, region) { start = calc.max(start, absolute-width(body-start(theme), region)) }
    if start + 4em.to-absolute() > region.width {
      label
    } else {
      grid(columns: (start, 1fr), align: left + horizon, label, rule(theme, 1.8em, 1.6pt))
    }
  }), above: 2.2, below: 1.6)
}

#let timeline(theme, period, label, tags, body) = {
  if period == none {
    return stack(tagged(label, tags, theme), body, theme.spacing)
  }
  layout(region => {
    let date = {
      // 日期范围换行时，保持同一组年月完整。
      show regex("\\d{4} *年 *\\d{1,2} *月"): it => box(text(spacing: 0.15em, it))
      period
    }
    if is-narrow(theme, region) {
      return stack({
        date
        v(theme.spacing * 0.75, weak: true)
        tagged(label, tags, theme)
      }, body, theme.spacing)
    }
    // 仅将能排成一行的标签移到日期下面。
    let beside = tags != none and body != none and measure(tags).width <= absolute-width(theme.side-width, region)
    grid(
      columns: (theme.side-width, 1fr), column-gutter: theme.gutter,
      grid.vline(x: 1, stroke: if body != none { 0.6pt + theme.rule }),
      {
        // 节点与日期只出现一次，竖线由网格负责跨页续接。
        place(right + top, dx: theme.gutter + 0.4em, dy: -0.06em, box(
          width: 0.8em, height: 1em,
          fill: if page.fill in (auto, none) { white } else { page.fill },
          align(center + horizon, circle(radius: 0.245em, fill: theme.accent)),
        ))
        align(right, pad(top: 0.1em, tagged(date, if beside { tags }, theme)))
      },
      grid.cell(inset: (left: theme.gutter),
        stack(tagged(label, if not beside { tags }, theme), body, theme.spacing),
      ),
    )
  })
}

#let entry(theme, item) = {
  let (title-size, gap) = if item.body == none { (1.12em, 1.25) } else { (1.2em, 1.7) }
  let (period, label, tags) = parts(
    theme, item, title-size: title-size, period-size: 0.94em, subtitle-size: 1em,
    location-icon: true, wrap-subtitle: true,
  )
  block(
    above: theme.spacing * gap, below: theme.spacing, breakable: true,
    timeline(theme, period, label, tags, item.body),
  )
}

#let skills(theme, group) = {
  set par(justify: false)
  let gap = theme.spacing * 1.13
  let label = text(fill: theme.strong, weight: "medium", tracking: 0.02em, group.category)
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(above: gap, below: gap, layout(region => {
    if group.width == auto and is-narrow(theme, region) {
      stack(label, values, theme.spacing * 0.75)
    } else {
      let width = if group.width == auto { theme.side-width } else { group.width }
      grid(columns: (width, 1fr), column-gutter: 2 * theme.gutter, align(right, label), values)
    }
  }))
}

#let teal = (
  ..defaults,
  accent: rgb("#08665f"), secondary: rgb("#50636e"),
  ink: rgb("#263640"), strong: rgb("#142e38"),
  font: ((name: "IBM Plex Sans", covers: "latin-in-cjk"), "WenYuan Sans SC", ..sans),
  display-font: ((name: "Libertinus Serif", covers: "latin-in-cjk"), "Noto Serif CJK SC"),
  margin: (x: 1.75cm, top: 2cm, bottom: 1.5cm), leading: 0.91em, spacing: 1.08em,
  name-size: 3.4em, name-tracking: 0.09em, role-tracking: 0.04em,
  role-gap: 1.25, divider-gap: 1.52, photo-gap: 2.25em,
  contact-rows: 0.96, four-contact-columns: (2, 1),
  side-width: 9.25em, gutter: 1.2em,
  tag-inset: (x: 0.5em, y: 0.27em), tag-lighten: 92%, tag-leading: 0.52,
  decorate-icon: (theme, icon) => { icon; h(0.65em) },
  separator: theme => h(0.75em) + box(baseline: -0.26em, circle(radius: 0.09em, fill: theme.accent)) + h(0.75em),
  divider: divider,
  document: style-document, header: header, section: section, entry: entry, skills: skills,
)
