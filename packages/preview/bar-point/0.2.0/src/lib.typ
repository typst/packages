// src/lib.typ
// main entry point for bar-point v2 backgammon board diagrams

#import "parsers.typ": to-xgid
#import "board-state.typ": decode-xgid, apply-overrides
#import "theme-helpers.typ": resolve-theme
#import "draw-board.typ": render-board

// draw a backgammon diagram from an xgid, ogid, or gnuid string with optional one-off overrides
#let backgammon-board(
  id: "XGID=-b----E-C---eE---c-e----B-:0:0:1:32:0:0:0:0:8",
  checkers: none,
  bar: none,
  borne-off: none,
  pips: none,
  turn: none,
  dice: none,
  cube: none,
  match: none,
  moves: (),
  clockwise: true,
  swap-colours: false,
  theme: "default-green",
  font: none,
  font-colour: none,
  adjust-theme: (:),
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
  let xgid = to-xgid(id)
  let base-state = decode-xgid(xgid)
  let state = apply-overrides(
    base-state,
    checkers: checkers,
    bar: bar,
    borne-off: borne-off,
    pips: pips,
    turn: turn,
    dice: dice,
    cube: cube,
    match: match,
  ) + (moves: moves)

  let palette = resolve-theme(
    theme: theme,
    font: font,
    font-colour: font-colour,
    adjust-theme: adjust-theme,
    swap-colours: swap-colours,
    show-bg: show-bg,
  )

  render-board(
    state,
    palette,
    clockwise: clockwise,
    show-bg: show-bg,
    show-border: show-border,
    show-pips: show-pips,
    show-labels: show-labels,
    show-dice: show-dice,
    show-cube: show-cube,
    show-score: show-score,
    show-home-markers: show-home-markers,
    show-tray-borders: show-tray-borders,
    rounded: rounded,
    scale: scale,
    label-size: label-size,
    marker-thickness: marker-thickness,
    tray-checker-size: tray-checker-size,
    arrow-mark: arrow-mark,
  )
}
