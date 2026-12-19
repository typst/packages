# syllogize

[![Typst Universe version](https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Ftypst.app%2Funiverse%2Fpackage%2Fsyllogize&query=%2Fhtml%2Fbody%2Fdiv%2Fmain%2Fdiv%5B2%5D%2Faside%2Fsection%5B2%5D%2Fdl%2Fdd%5B3%5D&logo=typst&label=Universe&color=%23239DAE)](https://typst.app/universe/package/syllogize)
[![MIT license](https://img.shields.io/github/license/maxchang3/syllogize?style=flat-square)](LICENSE)

English | [简体中文](README_zh.md)

Easily draw Venn diagrams for categorical propositions and syllogisms in Typst, with automatic validity checking and step-by-step slide reveals. Built on [CeTZ](https://typst.app/universe/package/cetz) and [cetz-venn](https://typst.app/universe/package/cetz-venn).

See [examples/demo.typ](https://github.com/maxchang3/syllogize/blob/v0.0.1/examples/demo.typ) and [examples/slides.typ](https://github.com/maxchang3/syllogize/blob/v0.0.1/examples/slides.typ) for complete documents.

## Propositions

`proposition` accepts a 3-letter code matching `^[A-Z][AEIO][A-Z]$` (subject, categorical type, predicate):

| Type | Reading | Diagram |
| --- | --- | --- |
| `A` | All S are P | Shade S outside P |
| `E` | No S are P | Shade S inside P |
| `I` | Some S are P | Mark S inside P |
| `O` | Some S are not P | Mark S outside P |

```typst
#import "@preview/syllogize:0.0.1": proposition

#let (diagram, formula) = proposition("MAP")
```

<p align="center">
  <img src="assets/propositions.svg" alt="The four categorical proposition types A, E, I, and O drawn as two-circle Venn diagrams">
</p>

## Syllogisms & Validity

`syllogism(major, minor, conclusion)` maps the conclusion's subject and predicate to the left (`a`) and right (`b`) circles, and the middle term to the bottom (`c`) circle. Universal premises are drawn first by filling empty regions with `shade`, followed by particular premises placing `mark` in the remaining region (or on the boundary when spanning two regions).

```typst
#import "@preview/syllogize:0.0.1": syllogism

#let (diagram, formula, valid) = syllogism("MIP", "MAS", "SAP") // valid: false
```

<p align="center">
  <img src="assets/invalid.svg" alt="Invalid syllogism IAA-3 (MIP, MAS, SAP) with a crossmark on the boundary between two unshaded regions">
</p>

- **`valid`** is always evaluated from both premises (independent of `step`), so you can format or omit the verdict as needed.
- **`is-valid(major, minor, conclusion, existential-import: false)`** returns the boolean validity directly without constructing a diagram or formula.
- **`existential-import: true`** evaluates validity from the Aristotelian standpoint (assuming every term class is non-empty), affecting `valid` for particular conclusions without altering the diagram.
- **`stars: true`** annotates terms with `*` using Gensler's star test. [^1]

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let darapti-bool = syllogism(
  ..forms.darapti,
  stars: true,
) // valid: false

#let darapti-arist = syllogism(
  ..forms.darapti,
  stars: true,
  existential-import: true,
) // valid: true
```

<p align="center">
  <img src="assets/existential-import.svg" alt="Darapti (MAP, MAS, SIP) compared under Boolean and Aristotelian standpoints">
</p>

### Named Forms (`forms`)

`forms` is an exported dictionary mapping the 24 traditionally named valid syllogisms (15 unconditionally valid under the Boolean standpoint, plus 9 conditionally valid under existential import) to `(major, minor, conclusion)` tuples using standard terms `S`, `P`, and `M`. Spread any entry directly into `syllogism`, `is-valid`, or `draw-syllogism` (e.g. `..forms.barbara`).

| Figure | Unconditionally valid (Boolean) | Conditionally valid (Aristotelian) |
| --- | --- | --- |
| 1 | `barbara`, `celarent`, `darii`, `ferio` | `barbari`, `celaront` |
| 2 | `cesare`, `camestres`, `festino`, `baroco` | `cesaro`, `camestros` |
| 3 | `datisi`, `disamis`, `ferison`, `bocardo` | `darapti`, `felapton` |
| 4 | `camenes`, `dimaris`, `fresison` | `bramantip`, `camenos`, `fesapo` |

## Labels, Languages & Styling

- **`labels`** replaces term letters in the formula (diagram labels stay single-letter).
- **`lang`** defaults to `auto` (follows `text.lang` / `text.region`, falling back to English), or accepts a custom `(A, E, I, O)` dictionary or any built-in tag: `ar`, `ca`, `cs`, `da`, `de`, `en`, `es`, `et`, `fi`, `fr`, `it`, `ja`, `ko`, `pt`, `ru`, `zh`, `zh-TW` (BCP-47 variants supported).
- **Styling**: use `.with(...)` to reuse a theme; strokes and `shade: auto` follow `text.fill` (adapting automatically to dark themes), while unshaded regions and the frame are transparent by default (set `fill` or `*-fill` in `venn-style` to override).

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let hatch = tiling(size: (6pt, 6pt))[
  #place(line(start: (0%, 100%), end: (100%, 0%), stroke: 0.6pt + luma(70)))
]

#let styled-syl = syllogism.with(
  length: 1.05cm,
  shade: hatch,
  mark-style: (fill: red.darken(15%)),
  label-style: (weight: "bold"),
  venn-style: (stroke: 0.9pt + luma(40), padding: 0.65),
)

#let (diagram, formula, valid) = styled-syl(
  ..forms.ferio,
  labels: (M: [mammals], P: [insects], S: [marine animals]),
)
```

<p align="center">
  <img src="assets/styles.svg" alt="Ferio drawn with hatched shading, custom labels, bold circle letters, and a red crossmark">
</p>

## Step-by-Step Reveals

`step` reveals components progressively with `hide` to prevent layout shift: `< 0` hides everything, `0` shows empty circles, `1` reveals the major premise (complete for `proposition`), `2` reveals the minor premise, and `3+` (or `none`) reveals the full syllogism. Works directly with slide packages such as [Touying](https://typst.app/universe/package/touying):

```typst no-run
#slide(repeat: 4, self => [
  #let (diagram, formula, ..) = syllogism(..forms.disamis, step: self.subslide - 1)
  #grid(columns: (1fr, 1fr), align: center + horizon, formula, diagram)
])
```

<p align="center">
  <img src="assets/steps.svg" alt="Four frames of Disamis (IAI-3) at steps 0 to 3">
</p>

## CeTZ Integration

To embed diagrams inside an existing `cetz.canvas` and overlay custom arrows or annotations, use `draw-proposition` and `draw-syllogism`. They scale automatically with the enclosing canvas's `length`, inherit the active CeTZ stroke paint for `shade: auto`, and forward all `venn2` / `venn3` region anchors when `name` is set:

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/syllogize:0.0.1": draw-syllogism, forms

#cetz.canvas({
  import cetz.draw: content, line
  draw-syllogism(..forms.darii, name: "s")
  line((2.5, 2.5), "s.abc", stroke: blue)
  content((2.5, 2.7), anchor: "south", [witness])
})
```

## Parameters

The table below lists all optional parameters for `proposition` and `syllogism`:

| Parameter | Default | Scope | Description |
| --- | --- | --- | --- |
| `labels` | `(:)` | Both | Content replacing term letters in the formula. |
| `lang` | `auto` | Both | Language tag, custom locale dictionary, or `auto`. |
| `step` | `none` | Both | Animation step (`int` or `none`). |
| `length` | `1cm` | Both | Base canvas unit scaling geometry, offsets, and text sizes. |
| `shade` | `auto` | Both | Empty-region fill (`auto` follows `text.fill`, or `color`, `gradient`, `tiling`, `none`). |
| `mark` | `$crossmark$` | Both | Content marking a non-empty region or boundary. |
| `mark-bg` | `none` | Both | Background fill behind `mark`. |
| `label-offset` | `0.8` | Both | Distance of term labels from circles (canvas units). |
| `frame` | `auto` | Both | Outer border: `auto`/`true` (default), `none`/`false` to hide, or a custom `stroke`. |
| `venn-style` | `(:)` | Both | Style attributes forwarded to `venn2` / `venn3`. |
| `label-style` | `(:)` | Both | Text attributes for term labels. |
| `mark-style` | `(:)` | Both | Text attributes for `mark`. |
| `stars` | `false` | `syllogism` | Annotate terms with Gensler's star test. |
| `existential-import` | `false` | `syllogism` | Assume all term classes are non-empty when checking `valid`. |

> `draw-proposition` and `draw-syllogism` accept the same drawing parameters (`step`, `shade`, `mark`, `mark-bg`, `label-offset`, `frame`, `venn-style`, `label-style`, `mark-style`) plus `name` (`str` or `none`).

## Development

Maintained with [Typush](https://github.com/Vncntvx/typush), [Typst Upgrade](https://github.com/Coekjan/typst-upgrade), and [Tytanic](https://github.com/typst-community/tytanic).

## License

[MIT](LICENSE)

[^1]: See *Gensler, Harry J. Introduction to Logic. 3rd ed. New York: Routledge, 2017.*
