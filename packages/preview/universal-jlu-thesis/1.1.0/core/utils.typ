// 将 1–99 的整数转换为中文数字，用于章节编号。
#let chinese-number(n) = {
  assert(type(n) == int, message: "chinese-number expects an integer")
  if n <= 0 or n >= 100 {
    return str(n)
  }

  let digits = ("零", "一", "二", "三", "四", "五", "六", "七", "八", "九")
  if n < 10 {
    return digits.at(n)
  }

  let tens = calc.floor(n / 10)
  let ones = calc.rem(n, 10)
  let result = if tens == 1 { "十" } else { digits.at(tens) + "十" }
  if ones != 0 {
    result += digits.at(ones)
  }
  result
}

// 带编号的公式
#let formula(body, number) = {
  block(above: 1.5em, below: 0.2em, grid(
    columns: (1fr, auto), gutter: 0pt,
    align(center, body),
    align(bottom, number),
  ))
  par[#box()]
}

// 清除到偶数页
#let clear-double-page() = {
  pagebreak(to: "odd")
}

// 致谢页面
#let acknowledgements(content) = {
  page[
    #set par(leading: 1.2em)
    
    #align(center)[
      #text(size: 16pt, weight: "bold")[致#h(1em)谢]
    ]
    
    #v(0.5cm)
    
    #text(size: 12pt)[#content]
  ]
}
