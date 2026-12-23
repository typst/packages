// Layout for game-master screens: one page per panel (landscape A4 by default),
// each panel being a grid of cells that hold any component.
//
//   #show: gm-screen.with(theme: themes.fantasy, panels: 3)
//   #panel(columns: 3, rows: 2, title: "Combat")[
//     #cell(colspan: 2)[#random-table(...)]
//     #cell(rowspan: 2, title: "Conditions")[...]
//     #cell[...]
//   ]
//
// Text is never shrunk automatically: content that does not fit in its cell is
// cut off. With `debug: true`, the grid is drawn and overflowing cells are
// shown in red with the amount of overflow.
#import "../themes/plain/theme.typ": plain
#import "../checks/check-gm-screen.typ": check-gm-screen, check-panel, check-cell
#import "common.typ": themed-document, page-background
#import "paper.typ": check-paper, paper-args
#import "../theme/state.typ": theme-state
#import "../frames/backdrop.typ": backdrop-fill, backdrop-covered, check-backdrop

#let _debug-state = state("rpg-forge-screen-debug", false)
#let _margin-state = state("rpg-forge-screen-margin", 1.5cm)
#let _panel-counter = counter("rpg-forge-panel")
// Whether the current cell only spans `auto` rows, which follow its content.
#let _auto-height-state = state("rpg-forge-cell-auto-height", false)
#let _debug-color = rgb("#e4007c")

// A cell of a panel. `x` and `y` (from 0) place it explicitly; by default
// cells fill the grid from left to right, top to bottom.
#let cell(colspan: 1, rowspan: 1, x: auto, y: auto, title: none, body) = {
  check-cell(colspan, rowspan, x, y, title)
  let content = {
    if title != none { heading(level: 2, outlined: false, bookmarked: false, title) }
    body
  }
  // The label tells the cells of the panel from those of grids inside them.
  [#grid.cell(colspan: colspan, rowspan: rowspan, x: x, y: y, layout(size => context {
    // In an `auto` row, the cell takes the height of its content: nothing to cut off.
    if _auto-height-state.get() { return block(width: 100%, above: 0pt, below: 0pt, content) }
    let debug = _debug-state.get()
    let overflow = if debug { measure(content, width: size.width).height - size.height } else { 0pt }
    block(width: 100%, height: 100%, clip: true, above: 0pt, below: 0pt,
      stroke: if overflow > 0.5pt { 1.5pt + _debug-color }, content)
    if overflow > 0.5pt {
      place(bottom + right, box(fill: _debug-color, inset: 3pt,
        text(size: 7pt, fill: white, font: "DejaVu Sans Mono",
          "overflow +" + str(calc.round(overflow.mm(), digits: 1)) + " mm")))
    }
  }))<rpg-forge-cell>]
}

// Turns the positional arguments of `panel` into a list of grid cells:
// `panel[#cell[..] #cell[..]]` and `panel(cell[..], cell[..])` both work.
#let _collect-cells(items) = {
  let cells = ()
  for item in items {
    let children = if item.func() == grid.cell { (item,) }
      else if item.has("children") { item.children }
      else { (item,) }
    for child in children {
      if child.func() == grid.cell {
        cells.push(child)
      } else if child.func() not in ([ ].func(), parbreak, linebreak) {
        panic("a panel only accepts cells: wrap its content in `cell[...]`")
      }
    }
  }
  cells
}

// One panel of the screen, on its own page. `columns` and `rows` give the
// number of equal tracks, or a list of track sizes (e.g. (1fr, 2fr)). An `auto`
// row is as tall as its content.
// `backdrop` (see frames/backdrop.typ) draws a light background (dark for a dark theme) over the page
// decor, inside the frame of the page; `auto` follows the theme's `backdrop`
// key. Components of a panel with a backdrop then skip their own, unless they
// ask for one explicitly.
#let panel(columns: 3, rows: 2, title: none, backdrop: auto, ..items) = {
  check-panel(columns, rows, title, items)
  check-backdrop("panel.backdrop", backdrop)
  let fill-of(theme) = backdrop-fill(theme, if backdrop == auto { theme.at("backdrop", default: none) } else { backdrop })
  let cells = _collect-cells(items.pos())
  let columns = if type(columns) == int { (1fr,) * columns } else { columns }
  let rows = if type(rows) == int { (1fr,) * rows } else { rows }

  page(background: context {
    let theme = theme-state.get()
    page-background(theme, backdrop: fill-of(theme), margin: _margin-state.get())
  }, context {
    _panel-counter.step()
    let theme = theme-state.get()
    backdrop-covered.update(fill-of(theme) != none)
    let gutter = theme.page.column-gutter * 0.75
    let debug = _debug-state.get()

    // Empty tracks, drawn behind the cells in debug mode.
    let tracks = grid(columns: columns, rows: rows, gutter: gutter,
      ..range(columns.len() * rows.len()).map(i => rect(
        width: 100%, height: 100%, fill: _debug-color.transparentize(95%),
        stroke: (paint: _debug-color.transparentize(40%), thickness: 0.5pt, dash: "dashed"),
        align(bottom + right, text(size: 6pt, fill: _debug-color, font: "DejaVu Sans Mono",
          "x" + str(calc.rem(i, columns.len())) + " y" + str(calc.quo(i, columns.len())))))))
    let cells-grid = grid(columns: columns, rows: rows, gutter: gutter, ..cells)

    grid(columns: 1fr, rows: (auto, 1fr), gutter: 0pt,
      // The space below a heading is dropped at the end of a grid cell: add it here.
      if title != none { pad(bottom: 0.8em, heading(level: 1, title)) },
      block(width: 100%, height: 100%, {
        if debug { place(tracks) }
        show grid.cell: it => {
          if it.at("label", default: none) == <rpg-forge-cell> {
            _auto-height-state.update(rows.slice(it.y, calc.min(it.y + it.rowspan, rows.len())).all(r => r == auto))
          }
          it
        }
        cells-grid
      }))
    backdrop-covered.update(false)
  })
}

// Layout for game-master screens. Use it with `#show: gm-screen.with(...)`,
// then write one `panel` per page.
#let gm-screen(
  theme: plain,
  title: none,          // document title (PDF metadata)
  panels: auto,         // expected number of panels (e.g. 3 or 4), checked at the end
  lang: none,
  custom-i18n: none,
  margin: auto,         // auto uses theme.page.screen-margin, then 1.5cm
  debug: false,
  paper: "a4",          // a paper name, or (width: 20cm, height: 25cm)
  orientation: auto,    // "portrait" or "landscape"; auto: landscape, or custom dimensions as given
  body,
) = {
  check-gm-screen(theme, title, panels, lang, custom-i18n, margin, debug)
  check-paper(paper, orientation)
  let margin = if margin != auto { margin } else { theme.page.at("screen-margin", default: 1.5cm) }

  set document(title: title) if type(title) == str
  set page(
    ..paper-args(paper, orientation, default: "landscape"),
    margin: margin,
    fill: theme.colors.paper,
    background: page-background(theme),
    header: none,
    footer: none,
    foreground: context {
      let current = _panel-counter.get().first()
      let total = _panel-counter.final().first()
      let mismatch = panels != auto and total != panels
      set text(size: 7pt, font: "DejaVu Sans Mono", fill: white)
      if debug {
        place(top + left, dx: 4pt, dy: 4pt, box(fill: _debug-color, inset: 3pt,
          "panel " + str(current) + " / " + str(total)))
      }
      // Shown on the last page when the number of panels is not the expected one.
      if mismatch and counter(page).get() == counter(page).final() {
        place(bottom + center, dy: -4pt, box(fill: _debug-color, inset: 4pt,
          "expected " + str(panels) + " panels, found " + str(total)))
      }
    },
  )

  show: themed-document.with(theme, lang: lang, custom-i18n: custom-i18n)
  // Narrow cells read better without justification.
  set par(justify: false)
  _debug-state.update(debug)
  // The default page backdrop sits just outside the margins.
  _margin-state.update(if type(margin) == length { margin } else { theme.page.at("screen-margin", default: 1.5cm) })

  body
}
