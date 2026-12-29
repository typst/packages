#import "@preview/sos-ugent-style:1.0.0": (
  i18n,
  utils.flex-caption,
  // TODO: create stable API
  modules,
)
#import modules.styling.elements: (
  ugent-heading-title-text,
)
#import modules.styling.cover: (  
  ugent-cover-layout-page,
  ugent-thesis-box,
)
#import "util.typ": thesis-info-to-full-sentences

#let ugent-abstract-info(
  info: (:),
) = [
  #let info = thesis-info-to-full-sentences(..info)
  #show heading: set par(leading: 0.45em)
  #show heading.where(level: 1): set text(size: 18pt) // TODO: ugent-panno: 23pt
  #show heading.where(level: 2): set text(size: 15pt, weight: "regular") // TODO: ugent-panno: 18pt
  // Destructive
  #show heading.where(level: 1): h => {
    pagebreak(weak: true)
    block(
      ugent-heading-title-text(underlined: false, h),
      below: 20pt,
    )
  }
  #show heading.where(level: 2): h => block(
    ugent-heading-title-text(underlined: false, h),
  )
  = #flex-caption(long: info.title, short: i18n.Abstract)
  == #info.subtitle
  //#info.wordcount
  #text(info.author, size: text.size+2pt) \
  #info.student-number

  #info.supervisors \
  #info.commissaris

  #info.submitted-for \
  #info.academic-year \
  #i18n.ugent \
  \
]

#let ugent-titlepage(
  faculty: none,
  secondary-faculty: none,
  info: (:),
) = ugent-cover-layout-page(
  faculty: faculty,
  secondary-faculty: secondary-faculty,
  background-color: none,
  logos-left-margin: 2,
  ugent-thesis-box.with(
    info: thesis-info-to-full-sentences(..info),
  )
)
