#let anonymous-cover(config) = {
  set align(center)
  v(35mm)
  text(26pt, config.labels.title)
  v(20mm)
  text(20pt, weight: "bold", config.info.title)
  v(15mm)
  text(16pt, config.info.title-en)
  v(25mm)
  text(16pt)[匿名评审稿]
}
