#import "base.typ": defaults, document, heading-block, sans
#import "../shared/components.typ": balanced-row, contact, inline-items, portrait
#import "../shared/entries.typ": linked-title, stack

#let style-document(theme, body) = {
  set list(
    marker: box(baseline: -0.25em, circle(radius: 0.118em, fill: theme.accent)),
    body-indent: 0.64em, spacing: theme.leading * 0.96,
  )
  show strong: set text(fill: theme.strong)
  document(theme, body)
}

// 页头插画与章节标记复用同一组几何形状，无需外部图片或图标字体。
#let svg(viewbox, shapes, width, height: auto) = image(
  bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='" + viewbox + "'>" + shapes + "</svg>"),
  format: "svg", width: width, height: height, fit: "cover", alt: "",
)

#let flower(color, count) = {
  let petals = range(count).map(k => (
    "<ellipse cy='-0.54' rx='0.34' ry='0.46' transform='rotate(" + str(360 * k / count) + ")'/>"
  )).join()
  "<g fill='" + color.to-hex() + "'>" + petals + "<circle r='0.5'/></g>"
}

#let garden(theme, width, height) = svg("0 0 152 120",
  "<path fill='" + theme.accent.lighten(70%).to-hex() + "' d='M24 120Q58 -5 165 -4V120Z'/>"
  + "<circle fill='#ffbd29' cx='150' cy='5' r='42'/>"
  + "<path fill='#ff685c' d='M37 -10Q41 43 88 47Q88 -8 37 -10Z'/>"
  + "<path fill='#139467' d='M62 120Q94 50 165 52V120Z'/>"
  + "<path d='M91 124Q109 75 160 62M117 124Q129 89 162 71'"
  + " stroke='#07674c' stroke-width='2.65' fill='none'/>"
  + "<g transform='translate(64 66) scale(44)'>" + flower(theme.accent.lighten(17%), 9)
  + "<circle r='0.43' fill='" + theme.accent.darken(22%).to-hex() + "'/>"
  + "<circle r='0.185' fill='" + theme.accent.lighten(91%).to-hex() + "'/></g>",
  width, height: height,
)

#let section-icon(theme, id) = {
  let shapes = if id in ("experience", "work") {
    let accent = theme.accent.to-hex()
    "<rect x='10.5' y='3' width='11' height='10' rx='3' fill='none' stroke='" + accent + "' stroke-width='3.5'/>"
    "<path fill='" + accent + "' d='M1 13H31V24Q31 29 26 29H6Q1 29 1 24Z'/>"
    "<path fill='" + theme.accent.lighten(30%).to-hex() + "' d='M1 13Q1 8 6 8H26Q31 8 31 13V15Q16 23 1 15Z'/>"
    "<rect x='13.5' y='15.5' width='5' height='6' rx='1.5' fill='white'/>"
  } else if id in ("open-source", "projects") {
    "<g fill='none' stroke='#d97700' stroke-width='4'>"
    "<path d='M7 11V21M7 21C7 13 25 19 25 11'/>"
    "<circle cx='7' cy='25' r='4'/><circle cx='7' cy='7' r='4' stroke='#ed9500'/>"
    "<circle cx='25' cy='7' r='4' stroke='#ffb219'/></g>"
  } else if id == "skills" {
    "<path fill='#109065' d='M1 7Q19 7 19 25V30Q1 30 1 12Z'/>"
    "<path fill='#39b786' d='M18 14Q18 1 31 1Q31 14 18 14Z'/>"
  } else if id == "education" {
    "<path fill='#ee594e' d='M1 4Q9 4 15 9V29Q9 24 1 24Z'/>"
    "<path fill='#ff8673' d='M31 4Q23 4 17 9V29Q23 24 31 24Z'/>"
  } else {
    "<g transform='translate(16 16) scale(16)'>" + flower(theme.accent.lighten(12%), 8)
    "<circle r='0.34' fill='white'/></g>"
  }
  svg("0 0 32 32", shapes, 1.52em)
}

#let identity-block(theme, person) = {
  let (name, role, details, contacts, ..) = person
  set par(justify: false)
  let display(size) = text(font: theme.display-font, size: size, weight: 700, fill: theme.strong, {
    show regex("\\p{Han}+"): set text(tracking: theme.name-tracking)
    name
  })
  layout(region => {
    let full = display(theme.name-size)
    let width = measure(full).width
    if width <= region.width { return full }
    // 英文姓名优先在词间断行，第二行仍与首行紧密成组。
    set par(leading: 0.48em, linebreaks: "simple")
    let size = theme.name-size * calc.max(0.73, region.width / width)
    display(size)
  })
  if role != none or details.len() > 0 {
    v(theme.spacing * 1.42, weak: true)
    let job = if role != none { text(size: 1.23em, weight: 550, fill: theme.strong, role) }
    let extra = if details.len() > 0 {
      text(size: 0.95em, baseline: -0.075em, fill: theme.secondary, details.join((theme.separator)(theme)))
    }
    layout(region => {
      let row = (job, extra).filter(part => part != none).join(h(1.15em))
      if measure(row).width <= region.width { return row }
      job
      if details.len() > 0 {
        v(theme.spacing * 0.88, weak: true)
        text(size: 0.95em, fill: theme.secondary, inline-items(theme, details))
      }
    })
  }
  if contacts.len() > 0 {
    v(theme.spacing * 1.23, weak: true)
    set text(size: 0.91em)
    show link: set text(fill: theme.ink)
    balanced-row(contacts.map(c => contact(theme, c)), h(theme.contact-columns), first-align: left)
  }
}

#let header(theme, person) = layout(region => {
  let panel = block.with(width: 100%, fill: theme.accent.lighten(91%), radius: 1.92em, clip: true, breakable: false)
  let info = identity-block(theme, person)
  if person.photo != none {
    let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
    let photo = block(width: width, radius: 1em, clip: true, portrait(person.photo))
    return panel(inset: (x: 1.76em, y: 0.9em), layout(area => {
      if area.width < measure(photo, width: area.width).width + (theme.photo-gap + 18em).to-absolute() {
        align(center, photo)
        v(theme.spacing * 1.3, weak: true)
        info
      } else {
        grid(columns: (1fr, auto), align: left + horizon, column-gutter: theme.photo-gap, info, photo)
      }
    }))
  }

  // 两行联系方式也可保留插画，等比裁切到页头高度。更长的资料使用整行宽度。
  let width = 12.72em.to-absolute()
  let room = region.width - width
  if theme.icons != none and room >= 22em.to-absolute() {
    let main = pad(left: 1.76em, right: 0.28em, y: 1.3em, info)
    let height = calc.max(width * 120 / 152, measure(main, width: room).height)
    if height <= 12em.to-absolute() {
      return panel(grid(columns: (1fr, width), align: left + horizon, main, garden(theme, width, height)))
    }
  }
  panel(inset: (x: 1.76em, y: 1.5em), info)
})

#let section(theme, title, id: none) = {
  let label = text(font: theme.heading-font, size: 1.48em, weight: 700, fill: theme.strong, title)
  let row = if theme.icons == none { label } else {
    grid(columns: (auto, 1fr), column-gutter: 0.57em, align: left + horizon, section-icon(theme, id), label)
  }
  heading-block(theme, row, above: 2.38, below: 1.36)
}

#let layout-resume(theme, data, render) = {
  (render.profile)(data.profile)
  if data.summary not in (none, [], "") {
    block(above: theme.spacing * 1.45, text(size: 1.1em, fill: theme.strong, data.summary))
  }
  for group in data.sections {
    // 仅内置标题读取章节标识。正文标题仍然是原生 heading，目录与书签保留原文。
    if theme.section == section {
      show heading.where(level: 1): h => section(theme, h.body, id: group.id)
      (render.section)(group)
    } else { (render.section)(group) }
  }
}

#let tag-list(theme, tags) = tags.map(tag => box(
  inset: theme.tag-inset, baseline: -0.20em, radius: 1em, fill: theme.accent.lighten(theme.tag-lighten),
  text(size: 0.86em, weight: 550, fill: theme.strong, tag),
)).join(h(0.4em, weak: true))

// 优先将日期与标题对齐。副标题和标签整组放不下时依次移到下一行。
#let entry-title(theme, item) = layout(region => {
  set par(justify: false)
  let name = {
    show link: set text(fill: theme.strong)
    show regex("↗"): set text(baseline: -0.15em, weight: "medium")
    linked-title(theme, item, 1.24em)
  }
  let date = if item.period != none {
    text(size: 0.92em, baseline: -0.145em, fill: theme.secondary, number-width: "tabular", item.period)
  }
  let info = (item.subtitle, item.location).filter(value => value != none)
  let parts = ()
  if info.len() > 0 {
    parts.push(text(size: 0.96em, baseline: -0.105em, fill: theme.secondary, info.join((theme.separator)(theme))))
  }
  if item.tags.len() > 0 { parts.push(tag-list(theme, item.tags)) }

  let room = region.width
  if date != none { room -= measure(date).width + 1em.to-absolute() }
  let gap = theme.spacing * 0.84
  let row = name
  if date != none and measure(name).width > room {
    name
    v(gap, weak: true)
    row = none
  }
  while parts.len() > 0 {
    let next = if row == none { parts.first() } else { row + h(1em) + parts.first() }
    if measure(next).width > room { break }
    row = next
    let _ = parts.remove(0)
  }
  row
  if date != none {
    if row != none { h(1fr) }
    date
  }
  if parts.len() > 0 {
    v(gap, weak: true)
    set par(leading: theme.leading * 0.72)
    parts.join(h(1em, weak: true))
  }
})

#let entry(theme, item) = block(
  above: theme.spacing * 1.5, below: theme.spacing * 1.85,
  stack(entry-title(theme, item), item.body, theme.spacing * 0.95),
)

#let skills(theme, group) = {
  let label = text(weight: 550, fill: theme.strong, group.category)
  let value = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(spacing: theme.spacing * 1.02, layout(region => {
    if group.width == auto and region.width < 22em.to-absolute() {
      return stack(label, value, theme.spacing * 0.75)
    }
    let width = if group.width == auto { theme.side-width } else { group.width }
    grid(columns: (width, 1fr), column-gutter: 1em, label, value)
  }))
}

#let default-fonts = ("Google Sans", ..sans)
#let bloom = (
  ..defaults,
  accent: rgb("#1b65ee"), strong: rgb("#112e5b"), ink: rgb("#30353c"), secondary: rgb("#4c5e77"),
  font: default-fonts, display-font: ("Google Sans", "LXGW 975 Yuan SC 400W", ..sans),
  leading: 1em, spacing: 1.04em, margin: (x: 1.65cm, top: 1.76cm, bottom: 1.32cm),
  name-size: 3.02em, name-tracking: 0.02em, contact-columns: 1.28em, side-width: 6.65em,
  tag-inset: (x: 0.64em, top: 0.28em, bottom: 0.4em), tag-lighten: 92%,
  separator: t => h(0.55em) + box(baseline: -0.29em, circle(radius: 0.097em, fill: t.secondary.lighten(29%))) + h(0.55em),
  decorate-icon: (t, icon) => { text(size: 1.1em, icon); h(0.4em) },
  document: style-document, layout: layout-resume, header: header, section: section, entry: entry, skills: skills,
)
