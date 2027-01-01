// src/draw-board.typ
// main cetz canvas layout and drawing orchestrator

#import "@preview/cetz:0.5.2": canvas, draw
#import "draw/board.typ": draw-board-frame, draw-homeboard-markers, draw-points-and-checkers
#import "draw/elements.typ": (
  draw-pip-counts,
  draw-bar,
  draw-dice,
  draw-doubling-cube,
  draw-match-score,
  draw-borne-off-trays,
)
#import "draw/arrows.typ": draw-moves

// render the full backgammon board canvas from a resolved state and theme palette
#let render-board(
  state,
  palette,
  clockwise: true,
  show-bg: true,
  show-border: true,
  show-pips: true,
  show-labels: true,
  show-dice: true,
  show-cube: true,
  show-score: true,
  show-home-markers: true,
  show-tray-borders: true,
  rounded: true,
  scale: 1.0,
  label-size: none,
  marker-thickness: 2.5pt,
  tray-checker-size: 0.0,
  arrow-mark: "circle",
) = {
  canvas({
    draw.scale(x: scale, y: scale)

    let diameter = 0.80
    let radius = diameter / 2
    let board-h = 11 * diameter
    let tri-h = board-h * 0.42
    let tri-w = 0.82
    let bar-w = 0.95
    let board-w = 12 * tri-w + bar-w

    let has-score = show-score and (
      state.match.length > 0 or state.match.score-bottom > 0 or state.match.score-top > 0
    )
    let has-cube-outside = show-cube and not state.cube.offered and state.cube.owner != 0

    let baseline-margin = if show-labels { 0.8 } else { 0.4 }
    let top-margin = if has-cube-outside or has-score { 0.85 } else { baseline-margin }
    let bot-margin = if has-cube-outside or has-score { 0.85 } else { baseline-margin }

    let left-ext = -0.5
    let right-ext = board-w + 0.5

    let has-tray-pieces = (
      state.borne-off.bottom > 0
        or state.borne-off.top > 0
        or state.moves.any(mv => mv.at(1) == 0 or mv.at(1) == 25)
    )
    if has-tray-pieces {
      if clockwise { left-ext = -1.25 } else { right-ext = board-w + 1.25 }
    }

    if has-score {
      let score-pad = 1.65
      if clockwise { right-ext = board-w + score-pad } else { left-ext = -score-pad }
    }

    let bar-x1 = 6 * tri-w
    let bar-x2 = 6 * tri-w + bar-w
    let bar-cx = bar-x1 + bar-w / 2
    let effective-label-size = if label-size != none { label-size } else { palette.point-label-size }

    draw-board-frame(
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
    )

    if show-home-markers {
      draw-homeboard-markers(
        board-w,
        board-h,
        tri-w,
        bar-w,
        scale,
        clockwise,
        palette,
        show-labels,
        marker-thickness,
        effective-label-size,
      )
    }

    if show-pips {
      draw-pip-counts(bar-cx, state.pips, board-h, scale, palette, label-size)
    }

    draw-bar(bar-cx, state.bar, board-h, radius, diameter, show-pips, scale, palette)

    let top-indices = if clockwise { array(range(13, 25)).rev() } else { array(range(13, 25)) }
    let bot-indices = if clockwise { array(range(1, 13)) } else { array(range(1, 13)).rev() }
    draw-points-and-checkers(
      top-indices,
      bot-indices,
      state.checkers,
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
    )

    if show-dice {
      draw-dice(state.dice, state.turn, board-h, bar-x2, scale, palette)
    }

    if show-cube {
      draw-doubling-cube(state.cube, board-w, board-h, bar-x1, bar-x2, scale, palette)
    }

    if show-score {
      draw-match-score(state.match, left-ext, right-ext, board-h, clockwise, scale, palette)
    }

    draw-borne-off-trays(
      state.borne-off,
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
    )

    draw-moves(
      state.moves,
      state.checkers,
      state.bar,
      state.borne-off,
      state.turn,
      radius,
      diameter,
      board-h,
      tri-w,
      bar-w,
      scale,
      palette,
      arrow-mark: arrow-mark,
      clockwise: clockwise,
      tray-checker-size: tray-checker-size,
      show-pips: show-pips,
    )
  })
}
