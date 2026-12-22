# 发布流程

本文适用于维护者。版本号的唯一来源是 `typst.toml` 的 `package.version`。

## 当前状态

- `v1.1.0` 的 GitHub Release 与完整归档已发布，Tag 指向通过 CI 的最终提交；`1.1.0` 的注册表提交在 [typst/packages PR #6735](https://github.com/typst/packages/pull/6735)，Typst Universe 是否已可获取以索引为准，人工审核不能由本地流程代替。
- 历史 `v1.0.2` 的 Tag 对应 `typst.toml` 写 `1.0.1`，归档也只包含 `template/` 等文件，不能独立编译。不要删除或复用旧 Tag，也不要声称旧 `v1.0.2` 归档已修复。
- 下一次发布必须选择高于 GitHub 最新 Tag 与 Typst Universe 最新版本、且尚未使用的新版本号。没有实际发布时，`CHANGELOG.md` 顶部的 `[Unreleased]` 保持未发布状态。

## 准备版本

1. 确认目标变更已合并且 [README.md](README.md) 与 [格式核对现状](docs/checklist-规范符合性检查.md) 描述真实。
2. 把 `typst.toml` 的版本提升到下一个尚未使用的版本。`1.1.0` 已完成发布；下次发布不要复用该版本号。
3. 在新版本发布时把 `CHANGELOG.md` 的 `[Unreleased]` 整理为 `## [新版本] - YYYY-MM-DD`，并新增空的 `[Unreleased]`。只有实际发布确认后才写日期段。
4. 在仓库根目录运行：

```bash
python -m pip install -r requirements-dev.txt
python scripts/check_repository.py
python tests/test_revival.py
python scripts/build_release.py --out dist --expect-version 1.1.0 --registry
```

测试会把归档解压到临时目录并真正编译示例，不能用“CI 绿”代替这一步。如果版本号再次变更，必须同步 `typst.toml`、CHANGELOG、Tag、Release 和注册表目录。

## Tag 与 GitHub Release

推送 `v<版本>` Tag 后，`Release Archives` 工作流会校验 Tag 与 `typst.toml` 一致、运行测试、构建 ZIP/TAR.GZ 和 `SHA256SUMS.txt`，再创建或补充 GitHub Release。也可以在 Actions 页面手动运行该工作流：默认 `publish=false` 只生成并上传构建产物，确认无误后才把 `publish` 设为 `true`。

发布后人工下载 ZIP，核对 `SHA256SUMS.txt`，解压并执行：

```bash
typst compile --root . template/jlu-bachelor-thesis.typ
```

工作流是否在远端成功、Release 附件是否可下载，必须在 GitHub Actions 与实际 Release 页面确认；本地构建成功不等于远端已发布。

## Typst Universe 注册表

`Package and push to registry repo` 是仅手动触发的工作流，默认 `publish=false`。它会生成 `packages/preview/universal-jlu-thesis/<版本>/` 目录结构并单独校验编译。只有维护者配置好 `REGISTRY_TOKEN`、确认目标注册表分支后，才可把 `publish` 设为 `true` 推送新分支；工作流不会强制推送，也不代替上游人工审核。

推送前会检查 fork 远端分支是否已存在，并把新分支建立在 `typst/packages` 上游 `main` 之上，而不是直接使用 fork 的旧 `main`。因此 fork 中未合并的旧 `0.1.8` 提交不会混入 `1.1.0` 的提交范围；如果上游已经存在目标版本或新分支已存在，工作流会拒绝覆盖。

当前 Typst Universe 可查的最新发布仍是 `0.1.7`。README 不把仓库版本或 Tag 当成已发布到 Universe 的证据。

## 失败时

- 版本不匹配：核对 Tag 名与 `typst.toml`，使用新的版本号，不改旧 Tag。
- 归档编译失败：查看解压后的缺失路径，修正 `scripts/build_release.py` 并在本地重跑测试。
- 归档内容检查失败：确认发布清单来自 `git ls-files --cached --others --exclude-standard`，没有被 `.gitignore` 忽略的签名、论文图片、缓存或 `works/` 内容。不要通过放宽断言来“修复”失败。
- 上游 package-check 提示“would escape the project root”或相对导入：注册表包中的模板必须导入 `@preview/universal-jlu-thesis:<版本>`，`typst init` 后只带 `template/`，所以模板引用的图片也必须放在 `template/` 内。`scripts/build_release.py --registry` 会自动改写导入并收拢 logo；源码归档仍使用根目录相对引用以便离线编译。测试会用临时 `--package-path` 实际编译注册表包。
- Release 已存在：工作流会补充或覆盖同名附件；先检查已有附件是否属于同一次发布，避免覆盖其他版本。
- Registry 推送失败：检查 Token、分支是否已存在；不要使用 `--force` 覆盖上游分支。
