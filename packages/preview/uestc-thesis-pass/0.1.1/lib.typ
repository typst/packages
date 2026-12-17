#import "utils/config.typ": configure
#import "utils/style.typ": resolve-fonts, zihao
#import "utils/numbering.typ": object-number
#import "utils/figures.typ": thesis-figure, thesis-table, three-line-table
#import "utils/bibliography.typ": references
#import "utils/listings.typ": listing
#import "layouts/document.typ": document-layout
#import "layouts/matter.typ": (
  frontmatter,
  mainmatter,
  appendix,
  translation,
  achievements,
)
#import "layouts/cover.typ": cover-page
#import "layouts/anonymous.typ": anonymous-cover
#import "pages/cover-zh.typ": chinese-cover
#import "pages/title-zh.typ": chinese-title
#import "pages/title-en.typ": english-title
#import "pages/declaration.typ": declaration
#import "pages/abstract.typ": abstract-page
#import "pages/contents.typ": contents, figure-list, table-list

// Share configuration across all page functions.
#let documentclass(
  doctype: "master",
  degree: "academic",
  anonymous: false,
  twoside: false,
  font-set: "standard",
  fonts: (:),
  info: (:),
  bibliography-style: "uestc",
) = {
  let config = configure(doctype, degree, anonymous, twoside, info)
  let fonts = resolve-fonts(font-set, fonts)
  (
    doc: document-layout.with(config, fonts, bibliography-style),
    cover: () => {
      if anonymous {
        cover-page(config, anonymous-cover(config), bookmark: [封面])
      } else {
        cover-page(config, chinese-cover(config, fonts), bookmark: [封面])
        if doctype != "bachelor" {
          cover-page(config, chinese-title(config, fonts))
          cover-page(config, english-title(config, fonts))
        }
      }
    },
    declaration: (enabled: doctype != "bachelor") => if enabled
      and not anonymous {
      cover-page(config, declaration())
    },
    frontmatter: frontmatter.with(config),
    mainmatter: mainmatter.with(config),
    abstract: abstract-page.with(config),
    abstract-en: abstract-page.with(config, english: true),
    contents: contents.with(config),
    figure-list: figure-list.with(config),
    table-list: table-list.with(config),
    figure: thesis-figure,
    table: thesis-table,
    three-line-table: three-line-table.with(doctype: doctype),
    listing: listing.with(config, fonts),
    bibliography: (body, baseline: auto) => {
      heading(level: 1, numbering: none, supplement: [参考文献])[参考文献]
      references(config, body, baseline: baseline)
    },
    appendix: appendix.with(config),
    translation: translation,
    translation-original: translation.with(original: true),
    acknowledgements: body => if not anonymous {
      heading(level: 1, numbering: none)[致谢]
      body
    },
    achievements: body => if not anonymous {
      achievements(config, body)
    },
    identity: (body, replacement: [（匿名评审中隐去）]) => if anonymous {
      replacement
    } else { body },
    zihao: zihao,
  )
}
