// 允许页面组件通过后置的 <no-auto-pagebreak> 标签跳过自动分页。
// marker 用于区分不同的页面组件，避免多个 <no-auto-pagebreak> 标签互相影响。

#let _auto-pagebreak-prefix = "modern-szu-thesis:auto-pagebreak:"

#let _contains-marker(el, marker) = {
  if el.func() == metadata and el.fields().at("value", default: none) == marker {
    true
  } else if el.has("children") {
    el.children.any(child => _contains-marker(child, marker))
  } else if el.has("child") {
    _contains-marker(el.child, marker)
  } else {
    false
  }
}

// 用法：在组件入口处用 auto-pagebreak("组件名", ..args) 代替 pagebreak(..args)。
// 组件调用后加上 <no-auto-pagebreak> 标签即可跳过这次自动分页。
#let auto-pagebreak(marker, ..args) = {
  let full-marker = _auto-pagebreak-prefix + marker
  [#metadata(full-marker)#context {
    let skip = query(<no-auto-pagebreak>).any(el => _contains-marker(el, full-marker))
    if not skip {
      pagebreak(..args)
    }
  }]
}
