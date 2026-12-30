// Thin wrapper around the Stockfish 11 plugin (engine.wasm).
// Every call passes the full history, so Typst memoizes each ply separately.

#let _e = plugin.transition(plugin("../engine.wasm").init)

#let START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"

#let _moves(moves) = bytes(if moves.len() == 0 { "" } else { moves.join(" ") })

/// Plays the human's `token` (SAN or UCI) after `moves` (UCI strings).
/// -> (ok: true, uci, san, fen, status) or (ok: false, error: "illegal", legal: (..)).
#let apply(fen, moves, token) = json(_e.apply(bytes(fen), _moves(moves), bytes(token)))

/// Stockfish's reply after `moves`. -> (uci, san, fen, status, score, depth)
#let think(fen, moves, depth, skill) = json(_e.think(
  bytes(fen),
  _moves(moves),
  bytes(repr(depth)),
  bytes(repr(if skill == none { -1 } else { skill })),
))

/// Position after `moves`. -> (fen, turn: "w" | "b", status)
#let status(fen, moves) = json(_e.status(bytes(fen), _moves(moves)))
