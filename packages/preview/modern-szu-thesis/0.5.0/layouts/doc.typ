// 文稿设置，可以进行一些像页面边距这类的全局设置
#let doc(
  // documentclass 传入参数
  info: (:),
  // 其他参数
  fallback: true, // 字体缺失时使用 fallback，不显示豆腐块
  lang: "zh",
  margin: (x: 3.17cm, y: 2.54cm),
  it,
) = {
  // 1.  默认参数
  info = (
    (
      title: ("基于 Typst 的", "深圳大学学位论文"),
      author: "张三",
    )
      + info
  )

  // 2.  对参数进行处理
  // 2.1 如果是字符串，则使用换行符将标题分隔为列表
  if type(info.title) == str {
    info.title = info.title.split("\n")
  }

  // 3.  基本的样式设置
  set text(fallback: fallback, lang: lang, region: "cn", cjk-latin-spacing: none, overhang: false)
  set page(margin: margin)

  // 4.  PDF 元信息
  set document(title: (("",) + info.title).sum(), author: info.author)

  // 全角标点固定为 1em，避免 Typst 在两端对齐或行首/行尾时挤压标点。
  // 前置词连接符（U+2060）保留行首禁则，防止盒化后的标点被排到行首；
  // 盒内左对齐，避免居中文本中盒内标点产生额外位移。
  show regex("[，。．：；？！、】）》」』〕〉〗］｝]"): it => [\u{2060}#box(width: 1em, align(left, it))]

  it
}
