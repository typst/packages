# uestc-thesis-pass

电子科技大学学位论文 Typst 模板，支持本科、学术硕士/博士、专业硕士/博士，提供盲审与双面打印模式。  
Typst thesis template for the University of Electronic Science and Technology of China (UESTC).

> 社区维护，未经学校官方认证；提交前请对照学校及学院最新规范核对排版。

<p align="center">
  <img src="thumbnail.png" alt="论文预览" width="75%">
</p>

## 快速开始

安装 [Typst](https://github.com/typst/typst#installation) **0.15.0+** 和[所需字体](#字体配置)。无需 LaTeX 或任何第三方 Typst 包。

三行命令初始化并编译示例论文：

```sh
typst init @preview/uestc-thesis-pass:0.1.1 my-thesis
cd my-thesis
typst compile thesis.typ
```

生成的 `thesis.pdf` 既是一份完整学位论文示例，也是一份按论文格式排版的使用指南，可对照源码阅读并直接替换为自己的正文。写作时主要编辑以下位置：

- `thesis.typ`：论文配置、封面信息和正文。
- `ref.bib`：参考文献条目。
- `figures/`：论文插图。

> 生成盲审版或使用开源预览字体：
>
> ```sh
> typst compile --input anonymous=true thesis.typ
> typst compile --input font-set=preview thesis.typ
> ```

## 获取与编辑器使用

### 命令行（Typst CLI）

- **从 Typst Universe 初始化（推荐）**：结构最干净，不涉及仓库源码文件，适合直接撰写论文。
  ```sh
  typst init @preview/uestc-thesis-pass:0.1.1 my-thesis
  cd my-thesis
  typst watch thesis.typ
  ```
- **克隆 GitHub 仓库（适合深度定制模板源码）**：如需修改 `layouts/`、`pages/` 或 `utils/` 中的版式，可克隆本仓库，并在仓库根目录使用 `--root .` 编译：
  ```sh
  git clone https://github.com/tianyuxbear/uestc-thesis-pass.git
  cd uestc-thesis-pass
  typst compile --root . template/thesis.typ
  ```
  输出为 `template/thesis.pdf`，`--root .` 允许模板访问仓库内的 `lib.typ` 与素材。

### VS Code（推荐本地编辑）

1. 安装 [Tinymist Typst](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) 扩展（内置编译器、补全、错误检查与实时预览，无需额外装插件）。
2. 打开命令面板（`Ctrl + Shift + P` / `Cmd + Shift + P`），运行 `Typst: Show available Typst templates (gallery)`，搜索 `uestc-thesis-pass` 并创建项目。
3. 打开生成的项目文件夹与 `thesis.typ`，按 `Ctrl + K V`（macOS 为 `Cmd + K V`）或点击右上角图标开启实时预览与双向跳转。

常用本地策略：

- **自定义字体目录**（非 Windows 推荐将字体放进项目目录，不污染系统字体）：在 `.vscode/settings.json` 中添加：
  ```json
  {
    "tinymist.fontPaths": ["./fonts"]
  }
  ```
- **克隆源码仓库写作**：请用 VS Code 打开仓库根目录（而非单独打开 `template/`）；若提示路径越界，可补充 `"tinymist.rootPath": "${workspaceFolder}"`。
- **切换学位 / 盲审 / 双面模式**：在编辑器中直接修改 `thesis.typ` 开头的 `default` 值最直观；导出特定版本（如盲审稿）时再配合命令行 `--input` 覆盖即可。

<details>
<summary>Zed 编辑器配置（基于 Tinymist）</summary>

在 Zed 中安装官方 **Typst** 扩展即可启用 Tinymist 语言服务器。与 VS Code 有两处差异：`fontPaths` 需配置在 `initialization_options` 下；Zed 无内置 WebView 预览，可开启 Tinymist 后台浏览器预览，或保存自动导出 PDF 配合外部阅读器查看。

在项目 `.zed/settings.json` 或全局 `settings.json` 中添加（修改后执行 `zed: restart language server` 生效）：

```json
{
  "lsp": {
    "tinymist": {
      "initialization_options": {
        "fontPaths": ["./fonts"],
        "preview": {
          "background": {
            "enabled": true
          }
        }
      },
      "settings": {
        "exportPdf": "onSave",
        "outputPath": "$root/$name"
      }
    }
  }
}
```

</details>

### Typst Web App（在线编辑）

可在 [Typst Web App](https://typst.app/?template=uestc-thesis-pass&version=0.1.1) 中一键创建在线项目，无需本地安装环境。

> Web App 云端未预装 Windows 商业字体（宋体、黑体、Times New Roman 等）。初次在线预览可先将 `thesis.typ` 中的 `font-set` 默认值改为 `"preview"`；正式出稿时，请将所需字体文件上传至项目文件栏并切回 `"standard"`。

## 配置说明

在 `thesis.typ` 开头调用 `documentclass(...)` 配置论文类型、模式与封面信息，得到共享配置的 `thesis` 接口集合。

### 论文类型组合

| 论文类型 | `doctype` | `degree` |
| --- | --- | --- |
| 本科 | `"bachelor"` | `"academic"` |
| 学术硕士 | `"master"` | `"academic"` |
| 学术博士 | `"doctor"` | `"academic"` |
| 专业硕士 | `"master"` | `"professional"` |
| 专业博士 | `"doctor"` | `"professional"` |

### 全局选项

下表中支持 `--input` 的选项既可直接修改 `thesis.typ` 中的 `default` 值，也可在编译时通过 `--input key=value` 临时覆盖。

| 参数 | 类型 | 默认值 | 支持 `--input` | 说明 |
| --- | --- | --- | --- | --- |
| `doctype` | `str` | `"master"` | 是 | 论文层次：`"bachelor"` / `"master"` / `"doctor"` |
| `degree` | `str` | `"academic"` | 是 | 学位类型：`"academic"` / `"professional"`（本科须为 `"academic"`） |
| `anonymous` | `bool` | `false` | 是 | 盲审模式 |
| `twoside` | `bool` | `false` | 是 | 双面打印模式 |
| `font-set` | `str` | `"standard"` | 是 | 字体预设：`"standard"`（正式提交）/ `"preview"`（开源预览） |
| `fonts` | `dict` | `(:)` | 否 | 按字体角色局部覆盖预设字体，见[字体配置](#字体配置) |
| `bibliography-style` | `str` | `"uestc"` | 是 | 参考文献样式：默认按学校规范调整的 GB/T 7714—2015 顺序编码样式，也可填 Typst 内置样式名 |
| `info` | `dict` | `(:)` | 否 | 封面、扉页与 PDF 元数据字段，见下表 |

### 论文信息（`info`）

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `title` | `str` | 中文题目；自动换行，也可用 `\n` 手动断行（封面最多 3 行） |
| `title-en` | `str` | 英文题目（研究生扉页） |
| `author` | `str` | 作者中文姓名 |
| `author-en` | `str` | 作者英文姓名（研究生英文扉页） |
| `student-id` | `str` | 学号 |
| `school` | `str` | 学院中文名 |
| `school-en` | `str` | 学院英文名（研究生英文扉页） |
| `major` | `str` | 学科专业中文名（本科及学术学位） |
| `major-en` | `str` | 学科专业英文名（学术学位英文扉页） |
| `degree-category` | `str` | 专业学位类别中文名（专业学位必填） |
| `degree-category-en` | `str` | 专业学位类别英文名（专业学位必填） |
| `field` | `str` | 专业领域（仅专业学位使用，留空时隐藏） |
| `supervisor` | `str` | 指导教师姓名 |
| `supervisor-title` | `str` | 指导教师职称 |
| `supervisor-en` | `str` | 指导教师英文署名（研究生英文扉页） |
| `supervisor-unit` | `str` | 指导教师单位（默认 `"电子科技大学"`） |
| `supervisor-city` | `str` | 指导教师所在城市（默认 `"成都"`） |
| `co-supervisors` | `array` | 合作导师列表，最多 2 位，无合作导师时填 `()` |
| `clc` | `str` | 分类号（研究生中文扉页） |
| `udc` | `str` | UDC 编号（研究生中文扉页） |
| `secrecy` | `str` | 密级（默认 `"公开"`；非 `"公开"` 时同时显示在外封面） |
| `submit-date` | `str \| datetime` | 论文提交日期 |
| `defend-date` | `str \| datetime` | 论文答辩日期 |
| `confer-date` | `str \| datetime` | 学位授予日期 |
| `chairman` | `str` | 答辩委员会主席（研究生中文扉页） |
| `reviewers` | `array` | 评阅人姓名列表（研究生中文扉页） |

合作导师每项须包含 `name`、`title`、`unit`、`city`、`en` 五个字段：

```typst
co-supervisors: (
  (name: "王五", title: "副教授", unit: "电子科技大学", city: "成都", en: "Assoc. Prof. Wu Wang"),
),
```

### 常用编译命令

以 `typst init` 创建的项目为例（若在克隆的源码仓库根目录运行，请将 `thesis.typ` 替换为 `--root . template/thesis.typ`）：

```sh
# 常规编译 / 保存自动编译
typst compile thesis.typ
typst watch thesis.typ

# 生成专业博士盲审稿
typst compile --input doctype=doctor --input degree=professional --input anonymous=true thesis.typ

# 生成双面打印版
typst compile --input twoside=true thesis.typ

# 指定字体目录 / 使用开源预览字体
typst compile --font-path /path/to/fonts thesis.typ
typst compile --input font-set=preview thesis.typ
```

## 字体配置

模板提供两套字体预设：默认 `font-set: "standard"` 在 Windows、macOS、Linux 上使用同一套正式字体；缺少商业字体时可切换 `font-set: "preview"` 使用开源字体预览。

| 用途 | `fonts` 键 | `standard`（正式提交） | `preview`（开源预览） |
| --- | --- | --- | --- |
| 中文正文（及代码中文） | `song` | SimSun（宋体） | Noto Serif CJK SC |
| 中文标题 | `hei` | SimHei（黑体） | Noto Sans CJK SC |
| 楷体 | `kai` | KaiTi（楷体） | Noto Serif CJK SC |
| 研究生封面题名 | `cover` | STZhongsong（华文中宋） | Noto Serif CJK SC |
| 英文与数字 | `latin` | Times New Roman | Liberation Serif |
| 代码中的西文 | `mono` | Consolas | DejaVu Sans Mono |
| 数学公式 | `math` | New Computer Modern Math（Typst 自带） | New Computer Modern Math（Typst 自带） |

- **安装与指定路径**：在本机安装所需字体，或通过 `--font-path` / 编辑器 `fontPaths` 指定字体目录。可用 `typst fonts` 查看当前可识别的字体名称。
- **字体版权与一致性**：仓库不分发上述商业字体，请自行合法取得；跨平台复现排版时应使用相同版本的字体文件。若编译提示 `unknown font family`，请先补齐字体。
- **预览模式说明**：CI 使用 `preview` 模式验证编译，字形与分页可能不同于正式稿；正式提交应使用 `standard` 并补齐字体。
- **局部自定义**：可在 `documentclass(...)` 中通过 `fonts` 覆盖任意角色（支持单个字体名或回退列表）：
  ```typst
  fonts: (song: "Source Han Serif SC", hei: "Source Han Sans SC"),
  ```

## 写作指南

初次使用 Typst 可阅读[面向 Word 用户的 Typst 快速入门向导](https://typst-doc-cn.github.io/guide/word.html)。完整示例参见 [template/thesis.typ](template/thesis.typ)。

### 文档结构

用 `#show: thesis.doc` 应用全文样式，再依次组织封面、前置部分和正文：

```typst no-run
#show: thesis.doc
#(thesis.cover)()
#(thesis.declaration)()

#(thesis.frontmatter)[
  #(thesis.abstract)(keywords: ("关键词一", "关键词二", "关键词三"))[中文摘要。]
  #(thesis.abstract-en)(keywords: ("Keyword One", "Keyword Two", "Keyword Three"))[English abstract.]
  #(thesis.contents)()
]

#(thesis.mainmatter)[
  = 绪论
  正文内容。

  #(thesis.acknowledgements)[致谢内容。]
  #(thesis.bibliography)(bibliography("ref.bib"))
]
```

常用公开接口速查：

| 接口 | 说明 |
| --- | --- |
| `thesis.doc` | 全局样式规则，配合 `#show: thesis.doc` 使用 |
| `thesis.cover()` | 按学位类型生成封面（研究生含中英文扉页）；盲审自动切换匿名封面 |
| `thesis.declaration(enabled: ...)` | 独创性声明与授权书；研究生默认启用，本科可设 `enabled: true` 启用，盲审省略 |
| `thesis.frontmatter[...]` | 摘要、目录等前置部分（大写罗马页码） |
| `thesis.abstract(keywords: (...))[...]` | 中文摘要与关键词（自动用 `；` 分隔） |
| `thesis.abstract-en(keywords: (...))[...]` | 英文摘要与关键词（自动用 `; ` 分隔） |
| `thesis.contents(depth: 3)` | 主目录，不收录摘要、图目录等前置部分 |
| `thesis.figure-list()` / `thesis.table-list()` | 自动生成图目录、表目录（按需放入 `frontmatter`） |
| `thesis.mainmatter[...]` | 正文及后置部分（阿拉伯页码从 1 开始） |
| `thesis.figure` / `thesis.table` / `thesis.three-line-table` | 双语图表题注、自动编号与三线表 |
| `thesis.listing` | 带题注、行号和边框的跨页代码块 |
| `thesis.acknowledgements[...]` | 致谢页（盲审省略） |
| `thesis.bibliography(bibliography("ref.bib"), baseline: auto)` | 参考文献标题与 GB/T 7714—2015 文献表；可选 `baseline` 覆盖行距（如 `19pt`） |
| `thesis.appendix[...]` | 附录（章号与图表公式自动切换字母前缀） |
| `thesis.achievements[...]` | 攻读学位期间成果页（盲审省略） |
| `thesis.translation-original[...]` / `thesis.translation[...]` | 本科外文资料原文页与译文部分 |
| `thesis.identity(replacement: ...)[...]` | 包裹正文中需在盲审时隐去的身份信息 |
| `thesis.zihao` | 中文字号映射（如 `thesis.zihao.wuhao`） |
| `object-number`（包级导出） | 按章/附录编号辅助函数，便于自定义算法等浮动环境复用 |

### 盲审

`anonymous: true` 将封面和扉页替换为匿名封面，并省略声明、致谢、成果页及 PDF 作者信息。正文中涉及身份的内容可用 `#(thesis.identity)[...]` 包裹，盲审时自动替换为“（匿名评审中隐去）”（也可传 `replacement: []` 直接省略）。正文自由文本、引用和图片中的身份信息仍需自行检查。

### 页码与双面打印

- **页码**：前置部分使用大写罗马数字，正文从阿拉伯数字 1 开始。
- **页眉**：研究生正文按逻辑页码交替显示（奇数页为章名，偶数页为学校与学位名称）；本科仅在双面模式下交替显示。
- **双面模式（`twoside: true`）**：封面、扉页和声明页背面留白；摘要及各类目录从新纸正面开始；空白背页不显示页眉、页码且不计入罗马页码；正文从右页开始，后续各章另起一页但不强制从右页开始。默认 `twoside: false` 生成电子版，不插入空白背页。

### 图表与交叉引用

```typst no-run
#(thesis.figure)(
  image("figures/workflow.svg", width: 90%),
  caption: [论文生成流程], caption-en: [Thesis workflow], label: <fig:workflow>,
)
见 @fig:workflow。

$ E = m c^2 $ <eq:energy>
见 @eq:energy。
```

- **题注**：`caption` 为中文题注（可省略），`caption-en` 为英文题注，两者共用编号。
- **表格**：用 `thesis.table` 包裹表格，`thesis.three-line-table` 绘制三线表。
- **编号与脚注**：图表和公式按章编号，附录使用字母前缀；脚注逐页重新编号。
- **引用**：用 `label:` 标记图表，以 `@标签` 引用；页码引用写为 `#ref(<fig:workflow>, form: "page")`。
- **浮动位置（`placement`）**：默认 `none` 按源码顺序排版；设为 `auto` 允许浮动到页顶或页底，适合较大图表。需要保持图表与跨页代码先后顺序时保留 `placement: none`。

### 参考文献

在 `ref.bib` 中以 BibTeX 格式录入文献，正文使用 `@文献键` 引用，文末用 `#(thesis.bibliography)(bibliography("ref.bib"))` 输出文献表（默认仅收录已引用条目，`ref.bib` 路径相对 `thesis.typ` 解析）：

```bib
@article{shannon1948,
  author = {Shannon, Claude E.},
  title = {A mathematical theory of communication},
  journal = {The Bell System Technical Journal},
  year = {1948},
  langid = {english},
}
```

#### 字段填写

- **作者**：英文姓名按“姓, 名”录入，如 `Shannon, Claude E.`；多位作者用 `and` 分隔。
- **题名**：用 `{Typst}`、`{IEEE}` 等花括号保护专有名词与缩写的大小写。
- **网页**：使用 `@online` 类型，填写 `url` 与引用日期 `urldate`（如 `2026-11-17`）。
- **语言字段（可选）**：英文条目建议添加 `langid = {english}`，以启用题名句首大写与期刊名标题式大写；不填写时保留原文大小写。“等 / et al.”按条目内容自动识别，不依赖 `langid`。

#### 文献表样式

默认采用按学校规范调整的 GB/T 7714—2015 顺序编码样式：英文作者排为 `Shannon C E`；超过三位列出前三位后接“等”或 `et al.`；初版图书不显示版次。期刊、会议和图书同时填写 `url` 和 `urldate` 时按在线版本著录：

| 文献类型 | 默认标识 | 在线版本标识 |
| --- | --- | --- |
| 期刊 | `[J]` | `[J/OL]` |
| 会议 | `[C]` | `[C/OL]` |
| 图书 | `[M]` | `[M/OL]` |
| 网页（`@online`） | — | `[EB/OL]` |

在线文献显示网址、引用日期与 DOI；若网址已包含同一 DOI（如 `https://doi.org/10.1234/example`），则不重复列出 DOI。

### 代码

用 `thesis.listing` 为代码添加题注、行号和边框：

````typst no-run
#(thesis.listing)(caption: [代码示例], label: <code:example>)[
  ```c
  int main(void) { return 0; }
  ```
]
````

- 代码按章编号，跨页时题注与末尾代码保持同页。
- 设置 `numbers: false` 隐藏行号；用 `size: 9pt` 调整代码与行号字号（题注字号不变）。

### 外文资料

本科外文资料提供两个接口，均接受内容块：

- `thesis.translation-original`：生成原文标题页，原文页面不设页眉、页脚和页边距，可用 `image("figures/original.pdf", width: 100%, height: 100%, fit: "contain")` 整页放置。
- `thesis.translation`：生成译文标题，小节从 `==` 开始，小节、图表和公式独立编号。

### 版式依据

- **研究生**：依据学校撰写规范和四类封面、扉页样例，正文采用小四号字、固定 20 磅行距。
- **本科**：参考 `thesisuestc` 的字号与间距。

替换字体可能改变字形与分页，提交前请核对排版结果。

## 目录结构

```text
lib.typ          模板入口
typst.toml       包元数据
layouts/         文档与分页布局
pages/           封面、摘要、目录等页面
utils/           字体、编号与通用绘制工具
assets/          校徽与书法校名
template/        论文示例与用户内容
```

## 参考

- 研究生：[**电子科技大学研究生学位论文撰写规范（2022年1月修订）**](https://gr.uestc.edu.cn/xiazai/114/3917)。
- 本科论文格式参考：[thesisuestc](https://github.com/bdebye/thesisuestc)。

## 致谢

感谢 [modern-nju-thesis](https://github.com/nju-lug/modern-nju-thesis) 和 [modern-sjtu-thesis](https://github.com/sjtug/modern-sjtu-thesis) 提供的模板架构参考。

## 许可（License）

- **模板代码**：采用 [MIT 许可](LICENSE)。
- **示例脚手架（`template/`）**：采用 [MIT-0（无署名许可）](https://spdx.org/licenses/MIT-0.html)，使用者可自由修改并分发基于该目录生成的学位论文，无需署名或附带许可证文本。
- **引用样式**：[utils/uestc.csl](utils/uestc.csl) 改编自 [modern-sjtu-thesis 的 GB/T 7714 样式](https://github.com/sjtug/modern-sjtu-thesis/blob/v0.6.2/utils/shanghai-jiao-tong-university.csl)，保留原作者署名，沿用 [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) 许可。
- **校徽与书法校名**：`assets/uestc-logo.pdf` 和 `assets/uestc-banner.pdf` 的著作权与商标权归电子科技大学及相关权利人所有，**不适用 MIT 许可**，仅限用于学位论文排版等学术、非商业用途，详见 [assets/README.md](assets/README.md)。

The Typst template source code is licensed under the [MIT License](LICENSE), and the starter files in `template/` are licensed under [MIT-0](https://spdx.org/licenses/MIT-0.html) so users can freely modify and distribute their theses without restriction. The citation style in [utils/uestc.csl](utils/uestc.csl) is licensed separately under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The university emblem (`assets/uestc-logo.pdf`) and calligraphic name (`assets/uestc-banner.pdf`) are excluded from the MIT License; their copyright and trademark rights remain with the University of Electronic Science and Technology of China and respective rights holders, and they may only be used for academic, non-commercial thesis typesetting in accordance with university policies.
