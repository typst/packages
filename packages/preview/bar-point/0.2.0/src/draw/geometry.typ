// src/draw/geometry.typ
// coordinate geometry for points, bar slots, and borne-off trays

// compute canvas coordinates (cx, cy) for a point (1..24) or borne-off tray slot (0 = bottom, 25 = top)
#let checker-coordinates(
  idx,
  k,
  radius,
  diameter,
  board-h,
  board-w,
  tri-w,
  bar-w,
  clockwise,
) = {
  if idx == 0 or idx == 25 {
    let col = calc.rem(k, 3)
    let row = calc.floor(k / 3)
    let cx = if clockwise {
      -0.24 - (col * 0.28)
    } else {
      board-w + 0.24 + (col * 0.28)
    }
    let cy = if idx == 0 {
      0.26 + (row * 0.58)
    } else {
      board-h - 0.26 - (row * 0.58)
    }
    return (cx, cy)
  }

  let is-top = idx >= 13
  let i = if clockwise {
    if is-top { 24 - idx } else { idx - 1 }
  } else {
    if is-top { idx - 13 } else { 12 - idx }
  }
  let x-offset = if i < 6 { i * tri-w } else { i * tri-w + bar-w }
  let cx = x-offset + tri-w / 2
  let cy = if is-top { board-h - radius - k * diameter } else { radius + k * diameter }
  (cx, cy)
}
