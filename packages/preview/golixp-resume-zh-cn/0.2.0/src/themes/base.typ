#import "../shared/components.typ": header, skills
#import "../shared/entries.typ": inline-entry

#let document(theme, body) = {
  set page(paper: "a4", margin: theme.margin)
  set page(fill: theme.background) if theme.background != auto
  set text(font: theme.font, size: theme.size, fill: theme.ink, lang: "zh", region: "CN")
  set par(leading: theme.leading, spacing: theme.spacing, justify: theme.justify)
  show link: set text(fill: theme.accent)
  body
}

#let default-document(theme, body) = {
  set list(
    marker: box(baseline: -0.23em, circle(radius: 0.13em, fill: theme.accent)),
    body-indent: 0.6em, spacing: theme.leading * 0.94,
  )
  document(theme, body)
}

#let heading-block(theme, body, above: 1.82, below: 1.2) = {
  set text(size: theme.size)
  block(width: 100%, sticky: true, above: theme.spacing * above, below: theme.spacing * below, body)
}

// 单栏主题按输入顺序排列。原生一级标题和结构化章节共用 section。
#let flow(theme, data, render) = {
  (render.profile)(data.profile)
  data.summary
  for section in data.sections { (render.section)(section) }
}

#let sans = ("Noto Sans", "Noto Sans CJK SC")
// 共享标点交给中文字体，各主题可在基础宋体之前加入导语或姓名用字。
#let serif(..extra) = (
  (name: "Source Serif 4", covers: "latin-in-cjk"), ..extra.pos(), "Noto Serif CJK SC",
)

#let defaults = (
  document: default-document, layout: flow, header: header, entry: inline-entry, skills: skills,
  font: sans, display-font: "Noto Serif CJK SC", heading-font: auto, size: 10.5pt,
  background: auto, leading: 0.79em, spacing: 0.95em, justify: false,
  margin: (x: 1.7cm, top: 1.75cm, bottom: 1.4cm), rule: auto, icons: "builtin",
  name-size: 2.7em, name-tracking: 0.14em, role-tracking: 0.05em,
  role-gap: 1.15, divider-gap: 1.45, photo-gap: 1.2em, photo-width: 2.5cm,
  contact-columns: 2em, contact-rows: 1.08, four-contact-columns: (2,),
  side-width: 19%, tag-inset: (x: 0.5em, y: 0.18em), tag-lighten: 93%, tag-leading: auto,
  decorate-icon: (theme, icon) => { icon; h(0.35em) },
  separator: theme => h(0.5em) + text(fill: theme.accent, [·]) + h(0.5em),
)
