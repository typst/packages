# ramus

Typeset semantic tableaux (truth trees, tree proofs) in Typst with nested lists.

## Quick Start

```typst
#import "@preview/ramus:0.0.1": tableau, open, closed

#tableau[
  - $ p or q \ not p $
    - $ p \ closed $
    - $ q \ open $
]
```

<p align="center">
  <img src="assets/basic.svg" alt="The p branch closes and the q branch stays open.">
</p>

See [examples/demo.typ](examples/demo.typ) for a complete example.

Start with one root bullet. Write all formulas for a node before its child bullets. Separate steps with a math line break or separate equations.

A leaf can end with one marker, either `open` or `closed` in math, or `#open` or `#closed` in markup. A closure can cite the lines that contradict each other.

## Line numbers and worlds

Give each formula a number to show the order of expansion. In this tableau for axiom K, `(v)` names a world and `(4,6)` cites lines 4 and 6.

```typst
#import "@preview/ramus:0.0.1": tableau, closed

#tableau[
  - 1. $not (square (p -> q) -> (square p -> square q))$ (w)
    2. $square (p -> q)$ (w) (1)
    3. $not (square p -> square q)$ (w) (1)
    4. $square p$ (w) (3)
    5. $not square q$ (w) (3)
    6. $w R v$ (5)
    7. $not q$ (v) (5)
    8. $p$ (v) (4,6)
    9. $p -> q$ (v) (2,6)
    - 10. $not p$ (v) (9) #closed (8,10)
    - 11. $q$ (v) (9) #closed (7,11)
]
```

<p align="center">
  <img src="assets/modal.svg" alt="Tableau for axiom K with worlds w and v. Both branches close.">
</p>

For math worlds like subscripts, write `($w_1$)` after the formula, or import `world` inside math as `$p world(w_1)$` (or `$p world(1)$`).

## Named references

Use labels to keep references in sync when you renumber a proof.

```typst
#import "@preview/ramus:0.0.1": tableau, open, closed

#tableau[
  - 1. $p or q$ <disj>
    2. $not p$ <neg>
    - 3. $p$ <pos> @disj #closed @neg @pos
    - 4. $q$ @disj #open
]
```

<p align="center">
  <img src="assets/numbered.svg" alt="A numbered tree with a closure justified by lines 2 and 3.">
</p>

Place labels and references after the equation, as in `$p$ <pos> @disj`. Each reference must point to an earlier line on the same path.

## Options

Customize with `tableau(...)` or `tableau.with(...)`:

| Parameter | Default | Description |
| --- | --- | --- |
| `compact` | `true` | Reduce horizontal spacing between subtrees |
| `spacing` | `(1.3em, 1.5em)` | Horizontal and vertical gaps between nodes |
| `stroke` | `auto` | Connecting line style (`0.5pt` in current text color) |
| `open` | `sym.circle.small` | Symbol or content rendered for open branches |
| `closed` | `sym.times` | Symbol or content rendered for closed branches |

## Tree Proof Generator

A userscript is available to copy proofs from [umsu.de/trees](https://www.umsu.de/trees/) directly as `ramus` code and paste Typst formulas into the generator. Install it via [Greasy Fork](https://greasyfork.org/en/scripts/612005) or [GitHub](https://github.com/maxchang3/ramus/blob/main/scripts/umsu-to-ramus.user.js).

## Development

This package is maintained using:

- [Typush](https://github.com/Vncntvx/typush) - for publishing to the Typst package registry.
- [Typst Upgrade](https://github.com/Coekjan/typst-upgrade) - for upgrading Typst packages.
- [Tytanic](https://github.com/typst-community/tytanic) - for running tests.

## License

[MIT](LICENSE).
