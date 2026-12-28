# youngst

Draw Young tableaux in Typst by writing each row as a list item.

![Five example Young tableaux: a standard tableau, an empty shape, a skew tableau, a tableau with red-filled cells, and one with dots](https://raw.githubusercontent.com/simo899t/youngst/ece2fe797235a7e881b2e7ff59640f4624100659/demo.png)

```typst
#import "@preview/youngst:0.1.0": *

#youngtableaux[
- 1, 3, 5, 6
- 2, 4
- 7
]
```

## Syntax

- Each list item (`-` or `+`) is a row; entries are separated by commas.
- An empty entry is an empty box: `- , ,` draws three empty boxes.
- `.` is an invisible cell (no border), useful for skew shapes: `- ., ., 1, 2`.
- `#yc(body, fill: .., stroke: ..)` styles one cell; `stroke: none` hides its border.
- Math works in entries: `- 1, $n$`.

```typst
#import "@preview/youngst:0.1.0": *

#youngtableaux(cellsize: 2em, fontsize: 1.8em)[
- 1, #yc($dots.c$, stroke: none), $n$
- #yc($dots.v$, stroke: none)
- $m$
]
```

## Options

| Parameter  | Default          | Meaning                       |
|------------|------------------|-------------------------------|
| `cellsize` | `1.1em`          | Width and height of each box  |
| `fontsize` | `0.7em`          | Size of the entries           |
| `stroke`   | `0.5pt + black`  | Border of every box           |
| `fill`     | `none`           | Fill of every box             |

Inspired by [ytableausp](https://typst.app/universe/package/ytableausp/).
