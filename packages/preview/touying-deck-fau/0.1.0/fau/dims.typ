#let papers = (
  "16-9": (width: 338.7mm, height: 190.5mm),
  "4-3": (width: 254mm, height: 190.5mm),
)

#let base-dims = (
  "16-9": (
    sidebar-left: 14.4mm,
    header: 9mm,
    header-title: 0mm,
    title: 33mm,
    title-inner: 30mm,
    title-line: 10mm,
    title-title-skip: 3.5mm,
    title-skip: 14mm,
    title-skip-left: 5.5mm,
    line-thick: 2mm,
    line-thin: 0.5mm,
    foot: 9mm,
    foot-line-skip: 3mm,
    wordmark: (w: 35mm, h: 20mm),
    wordmark-title: (w: 50.2mm, h: 25.4mm),
    wordmark-left: (w: 144mm, h: 20mm),
    wordmark-box: 60mm,
    right-margin: 3.5mm,
  ),
  "4-3": (
    sidebar-left: 10.8mm,
    header: 5mm,
    header-title: 4mm,
    title: 30mm,
    title-inner: 30mm,
    title-line: 10mm,
    title-title-skip: 3.5mm,
    title-skip: 2.5mm,
    title-skip-left: 4.5mm,
    line-thick: 2mm,
    line-thin: 0.5mm,
    foot: 9mm,
    foot-line-skip: 3mm,
    wordmark: (w: 24.5mm, h: 12.6mm),
    wordmark-title: (w: 40mm, h: 21.9mm),
    wordmark-left: (w: 50mm, h: 12mm),
    wordmark-box: 60mm,
    right-margin: 3.5mm,
  ),
)

#let scale-val(x, s) = {
  if type(x) == length {
    x * s
  } else if type(x) == dictionary {
    x.pairs().map(((k, v)) => (k, scale-val(v, s))).to-dict()
  } else {
    x
  }
}

#let dims(aspect-ratio: "16-9", scale: 1.0) = {
  let d = base-dims.at(aspect-ratio)
  if scale == 1.0 { d } else { scale-val(d, scale) }
}

#let page-args(aspect-ratio: "16-9", scale: 1.0) = {
  let p = papers.at(aspect-ratio)
  (width: p.width * scale, height: p.height * scale)
}

#let margins(d) = (
  top: d.header + d.title,
  bottom: d.foot,
  left: d.sidebar-left,
  right: d.right-margin,
)
