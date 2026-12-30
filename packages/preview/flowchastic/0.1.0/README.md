# Flocwchastic 0.1.0

Creates code flowchart diagrams so you don't have to mess with the graphics.

## Quick Start

```
#import "@preview/flowchastic:0.1.0": *

#flowchart((
    "S",
    "output 'wao!'",
    "E"
))
```

## Usage

The `flowchart` function creates a fletcher `diagram` with some default settings and places a `sequence` inside it.

`flowchart` takes a `code` positional argument which is an array of code blocks, each of which can be:

- a `str`:
  - starting with `in` or `input` for input blocks;
  - containing `<-` for assignments;
  - or anything else for an output statement.

- a `content` for custom blocks that can contain pictures, math, etc.;

- a `dictionary` containing:
  - `"if": ...` for an if statement, `...` is the condition and can be any type of content, with optional `"then"` and `"else"` keys which have code as values (an array, they can contain simple blocks, if statements, etc.);
  - `"while": ...` for a while statement, `...` is the condition and can be any type of content, with optional `"loop"` or `"do"` keys which have code as values, the first results in a pre-conditional loop (while) and the second in a post-conditional loop (do-while).

You can also pass an `alignment` named argument to it to align your flowchart, and any additional fletcher `diagram` argument to change the default style.

Alternatively you can also place a `sequence` in a fletcher `diagram` to combine many of them together.

It takes a `code` positional argument as described above and three named arguments:
- `x` and `y`, coordinates of the first block, must be arrays of two numbers
- `bl`, base label, use different base labels for different flowcharts in the same `diagram`

## Examples

Here are some basic examples you can inspect to understand the code syntax.

```
#import "@preview/flowchastic:0.1.0": *

#flowchart((
  "S",
  "input x",
  (
    "if": "x < 0",
    "then": (
      "x <- -x",
    )
  ),
  "output x",
  "E"
))
```
![Flowchart that calculates abs, showcasing the use of input, assignment, output and if blocks](./examples/img/abs.png)

```
#import "@preview/flowchastic:0.1.0": *

#flowchart((
  "S",
  "input a",
  "input b",
  (
    "if": "b < 0",
    "then": (
      "a <- -a",
      "b <- -b",
    )
  ),
  "p <- 0",
  (
    "while": "b > 0",
    "loop": (
      "p <- p + a",
      "b <- b - 1"
    )
  ),
  "output p",
  "E"
))
```
![Flowchart that calculates the product, showcasing the use of the while pre-conditional loop](./examples/img/product.png)

```
#import "@preview/flowchastic:0.1.0": *

#flowchart((
  "S",
  "s <- 0",
  "n <- 0",
  (
    "do": (
      "input x",
      (
        "if": "a == -1",
        "else": (
          "s <- s + x",
          "n <- n + 1"
        )
      ),
    ),
    "while": "x != -1"
  ),
  "output s/n",
  "E"
))
```
![Flowchart that calculates the mean, showcasing the use of the do-while post-conditional loop](./examples/img/mean.png)
