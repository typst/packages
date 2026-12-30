#import "../utils/metrics.typ": typography
#import "../layouts/matter.typ": front-break

#let abstract-page(config, body, keywords: (), english: false) = {
  let title = if english { [ABSTRACT] } else { [摘要] }
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: true,
    supplement: title,
    title,
  )
  set text(lang: if english { "en" } else { "zh" })
  body
  v(typography(config).baseline)
  // Anchor the last line for blank-verso detection.
  let end = label("uestc-abstract-end-" + if english { "en" } else { "zh" })
  let prefix = strong(if english { [Keywords:] } else { [关键词：] })
  let separator = if english { "; " } else { "；" }
  grid(
    columns: (auto, 1fr),
    // Grid cells trim trailing spaces.
    column-gutter: if english { 0.25em } else { 0pt },
    prefix,
    par(
      first-line-indent: 0pt,
    )[#keywords.join(separator)#metadata("uestc-front-end")#end],
  )
  front-break(config, end)
}
