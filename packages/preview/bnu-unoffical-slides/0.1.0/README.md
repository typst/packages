# BNU-unoffical-slides

北京师范大学非官方 Typst 学术演示模板，基于
[Touying](https://github.com/touying-typ/touying) 构建。默认采用 16:9
比例和校徽蓝配色，提供校徽/院徽双模式、四套主题、学术盒子、自动编号、
三线表及内置代码高亮。

[![Typst](https://img.shields.io/badge/Typst-0.15.0-239DAD)](https://typst.app/)
[![License](https://img.shields.io/badge/license-MIT-0B7285)](LICENSE)
[![Build](https://github.com/geo-wsr/BNU-unoffical-slides/actions/workflows/build.yml/badge.svg)](https://github.com/geo-wsr/BNU-unoffical-slides/actions/workflows/build.yml)
[![PDF](https://img.shields.io/badge/PDF-View%20sample-BD2C2C)](docs/demo.pdf)

![模板预览](docs/preview.png)

[查看编译后的完整样例 PDF](docs/demo.pdf)

> **非官方项目。** 本项目由个人维护，不代表或隶属于北京师范大学。
> 校名、校徽及学部标识的权利归其各自权利人所有。

## 快速开始

需要 [Typst 0.15.0](https://github.com/typst/typst/releases/tag/v0.15.0)
或兼容版本。

从 Typst Universe 初始化：

```bash
typst init @preview/bnu-unoffical-slides:0.1.0
cd bnu-unoffical-slides
typst compile main.typ
```

从 GitHub 克隆开发仓库：

```bash
git clone https://github.com/geo-wsr/BNU-unoffical-slides.git
cd BNU-unoffical-slides
typst compile main.typ main.pdf
```

实时预览：

```bash
typst watch main.typ main.pdf
```

编译四种配色：

```bash
typst compile --input theme=blue  main.typ blue.pdf
typst compile --input theme=wine  main.typ wine.pdf
typst compile --input theme=green main.typ green.pdf
typst compile --input theme=dark  main.typ dark.pdf
```

默认显示“校徽 + 地理科学学部院徽”。关闭院徽、只保留校徽：

```bash
typst compile --input faculty=false main.typ bnu-only.pdf
```

开发仓库中的完整示例见
[`main.typ`](https://github.com/geo-wsr/BNU-unoffical-slides/blob/main/main.typ)，
Universe 模板入口见
[`template/main.typ`](template/main.typ)。可下载
[`docs/demo.pdf`](docs/demo.pdf) 直接预览。

## 最小用法

```typ
#import "@preview/touying:0.6.1": *
#import "@preview/bnu-unoffical-slides:0.1.0": *

#show: bnu-theme.with(
  theme: "blue",
  faculty-logo: true,
  config-info(
    title: [报告题目],
    short-title: [短标题],
    subtitle: [副标题],
    author: [作者],
    institution: [北京师范大学 \ 地理科学学部],
    date: datetime.today(),
  ),
)

#title-slide(authors: [作者 \ 地理科学学部])
#outline-slide()

= 第一部分

== 第一页

正文内容。
```

如果直接使用完整示例，可沿用 `bnu-theme-faculty`、`bnu-theme-bnu`、
`bnu-theme-blue`、`bnu-theme-wine`、`bnu-theme-green` 或
`bnu-theme-dark` 等快捷入口。

## 功能

- **四套配色**：`blue`（默认）、`wine`、`green`、`dark`。
- **两种徽标模式**：校徽 + 院徽，或仅显示校徽；可与任意配色组合。
- **学术组件**：定理、定义、例题、注意、总结等盒子，支持自动编号与 `@label` 引用。
- **统一编号**：图、表、公式、代码块和盒子按“部分.序”编号。
- **表格与图片**：三线表样式；图题在下、表题在上。
- **代码高亮**：内置 `codly` 与 91 种语言配置，直接使用 Typst 围栏代码块。
- **演示辅助**：导航条、进度条、页码、`#pause` 分步显示和双栏 `slide` 布局。
- **中文字体**：Windows 首选中文字体，并提供 Noto CJK/Libertinus 回退。

## 配置项

通过 `bnu-theme.with(...)` 覆盖默认设置：

| 参数 | 默认值 | 说明 |
|---|---|---|
| `theme` | `"blue"` | `"blue"`、`"wine"`、`"green"` 或 `"dark"` |
| `faculty-logo` | `true` | `false` 时仅显示校徽，不显示院徽和学部横标 |
| `font-profile` | `"system"` | `"system"` 使用 Windows 字体，`"noto"` 使用跨平台 Noto CJK |
| `aspect-ratio` | `"16-9"` | 传给 Touying 的幻灯片比例 |
| `progress-bar` | `true` | 是否显示章节进度条 |
| `footer-a` … `footer-d` | 见主题源码 | 自定义四栏页脚 |

`config-info` 中常用字段为 `title`、`short-title`、`subtitle`、`author`、
`institution` 和 `date`。

## 主题

| 主题 | 入口 | 主色 |
|---|---|---|
| Blue | `bnu-theme-blue` | `#005093` |
| Wine | `bnu-theme-wine` | `#8C1D40` |
| Green | `bnu-theme-green` | `#1B6B4A` |
| Dark | `bnu-theme-dark` | `#5B9BD5` |

![四套配色](docs/themes.png)

如需同时切换配色和徽标模式：

```typ
#show: bnu-theme.with(
  theme: "dark",
  faculty-logo: false,
  config-info(
    title: [报告题目],
    author: [作者],
  ),
)
```

## 字体

设计目标是 Windows 下使用 Times New Roman、SimSun、SimHei、STKaiti；
其他平台会依次回退到 Libertinus、Noto CJK 等字体。建议安装：

- Latin：Times New Roman 或 Libertinus Serif
- 中文正文：宋体 / Noto Serif CJK SC
- 中文标题与粗体：黑体 / Noto Sans CJK SC
- 中文强调与题注：楷体 / Noto Serif CJK SC

Ubuntu/Debian 可安装：

```bash
sudo apt install fonts-noto-cjk fonts-liberation
```

Linux 或未安装 Windows 商业字体时，建议使用 Noto 配置编译：

```bash
typst compile --input fonts=noto main.typ main.pdf
```

字体缺失不会阻止编译，但实际字形会随本机可用字体变化。

## 项目结构

```text
.
├── main.typ             # 可编译的完整示例
├── template/main.typ    # Typst Universe 初始化入口
├── bnu-theme.typ        # 主题、组件和页面实现
├── assets/              # 透明底校徽、院徽、横标和水印
├── docs/                # README 预览图与示例 PDF
├── typst.toml           # Typst 包与模板元数据
└── .github/workflows/   # 自动编译检查
```

## 使用素材

`assets/` 中的学校与学部标识仅用于支持相关演示。使用或再分发前，请自行确认
所在机构的视觉识别规范和使用授权。若用于其他学校或机构，请替换这些文件并
同步修改 `bnu-theme.typ` 中的素材路径。

这些标识不适用项目代码的 MIT 许可。其名称、图形及相关权利归北京师范大学和
地理科学学部各自权利人所有；本项目不代表学校或学部。

## 贡献

问题反馈和 Pull Request 均欢迎。提交前请阅读
[`CONTRIBUTING.md`](https://github.com/geo-wsr/BNU-unoffical-slides/blob/main/CONTRIBUTING.md)，
并至少运行：

```bash
typst compile main.typ main.pdf
typst compile --input theme=dark --input faculty=false main.typ dark-only.pdf
```

## 许可与致谢

项目代码以 [MIT License](LICENSE) 发布。版式骨架改编自
[`academic-conf-pre`](https://github.com/JL-ghcoder/Typst-Pre-Template)，
排版样式参考 [`scholia`](https://github.com/Eryc123Y/scholia)。详细署名与
第三方许可见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。

校徽、院徽和其他机构标识不在 MIT 许可范围内。

---

## English

An unofficial 16:9 presentation theme for Beijing Normal University, built on
Touying. It ships with blue, wine, green and dark palettes; university-only and
faculty-logo modes; numbered academic boxes; three-line tables; and built-in
code highlighting.

```typ
#import "@preview/touying:0.6.1": *
#import "@preview/bnu-unoffical-slides:0.1.0": *

#show: bnu-theme.with(theme: "blue", faculty-logo: true)
```

Compile the demo with `typst compile main.typ`. This is a community project and
is not affiliated with or endorsed by Beijing Normal University.
