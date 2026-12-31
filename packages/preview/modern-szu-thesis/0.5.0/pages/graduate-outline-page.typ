#import "bachelor-outline-page.typ": bachelor-outline-page
#import "../utils/style.typ": *

#let graduate-outline-page = bachelor-outline-page.with(
  depth: 3,
  indent: (0em, 1em, 1em),
  doctype: "master",
  title-above-space: 0pt,
  title-down-space: 18pt,
  font: (字体.宋体, 字体.宋体, 字体.宋体),
)
