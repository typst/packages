# AGENTS.md

本文件面向在该仓库中工作的编码 Agent 和自动维护工具。开始修改前先读完本文件；面向人的贡献流程见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 项目概览

- `lib.typ`：公开入口，只导出本科模板 `jlu-bachelor`、主函数 `jlu-thesis` 与兼容别名 `doc`。
- `core/`：页面、封面、摘要、目录、标题、图表、参考文献等 Typst 模块。
- `template/`：可直接修改的示例论文、参考文献与资源；`jlu-bachelor-thesis.pdf` 是随仓库分发的预览生成物。
- `tools/`：中文字符源文本近似统计工具。
- `scripts/`：仓库校验与发布归档构建；`tests/`：合成夹具和回归测试。
- `docs/`：学校原始资料、使用说明与格式差异记录；`works/`：使用者私有论文目录，已被 Git 忽略。

## 必须遵守的不变量

1. 结论、致谢和参考文献由 `jlu-thesis` 在正文后插入，示例与夹具不得重复写同名一级标题。
2. 图表编号必须由 `figure-options.numbering-style` 控制；`global`、`chapter`、`chapter-dash` 三种模式都要有回归断言。
3. 标题编号、前置部分页码、授权书勾选和日期属于行为契约，修改时先加或更新 `tests/fixtures/` 中的合成用例。
4. 发布归档必须包含 `lib.typ`、`core/`、根 `assets/` 与 `template/`，并能在全新目录用 `--root` 编译；不要退回只打包 `template/` 的旧方式。打包清单只能来自 Git 跟踪或未被忽略的新文件，不能直接复制整个目录。
   GitHub 源码归档保留 `template/` 的相对导入；注册表包由 `scripts/build_release.py` 自动把模板入口改写为 `@preview/<name>:<version>`，并把引用的 logo 收进 `template/`，使 `typst init` 后的项目自包含。不要手改源模板为绝对包规格。
5. 不提交真实论文、签名、个人信息、Token 或 `.env`；不要读取、改动或纳入 `works/`。测试只用固定日期和合成内容。
6. `typst.toml` 的 `package.version` 是唯一版本源，当前版本为 `1.1.0`。新版本未经实际发布不要打 Tag，也不要把 `Unreleased` 写成已发布日期；GitHub Release 与 Typst Universe 的上线状态分别核实。
7. 除明确更新的已跟踪分发预览外，不提交 `dist/`、临时 PDF、缓存或测试输出。

## 常用命令

在仓库根目录执行，CI 使用同一组命令：

```bash
python -m pip install -r requirements-dev.txt
python scripts/check_repository.py
python tests/test_revival.py
python scripts/build_release.py --out dist
```

本地开发需要 Typst 0.14.x、Python 3.11 或更高版本。CI 的验证矩阵为 Typst 0.14.0 与 0.14.2；当前本地已验证环境是 Windows。缺少 Windows 中文字体时允许出现字体回退警告，但编译必须退出 0，测试断言必须通过。

## 测试策略

- `tests/fixtures/` 使用固定日期、简单矩形和表格，不依赖真实论文、网络、签名或当前日期。
- `tests/test_revival.py` 通过 `typst compile`/`typst query` 和 PDF 文本断言验证渲染结果，并检查发布归档解压后可编译。
- 修改 bug 时先添加能失败的断言；如果旧实现无法直接执行，在提交说明中记录旧行为证据。
- 文档与基础设施由 `scripts/check_repository.py` 检查本地链接、YAML、元数据与 BibTeX 基本结构；不把它当作完整 BibTeX 解析器。

## 工作方式

- 先运行 `git status --short --branch` 并保留已有改动；只处理本任务范围，不把 `works/` 或用户论文内容加入提交。
- 一个逻辑主题一组改动；标题建议使用 `fix(...)`、`test(...)`、`ci(...)`、`docs(...)`、`build(...)`。
- 文档必须描述实际接口和已验证命令；格式差异要如实写入 [格式核对现状](docs/checklist-规范符合性检查.md)，不要宣称已完全符合学院规范。
- 发布只按 [RELEASING.md](RELEASING.md) 执行；普通改动不创建 Tag。未经要求不要推送、打 Tag 或发布到 Typst Universe。
