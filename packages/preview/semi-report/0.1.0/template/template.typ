#import "@preview/semi-report:0.1.0": *

#let font = (
  main: "Times New Roman",
  mono: "Maple Mono Normal NF",
  cjk-serif: "Noto Serif SC",
  cjk-sans: "Noto Sans SC",
)

#show: report.with(
  size: 12pt,
  title: "课程实验报告",
  author: "张三",
  date: auto,
  first-line-indent: auto,
  // media: "screen",
  // subject: "",
  // font: font,
  // show-cover: true,
  // show-outline: true,
)

// #set heading(numbering: numbly("{1}", "{1}.{1}", "{1}.{1}.{1}", "{1}.{1}.{1}.{1}"))

= 标题

正文。
