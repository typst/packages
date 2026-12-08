// Page layouts: "play" (one page, current position) and "record" (printable game).
#import "render.typ": board, scoresheet, eval-column, status-line, king-square, _pieces

#let _ink = rgb("#151816")
#let _red = rgb("#c22d33")

#let _squares(ply) = (ply.uci.slice(0, 2), ply.uci.slice(2, 4))

#let _check(fen, status, turn) = {
  if status in ("check", "checkmate") { king-square(fen, turn) } else { none }
}

#let _subtitle(game, opts) = {
  if game.at("free", default: false) {
    return "Free play · moves checked by Stockfish 11" + if opts.eval-bar { " · eval depth " + str(opts.depth) } else { "" }
  }
  let side = if game.human == "white" { "White" } else { "Black" }
  let s = "Stockfish 11 · depth " + str(opts.depth)
  if opts.skill != none { s += " · skill " + str(opts.skill) }
  s + " · you are " + side
}

#let _chip(label, value) = box(
  fill: white.transparentize(88%),
  stroke: 0.6pt + white.transparentize(72%),
  radius: 20pt,
  inset: (x: 8pt, y: 4pt),
  {
    text(size: 8pt, fill: white.transparentize(35%), label)
    h(4pt)
    text(size: 9pt, weight: "bold", fill: white, value)
  },
)

/// Header card for the play layout: engine, settings and your side.
#let _header(game, opts, width) = {
  let style = opts.style
  let accent = if type(style.dark) == color { style.dark } else { _red }
  let disc = if type(style.light) == color { style.light } else { white }
  let free = game.at("free", default: false)
  let side = if game.human == "white" { "White" } else { "Black" }
  let mover = if game.turn == "w" { "White" } else { "Black" }
  let king = if free { if game.turn == "w" { "wK" } else { "bK" } } else if game.human == "white" { "wK" } else { "bK" }
  let title = if free { [Free play] } else { [Stockfish 11] }
  let sub = if free { [both sides typed, moves checked by Stockfish 11] } else { [chess engine, running inside Typst] }
  let chips = if free {
    (("to move", mover),) + if opts.eval-bar { (("eval depth", str(opts.depth)),) } else { () }
  } else {
    (("depth", str(opts.depth)), ("skill", if opts.skill == none { "full" } else { str(opts.skill) }), ("you play", side))
  }
  block(
    width: width,
    radius: 7pt,
    inset: (x: 12pt, y: 9pt),
    fill: gradient.linear(_ink, _ink.mix((accent, 45%)), angle: 0deg),
    grid(
      columns: (auto, auto, 1fr, auto),
      column-gutter: 10pt,
      align: horizon,
      circle(radius: 14pt, fill: disc, stroke: 1pt + accent, inset: 0pt,
        align(center + horizon, image(_pieces.at(king), format: "svg", width: 22pt))),
      stack(
        spacing: 3pt,
        text(size: 13pt, weight: "bold", fill: white, title),
        text(size: 8pt, fill: white.transparentize(45%), sub),
      ),
      [],
      chips.map(((l, v)) => _chip(l, v)).join(h(5pt)),
    ),
  )
}

/// Result in PGN notation.
#let result(game) = {
  if game.status == "checkmate" { return if game.turn == "w" { "0-1" } else { "1-0" } }
  if game.status in ("stalemate", "draw-50", "draw-repetition", "draw-material") { return "½-½" }
  "*"
}

#let _bar-w = 0.62cm
#let _bar-gap = 6pt

/// The board at `fen`, with the vertical eval bar on its left when enabled.
#let _board-with-bar(fen, score, opts, last, check, size) = {
  let b = board(fen, style: opts.style, flip: opts.flip, coordinates: opts.coordinates,
    last: last, check: check, size: size)
  if not opts.eval-bar { return b }
  grid(columns: (auto, auto), column-gutter: _bar-gap, align: top,
    eval-column(score, size, flip: opts.flip, width: _bar-w), b)
}

#let _now = <checkmate-me-now>
#let _ply-label(k) = label("checkmate-me-ply-" + str(k))

/// "12." or "12…" for ply `i` (0-based) of the game.
#let _move-number(game, i) = {
  let parts = game.start.split(" ")
  let j = i + if parts.at(1, default: "w") == "b" { 1 } else { 0 }
  str(int(parts.at(5, default: "1")) + calc.quo(j, 2)) + if calc.even(j) { "." } else { "…" }
}

#let _button(target, body) = link(target, box(
  stroke: 0.7pt + _ink.lighten(55%), radius: 10pt, inset: (x: 7pt, y: 3pt),
  text(size: 9pt, body),
))

/// Status line of a position page: which move it is, plus navigation.
#let _nav(game, k) = {
  let n = game.plies.len()
  let to(k) = if k >= n { _now } else { _ply-label(k) }
  let what = if k == 0 { [Start position] } else {
    let p = game.plies.at(k - 1)
    [Position after *#_move-number(game, k - 1) #p.san* #text(fill: _ink.lighten(45%))[(move #k of #n)]]
  }
  block(stroke: (left: 2.5pt + _ink.lighten(40%)), inset: (left: 8pt, y: 3pt), what)
  v(2pt)
  _button(_ply-label(0))[« Start]
  h(4pt)
  if k > 0 { _button(_ply-label(k - 1))[‹ Previous] ; h(4pt) }
  _button(to(k + 1))[Next ›]
  h(4pt)
  _button(_now)[Back to the game »]
}

/// One screen: header, board (with eval bar), status, linked scoresheet.
#let _screen(game, opts, fen, score, last, check, status, current) = {
  let size = 12cm
  let side = 6cm
  let extra = if opts.eval-bar { _bar-w + _bar-gap } else { 0pt }
  let n = game.plies.len()
  let target = if opts.positions and n > 0 { k => if k >= n { _now } else { _ply-label(k) } } else { none }
  let main = stack(
    spacing: 10pt,
    _board-with-bar(fen, score, opts, if opts.highlight { last } else { none }, check, size),
    block(width: size + 0.6cm + extra, status),
  )
  stack(
    spacing: 14pt,
    _header(game, opts, size + side + 1.4cm + extra),
    grid(columns: (auto, side), column-gutter: 0.8cm, main,
      scoresheet(game, width: side, target: target, current: current, max-rows: 18)),
  )
}

/// The play layout: the current position, then (with `positions`) one page per
/// earlier position. Each move in the scoresheet links to the page after it.
#let play-layout(game, opts) = {
  set page(width: auto, height: auto, margin: 1cm)
  set text(size: 10.5pt)
  let n = game.plies.len()
  let last = if n > 0 { _squares(game.plies.last()) } else { none }
  [#metadata(none) #_now]
  _screen(game, opts, game.fen, game.score, last, _check(game.fen, game.status, game.turn),
    status-line(game), if opts.positions and n > 0 { n } else { none })
  if not opts.positions or n == 0 { return }
  let score = none
  for k in range(n) {
    let fen = if k == 0 { game.start } else { game.plies.at(k - 1).fen }
    if k > 0 and game.plies.at(k - 1).score != none { score = game.plies.at(k - 1).score }
    let ply = if k > 0 { game.plies.at(k - 1) } else { none }
    let check = if ply != none and (ply.san.ends-with("+") or ply.san.ends-with("#")) {
      king-square(fen, fen.split(" ").at(1))
    } else { none }
    pagebreak()
    [#metadata(none) #_ply-label(k)]
    _screen(game, opts, fen, score, if ply != none { _squares(ply) } else { none }, check,
      _nav(game, k), if k > 0 { k } else { none })
  }
}

/// A4 pages: a small diagram after every full move, then the final position.
#let record-layout(game, opts) = {
  set page("a4", margin: 1.6cm)
  set text(size: 10pt)
  let free = game.at("free", default: false)
  let white = if free { "White" } else if game.human == "white" { "You" } else { "Stockfish" }
  let black = if free { "Black" } else if game.human == "black" { "You" } else { "Stockfish" }
  block({
    text(size: 18pt, weight: "bold")[#white – #black #h(0.4em) #result(game)]
    linebreak()
    text(size: 9pt, fill: _ink.lighten(35%), _subtitle(game, opts))
  })
  v(4pt)

  let parts = game.start.split(" ")
  let num = int(parts.at(5, default: "1"))
  let plies = game.plies
  let groups = ()
  if parts.at(1, default: "w") == "b" and plies.len() > 0 {
    groups.push((none, plies.at(0)))
    plies = plies.slice(1)
  }
  for pair in plies.chunks(2) { groups.push((pair.at(0), pair.at(1, default: none))) }

  let mv(p) = if p == none { […] } else if p.by == "engine" { text(fill: _red, weight: "bold", p.san) } else { p.san }
  let cells = groups.enumerate().map(((i, g)) => {
    let lastp = if g.at(1) != none { g.at(1) } else { g.at(0) }
    let turn = if lastp == g.at(1) { "w" } else { "b" }
    figure(
      board(lastp.fen, style: opts.style, flip: opts.flip, coordinates: opts.coordinates,
        last: if opts.highlight { _squares(lastp) } else { none }, size: 4.6cm),
      caption: [#(num + i). #mv(g.at(0)) #if g.at(1) != none { mv(g.at(1)) }],
      supplement: none,
      numbering: none,
      kind: "chess-diagram",
    )
  })
  grid(columns: (1fr,) * 3, column-gutter: 0.4cm, row-gutter: 0.6cm, ..cells)

  pagebreak(weak: true)
  text(size: 14pt, weight: "bold")[Final position]
  v(6pt)
  let last = if opts.highlight and game.plies.len() > 0 { _squares(game.plies.last()) } else { none }
  _board-with-bar(game.fen, game.score, opts, last, _check(game.fen, game.status, game.turn), 12cm)
  v(8pt)
  block(width: 12.6cm, status-line(game))
}
