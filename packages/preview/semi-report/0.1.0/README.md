一个简洁的 Typst 中文报告模板，适用于课程笔记、实验报告等场景。

A clean Chinese report template for course notes and lab reports.

## 快速开始

使用 Typst CLI 开始一个新项目：

```bash
typst init @preview/semi-report:0.1.0
```

或者在文档开头按照以下形式配置文档：

```typ
#import "@preview/semi-report:0.1.0": *

#show: report.with(
  title: "我的报告",
  author: "张三",
  subject: "课程名称",
  semester: "2026 春",
)
```

## 特性

- 默认使用 Windows 系统字体，开箱即用。
- **三线表**：基于 Typst 表格语法的三线表。
- **代码块**：Github 风格的行内代码，以及基于 [codly](https://typst.app/universe/package/codly) 的代码块。
- **双编码**：基于 [i-figured](https://typst.app/universe/package/i-figured) 的图表、公式双编码。
- **多级标题**：基于 [numbly](https://typst.app/universe/package/numbly) 的中文标题，默认为：「一、（一）、1、（1）」
- **定理环境**：基于 [theorion](https://typst.app/universe/package/theorion) 的定理环境以及 Github Alert。
- **待办列表**：基于 [cheq](https://typst.app/universe/package/cheq) 的 Markdown 风格待办列表。
- **中文字号**：基于 [pointless-size](https://typst.app/universe/package/pointless-size) 的中文字号支持。
- **两种显示模式**：改进的「电子版」和「打印版」两种样式。

[效果展示以及使用指南](guide.pdf)

## 致谢

- 基于 [OrangeX4/typst-ori](https://github.com/OrangeX4/typst-ori) 修改。
- 参考 [Dawnfz-Lenfeng/easy-paper](https://github.com/Dawnfz-Lenfeng/easy-paper) 制作了三线表。

## 许可

MIT-0
