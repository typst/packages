#let clip-rect(cx, cy, w, h, tx, ty) = {
  let dx = tx - cx
  let dy = ty - cy

  if dx == 0 and dy == 0 or w == 0 or h == 0 {
    (cx, cy)
  } else {
    let sx = if dx == 0 { 1e99 } else { w / 2 / calc.abs(dx) }
    let sy = if dy == 0 { 1e99 } else { h / 2 / calc.abs(dy) }
    let scale = calc.min(sx, sy)
    (cx + dx * scale, cy + dy * scale)
  }
}

// Where the line from the centre of a diamond toward (tx, ty) leaves it.
#let clip-diamond(cx, cy, w, h, tx, ty) = {
  let dx = tx - cx
  let dy = ty - cy
  if dx == 0 and dy == 0 or w == 0 or h == 0 {
    (cx, cy)
  } else {
    let t = 1 / (calc.abs(dx) / (w / 2) + calc.abs(dy) / (h / 2))
    if t >= 1 { (tx, ty) } else { (cx + dx * t, cy + dy * t) }
  }
}
