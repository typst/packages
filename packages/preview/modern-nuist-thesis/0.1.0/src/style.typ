#let size = (
  三号: 16pt,
  小二: 18pt,
  小三: 15pt,
  四号: 14pt,
  小四: 12pt,
  五号: 10.5pt,
  小五: 9pt,
)

#let default-fonts = (
  latin: ("Times New Roman", "TeX Gyre Termes"),
  song: ("SimSun", "Songti SC", "Noto Serif CJK SC"),
  hei: ("SimHei", "Heiti SC", "Noto Sans CJK SC"),
  kai: ("KaiTi", "Kaiti SC", "LXGW WenKai"),
)

#let resolve-fonts(overrides, english: false) = {
  for key in overrides.keys() {
    assert(
      key in default-fonts,
      message: "fonts 只支持 latin、song、hei、kai，收到了 " + key,
    )
  }
  let as-array(x) = if type(x) == array { x } else { (x,) }
  let fonts = default-fonts + overrides
  let latin = as-array(fonts.latin).map(name => if english { name } else {
    (name: name, covers: "latin-in-cjk")
  })
  (
    song: latin + as-array(fonts.song),
    hei: latin + as-array(fonts.hei),
    kai: latin + as-array(fonts.kai),
  )
}


#let leading(n) = (1.3 * n - 1) * 1em

#let blank-line = v(1.3 * size.五号 + 0.95 * size.小四)

#let fake-bold(body) = text(weight: "regular", stroke: 0.03em, body)

#let spaced(a, b) = [#a#h(3em)#b]

#let centered-heading(body, display: none, font: (), size: 14pt, ..args) = {
  show heading: it => block(width: 100%, above: 0pt, below: 0pt, {
    set align(center)
    set par(first-line-indent: 0pt)
    text(font: font, size: size, weight: "medium", if display == none { body } else { display })
  })
  heading(level: 1, numbering: none, body, ..args)
}

#let join-lines(body) = {
  if type(body) != content or not body.has("children") { return body }
  let items = body.children
  let is-break(i) = i >= 0 and i < items.len() and items.at(i).func() == linebreak
  items
    .enumerate()
    .filter(((i, x)) => not (
      is-break(i) or (x == [ ] and (is-break(i - 1) or is-break(i + 1)))
    ))
    .map(((i, x)) => x)
    .join()
}

#let trim(body) = {
  if type(body) != content or not body.has("children") { return body }
  let blank(x) = x == [ ] or x.func() == parbreak
  let items = body.children
  while items.len() > 0 and blank(items.first()) { items = items.slice(1) }
  while items.len() > 0 and blank(items.last()) { items = items.slice(0, -1) }
  items.join()
}
