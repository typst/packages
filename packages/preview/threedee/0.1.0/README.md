# threedee

Draw and compute points, lines and planes in 3D space, the way they appear in
school mathematics. The drawings are made with
[CeTZ](https://typst.app/universe/package/cetz) and can be combined with any
CeTZ command.

New to threedee? The tutorial [scripting school math](docs/tutorial.pdf) solves a
typical problem step by step ([source](docs/tutorial.typ)).

For a complete example, see the exam task *Shade Sail* in the style of the German
Abitur. Its solution shows the threedee code next to every step:

- [English](docs/exam-task-en.pdf) ([source](docs/exam-task-en.typ))
- [German](docs/exam-task-de.pdf) ([source](docs/exam-task-de.typ))

## Usage

```typ
#import "@preview/cetz:0.5.2": canvas, draw
#import "@preview/threedee:0.1.0" as td

#let line = ((1, 1, 0), (0, 1, 2))
#let plane = ((1, 1, 1), 4)
#let hit = td.intersect-line-plane(line, plane)

#canvas({
  td.coord-system(size: (5, 5, 5), angle: -15deg)
  td.plane-intercept(x: 4, y: 4, z: 4, label: $E$)
  td.line-param(p: line.at(0), v: line.at(1), extent: (0, 1.5), label: $g$)
  td.point(hit.point, fill: red, label: $S$)
  draw.line((0, 0, 0), hit.point, stroke: (dash: "dashed"))
})
```

Call `coord-system` first, because it sets the projection for everything that
follows. Import the package under a name such as `td` instead of using `*`.

## Drawing

All shapes accept `fill` and `stroke` where applicable. Points, vectors, lines
and planes also accept `label` and `label-anchor`.

| Function | Main parameters |
|---|---|
| `coord-system` | `size: (4, 4, 4)`, `angle: 0deg`, `depth: .25`, `grid: true`, `labels`, `origin-label` |
| `point(p)` | `radius: .05` |
| `vector` | `from`, `to`, `mark` |
| `line-param` | `p`, `v`, `extent: 2`, `ends: 1`, `show-point`, `show-vector` |
| `plane-param` | `p`, `u`, `v`, `both-sides: false`, `show-vectors` |
| `plane-normal` | `p`, `n`, `size: 1`, `angle: 0deg`, `show-normal` |
| `plane-intercept` | `x`, `y`, `z` |
| `tetrahedron` | `a`, `b`, `c`, `d` |
| `pyramid` | `a`, `b`, `c`, `d`, `tip` |
| `cuboid` | `corner`, `u`, `v`, `w` |

- **`size`:** Each entry is a number or a range such as `(-2, 4)`.
- **`angle` of `coord-system`:** Rotates the view around the third axis.
- **`grid`:** `true`, `false` or a selection such as `("xy", "yz")`.
- **`angle` of `plane-normal`:** Rotates the square around its normal vector. At
  `0deg`, two of its sides are horizontal.
- **`extent`:** The range of the line parameter. `2` means from -2 to 2,
  `(0, 2)` means from 0 to 2.

## Computing

Vectors are arrays, lines are pairs `(p, v)` for x = p + t·v, and planes are
pairs `(n, d)` for n·x = d.

| Function | Result |
|---|---|
| `vec-add(u, v)`, `vec-sub(u, v)`, `vec-scale(v, k)` | vector |
| `dot-product(u, v)`, `cross-product(u, v)` | number, vector |
| `norm(v)`, `normalize(v)` | length, unit vector |
| `rotate-around(v, axis, angle)` | rotated vector |
| `col(v, digits: 2)` | column vector for use in formulas, e.g. `$arrow(v) = #td.col(v)$` |
| `plane-from-point(p, n)`, `plane-from-points(a, b, c)` | plane `(n, d)` |
| `intersect-lines(g, h)` | `type`: `"point"`, `"identical"`, `"parallel"`, `"skew"` |
| `intersect-line-plane(g, e)` | `type`: `"point"`, `"contained"`, `"parallel"` |
| `intersect-planes(e, f)` | `type`: `"line"`, `"identical"`, `"parallel"` |

The intersection functions return dictionaries. For `"point"` they also contain
`point` and the line parameters (`s` and `t`, or only `t` for a line and a
plane). For `"line"` they contain `line`.

```typ
#import "@preview/threedee:0.1.0" as td

#let result = td.intersect-lines(
  ((0, 0, 0), (1, 0, 0)),
  ((1, -1, 0), (1, 1, 0)),
)
#if result.type == "point" [
  The lines meet in #result.point.
] else [
  The lines are #result.type.
]
```

## License

MIT, see [LICENSE](LICENSE).
