#import "base.typ": defaults, document, heading-block, serif
#import "../shared/components.typ": balanced-row, contact, inline-items, portrait
#import "../shared/entries.typ": linked-title, stack

#let style-document(theme, body) = {
  set list(
    marker: box(baseline: -0.24em, circle(radius: 0.11em, fill: theme.secondary)),
    body-indent: 0.64em, spacing: theme.leading * 1.16,
  )
  show strong: set text(fill: theme.strong)
  document(theme, body)
}

#let identity-block(theme, person) = {
  let (name, role, details, photo, ..) = person
  let size = if photo == none { theme.name-size } else { theme.name-size * 0.84 }
  let display(size) = {
    set par(leading: 0.48em)
    text(font: theme.display-font, size: size, weight: 500, fill: theme.strong, {
      show regex("\\p{Han}+"): set text(tracking: theme.name-tracking)
      name
    })
  }
  layout(region => {
    let width = measure(display(size)).width
    let scale = if width > region.width { calc.max(0.72, region.width / width) } else { 1 }
    display(size * scale)
  })
  if role == none and details.len() == 0 { return }
  v(theme.spacing * (if photo == none { theme.role-gap } else { 1.16 }), weak: true)
  set text(fill: theme.secondary)
  let dot = (theme.separator)(theme)
  let job = if role != none {
    text(size: 1.14em, weight: "medium", tracking: theme.role-tracking, fill: theme.accent, role)
  }
  // 放不下时让职位独占一行，城市、年限等补充信息单独折行。
  layout(region => {
    let line = (job, ..details).filter(x => x != none).join(dot)
    if measure(line).width <= region.width { return line }
    job
    if details.len() > 0 {
      v(theme.spacing * 0.8, weak: true)
      balanced-row(details, dot)
    }
  })
}

#let header(theme, person, summary: none) = {
  set par(justify: false)
  let has-photo = person != none and person.photo != none
  let has-lead = summary not in (none, "", [])
  let contacts = if person != none { person.contacts } else { () }
  let bio = {
    if person != none { identity-block(theme, person) }
    if has-lead {
      v(theme.spacing * (if has-photo { 1.04 } else { 1.5 }), weak: true)
      set text(size: if has-photo { 1em } else { 1.14em }, weight: 500, font: theme.summary-font, fill: theme.strong)
      set par(leading: 0.78em, linebreaks: "optimized")
      // 短简介跟随页头居中，换行后各行左对齐。
      block(align(start, summary))
    }
    if contacts.len() > 0 {
      v(theme.spacing * 1.38, weak: true)
      set text(size: if has-photo { 0.91em } else { 0.94em }, fill: theme.secondary)
      show link: set text(fill: theme.secondary)
      let gap = if has-photo { 1.2em } else { theme.contact-columns }
      let muted = (..theme, accent: theme.secondary)
      balanced-row(contacts.map(c => contact(muted, c)), h(gap), first-align: left)
    }
  }
  if not has-photo { return align(center, bio) }

  // 照片与整组信息并排，避免照片单独撑高姓名行。
  let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
  layout(region => {
    let photo-width = measure(box(width: width), width: region.width).width
    if region.width < photo-width + (theme.photo-gap + 20em).to-absolute() {
      align(center, block(width: width, below: theme.spacing * 1.5, portrait(person.photo)))
      align(center, bio)
    } else {
      grid(columns: (1fr, width), column-gutter: theme.photo-gap, align: left + horizon,
        bio, portrait(person.photo))
    }
  })
}

// 章节标记只留轮廓，轻微的不对称和弧度让小尺寸下的笔触更自然。
#let section-icon(theme, id) = {
  let path = if id in ("experience", "work") {
    (
      "M8 7Q8 3 12 3Q16 3 16 7M4 7Q13 6.5 20 7Q22 7 22 9L21.7 18Q21.6 20 19.8 20L4.5 20.4"
      + "Q2.5 20.4 2.4 18L2 9Q2 7 4 7ZM2 11Q11 16 22 10.8M12 12.7V15.5"
    )
  } else if id in ("open-source", "projects") {
    "M2 10Q11 6 22 3Q20 12 17 21L10 14L2 10ZM22 3Q15 8 10 14L9 20L13 17"
  } else if id == "skills" {
    "M3 21L5 15Q11 8 17 3Q18.5 1.8 20 4Q22 6 21 7Q16 13 9 19L3 21ZM14 6Q16 7 18 10M5 15Q7 16 9 19"
  } else if id == "education" {
    "M2 5Q7 4 12 7Q17 3.5 22 4.5L21.7 18.6Q17 18 12 21Q8 18.4 2.3 19ZM12 7Q11.7 14 12 21"
  } else {
    "M3 12Q10 11 12 3Q13 11 21 12Q14 13 12 21Q11 13 3 12Z"
  }
  image(bytes(
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'>"
    + "<path fill='none' stroke='" + theme.accent.lighten(10%).to-hex() + "' stroke-width='1.65' "
    + "stroke-linejoin='round' stroke-linecap='round' d='" + path + "'/></svg>"
  ), format: "svg", width: 1.64em, alt: "")
}

#let section(theme, title, id: none) = {
  set par(justify: false)
  let label = text(font: theme.heading-font, size: 1.48em, weight: 600, fill: theme.strong, tracking: 0em, title)
  let row = if theme.icons == none { label } else {
    grid(columns: (auto, 1fr), column-gutter: 0.54em, align: left + horizon, section-icon(theme, id), label)
  }
  heading-block(theme, block(
    width: 100%, stroke: (top: 0.55pt + theme.rule), inset: (top: theme.spacing * 1.12), row,
  ), above: 1.78, below: 1.3)
}

#let layout-resume(theme, data, render) = {
  if theme.header == header {
    header(theme, data.profile, summary: data.summary)
  } else {
    (render.profile)(data.profile)
    set text(font: theme.summary-font, weight: 500)
    data.summary
  }
  for group in data.sections {
    if theme.section == section {
      show heading.where(level: 1): h => section(theme, h.body, id: group.id)
      (render.section)(group)
    } else { (render.section)(group) }
  }
}

#let tag-list(theme, tags) = tags.map(tag => box(
  inset: theme.tag-inset, radius: 0.34em, baseline: -0.035em,
  fill: theme.surface, text(size: 0.86em, fill: theme.secondary, tag),
)).join(h(0.45em, weak: true))

// 优先留出日期的宽度。副标题与标签按组换行，过长的标题可独占一行。
#let entry-title(theme, item, width) = {
  set par(justify: false)
  let name = linked-title(theme, item, 1.18em)
  let details = (item.subtitle, item.location).filter(value => value != none)
  let meta = if details.len() > 0 {
    text(size: 0.96em, fill: theme.secondary, details.join((theme.separator)(theme)))
  }
  let tags = if item.tags.len() > 0 { tag-list(theme, item.tags) }
  let date = if item.period != none {
    text(size: 0.94em, number-width: "tabular", fill: theme.secondary, item.period)
  }
  let room = width
  if date != none { room -= measure(date).width + 1em.to-absolute() }
  let first = name
  let rest = ()
  for value in (meta, tags).filter(x => x != none) {
    let line = first + h(1em) + value
    if rest.len() == 0 and measure(line).width <= room { first = line }
    else { rest.push(value) }
  }
  let gap = theme.spacing * 0.8
  first
  if date != none {
    if measure(first).width > room {
      v(gap, weak: true)
      if rest.len() > 0 and measure(rest.first()).width <= room { rest.remove(0) }
    }
    h(1fr)
    date
  }
  if rest.len() > 0 {
    v(gap, weak: true)
    rest.join(h(1em, weak: true))
  }
}

#let entry(theme, item) = {
  let title = layout(region => entry-title(theme, item, region.width))
  block(above: theme.spacing * 1.22, below: theme.spacing * 1.74, stack(title, item.body, theme.spacing))
}

#let skills(theme, group) = {
  set par(justify: false)
  let label = text(weight: "medium", fill: theme.strong, group.category)
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(spacing: theme.spacing * 1.18, layout(region => {
    if group.width == auto and region.width < 20em.to-absolute() {
      return stack(label, values, theme.spacing * 0.75)
    }
    let width = if group.width == auto { theme.side-width } else { group.width }
    grid(columns: (width, 1fr), column-gutter: 1.55em, label, values)
  }))
}

#let wenkai = serif("LXGW WenKai")
#let clay = (
  ..defaults,
  accent: rgb("#ad5034"), secondary: rgb("#5e5d59"), rule: rgb("#dedcd1"),
  strong: rgb("#1f1e1d"), ink: rgb("#30302e"), background: rgb("#faf9f5"), surface: rgb("#f0eee6"),
  display-font: wenkai, heading-font: serif(), summary-font: wenkai,
  leading: 0.92em, spacing: 1.03em, margin: (x: 2.05cm, top: 1.9cm, bottom: 1.6cm),
  name-size: 3.26em, name-tracking: 0.04em, role-tracking: 0.04em, role-gap: 1.48,
  contact-columns: 2.55em, side-width: 5.6em, photo-gap: 1.65em,
  tag-inset: (x: 0.58em, top: 0.27em, bottom: 0.39em),
  separator: t => h(0.68em) + box(baseline: -0.26em, circle(radius: 0.09em, fill: t.secondary.lighten(36%))) + h(0.68em),
  decorate-icon: (t, icon) => { icon; h(0.46em) },
  layout: layout-resume, document: style-document, header: header, section: section, entry: entry, skills: skills,
)
