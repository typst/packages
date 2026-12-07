// =============================================================================
//  北京师范大学 · 地理科学学部  演示模板 (bnu-theme)
// -----------------------------------------------------------------------------
//  版式骨架 ：@preview/academic-conf-pre:0.1.0 (themes/aus-beamer.typ)
//             —— 导航条 / 渐变标题条 / 四栏页脚 / tblock 盒子 / 目录页 /
//                章节页 / 结束页 / 进度条 / 校徽水印
//  引擎适配 ：@preview/touying:0.6.1
//             原模板依赖 touying 0.4.2，其 locate() API 已被 Typst 0.15 移除，
//             原样编译会报错，因此按 0.6.1 的 config-* / *-theme 写法重写。
//  格式参照 ：@preview/scholia:0.1.0（已中文化定制版）
//             · 字体角色 default-fonts、字号层级（11/16/13/12pt → 24/34/28/26pt）
//             · 盒子：frame-it 风格（左侧色条 + 浅色底 + 自动编号 + 可交叉引用）
//             · 下划线：underline(evade: false, stroke: 0.04em + #393c40) / fillin
//             · 自动编号：式（部分.序）/ 图部分.序 / 表部分.序，含 @引用 显示格式
//             · 图表：三线表、表题在上 / 图题在下、caption 字体
//  代码块    ：内置 @preview/codly:1.3.0 + codly-languages:0.1.7
//              （行号 / 语言图标 / 语法高亮 / 斑马纹），文档无需再写 import 或 show；
//              题注在下方、按「代码 部分.序」编号，codly 行引用 @lab:3 亦可用
//  配色主题 ：theme: "blue"（默认，校徽蓝 #005093）/ "wine" 酒红 / "green" 绿 / "dark" 暗色
//              四套调色板键名同构；blue / wine / green 为白底换主色，
//              dark 为完整暗色模式（深底 + 浅字 + 反白徽标 + 深色水印 / 代码块 / 三线表）。
//              快捷入口 bnu-theme-blue / -wine / -green / -dark，或统一入口传 theme:。
//  素材      ：assets/ 下的校徽、校名横标、学部横标与圆徽（全部透明底，含反白版）
//              另含各主题的水印 SVG（bnu-emblem-watermark{,-wine,-green,-dark}.svg）
//  两个模式  ：bnu-theme-faculty（校徽 + 院徽并排，默认）
//              bnu-theme-bnu    （仅校徽，不出现任何学部院徽 / 横标）
//              与主题正交，可组合：bnu-theme.with(theme: "dark", faculty-logo: false)
//  字体      ：标题西文 TNR / 中文黑体；盒子按 scholia knot-style
//              （标注=主题色加粗、标题=斜体墨色、内容=TNR+楷体）
//  强调      ：strong 与 emph（斜体）统一用主题主色 p.primary（blue = #005093）
//  字号      ：图注 / 表注 0.86em，盒子标注 22.8pt，盒子左侧色条 3.8pt
//  徽标      ：两徽之间加竖线；封面 / 目录 / 章节页 / 结束页统一放右下角贴边
//  目录      ：章节编号用「第 N 部分」，列表左对齐 + 垂直居中
//  蓝带 / 水印：封面与目录蓝带统一为目录原来的 2.2em（常量 bnu-band-height），
//              两枚横标随之缩小并垂直居中；校名横标素材已紧裁掉下方透明留白；
//              背景校徽水印上移且再淡一档（blue = #EDF3F9，各主题各有配色）
//
//  用法见 main.typ。模板与 assets/ 需放在同一目录（或改写 bnu-assets）。
// =============================================================================

#import "@preview/touying:0.6.1": *
#import "@preview/codly:1.3.0": *        // 内置代码块渲染（行号 / 语言图标 / 高亮）
#import "@preview/codly-languages:0.1.7": *  // 语言名称、配色与图标库

// -----------------------------------------------------------------------------
// 1. 资源路径
// -----------------------------------------------------------------------------
#let bnu-assets = "assets"
#let bnu-img-emblem          = bnu-assets + "/bnu-emblem.svg"
#let bnu-img-emblem-white    = bnu-assets + "/bnu-emblem-white.svg"
#let bnu-img-emblem-wm       = bnu-assets + "/bnu-emblem-watermark.svg"
#let bnu-img-emblem-png      = bnu-assets + "/bnu-emblem-blue.png"
#let bnu-img-signature       = bnu-assets + "/bnu-signature.png"
#let bnu-img-signature-white = bnu-assets + "/bnu-signature-white.png"
#let bnu-img-faculty-blue    = bnu-assets + "/faculty-horizontal-blue.png"
#let bnu-img-faculty-white   = bnu-assets + "/faculty-horizontal-white.png"
#let bnu-img-faculty-seal    = bnu-assets + "/faculty-seal-color.png"
#let bnu-img-faculty-seal-white = bnu-assets + "/faculty-seal-white.png"

// 供模板示例复用的图片函数：路径在主题模块内解析，无需在用户项目中复制素材。
#let bnu-emblem-image(width: auto, height: auto) = {
  image(bnu-img-emblem, width: width, height: height)
}
#let bnu-faculty-seal-image(width: auto, height: auto) = {
  image(bnu-img-faculty-seal, width: width, height: height)
}

// 封面 / 目录页蓝带高度：取目录页原来的 2.2em 尺寸，两页严格共用同一常量
#let bnu-band-height = 2.2em

// -----------------------------------------------------------------------------
// 2. 配色主题（默认 blue = 校徽官方蓝 #005093；另含 wine / green / dark）
//    四套调色板键名完全同构，用 theme: "..." 切换，所有颜色统一从 p.<key> 读取
// -----------------------------------------------------------------------------
// blue 基准值（其余主题以字面量给出，语义色沿用 scholia light 主题）
#let bnu-blue       = rgb("#005093")
#let bnu-blue-dark  = rgb("#00366B")
#let bnu-blue-soft  = rgb("#E9F1F9")
#let bnu-blue-light = rgb("#7BA7CF")
#let bnu-navy       = rgb("#0A2148")
#let bnu-red        = rgb("#A4252C") // 学部标识红
#let bnu-gold       = rgb("#C8912A")
#let bnu-ink        = rgb("#16202E") // scholia light: ink
#let bnu-muted      = rgb("#6B7686")
#let bnu-hairline   = rgb("#D2D8E0")
#let bnu-def        = rgb("#0F766E")
#let bnu-eg         = rgb("#D98324")
#let bnu-attention  = rgb("#C0392B")
#let bnu-ex         = rgb("#8C96A5")
#let bnu-su         = rgb("#B5651D")
#let bnu-underline  = rgb("#393C40")

#let bnu-themes = (
  blue: (
    primary: bnu-blue, primary-dark: bnu-blue-dark, primary-soft: bnu-blue-soft,
    primary-light: bnu-blue-light, navy: bnu-navy, accent: bnu-red,
    ink: bnu-ink, muted: bnu-muted, hairline: bnu-hairline, underline: bnu-underline,
    strong: bnu-blue, thm: bnu-blue, def: bnu-def, eg: bnu-eg,
    attention: bnu-attention, ex: bnu-ex, su: bnu-su,
    bg: white, surface: white, on-primary: white, nav-fg: rgb("#A9BFD6"),
    separator: bnu-blue-light, band: bnu-blue, ending-bg: bnu-blue,
    watermark: bnu-assets + "/bnu-emblem-watermark.svg", logo-white: false,
    zebra: rgb("#F4F8FC"), tint-base: white, box-tint-strength: 9%,
  ),
  wine: (
    primary: rgb("#8C1D40"), primary-dark: rgb("#5E122B"), primary-soft: rgb("#F6EBEF"),
    primary-light: rgb("#C58FA3"), navy: rgb("#3A1020"), accent: rgb("#B08D57"),
    ink: rgb("#2A1B22"), muted: rgb("#7A6670"), hairline: rgb("#DCD2D6"),
    underline: rgb("#4A3540"), strong: rgb("#8C1D40"), thm: rgb("#8C1D40"),
    def: bnu-def, eg: bnu-eg, attention: bnu-attention, ex: bnu-ex, su: bnu-su,
    bg: white, surface: white, on-primary: white, nav-fg: rgb("#D9B7C3"),
    separator: rgb("#C58FA3"), band: rgb("#8C1D40"), ending-bg: rgb("#8C1D40"),
    watermark: bnu-assets + "/bnu-emblem-watermark-wine.svg", logo-white: false,
    zebra: rgb("#FAF4F6"), tint-base: white, box-tint-strength: 9%,
  ),
  green: (
    primary: rgb("#1B6B4A"), primary-dark: rgb("#0A4632"), primary-soft: rgb("#E8F3ED"),
    primary-light: rgb("#7FBBA0"), navy: rgb("#0A2E22"), accent: rgb("#C8912A"),
    ink: rgb("#16271F"), muted: rgb("#62776C"), hairline: rgb("#D0DED6"),
    underline: rgb("#2F4A3C"), strong: rgb("#1B6B4A"), thm: rgb("#1B6B4A"),
    def: bnu-def, eg: bnu-eg, attention: bnu-attention, ex: bnu-ex, su: bnu-su,
    bg: white, surface: white, on-primary: white, nav-fg: rgb("#A8CDBB"),
    separator: rgb("#7FBBA0"), band: rgb("#1B6B4A"), ending-bg: rgb("#1B6B4A"),
    watermark: bnu-assets + "/bnu-emblem-watermark-green.svg", logo-white: false,
    zebra: rgb("#F2F8F4"), tint-base: white, box-tint-strength: 9%,
  ),
  // dark = 完整暗色模式：深底 + 浅字 + 反白徽标 + 深色水印 / 代码块
  dark: (
    primary: rgb("#5B9BD5"), primary-dark: rgb("#1B3A5C"), primary-soft: rgb("#1E2A38"),
    primary-light: rgb("#7BA7CF"), navy: rgb("#0A1520"), accent: rgb("#C8912A"),
    ink: rgb("#E8EDF4"), muted: rgb("#9AA8BA"), hairline: rgb("#33404F"),
    underline: rgb("#8FA3B8"), strong: rgb("#7FB6E8"), thm: rgb("#5B9BD5"),
    def: rgb("#4DB6A0"), eg: rgb("#E9A44C"), attention: rgb("#E8706A"),
    ex: rgb("#98A5B5"), su: rgb("#D69A5C"),
    bg: rgb("#121821"), surface: rgb("#1B2430"), on-primary: white,
    nav-fg: rgb("#8FA8C0"), separator: rgb("#5B7A99"),
    band: rgb("#1B3A5C"), ending-bg: rgb("#0A1520"),
    watermark: bnu-assets + "/bnu-emblem-watermark-dark.svg", logo-white: true,
    zebra: rgb("#1E2A38"), tint-base: rgb("#1B2430"), box-tint-strength: 16%,
  ),
)

// 纯函数（bnu-box / tblock / fillin / bnu-logo-pair）拿不到 self，
// 用全局 state 读取当前调色板；在 bnu-theme() 与 bnu-init 中 update。
#let bnu-pal-state = state("bnu-pal", bnu-themes.blue)

#let bnu-tint(c, strength: 9%, base: white) = color.mix((c, strength), (base, 100% - strength))

// -----------------------------------------------------------------------------
// 2.1 校徽 + 院徽并排组（封面 / 首页 / 章节页 / 结束页共用）
//     faculty: true  → 校徽与院徽并排；false → 仅校徽（两个模式的唯一区别）
//     white:   true  → 反白版，用于深蓝底的结束页
// -----------------------------------------------------------------------------
#let bnu-logo-pair(faculty: true, white: false, size: 2.1cm, gap: 0.9cm) = context {
  let p = bnu-pal-state.get()
  // dark 主题（p.logo-white）下所有落款自动改用反白徽标，深底上才看得清
  let use-white = white or p.logo-white
  let emblem = if use-white { bnu-img-emblem-white } else { bnu-img-emblem-png }
  let seal = if use-white { bnu-img-faculty-seal-white } else { bnu-img-faculty-seal }
  let separator = rect(
    width: 1.1pt,
    height: size * 0.72,
    fill: p.separator,
  )
  let logos = if faculty {
    (image(emblem, height: size), separator, image(seal, height: size))
  } else {
    (image(emblem, height: size),)
  }
  grid(
    columns: (auto,) * logos.len(),
    column-gutter: if faculty { gap * 0.55 } else { 0pt },
    align: horizon,
    ..logos,
  )
}

// 统一落款：右下角贴边。dx/dy 由各页的 margin 决定（正值=推出内容区，负值=向内收）
#let bnu-logo-corner(faculty: true, white: false, size: 2.1cm, dx: -0.8em, dy: -0.2em) = {
  place(right + bottom, dx: dx, dy: dy, bnu-logo-pair(faculty: faculty, white: white, size: size))
}

// -----------------------------------------------------------------------------
// 3. 字体（scholia default-fonts；system 与 noto 两套可切换配置）
//    heading / box-title 按用户要求改为「西文 TNR + 中文黑体」，其余角色与 scholia 一致
// -----------------------------------------------------------------------------
// system：Windows 首选字体，避免列出不存在的字体而产生警告
#let bnu-fonts-system = (
  body: ("Times New Roman", "SimSun"),
  math: ("New Computer Modern Math", "STKaiti"),
  heading: ("Times New Roman", "SimHei"),
  header: ("Times New Roman", "STKaiti"),
  sans: ("Microsoft YaHei", "Libertinus Serif", "SimSun"),
  mono: ("Consolas", "DejaVu Sans Mono"),
  cjk: ("SimSun",),
  // scholia 原值：strong 西文 Libertinus Serif / 中文黑体；斜体与题注 西文 TNR / 中文楷体
  strong-font: ("Libertinus Serif", "SimHei"),
  emph-font: ("Times New Roman", "STKaiti"),
  caption-font: ("Times New Roman", "STKaiti"),
  box-title: ("Times New Roman", "SimHei"), // 盒子标题：西文 TNR / 中文黑体
  kicker-font: ("STKaiti",),
)

// noto：Linux/CI 及未安装 Windows 商业字体的平台
#let bnu-fonts-noto = (
  body: ("Libertinus Serif", "Noto Serif CJK SC"),
  math: ("New Computer Modern Math", "Noto Serif CJK SC"),
  heading: ("Libertinus Serif", "Noto Sans CJK SC"),
  header: ("Libertinus Serif", "Noto Serif CJK SC"),
  sans: ("Noto Sans CJK SC", "Libertinus Serif"),
  mono: ("DejaVu Sans Mono",),
  cjk: ("Noto Serif CJK SC",),
  strong-font: ("Libertinus Serif", "Noto Sans CJK SC"),
  emph-font: ("Libertinus Serif", "Noto Serif CJK SC"),
  caption-font: ("Libertinus Serif", "Noto Serif CJK SC"),
  box-title: ("Libertinus Serif", "Noto Sans CJK SC"),
  kicker-font: ("Noto Serif CJK SC",),
)

#let bnu-fonts = bnu-fonts-system // 兼容旧代码中的直接引用
#let bnu-fonts-state = state("bnu-fonts", bnu-fonts-system)

// 字号：scholia 文档版 → 幻灯片版（约 ×2.2）
#let bnu-sizes = (
  body: 24pt,       // scholia 11pt
  h1: 34pt,         // scholia 16pt（一级标题 16pt）
  h2: 28pt,         // scholia 13pt
  h3: 26pt,         // scholia 12pt
  caption: 0.86em,     // 图注 / 表注（原 0.62em，放大约 40%）
  // 盒子标注用绝对字号：caption 内的 em 会以 0.86em 为基准再次缩放，故不能用 em
  box-caption: 22.8pt, // 盒子的「定理 2.1 / 定义 2.2」标注，黑体加粗
  footnote: 0.68em,
  footer: 0.48em,
)

// scholia default-config（间距、列表标记、枚举编号、表格线宽）
#let bnu-config = (
  spacing: 1.02em,
  leading: 1.02em,
  indent: 1em,
  small-space: 1em,
  block-space: 0.75em,
  list-marker: ([•], [◦], [▶]),
  enum-numbering: ("1.", "(1)", "①", "a."),
  table-stroke: 0.08em + bnu-ink,
  table-header-stroke: 0.05em + bnu-ink,
)

// -----------------------------------------------------------------------------
// 4. 三线表（scholia three-line-table 原逻辑）
// -----------------------------------------------------------------------------
#let bnu-three-line-table(it, config: bnu-config) = {
  if it.children.any(c => c.func() == table.hline) {
    return it
  }
  let meta = it.fields()
  meta.stroke = none
  meta.remove("children")

  let header = it.children.find(c => c.func() == table.header)
  let cells = it.children.filter(c => c.func() == table.cell)

  if header == none {
    let columns = if type(meta.columns) == array { meta.columns.len() } else { meta.columns }
    header = table.header(..cells.slice(0, columns))
    cells = cells.slice(columns)
  }

  return table(
    ..meta,
    table.hline(stroke: config.table-stroke),
    header,
    table.hline(stroke: config.table-header-stroke),
    ..cells,
    table.hline(stroke: config.table-stroke),
  )
}

// -----------------------------------------------------------------------------
// 5. 自动编号与引用（scholia lib.typ「编号与引用」段，适配幻灯片的一级标题）
//    公式：式（部分.序） · 图/表：部分.序 · 引用：式（1.1）/ 图1.1 / 表1.1
// -----------------------------------------------------------------------------
#let bnu-eq-lparen = "（"
#let bnu-eq-rparen = "）"
#let bnu-level1 = heading.where(level: 1)

#let bnu-chapter-at(loc) = {
  let hs = query(bnu-level1.before(loc))
  if hs.len() > 0 { hs.len() } else { 1 }
}
#let bnu-chapter-start(loc) = {
  let hs = query(bnu-level1.before(loc))
  if hs.len() > 0 { hs.last().location() } else { none }
}
#let bnu-index(ctr, start, n) = {
  let base = if start == none { 0 } else { ctr.at(start).at(0, default: 0) }
  let idx = n - base
  if idx > 0 { idx } else { n }
}
#let bnu-fig-numbering(ctr) = n => context {
  let loc = here()
  numbering("1.1", bnu-chapter-at(loc), bnu-index(ctr, bnu-chapter-start(loc), n))
}

// -----------------------------------------------------------------------------
// 6. 盒子（scholia frame-it knot-style：左侧 2.2pt 色条 + 浅色底 + 自动编号）
//    用 figure(kind: "bnu-box") 实现，编号 / @引用 均为 Typst 原生。
// -----------------------------------------------------------------------------
// 注意：figure 本身不能包 context，否则 <label> 会失效（cannot reference context）；
// 只在 caption 的标题文字内部读 state，标签仍挂在 figure 外层。
#let bnu-box(supplement: [定理], title: none, body) = {
  figure(
    body,
    kind: "bnu-box",
    supplement: supplement,
    numbering: bnu-fig-numbering(counter(figure.where(kind: "bnu-box"))),
    // scholia knot-style：标题文字为 strong 字体 + 斜体 + ink 墨色，
    // 与「定理 2.1」标注（加粗 + 主题色）区分开；西文 TNR / 中文黑体。
    caption: if title == none { [] } else {
      context {
        let p = bnu-pal-state.get()
        let f = bnu-fonts-state.get()
        text(
          font: f.box-title,
          style: "italic",
          weight: "regular",
          fill: p.ink,
          title,
        )
      }
    },
  )
}
#let thmbox(title: none, body)     = bnu-box(supplement: [定理], title: title, body)
#let lemma(title: none, body)      = bnu-box(supplement: [引理], title: title, body)
#let defbox(title: none, body)     = bnu-box(supplement: [定义], title: title, body)
#let egbox(title: none, body)      = bnu-box(supplement: [例], title: title, body)
#let notebox(title: none, body)    = bnu-box(supplement: [注意], title: title, body)
#let extension(title: none, body)  = bnu-box(supplement: [拓展], title: title, body)
#let summarybox(title: none, body) = bnu-box(supplement: [总结], title: title, body)

// academic-conf-pre 原有的 tblock（标题条 + 渐变细线 + 内容框），随主题配色
#let tblock(title: none, body) = context {
  let p = bnu-pal-state.get()
  let f = bnu-fonts-state.get()
  grid(
    columns: 1,
    row-gutter: 0pt,
    block(
      fill: p.primary-dark,
      width: 100%,
      radius: (top: 0.4em),
      inset: (top: 0.35em, bottom: 0.3em, x: 0.5em),
      text(font: f.heading, fill: p.on-primary, weight: "bold", title),
    ),
    rect(
      fill: gradient.linear(p.primary-dark, p.primary-soft, angle: 90deg),
      width: 100%,
      height: 4pt,
    ),
    block(
      fill: p.primary-soft,
      width: 100%,
      radius: (bottom: 0.4em),
      inset: (top: 0.35em, rest: 0.5em),
      body,
    ),
  )
}

// scholia fillin（填空下划线）
#let fillin(width: 2.2cm) = context {
  let p = bnu-pal-state.get()
  box(
    width: width,
    height: 0.9em,
    stroke: (bottom: 0.6pt + p.ink),
  )
}

// -----------------------------------------------------------------------------
// 7. 全局格式规则（注入 touying 的 init；对应 scholia 的 scholia() 主函数）
// -----------------------------------------------------------------------------
#let bnu-init = (self: none, body) => {
  // 当前主题的调色板：由 bnu-theme() 存入 self.store；同时同步全局 state，
  // 供拿不到 self 的纯函数（盒子 / tblock / fillin / 徽标组）读取。
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  bnu-pal-state.update(p)
  bnu-fonts-state.update(f)
  // --- 字号、字体、段落 ---
  set text(
    font: (..f.body, ..f.cjk),
    size: bnu-sizes.body,
    fill: p.ink,
    lang: "zh",
  )
  set par(justify: true, leading: 0.72em, spacing: 0.95em)
  set block(spacing: 0.8em)
  show math.equation: set text(font: f.math)
  show raw: set text(font: f.mono)

  // --- 粗体 / 斜体：scholia 的 show 规则 ---
  // scholia: show strong: content => text(content, font: strong-font, fill: p.strong)
  //          show emph:   it => text(it.body, font: emph-font, style: "italic")
  // 传整个 strong 元素（而非 body）以保留其自身的粗体语义
  // 颜色按用户要求改为主题蓝（bnu-strong = bnu-blue），scholia 原为深蓝 #052557
  show strong: it => text(font: f.strong-font, fill: p.strong, it)
  // 强调（斜体）按用户要求改用主题蓝 bnu-blue（#005093）；scholia 原本不设色、继承墨色。
  // 盒子标题是直接的 text(style: "italic", fill: bnu-ink)，不是 emph 元素，故不受此规则影响。
  show emph: it => text(font: f.emph-font, style: "italic", fill: p.primary, it.body)

  // --- 下划线：scholia 原值 ---
  set underline(evade: false, stroke: 0.04em + p.underline)

  // --- 标题字号层级（scholia 16 / 13 / 12pt 放大版）---
  show heading.where(level: 1): set text(
    font: f.heading, size: bnu-sizes.h1, weight: "bold", fill: p.primary,
  )
  show heading.where(level: 2): set text(
    font: f.heading, size: bnu-sizes.h2, weight: "bold", fill: p.primary,
  )
  show heading.where(level: 3): set text(
    font: f.heading, size: bnu-sizes.h3, weight: "bold", fill: p.def,
  )

  // --- 列表 / 枚举：scholia default-config ---
  set enum(
    indent: bnu-config.indent,
    full: true,
    numbering: (..n) => {
      n = n.pos()
      let level = n.len()
      let number = bnu-config.enum-numbering.at(level - 1, default: "1.")
      numbering(number, ..n.slice(level - 1))
    },
  )
  set list(indent: bnu-config.indent, marker: bnu-config.list-marker)

  // --- 图表题注（图注 / 表注放大）---
  show figure.caption: set text(font: f.caption-font, size: bnu-sizes.caption)
  show footnote.entry: set text(size: bnu-sizes.footnote)
  set figure.caption(separator: [#h(0.4em)])
  set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: "image"): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "table"): set figure.caption(position: top)
  // codly 代码块（figure kind: raw）题注在下，与图一致；不额外改编号，
  // 行引用 @lab:3 交由 codly 自己的 referencer 处理，避免被 show ref 截断
  show figure.where(kind: raw): set figure.caption(position: bottom)

  // --- 三线表 ---
  show table: set text(font: f.body)
  // 三线表的横线颜色随主题（dark 下用浅墨色，深底上才看得见）
  show table: bnu-three-line-table.with(config: (
    ..bnu-config,
    table-stroke: 0.08em + p.ink,
    table-header-stroke: 0.05em + p.ink,
  ))

  // --- 自动编号：公式 / 图 / 表（scholia 原逻辑）---
  set math.equation(
    supplement: [式],
    numbering: n => context {
      let loc = here()
      numbering(
        bnu-eq-lparen + "1.1" + bnu-eq-rparen,
        bnu-chapter-at(loc),
        bnu-index(counter(math.equation), bnu-chapter-start(loc), n),
      )
    },
  )
  show figure.where(kind: table): set figure(numbering: bnu-fig-numbering(counter(figure.where(kind: table))))
  show figure.where(kind: "table"): set figure(numbering: bnu-fig-numbering(counter(figure.where(kind: "table"))))
  show figure.where(kind: image): set figure(numbering: bnu-fig-numbering(counter(figure.where(kind: image))))
  show figure.where(kind: "image"): set figure(numbering: bnu-fig-numbering(counter(figure.where(kind: "image"))))
  // 代码块题注同样按「部分.序」编号（代码 3.1），与图 / 表保持一致；
  // codly 内部行使用 kind: "__codly-raw-line"，不受此规则影响
  show figure.where(kind: raw): set figure(numbering: bnu-fig-numbering(counter(figure.where(kind: raw))))

  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: "table"): set figure(supplement: [表])
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: "image"): set figure(supplement: [图])

  // 无标签的块公式不编号（scholia 原写法）
  show math.equation: it => {
    set block(breakable: true)
    if it.block and not it.has("label") [
      #counter(math.equation).update(v => v - 1)
      #math.equation(it.body, block: true, numbering: none)#label("_")
    ] else {
      it
    }
  }

  // --- 引用显示格式：式（1.1）/ 图1.1 / 表1.1 / 定理1.1 ---
  show ref: it => {
    let el = it.element
    let is-tab = el != none and el.func() == figure and (el.kind == table or el.kind == "table")
    let is-img = el != none and el.func() == figure and (el.kind == image or el.kind == "image")
    let is-box = el != none and el.func() == figure and el.kind == "bnu-box"
    if el == none {
      it
    } else if el.func() == math.equation {
      let loc = el.location()
      let eq-ctr = counter(math.equation)
      context [式#numbering(
        bnu-eq-lparen + "1.1" + bnu-eq-rparen,
        bnu-chapter-at(loc),
        bnu-index(eq-ctr, bnu-chapter-start(loc), eq-ctr.at(loc).at(0, default: 1)),
      )]
    } else if is-tab or is-img {
      let loc = el.location()
      let ctr = if is-tab {
        if el.kind == "table" { counter(figure.where(kind: "table")) } else { counter(figure.where(kind: table)) }
      } else if el.kind == "image" {
        counter(figure.where(kind: "image"))
      } else {
        counter(figure.where(kind: image))
      }
      let name = if is-tab { [表] } else { [图] }
      context [#name#numbering(
        "1.1",
        bnu-chapter-at(loc),
        bnu-index(ctr, bnu-chapter-start(loc), ctr.at(loc).at(0, default: 1)),
      )]
    } else if is-box {
      let loc = el.location()
      let ctr = counter(figure.where(kind: "bnu-box"))
      context [#el.supplement#numbering(
        "1.1",
        bnu-chapter-at(loc),
        bnu-index(ctr, bnu-chapter-start(loc), ctr.at(loc).at(0, default: 1)),
      )]
    } else {
      it
    }
  }

  // --- 盒子渲染（scholia knot-style）---
  show figure.where(kind: "bnu-box"): set figure(gap: 0.55em)
  show figure.where(kind: "bnu-box"): it => {
    let f = bnu-fonts-state.get()
    let sup = if it.supplement.has("text") { it.supplement.text } else { "" }
    let a = if sup in ("定义", "公理", "假设", "符号") { p.def }
            else if sup == "例" { p.eg }
            else if sup == "注意" { p.attention }
            else if sup == "拓展" { p.ex }
            else if sup == "总结" { p.su }
            else { p.thm }
    set align(left)
    // 内容字体：scholia 对 figure 统一 set text(caption-font) → 西文 TNR / 中文楷体
    set text(font: f.caption-font)
    block(
      width: 100%,
      breakable: true,
      fill: bnu-tint(a, strength: p.box-tint-strength, base: p.tint-base),
      stroke: (left: 3.8pt + a), // 左侧色条加宽，适配幻灯片的大页面
      inset: (left: 15pt, right: 11pt, top: 7pt, bottom: 8pt),
      above: 0.55em,
      below: 0.55em,
    )[
      // 标注「定理 2.1」：scholia 的 heading 字体 + 加粗 + 主题色
      // 这里按用户要求西文 TNR / 中文黑体，并放大到 22.8pt
      #show figure.caption: set text(
        font: f.box-title,
        size: bnu-sizes.box-caption,
        weight: "bold",
        fill: a,
      )
      #it
    ]
  }

  body
}

// -----------------------------------------------------------------------------
// 8. 导航条 / 页眉 / 页脚（academic-conf-pre 版式 + 北师大 logo）
// -----------------------------------------------------------------------------
#let bnu-nav(self) = context {
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  let sections = query(bnu-level1)
  // 按「页」判断当前章：header 位于页面顶端，用 before(here()) 会永远取不到正文标题
  let cur = sections.filter(s => s.location().page() <= here().page()).len() - 1
  set text(font: f.heading, size: 0.55em, weight: "bold")
  for (i, s) in sections.enumerate() {
    set text(fill: if i == cur { p.on-primary } else { p.nav-fg })
    box(inset: (x: 0.6em, y: 0.2em))[#link(s.location(), s.body)<touying-link>]
  }
}

#let slide(
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  title: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  let header(self) = {
    set align(top)
    let progress = self.store.at("progress-bar", default: true)
    let faculty = self.store.at("faculty-logo", default: true)
    grid(
      rows: (auto, auto, auto),
      row-gutter: 0pt,
      // 进度条
      if progress {
        components.progress-bar(height: 2pt, p.primary, p.primary-light)
      } else {
        block(height: 2pt, width: 100%)
      },
      // 导航条（左：章节链接；带院徽模式时右侧为白色学部横标）
      {
        let nav-left = rect(
          width: 100%,
          height: 100%,
          fill: p.navy,
          stroke: none,
          inset: (left: 0.5em),
          align(horizon, bnu-nav(self)),
        )
        let nav-right = rect(
          height: 100%,
          fill: p.navy,
          stroke: none,
          inset: (left: 0.3em, right: 0.8em),
          align(horizon, image(bnu-img-faculty-white, height: 1.25em)),
        )
        let nav-cells = if faculty { (nav-left, nav-right) } else { (nav-left,) }
        grid(
          columns: if faculty { (1fr, auto) } else { (1fr,) },
          rows: 1.7em,
          ..nav-cells,
        )
      },
      // 标题条（渐变）
      block(
        width: 100%,
        height: 1.8em,
        fill: gradient.linear(p.primary, p.primary-dark),
        place(
          left + horizon,
          dx: 1.5em,
          text(
            font: f.heading,
            fill: p.on-primary,
            weight: "bold",
            size: 1.25em,
            if title != auto { title } else { utils.display-current-heading(level: 2, numbered: false) },
          ),
        ),
      ),
    )
  }
  let footer(self) = {
    set text(size: bnu-sizes.footer)
    set align(center + horizon)
    let cell(it) = components.cell(
      fill: p.primary-dark,
      inset: 2pt,
      align(horizon, text(fill: p.on-primary, it)),
    )
    grid(
      columns: self.store.footer-columns,
      rows: 1.5em,
      cell(utils.call-or-display(self, self.store.footer-a)),
      cell(utils.call-or-display(self, self.store.footer-b)),
      cell(utils.call-or-display(self, self.store.footer-c)),
      cell(utils.call-or-display(self, self.store.footer-d)),
    )
  }
  let self = utils.merge-dicts(self, config-page(header: header, footer: footer))
  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: setting,
    composer: composer,
    ..bodies,
  )
})

// -----------------------------------------------------------------------------
// 9. 封面 / 目录 / 章节页 / 结束页
// -----------------------------------------------------------------------------
#let title-slide(config: (:), ..args) = touying-slide-wrapper(self => {
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  let info = self.info + args.named()
  info.authors = {
    let authors = if "authors" in info { info.authors } else { info.author }
    if type(authors) == array { authors } else { (authors,) }
  }
  let faculty = self.store.at("faculty-logo", default: true)
  let content = {
    block(
      width: 100%,
      height: bnu-band-height, // 与目录蓝带同高：目录原来的 2.2em 尺寸
      fill: p.band,
      inset: (x: 2.2em),
      {
        // 蓝带变矮后，两枚横标随之缩小并在带内垂直居中（上下留白对称）
        let brand-left = image(bnu-img-signature-white, height: 1.5em)
        let brand-right = image(bnu-img-faculty-white, height: 1.28em)
        let brands = if faculty { (brand-left, brand-right) } else { (brand-left,) }
        grid(
          columns: if faculty { (1fr, auto) } else { (1fr,) },
          rows: bnu-band-height,
          align: horizon,
          ..brands,
        )
      },
    )
    v(0.7fr) // 标题贴近页眉，不留过多空白
    align(center)[
      #block(width: 88%)[
        #text(font: f.heading, size: 1.6em, weight: "bold", fill: p.primary, info.title)
        #if info.subtitle != none {
          parbreak()
          text(font: f.heading, size: 1.05em, fill: p.muted, info.subtitle)
        }
        #v(0.45em)
        #line(length: 32%, stroke: 1pt + p.primary)
        #v(0.9em)
        #grid(
          columns: (1fr,) * calc.min(info.authors.len(), 3),
          column-gutter: 1em,
          row-gutter: 0.6em,
          ..info.authors.map(a => text(font: f.body, size: 0.95em, a)),
        )
        #if info.institution != none {
          parbreak()
          text(font: f.body, size: 0.72em, fill: p.muted, info.institution)
        }
        #if info.date != none {
          parbreak()
          text(font: f.body, size: 0.85em, utils.display-info-date(self))
        }
      ]
    ]
    v(1fr)
    // 封面：校徽与院徽并排，统一落款右下角贴边
    bnu-logo-corner(faculty: faculty, size: 2.1cm, dx: -0.9em, dy: -0.25em)
  }
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config,
      config-page(header: none, footer: none, background: none, margin: 0em),
    ),
    content,
  )
})

#let outline-slide(config: (:), title: [目录]) = touying-slide-wrapper(self => {
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  let faculty = self.store.at("faculty-logo", default: true)
  let content = {
    block(
      width: 100%,
      height: bnu-band-height, // 目录原来的 2.2em 尺寸，与封面共用常量
      fill: p.band,
      inset: (x: 2.5em),
      align(horizon, text(font: f.heading, size: 1.2em, weight: "bold", fill: p.on-primary, title)),
    )
    v(1fr)
    // 目录列表：左对齐（起点与正文左边距 2.5em 一致）+ 垂直居中；不做水平居中
    pad(x: 2.5em)[
      #context {
        let sections = query(bnu-level1)
        for (i, s) in sections.enumerate() {
          block(spacing: 1em)[
            #text(font: f.heading, size: 1.05em, weight: "bold", fill: p.primary)[第 #numbering("1", i + 1) 部分]
            #h(0.8em)
            #text(font: f.heading, weight: "bold", link(s.location(), s.body))
          ]
        }
      }
    ]
    v(1fr)
    // 校徽 + 院徽统一落款右下角贴边
    bnu-logo-corner(faculty: faculty, size: 2.1cm, dx: -0.9em, dy: -0.25em)
  }
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config,
      config-page(header: none, footer: none, background: none, margin: 0em),
    ),
    content,
  )
})

#let new-section-slide(config: (:), level: 1, numbered: true, body) = touying-slide-wrapper(self => {
  // 注意：touying 0.6.1 传给本函数的 `body` 是章节页正文，不是章节标题；
  // 章节标题需要从当前页的一级标题查询得到（与 university 主题一致）。
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  let faculty = self.store.at("faculty-logo", default: true)
  let content = {
    set align(horizon)
    context {
      let hs = query(bnu-level1).filter(s => s.location().page() <= here().page())
      let n = if hs.len() > 0 { hs.len() } else { 1 }
      let sec-title = if hs.len() > 0 { hs.last().body } else { none }
      block(width: 100%)[
        #text(font: f.heading, size: 1.45em, weight: "bold", fill: p.primary)[第 #numbering("1", n) 部分]
        #linebreak()
        #text(font: f.heading, size: 1.6em, weight: "bold", fill: p.ink, sec-title)
        #v(0.35em)
        #line(length: 62%, stroke: 1.2pt + p.primary)
      ]
    }
    // 章节首页：统一落款右下角贴边
    bnu-logo-corner(faculty: faculty, size: 2.1cm, dx: 1.8em, dy: 0.35em)
  }
  touying-slide(
    self: self,
    config: utils.merge-dicts(config, config-page(background: none)),
    content,
  )
})

#let ending-slide(config: (:), title: [谢谢聆听], ..args) = touying-slide-wrapper(self => {
  let p = self.store.at("bnu-palette", default: bnu-themes.blue)
  let f = self.store.at("bnu-fonts", default: bnu-fonts-system)
  let body = args.pos().at(0, default: none)
  let faculty = self.store.at("faculty-logo", default: true)
  let content = {
    set align(center + horizon)
    set text(fill: p.on-primary)
    block(
      fill: p.primary-dark,
      inset: (x: 3em, y: 0.7em),
      radius: 0.4em,
      text(font: f.heading, size: 1.5em, weight: "bold", title),
    )
    v(1em)
    if body != none { body }
    // 结束页：反白的校徽与院徽统一落款右下角
    bnu-logo-corner(faculty: faculty, white: true, size: 2.1cm, dx: 1.5em, dy: 1.5em)
  }
  touying-slide(
    self: self,
    config: utils.merge-dicts(
      config,
      config-page(fill: p.ending-bg, header: none, footer: none, background: none, margin: 2em),
    ),
    content,
  )
})

// -----------------------------------------------------------------------------
// 10. 主题入口
// -----------------------------------------------------------------------------
#let bnu-theme(
  theme: "blue",             // "blue"（默认） / "wine" / "green" / "dark"
  font-profile: "system",    // "system"（Windows 字体） / "noto"（跨平台字体）
  aspect-ratio: "16-9",
  progress-bar: true,
  faculty-logo: true,        // 是否有地理科学学部院徽（两个模式的唯一区别）
  show-faculty-logo: auto,   // 旧参数名，传入时覆盖 faculty-logo
  footer-columns: (25%, 22%, 1fr, 5em),
  footer-a: self => self.info.author,
  footer-b: self => utils.display-info-date(self),
  footer-c: self => if self.info.short-title == auto { self.info.title } else { self.info.short-title },
  footer-d: self => {
    h(1fr)
    context utils.slide-counter.display()
    h(0.2em)
    [/]
    h(0.2em)
    context utils.last-slide-number
    h(1fr)
  },
  ..args,
  body,
) = {
  let faculty = if show-faculty-logo != auto { show-faculty-logo } else { faculty-logo }
  // 解析调色板：未知名称回退到默认的蓝色主题
  let p = bnu-themes.at(theme, default: bnu-themes.blue)
  let fonts = if font-profile == "noto" { bnu-fonts-noto } else { bnu-fonts-system }

  // --- 内置 codly：整份文档自动获得代码块渲染，无需在 main.typ 再写 import / show ---
  // 顺序不能反：codly-init 必须是外层 show（包住 touying-slides），否则 touying 的
  // split-content-into-slides 会先把 raw 拆散，codly 就抓不到完整代码块。
  show: codly-init.with()
  codly(
    languages: codly-languages,     // 91 种语言的名称 / 配色 / 图标
    default-color: p.primary,        // 未知语言或高亮默认色随主题
    fill: p.surface,                 // 代码块底色（dark 下为深色）
    zebra-fill: p.zebra,             // 斑马纹随主题
    stroke: 0.6pt + p.hairline,
    radius: 3pt,
    breakable: false,               // 幻灯片内代码块不跨页
  )

  show: touying-slides.with(
    config-page(
      paper: "presentation-" + aspect-ratio,
      fill: p.bg,                    // 页面底色：dark 主题为深色
      header-ascent: 0em,
      footer-descent: 0em,
      margin: (top: 4.2em, bottom: 0.8em, x: 2.5em),
      background: {
        // 水印缩小贴角，整体上移；素材颜色随主题（dark 用深色暗纹）
        place(
          bottom + right,
          dx: -0.7em,
          dy: -1.8em,
          image(p.watermark, width: 16%),
        )
      },
    ),
    config-common(
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
      slide-level: 2,
      show-strong-with-alert: false,
      datetime-format: "[year]年[month]月[day]日",
    ),
    config-methods(
      init: bnu-init,
      alert: utils.alert-with-primary-color,
    ),
    config-colors(
      primary: p.primary,
      primary-dark: p.primary-dark,
      secondary: p.accent,
      tertiary: p.primary-light,
      neutral-lightest: p.surface,
      neutral-darkest: p.navy,
    ),
    config-store(
      bnu-palette: p,               // 供所有能拿到 self 的页面函数读取
      bnu-fonts: fonts,
      progress-bar: progress-bar,
      faculty-logo: faculty,
      footer-columns: footer-columns,
      footer-a: footer-a,
      footer-b: footer-b,
      footer-c: footer-c,
      footer-d: footer-d,
    ),
    ..args,
  )
  // 同步全局 state：供 thmbox / tblock / fillin / 徽标组等拿不到 self 的纯函数读取
  bnu-pal-state.update(p)
  bnu-fonts-state.update(fonts)
  body
}

// -----------------------------------------------------------------------------
// 11. 两个内置模式（区别仅在于是否出现地理科学学部院徽）
//     模式 A  bnu-theme-faculty ：校徽 + 院徽
//             封面 / 目录 / 章节首页 / 结束页均为「校徽与院徽并排」且统一落款右下角，
//             导航条右侧显示白色学部横标。
//     模式 B  bnu-theme-bnu     ：仅校徽
//             上述位置只显示北京师范大学校徽，不出现任何学部院徽 / 横标。
//     也可直接用统一入口：#show: bnu-theme.with(faculty-logo: false, ...)
// -----------------------------------------------------------------------------
#let bnu-theme-faculty = bnu-theme.with(faculty-logo: true)
#let bnu-theme-bnu     = bnu-theme.with(faculty-logo: false)

// -----------------------------------------------------------------------------
// 12. 四套配色主题快捷入口（等价于 #show: bnu-theme.with(theme: "...")）
//     blue 为默认；dark 是完整暗色模式（深底 + 浅字 + 反白徽标 + 深色水印）。
//     若要与「仅校徽」模式组合，用统一入口：
//       #show: bnu-theme.with(theme: "dark", faculty-logo: false, ...)
// -----------------------------------------------------------------------------
#let bnu-theme-blue  = bnu-theme.with(theme: "blue")
#let bnu-theme-wine  = bnu-theme.with(theme: "wine")
#let bnu-theme-green = bnu-theme.with(theme: "green")
#let bnu-theme-dark  = bnu-theme.with(theme: "dark")
