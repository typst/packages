# numerado

_Extended numbering patterns using the [CSS Counter Styles] specification, along
with a number of [Ready-made Counter Styles]._

## Why numerado?

In July 2023 a package named [numberingx] by [Edhebi] was published.
It seems that this package is literally an abandonware as the last commit in
the original github repository was made on Oct 24, 2024.

Nowadays the original package does not work because it's not compatible with
Typst versions after 0.13.0.
There are two PR's by [PgBiel] and [me] fixing this incompatibility.
But the fact that the former one is more than 1 y.o. speaks in favor of
abandonware version.

So I've decided to publish the corrected version to make it available for others.
I've also rearranged code to make it easier (from my point of view) to read and maintain.

## Usage

```ts
#import "@preview/numerado:0.1.0"

// Use full-width roman numerals for titles, and lowercase russian letters
#set heading(numbering: numerado.formatter(
  "{fullwidth-upper-roman}.{fullwidth-lower-roman}.{lower-russian}"
))
```

### Patterns

numerado's patterns are similiar to typst's [numbering patterns] and use the
same notion of fragments with a prefix and a final suffix. The main difference
is that it doesn't use special characters and all numbering styles must be
written within braces. To insert a literal brace, you can double it.

A list of patterns can be found in the [Ready-made Counter Styles] document.
Additionally, numberingx allows typst's numbering characters to be used in
patterns. This way, `"{upper-roman}.{decimal})"` can be shortened to
`"{I}.{1})"`.


### API

numerado exposes two functions, `format` and `formatter`.

#### `format(fmt, styles: (:), cycle: false, ..nums)`

This function uses the same api as typst's `numbering()` and takes the pattern
string as its first positional argument, and numbers as trailing arguments. An
optional `styles` argument allows for [user-defined styles](#user-defined-styles).
Another one optional `cycle` argument defines what to do when patterns provide less
elements than nums has: if `false` then standard typst behaviour is applied i.e.
the last pattenr is repeated; if `true` the thole pattern string is cycled.

```typst
#import "@preview/numerado:0.1.0": formatter
#import "@preview/equate:0.3.4": *

#show: equate
#set page(height: auto, margin: auto)
#set enum(full: true, numbering: formatter("{lower-russian}.{A}.", cycle: true))
#set math.equation(numbering: formatter("{upper-russian}"))

+ #lorem(20)
+ #lorem(20)
  + #lorem(30)
    + #lorem(30)
      + #lorem(30)
        + #lorem(30)
  + #lorem(30)
+ #lorem(20)

$
  E & != m c^3 \
  E & = m c^2 #<einstein>
$

See classic @einstein
```

<table>
  <tr>
    <td align="center"><img src="gallery/cycle-false.png" width="400" alt="cycle: false"><br><strong>cycle: false</strong></td>
    <td align="center"><img src="gallery/cycle-true.png" width="400" alt="cycle: true"><br><strong>cycle: true</strong></td>
  </tr>
</table>

#### `formatter(fmt, styles: (:), cycle: false)`

This function is little more than a shorter version of `format.with(..)`. It
takes a pattern string and an optional `styles` and `cycle` arguments, and return the
matching numbering functions. This is mainly intended to be used for `#set`
rules.

## User-defined styles

Custom styles can be defined according to the [CSS Counter Styles] spec and
passed through a `styles` named argument to `format` and `formatter`. It must be a dictionary mapping style names to style descriptions.

Note that the `prefix`, `suffix`, `pad`, and `speak-as` descriptors are not supported, nor is the `extends` system.

## License

This repository is licensed under [MIT-0].
The original package [numberingx] uses this license so does `numerado`.

[numberingx]: https://github.com/edhebi/numberingx
[Edhebi]: https://github.com/edhebi
[PgBiel]: https://github.com/edhebi/numberingx/pull/4
[me]: https://github.com/edhebi/numberingx/pull/5
[CSS Counter Styles]: https://www.w3.org/TR/css-counter-styles-3/
[Ready-made Counter Styles]: https://www.w3.org/TR/predefined-counter-styles/
[numbering patterns]: https://typst.app/docs/reference/model/numbering/
[MIT-0]: https://spdx.org/licenses/MIT-0.html
