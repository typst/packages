## autoplot

The graph and the complete study of a function of `x`, without giving ranges, domains or sample points.
The maths is done by a WebAssembly plugin written in Rust; the drawing uses Typst's own `curve`.

**Automatic and fast come first.** One formula is enough: the window, ticks, asymptotes, notable points and
label positions are decided for you, and every option is just that, optional. The heavy work is done once in
compiled code, the plain graph skips the search for exact forms that it does not show, and curves are drawn as
a few Bézier segments instead of hundreds of sampled points, so that a document with many graphs stays quick
to preview.

This page is the manual: every option, with its result.

- [How it works](#how-it-works) · [Basics](#basics) · [The study](#the-study) · [Several functions](#several-functions)
- [Window, size and ticks](#window-size-and-ticks) · [Axes](#axes) · [Grid and frame](#grid-and-frame)
- [Notable points and labels](#notable-points-and-labels) · [Strokes, colours and legend](#strokes-colours-and-legend)
- [Extra elements](#extra-elements) · [Text size](#text-size) · [Languages](#languages)
- [All arguments](#all-arguments) · [Limitations](#limitations)

### How it works

You write the function as you would write it on paper, as a Typst equation (`$(x^2 - 1)/(x + 2)$`,
`$abs(x) e^(-x)$`, `$cases(..)$`). autoplot reads the equation itself, so there is no second syntax to learn
and what you see in the title of the study is what was analysed. A plain string (`"x^2 - 1"`) works too.

The analysis runs in a **WebAssembly plugin** written in Rust, so it needs no external program or server and
works wherever Typst does. It is **symbolic first**, not a sampling of the function:

1. The expression is parsed into a tree and simplified. The domain comes from the expression as written
   (a cancelled factor still leaves its hole).
2. The first and second derivatives are obtained by symbolic differentiation.
3. Zeros of the function and its derivatives, and the edges of the domain, are located: all the roots of
   polynomials, and interval arithmetic with bisection for everything else, which also proves where there can
   be *no* zero. When it cannot be sure that all were found, the output says so.
4. Limits at the edges of the domain and at infinity are estimated numerically to find holes and asymptotes;
   the sign of each derivative on each piece gives monotonicity and concavity.
5. Numbers are written in exact form when they are recognised as fractions, roots, or multiples of π or e,
   and as approximations (≈) otherwise.
6. From all of this the plugin chooses the window and returns the curve as Bézier segments, which Typst draws
   with `curve`. Labels are then placed so that they do not cover each other.

It is not a general computer algebra system: it is built for the functions of one variable found in secondary
school and first year calculus.

### Basics

Write the function as a formula (or as a string, `"x^2 - 1"`). The window, the ticks, the asymptotes and the
notable points are found automatically.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 / (x^2 - 1)$)
```

![Graph of a rational function with asymptotes, extrema and inflection point](docs/basic.png)

Polynomials, rational functions, roots, exponentials, logarithms, trigonometric functions, absolute values and piecewise functions are supported.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($cases(x^2 & "if" x < 1, 3 - x & "if" x >= 1)$)
```

![A piecewise function with open and closed ends](docs/piecewise.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($sin x + cos x$)
```

![A trigonometric function with ticks in multiples of pi](docs/trig.png)

### The study

`study: true` writes, before the graph, the domain, symmetry, intercepts, asymptotes, monotonicity and
extrema, concavity and inflection points, with sign tables and the resulting intervals.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x e^(-x)$, study: true)
```

![Full study of the function x e^(-x)](docs/study.png)

### Several functions

Up to four functions share the axes. The window covers all of them and their intersections are marked.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2$, $x + 2$)
```

![A parabola and a line with their intersections](docs/several.png)

`areas: true` (or a colour) fills the regions enclosed by the graphs. Add `$0$` to fill down to the axis.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2$, $x + 2$, areas: true)
```

![The region between a parabola and a line filled in](docs/areas.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($4 - x^2$, $0$, areas: orange.transparentize(70%))
```

![The area under a parabola filled in orange](docs/areas-colour.png)

### Window, size and ticks

`x` and `y` fix the window; `x-step` and `y-step` the distance between ticks (multiples of `calc.pi` are
written with π). `width` and `height` set the size.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 - 3x$, x: (-3, 3), y: (-4, 4), x-step: 0.5, y-step: 2)
```

![A cubic in a window chosen by hand](docs/window.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($sin x$, x: (-7, 7), x-step: calc.pi / 2)
```

![A sine with ticks every pi over two](docs/steps.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2 - 2x$, width: 45%, height: 4cm)
```

![A small graph](docs/size.png)

### Axes

`axes` is `"cross"` (through the origin, the default), `"outside"` (bottom and left) or `none`.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2 - 4$, axes: "outside", height: 5cm)
```

![Axes outside the drawing](docs/axes-outside.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2 - 4$, axes: none, height: 5cm)
```

![A graph without axes](docs/axes-none.png)

`axis-labels` names the axes.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($20x - 5x^2$, axis-labels: ($t$, $h$), height: 5cm)
```

![Axes named t and h](docs/axis-labels.png)

Axis numbers go `"below"` (default) or `"above"` the curves, with `number-fill` behind them: `"halo"` (white outline), `"box"` (translucent) or `none`.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($sin(3x)$, numbers: "above", number-fill: "halo", height: 5cm)
```

![Axis numbers above the curve with a white outline](docs/numbers-halo.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($sin(3x)$, numbers: "above", number-fill: "box", height: 5cm)
```

![Axis numbers above the curve on translucent boxes](docs/numbers-box.png)

### Grid and frame

Both take `true` or a stroke.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 - 3x$, grid: true, height: 5cm)
```

![A graph with a fine grid](docs/grid.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 - 3x$, frame: true, grid: (paint: gray, dash: "dotted"), height: 5cm)
```

![A graph with a frame and a dotted grid](docs/frame.png)

### Notable points and labels

`coordinates: true` writes the coordinates of extrema and inflection points (the study does it by itself).
`label-fill` is `"box"` (default), `"halo"` or `none`. A label that has no room next to its point is moved
away and joined to it by a line.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^4 - 2x^2$, coordinates: true)
```

![Exact coordinates written next to the points](docs/coordinates.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 - 3x$, coordinates: true, label-fill: "halo", grid: true, height: 5cm)
```

![Labels with a white outline](docs/label-halo.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 - 3x$, coordinates: true, label-fill: none, grid: true, height: 5cm)
```

![Labels without background](docs/label-none.png)

`asymptote-labels: true` writes next to each asymptote its kind (vertical, horizontal or oblique) and equation.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^3 / (x^2 - 1)$, asymptote-labels: true)
#autoplot($(2x^2 + 1) / (x^2 - 4)$, asymptote-labels: true)
```

![Asymptotes labelled with their kind and equation](docs/asymptote-labels.png)

`marks: false` removes the points and `asymptotes: false` the asymptotes (which also takes a stroke).

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2 / (x - 1)$, marks: false, asymptotes: false, height: 5cm)
```

![A graph without marked points or asymptotes](docs/no-marks.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2 / (x - 1)$, asymptotes: 1pt + green, height: 5cm)
```

![Asymptotes drawn in green](docs/asymptotes.png)

### Strokes, colours and legend

`stroke` changes the curves (a list gives one to each), `colors` their palette.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2$, stroke: (paint: red, thickness: 2pt, dash: "dashed"), height: 5cm)
```

![A thick dashed red curve](docs/stroke.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2$, $2x + 3$, stroke: (2pt, (dash: "dashed")), height: 5cm)
```

![Two curves with different strokes](docs/strokes.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2$, $2x + 3$, colors: (green, purple), height: 5cm)
```

![Two curves in green and purple](docs/colors.png)

The legend appears below when there are several functions. `legend: none` removes it and an alignment moves it inside the drawing. `graph` gives one function its own stroke and name.

```typ
#import "@preview/autoplot:0.4.5": autoplot, graph
#autoplot(
  graph($x^2$, name: [Cost]),
  graph($2x + 3$, name: [Income], stroke: red),
  legend: top + left,
)
```

![Legend inside the drawing with custom names](docs/legend.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2$, $2x + 3$, legend: none, height: 5cm)
```

![Two curves without legend](docs/no-legend.png)

### Extra elements

They are mixed with the functions, and the window grows so that they can be seen.

#### point

`shape` is `"disc"`, `"hollow"`, `"cross"`, `"square"` or `"diamond"`; `color`, `size`, `label`, `position` and
`legend` are also available.

```typ
#import "@preview/autoplot:0.4.5": autoplot, point
#autoplot(
  $x^2 / 4$,
  point(-4, 1, shape: "disc", label: [disc]),
  point(-2, 3, shape: "hollow", label: [hollow]),
  point(0, 2, shape: "cross", label: [cross], color: red),
  point(2, 3, shape: "square", label: [square], color: blue),
  point(4, 1, shape: "diamond", label: [diamond], size: 3pt, position: bottom),
)
```

![The five point shapes](docs/points.png)

#### segment and line-through

```typ
#import "@preview/autoplot:0.4.5": autoplot, segment, line-through
#autoplot(
  $x^2$,
  segment((-2, 4), (1, 1), label: $s$),
  line-through((0, -1), (2, 3), stroke: red, legend: [Tangent]),
)
```

![A segment and a straight line through two points](docs/lines.png)

#### vline and hline

```typ
#import "@preview/autoplot:0.4.5": autoplot, vline, hline
#autoplot($ln x$, vline(2, label: $x = 2$), hline(1, stroke: red, label: $y = 1$))
```

![A vertical and a horizontal line](docs/vh-lines.png)

#### arrow-to

A vector from the origin, or from one point to another.

```typ
#import "@preview/autoplot:0.4.5": autoplot, arrow-to
#autoplot($x^2 / 4$, arrow-to((2, 1), label: $arrow(u)$), arrow-to((2, 1), (3, 4), stroke: red, label: $arrow(v)$))
```

![Two vectors over a parabola](docs/vectors.png)

#### note

Free text at some coordinates. `position` says on which side and `fill` its background.

```typ
#import "@preview/autoplot:0.4.5": autoplot, note
#autoplot(
  $x^2$,
  note(-1.5, 3, [box], fill: "box"),
  note(0, 3, [halo], fill: "halo"),
  note(1.5, 3, [none], fill: none, position: right),
  grid: true,
)
```

![Three texts with different backgrounds](docs/notes.png)

#### shade

A vertical band (`x`), a horizontal one (`y`) or a rectangle (both).

```typ
#import "@preview/autoplot:0.4.5": autoplot, shade
#autoplot(
  $x^3 - 3x$,
  shade(x: (-1, 1), legend: [decreasing]),
  shade(x: (1.5, 2), y: (0, 2), color: green.transparentize(70%)),
)
```

![A shaded vertical band and a rectangle](docs/shade.png)

### Text size

`text-size` scales everything: tables, texts and labels.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^4 - 2x^2$, coordinates: true, text-size: 15pt)
```

![A graph with large text](docs/text-size.png)

### Languages

The texts follow `#set text(lang: ..)`: English, Spanish, Catalan, French, Portuguese, German, Italian,
Galician and Basque; any other language gets English. `lang` forces one. The decimal mark, "sin"/"sen" and
the way open intervals are written follow the language too.

```typ
#import "@preview/autoplot:0.4.5": autoplot
#set text(lang: "es")
#autoplot($x^2 - 2x$, study: true, height: 4cm)
```

![The study in Spanish](docs/spanish.png)

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot($x^2 - 2x$, study: true, height: 4cm, lang: "fr")
```

![The study in French, with open intervals written outwards](docs/french.png)

Conventions differ between classrooms, so any text can be replaced with `terms`. The keys are those of
[`lang.typ`](lang.typ).

```typ
#import "@preview/autoplot:0.4.5": autoplot
#autoplot(
  $x^3 - 3x$, study: true, height: 4cm,
  terms: (convex: "Convex", concave: "Concave"),
)
```

![Concavity written with other words](docs/terms.png)

All arguments and elements also have Spanish names (`estudio`, `ancho`, `alto`, `rejilla`, `punto`, `recta`…).

### All arguments

| Argument | Default | Meaning |
|---|---|---|
| `study` | `false` | write the study before the graph |
| `width`, `height` | `85%`, `7cm` | size of the graph |
| `x`, `y` | `auto` | window, `(from, to)` |
| `x-step`, `y-step` | `auto` | distance between ticks |
| `axes` | `"cross"` | `"cross"`, `"outside"`, `none` |
| `axis-labels` | `($x$, $y$)` | names of the axes |
| `numbers` | `"below"` | `"below"`, `"above"` |
| `number-fill` | `none` | `"halo"`, `"box"`, `none` |
| `label-fill` | `"box"` | `"halo"`, `"box"`, `none` |
| `coordinates` | `auto` | write coordinates; `auto`: only in the study |
| `marks` | `true` | draw the notable points |
| `asymptotes` | `true` | `false` or a stroke |
| `asymptote-labels` | `false` | kind and equation of each asymptote |
| `grid`, `frame` | `false` | `true` or a stroke |
| `areas` | `false` | `true` or a colour |
| `stroke` | `auto` | a stroke, or a list with one per function |
| `colors` | four | colours of the curves |
| `legend` | `auto` | `auto`, `none` or an alignment |
| `text-size` | `auto` | size of all the text |
| `lang` | `auto` | language code |
| `terms` | `(:)` | replacements for texts |

`data(..functions)` returns the computed values (domain, zeros, asymptotes, extrema…) to build your own layout.

### Limitations

- `x` is the only variable: there are no letter parameters.
- Check the result before giving it to students.
- When autoplot cannot guarantee that a result is complete, it says so in red.
- Non-periodic oscillating functions are only studied on a window, and the output says it.

The Rust source of `autoplot.wasm` is in the [repository](https://github.com/ManuelLlorens/autoplot).
