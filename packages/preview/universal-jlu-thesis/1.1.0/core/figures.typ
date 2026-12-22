// 返回用于 `set figure(numbering: ...)` 的编号规格。
#let figure-numbering-setup(style: "chapter") = {
  if style == "global" {
    "1"
  } else if style == "chapter" {
    n => {
      let ch = counter(heading.where(level: 1)).get().first()
      numbering("1.1", ch, n)
    }
  } else if style == "chapter-dash" {
    n => {
      let ch = counter(heading.where(level: 1)).get().first()
      numbering("1-1", ch, n)
    }
  } else {
    panic("unsupported figure numbering style: " + repr(style))
  }
}
