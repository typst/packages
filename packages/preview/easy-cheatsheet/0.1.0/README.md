# Easy Cheatsheet

Dense multi-column cheat sheets for exams and quick reference. Each topic goes
into a card with a gray title bar. Cards break across columns and pages, and the
edges at a break are dashed, so you can see where a card continues.

## Usage

Create a new project from the template:

```sh
typst init @preview/easy-cheatsheet:0.1.0
```

Or add it to an existing document:

```typ
#import "@preview/easy-cheatsheet:0.1.0": card, cheatsheet

#show: cheatsheet.with(title: "Calculus", columns: 3, size: 8pt)

= Derivatives

#card[Mean value theorem][
  *Thm.* Let $f$ be continuous on $[a, b]$ and differentiable on $(a, b)$.
  Then there is a $c in (a, b)$ with
  $ f'(c) = (f(b) - f(a)) / (b - a) $
]
```

## Reference

### `cheatsheet`

Sets up the page. Use it with a show rule.

| Parameter | Default | Description |
| --- | --- | --- |
| `title` | `""` | Shown in the header of every page |
| `columns` | `4` | Number of columns |
| `size` | `6.5pt` | Body text size; the title and level 1 headings are 1.5pt larger |
| `font` | `"Libertinus Serif"` | Font family, or an array of families |
| `lang` | `"en"` | Text language |
| `paper` | `"a4"` | Paper size |
| `flipped` | `true` | Landscape orientation |
| `margin` | `(top: 9mm, rest: 6mm)` | Page margins |
| `gutter` | `1.2%` | Space between columns |
| `heading-numbering` | `"1.1"` | Heading numbering, or `none` |

### `card`

`card(title, body)` draws a framed box with a title bar.

| Parameter | Default | Description |
| --- | --- | --- |
| `fill` | `luma(225)` | Fill of the title bar |
| `breakable` | `true` | Whether the card may break across columns and pages |

To change the defaults for a whole document, redefine the function:

```typ
#import "@preview/easy-cheatsheet:0.1.0": card as base-card, cheatsheet

#let card = base-card.with(fill: rgb("#dbe7f5"))

#card[Title][Content]
```

## Chinese, Japanese and Korean text

Set `lang` and add a font that covers the script. The fonts must be installed or
available in the web app:

```typ no-run
#import "@preview/easy-cheatsheet:0.1.0": card, cheatsheet

#show: cheatsheet.with(
  title: "最优控制",
  lang: "zh",
  font: ("Libertinus Serif", "Noto Serif CJK SC"),
)
```

## License

[MIT](LICENSE). As an exception, you may use, change and share the contents of the
`template` directory without attribution, so your own cheat sheets carry no license
obligations.

The page setup is adapted from
[spicky](https://typst.app/universe/package/spicky) by Basil Feitknecht, which is
released under the Unlicense.
