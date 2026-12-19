# Contributing to universal-jlu-thesis

感谢愿意改进这个模板。先阅读 [AGENTS.md](AGENTS.md) 了解不变量与测试边界；使用说明见 [README.md](README.md)。

## 开发环境

- Typst 0.14.0 或更高版本；CI 覆盖 0.14.0 与 0.14.2。
- Python 3.11 或更高版本，用于仓库校验、回归测试与构建发布归档。
- Windows 下建议安装 Times New Roman、SimSun、SimHei、KaiTi；Linux CI 安装系统 CJK 字体。

```bash
git clone https://github.com/Islatri/universal-jlu-thesis.git
cd universal-jlu-thesis
git switch -c fix/short-description
python -m pip install -r requirements-dev.txt
```

## 提交前检查

在仓库根目录执行，CI 使用同一组命令：

```bash
python scripts/check_repository.py
python tests/test_revival.py
python scripts/build_release.py --out dist --registry
```

最后运行 `git diff --check` 和 `git status --short`，确认没有把 `dist/`、临时 PDF、`works/` 或个人文件带入改动。

## 测试与夹具

- 新功能或缺陷修复要带回归断言，测试放在 `tests/`，合成 Typst 输入放在 `tests/fixtures/`。
- 不依赖真实论文、真实签名、网络或当前日期；固定日期使用 `datetime(year: ..., month: ..., day: ...)`。
- 涉及格式的变更至少检查示例编译、相关标题或图表编号、授权书状态和发布归档编译。
- 不把学校原始要求文件改写成“已验证”结论；格式差异记录在 `docs/checklist-规范符合性检查.md`，并注明依据与未验证范围。

## 报告 Issue

使用仓库的 Issue 表单，提供 Typst 版本、操作系统、模板 commit、最小合成复现、预期结果与实际结果，以及完整错误信息。请先删除真实姓名、学号、签名、本地路径和私人论文内容。

## Pull Request

- 一个 PR 聚焦一个主题，使用仓库的 PR 模板，关联相关 Issue。
- 说明行为变化、兼容性影响、修改目标学院或格式依据，以及执行过的验证命令。
- 保持公开入口与参数兼容；需要破坏兼容时同步更新 `CHANGELOG.md` 与 README。
- CI 验证矩阵通过后再合并。文档与基础设施改动不得伪装成已通过的远端 CI。

## 发布版本

只有维护者按 [RELEASING.md](RELEASING.md) 操作；普通 PR 不修改发布版本号、不创建 Tag。`v1.0.2` 是历史上有元数据与归档缺陷的版本，本次统一发布的下一版本为 `1.1.0`。

## 代码风格

- Typst 标识符使用小写连字符；参数默认值保持可直接编译，新增参数提供向后兼容的默认行为。
- 优先把可复用规则放在 `core/` 函数中，不在示例或文档中复制业务规则。
- 对不合法的枚举值使用 `panic` 给出明确信息，不静默回退到错误格式。
- 注释解释原因或兼容性边界；文档中的格式结论必须附来源文件或测试证据。

## License

提交贡献即表示你同意按仓库的 [MIT License](LICENSE) 授权。请勿提交无权再分发的字体、图片或官方文件。
