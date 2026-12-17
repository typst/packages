// Drawing: board diagram, scoresheet, eval bar, status and error messages.

#let _ink = rgb("#151816")
#let _red = rgb("#c22d33")
#let _files = "abcdefgh"

#let _pieces = {
  let d = (:)
  for c in ("w", "b") {
    for p in ("K", "Q", "R", "B", "N", "P") {
      d.insert(c + p, read("../pieces/cburnett/" + c + p + ".svg", encoding: none))
    }
  }
  d
}

/// Square name → FEN piece letter, for every occupied square.
#let parse-fen(fen) = {
  let out = (:)
  let rows = fen.split(" ").at(0).split("/")
  for (i, row) in rows.enumerate() {
    let file = 0
    for ch in row.clusters() {
      if ch.match(regex("\d")) != none { file += int(ch) } else {
        out.insert(_files.at(file) + str(8 - i), ch)
        file += 1
      }
    }
  }
  out
}

/// Square of the king of `color` ("w" | "b").
#let king-square(fen, color) = {
  let want = if color == "w" { "K" } else { "k" }
  for (sq, p) in parse-fen(fen) { if p == want { return sq } }
  none
}

/// A board diagram. `last`: (from, to) squares to tint; `check`: king square to tint.
#let board(fen, style: none, flip: false, coordinates: true, last: none, check: none, size: 8cm) = {
  let pos = parse-fen(fen)
  let s = size / 8
  let hl = if last == none { () } else { last }
  let cells = ()
  for i in range(8) {
    for j in range(8) {
      let rank = if flip { i + 1 } else { 8 - i }
      let file = if flip { 7 - j } else { j }
      let name = _files.at(file) + str(rank)
      let dark = calc.rem(file + rank - 1, 2) == 0
      let p = pos.at(name, default: none)
      cells.push(box(width: s, height: s, fill: if dark { style.dark } else { style.light }, {
        if name in hl { place(rect(width: s, height: s, fill: style.highlight, stroke: none)) }
        if name == check { place(rect(width: s, height: s, fill: style.check, stroke: none)) }
        if p != none {
          let key = (if upper(p) == p { "w" } else { "b" }) + upper(p)
          place(center + horizon, image(_pieces.at(key), format: "svg", width: s * 0.92))
        }
      }))
    }
  }
  let squares = box(stroke: 1.2pt + style.border, grid(columns: (s,) * 8, rows: (s,) * 8, ..cells))
  if not coordinates { return squares }
  let lab(t) = text(size: calc.max(6pt, s / 4.2), fill: _ink.lighten(30%), t)
  let ranks = range(8).map(i => if flip { str(i + 1) } else { str(8 - i) })
  let files = range(8).map(j => if flip { _files.at(7 - j) } else { _files.at(j) })
  grid(
    columns: (auto, auto),
    column-gutter: 3pt,
    row-gutter: 3pt,
    grid(rows: (s,) * 8, align: horizon + right, ..ranks.map(lab)),
    squares,
    [],
    grid(columns: (s,) * 8, align: center, ..files.map(lab)),
  )
}

#let _engine-move(t) = text(fill: _red, weight: "bold", t)

/// Move list: number, White, Black. Engine moves in red.
/// `target`: ply number (1-based) -> label to link each move to, or none.
/// `current`: ply number to highlight, or none.
/// `max-rows`: show at most this many move rows, a window around `current`
/// (the latest moves when `current` is none); earlier rows collapse to a link.
#let scoresheet(game, width: 6cm, target: none, current: none, max-rows: none) = block(width: width, {
  let parts = game.start.split(" ")
  let num = int(parts.at(5, default: "1"))
  let black-first = parts.at(1, default: "w") == "b"
  let off = if black-first { 1 } else { 0 }
  let cells = ()
  let plies = game.plies.enumerate().map(((i, p)) => {
    let m = if p.by == "engine" { _engine-move(p.san) } else { p.san }
    if target != none { m = link(target(i + 1), m) }
    if current == i + 1 {
      m = box(fill: rgb("#f2c94c").transparentize(40%), radius: 2pt, outset: (x: 2pt, y: 2.5pt), m)
    }
    m
  })
  if black-first { plies = ([…],) + plies }
  let rows = plies.chunks(2)
  let first = 0
  if max-rows != none and rows.len() > max-rows {
    let focus = if current == none { rows.len() - 1 } else { calc.quo(current - 1 + off, 2) }
    first = calc.clamp(focus - max-rows + 3, 0, rows.len() - max-rows)
  }
  let last = if max-rows == none { rows.len() } else { calc.min(rows.len(), first + max-rows) }
  let gray(t) = text(fill: _ink.lighten(40%), t)
  if first > 0 {
    // the ply just before the window: its page shows the hidden moves
    let before = first * 2 - off
    let note = gray[⋯ moves 1–#(num + first - 1)]
    cells.push(table.cell(colspan: 3, if target != none and before >= 1 { link(target(before), note) } else { note }))
  }
  for i in range(first, last) {
    let pair = rows.at(i)
    cells.push(gray(str(num + i) + "."))
    cells.push(pair.at(0))
    cells.push(pair.at(1, default: []))
  }
  if last < rows.len() {
    let after = last * 2 + 1 - off
    let note = gray[⋯ moves #(num + last)–#(num + rows.len() - 1)]
    cells.push(table.cell(colspan: 3, if target != none { link(target(after), note) } else { note }))
  }
  let you = text(size: 0.8em, fill: _ink.lighten(40%))[(you)]
  table(
    columns: (auto, 1fr, 1fr),
    stroke: (x, y) => (bottom: if y == 0 { 1pt + _ink } else { 0.4pt + _ink.lighten(80%) }),
    inset: (x: 4pt, y: 4pt),
    table.header([], [*White* #if game.human == "white" { you }], [*Black* #if game.human == "black" { you }]),
    ..cells,
  )
})

/// Horizontal evaluation bar from White's point of view (white share = White better).
#let eval-bar(score, width) = {
  let share = 0.5
  let label = "0.00"
  if score != none and "mate" in score {
    share = if score.mate > 0 { 1.0 } else { 0.0 }
    label = (if score.mate > 0 { "M" } else { "−M" }) + str(calc.abs(score.mate))
  } else if score != none {
    share = 0.5 + calc.clamp(score.cp / 1000, -0.5, 0.5)
    let v = score.cp / 100
    label = (if v > 0 { "+" } else if v < 0 { "−" } else { "" }) + str(calc.round(calc.abs(v), digits: 2))
  }
  stack(
    spacing: 3pt,
    box(width: width, height: 7pt, fill: _ink, radius: 2pt, clip: true,
      box(width: width * share, height: 7pt, fill: white, stroke: (right: 0.6pt + _ink))),
    text(size: 8pt, fill: _ink.lighten(30%))[Evaluation #label],
  )
}

/// Vertical evaluation bar for the side of the board (chess.com style).
/// White's share grows from White's edge: the bottom, or the top when `flip`.
/// The score is written at the end of the side that is ahead.
#let eval-column(score, height, flip: false, width: 0.62cm) = {
  let share = 0.5
  let label = "0.0"
  if score != none and "mate" in score {
    share = if score.mate > 0 { 1.0 } else { 0.0 }
    label = "M" + str(calc.abs(score.mate))
  } else if score != none {
    // Smooth curve: about 70% at +2 pawns, approaching 100% for large leads.
    share = 1 / (1 + calc.exp(-score.cp / 250))
    label = str(calc.round(calc.abs(score.cp / 100), digits: 1))
    if not label.contains(".") { label += ".0" }
  }
  let white-ahead = share >= 0.5
  let dark = rgb("#403d39")
  let light = rgb("#f3f3f1")
  let white-end = if flip { top } else { bottom }
  let black-end = if flip { bottom } else { top }
  box(width: width, height: height, fill: dark, radius: 3pt, clip: true, {
    place(white-end, rect(width: width, height: height * share, fill: light, stroke: none))
    place(horizon, line(length: width, stroke: 0.6pt + _red.transparentize(40%)))
    place(
      (if white-ahead { white-end } else { black-end }) + center,
      dy: if (white-ahead and not flip) or (not white-ahead and flip) { -4pt } else { 4pt },
      text(size: 6.5pt, weight: "bold", fill: if white-ahead { dark } else { light }, label),
    )
  })
}

/// The one-line game status, as plain text.
#let status-text(game) = {
  let me = if game.human == "white" { "w" } else { "b" }
  let s = game.status
  let free = game.at("free", default: false)
  let mover = if game.turn == "w" { "White" } else { "Black" }
  if s == "checkmate" {
    if free { return "Checkmate. " + (if game.turn == "w" { "Black" } else { "White" }) + " wins." }
    return if game.turn == me { "Checkmate. Stockfish wins." } else { "Checkmate. You win." }
  }
  if s == "stalemate" { return "Stalemate. Draw." }
  if s == "draw-50" { return "Draw by the fifty-move rule." }
  if s == "draw-repetition" { return "Draw by threefold repetition." }
  if s == "draw-material" { return "Draw by insufficient material." }
  let out = if free { mover + " to move." } else if game.turn != me { "Stockfish to move." } else if game.plies.len() > 0 and game.plies.last().by == "engine" {
    "Stockfish played " + game.plies.last().san + ". Your move."
  } else { "Your move." }
  if s == "check" { out += " Check." }
  out
}

/// The error message for the moves the player typed, or none.
#let error-text(game) = {
  let e = game.error
  if e == none { return none }
  if e.kind == "over" { return "The game is over; “" + e.token + "” and later moves were ignored." }
  let free = game.at("free", default: false)
  let which = if free { "move " + str(e.index + 1) + " of the game" } else { "your move " + str(e.index + 1) }
  let msg = "Illegal move “" + e.token + "” (" + which + "). Legal moves: " + e.legal.join(", ") + "."
  if not e.last and not free {
    msg += " If you changed depth, skill, side or fen, or upgraded the package, Stockfish's earlier replies may differ."
  }
  msg
}

/// Status line plus error box.
#let status-line(game) = {
  block(stroke: (left: 2.5pt + rgb("#e5484d")), inset: (left: 8pt, y: 3pt), status-text(game))
  let err = error-text(game)
  if err != none {
    block(stroke: 1pt + rgb("#e5484d"), fill: rgb("#e5484d").transparentize(92%), inset: 8pt, radius: 3pt, width: 100%, err)
  }
}
