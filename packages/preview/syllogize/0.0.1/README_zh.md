# syllogize

[![Typst Universe version](https://img.shields.io/badge/dynamic/xml?url=https%3A%2F%2Ftypst.app%2Funiverse%2Fpackage%2Fsyllogize&query=%2Fhtml%2Fbody%2Fdiv%2Fmain%2Fdiv%5B2%5D%2Faside%2Fsection%5B2%5D%2Fdl%2Fdd%5B3%5D&logo=typst&label=Universe&color=%23239DAE)](https://typst.app/universe/package/syllogize)
[![MIT license](https://img.shields.io/github/license/maxchang3/syllogize?style=flat-square)](LICENSE)

[English](README.md) | 简体中文

在 Typst 中轻松绘制直言命题与三段论的文氏图，支持自动有效性检验与幻灯片分步演示。基于 [CeTZ](https://typst.app/universe/package/cetz) 与 [cetz-venn](https://typst.app/universe/package/cetz-venn) 构建。

完整示例见 [examples/demo.typ](https://github.com/maxchang3/syllogize/blob/v0.0.1/examples/demo.typ) 与 [examples/slides.typ](https://github.com/maxchang3/syllogize/blob/v0.0.1/examples/slides.typ)。

## 直言命题

`proposition` 接受符合 `^[A-Z][AEIO][A-Z]$` 的三字母编码（主项、直言命题类型、谓项）：

| 类型 | 读法 | 图示 |
| --- | --- | --- |
| `A` | 所有的 S 是 P | 涂黑 S 在 P 外的区域 |
| `E` | 没有 S 是 P | 涂黑 S 与 P 的交集区域 |
| `I` | 有的 S 是 P | 标记 S 与 P 的交集区域 |
| `O` | 有的 S 不是 P | 标记 S 在 P 外的区域 |

```typst
#import "@preview/syllogize:0.0.1": proposition

#let (diagram, formula) = proposition("MAP")
```

<p align="center">
  <img src="assets/propositions.svg" alt="A、E、I、O 四种直言命题的二圆文氏图">
</p>

## 三段论与有效性检验

`syllogism(major, minor, conclusion)` 将结论的主项与谓项分别映射至左圆（`a`）和右圆（`b`），中项映射至下圆（`c`）。绘制时，先由全称前提以 `shade` 填充空区域，再由特称前提在剩余区域放置 `mark`（若跨两个区域，则置于交界线上）。

```typst
#import "@preview/syllogize:0.0.1": syllogism

#let (diagram, formula, valid) = syllogism("MIP", "MAS", "SAP") // valid: false
```

<p align="center">
  <img src="assets/invalid.svg" alt="无效式 IAA-3（MIP、MAS、SAP），存在标记落在两个未涂黑区域的边界线上">
</p>

- **`valid`** 始终基于完整前提判定（不受 `step` 影响），便于按需排版或省略结论。
- **`is-valid(major, minor, conclusion, existential-import: false)`** 直接返回有效性布尔值，无需构造文氏图与公式。
- **`existential-import: true`** 按亚里士多德观点检验有效性（假定每个词项类均非空），仅影响特称结论的 `valid`，不改变图表。
- **`stars: true`** 按 Gensler 标星测试为词项标注 `*` [^1]。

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
  <img src="assets/existential-import.svg" alt="Darapti（MAP、MAS、SIP）在布尔观点与亚里士多德观点下的对比">
</p>

### 预设三段论（`forms`）

`forms` 是一个导出的字典，将 24 个传统有效三段论的拉丁助记名（15 个布尔观点无条件有效式 + 9 个存在预设条件有效式）映射到使用标准词项 `S`、`P`、`M` 的 `(major, minor, conclusion)` 三元组，可直接展开传入 `syllogism`、`is-valid` 或 `draw-syllogism`（如 `..forms.barbara`）。

| 格 | 无条件有效（布尔观点） | 条件有效（亚里士多德观点） |
| --- | --- | --- |
| 1 | `barbara`, `celarent`, `darii`, `ferio` | `barbari`, `celaront` |
| 2 | `cesare`, `camestres`, `festino`, `baroco` | `cesaro`, `camestros` |
| 3 | `datisi`, `disamis`, `ferison`, `bocardo` | `darapti`, `felapton` |
| 4 | `camenes`, `dimaris`, `fresison` | `bramantip`, `camenos`, `fesapo` |

## 词项替换、多语言与样式

- **`labels`** 将公式中的词项字母替换为自定义内容（文氏图圆圈旁仍保留单字母）。
- **`lang`** 默认为 `auto`（跟随 `text.lang` / `text.region`，未命中时回退英文），也支持自定义 `(A, E, I, O)` 语言字典或任意内置语言标签：`ar`、`ca`、`cs`、`da`、`de`、`en`、`es`、`et`、`fi`、`fr`、`it`、`ja`、`ko`、`pt`、`ru`、`zh`、`zh-TW`（支持 BCP-47 区域变体）。
- **样式复用**：通过 `.with(...)` 封装统一主题；默认描边与 `shade: auto` 会自动跟随 `text.fill`（适配暗色主题），未涂黑区域与外框内部默认透明（在 `venn-style` 中设置 `fill` 或 `*-fill` 可覆盖）。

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
  <img src="assets/styles.svg" alt="使用斜线阴影、自定义词项、加粗字母与红色存在标记绘制的 Ferio">
</p>

## 分步演示

`step` 使用 `hide` 渐进显示各部分以保持版面稳定：`< 0` 全部隐藏，`0` 仅显示空圆，`1` 显示大前提（对 `proposition` 即为完整命题），`2` 显示小前提，`3+`（或 `none`）显示完整三段论。可直接配合 [Touying](https://typst.app/universe/package/touying) 等幻灯片包使用：

```typst no-run
#slide(repeat: 4, self => [
  #let (diagram, formula, ..) = syllogism(..forms.disamis, step: self.subslide - 1)
  #grid(columns: (1fr, 1fr), align: center + horizon, formula, diagram)
])
```

<p align="center">
  <img src="assets/steps.svg" alt="Disamis（IAI-3）从 step 0 到 step 3 的四帧分步演示">
</p>

## CeTZ 组合绘制

若需在自定义 `cetz.canvas` 中嵌入文氏图并叠加箭头或批注，可直接调用 `draw-proposition` 与 `draw-syllogism`。它们会自动跟随外层画布的 `length` 缩放、`shade: auto` 继承当前 CeTZ 描边颜色，并在指定 `name` 后转发 `venn2` / `venn3` 的全部区域锚点：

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

## 参数概览

下表列出 `proposition` 与 `syllogism` 的全部可选参数：

| 参数 | 默认值 | 适用 | 说明 |
| --- | --- | --- | --- |
| `labels` | `(:)` | 通用 | 替换公式中词项字母的自定义内容。 |
| `lang` | `auto` | 通用 | 内置语言标签、自定义语言字典或 `auto`。 |
| `step` | `none` | 通用 | 分步动画步骤（`int` 或 `none`）。 |
| `length` | `1cm` | 通用 | 画布基准单位，等比缩放圆、偏移量与字号。 |
| `shade` | `auto` | 通用 | 空区域填充（`auto` 跟随 `text.fill`，或 `color`、`gradient`、`tiling`、`none`）。 |
| `mark` | `$crossmark$` | 通用 | 非空区域或边界上的存在标记内容。 |
| `mark-bg` | `none` | 通用 | `mark` 后方的背景填充。 |
| `label-offset` | `0.8` | 通用 | 词项标签距圆心的偏移量（画布单位）。 |
| `frame` | `auto` | 通用 | 外框描边：`auto`/`true`（默认）、`none`/`false` 隐藏，或自定义 `stroke`。 |
| `venn-style` | `(:)` | 通用 | 透传给 `venn2` / `venn3` 的样式属性。 |
| `label-style` | `(:)` | 通用 | 词项标签的文本样式属性。 |
| `mark-style` | `(:)` | 通用 | `mark` 的文本样式属性。 |
| `stars` | `false` | `syllogism` | 按 Gensler 标星测试为词项标注 `*`。 |
| `existential-import` | `false` | `syllogism` | 检验 `valid` 时假定所有词项类均非空。 |

> `draw-proposition` 与 `draw-syllogism` 接收相同的绘图参数（`step`、`shade`、`mark`、`mark-bg`、`label-offset`、`frame`、`venn-style`、`label-style`、`mark-style`）以及可选的 `name`（`str` 或 `none`）。

## 开发工具

使用 [Typush](https://github.com/Vncntvx/typush)、[Typst Upgrade](https://github.com/Coekjan/typst-upgrade) 与 [Tytanic](https://github.com/typst-community/tytanic) 维护。

## LICENSE

[MIT](LICENSE)

[^1]: 见 *Gensler, Harry J. Introduction to Logic. 3rd ed. New York: Routledge, 2017.*
