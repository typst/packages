# minilamb

A minimal normal-order untyped lambda calculus interpreter for Typst, powered by a sandboxed WebAssembly plugin (`minilamb_typst.wasm`).

- **One syntax**: `\x y. body` (or `λx y. body`), juxtaposition, parentheses, Church numerals, and `name = expr` definitions with self-referential recursion (`Y`).
- **Standard prelude**: combinators (`I`, `K`, `S`, `B`, `C`, `W`, `Y`), booleans, pairs, arithmetic (`succ`, `pred`, `add`, `sub`, `mul`, `pow`, `div`, `mod`, comparisons), and lists (`nil`, `cons`, `foldr`, `map`, `filter`, `range`, `sum`, `product`).
- **Step-by-step derivations**: trace reductions in `named` (user variable names preserved with `'` alpha-renaming) or `canonical` mode, with active redex underlining in math mode.
- **Stateless & stateful workflows**: pure calls with `defs:` or reusable sessions via `plugin.transition` (`Typst >= 0.13`).

## Quick Start

```typst
#import "@preview/minilamb:0.2.2" as lamb

// Stateless evaluation
#lamb.eval("add 2 3")                    // "5"
#lamb.eval("S K K", notation: "unicode") // "λa. a"
#lamb.math-eval("add 2 n")               // inline math equation

// Step-by-step beta-reduction derivation with redex highlighting
#lamb.derivation("(\\x y. x) (f z) b", mode: "named")

// Stateful session (via plugin.transition)
#let s = lamb.session()
#let s = lamb.define(s, "fact = \\n. if (iszero n) 1 (mul n (fact (pred n)))")
#lamb.eval(s, "fact 10")                 // "3628800"
```

## API

- `eval(code, ..)` / `eval(session, code, ..)` — evaluate an expression (`format`: `"text"`, `"math"`, or `"data"`). Accepts `defs:`, `prelude:`, `jets:`, `sharing:`, `limit:`, `depth-limit:`, `notation:` (`"ascii"`, `"unicode"`, `"debruijn"`), `numerals:`, `aliases:`, `include-ast:`.
- `math-eval(code, ..)` — shorthand for `eval(..., format: "math")`.
- `trace(expr, ..)` — return step records `{ step, output, numeral?, redex? }` (`mode`: `"named"` or `"canonical"`).
- `derivation(expr, ..)` — render an aligned math (or text) reduction derivation with optional active redex underlining (`highlight:`, `highlight-color:`).
- `run(script, ..)` / `repl(script, ..)` — execute multi-statement `.lc` scripts (strings, arrays, or `raw` blocks) as structured items or a formatted REPL transcript.
- `session(..)` / `define(session, code)` — create and extend reusable sessions via `plugin.transition`.
- `env(session: none, include-prelude: false)` — list session definitions.
- `ast(code, normalize: false)` — return a structured AST dictionary.

## License

Dual-licensed under MIT or Apache-2.0 (`LICENSE-MIT`, `LICENSE-Apache`).
