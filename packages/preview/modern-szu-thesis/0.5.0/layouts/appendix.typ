#import "@preview/i-figured:0.2.4"
#import "../utils/custom-numbering.typ": (
  appendix-art-numbering, appendix-sci-numbering,
)
#import "../utils/text-config.typ": *
#import "../utils/style.typ": 字体, 字号

// 后记，重置 heading 计数器
#let appendix(
  doctype: "bachelor",
  spacing: auto,
  leading: auto,
  majortype: "sci",
  numbering: appendix-sci-numbering,
  // figure 计数（auto: 本科与正文连续编号，研究生使用 A-1）
  show-figure: auto,
  // equation 计数（auto: 本科与正文连续编号，研究生使用 (A-1)）
  show-equation: auto,
  // 重置计数
  reset-counter: true,
  it,
) = {
  if majortype == "art" {
    numbering = appendix-art-numbering
  } else if majortype == "sci" {
    numbering = appendix-sci-numbering
  } else {
    panic("This majortype has not yet been supported.")
  }

  if show-figure == auto {
    show-figure = if doctype == "bachelor" {
      i-figured.show-figure.with(level: 0, numbering: "1")
    } else {
      i-figured.show-figure.with(numbering: "A-1")
    }
  }
  if show-equation == auto {
    show-equation = if doctype == "bachelor" {
      i-figured.show-equation.with(
        level: 0,
        numbering: n => text(font: 字体.宋体, size: 字号.五号, "（" + str(n) + "）"),
      )
    } else {
      i-figured.show-equation.with(numbering: "(A-1)")
    }
  }

  set heading(numbering: numbering)
  //仅显示一级标题在目录中
  set heading(outlined: false)
  show heading.where(level: 1): set heading(outlined: true)
  if reset-counter {
    counter(heading).update(0)
  }
  if doctype == "bachelor" {
    spacing = bachelor-spacing
    leading = bachelor-leading
  } else if doctype == "master" or doctype == "doctor" {
    spacing = master-spacing
    leading = master-leading
  } else {
    panic("This doctype has not yet been supported.")
  }
  set par(spacing: spacing, leading: leading, first-line-indent: (
    amount: 2em,
    all: true,
  ))
  // 设置 figure 的编号
  show figure: show-figure
  // 设置 equation 的编号
  show math.equation.where(block: true): show-equation
  it
}
