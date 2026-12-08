// A printable record of the game: one diagram per move, then the final position.
#import "../lib.typ": game
#show: game.with(layout: "record", board: "tournament", depth: 6)

d4 c4 Nc3 Bg5 e3 Nf3
Nxe5 Nxc4 Bd3 O-O e4 e5
