// src/draw/board.typ
// cetz rendering for board frame, home-board markers, points, labels, and point checkers

#import "@preview/cetz:0.5.2": draw
#import draw: rect, circle, line, content, group

// draw outer board background, border frame, and central bar
#let draw-board-frame(
  left-ext,
  right-ext,
  top-margin,
  bot-margin,
  board-h,
  bar-x1,
  bar-x2,
  show-bg,
  show-border,
  scale,
  palette,
  rounded,
) = {
  let rect-radius = if rounded { 0.2 } else { 0.0 }
  if show-bg {
    rect(
      (left-ext, -bot-margin),
      (right-ext, board-h + top-margin),
      fill: palette.bg,
      stroke: none,
      radius: rect-radius,
    )
  }
  if show-border {
    rect(
      (left-ext, -bot-margin),
      (right-ext, board-h + top-margin),
      fill: none,
      stroke: (paint: palette.border, thickness: 2pt * scale),
      radius: rect-radius,
    )
  }
  rect((bar-x1, 0), (bar-x2, board-h), fill: palette.bar, stroke: none)
}

// draw horizontal accent markers highlighting each player's home board
#let draw-homeboard-markers(
  board-w,
  board-h,
  tri-w,
  bar-w,
  scale,
  clockwise,
  palette,
  show-labels,
  marker-thickness,
  label-size,
) = {
  let (x-start, x-end) = if clockwise {
    (0.0, 6 * tri-w)
  } else {
    (6 * tri-w + bar-w, board-w)
  }
  let proportional-offset = ((label-size * scale) / 1pt) * 0.016
  let bot-y = if show-labels { -0.15 } else { -proportional-offset }
  let top-y = if show-labels { board-h + 0.15 } else { board-h + proportional-offset }

  line(
    (x-start + 0.05, bot-y),
    (x-end - 0.05, bot-y),
    stroke: (paint: palette.light-checker, thickness: marker-thickness * scale, cap: "round"),
  )
  line(
    (x-start + 0.05, top-y),
    (x-end - 0.05, top-y),
    stroke: (paint: palette.dark-checker, thickness: marker-thickness * scale, cap: "round"),
  )
}

// draw a vertical stack of checkers on a point (capped at 5 with overflow number)
#let draw-point-checkers(x, cy-start, count, direction, radius, diameter, scale, palette) = {
  group({
    let is-bottom = count > 0
    let fill = if is-bottom { palette.light-checker } else { palette.dark-checker }
    let stroke-col = if is-bottom { palette.light-border } else { palette.dark-border }
    let text-col = if is-bottom { palette.light-border } else { palette.light-checker }
    let abs-count = calc.abs(count)

    for k in range(calc.min(abs-count, 5)) {
      let cy = cy-start + direction * (k * diameter)
      circle(
        (x, cy),
        radius: radius - 0.015,
        fill: fill,
        stroke: (1pt * scale) + stroke-col,
      )
      if abs-count > 5 and k == 4 {
        content(
          (x, cy),
          text(font: palette.font, fill: text-col, weight: "bold", size: 9pt * scale, str(abs-count)),
        )
      }
    }
  })
}

// draw all 24 point triangles, optional point number labels, and point checkers
#let draw-points-and-checkers(
  top-indices,
  bot-indices,
  points,
  tri-w,
  tri-h,
  bar-w,
  board-h,
  radius,
  diameter,
  show-labels,
  scale,
  palette,
  label-size,
  show-home-markers,
) = {
  let label-fill = palette.point-label-colour
  let effective-label-size = if label-size != none { label-size } else { palette.point-label-size }
  let clear-offset = if show-home-markers { 0.48 } else { 0.40 }

  // top row (points 13..24)
  for (k, idx) in top-indices.enumerate() {
    let count = points.at(idx - 1)
    let shift-x = if k >= 6 { bar-w } else { 0.0 }
    let cx = (k * tri-w) + (tri-w / 2) + shift-x
    let tri-fill = if calc.even(idx) { palette.dark-point } else { palette.light-point }

    line(
      (cx - tri-w / 2, board-h),
      (cx + tri-w / 2, board-h),
      (cx, board-h - tri-h),
      close: true,
      fill: tri-fill,
      stroke: 0pt,
    )

    if show-labels {
      content(
        (cx, board-h + clear-offset),
        text(font: palette.point-label-font, size: effective-label-size * scale, fill: label-fill, str(idx)),
        anchor: "center",
      )
    }
    if count != 0 {
      draw-point-checkers(cx, board-h - radius, count, -1.0, radius, diameter, scale, palette)
    }
  }

  // bottom row (points 1..12)
  for (k, idx) in bot-indices.enumerate() {
    let count = points.at(idx - 1)
    let shift-x = if k >= 6 { bar-w } else { 0.0 }
    let cx = (k * tri-w) + (tri-w / 2) + shift-x
    let tri-fill = if calc.even(idx) { palette.dark-point } else { palette.light-point }

    line(
      (cx - tri-w / 2, 0.0),
      (cx + tri-w / 2, 0.0),
      (cx, tri-h),
      close: true,
      fill: tri-fill,
      stroke: 0pt,
    )

    if show-labels {
      content(
        (cx, -clear-offset),
        text(font: palette.point-label-font, size: effective-label-size * scale, fill: label-fill, str(idx)),
        anchor: "center",
      )
    }
    if count != 0 {
      draw-point-checkers(cx, radius, count, 1.0, radius, diameter, scale, palette)
    }
  }
}
