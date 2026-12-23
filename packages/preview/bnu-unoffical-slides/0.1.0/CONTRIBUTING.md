# Contributing

感谢帮助改进 BNU-unoffical-slides。

## 报告问题

提交 Issue 时请附上：

- Typst 版本：`typst --version`
- 操作系统
- 最小复现文件或相关代码片段
- 完整错误信息
- 如涉及版面问题，请附一页截图

## 本地开发

1. Fork 仓库并从 `main` 新建分支。
2. 从示例入手修改 `main.typ` 或 `bnu-theme.typ`。
3. 编译默认与深色主题进行正向和回归检查。

```bash
typst compile main.typ main.pdf
typst compile --input theme=dark --input faculty=false main.typ dark.pdf
```

提交 PR 前请确认：

- 至少验证 `blue` 和 `dark` 两套配色；
- 包含中文文字的页面没有缺字或溢出；
- 新组件在 16:9 页面中不会越界；
- 新增第三方素材或代码时，同步更新 `THIRD_PARTY_NOTICES.md`；
- 不对无关文件进行格式化。

## 提交信息

提交信息使用简洁的祈使句，例如：

```text
Add compact two-column layout
Fix dark-theme table border contrast
Document faculty-logo mode
```
