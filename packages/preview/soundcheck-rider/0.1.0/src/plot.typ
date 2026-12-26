#import "words.typ": number, settings

#let pen = 0.8pt + black

// A line drawing of `w` x `d` with the audience at the bottom edge.
#let poly(w, d, fill: white, ..points) = place(polygon(
  fill: fill,
  stroke: pen,
  ..points.pos().map(((x, y)) => (x * w, y * d)),
))
#let dot(w, d, x, y, r, fill: white) = place(
  dx: x * w - r * w,
  dy: y * d - r * w,
  circle(radius: r * w, fill: fill, stroke: pen),
)

/// Anything on or next to the stage, drawn to scale.
///
/// - x (float): metres from the left stage edge, seen from the audience, to the centre of the item
/// - y (float): metres from the front edge to the centre of the item
/// - w (float): width in metres
/// - d (float): depth in metres
/// - label (content): name of the item
/// - ch (int, str, none): channel number or range, for example "1–4"
/// - rot (angle): rotation; without it the front faces the audience
/// - at (alignment): where the label goes: center, top, bottom, left or right
/// - draw (function, auto): own drawing, called with width, depth and accent colour
#let item(x, y, w: 1, d: 0.6, label: none, ch: none, rot: 0deg, at: center, draw: auto) = (
  x: x, y: y, w: w, d: d, label: label, ch: ch, rot: rot, at: at, circuit: none,
  draw: if draw == auto { (w, d, accent) => place(rect(width: w, height: d, fill: white, stroke: pen)) } else { draw },
)

/// Raised part of the stage. `height` in metres is added to the label.
#let riser(x, y, w: 2, d: 2, height: none, label: none, ..rest) = (
  item(x, y, w: w, d: d, label: label, at: top + left, ..rest, draw: (w, d, accent) => place(rect(width: w, height: d, fill: luma(222), stroke: pen)))
    + (height: height)
)

#let speaker(x, y, w: 0.7, d: 0.6, label: none, at: bottom, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => poly(w, d, fill: luma(60), (0, 1), (1, 1), (0.8, 0), (0.2, 0)),
)

#let sub(x, y, w: 1.1, d: 0.7, label: none, at: bottom, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    place(rect(width: w, height: d, fill: luma(60), stroke: pen))
    place(dx: 0.08 * w, dy: 0.86 * d, line(length: 0.84 * w, stroke: 1pt + white))
  },
)

/// Floor monitor. It faces the musician, so `rot` counts from there.
#let wedge(x, y, w: 0.6, d: 0.4, label: none, at: center, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    poly(w, d, (0, 0), (1, 0), (0.86, 1), (0.14, 1))
    place(dx: 0.03 * w, dy: 0.2 * d, line(length: 0.94 * w, stroke: 0.5pt))
  },
)

#let amp(x, y, w: 0.7, d: 0.35, label: none, at: top, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    place(rect(width: w, height: d, fill: white, stroke: pen))
    place(dy: 0.7 * d, line(length: w, stroke: pen))
  },
)

#let keys(x, y, w: 1.3, d: 0.45, label: none, at: top, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    place(rect(width: w, height: d, fill: white, stroke: pen))
    let n = 14
    for i in range(1, n) { place(dx: w * i / n, line(angle: 90deg, length: 0.55 * d, stroke: 0.4pt)) }
    place(dy: 0.55 * d, line(length: w, stroke: 0.4pt))
  },
)

#let drums(x, y, w: 1.8, d: 1.5, label: none, at: top, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    dot(w, d, 0.5, 0.66, 0.17)
    dot(w, d, 0.36, 0.36, 0.09)
    dot(w, d, 0.55, 0.32, 0.09)
    dot(w, d, 0.76, 0.34, 0.12)
    dot(w, d, 0.24, 0.16, 0.1)
    dot(w, d, 0.1, 0.3, 0.1, fill: luma(200))
    dot(w, d, 0.16, 0.68, 0.13, fill: luma(200))
    dot(w, d, 0.86, 0.72, 0.13, fill: luma(200))
    dot(w, d, 0.5, 0.06, 0.07, fill: luma(60))
  },
)

/// Table with two players and a mixer.
#let booth(x, y, w: 2, d: 0.7, label: none, at: top, ..rest) = item(
  x, y, w: w, d: d, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    place(rect(width: w, height: d, fill: white, stroke: pen))
    for side in (0.06, 0.66) {
      place(dx: side * w, dy: 0.18 * d, rect(width: 0.28 * w, height: 0.64 * d, stroke: 0.5pt))
      place(dx: side * w + 0.14 * w - 0.2 * d, dy: 0.3 * d, circle(radius: 0.2 * d, stroke: 0.5pt))
    }
    place(dx: 0.38 * w, dy: 0.18 * d, rect(width: 0.24 * w, height: 0.64 * d, stroke: 0.5pt))
  },
)

#let mic(x, y, w: 0.26, label: none, at: top, ..rest) = item(
  x, y, w: w, d: w, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    place(dx: 0.5 * w, dy: 0.5 * d, line(angle: 90deg, length: 0.9 * d, stroke: pen))
    dot(w, d, 0.5, 0.35, 0.35, fill: black)
  },
)

#let person(x, y, w: 0.5, label: none, at: top, ..rest) = item(
  x, y, w: w, d: w, label: label, at: at, ..rest,
  draw: (w, d, accent) => {
    place(dy: 0.28 * d, ellipse(width: w, height: 0.44 * d, fill: white, stroke: pen))
    dot(w, d, 0.5, 0.5, 0.2, fill: luma(200))
  },
)

/// Power outlet with the circuit number from the power plan.
#let outlet(x, y, circuit: 1, w: 0.36) = (
  item(x, y, w: w, d: w, draw: (w, d, accent) => place(rect(width: w, height: d, fill: accent, stroke: none)))
    + (circuit: circuit)
)

/// Top view of the stage, to scale and as wide as the text.
///
/// - width (float): stage width in metres
/// - depth (float): stage depth in metres
/// - margin (float, dictionary): space around the stage in metres, for example `(x: 1.6, top: 0.4, bottom: 1.2)`
/// - deck (array, none): size of one stage deck, drawn as thin joints
/// - items (arguments): everything on the stage, later items lie on top
#let stage-plot(width: 6, depth: 4, margin: 1, deck: (2, 1), ..items) = layout(size => context {
  let s = settings.get()
  let w = s.words
  let m = if type(margin) == dictionary { margin } else { (rest: margin) }
  let side(..names) = {
    for n in names.pos() { if n in m { return m.at(n) } }
    m.at("rest", default: 1)
  }
  let (ml, mr) = (side("left", "x"), side("right", "x"))
  let (mt, mb) = (side("top", "y"), side("bottom", "y"))
  let u = size.width / (width + ml + mr)
  let put(x, y, body) = place(top + left, dx: (ml + x) * u, dy: (mt + depth - y) * u, body)
  let small(b, ..a) = text(font: s.mono, size: 7.5pt, ..a, b)
  let chip(b) = box(fill: black, inset: (x: 2pt, y: 1.4pt), small(str(b), fill: white, size: 7pt))
  let metres(v) = number(v, digits: if calc.fract(float(v)) == 0 { 0 } else { 1 }, lang: s.lang) + " m"

  block(width: 100%, height: (depth + mt + mb) * u, breakable: false, {
    put(0, depth, rect(width: width * u, height: depth * u, fill: luma(242), stroke: 1.2pt))
    if deck != none {
      for i in range(1, calc.ceil(width / deck.at(0))) {
        put(i * deck.at(0), depth, line(angle: 90deg, length: depth * u, stroke: 0.4pt + luma(170)))
      }
      for i in range(1, calc.ceil(depth / deck.at(1))) {
        put(0, i * deck.at(1), line(length: width * u, stroke: 0.4pt + luma(170)))
      }
    }

    for i in items.pos() {
      let (iw, id) = (i.w * u, i.d * u)
      put(i.x - i.w / 2, i.y + i.d / 2, box(width: iw, height: id, rotate(i.rot, origin: center, box(width: iw, height: id, (i.draw)(iw, id, s.accent)))))
    }
    // Labels come last, so that nothing covers them.
    for i in items.pos() {
      let (iw, id) = (i.w * u, i.d * u)
      if i.circuit != none {
        put(i.x - i.w / 2, i.y + i.d / 2, box(width: iw, height: id, align(center + horizon, small(str(i.circuit), fill: white, weight: "bold"))))
      }
      let raised = i.at("height", default: none)
      if i.label != none or i.ch != none or raised != none {
        let tag = {
          set text(size: 8.5pt)
          set par(leading: 0.35em)
          if i.label != none { strong(i.label) }
          if raised != none { [ ] + small("+" + metres(raised)) }
          if i.ch != none {
            if i.label != none { [ ] }
            chip(i.ch)
          }
        }
        // Rotated items get their label next to the turned outline.
        let (bw, bd) = (
          calc.abs(calc.cos(i.rot)) * i.w + calc.abs(calc.sin(i.rot)) * i.d,
          calc.abs(calc.sin(i.rot)) * i.w + calc.abs(calc.cos(i.rot)) * i.d,
        )
        let gap = 2.5pt
        let t = measure(tag)
        let (cx, cy) = ((ml + i.x) * u, (mt + depth - i.y) * u)
        let (dx, dy) = if i.at == top { (cx - t.width / 2, cy - bd * u / 2 - t.height - gap) }
          else if i.at == bottom { (cx - t.width / 2, cy + bd * u / 2 + gap) }
          else if i.at == left { (cx - bw * u / 2 - t.width - gap, cy - t.height / 2) }
          else if i.at == right { (cx + bw * u / 2 + gap, cy - t.height / 2) }
          else if i.at == top + left { (cx - bw * u / 2 + 1.4 * gap, cy - bd * u / 2 + 1.4 * gap) }
          else { (cx - t.width / 2, cy - t.height / 2) }
        place(top + left, dx: dx, dy: dy, tag)
      }
    }

    // Dimensions
    let measure-line(length, angle: 0deg) = {
      let tick(at) = place(dx: at * calc.cos(angle) - 2pt * calc.sin(angle), dy: at * calc.sin(angle) - 2pt * calc.cos(angle), line(angle: angle + 90deg, length: 4pt, stroke: 0.6pt))
      place(line(angle: angle, length: length, stroke: 0.6pt))
      tick(0pt)
      tick(length)
    }
    place(top + left, dx: ml * u, dy: (mt + depth + mb) * u - 5pt, measure-line(width * u))
    place(top + left, dx: ml * u, dy: (mt + depth + mb) * u - 9pt, box(width: width * u, align(center, box(fill: white, inset: (x: 3pt), small(metres(width))))))
    place(top + left, dx: 4pt, dy: mt * u, measure-line(depth * u, angle: 90deg))
    place(top + left, dx: 0pt, dy: mt * u, box(height: depth * u, align(horizon, rotate(-90deg, reflow: true, box(fill: white, inset: (x: 3pt), small(metres(depth)))))))
    place(top + left, dx: ml * u, dy: (mt + depth + mb) * u - 26pt, box(width: width * u, align(center, small(w.audience, size: 9pt))))
  })

  let used = items.pos()
  v(1mm)
  {
    set text(size: 9pt)
    if used.any(i => i.ch != none) { chip("1") + [ #w.channel-key] + h(5mm) }
    if used.any(i => i.circuit != none) {
      box(fill: s.accent, inset: (x: 2pt, y: 1.4pt), small("1", fill: white, size: 7pt)) + [ #w.circuit-key]
    }
  }
})
