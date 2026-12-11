# maxipst

**maxipst** is a template for Chinese-language reports, built on top of
[haxipst](https://github.com/haxibami/haxipst). It provides an A4 layout with Times New Roman +
Noto Serif CJK SC, an automatic table of contents, three-line tables, Chinese figure/table caption
prefixes, circled footnotes, and syntax-highlighted code blocks (via codly). The Chinese
documentation below describes the defaults in detail.

**中文报告排版的 Typst 模板** —— A4、思源宋体 + Times New Roman、自动目录、三线表、
图表中文题注、圈号脚注、代码语法高亮。基于 [haxipst](https://github.com/haxibami/haxipst)
改写并收成单文件。

![预览](thumbnail.png)

## 特性

- **中文优先的字体栈**：西文 Times New Roman（`covers: "latin-in-cjk"`，只认领拉丁字母与数字），
  中文 Noto Serif CJK SC；引号、破折号、连接号等中西共用标点统一交给中文字体。
- **正文版式**：两端对齐、首行缩进 2em（列表后的段落同样缩进），`region: "cn"` 标点挤压；
  页底不留白，接受页末孤字。
- **标题编号**：一级为 `1.`，二级及以下为 `1.1`、`1.1.1`（末级不带点）；目录自然排在标题下方，
  正文紧跟目录（需要三页分离时传 `toc-break: true`）。
- **列表**：序号或符号从 2em 处起排（含序号一起缩进两个字）；折行回到页面左边界，与普通段落一致。
- **引文**：`quote(block: true)` 使用楷体 + 左侧竖线，每个段落与硬换行后的行都首行缩进
  两个字，不做整块左右缩进。
- **代码高亮**：基于 [codly](https://typst.app/universe/package/codly/) 的 `thesis` 主题，
  按代码块标注的语言着色，左上角显示语言名，左侧显示行号；不依赖 codly-languages
  （语言名用模板内置的小词典，可自行扩充）。中文注释配等宽 CJK 回退字体。Typst 内置语法高亮
  不支持 PowerShell，模板把 `pwsh` / `powershell` 自动映射到 bash 语法着色。
- **图表**：表格题注置顶，题注自动使用中文前缀“表”“图”，分隔符为全角空格。
- **脚注**：圈号编号（①…⑳），注文序号与正文同号、悬挂缩进。
- **组件**：`three-line-table()` 三线表（可选千分位）、`format-number()` 数字格式化、
  `note()` 表注/图注、`report-footnote-entry` 脚注版式。
- **页脚**：左侧署名（可关）、右侧页码。

## 依赖

- Typst 0.15.0 及以上
- `@preview/codly:2.0.0`、`@preview/codly-languages:0.1.8`（首次编译自动下载）

## 快速开始

### 1. 从 Typst Universe 初始化（发布后可用）

```bash
typst init @preview/maxipst:0.1.0 my-report
cd my-report
typst compile main.typ
```

### 2. 作为本地包使用

把本仓库放进 Typst 的本地包目录，版本目录名必须是版本号：

```text
%APPDATA%\typst\packages\local\maxipst\0.1.0\   （Windows，即 ~/.local/share/typst/... 的等价位置）
```

然后在文档里：

```typ no-run
#import "@local/maxipst:0.1.0": *
```

### 3. 直接引用单文件

把 `lib.typ` 拷到项目里，`#import "lib.typ": *` 即可，不需要安装包。

> 本项目是**单文件库**：全部版式都在 `lib.typ` 里，和 haxipst 的多文件结构不同。

## 用法

````typ no-run
#import "@preview/maxipst:0.1.0": *

// 脚注版式必须先挂载，再调用 report
#show footnote.entry: report-footnote-entry

#show: report.with(
  title: [报告标题],
  author: [编制人],
  date: [2026 年 12 月 11 日],
  header: [报告类别 #h(1fr) 单位名称],
  pdf-title: [报告标题],          // 可选，PDF 元数据
  pdf-keywords: ("Typst", "报告"),
)

= 一级标题

正文……

== 二级标题

#figure(
  three-line-table(
    columns: (auto, auto, auto),
    header: ("字段", "类型", "说明"),
    rows: (
      ("name", "string", "姓名"),
    ),
  ),
  caption: [三线表示例],
)

#note[表注 / 图注，自动加粗“注：”前缀。]

```python
# 代码块按标注语言高亮（codly thesis 主题），左上角显示语言名
def hello(name: str) -> str:
    return f"你好，{name}"
```

#quote(block: true)[
  引文用楷体并加左侧竖线，段落与硬换行后的行都首行缩进两个字。
  这是第二行，同样首行缩进。
]
````

### `report()` 参数速查

| 参数 | 默认值 | 说明 |
|---|---|---|
| `title` / `author` / `date` | `none` / `[]` / `[]` | 标题、作者、日期 |
| `header` | `[]` | 页眉内容，可写 `类别 #h(1fr) 单位` |
| `footer-credit` | 制作者署名 | 页脚左侧；传 `none` 关闭 |
| `colophon` | 模板来源说明 | 文末落款；传 `none` 关闭 |
| `size` / `pagenum` | `"a4"` / `true` | 纸张、页码 |
| `lang` / `region` | `"zh"` / `"cn"` | 中文语言与标点挤压幅度（`cn` 更紧、`hk` 更松） |
| `font-size` | `10pt` | 正文字号 |
| `font-serif` / `font-sans` / `font-mono` / `font-emoji` | 见 `lib.typ` | 字体栈 |
| `spacing` / `indent` | `1.15em` / `2em` | 段距、首行缩进 |
| `list-indent` / `list-marker` | `2em` / `[▪]` | 列表序号/符号的起排位置与符号 |
| `heading-numbering` | `"1.1."` | 标题编号格式；一级 `1.`，更深层级自动去掉末尾点 |
| `title-size` | `1.5em` | 标题字号 |
| `table-caption-position` | `top` | 表题注位置 |
| `justify` | `true` | 两端对齐 |
| `toc` / `toc-title` / `toc-depth` | `true` / `"目录"` / `2` | 目录开关、标题、层级 |
| `toc-break` | `false` | 目录是否独占一页 |

### 组件

```typ no-run
#figure(
  three-line-table(
    col-align: (left, right),          // 各列对齐
    header: ("项目", "数值"),
    rows: (("合计", "1234567"),),
    size: 9pt,                         // 表内字号
    group-digits: true,                // 千分位：默认 false（不加）/ true（加）/ none（原样）
    round-unit: 10000,                 // 千分位外再四舍五入到万：1770333 → 177.03 万
  ),
  caption: [三线表],
)
```

`three-line-table` 支持 `columns`、`header-align`、`header-fill`、`inset`、`rule` 等参数，
`rows` 里可混入 `table.cell(rowspan:)` 与 `table.hline()`。

列宽默认按内容自适应（`columns: auto`，整表居中，长单元格会自动换行）；需要撑满版心时传
`columns: (1fr, 1fr, …)` 或 `(1fr, 2fr, …)`。不传表头时按第一行数据推断列数。

千分位默认关闭（`group-digits` 不传等同于 `false`，数字不加分隔符；`"1,234"` 这类
已带分隔符的字符串会被去掉）。`true` 按三位分组，`none` 保持原样。只处理数字与纯数字字符串
（`"1234567"`、`1234567`、`-9876543.21`），混排文字（`"≈ 1.2×10⁶"`、`"22:25–22:34"`）原样输出；
单独格式化可调用 `format-number(value, group: true, separator: ",")`。

`round-unit` 在此基础上把大数字按单位四舍五入（小数固定两位）：`10000` → `177.03 万`，
`100000000` → `1.53 亿`；传 `"auto"` 时按数值自动选万或亿。也可传数组按列指定，
例如 token 表跳过时长列：

```typ no-run
#three-line-table(
  header: ("轮次", "时长", "输入"),
  rows: (("第一轮", "9", "1770333"),),
  round-unit: (none, none, "auto"),   // 只对第三列换算
)
```

## 字体

模板按 Windows 环境配置：

- 西文：**Times New Roman**；等宽：**Consolas** / DejaVu Sans Mono + 中文 **Microsoft YaHei**
  （等宽字体没有汉字，缺少中文回退时汉字会回落到比例字体而被压扁）
- 中文：**Noto Serif CJK SC**（请用静态字体，可变字体默认实例是 ExtraLight，不适合正文）
- 引文：**KaiTi**（楷体）

macOS / Linux 上需要安装对应字体，或通过 `font-serif` 等参数换成系统已有字体。
跨平台字体栈还在完善中，欢迎反馈。

## 目录结构

```text
maxipst/
├── typst.toml          # 包元数据 + 模板入口
├── lib.typ             # 全部版式实现（entrypoint）
├── template/
│   └── main.typ        # typst init 生成的入口文档
├── thumbnail.png       # Typst Universe 缩略图
├── LICENSE
└── README.md
```

## 在仓库内开发

`template/main.typ` 使用 `@preview/maxipst:0.1.0` 导入，仓库内直接编译需要先把本仓库注册为本地包：

```powershell
# Windows：建目录联接（junction），改 lib.typ 即时生效
$dst = "$env:APPDATA\typst\packages\local\maxipst\0.1.0"
New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
New-Item -ItemType Junction -Path $dst -Target (Get-Location)
```

之后要么把 `template/main.typ` 的导入行切到 `// #import "@local/maxipst:0.1.0": *`，
要么直接用 `typst compile template/main.typ` 验证。

## 发布到 Typst Universe

本仓库是**开发仓库**；Universe 发布是往 [typst/packages](https://github.com/typst/packages)
加目录 `packages/preview/maxipst/0.1.0/` 并提 PR。两件事互不影响，也**不依赖**该仓库里其它包的进度
（每个包、每个版本是独立目录，PR 也按包分开）。

```bash
# 1. 在 typst/packages 的克隆里用 worktree 隔离，避免动到未提交的其它工作
git fetch upstream
git worktree add ../maxipst-0.1.0 -b maxipst-0.1.0 upstream/main

# 2. 复制发布所需文件（不要带 report 等私有文件）
dest=../maxipst-0.1.0/packages/preview/maxipst/0.1.0
mkdir -p "$dest/template"
cp typst.toml lib.typ README.md LICENSE thumbnail.png "$dest/"
cp template/main.typ "$dest/template/"

# 3. 提交并推送分支
cd ../maxipst-0.1.0
git add packages/preview/maxipst/0.1.0
git commit -m "maxipst:0.1.0"
git push -u origin maxipst-0.1.0

# 4. 开 PR（upstream 为 typst/packages）
gh pr create --repo typst/packages \
  --head MaxforCherubim:maxipst-0.1.0 --base main \
  --title "maxipst:0.1.0" --body "Add maxipst, a Chinese report template based on haxipst."
```

提交前检查：

- `typst.toml` 里 `name` / `version` 与目录名一致，`entrypoint` 存在
- `template/main.typ` 使用 `@preview/maxipst:0.1.0` 导入（不要留 `@local`）
- `thumbnail.png` 已更新
- 不含 `report.*` 等私有文件，不含编译产物 PDF
- `LICENSE` 保留了 haxipst 的版权声明

## 致谢

- [haxipst](https://github.com/haxibami/haxipst) —— 本模板的版式基础（MIT）
- [Typst](https://typst.app) —— 排版引擎

## License

MIT，见 [LICENSE](LICENSE)。版权归 haxibami（haxipst 原作者）与 MaxforCherubim 共同所有。
