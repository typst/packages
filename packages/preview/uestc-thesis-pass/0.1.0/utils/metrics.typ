// TeX pt is 1/72.27 inch; Typst pt/PDF bp is 1/72 inch.
#let texpt = 72 / 72.27 * 1pt
#let body-baseline = 20.16959 * texpt
#let body-top = 15 * texpt
// Typst uses a negative bottom edge; the two edges determine line height.
#let body-bottom = body-baseline - body-top
#let small-baseline = 12.6 * 1.667 * texpt

// Graduate rules use Word/PDF points; undergraduate metrics follow thesisuestc.
#let typography(config) = if config.doctype == "bachelor" {
  (
    unit: texpt,
    baseline: body-baseline,
    top: body-top,
    bottom: body-bottom,
    caption: small-baseline,
  )
} else {
  (unit: 1pt, baseline: 20pt, top: 16.1pt, bottom: 3.9pt, caption: 12.6pt)
}
