# syllogize

[![Typst Universe version](https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Ftypst.app%2Funiverse%2Fpackage%2Fsyllogize&query=%2Fhtml%2Fbody%2Fdiv%2Fmain%2Fdiv%5B2%5D%2Faside%2Fsection%5B2%5D%2Fdl%2Fdd%5B3%5D&logo=typst&label=Universe&color=%23239DAE)](https://typst.app/universe/package/syllogize)
[![MIT license](https://img.shields.io/github/license/maxchang3/syllogize?style=flat-square)](LICENSE)

[English](README.md) | 简体中文

在 Typst 中绘制直言命题与三段论的文氏图，基于 [CeTZ](https://typst.app/universe/package/cetz) 与 [cetz-venn](https://typst.app/universe/package/cetz-venn)。

- **直言命题与三段论**：支持三字母命题编码（如 `MAP`、`SIM`、`SIP`）以及 24 个内置[预设三段论](#预设三段论)
- **有效性检验**：支持布尔观点与亚里士多德观点（`existential-import`），并内置 Gensler 标星测试
- **自定义选项**：支持自定义布局（`layout`）、词项替换、17 种内置语言与暗色主题自动适配
- **演示与组合**：支持 `step` 分步动画（适配 Touying 等幻灯片包）与 `draw-*` 原语引用 CeTZ 区域锚点

完整示例见 [examples/demo.typ](examples/demo.typ) 与 [examples/slides.typ](examples/slides.typ)。

## 快速上手

`syllogism` 返回 `(diagram, formula, valid)`（`proposition` 返回 `(diagram, formula)`），方便按需自由排版图表、公式与结论：

```typst
#import "@preview/syllogize:0.0.1": syllogism

#let (diagram, formula, valid) = syllogism("MAP", "SIM", "SIP")
#grid(columns: 2, align: center + horizon, column-gutter: 1.5em, formula, diagram)
```

<p align="center">
  <img src="assets/quickstart.svg" alt="Darii 三段论（MAP、SIM、SIP），左侧为公式，右侧为三圆文氏图">
</p>

## 直言命题

`proposition` 与 `syllogism` 均接受由三个大写字母组成的命题编码（如 `SAP`），依次表示**主项**、**命题类型**（`A`/`E`/`I`/`O`）与**谓项**：

| 类型 | 读法 | 图示 |
| --- | --- | --- |
| `A` | 所有 S 都是 P | 涂黑 S 在 P 外的区域 |
| `E` | 没有 S 是 P | 涂黑 S 与 P 的交集区域 |
| `I` | 有的 S 是 P | 标记 S 与 P 的交集区域 |
| `O` | 有的 S 不是 P | 标记 S 在 P 外的区域 |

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
  <img src="assets/propositions.svg" alt="A、E、I、O 四种直言命题的二圆文氏图">
</p>

## 有效性检验

`syllogism` 返回的 `valid` 字段表示论证是否有效，便于按需排版或省略结论。若只需检验有效性而无需构造图表与公式，可直接调用 `is-valid(major, minor, conclusion, existential-import: false)`。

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
  <img src="assets/invalid.svg" alt="无效式 IAA-3（MIP、MAS、SAP），展示公式、Invalid 判定与文氏图">
</p>

### 存在预设

默认情况下，我们采取布尔观点（即全称前提不预设词项类非空），因此像 *Darapti* 这样的三段论会被判定为无效。传入 `existential-import: true` 可切换为亚里士多德观点，假定每个词项类均非空，并在只剩唯一无阴影区域的圆中标出存在标记（默认 `$times.o$`，可通过 `import-mark` 覆盖）：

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
  <img src="assets/existential-import.svg" alt="Darapti（MAP、MAS、SIP）在布尔观点与亚里士多德观点下的对比">
</p>

### 标星测试

传入 `stars: true` 可按 Gensler 标星测试 [^1] 为词项标注 `*`（前提中标注周延词项，结论中标注不周延词项）。在布尔观点下，当且仅当**每个词项字母恰好带星一次**，且**谓项（右侧）位置恰好有一个星号**时，三段论有效：

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let (formula, ..) = syllogism(..forms.baroco, stars: true)
#formula
```

<p align="center">
  <img src="assets/stars.svg" alt="按 Gensler 标星测试标注的 Baroco（PAM、SOM、SOP）公式">
</p>

## 自定义配置

### 常规

- **`labels`** 将公式中的词项字母替换为自定义内容（文氏图圆圈旁仍保留单字母）。
- **`lang`** 默认为 `auto`（跟随 `text.lang` / `text.region`，未命中时回退英文），也支持任意[内置语言标签](#内置语言)或自定义字典——将 `A`/`E`/`I`/`O` 映射到 `(s, p) => content`（缺省键回退英文）。
- **`layout`** 控制圆圈排布：`bottom`（默认）/ `top` 控制中项位置，或传位置字典自定义各圆词项，如 `(top: "H", left: "D", right: "F")`（可省略一项）。

```typst
#import "@preview/syllogize:0.0.1": forms, syllogism

#let (diagram, formula, ..) = syllogism(
  ..forms.baroco,
  lang: "zh",
  labels: (M: [哺乳动物], P: [鱼类], S: [鲸鱼]),
  layout: top,
)
```

### 样式

可通过 `.with(...)` 封装统一主题。默认描边与 `shade: auto` 会自动跟随 `text.fill`（适配暗色主题），未涂黑区域与外框内部默认透明（在 `venn-style` 中设置 `fill` 或 `*-fill` 可覆盖）。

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
  <img src="assets/styles.svg" alt="使用斜线阴影、自定义词项、加粗字母与红色存在标记绘制的 Ferio">
</p>

## 分步演示

可以通过 `step` 渐进显示绘图步骤（`valid` 始终基于完整前提判定，不受 `step` 影响）：`< 0` 全部隐藏，`0` 仅显示空圆，`1` 显示大前提（对 `proposition` 即为完整命题），`2` 显示小前提，`3+`（或 `none`）显示完整三段论。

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
  <img src="assets/steps.svg" alt="Disamis（IAI-3）从 step 0 到 step 3 的四帧分步演示，渐进显示文氏图与公式">
</p>

配合 [Touying](https://typst.app/universe/package/touying) 等幻灯片包使用：

```typst no-run
#slide(repeat: 4, self => [
  #let (diagram, formula, ..) = syllogism(..forms.disamis, step: self.subslide - 1)
  #grid(columns: (1fr, 1fr), align: center + horizon, formula, diagram)
])
```

## CeTZ 组合绘制

若需在自定义 `cetz.canvas` 中嵌入文氏图并叠加箭头或批注，可以调用 `draw-proposition` 与 `draw-syllogism`。它们会跟随外层画布的 `length` 缩放、`shade: auto` 继承当前 CeTZ 描边颜色，并在指定 `name` 后暴露 `venn2` / `venn3` 的全部区域锚点：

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
  <img src="assets/cetz.svg" alt="在 CeTZ 画布中嵌入 Darii 并添加指向 s.abc 锚点的蓝色标注线">
</p>

## 参考手册

### 参数概览

`proposition` 与 `syllogism` 的全部可选参数：

| 参数 | 默认值 | 适用 | 说明 |
| --- | --- | --- | --- |
| `labels` | `(:)` | 通用 | 替换公式中词项字母的自定义内容。 |
| `lang` | `auto` | 通用 | 内置语言标签、自定义语言字典或 `auto`。 |
| `step` | `none` | 通用 | 分步动画步骤（`int` 或 `none`）。 |
| `length` | `1cm` | 通用 | 画布基准单位，等比缩放圆、偏移量与图内字号。 |
| `shade` | `auto` | 通用 | 空区域填充（`auto` 跟随 `text.fill`，或 `color`、`gradient`、`tiling`、`none`）。 |
| `mark` | `$crossmark$` | 通用 | 非空区域或边界上的存在标记内容。 |
| `mark-bg` | `none` | 通用 | `mark` 后方的背景填充。 |
| `label-offset` | `0.8` | 通用 | 词项标签相对区域锚点的偏移量（画布单位）。 |
| `frame` | `auto` | 通用 | 外框描边：`auto`/`true`（跟随 `venn-style.stroke`）、`none`/`false` 隐藏，或自定义 `stroke`。 |
| `venn-style` | `(:)` | 通用 | 透传给 [cetz-venn](https://typst.app/universe/package/cetz-venn)（`venn2` / `venn3`）的样式属性，如 `stroke`、`fill`、`padding`。 |
| `label-style` | `(:)` | 通用 | 词项标签的文本样式属性。 |
| `mark-style` | `(:)` | 通用 | `mark` 的文本样式属性。 |
| `stars` | `false` | `syllogism` | 按 Gensler 标星测试为词项标注 `*`。 |
| `existential-import` | `false` | `syllogism` | 按亚里士多德观点假定所有词项类非空，并在唯一剩余的无阴影区域绘制 `import-mark`。 |
| `import-mark` | `$times.o$` | `syllogism` | 开启 `existential-import: true` 时在唯一无阴影区域绘制的标记（`none` 表示不绘制）。 |
| `layout` | `bottom` | `syllogism` | 自定义圆圈布局：仅传递 `bottom` / `top` 时控制中项位置；传位置字典可以自定义各词项位置，如 `(top: "H", left: "D", right: "F")`（可省略一项）。 |

> `draw-proposition` 与 `draw-syllogism` 支持上述全部绘图参数（不含 `labels`、`lang`、`length`、`stars`），并接受 `name`（`str` 或 `none`）用于引用区域锚点。

### 预设三段论

`forms` 内置了 24 个传统有效三段论，可直接展开传入 `syllogism`、`is-valid` 或 `draw-syllogism`（如 `syllogism(..forms.barbara)`）：

| 格 | 无条件有效（布尔观点） | 条件有效（亚里士多德观点） |
| --- | --- | --- |
| 1 | `barbara`, `celarent`, `darii`, `ferio` | `barbari`, `celaront` |
| 2 | `cesare`, `camestres`, `festino`, `baroco` | `cesaro`, `camestros` |
| 3 | `datisi`, `disamis`, `ferison`, `bocardo` | `darapti`, `felapton` |
| 4 | `camenes`, `dimaris`, `fresison` | `bramantip`, `camenos`, `fesapo` |

### 内置语言

`lang` 支持 BCP-47 区域变体，内置以下语言标签：`ar`、`ca`、`cs`、`da`、`de`、`en`、`es`、`et`、`fi`、`fr`、`it`、`ja`、`ko`、`pt`、`ru`、`zh`、`zh-TW`。

## 开发工具

使用 [Typush](https://github.com/Vncntvx/typush)、[Typst Upgrade](https://github.com/Coekjan/typst-upgrade) 与 [Tytanic](https://github.com/typst-community/tytanic) 维护。

## License

[MIT](LICENSE)

[^1]: 见 *Gensler, Harry J. Introduction to Logic. 3rd ed. New York: Routledge, 2017.*
