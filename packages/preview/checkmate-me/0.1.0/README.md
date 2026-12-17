# checkmate-me

Play chess against **Stockfish** inside your Typst document. Type your move,
recompile, and Stockfish answers on the page.

![A recording of examples/game.typ: the page after each of White's 50 moves, ending in 50. Rd8#](docs/game.svg)

The animation is a recording of [`examples/game.typ`](examples/game.typ): each
frame is the page Typst produced after one more of White's moves was typed.
Only White's moves are in the file; every Black move is Stockfish's own reply.

![Four examples: playing White with the eval bar, playing Black against a weaker engine, free play, and starting from a FEN position](docs/examples.png)

```typst
#import "@preview/checkmate-me:0.1.0": game
#show: game

e4
```

Stockfish 11 runs as a WebAssembly plugin compiled into the package, so it works
everywhere Typst runs (CLI, typst.app web editor) with nothing else to install.

## How to play

1. Write your moves in the body, after the `#show` line, separated by spaces.
   Only **your** moves: Stockfish's replies are worked out on every compile.
2. Recompile. The page shows the board, the scoresheet and the status line
   (`Stockfish played Nc6. Your move.`).
3. Add your next move at the end and recompile again.

With `positions: true`, every move in the scoresheet becomes a link: click it
to jump to an extra page with the position after that move, with buttons to
step back and forward through the game. It is off by default, so the document
stays a single page.

Play with `typst watch game.typ` (or the web editor's live preview): Typst then
remembers Stockfish's earlier replies and only searches the newest one.

**Compiling from scratch is slower.** A fresh `typst compile`, reopening a project
in the web editor, or the first compile after an upgrade searches every engine
move again, which can take a minute for a long game.

## Writing moves

Moves use **algebraic notation**, as described in Appendix C of the
[FIDE Laws of Chess](https://www.fide.com/FIDE/handbook/LawsOfChess.pdf)
(official PDF, page 18; the current edition is in the
[FIDE Handbook](https://handbook.fide.com/chapter/E012023)). The usual ways of
writing it are all accepted and can be mixed:

| Form | Examples |
|---|---|
| Short algebraic | `e4 Nf3 Bb5 O-O exd5 e8=Q Rad1 R1a3` |
| As on a FIDE scoresheet | `0-0 0-0-0 d8Q exd6 e.p. Qxf7++` |
| Long algebraic | `e2-e4 Ng1-f3 e4xd5 e7-e8=Q` |
| Coordinates | `e2e4 g1f3 e7e8q` |

- Move numbers, `{comments}`, results and draw offers `(=)` are ignored:
  `1. e4 2. Nf3 {main line} 1-0`. Numbered lines (`1. e4`) are fine too.
- `+`, `!` and `?` may be added or left out.
- Typst markup reads `#` as code and `*` as bold. Write mate as `Qxf7+` or `Qxf7\#`,
  and an unfinished-game marker as `\*` (or leave it out).
- Descriptive notation (`P-K4`, `N-KB3`) is not supported.

An illegal move doesn't break the document. The board stops at the last legal
position and a red box names the move and lists the legal ones.

## Parameters

```typst
#show: game.with(
  mode: "engine",       // "engine": play Stockfish; "free": write both sides
  side: "white",        // "white", "black" or "random" (decided by seed)
  depth: 8,             // Stockfish search depth, 1–20
  skill: none,          // Stockfish Skill Level 0–20 for a weaker opponent
  board: "print",       // "print", "walnut", "tournament", "ice" or a dictionary
  pieces: "cburnett",   // piece set (only one so far)
  coordinates: true,    // a–h and 1–8 around the board
  flip: auto,           // auto: your side at the bottom
  highlight: true,      // tint the last move's squares
  eval-bar: false,      // vertical evaluation bar left of the board
  positions: false,     // true: a linked page per position, click a move to see it
  fen: none,            // start from a FEN position instead of the initial one
  seed: 0,              // seed for side: "random"
  layout: "play",       // "play": current board; "record": printable game
)
```

`mode: "free"` turns the document into an analysis board: write the moves of
both sides, each one is checked for legality, and Stockfish does not reply.
With `eval-bar: true` it evaluates the final position.

A custom board style is a dictionary with any of `light`, `dark`, `border`,
`highlight` and `check`, completed from `"print"`:

```typst
#show: game.with(board: (light: rgb("#f0e9dc"), dark: rgb("#5b7c99")))
```

`layout: "record"` prints a diagram after every move and the final position:

![A printed game record with a diagram after each move](docs/screenshot-record.png)

There is also a standalone diagram:

```typst
#import "@preview/checkmate-me:0.1.0": board
#board("r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4", board: "walnut")
```

## Replaying saved games

Stockfish always gives the same reply in the same position with the same
settings, so a saved file replays identically, as long as the package version
and `depth`, `skill`, `side` and `fen` stay the same. If you change them in the
middle of a game, Stockfish's earlier replies may change and one of your later
moves may become illegal. The error box will say so.

## Building the engine

The package ships a prebuilt `engine.wasm`. Its complete source (the Stockfish
submodule, patch, wrapper and build script) is at
[github.com/xiangfengyepan/typst-chess](https://github.com/xiangfengyepan/typst-chess). To rebuild it, clone that repository; you need
[wasi-sdk](https://github.com/WebAssembly/wasi-sdk),
[wasi-stub](https://github.com/astrale-sharp/wasm-minimal-protocol) and optionally
[binaryen](https://github.com/WebAssembly/binaryen):

```sh
git clone --recurse-submodules https://github.com/xiangfengyepan/typst-chess   # Stockfish 11 (tag sf_11)
cd typst-chess
engine/build.sh                       # or engine\build.ps1 on Windows
tests/run.sh                          # or tests\run.ps1
```

`engine/wasm.patch` makes Stockfish run single-threaded with no clock or files,
and `engine/shim.cpp` exposes `apply`, `think` and `status` to Typst.
`engine/bench.ps1` times searches by depth.

## Licence and credits

- checkmate-me is licensed under the **GNU General Public License v3.0 or later**
  (see `LICENSE`).
- [Stockfish](https://github.com/official-stockfish/Stockfish) 11 by the
  Stockfish developers, GPL-3.0-or-later. The complete source of the bundled
  engine (submodule, patch, wrapper and build script) is at
  [github.com/xiangfengyepan/typst-chess](https://github.com/xiangfengyepan/typst-chess).
- Chess pieces by [Cburnett](https://commons.wikimedia.org/wiki/User:Cburnett),
  used under the GPL. See `pieces/LICENSE`.
