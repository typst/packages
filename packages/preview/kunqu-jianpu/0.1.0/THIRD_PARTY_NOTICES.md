# 第三方组件声明

本仓库的 MIT 许可证（`LICENSE`）仅覆盖本项目自行编写的模板文件
（`script-dialogue.typ`、`jpfun.typ` 及示例文件），**不覆盖**以下第三方组件。
再分发时请一并保留本文件及下列许可证文本。

## vendor/jpfun.min.js

- 项目：jpFun —— 函数式简谱排版引擎
- 来源：<https://github.com/madderscientist/jpFun>
- 版权：Copyright (c) madderscientist
- 许可证：Apache License 2.0，全文见 `vendor/LICENSE-APACHE-2.0.txt`
- 说明：本仓库原样分发上游压缩构建产物，未作修改，保留了文件头部的
  `/*! jpfun | Apache-2.0 | github.com/madderscientist/jpFun */` 声明。
- 字体例外：`$turn` / `$iturn` / `$coda` 字形源自 Bravura，依上游要求以
  SIL Open Font License 1.1 单独授权，全文见 `vendor/Bravura-LICENSE.txt`。

## @preview/ctxjs

- 项目：CtxJS —— 在 Typst 中运行 JavaScript 的插件包
- 来源：<https://github.com/lublak/typst-ctxjs-package>
- 版权：Copyright (c) lublak
- 许可证：MIT
- 说明：由 Typst 编译器按需从 Typst Universe 下载，未随本仓库分发。

## 系统字体

排版依赖使用系统中已安装的字体，不随本仓库分发：

- `Noto Serif SC`（SIL Open Font License 1.1）：正文与唱词
- `Noto Sans SC`（SIL Open Font License 1.1）：角色名
- `Palatino Linotype`（商业字体，仅按字体名调用）：简谱数字、调号与汉语拼音
- `Segoe UI Symbol`：换气符 `𝆫`（U+1D1AB）后备字形

## 曲谱与剧本内容

本仓库不包含任何具体剧目的曲谱或剧本整理稿。若使用者另行加入剧目排版文件，
其唱腔、曲谱与文本内容的著作权归原作者、整理者及所属曲社所有，不受本仓库
MIT 许可证覆盖。
