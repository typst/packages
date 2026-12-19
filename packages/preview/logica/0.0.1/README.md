# logica
[![Typst Universe version](https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Ftypst.app%2Funiverse%2Fpackage%2Flogica&query=%2Fhtml%2Fbody%2Fdiv%2Fmain%2Fdiv%5B2%5D%2Faside%2Fsection%5B2%5D%2Fdl%2Fdd%5B3%5D&logo=typst&label=Universe&color=%23239DAE)](https://typst.app/universe/package/logica)
[![MIT license](https://img.shields.io/github/license/maxchang3/logica?style=flat-square)](LICENSE)


Extends Typst with logic notation and optional math shorthands.

## Quick Start

```typst
#import "@preview/logica:0.0.1": *

$ Box phi -> Diamond phi $
$ corner(phi -> psi) $
$ Gamma turnstile(horizontal: 2, above: x comma y comma z comma w, below: "LC") phi $

#show: logica-shorthands
$ [] phi -> <> phi quad Gamma |- phi $
```

<p align="center">
	<img src="assets/quick-start.svg" alt="Quick Start: modal symbols, corner quotes, a labeled turnstile, and optional shorthands">
</p>

See [examples/demo.typ](https://github.com/maxchang3/logica/blob/v0.0.1/examples/demo.typ) for a complete example.

## Notation

We provide aliases and variants for Typst's built-in symbols:

| Notation | Built-in symbol | Preview |
| --- | --- | --- |
| `Box`, `Diamond` | `sym.square`, `sym.diamond` | ![Necessity and possibility](assets/modal.svg) |
| `verum`, `falsum` | `sym.top`, `sym.bot` | ![Truth and falsity](assets/truth.svg) |
| `nand`, `nor` | `sym.arrow.t`, `sym.arrow.b` | ![NAND and NOR](assets/nand-nor.svg) |

We also add the following notation:

| Notation | Preview |
| --- | --- |
| `strictif` | ![Strict implication](assets/strictif.svg) |
| `Boxright`, `Diamondright` | ![Counterfactual arrows](assets/counterfactuals.svg) |
| `oldneg` | ![Traditional negation](assets/oldneg.svg) |
| `corner(x)` | ![Corner quotes](assets/corner.svg) |
| `turnstile(...)` | ![Drawn turnstile](assets/turnstile.svg) |

## Corner quotes

`corner(body)` draws corner quotes that rise to fit tall expressions and
scale in scripts. It expects a single math expression; put line breaks and
alignment points outside `corner(...)`.

```typst
$ corner(2^2) quad corner(phi -> psi) $
$ X_(corner(phi)) $
```

<p align="center">
	<img src="assets/cornerquotes.svg" alt="Corner quotes around a power, an implication, and a subscript">
</p>


Powered by [mannot](https://typst.app/universe/package/mannot/), inspired by [Corner quotes for Gödel numbers](https://logicmatters.net/latex-for-logicians/corner-quotes.html). 

See [typst/typst#5071](https://github.com/typst/typst/issues/5071) for the underlying layout issue.

## Drawn turnstiles

`turnstile(...)` typesets turnstile notation with configurable horizontal and
vertical strokes.

Use `above` and `below` to add centered labels. The crossbar extends to fit them.

```typst
#import "@preview/logica:0.0.1": turnstile

$ Gamma turnstile(below: L) phi $
$ Gamma turnstile(horizontal: 2, above: x comma y comma z comma w, below: "LC") phi $
$ Gamma turnstile(left: 2) phi $
$ A turnstile(left: 0, right: 1) B $
```

<p align="center">
	<img src="assets/turnstiles.svg" alt="Drawn turnstiles with labels, multiple stems, and a left-facing variant">
</p>

Inspired by the LaTeX [turnstile package](https://ctan.org/pkg/turnstile).

<details>
<summary>Parameters</summary>

| Parameter | Default | Description |
| --- | --- | --- |
| `left`, `horizontal`, `right` | `1`, `1`, `0` | Stroke counts for the left stem, crossbar, and right stem (`0`–`3`). |
| `above`, `below` | `none` | Centered labels above and below the crossbar. |
| `width`, `height` | `0.55em`, `0.72em` | Minimum crossbar length and stem height. |
| `thickness`, `gap` | `0.045em`, `0.14em` | Stroke thickness and spacing between parallel strokes. |
| `label-gap`, `label-padding` | `0.1em`, `0.15em` | Vertical gap from crossbar to labels, and horizontal padding around labels. |
| `baseline` | `auto` | Box baseline (`auto` aligns the crossbar center with the math axis). |
| `paint` | `auto` | Stroke paint (`auto` inherits `text.fill`). |
| `copy-text` | `auto` | Transparent PDF copy text (`auto` maps known strokes to Unicode; `none` disables). |

</details>

## Optional shorthands

`logica-shorthands` replaces the following sequences in math with their
corresponding symbols. Importing the package alone does not enable them.

| Shorthand | Preview | Shorthand | Preview |
| --- | --- | --- | --- |
| `[]` | ![□](assets/shorthand-box.svg) | `\|=` | ![⊨](assets/shorthand-tack-rr.svg) |
| `<>` | ![◇](assets/shorthand-diamond.svg) | `\|!=` | ![⊭](assets/shorthand-tack-rr-not.svg) |
| `\|-` | ![⊢](assets/shorthand-tack-r.svg) | `\|\|-` | ![⊩](assets/shorthand-forces.svg) |
| `\|!-` | ![⊬](assets/shorthand-tack-r-not.svg) | `\|\|!-` | ![⊮](assets/shorthand-forces-not.svg) |
| `\|\|=` | ![⊫](assets/shorthand-u22ab.svg) | `\|\|!=` | ![⊯](assets/shorthand-u22af.svg) |
| `\|\|\|-` | ![⊪](assets/shorthand-u22aa.svg) | | |

Enable them with a show rule for the rest of the current scope:

```typst
#import "@preview/logica:0.0.1": logica-shorthands
#show: logica-shorthands

$
Gamma |- phi quad Gamma |!- psi \
Gamma |= phi quad Gamma |!= psi \
Gamma ||- phi quad Gamma ||!- psi \
Gamma ||= phi quad Gamma ||!= psi \
Gamma |||- phi \
[] phi -> <> phi \
Gamma |-_L phi quad Gamma |=^n psi \
frac(Gamma |- phi, Delta |= psi)
$
```

<p align="center">
	<img src="assets/shorthands.svg" alt="All eleven shorthands, with examples of subscripts, superscripts, and a fraction">
</p>

You can disable either group (`modal` for `[]`/`<>`, or `turnstiles` for `|-`/`|=` etc.) with `.with(...)`:

```typst
#import "@preview/logica:0.0.1": logica-shorthands
#show: logica-shorthands.with(modal: false)
```

Powered by [quick-maths](https://github.com/EpicEricEE/typst-quick-maths).

## Development

This package is maintained using:

- [Typush](https://github.com/Vncntvx/typush) - for publishing to the Typst package registry.
- [Typst Upgrade](https://github.com/Coekjan/typst-upgrade) - for upgrading Typst packages.
- [Tytanic](https://github.com/typst-community/tytanic) - for running tests

## License

[MIT](LICENSE)
