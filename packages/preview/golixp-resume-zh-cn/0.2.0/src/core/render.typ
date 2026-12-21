#import "model.typ"

/// 原生写法和结构化写法都在这里将同一份语义字段传给主题。
#let render(theme, data) = {
  let doc(body) = {
    show heading.where(level: 1): (theme.section).with(theme)
    (theme.document)(theme, body)
  }
  let profile(person) = if person != none { (theme.header)(theme, person) }
  let entry = (theme.entry).with(theme)
  let skills(group) = if group.items not in ((), "", []) { (theme.skills)(theme, group) }

  if data == none {
    return (
      doc: doc,
      header: (name, ..options) => profile(model.make-profile(name: name, ..options)),
      entry: (..fields) => entry(model.entry(..fields)),
      skills: (category, items, width: auto) => skills(model.skills(category: category, items: items, width: width)),
    )
  }

  let item(value) = {
    if type(value) != dictionary { value }
    else if "category" in value { skills(value) }
    else { entry(value) }
  }
  let section(group) = {
    heading(level: 1, group.title)
    for value in group.items {
      item(value)
      parbreak()
    }
  }
  assert(type(data) == dictionary, message: "data 请传入简历字典")
  let helpers = (profile: profile, section: section, item: item)
  doc((theme.layout)(theme, model.normalize(..data), helpers))
}
