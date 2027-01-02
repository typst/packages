# 昆曲剧本 + jpFun 简谱 Typst 排版模板

用 [Typst](https://typst.app/) 排版昆曲剧本，并在同一份文档中嵌入
[jpFun](https://github.com/madderscientist/jpFun) 简谱。角色名固定左列、
台词右列自动换行，双人同念、锣鼓点标红、拼音注音、简谱唱段等均已封装。

## 目录结构

```
.
├── LICENSE                     # 本模板的 MIT 许可证
├── THIRD_PARTY_NOTICES.md      # 第三方组件许可与版权边界
├── README.md
├── typst.toml                  # Typst 包清单（可用于提交 Typst Universe）
├── lib.typ                     # 包入口，复导出模板全部函数
├── script-dialogue.typ         # 可复用模板（页面、对话、拼音、唱段接口）
├── jpfun.typ                   # jpFun 引擎的 Typst/ctxjs 封装与 SVG 修正
├── example.typ                 # 完整用法示例（换气符、夹白、双人同念等，原创文字）
└── vendor/
    ├── jpfun.min.js            # jpFun 上游压缩包（Apache-2.0，原样分发）
    ├── LICENSE-APACHE-2.0.txt  # 上游 Apache-2.0 全文
    └── Bravura-LICENSE.txt     # 上游 Bravura 字形 SIL OFL 1.1 全文
```

## 环境要求

- Typst ≥ 0.15（开发验证版本 0.15.1）
- 首次编译需联网，由 Typst 自动下载 `@preview/ctxjs:0.3.1`
- 系统字体：`Noto Serif SC`、`Noto Sans SC`、`Palatino Linotype`、`Segoe UI Symbol`
  （字体不随仓库分发；`Noto Serif SC` 建议使用可变字体，以取得 Medium 字重）

## 快速开始

```bash
typst compile example.typ example.pdf
```

`example.typ` 演示了换气符 `@text("𝆫",size=1.5em)`、夹白 `^@adjust(@text(...))`、
`*渐慢*` 斜体、拼音注音、锣鼓点标红、双人同念及长念白自动换行。

作为 Typst 包使用时（需先将本目录安装到本地包目录或发布到 Typst Universe），
把导入行换成 `#import "@preview/kunqu-jianpu:0.1.0": *` 即可。

在自己的剧目文件里，与本仓库的 `script-dialogue.typ`、`jpfun.typ`、
`vendor/` 保持相同相对位置，然后：

````typst
#import "script-dialogue.typ": *
#show: script-setup

#script-title("剧名", "版本 / 整理者", "20270102")

#line[人物：甲〔旦〕、乙〔生〕]
#cont[〔小锣打上〕]
#say[甲][【一江风】1=D（小工调）]
#aria(
```
{
N: @meter(0, 4) 1 2 3 2 | 1 - |
L: 春 香 闹 @ @ @
}
```
)
#say[甲][#py[绰][chuò]地念白，#perc[〔大大大大 台〕]锣鼓点标红。]
#say-both(([甲], [乙]))[是。]
#cont[续段或舞台说明，缩进到台词列并自动换行。]
````

## 模板函数

| 函数 | 用途 |
|---|---|
| `#show: script-setup` | 全局页面、字体、行距（必须在 `#import` 之后调用） |
| `#script-title(剧名, 版本, 日期)` | 居中剧名与左右署名 |
| `#line[…]` | 顶格整行（人物表等） |
| `#say[角色][台词]` | 角色名固定左列，台词右列，长台词自动换行 |
| `#say-both(([角色甲], [角色乙]))[台词]` | 双人同念，角色名上下排列、台词居中 |
| `#cont[…]` | 续段或舞台说明，缩进到台词列 |
| `#py[字][拼音]` | 拼音置于汉字上方，不撑开行距 |
| `#perc[〔大大台〕]` | 显式标红；给函数传**纯字符串**（如 `#cont("〔大大大大 台〕…")`）时，六角括号内的锣鼓字会自动标红 |
| `#aria(...)` | 插入 jpFun 唱段，谱面左缘与台词列对齐 |

常用可调参数位于 `script-dialogue.typ` 顶部：`page-margin-x`、`body-leading`、
`name-width`、`gap`、`score-pad-x`、`score-pad-top` 等。

### jpFun 唱段中的换气符与夹白

- **换气符** jpFun中没有提供，使用 `@text("𝆫",size=1.5em)`模拟，`jpfun.typ` 在编译前用
  `@adjust` 压缩其水平占位，避免 Typst 无 canvas 时多出约 30px 空档；字形由
  `Segoe UI Symbol` 后备字体绘出。
- **夹白**用 `^@adjust(@text("（角色夹白：……）",size=0.7em),dx=-40px,dy=-15px)`
  挂在音符上方；`aria()` 已把 SVG 画布左右各扩 135px、上方扩 18px 并反向补偿，
  因此较长的夹白不会超出版面或被截断。
- **斜体速度术语**写作 `^@adjust(@text("*渐慢*",size=0.6em),dx=-2px)`；`jpfun.typ`
  为 resvg 不合成斜体的中文字体追加 `skewX(-14)` 模拟斜体。

### 唱段 N/L 合行注意事项

jpFun 按位置把 `L:` 行的唱词对齐到 `N:` 行的音符槽位，`@` 表示空位。
**请把同一个 `{ ... }` 唱段块的 `N:` 与 `L:` 各自写成单行**，不要在中途换行，
否则同一排唱词会上下错位。合行后按每句的真实槽位数补齐 `@`：
行尾多一个少一个 `@` 在单行时看不出影响，合行后却会导致后续唱词与音符错位。

## 关于 typst.toml

`typst.toml` 已按 Typst Universe 清单规范写好（普通包，`entrypoint = "lib.typ"`），
`license` 使用复合 SPDX 表达式 `MIT AND Apache-2.0 AND OFL-1.1`，与 `LICENSE`、
`THIRD_PARTY_NOTICES.md` 及 `vendor/` 下的许可证全文对应。

若要以`@preview/kunqu-jianpu:0.1.0` 发布，按[Typst 包提交指南](https://github.com/typst/packages/blob/main/docs/README.md)
向 `typst/packages` 提交 PR，目录名为 `packages/preview/kunqu-jianpu/0.1.0`。

若以后还希望支持 `typst init` 一键建项目，可再增加 `[template]` 段和一张长边
≥1080px 的缩略图；当前清单未启用模板模式，不需要缩略图。

## 许可说明

- 本模板文件（`lib.typ`、`script-dialogue.typ`、`jpfun.typ`、`example.typ`）以 **MIT** 授权，
  见 `LICENSE`。
- `vendor/jpfun.min.js` 为 jpFun 上游产物，以 **Apache-2.0** 授权；其中源自
  Bravura 的 `$turn` / `$iturn` / `$coda` 字形依 **SIL OFL 1.1** 授权。
  详见 `THIRD_PARTY_NOTICES.md`，再分发时请保留 `vendor/` 下的许可证全文。
- `@preview/ctxjs` 以 MIT 授权，由 Typst 按需下载，不在仓库内。
- 本仓库**不包含**任何具体剧目的曲谱或剧本整理稿。剧目内容不受 MIT 许可证覆盖，
  如需公开请另行取得原整理者与曲社授权。

## 致谢

简谱引擎 [jpFun](https://github.com/madderscientist/jpFun) 由
madderscientist 开发并开源，感谢作者对本项目排版方案的支持。
