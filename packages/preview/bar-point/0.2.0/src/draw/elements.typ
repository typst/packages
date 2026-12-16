// src/draw/elements.typ
// cetz rendering for bar checkers, pip counts, dice, doubling cube, match score, and trays

#import "@preview/cetz:0.5.2": draw
#import draw: rect, circle, content, group
#import "geometry.typ": checker-coordinates

// draw a vertical stack of trapped checkers on the central bar (capped at 3 with overflow number)
#let draw-bar-checkers(x, cy-start, count, is-bottom, direction, radius, diameter, scale, palette) = {
  group({
    let fill = if is-bottom { palette.light-checker } else { palette.dark-checker }
    let stroke-col = if is-bottom { palette.light-border } else { palette.dark-border }
    let text-col = if is-bottom { palette.light-border } else { palette.light-checker }

    for k in range(calc.min(count, 3)) {
      let cy = cy-start + direction * (k * diameter)
      circle(
        (x, cy),
        radius: radius - 0.015,
        fill: fill,
        stroke: (1pt * scale) + stroke-col,
      )
      if count > 3 and k == 2 {
        content(
          (x, cy),
          text(font: palette.font, fill: text-col, weight: "bold", size: 9pt * scale, str(count)),
        )
      }
    }
  })
}

// draw pip count totals at the top and bottom of the central bar
#let draw-pip-counts(bar-cx, pips, board-h, scale, palette, label-size) = {
  let effective-label-size = if label-size != none { label-size } else { palette.point-label-size }

  content(
    (bar-cx, 0.5),
    text(font: palette.font, fill: palette.text, size: (effective-label-size + 1pt) * scale, weight: "bold", str(pips.bottom)),
    anchor: "center",
  )
  content(
    (bar-cx, board-h - 0.5),
    text(font: palette.font, fill: palette.text, size: (effective-label-size + 1pt) * scale, weight: "bold", str(pips.top)),
    anchor: "center",
  )
}

// draw captured checkers on the central bar
// bottom player's trapped checkers sit in the top half of the bar (entering onto 19..24)
// top player's trapped checkers sit in the bottom half of the bar (entering onto 1..6)
#let draw-bar(bar-cx, bar, board-h, radius, diameter, show-pips, scale, palette) = {
  let starting-y = if show-pips { 1.2 } else { 0.35 }

  if bar.bottom > 0 {
    draw-bar-checkers(bar-cx, board-h - radius - starting-y, bar.bottom, true, -1.0, radius, diameter, scale, palette)
  }
  if bar.top > 0 {
    draw-bar-checkers(bar-cx, radius + starting-y, bar.top, false, 1.0, radius, diameter, scale, palette)
  }
}

// draw a single pip dot on a die face
#let _draw-pip(cx, cy, r, fill-col) = {
  circle((cx, cy), radius: r, fill: fill-col, stroke: none)
}

// draw active dice pair on the right-hand side of the board
#let draw-dice(dice, turn, board-h, bar-x2, scale, palette) = {
  if dice.len() == 0 { return }
  group({
    let sorted-dice = dice.sorted().rev()
    let (dice-bg, dice-pip) = if turn == 1 {
      (palette.light-checker, palette.light-border)
    } else {
      (palette.dark-checker, palette.dark-border)
    }

    let die-size = 0.70
    let die-y = board-h / 2 - die-size / 2
    let dice-starts = (bar-x2 + 1.2, bar-x2 + 1.2 + die-size + 0.15)

    for (idx, val) in sorted-dice.enumerate() {
      let dx = dice-starts.at(idx)
      rect(
        (dx, die-y),
        (dx + die-size, die-y + die-size),
        fill: dice-bg,
        stroke: (1pt * scale) + dice-pip,
        radius: 0.08,
      )
      let mcx = dx + die-size / 2
      let mcy = die-y + die-size / 2
      let offset = die-size * 0.25
      let pr = 0.045

      if calc.odd(val) { _draw-pip(mcx, mcy, pr, dice-pip) }
      if val >= 2 {
        _draw-pip(mcx - offset, mcy - offset, pr, dice-pip)
        _draw-pip(mcx + offset, mcy + offset, pr, dice-pip)
      }
      if val >= 4 {
        _draw-pip(mcx - offset, mcy + offset, pr, dice-pip)
        _draw-pip(mcx + offset, mcy - offset, pr, dice-pip)
      }
      if val == 6 {
        _draw-pip(mcx - offset, mcy, pr, dice-pip)
        _draw-pip(mcx + offset, mcy, pr, dice-pip)
      }
    }
  })
}

// draw doubling cube (centered, owned at bottom/top, or offered toward the deciding player)
#let draw-doubling-cube(cube, board-w, board-h, bar-x1, bar-x2, scale, palette) = {
  let display-val = if cube.offered { cube.value * 2 } else { cube.value }
  let val-str = str(display-val)
  let cube-size = 0.48

  let (cx, cy) = if cube.offered {
    let offer-x = if cube.offered-by == 1 { bar-x2 + 1.6 } else { bar-x1 - 1.6 }
    // shift vertically toward the player who must take or drop (opposite of offered-by)
    let offer-y = if cube.offered-by == 1 { board-h / 2 + 0.55 } else { board-h / 2 - 0.55 }
    (offer-x, offer-y)
  } else if cube.owner == 0 {
    (board-w / 2, board-h / 2)
  } else if cube.owner == 1 {
    (board-w / 2, -0.42)
  } else {
    (board-w / 2, board-h + 0.42)
  }

  let cube-stroke-col = palette.at(
    "cube-stroke",
    default: if palette.border == palette.cube-bg { palette.cube-text } else { palette.border },
  )

  rect(
    (cx - cube-size / 2, cy - cube-size / 2),
    (cx + cube-size / 2, cy + cube-size / 2),
    fill: palette.cube-bg,
    stroke: (paint: cube-stroke-col, thickness: 1pt * scale),
    radius: 0.05,
  )
  content(
    (cx, cy),
    text(font: palette.font, size: 8.5pt * scale, weight: "bold", fill: palette.cube-text, val-str),
  )
}

// draw match score and optional crawford badge on the 12/13 point side
#let draw-match-score(match-info, left-ext, right-ext, board-h, clockwise, scale, palette) = {
  if match-info.length <= 0 and match-info.score-bottom == 0 and match-info.score-top == 0 {
    return
  }
  let suffix = if match-info.length > 0 { "/" + str(match-info.length) } else { "" }

  let top-str = str(match-info.score-top) + suffix
  let bot-str = str(match-info.score-bottom) + suffix

  let (score-x, score-anchor) = if clockwise {
    (right-ext - 0.22, "east")
  } else {
    (left-ext + 0.22, "west")
  }

  content(
    (score-x, board-h + 0.42),
    text(font: palette.match-score-font, size: palette.match-score-size * scale, weight: "bold", fill: palette.match-score-colour, top-str),
    anchor: score-anchor,
  )
  content(
    (score-x, -0.42),
    text(font: palette.match-score-font, size: palette.match-score-size * scale, weight: "bold", fill: palette.match-score-colour, bot-str),
    anchor: score-anchor,
  )

  if match-info.crawford {
    content(
      (score-x, board-h / 2),
      text(font: palette.match-score-font, size: palette.match-score-size * scale, weight: "bold", fill: palette.match-score-colour, "Cr"),
      anchor: score-anchor,
    )
  }
}

// draw borne-off checker slats in the side trays (5 rows of 3 spanning the home-board point height)
#let draw-borne-off-trays(
  borne-off,
  board-h,
  board-w,
  tri-w,
  bar-w,
  radius,
  diameter,
  clockwise,
  scale,
  palette,
  show-tray-borders,
  tray-checker-size,
) = {
  let tri-h = board-h * 0.42
  let slat-w = 0.23
  let row-gap = 0.06
  let stroke-thickness = if show-tray-borders { 1pt * scale } else { 0pt }
  let row-pitch = ((tri-h + row-gap) / 5) + (tray-checker-size * 0.15)
  let slat-h = row-pitch - row-gap

  if borne-off.top > 0 {
    for k in range(borne-off.top) {
      let row = calc.floor(k / 3)
      let cx = checker-coordinates(25, k, radius, diameter, board-h, board-w, tri-w, bar-w, clockwise).at(0)
      let cy = board-h - slat-h / 2 - (row * row-pitch)
      rect(
        (cx - slat-w / 2, cy - slat-h / 2),
        (cx + slat-w / 2, cy + slat-h / 2),
        fill: palette.dark-checker,
        stroke: (paint: palette.dark-border, thickness: stroke-thickness),
        radius: 0.02,
      )
    }
  }

  if borne-off.bottom > 0 {
    for k in range(borne-off.bottom) {
      let row = calc.floor(k / 3)
      let cx = checker-coordinates(0, k, radius, diameter, board-h, board-w, tri-w, bar-w, clockwise).at(0)
      let cy = slat-h / 2 + (row * row-pitch)
      rect(
        (cx - slat-w / 2, cy - slat-h / 2),
        (cx + slat-w / 2, cy + slat-h / 2),
        fill: palette.light-checker,
        stroke: (paint: palette.light-border, thickness: stroke-thickness),
        radius: 0.02,
      )
    }
  }
}
