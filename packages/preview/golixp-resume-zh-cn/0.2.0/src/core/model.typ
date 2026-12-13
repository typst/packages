// 两种入口共用字段、默认值和校验。保留 Typst 内容、路径与链接，排版交给主题。
#let make-profile(name: none, role: none, details: (), contacts: (), photo: none, photo-width: auto) = {
  assert(name != none, message: "profile 缺少 name，请填写姓名")
  assert(type(details) == array, message: "details 请传入数组，例如 ([北京], [两周内到岗])")
  assert(type(contacts) == array, message: "contacts 请传入数组")
  assert(photo == none or type(photo) in (path, content), message: "photo 请传入 path(\"photo.jpg\") 或 Typst 内容")
  for contact in contacts {
    if type(contact) == dictionary {
      assert("content" in contact, message: "联系方式缺少 content")
    }
  }
  (name: name, role: role, details: details, contacts: contacts, photo: photo, photo-width: photo-width)
}

#let entry(title: none, subtitle: none, period: none, location: none, link: none, tags: (), body: none) = {
  assert(title != none, message: "entry 缺少 title，请填写条目标题")
  assert(type(tags) == array, message: "tags 请传入数组，例如 (\"Go\",)")
  (title: title, subtitle: subtitle, period: period, location: location, link: link, tags: tags, body: body)
}

#let skills(category: none, items: none, width: auto) = {
  assert(category != none, message: "skills 缺少 category，请填写技能分类")
  assert(type(items) in (array, str, content), message: "技能请传入数组、字符串或 Typst 内容")
  (category: category, items: items, width: width)
}

#let normalize-item(value) = {
  if type(value) == dictionary {
    if "category" in value { skills(..value) } else { entry(..value) }
  } else {
    assert(type(value) in (str, content), message: "章节条目请使用经历、技能、字符串或 Typst 内容")
    value
  }
}

#let normalize(profile: none, summary: none, sections: ()) = {
  assert(profile == none or type(profile) == dictionary, message: "profile 请传入个人信息字典")
  assert(summary == none or type(summary) in (str, content), message: "summary 请传入字符串或 Typst 内容")
  assert(type(sections) == array, message: "sections 请传入章节数组")
  let ids = ()
  let groups = ()
  for section in sections {
    assert(type(section) == dictionary and "title" in section and "items" in section, message: "章节需要 title 和 items")
    assert(type(section.items) == array, message: "章节的 items 请传入数组")
    assert("id" in section and type(section.id) == str and section.id != "", message: "章节需要非空字符串 id")
    assert(section.id not in ids, message: "章节 id 重复：" + section.id)
    ids.push(section.id)
    groups.push((..section, items: section.items.map(normalize-item)))
  }
  (profile: if profile != none { make-profile(..profile) }, summary: summary, sections: groups)
}
