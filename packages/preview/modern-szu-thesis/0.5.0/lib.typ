// 南京大学学位论文模板 modern-nju-thesis
// Author: https://github.com/OrangeX4
// Repo: https://github.com/nju-lug/modern-nju-thesis
// 深圳大学学位论文模板 modern-szu-thesis
// Author: https://github.com/yjdyamv
// Repo: https://github.com/yjdyamv/modern-szu-thesis
// 在线模板可能不会更新得很及时，如果需要最新版本，请关注 Repo

#import "layouts/doc.typ": doc
#import "layouts/preface.typ": preface
#import "layouts/mainmatter.typ": mainmatter
#import "layouts/appendix.typ": appendix
#import "pages/achievement.typ": achievement-page
#import "pages/fonts-display-page.typ": fonts-display-page
#import "pages/bachelor-cover.typ": bachelor-cover
#import "pages/graduate-cover.typ": graduate-cover
#import "pages/bachelor-decl-page.typ": bachelor-decl-page
#import "pages/graduate-decl-page.typ": graduate-decl-page
#import "pages/bachelor-abstract.typ": bachelor-abstract
#import "pages/graduate-abstract.typ": graduate-abstract
#import "pages/bachelor-abstract-en.typ": bachelor-abstract-en
#import "pages/graduate-abstract-en.typ": graduate-abstract-en
#import "pages/bachelor-outline-page.typ": bachelor-outline-page
#import "pages/graduate-outline-page.typ": graduate-outline-page
#import "pages/list-of-figures.typ": list-of-figures
#import "pages/list-of-tables.typ": list-of-tables
#import "pages/notation.typ": notation
#import "pages/acknowledgement.typ": acknowledgement
#import "pages/notes.typ": note, notes
#import "pages/review-forms.typ": academic-review-page, defense-resolution-page
#import "utils/custom-cuti.typ": *
#import "utils/bilingual-bibliography.typ": bilingual-bibliography
#import "utils/custom-numbering.typ": (
  bachelor-art-numbering, bachelor-sci-numbering, custom-numbering,
  master-art-numbering, master-sci-numbering,
)
#import "utils/custom-heading.typ": (
  active-heading, current-heading, heading-display,
)
#import "@preview/i-figured:0.2.4": show-equation, show-figure
#import "utils/style.typ": 字体, 字号

#let indent = h(2em)

// 使用函数闭包特性，通过 `documentclass` 函数类进行全局信息配置，然后暴露出拥有了全局配置的、具体的 `layouts` 和 `templates` 内部函数。
#let documentclass(
  doctype: "bachelor", // "bachelor" | "master" | "doctor" | "postdoc"，文档类型，默认为本科生 bachelor
  degree: "academic", // "academic" | "professional"，学位类型，默认为学术型 academic
  majortype: "sci", //"sci" | "art", 学科类别，默认为理工，可选为社科
  twoside: false, // 双面模式，会加入空白页，便于打印
  anonymous: false, // 盲审模式
  bibliography: none, // 原来的参考文献函数
  fonts: (:), // 字体，应传入「宋体」、「黑体」、「楷体」、「仿宋」、「等宽」
  info: (:),
) = {
  // 默认参数
  fonts = 字体 + fonts
  info = (
    (
      title: ("基于 Typst 的", "深圳大学学位论文"),
      title-en: "SZU Thesis Template for Typst",
      student-id: "1234567890",
      author: "张三",
      department: "某学院",
      major: "某专业",
      major-categories: "工学",
      supervisor: ("李四", "教授"),
      submit-date: datetime.today(),
      // 研究生信息
      clc: "O643.12",
      udc: "544.4",
      secret-level: "公开",
      school-code: "10590",
    )
      + info
  )

  (
    // 将传入参数再导出
    doctype: doctype,
    degree: degree,
    twoside: twoside,
    anonymous: anonymous,
    fonts: fonts,
    info: info,
    // 页面布局
    doc: (..args) => {
      doc(..args, info: info + args.named().at("info", default: (:)))
    },
    preface: (..args) => {
      preface(twoside: twoside, doctype: doctype, info: info, ..args)
    },
    mainmatter: (..args) => {
      mainmatter(
        majortype: majortype,
        doctype: doctype,
        twoside: twoside,
        info: info,
        ..args,
        fonts: fonts + args.named().at("fonts", default: (:)),
      )
    },
    appendix: (..args) => {
      appendix(majortype: majortype, doctype: doctype, ..args)
    },
    achievement: (..args) => {
      achievement-page(monographs: "", doctype: doctype, ..args)
    },
    // 字体展示页
    fonts-display-page: (..args) => {
      fonts-display-page(
        twoside: twoside,
        ..args,
        fonts: fonts + args.named().at("fonts", default: (:)),
      )
    },
    // 封面页，通过 type 分发到不同函数
    cover: (..args) => {
      if doctype == "bachelor" {
        bachelor-cover(
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else if doctype == "master" or doctype == "doctor" {
        graduate-cover(
          doctype: doctype,
          degree: degree,
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else {
        panic("This doctype has not yet been supported.")
      }
    },
    // 声明页，通过 type 分发到不同函数
    decl-page: (..args) => {
      if doctype == "bachelor" {
        bachelor-decl-page(
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else if doctype == "master" or doctype == "doctor" {
        graduate-decl-page(
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
        )
      } else {
        panic("This doctype has not yet been supported.")
      }
    },
    // 中文摘要页，通过 type 分发到不同函数
    abstract: (..args) => {
      if doctype == "bachelor" {
        bachelor-abstract(
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else if doctype == "master" or doctype == "doctor" {
        graduate-abstract(
          doctype: doctype,
          degree: degree,
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else {
        panic("This doctype has not yet been supported.")
      }
    },
    // 英文摘要页，通过 type 分发到不同函数
    abstract-en: (..args) => {
      if doctype == "bachelor" {
        bachelor-abstract-en(
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else if doctype == "master" or doctype == "doctor" {
        graduate-abstract-en(
          doctype: doctype,
          degree: degree,
          anonymous: anonymous,
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
          info: info + args.named().at("info", default: (:)),
        )
      } else {
        panic("This doctype has not yet been supported.")
      }
    },
    // 目录页
    outline-page: (..args) => {
      if doctype == "bachelor" {
        bachelor-outline-page(
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
        )
      } else if doctype == "master" or doctype == "doctor" {
        graduate-outline-page(
          twoside: twoside,
          ..args,
          fonts: fonts + args.named().at("fonts", default: (:)),
        )
      } else {
        panic("This doctype has not yet been supported.")
      }
    },
    // 插图目录页
    list-of-figures: (..args) => {
      list-of-figures(
        twoside: twoside,
        ..args,
        fonts: fonts + args.named().at("fonts", default: (:)),
      )
    },
    // 表格目录页
    list-of-tables: (..args) => {
      list-of-tables(
        twoside: twoside,
        ..args,
        fonts: fonts + args.named().at("fonts", default: (:)),
      )
    },
    // 符号表页
    notation: (..args) => {
      notation(twoside: twoside, doctype: doctype, ..args)
    },
    // 参考文献页
    bilingual-bibliography: (..args) => {
      if doctype == "bachelor" {
        bilingual-bibliography(
          bibliography: bibliography,
          doctype: "bachelor",
          ..args,
        )
      } else if doctype == "master" or doctype == "doctor" {
        bilingual-bibliography(
          bibliography: bibliography,
          doctype: "master",
          ..args,
        )
      } else {
        panic("This doctype has not yet been supported.")
      }
    },
    // 致谢页
    acknowledgement: (..args) => {
      acknowledgement(
        anonymous: anonymous,
        twoside: twoside,
        doctype: doctype,
        ..args,
      )
    },
    // 正文中的注释（自动汇总到注释页）
    note: note,
    // 注释页（可选，自动列出正文中的注释）
    notes: (..args) => {
      notes(doctype: doctype, ..args)
    },
    // 指导教师对研究生学位论文的学术评语（研究生）
    academic-review: (..args) => {
      academic-review-page(doctype: doctype, info: info, ..args)
    },
    // 答辩委员会决议书（研究生）
    defense-resolution: (..args) => {
      defense-resolution-page(doctype: doctype, info: info, ..args)
    },
  )
}
