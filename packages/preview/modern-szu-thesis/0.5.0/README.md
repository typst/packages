# 深圳大学学位论文 modern-szu-thesis

深圳大学毕业论文（设计）的 Typst 模板，能够简洁、快速、持续生成 PDF 格式的毕业论文，这是基于[modern-nju-thesis](https://typst.app/universe/package/modern-nju-thesis)的深大学位论文模板。

> [!WARNING]
> **此模板非官方模板，有不被接受的可能性**
>
> **本模板发版晚于主线，建议使用主线以得到最新的模板**

克隆本仓库后即可开始写作

## 计划路线图

- **本科生毕业论文**
  - [x] 封面复刻
  - [x] 诚信声明
  - [x] 目录
  - [x] 中文摘要
  - [x] 正文
  - [x] 参考文献
  - [x] 致谢
  - [x] 英文摘要
  - **其他**
    - [x] 本科开题报告
    - [x] 毕业申请表
    - [x] 学位申请表
    - [x] 延毕申请表
    - [x] 创新创业学分分配表
- **研究生毕业论文**
  - [x] 封面复刻
  - [x] 诚信声明
  - [x] 目录
  - [x] 中文摘要
  - [x] 正文
  - [x] 参考文献
  - [x] 致谢
  - [x] 英文摘要
- **编号**
  - 前言使用罗马数字编号
  - 文理专业常用各级标题编号格式 , 通过`majortype`参数填入`sci`和`art`控制
  - 研究生
    - 图表使用`1-1`格式
    - 数学公式使用`（1-1）`格式
  - 本科生
    - 图表使用`1`格式
    - 数学公式使用`（1-1）`格式

## 模板文件说明

- `bachelor-thesis.typ`文件是本科生模板
- `graduate-thesis.typ`文件是研究生模板（通过选择 `doctype` 是 `master` 还是 `doctor` 来选择硕士和博士模板）
- `ref.bib`文件是参考文献放置处
- `images`里有示例图片

ps:你深的本科生和研究生论文在主体顺序上有所不同，故分成两个文件。

## 第三方包与模板

本模板依赖 [i-figured](https://typst.app/universe/package/i-figured)、[hydra](https://typst.app/universe/package/hydra)、[numbly](https://typst.app/universe/package/numbly)、[cuti](https://typst.app/universe/package/cuti) 等包，使用时会自动下载。更多第三方包和模板可以查看 [Typst Universe](https://typst.app/universe)。

## 致谢

- 感谢 [OrangeX4](https://github.com/OrangeX4) 的[modern-nju-thesis](https://github.com/nju-lug/modern-nju-thesis)模板，此模板可使用性很强。本readme文件参照了此模板的readme文件编写。
- 感谢[tzhtaylor](https://github.com/tzhtaylor)的[modern-sjtu-thesis](https://github.com/tzhtaylor/modern-sjtu-thesis)模板，参考了页眉的实现与标题段前段后的实现。
- 感谢[NJU LUG](https://github.com/nju-lug)的[NJU THESIS](https://github.com/nju-lug/NJUThesis)，相比于其他latex模板有着详实的[文档](https://mirrors.ustc.edu.cn/CTAN/macros/unicodetex/latex/njuthesis/njuthesis.pdf)。NJU THESIS是一个优秀的latex模板，可以方便制作latex模板。

## 排版参考

- [深圳大学本科生毕业论文(设计)撰写规范及要求（修订）](https://jwb.szu.edu.cn/info/1358/2010.htm)
- [深圳大学研究生学位论文格式规范及格式模板（2024年1月）](https://gra.szu.edu.cn/info/1041/3551.htm)

本模板的排版参考标准为官方文件（doc、docx等文档）在wps导出的pdf

## 其他相关

- 深圳大学logo： [szu-logo](https://github.com/yjdyamv/szu-logo)
- 基于touying内置主题stargazer的slides模板: [modern-szu-slides](https://github.com/yjdyamv/modern-szu-slides)
