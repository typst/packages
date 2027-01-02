// SPDX-License-Identifier: MIT
// ===== 昆曲剧本对话 + jpFun 简谱可复用排版模板 =====
// 用法：剧目文件里写 #import "script-dialogue.typ": *，再调用
//   #show: script-setup，再调用 #script-title(剧名, 版本, 日期)、
//   #say、#say-both、#cont、#line、#aria、#py、#perc。
// 同目录需有 jpfun.typ 与 vendor/jpfun.min.js；直接用系统字体编译即可。
// 字体说明：系统里的 NotoSerifSC-VF.ttf 是可变字体（wght 200-900，默认 200）。
//   Typst 0.15 会把下面的 weight: "medium" 自动映射到 wght=500 轴，
//   字形就是 Medium。PDF 里嵌入字体名仍显示 NotoSerifSC-ExtraLight，
//   那只是默认实例的名字，不代表实际字重，不要据此判断字变细了。
// 效果：角色名固定在左列，台词固定在右列；2 字角色名中间补全角空格、
//       3 字名自然对齐、4 字及以上横向缩紧；台词换行与台词列左缘对齐。
// 附加：
//   - 六角括号内的锣鼓点（大/令/台/衣/扎）自动标红，其他舞台说明仍为黑色
//   - #py[字][拼音] 把汉语拼音排在汉字正上方，不撑开行距
//   - #say-both(([杜丽娘], [春香]))[是。] 双人同念：角色名上下排列，台词在两者中间
//   - #aria(...) 插入 jpFun 唱段，与台词列左对齐，不占整页

// ---- 页面参数（改这两个值会同步更新唱段可用宽度）----
#let page-width = 21cm
#let page-margin-x = 2.5cm
#let body-leading = 2.1em         // 正文统一行距（par / block / 双人同念上下距共用）

// 全局样式：剧目文件里写 #show: script-setup 套用。
// 正文用 Noto Serif SC 的 Medium 字重。
// 注意：字重要靠 weight 参数选，不能把 "Medium" 拼进字体名。
// Typst 会自动裁剪字体家族名里的 Medium/Bold 等样式后缀并归入同一家族，
// 因此 "Noto Serif SC Medium" 不是有效的家族名（会报 unknown font family）。
// 每行台词是独立段落，行距由 spacing 决定；leading 只管段内换行。
// 参考《春香闹学-陶然曲社》的行距约 31pt，这里 2.1em ≈ 31pt。
// par 与 block 取相同间距，使 say / cont / line 的行距完全一致；
// 谱面 pad 也是 block，因此谱行间距同步放大到约 81pt（旧 jpfun 约 80pt）。
#let script-setup(body) = {
  set page(paper: "a4", margin: (x: page-margin-x, y: 2.5cm), numbering: "1")
  set text(font: "Noto Serif SC", weight: "medium", size: 11pt, lang: "zh")
  set par(leading: body-leading, spacing: body-leading, justify: false)
  set block(spacing: body-leading)
  body
}

// 唱段排版（同目录需有 jpfun.typ 与 vendor/jpfun.min.js）
#import "jpfun.typ": jianpu

// ---- 可调参数 ----
#let name-width = 3em           // 角色名列宽度（以 3 个汉字为准）
#let gap = 0.8em                // 角色名与台词之间的空隙
#let col = name-width + gap     // 台词列起始位置（= 悬挂缩进量）
#let role-font = "Noto Sans SC" // 角色名字体
#let role-weight = "regular"    // 角色名字重（正文的 medium 不会串到角色名）
#let role-bold = false          // 角色名是否加粗（为 true 时改用 bold 字重）
#let shrink-mode = "width"      // 超长名处理："width" 横向缩紧 | "size" 等比缩小字号
#let perc-color = rgb("#c0392b")// 锣鼓点颜色
#let py-size = 0.62em           // 拼音字号
#let py-lift = -0.72em          // 拼音相对汉字顶部的上移量（负值向上）
#let py-font = "Palatino Linotype" // 拼音衬线字体
#let py-color = rgb("#1a56a8")   // 拼音颜色（蓝色）
#let both-above = body-leading  // 双人同念块与上一行的距离（与正文行距一致）
#let both-below = body-leading  // 双人同念块与下一行的距离（与正文行距一致）
#let both-role-gap = 0.6em      // 两个角色名之间的间距（基线距约 14.6pt，上下紧排）

// 锣鼓经用字：凡六角括号内只含这些字与空格者判定为锣鼓点
#let perc-chars = ("大", "令", "台", "衣", "扎")

#let is-percussion(inner) = {
  let has = false
  for c in inner.codepoints() {
    if c in perc-chars { has = true }
    else if c == " " or c == "\u{3000}" { }
    else { return false }
  }
  has
}

// 单个锣鼓点：#perc[〔大大大大 台〕]
#let perc(s) = text(fill: perc-color)[#s]

// 把一段纯字符串台词里的六角括号锣鼓点自动标红（其余文字不变）
// 若传入的是 markup content，则用 #perc[...] 显式包裹（见转换脚本）
#let script-text(s) = {
  if type(s) == content { return s }
  // Typst 0.15 的 position / slice 都按 UTF-8 字节索引，六角括号各占 3 字节
  let lb = "〔".len()
  let rb = "〕".len()
  let out = []
  let rest = s
  while true {
    let a = rest.position("〔")
    if a == none { out += rest; break }
    let tail = rest.slice(a + lb)
    let rel = tail.position("〕")
    if rel == none { out += rest; break }
    let b = a + lb + rel
    out += rest.slice(0, a)
    let inner = rest.slice(a + lb, b)
    let group = rest.slice(a, b + rb)
    out += if is-percussion(inner) { perc(group) } else { group }
    rest = rest.slice(b + rb)
  }
  out
}

// 汉语拼音排在汉字正上方：#py[绰][chuò]
#let py(char, reading) = box(
  place(top + center, dy: py-lift, text(size: py-size, font: py-font, fill: py-color)[#reading]) + [#char]
)

// Typst 会把含全角空格的角色名拆成 sequence([春], [　香])，
// 需递归拼回纯文本；直接读 .text 会报 "sequence does not have field text"。
#let plain-text(c) = {
  if type(c) == str { return c }
  if type(c) != content { return "" }
  if c.func() == text { return c.text }
  let f = c.fields()
  if "children" in f { return f.children.map(plain-text).join() }
  if "body" in f { return plain-text(f.body) }
  ""
}

// 2 字角色名中间补一个全角空格，使其左右两端与 3 字名齐；1 字名右侧补两个
#let expand-name(name) = {
  let s = plain-text(name).trim()
  let cps = s.codepoints()
  if cps.len() == 2 {
    cps.at(0) + "\u{3000}" + cps.at(1)
  } else if cps.len() == 1 {
    cps.at(0) + "\u{3000}\u{3000}"
  } else {
    s
  }
}

// 将角色名排进固定宽度的左列；超出 name-width 时自动缩紧
// 字体样式直接编进 styled，保证 measure 测量的就是角色名实际用的字体
#let format-name(name) = {
  let styled = text(
    font: role-font,
    weight: if role-bold { "bold" } else { role-weight },
  )[#expand-name(name)]
  context {
    // measure 返回绝对长度（pt），先用同样样式量出 name-width 的绝对宽度再比较
    let avail = measure(box(width: name-width)).width
    let natural = measure(styled).width
    if natural > avail {
      let ratio = avail / natural
      if shrink-mode == "size" {
        text(size: 1em * ratio)[#styled]
      } else {
        scale(x: ratio * 100%, origin: left + horizon, reflow: true)[#styled]
      }
    } else {
      styled
    }
  }
}

// 一行对话：#say[角色名][台词]
// 首行由 box 占去 col 宽，续行由 hanging-indent 缩进 col，两者严格对齐
#let say(name, body) = par(hanging-indent: col)[
  #box(width: col)[#format-name(name)]#script-text(body)
]

// 双人同念：#say-both(([杜丽娘], [春香]))[是。]
// 左列上下排两个角色名，台词在右列相对两角色名垂直居中。
#let say-both(names, body) = block(above: both-above, below: both-below)[
  #grid(
    columns: (col, 1fr),
    inset: 0pt,
    align: (left, left + horizon),
    stack(dir: ttb, spacing: both-role-gap,
      format-name(names.at(0)),
      format-name(names.at(1))),
    [#script-text(body)],
  )
]

// 同一角色台词的续段或独立舞台说明（不带角色名，整段缩进到台词列）
#let cont(body, extra: 0em) = pad(left: col + extra)[#script-text(body)]
#let cont-extra(extra, body) = cont(body, extra: extra)

// 顶格整行（如人物表、标题行）
#let line(body) = [#script-text(body)]

// 插入唱段：谱面左边缘与台词列左对齐，不占整页宽度。
// 用法：先写 #say[角色名][（唱）]，再写 #aria(read("xxx.jpf"))
// width 是 jpFun 的 SVG 画布宽度（px），调小等于谱面整体放大。
// key 用于给拆分的唱段片段补上调号（如 "D4"）。
#let score-pad-x = 135          // SVG 左右各扩出的像素，用于容纳超长夹白
#let score-pad-top = 18         // SVG 上方扩出的像素，用于容纳靠上的夹白
#let score-w = page-width - 2 * page-margin-x - col // 正文宽减去台词列缩进，即谱面原始显示宽
#let aria(source, width: 795, fill-ratio: 1, key: none) = {
  // 支持直接传字符串或 ```...``` raw 块；raw 须取 .text 才是纯文本
  let body = if type(source) == str { source } else { source.text }
  let src = if key == none { body } else { "@1(" + key + ")\n" + body }
  let shift = score-w * score-pad-x / width
  let lift = score-w * score-pad-top / width
  pad(left: col - shift, top: -lift)[
    #jianpu(src, width: width, fill-ratio: fill-ratio, pad-x: score-pad-x,
            pad-top: score-pad-top,
            image-width: score-w * (width + 2 * score-pad-x) / width)
  ]
}

// 剧名与版本署名：#script-title("春香闹学", "北京陶然曲社岳芃晖老师版", "20261226")
#let script-title(title, author, date) = {
  align(center)[#text(size: 20pt, weight: "semibold")[#title]]
  grid(
    columns: (1fr, 1fr), inset: 0pt, align: (left, right),
    text(size: 9pt, font: "Noto Serif SC", weight: "regular")[#author],
    text(size: 9pt, font: "Noto Serif SC", weight: "regular")[#date],
  )
}

