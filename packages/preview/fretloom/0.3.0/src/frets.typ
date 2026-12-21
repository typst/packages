// A narrow set of figures for six-line tablature. The design height is
// 5.6 pt. Rounded forms overshoot the cap and baseline by 0.06 pt.
#let move(x,y) = curve.move((x*1pt,y*1pt))
#let line(x,y) = curve.line((x*1pt,y*1pt))
#let bend(a,b,c,d,x,y) = curve.cubic((a*1pt,b*1pt),(c*1pt,d*1pt),(x*1pt,y*1pt))
#let close = curve.close(mode: "straight")
#let pen = (thickness: 0.75pt, join: "miter", cap: "butt")
#let glyph(width, ..path) = (width: width, body: curve(stroke: pen, ..path))
#let six = glyph(3.4, move(2.93,1.39), bend(2.84,0.69,2.45,0.32,1.87,0.32),
  bend(0.85,0.32,0.35,1.4,0.4,3.21), bend(0.42,4.58,0.86,5.28,1.74,5.28),
  bend(2.52,5.28,3.01,4.64,3.01,3.72), bend(3.01,2.82,2.55,2.2,1.82,2.2),
  bend(1.16,2.2,0.66,2.65,0.42,3.3))
#let forms = (
  "0": glyph(3.4, move(1.7,0.32), bend(2.67,0.32,3.01,1.22,3.01,2.8),
    bend(3.01,4.38,2.67,5.28,1.7,5.28), bend(0.73,5.28,0.39,4.38,0.39,2.8),
    bend(0.39,1.22,0.73,0.32,1.7,0.32), close),
  "1": (width: 2.05, body: curve(stroke: none, fill: black, move(0.02,1.12),
    bend(0.71,0.89,1.11,0.48,1.38,0), line(2.05,0), line(2.05,5.6), line(1.25,5.6),
    line(1.25,1.24), bend(0.91,1.54,0.5,1.76,0.02,1.91), close)),
  "2": glyph(3.37, move(0.42,1.79), bend(0.45,0.86,0.93,0.32,1.74,0.32),
    bend(2.47,0.32,2.95,0.82,2.95,1.61), bend(2.95,2.36,2.43,2.89,1.71,3.58),
    bend(1.03,4.24,0.61,4.61,0.48,5.01), line(0.48,5.225), line(3.33,5.225)),
  "3": glyph(3.38, move(0.46,1.54), bend(0.55,0.72,1.04,0.32,1.72,0.32),
    bend(2.43,0.32,2.91,0.8,2.91,1.49), bend(2.91,2.11,2.45,2.66,1.68,2.66),
    line(1.33,2.66), move(1.68,2.66), bend(2.58,2.66,3,3.17,3,3.91),
    bend(3,4.74,2.46,5.28,1.69,5.28), bend(0.97,5.28,0.51,4.84,0.38,4.02)),
  "4": glyph(3.64, move(2.61,5.6), line(2.61,0.36), line(2.43,0.36),
    line(0.39,3.72), line(0.39,3.94), line(3.64,3.94)),
  "5": glyph(3.4, move(3.07,0.375), line(0.83,0.375), line(0.57,2.49), line(0.78,2.56),
    bend(1.04,2.27,1.33,2.13,1.78,2.13), bend(2.56,2.15,3.01,2.76,3.01,3.67),
    bend(3.01,4.65,2.49,5.28,1.68,5.28), bend(0.95,5.28,0.48,4.83,0.38,4.07)),
  "6": six,
  "7": glyph(3.38, move(0.05,0.375), line(2.98,0.375), line(2.98,0.51),
    bend(1.71,2.36,1.15,4.12,1.02,5.6)),
  "8": glyph(3.44, move(1.72,2.61), bend(0.97,2.61,0.52,2.15,0.52,1.45),
    bend(0.52,0.78,1.03,0.32,1.72,0.32), bend(2.41,0.32,2.92,0.78,2.92,1.45),
    bend(2.92,2.15,2.47,2.61,1.72,2.61), close, move(1.72,2.61),
    bend(2.56,2.61,3.05,3.15,3.05,3.95), bend(3.05,4.75,2.52,5.28,1.72,5.28),
    bend(0.92,5.28,0.39,4.75,0.39,3.95), bend(0.39,3.15,0.88,2.61,1.72,2.61), close),
  "9": (width: six.width, body: rotate(180deg, origin: top + left, six.body)),
  "x": glyph(3.54, move(0.34,0.89), line(3.2,4.71), move(3.2,0.89), line(0.34,4.71)),
  "<": glyph(2.45, move(2.11,0.47), line(0.48,2.8), line(2.11,5.13)),
  ">": glyph(2.45, move(0.34,0.47), line(1.97,2.8), line(0.34,5.13)),
  "(": glyph(1.85, move(1.58,0.02), bend(0,1.74,0,3.86,1.58,5.58)),
  ")": glyph(1.85, move(0.27,0.02), bend(1.85,1.74,1.85,3.86,0.27,5.58)),
)
#let number(label, size: 8) = {
  let value = str(label)
  let width = 0
  let outlines = []
  for (i, c) in value.clusters().enumerate() {
    if i > 0 { width += if c == "1" { 1.03 } else { 0.85 } }
    let shape = forms.at(c)
    // The 9 reuses the 6, rotated around its top left corner.
    let origin = if c == "9" { (width + shape.width, 5.6) } else { (width, 0) }
    outlines += place(top + left, dx: origin.first()*1pt, dy: origin.last()*1pt, shape.body)
    width += shape.width
  }
  let digits = box(width: width*1pt, height: 5.6pt, {
    outlines
    // Keep the visible number selectable in PDF at the same position.
    let words = text(font: "DejaVu Sans Mono", size: 7.7pt, fill: rgb("#0000"), stroke: none,
      tracking: 0pt, top-edge: "cap-height", bottom-edge: "baseline", value)
    place(center + horizon, context scale(x: width*1pt/measure(words).width*100%, reflow: true, words))
  })
  if size == 8 { digits } else { scale(size/8*100%, reflow: true, digits) }
}
