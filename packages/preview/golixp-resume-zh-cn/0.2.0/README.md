# Typst 中文简历

**[在线新建](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)** · [下载字体](https://github.com/golixp/typst-resume-zh-cn/blob/7e079214ef3d593078cec2cc963bff3aa0356b1a/docs/fonts.md) · [English](https://github.com/golixp/typst-resume-zh-cn/blob/7e079214ef3d593078cec2cc963bff3aa0356b1a/README_en.md) · [MIT](LICENSE) · Typst&nbsp;0.15.0+

在 `content.typ` 写简历，在 `main.typ` 里用英文名切换七种主题。点击封面查看整页。

<p align="center">
  <a href="docs/teal.webp"><img src="docs/teal-cover.webp" width="99%" alt="查看默认主题「墨青」（teal）的整页简历"></a><br>
  <a href="docs/ivory.webp"><img src="docs/ivory-cover.webp" width="49%" alt="查看「象牙白」（ivory）的整页简历"></a>
  <a href="docs/clay.webp"><img src="docs/clay-cover.webp" width="49%" alt="查看「陶土」（clay）的整页简历"></a><br>
  <a href="docs/pine.webp"><img src="docs/pine-cover.webp" width="49%" alt="查看「松绿」（pine）的整页简历"></a>
  <a href="docs/graphite.webp"><img src="docs/graphite-cover.webp" width="49%" alt="查看「石墨」（graphite）的整页简历"></a><br>
  <a href="docs/print.webp"><img src="docs/print-cover.webp" width="49%" alt="查看「黑白打印」（print）的整页简历"></a>
  <a href="docs/bloom.webp"><img src="docs/bloom-cover.webp" width="49%" alt="查看「花信」（bloom）的整页简历"></a>
</p>

## 快速开始

**Typst Web App** · [从模板新建简历](https://typst.app/app?template=golixp-resume-zh-cn&version=0.2.0)，将缺少的[主题字体](https://github.com/golixp/typst-resume-zh-cn/blob/7e079214ef3d593078cec2cc963bff3aa0356b1a/docs/fonts.md)上传到项目。

**Typst 包** · 将 [fonts.py](https://github.com/golixp/typst-resume-zh-cn/raw/7e079214ef3d593078cec2cc963bff3aa0356b1a/scripts/fonts.py) 保存到当前目录。换主题时，同时替换 `main.typ` 和下方命令中的 `teal`。

```sh
typst init @preview/golixp-resume-zh-cn:0.2.0 my-resume
python3 fonts.py teal
typst compile --font-path fonts my-resume/main.typ
```

<details>
<summary>在已有项目中导入模板</summary>

向 `resume` 传入 `data` 即可排版整份简历。省略 `data` 则返回 `doc`、`header`、`entry` 和 `skills` 四个组件。

```typst
#import "@preview/golixp-resume-zh-cn:0.2.0": resume

#resume(theme: "teal", data: (
  profile: (name: "张三", role: [后端工程师]),
  sections: (
    (id: "experience", title: [工作经历], items: (
      (
        title: [某科技公司],
        period: [2021 – 至今],
        body: [将订单查询耗时从 200 ms 降至 50 ms。],
      ),
    )),
  ),
))
```

</details>
