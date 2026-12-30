// src/draw/arrows.typ
// cetz rendering for dashed ghost destination checkers and bezier movement arrows

#import "@preview/cetz:0.5.2": draw
#import draw: rect, circle, bezier, group
#import "geometry.typ": checker-coordinates

#let _bezier-control-y(start-pt, end-pt, from-pt, to-pt, lane-idx, board-h) = {
  let my = (start-pt.at(1) + end-pt.at(1)) / 2
  let dx = calc.abs(end-pt.at(0) - start-pt.at(0))
  let dynamic-arc = 0.45 + (dx * 0.10)

  if to-pt == 0 or to-pt == 25 {
    let lift = 0.15 + (lane-idx * 0.55)
    if start-pt.at(1) > board-h / 2 { my - lift } else { my + lift }
  } else if from-pt == 25 {
    // entering from top half of bar onto 19..24: curve downward toward center
    my - 0.30 - (dx * 0.08) - (lane-idx * 0.18)
  } else if from-pt == 0 {
    // entering from bottom half of bar onto 1..6: curve upward toward center
    my + 0.30 + (dx * 0.08) + (lane-idx * 0.18)
  } else if from-pt <= 12 and to-pt <= 12 {
    my + dynamic-arc + (lane-idx * 0.22)
  } else if from-pt >= 13 and to-pt >= 13 {
    my - dynamic-arc - (lane-idx * 0.22)
  } else if from-pt >= 13 and to-pt <= 12 {
    // moving from top half down to bottom half: bow gently upward/leftward by lane-idx
    my + 0.25 + (dx * 0.08) + (lane-idx * 0.32)
  } else {
    // moving from bottom half up to top half: bow gently downward/leftward by lane-idx
    my - 0.25 - (dx * 0.08) - (lane-idx * 0.32)
  }
}

// infer which player owns the moving checker from its source point, falling back to active turn
#let _infer-mover(from-pt, points, turn) = {
  if from-pt == 25 {
    1
  } else if from-pt == 0 {
    -1
  } else if from-pt >= 1 and from-pt <= 24 {
    let cnt = points.at(from-pt - 1)
    if cnt > 0 { 1 } else if cnt < 0 { -1 } else { turn }
  } else {
    turn
  }
}

// draw dashed ghost checkers at destination points and bezier arrows showing move paths
#let draw-moves(
  moves,
  points,
  bar,
  borne-off,
  turn,
  radius,
  diameter,
  board-h,
  tri-w,
  bar-w,
  scale,
  palette,
  arrow-mark: "circle",
  clockwise: true,
  tray-checker-size: 0.0,
  show-pips: true,
) = {
  if moves.len() == 0 { return }
  group({
    let total-incoming = (:)
    let board-w = 12 * tri-w + bar-w
    let tri-h = board-h * 0.42
    let slat-w = 0.23
    let row-gap = 0.06
    let row-pitch = ((tri-h + row-gap) / 5) + (tray-checker-size * 0.15)
    let slat-h = row-pitch - row-gap

    // sort so longer moves from the same source peel from the outer/top checker first
    let sorted-moves = moves.sorted(key: mv => {
      let from-pt = mv.at(0)
      let dist = calc.abs(mv.at(1) - from-pt)
      if from-pt == 0 or from-pt == 25 {
        from-pt * 100 - dist
      } else {
        from-pt * 100 + dist
      }
    })

    for mv in sorted-moves {
      let dst-key = str(mv.at(1))
      total-incoming.insert(dst-key, total-incoming.at(dst-key, default: 0) + 1)
    }

    let get-point-xy(idx, k, is-destination) = {
      if (idx == 0 or idx == 25) and not is-destination {
        let bar-cx = (6 * tri-w) + bar-w / 2
        let starting-y = if show-pips { 1.2 } else { 0.35 }
        // idx 25 is bottom player's bar (top half); idx 0 is top player's bar (bottom half)
        let cy = if idx == 25 {
          board-h - radius - starting-y - (k * diameter)
        } else {
          radius + starting-y + (k * diameter)
        }
        (bar-cx, cy)
      } else {
        checker-coordinates(idx, k, radius, diameter, board-h, board-w, tri-w, bar-w, clockwise)
      }
    }

    let ghost-counts = (:)
    let source-counts = (:)
    let arrow-data = ()

    for mv in sorted-moves {
      let (from-pt, to-pt) = mv
      let mover = _infer-mover(from-pt, points, turn)
      let moving-base-colour = if mover == 1 { palette.light-checker } else { palette.dark-checker }
      let ghost-fill = moving-base-colour.transparentize(60%)
      let target-stroke-colour = if mover == 1 { palette.light-border } else { palette.dark-border }

      let src-key = str(from-pt)
      let peeling = source-counts.at(src-key, default: 0)

      // on the bar, k=0 is already the outermost checker; on points, k=max-1 is the outermost checker
      let src-k = if from-pt == 0 or from-pt == 25 {
        calc.min(peeling, 2)
      } else {
        let base-src-count = calc.abs(points.at(from-pt - 1))
        calc.max(0, calc.min(base-src-count, 5) - 1 - peeling)
      }

      let start-pt = get-point-xy(from-pt, src-k, false)
      source-counts.insert(src-key, peeling + 1)

      let dst-key = str(to-pt)
      let extra = ghost-counts.at(dst-key, default: 0)

      if to-pt == 0 or to-pt == 25 {
        let total-ghosts = total-incoming.at(dst-key, default: 0)
        // assign bearoff tray slots so arrows do not cross in clockwise or counter-clockwise layouts
        let tray-offset = if clockwise { total-ghosts - 1 - extra } else { extra }
        let target-slot-idx = if to-pt == 25 {
          borne-off.top + tray-offset
        } else {
          borne-off.bottom + tray-offset
        }
        let row = calc.floor(target-slot-idx / 3)
        let cx = get-point-xy(to-pt, target-slot-idx, true).at(0)
        let cy = if to-pt == 25 {
          board-h - slat-h / 2 - (row * row-pitch)
        } else {
          slat-h / 2 + (row * row-pitch)
        }
        let final-pt = (cx, cy)
        rect(
          (final-pt.at(0) - slat-w / 2, final-pt.at(1) - slat-h / 2),
          (final-pt.at(0) + slat-w / 2, final-pt.at(1) + slat-h / 2),
          fill: ghost-fill,
          stroke: (paint: target-stroke-colour, thickness: 1pt * scale, dash: "dashed"),
          radius: 0.02,
        )
        arrow-data.push((start-pt: start-pt, end-pt: final-pt, from-pt: from-pt, to-pt: to-pt, lane: extra))
      } else {
        let base-dst-count = calc.abs(points.at(to-pt - 1))
        // fill destination slots from rail outward (base + extra) so cross-board arrows stay parallel
        let dst-k = calc.min(base-dst-count, 5) + extra
        let end-pt = get-point-xy(to-pt, dst-k, true)
        circle(
          end-pt,
          radius: radius - 0.015,
          fill: ghost-fill,
          stroke: (paint: target-stroke-colour, thickness: 1pt * scale, dash: "dashed"),
        )
        arrow-data.push((start-pt: start-pt, end-pt: end-pt, from-pt: from-pt, to-pt: to-pt, lane: peeling))
      }
      ghost-counts.insert(dst-key, extra + 1)
    }

    for arrow in arrow-data {
      let mx = (arrow.start-pt.at(0) + arrow.end-pt.at(0)) / 2
      let ctrl-y = _bezier-control-y(arrow.start-pt, arrow.end-pt, arrow.from-pt, arrow.to-pt, arrow.lane, board-h)
      bezier(
        arrow.start-pt,
        arrow.end-pt,
        (mx, ctrl-y),
        stroke: (cap: "round", paint: palette.arrow, thickness: 2.5pt * scale),
        mark: (end: arrow-mark, fill: palette.arrow, scale: 0.6 * scale),
      )
    }
  })
}
