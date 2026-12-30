# anthorum-diagram

Draw a board of cards, records, people and arrows from plain data. You (or
your program) say where each box goes; the package draws the boxes, clips the
lines to their borders, places the labels and fits the result to the page. It
has no dependencies.

![A diagram with a person, two records in a frame, a decision and arrows](examples/library.png)

The source is [`examples/library.typ`](examples/library.typ) with its data in
[`examples/library.json`](examples/library.json).

## Start

```typ
#import "@preview/anthorum-diagram:0.1.0": board

#board(
  (
    nodes: (
      (id: "a", x: 0, y: 0, w: 140, h: 60, title: "Draft", body: "by Friday"),
      (id: "b", x: 240, y: 0, w: 140, h: 60, title: "Review", color: "#F6D186"),
    ),
    edges: (
      (from: "a", to: "b", label: "send", head: "arrow"),
    ),
  ),
  page: none,
)
```

The data can also come from a file: `#board(json("board.json"), page: none)`.

## `board(data, page: auto, compact: true, fit: none)`

- `page: none` draws inside your text, shrunk to its width. `page: auto` puts
  the board on A4 pages of its own.
- A board too big to stay readable is split over several pages: `compact: true`
  packs its parts onto few pages, `compact: false` prints an overview and then
  a grid of parts.
- `fit: "a4"` or `"a3"` forces everything onto one sheet; `"poster"` makes one
  page as large as the board.
- `pictures: ("node id": bytes)` draws an image over that node, at its size.
  Read the files in your own document: the package cannot.

The package also exports `tree(rows)`, which draws a folder tree from
`(depth, name, comment, is-dir)` rows.

## The data

Positions are in points from the top left, y downwards.

| Part | Required | Optional |
| --- | --- | --- |
| `title` | | heading of a board on its own pages |
| `nodes` | `id`, `x`, `y`, `w`, `h` | `title`, `body`, `color` (`"#RRGGBB"`), `shape`, `outline`, `stroke`, `stroke-width`, `rows`, `sections`, `sex`, `lines`, `adopted` |
| `edges` | `from`, `to` (node ids) | `label`, `head`, `tail`, `style`, `via`, `label-at`, `sign` |
| `guides` | `x1`, `y1`, `x2`, `y2`, `strong` | |
| `frames` | `id`, `x`, `y`, `w`, `h` | `title` |
| `strokes` | `x`, `y`, `w`, `h`, `points` (`[x, y]`), `width`, `color`, `highlight`, `dash` | |

- `shape`: `card` (default), `record` (a title and `rows`, with a line above
  each row index in `sections`), `person`, `text` (no border) or `point`
  (invisible, to end a line anywhere).
- `outline` of a card: `box` (default), `round`, `stadium`, `circle`,
  `diamond`, `rect`, `ellipse` or `triangle`. `stroke` (`#rrggbb`) and
  `stroke-width` (0 is none) set the outline by hand.
- A `person` can give `sex` (`male` or `female`; other values draw a diamond),
  `lines` (text under the name, in place of `body`) and `adopted` (brackets).
  An edge `sign` draws the couple's rings (`partners`, `divorced`, or another
  value for joined rings). `guides` are dotted helper lines.
- `head` and `tail`: `none` (default), `arrow`, `open`, `inherit`, `compose`,
  `aggregate`, `crow-one`, `crow-many`, `zero-one` or `zero-many`, so entity
  and class diagrams work too.
- `style`: `solid` (default), `dashed` or `dotted`.
- `via`: a list of `(x, y)` points the line goes through. `label-at`: where the
  label sits on the line, from 0 to 1.

The package does not lay the board out for you. In
[Anthorum](https://anthorum.org), the notes app it comes from, boards are
arranged by hand or from Mermaid text, and printed with this package.

License: [MIT](LICENSE).
