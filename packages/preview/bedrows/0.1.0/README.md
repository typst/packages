# bedrows

Plans of vegetable beds. Give the size of the bed and the rows you want to plant: `bedrows` draws the bed to scale with a dot for every plant, counts the plants and works out how much soil the bed takes.

![A bed with rows of tomatoes, carrots and lettuce, and a table with the number of plants](example.png)

```typ
#import "@preview/bedrows:0.1.0": bed-plan, crop-table, soil-litres, bags

#let rows = (
  (crop: "Tomato", spacing: 50, row: 60),
  (crop: "Carrot", spacing: 5, row: 15, quantity: 2),
  (crop: "Lettuce", spacing: 25, row: 25),
)

#bed-plan(length: 240, width: 120, ..rows)
#crop-table(length: 240, width: 120, ..rows)

#let litres = soil-litres(length: 240, width: 120, depth: 30)
The bed takes #litres litres of soil, or #bags(litres, 50) bags of 50 litres.
```

## Functions

Lengths are plain numbers in centimetres. A row is a dictionary with the `crop`, the `spacing` between two plants, the width of the strip one `row` takes and, if there is more than one such row, the `quantity`. The rows run along the length of the bed.

| Function | Result |
| --- | --- |
| `bed-plan(length: 240, width: 120, ..rows)` | A drawing of the bed; `colors` and `soil` change its colours |
| `crop-table(length: 240, width: 120, ..rows)` | A table of the crops with the number of plants; `headings` changes the headings |
| `plan-rows(length: 240, width: 120, ..rows)` | The plan as data: an array of rows with the number of `plants` in each |
| `soil-litres(length: 240, width: 120, depth: 30, extra: 0)` | Litres of soil; `extra` adds percent for settling |
| `bags(litres, size)` | Whole bags of the given size |

Half a spacing stays free at both ends of a row. If the rows do not fit into the bed, the package stops with a message that says how much width they need.

The distances in the example are only an illustration. Use the ones printed on your seed packets.

## License

MIT
