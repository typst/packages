# kerfline

Cut lists for boards, pipes and profiles. Give the length of your stock, the width of the saw cut and the parts you need: `kerfline` works out which part comes from which piece and draws every piece to scale.

![Three pieces of stock with the parts of a small table, and the parts list below](example.png)

```typ
#import "@preview/kerfline:0.1.0": cut-diagram, cut-table

#let parts = (
  (name: "Leg", length: 720, quantity: 4),
  (name: "Long rail", length: 1100, quantity: 2),
  (name: "Short rail", length: 480, quantity: 2),
)

#cut-diagram(stock: 2400, kerf: 3, ..parts)
#cut-table(stock: 2400, kerf: 3, ..parts)
```

## Functions

All lengths are plain numbers in one unit of your choice. A part is a dictionary with `name`, `length` and, if there is more than one, `quantity`.

| Function | Result |
| --- | --- |
| `cut-diagram(..parts)` | A drawing of every piece of stock with its parts, saw cuts and leftover |
| `cut-table(..parts)` | A table of the parts, the pieces of stock needed and the share of the stock used |
| `plan-cuts(..parts)` | The plan as data: an array of pieces, each with its `parts` and the length `left` |

All three take these arguments:

| Argument | Default | Meaning |
| --- | --- | --- |
| `stock` | `2400` | Length of one piece of stock |
| `kerf` | `3` | Width of the saw cut, lost between two parts |
| `trim` | `0` | Length cut off one end of every piece before use |

`cut-diagram` and `cut-table` also take `unit` (`"mm"`), the diagram takes `height` and `colors`, and the table takes `headings`.

The plan in numbers:

```typ
#import "@preview/kerfline:0.1.0": plan-cuts

#let plan = plan-cuts(
  stock: 2400,
  kerf: 3,
  (name: "Side", length: 1200, quantity: 2),
  (name: "Shelf", length: 564, quantity: 4),
)
Buy #plan.len() boards.
```

## How the parts are placed

Parts are taken from the longest to the shortest, and each goes into the first piece with room for it (first-fit decreasing). This is quick and usually close to the best plan, but it does not promise the smallest possible number of pieces. The plan covers lengths only, not sheets.

## License

MIT
