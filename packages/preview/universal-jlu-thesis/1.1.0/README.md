# 吉林大学毕业设计论文模板 | Jilin University Bachelor Thesis Typst Template

[![GitHub Actions 持续集成状态](https://github.com/Islatri/universal-jlu-thesis/actions/workflows/ci.yml/badge.svg)](https://github.com/Islatri/universal-jlu-thesis/actions/workflows/ci.yml)
[![Typst package 当前版本](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2FIslatri%2Funiversal-jlu-thesis%2Frefs%2Fheads%2Fmain%2Ftypst.toml&query=%24.package.version&prefix=v&logo=typst&label=package&color=239dae)](https://typst.app/universe/package/universal-jlu-thesis)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

`universal-jlu-thesis` 是面向吉林大学本科毕业论文（设计）的模块化 Typst 模板，提供可编辑示例与版本化发布。 | `universal-jlu-thesis` is a modular Typst template for Jilin University undergraduate bachelor's theses, with an editable example and versioned releases.

它是民间开源项目，不是学校或学院的官方发布物。 | It is a community open-source project, not an official publication of the university or its colleges.

![模板封面](thumbnail.png)

## 支持范围

| 项目 | 状态 | 说明 |
| --- | --- | --- |
| 本科毕业论文（设计） | 支持 | 当前维护的唯一入口是 `jlu-bachelor`；硕士、博士入口已移除 |
| Typst 0.14.0 / 0.14.2 | 已验证 | 本地验证使用 Windows；CI 在 Ubuntu 上运行同一组检查 |
| 学院或学校格式完全符合 | 未保证 | 各院系要求与版本不同，提交前必须按所在学院最新文件逐项核对 |
| 在线编辑 | 有限支持 | Typst Web App 需自行上传合法拥有的中文字体；建议本地编译 |

仓库中的 [格式核对现状](docs/checklist-规范符合性检查.md) 列出了仍存在的排版差异。不要把模板能编译等同于已经通过学院格式审查。

## 安装

需要 Typst 0.14.x；最低支持版本为 0.14.0。安装方式见 [Typst 仓库](https://github.com/typst/typst/releases/)。

## 快速开始

Typst Universe 当前已发布的最新版本是 `0.1.7`，可能落后于本仓库。想直接使用已发布快照时：

```bash
typst init @preview/universal-jlu-thesis:0.1.7 my-thesis
cd my-thesis
typst compile jlu-bachelor-thesis.typ
```

本仓库源码当前版本为 `1.1.0`，GitHub Release `v1.1.0` 已发布；Typst Universe 的可用版本以索引与上游 `typst/packages` 审核结果为准，提交通过前 `typst init` 可能仍获取到旧版本。

要使用本仓库当前版本和本文列出的修复，请克隆后编译示例：

```bash
git clone https://github.com/Islatri/universal-jlu-thesis.git
cd universal-jlu-thesis
typst compile --root . template/jlu-bachelor-thesis.typ
```

在仓库根目录执行 `typst watch --root . template/jlu-bachelor-thesis.typ` 可实时预览。Windows 用户也可以把 `template/` 的内容复制到 `works/`，修改 `works/jlu-bachelor-thesis.typ` 后运行 `.\compile.cmd` 或 `.\watch.cmd`；`works/` 已被 Git 忽略。

常用中文字体为 Times New Roman、宋体（SimSun）、黑体（SimHei）和楷体（KaiTi）。缺少字体时 Typst 会回退并给出警告，排版也会与示例不同；仓库不附带这些字体。在线编辑时请在 Typst Web App 中上传自己有权使用的字体文件。

## 使用约定

- 在 `template/jlu-bachelor-thesis.typ` 顶部通过 `#show: jlu-bachelor.with(...)` 配置题目、作者、摘要、结论和致谢。结论、致谢与参考文献由模板插入，正文中不要再次手写同名一级标题。
- 参考文献先构造 Typst 的 `bibliography(...)` 对象，再传给 `bibliography` 参数；当前接口不接受 `bib-file`。示例见 [参考文献使用说明](docs/参考文献使用说明.md)。
- `figure-options.numbering-style` 支持 `global`（图 1）、`chapter`（图 1.1，默认）和 `chapter-dash`（图 1-1）。`toc-depth` 默认是 2，即目录只列章和节。
- `title-cn`、`title-en` 等封面字段以及摘要、关键词内容由使用者负责；模板会保留输入内容，不会替使用者校正事实或格式。
- 授权书的 `authorization-confidential`、签名图片和日期，以及承诺书的签名图片、`commitment-date` 均可配置；详见 [版权使用授权书说明](docs/版权使用授权书说明.md)。

## 工具

统计 Typst 源文件中的中文字符（基于源文本近似统计，会包含剩余注释）：

```bash
python tools/CalculateChineseCharacters.py template/jlu-bachelor-thesis.typ
```

Windows 默认读取 `works/jlu-bachelor-thesis.typ`：

```powershell
.\tools\Calculate.cmd
```

Linux/macOS 可执行 `./tools/Calculate.sh`，也可以给两个脚本传入其他文件路径。该计数不等同于学院对正文有效字数的认定。

## 开发

在仓库根目录执行与 CI 相同的检查：

```bash
python -m pip install -r requirements-dev.txt
python scripts/check_repository.py
python tests/test_revival.py
python scripts/build_release.py --out dist
```

测试覆盖示例编译、标题与图表编号、授权书勾选、中文数字、字符统计，以及解压后的发布归档能否独立编译。发布目录 `dist/` 是生成物，不提交到仓库。

- 贡献流程：[CONTRIBUTING.md](CONTRIBUTING.md)
- 编码 Agent 指引：[AGENTS.md](AGENTS.md)
- 发布流程：[RELEASING.md](RELEASING.md)
- 变更记录：[CHANGELOG.md](CHANGELOG.md)
- 学校与学院原始要求：[docs/](docs/)

## 已知边界

- 目前只保留本科入口。不要导入已移除的 `jlu-master`、`jlu-doctor`；它们曾经只是本科模板的别名。
- 字体、页边距、标题字体与字号、装订顺序和摘要格式并未完成对所有学院规范的逐项确认。相关差异记录在 [格式核对现状](docs/checklist-规范符合性检查.md)，修改前应先确认目标学院的当前要求。
- 非 Windows 环境的自动验证依赖 Ubuntu CI 和系统字体；本地已验证环境为 Windows。字体缺失产生的回退警告不等同于编译失败。
- 历史发布 `v1.0.2` 的归档缺少 `core/`、`lib.typ` 和根 `assets/`，且 `typst.toml` 仍写 `1.0.1`。请使用 `v1.1.0` 或更新版本构建的完整归档，不要继续使用旧 `v1.0.2` 作为可编译源码包。

## 致谢与许可

设计思路参考 [universal-hit-thesis](https://github.com/hitszosa/universal-hit-thesis)，校徽来源与许可见 [第三方资源说明](assets/licenses/LICENSE-jlshen025-MIT)。`docs/` 中的学校文件用于格式核对，版权归原发布单位。

本项目以 [MIT License](LICENSE) 开源。
