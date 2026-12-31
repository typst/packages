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

```typst
#import "@preview/numerado:0.2.0": formatter
#import "@preview/equate:0.3.4": *

#show: equate
#set math.equation(numbering: formatter("{upper-russian}"))

#set enum(full: true, numbering: formatter("{lower-russian}.{A}.{arabic-indic})", cycle: false))

+ #lorem(10)
+ #lorem(10)
  + #lorem(10)
  + #lorem(10)
    + #lorem(10)
    + #lorem(10)
      + #lorem(10)
      + #lorem(10)
        + #lorem(10)
        + #lorem(10)
  + #lorem(10)
+ #lorem(10)

$
  E & != m c^3 \
  E & = m c^2 #<einstein>
$

See classic @einstein
```

<table>
  <tr>
    <td align="center"><img src="gallery/numerado.png" width="400" alt="numerado example"></td>
  </tr>
</table>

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

numerado exposes three functions, `format`, `formatter`, and `numerado-wrap-it`.

```typst ignore
format(fmt, styles: (:), cycle: false, cycle-prefix: ".", is-list: false, ..nums)
formatter(fmt, styles: (:), cycle: false, cycle-prefix: ".", is-list: false)
```

This functions use the same api as typst's `numbering()` and take the pattern
string as their first positional argument.
`format` alse takes numbers as trailing arguments.

Optional arguments are as follows:
- An optional `styles` argument allows for [user-defined styles](#user-defined-styles).
- An optional `cycle` argument defines what to do when patterns provide less
  elements than nums has: if `false` then standard typst behaviour is applied i.e.
  the last pattern is repeated; if `true` the whole pattern string is cycled.
  If pattern is cycled and `full` is true then the `cycle-prefix` is used for the first one.
- An optional `is-list` argument is aimed to solve a limitation of enumerated list numbering.
  While headings have proper tools to handle the numbering of nested headings, i.e.
  the heading counter returns an array of numbers for nested headings, so custom
  functions are able to format them properly, lists lack this possibility.
  Due to the documentation, if `full` argument of `enum` is set to `false` then
  any custom numbering function receive only one number.
  If means that `formatter` will use only the top level style.
  At the same time standard numbering mechanism work as expected.

  if `is-list` is set to `true` then `formatter` being given a single number
  checks the depth of nested lists and formats it properly with respect to
  `cycle` option.
  For this to work one should use `numerado-wrap-it` function in `show` rule
  as follows
  ```typst ignore
  #show enum: numerado-wrap-it
  ```

<table>
  <tr>
    <td align="center"><img src="gallery/cycle.png" width="400" alt="cycle example"><br><strong>cycle: example</strong></td>
    <td align="center"><img src="gallery/is-list.png" width="400" alt="is-list example"><br><strong>is-list: example</strong></td>
  </tr>
</table>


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
