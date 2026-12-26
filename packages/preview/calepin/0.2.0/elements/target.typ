#import "../core/target.typ": _is-html, _target

#let _realize(value) = {
  if value == none {
    none
  } else if type(value) == function {
    value()
  } else {
    value
  }
}

#let _select(web, html, paged, fallback) = {
  let value = _realize(if web { html } else { paged })
  if value == none { _realize(fallback) } else { value }
}

#let target(html: none, paged: none, fallback: none) = {
  if _target != none { return _select(_is-html(), html, paged, fallback) }
  // Without Calepin, the choice needs a context, which can only return content.
  // Another value, such as a file name, is the paged one, as it always was.
  let value = _select(false, html, paged, fallback)
  if value != none and type(value) != content { return value }
  context _select(_is-html(), html, paged, fallback)
}
