# Changelog

## [Unreleased]

## [1.1.0] - 2026-12-19

### Added

- 新增回归测试，覆盖示例编译、图表编号、超过十五章的中文编号、授权书勾选、字符统计和发布归档独立编译。
- 新增仓库文档检查与 CI 工作流，校验 Markdown 本地链接、YAML、典型 BibTeX 结构与 Typst 元数据。
- 新增 `scripts/build_release.py`，统一生成可独立解压的 ZIP/TAR.GZ、校验和与 Typst Universe 目录。
- 新增 `AGENTS.md`、`CONTRIBUTING.md`、`RELEASING.md`、Issue 表单和 PR 模板。

### Changed

- `toc-depth` 默认改为 2，目录只列章、节两级；可通过该参数调整。
- `figure-options.numbering-style` 现在真正控制图表编号：`global`、`chapter`（默认）或 `chapter-dash`。此前实际始终使用章连接符格式。
- 结论标题只由模板插入一次；示例不再额外手写重复的结论一级标题。
- 封面英文题目关闭两端对齐，增加标签与题目间距，修复标题词间距被拉大和贴住标签的问题。
- 发布归档改为包含根目录依赖，解压后可直接编译；注册表目录单独生成，不再依赖临时 shell 复制。
- CI 使用的 GitHub Actions 升级到当前 Node 24 版本；注册表发布分支改为基于上游 `main` 创建，避免 fork 中未合并的旧版本混入 PR。
- 统一文档为当前接口：移除不存在的 `bib-file` 示例、失效的 `template.js` 描述和未提供的 `CalculateSample` 脚本说明。

### Fixed

- 修复 `template/refs.bib` 中 `otaku2023report` 作者字段缺少花括号导致 Typst 无法解析 BibLaTeX 的问题。
- 修复授权书忽略 `authorization-confidential`、始终勾选“不保密”的问题，并支持字符串形式的自定义日期。
- 修复承诺书日期不能配置的问题，新增 `commitment-date`。
- 修复标题编号写死到十五章、第十六章会越界的问题，并让二至四级标题尊重 `numbering: none`。
- 修复字符统计脚本对扩展 B 区汉字的错误范围，Windows 与 POSIX 包装脚本现在可从任意工作目录调用。
- 移除硕士、博士两个实际返回本科封面的误导性别名。
- 注册表打包会把模板入口的相对 `lib.typ` 导入改写为 `@preview/universal-jlu-thesis:1.1.0` 包规格，并把引用的 logo 复制进 `template/` 后改为自包含相对路径，通过 Typst package-check 且 `typst init` 后无需调整路径；GitHub 源码归档保留可离线编译的根目录相对引用。README 徽章补充可访问的替代文字。

### Removed

- 删除依赖不存在 `examples/` 目录的 `template.js`、占位 `justfile` 和无实际操作的 `scripts/setup.sh`。

### Security

- 发布打包只收集 Git 跟踪或未被忽略的新文件，测试断言归档中的 `assets/images/` 只有公开的 `logo.png`，防止私有签名、论文图表和缓存进入 Release 或注册表包。

## 1.0.1

- 页眉文字及分隔线统一改为黑色
- 修复页脚页码未居中的问题
- 修复前置部分（摘要、目录）页码硬编码导致的计数错误，改为自动递增
- 正文页边距改为左右对称，消除向右偏移

## 1.0.0

- 模板重构，改为模块化设计，核心模板文件位于 `core/` 目录
- 修复了若干格式问题
- 新增了若干工具脚本

## 0.1.8

- 新增版权使用授权书页面，自动插入到承诺书之后
- 支持以下授权书参数配置：
  - `authorization-confidential`：设置是否保密
  - `authorization-author-sig`：上传作者签名图片
  - `authorization-mentor-sig`：上传指导教师签名图片
  - `authorization-date`：自定义签署日期
- 新增 `core/authorization.typ` 模块实现授权书页面
- 新增《版权使用授权书说明.md》使用文档

## 0.1.7

- 初始版本发布
