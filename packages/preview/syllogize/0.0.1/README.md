# syllogize

[![Typst Universe version](https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Ftypst.app%2Funiverse%2Fpackage%2Fsyllogize&query=%2Fhtml%2Fbody%2Fdiv%2Fmain%2Fdiv%5B2%5D%2Faside%2Fsection%5B2%5D%2Fdl%2Fdd%5B3%5D&logo=typst&label=Universe&color=%23239DAE)](https://typst.app/universe/package/syllogize)
[![MIT license](https://img.shields.io/github/license/maxchang3/syllogize?style=flat-square)](LICENSE)

English | [简体中文](README_zh.md)

Draw Venn diagrams for categorical propositions and syllogisms in Typst, built on [CeTZ](https://typst.app/universe/package/cetz) and [cetz-venn](https://typst.app/universe/package/cetz-venn).

- **Propositions & syllogisms**: 3-letter codes (`MAP`, `SIM`, `SIP`) and 24 built-in [named forms](#named-forms)
- **Validity checking**: Boolean and Aristotelian (`existential-import`) standpoints, plus Gensler's star test
- **Customization**: custom layouts (`layout`), term labels, 17 built-in languages, and automatic dark-mode adaptation
- **Slides & composition**: progressive `step` reveals (Touying-ready) and `draw-*` primitives with CeTZ region anchors

See [examples/demo.typ](examples/demo.typ) and [examples/slides.typ](examples/slides.typ) for complete documents.

## Quick Start

`syllogism` returns `(diagram, formula, valid)` (`proposition` returns `(diagram, formula)`), so you can lay out the diagram, formula, and verdict however you like:

```typst
#import "@preview/syllogize:0.0.1": syllogism

#let (diagram, formula, valid) = syllogism("MAP", "SIM", "SIP")
#grid(columns: 2, align: center + horizon, column-gutter: 1.5em, formula, diagram)
```

<p align="center">
  <img src="assets/quickstart.svg" alt="Darii syllogism (MAP, SIM, SIP) showing formula on the left and three-circle Venn diagram on the right">
</p>

## Categorical Propositions

Both `proposition` and `syllogism` take 3-letter uppercase codes (such as `SAP`): **subject**, **proposition type** (`A`, `E`, `I`, or `O`), and **predicate**:

| Type | Reading | Diagram |
| --- | --- | --- |
| `A` | All S are P | Shade S outside P |
| `E` | No S are P | Shade S inside P |
| `I` | Some S are P | Mark S inside P |
| `O` | Some S are not P | Mark S outside P |

```typst
#import "@preview/syllogize:0.0.1": proposition

#grid(
  columns: 4,
  column-gutter: 1em,
  align: center,
  ..("SAP", "SEP", "SIP", "SOP").map(code => {
    let (diagram, formula) = proposition(code, length: 0.72cm)
    stack(spacing: 0.5em, formula, diagram)
  }),
)
```

<p align="center">
  <img src="assets/propositions.svg" alt="The four categorical proposition types A, E, I, and O drawn as two-circle Venn diagrams">
</p>

## Validity

`syllogism` returns a boolean `valid` verdict so you can format or omit it as needed. If you only need the boolean check without rendering, call `is-valid(major, minor, conclusion, existential-import: false)`.

```typst
#import "@preview/syllogize:0.0.1": syllogism

#let (diagram, formula, valid) = syllogism("MIP", "MAS", "SAP")
#grid(
  columns: 2,
  align: center + horizon,
  column-gutter: 1.5em,
  stack(spacing: 0.5em, formula, if valid [Valid] else [Invalid]),
  diagram,
)
```

<p align="center">
  <img src="assets/invalid.svg" alt="Invalid syllogism IAA-3 (MIP, MAS, SAP) with its formula, Invalid verdict, and Venn diagram">
</p>

### Existential Import

By default, validity follows the Boolean standpoint (universal premises do not assume any term class is non-empty), so forms like *Darapti* evaluate to invalid. Set `existential-import: true` for the Aristotelian standpoint: every term class is assumed non-empty, and any circle with only one unshaded region gets an existential mark (default `$times.o$`; override via `import-mark`):

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let show-darapti(title, existential-import: false) = {
  let (diagram, formula, valid) = syllogism(..forms.darapti, existential-import: existential-import, length: 0.85cm)
  stack(spacing: 0.5em, strong(title), formula, if valid [Valid] else [Invalid], diagram)
}

#grid(
  columns: 2,
  column-gutter: 2em,
  align: center + horizon,
  show-darapti([Boolean (default)]),
  show-darapti([Aristotelian (`existential-import: true`)], existential-import: true),
)
```

<p align="center">
  <img src="assets/existential-import.svg" alt="Darapti (MAP, MAS, SIP) compared under Boolean and Aristotelian standpoints">
</p>

### Star Test

Pass `stars: true` to annotate terms with `*` following Gensler's star test [^1] (distributed terms are starred in the premises, undistributed terms in the conclusion). Under the Boolean standpoint, a syllogism is valid if and only if every term letter is starred **exactly once** and there is **exactly one** star on the predicate (right-hand) side:

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let (formula, ..) = syllogism(..forms.baroco, stars: true)
#formula
```

<p align="center">
  <img src="assets/stars.svg" alt="Baroco (PAM, SOM, SOP) formula annotated with Gensler's star test">
</p>

## Customization

### General

- **`labels`** replaces term letters in the formula while keeping single-letter labels on the diagram.
- **`lang`** defaults to `auto` (follows `text.lang` / `text.region`, falling back to English), or accepts any [built-in language tag](#built-in-languages) or a custom dictionary mapping `A`/`E`/`I`/`O` to `(s, p) => content` (omitted keys fall back to English).
- **`layout`** controls the three-circle arrangement: `bottom` (default) or `top` places the middle term, or pass a position dictionary such as `(top: "H", left: "D", right: "F")` (one slot may be omitted).

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let (diagram, formula, ..) = syllogism(
  ..forms.baroco,
  lang: "fr",
  labels: (M: [mammifères], P: [poissons], S: [baleines]),
  layout: top,
)
```

### Styling

Use `.with(...)` to reuse a consistent theme. Default strokes and `shade: auto` follow `text.fill` (adapting automatically to dark themes), while unshaded regions and the outer frame interior are transparent by default (override with `fill` or `*-fill` in `venn-style`).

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

#let (diagram, formula, ..) = styled-syl(
  ..forms.ferio,
  labels: (M: [mammals], P: [insects], S: [marine animals]),
)
#grid(columns: 2, align: center + horizon, column-gutter: 1.5em, formula, diagram)
```

<p align="center">
  <img src="assets/styles.svg" alt="Ferio drawn with hatched shading, custom labels, bold circle letters, and a red crossmark">
</p>

## Step-by-Step Reveals

Use `step` to reveal the diagram progressively (`valid` always reflects the full premises regardless of `step`): `< 0` hides everything, `0` shows empty circles, `1` reveals the major premise (complete for `proposition`), `2` reveals the minor premise, and `3+` (or `none`) reveals the full syllogism.

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#grid(
  columns: 4,
  column-gutter: 0.8em,
  align: center,
  ..range(4).map(s => {
    let (diagram, formula, ..) = syllogism(..forms.disamis, step: s, length: 0.65cm)
    stack(spacing: 0.4em, raw("step: " + str(s)), diagram, text(size: 0.75em, formula))
  }),
)
```

<p align="center">
  <img src="assets/steps.svg" alt="Four frames of Disamis (IAI-3) at steps 0 to 3 showing progressive diagram and formula reveals">
</p>

With slide packages such as [Touying](https://typst.app/universe/package/touying):

```typst no-run
#slide(repeat: 4, self => [
  #let (diagram, formula, ..) = syllogism(..forms.disamis, step: self.subslide - 1)
  #grid(columns: (1fr, 1fr), align: center + horizon, formula, diagram)
])
```

## CeTZ Integration

To embed diagrams inside an existing `cetz.canvas` and overlay custom arrows or annotations, use `draw-proposition` and `draw-syllogism`. They scale with the enclosing canvas's `length`, inherit the active CeTZ stroke paint for `shade: auto`, and expose all `venn2` / `venn3` region anchors when `name` is set:

```typst
#import "@preview/cetz:0.5.3"
#import "@preview/syllogize:0.0.1": draw-syllogism, forms

#cetz.canvas({
  import cetz.draw: content, line
  draw-syllogism(..forms.darii, name: "s")
  line((3.0, 2.8), "s.abc", stroke: blue)
  content((3.0, 2.9), anchor: "south", [witness])
})
```

<p align="center">
  <img src="assets/cetz.svg" alt="Darii embedded in a CeTZ canvas with a blue callout arrow pointing to the s.abc anchor">
</p>

## Reference

### Parameters

All optional parameters for `proposition` and `syllogism`:

| Parameter | Default | Scope | Description |
| --- | --- | --- | --- |
| `labels` | `(:)` | Both | Content replacing term letters in the formula. |
| `lang` | `auto` | Both | Language tag, custom locale dictionary, or `auto`. |
| `step` | `none` | Both | Animation step (`int` or `none`). |
| `length` | `1cm` | Both | Base canvas unit scaling geometry, offsets, and diagram text sizes. |
| `shade` | `auto` | Both | Empty-region fill (`auto` follows `text.fill`, or `color`, `gradient`, `tiling`, `none`). |
| `mark` | `$crossmark$` | Both | Content marking a non-empty region or boundary. |
| `mark-bg` | `none` | Both | Background fill behind `mark`. |
| `label-offset` | `0.8` | Both | Offset of term labels from region anchors (canvas units). |
| `frame` | `auto` | Both | Outer border: `auto`/`true` (follows `venn-style.stroke`), `none`/`false` to hide, or a custom `stroke`. |
| `venn-style` | `(:)` | Both | Style attributes forwarded to [cetz-venn](https://typst.app/universe/package/cetz-venn) (`venn2` / `venn3`), e.g. `stroke`, `fill`, `padding`. |
| `label-style` | `(:)` | Both | Text attributes for term labels. |
| `mark-style` | `(:)` | Both | Text attributes for `mark`. |
| `stars` | `false` | `syllogism` | Annotate terms with Gensler's star test. |
| `existential-import` | `false` | `syllogism` | Assume all term classes are non-empty (Aristotelian standpoint), marking single remaining unshaded regions with `import-mark`. |
| `import-mark` | `$times.o$` | `syllogism` | Mark placed in a circle's sole unshaded region under `existential-import: true` (`none` to omit). |
| `layout` | `bottom` | `syllogism` | Custom three-circle layout: pass `bottom` / `top` to place the middle term, or a position dictionary such as `(top: "H", left: "D", right: "F")` (one slot may be omitted). |

> `draw-proposition` and `draw-syllogism` accept all drawing parameters above (everything except `labels`, `lang`, `length`, and `stars`), plus an optional `name` (`str` or `none`) to expose region anchors.

### Named Forms

`forms` exports the 24 traditionally named valid syllogisms, ready to spread into `syllogism`, `is-valid`, or `draw-syllogism` (e.g. `syllogism(..forms.barbara)`):

| Figure | Unconditionally valid (Boolean) | Conditionally valid (Aristotelian) |
| --- | --- | --- |
| 1 | `barbara`, `celarent`, `darii`, `ferio` | `barbari`, `celaront` |
| 2 | `cesare`, `camestres`, `festino`, `baroco` | `cesaro`, `camestros` |
| 3 | `datisi`, `disamis`, `ferison`, `bocardo` | `darapti`, `felapton` |
| 4 | `camenes`, `dimaris`, `fresison` | `bramantip`, `camenos`, `fesapo` |

### Built-in Languages

`lang` supports BCP-47 variants and includes built-in translations for: `ar`, `ca`, `cs`, `da`, `de`, `en`, `es`, `et`, `fi`, `fr`, `it`, `ja`, `ko`, `pt`, `ru`, `zh`, `zh-TW`.

## Development

Maintained with [Typush](https://github.com/Vncntvx/typush), [Typst Upgrade](https://github.com/Coekjan/typst-upgrade), and [Tytanic](https://github.com/typst-community/tytanic).

## License

[MIT](LICENSE)

[^1]: See *Gensler, Harry J. Introduction to Logic. 3rd ed. New York: Routledge, 2017.*
