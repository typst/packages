# bar-point

Draw backgammon board positions, match metadata, and checker movement arrows in Typst using `XGID`, `OGID`, or `GNUID` strings, with optional one-off overrides.

![bar-point board examples](https://github.com/mismatchtea/bar-point/raw/main/examples/bar-point-examples.png)

## Usage

Import `backgammon-board` from the package:

```typst
#import "@preview/bar-point:0.2.0": backgammon-board

#backgammon-board()
```

### Position ID Formats

Pass any `XGID`, `OGID`, or `GNUID` string via `id`:

```typst
#import "@preview/bar-point:0.2.0": backgammon-board

// eXtreme Gammon ID (XGID) with movement arrows
#backgammon-board(
  id: "XGID=-a-B--E-B-a-dDB--b-bcb----:1:1:-1:63:0:0:0:3:8",
  moves: ((14, 9), (13, 10)),
)

// OpenGammon ID (OGID)
#backgammon-board(
  id: "ogid=10B1e2C2e2C1e1B0:0:0:1:32:0:0:0:0",
  theme: "tournament-blue",
)

// GNU Backgammon ID (GNUID)
#backgammon-board(
  id: "GNUID=4HPwATDgc/ABMA:cAkAAAAAAAAA",
  theme: "woodland-brown",
)
```

### One-Off Overrides

Any decoded field (`checkers`, `bar`, `borne-off`, `pips`, `turn`, `dice`, `cube`, `match`) can be overridden individually:

```typst
#import "@preview/bar-point:0.2.0": backgammon-board

#backgammon-board(
  checkers: (
    3, 2, 1, 0, 0, 0,
    0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0,
    0, 0, 0, -2, -2, -1,
  ),
  turn: 1,
  dice: (3, 1),
  cube: (value: 2, owner: 1),
  moves: ((3, 0), (1, 0)),
  theme: "print-grayscale",
)
```

## Themes

Select a preset with `theme`:

- `"default-green"`
- `"tournament-blue"`
- `"woodland-brown"`
- `"high-contrast-dark"`
- `"print-grayscale"`
- `"royal-plum"`
- `"crimson-velvet"`

### Customizing Colours and Fonts

Use `font` and `font-colour` to change all board typography at once, or use `adjust-theme: (...)` to override individual palette keys:

- `text`: Pip count numbers on the central bar.
- `point-label-colour`: Outer `1..24` point numbers.
- `match-score-colour`: Match scores (`3/7`) and `Cr` indicator.
- `cube-text`: Number inside the doubling cube.
- `bg`, `bar`, `border`, `dark-point`, `light-point`, `light-checker`, `dark-checker`, `cube-bg`, `cube-stroke`, `arrow`: Board surface, checker, cube, and arrow colours.

```typst
#import "@preview/bar-point:0.2.0": backgammon-board

#backgammon-board(
  font-colour: rgb("#ffd166"),
  adjust-theme: (
    point-label-colour: rgb("#ffffff"),
  ),
)
```

## Parameters

### Position and Game State

- `id` (`string`, default `"XGID=-b----E-C---eE---c-e----B-:0:0:1:32:0:0:0:0:8"`): Position string in `XGID`, `OGID`, or `GNUID` format.
- `checkers` (`array` or `none`, default `none`): Optional 24-element array overriding point counts (`+` bottom, `-` top).
- `bar` (`dictionary` or `none`, default `none`): Optional `(bottom: int, top: int)` override for captured bar checkers.
- `borne-off` (`dictionary` or `none`, default `none`): Optional `(bottom: int, top: int)` override for borne-off trays (auto-calculated from `15 - on-board` otherwise).
- `pips` (`dictionary` or `none`, default `none`): Optional `(bottom: int, top: int)` override for pip counts (auto-calculated otherwise).
- `turn` (`integer` or `none`, default `none`): Active side (`1` for bottom, `-1` for top).
- `dice` (`array` or `none`, default `none`): Two-integer array of rolled dice, e.g. `(6, 3)`.
- `cube` (`dictionary` or `none`, default `none`): Doubling cube state (`value`, `exp`, `owner`, `offered`, `offered-by`).
- `match` (`dictionary` or `none`, default `none`): Match state (`score-bottom`, `score-top`, `length`, `crawford`).
- `moves` (`array`, default `()`): Pairs of `(from, to)` point indices (`25` = bottom bar, `0` = bottom bear-off tray).

### Layout and Appearance

- `clockwise` (`boolean`, default `true`): Places bottom home board (points `1..6`) on the lower right when `true`, or lower left when `false`.
- `swap-colours` (`boolean`, default `false`): Visually swaps light and dark checker palettes without changing position data.
- `theme` (`string`, default `"default-green"`): Built-in colour and font preset name.
- `font` (`string` or `none`, default `none`): Overrides the theme's monospace font family.
- `font-colour` (`color` or `none`, default `none`): Overrides the theme's text colour across pip counts, point numbers, and match scores.
- `adjust-theme` (`dictionary`, default `(:)`): Overrides specific theme keys (`text`, `point-label-colour`, `match-score-colour`, `cube-text`, `bg`, `arrow`, etc.).
- `show-bg` (`boolean`, default `true`): Draws the outer board background panel; outer labels automatically switch to dark line when `false`.
- `show-border` (`boolean`, default `true`): Draws the outer board border.
- `show-pips` (`boolean`, default `true`): Displays pip counts on the central bar.
- `show-labels` (`boolean`, default `true`): Displays point numbers `1..24`.
- `show-dice` (`boolean`, default `true`): Displays rolled dice.
- `show-cube` (`boolean`, default `true`): Displays the doubling cube.
- `show-score` (`boolean`, default `true`): Displays match scores and Crawford (`Cr`) indicator.
- `show-home-markers` (`boolean`, default `true`): Draws home-board accent stripes.
- `show-tray-borders` (`boolean`, default `true`): Draws outlines around borne-off checkers.
- `rounded` (`boolean`, default `true`): Rounds the outer board corners.
- `scale` (`float`, default `1.0`): Uniform canvas scale factor.
- `label-size` (`length` or `none`, default `none`): Overrides point number font size.
- `marker-thickness` (`length`, default `2.5pt`): Stroke weight for home-board accent stripes.
- `tray-checker-size` (`float`, default `0.0`): Adjusts vertical spacing of borne-off checker slats.
- `arrow-mark` (`string`, default `"circle"`): CeTZ mark style at arrow tips (`"circle"`, `"stealth"`, `">"`, etc.).

## Changelog (0.1.0 to 0.2.0)

- Added native parsing for `XGID`, `OGID`, and `GNUID` position strings via `id`.
- Automatic pip count and borne-off tray calculation from board state.
- Added match score, Crawford indicator, and offered doubling cube rendering.
- Replaced positional checker input with `id` plus named one-off overrides (`checkers`, `bar`, `dice`, `cube`, `match`).
- Added `"royal-plum"` and `"crimson-velvet"` themes, a top-level `font-colour` shortcut, and automatic dark label contrast when `show-bg: false`.
- Changed default orientation to `clockwise: true`.

## Dependencies

Built with [CeTZ](https://github.com/cetz-package/cetz).

## License

MIT License — see `LICENSE` for details.
