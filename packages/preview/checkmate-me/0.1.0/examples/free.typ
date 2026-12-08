// Free play: write the moves of both sides. Each move is checked for legality,
// Stockfish does not reply. With eval-bar, it evaluates the final position.
#import "@preview/checkmate-me:0.1.0": game
#show: game.with(mode: "free", eval-bar: true, board: "tournament")

1. e4 c5 2. Nf3 d6 3. d4 cxd4 4. Nxd4 Nf6 5. Nc3 a6
