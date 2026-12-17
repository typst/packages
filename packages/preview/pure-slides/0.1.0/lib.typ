// Public slide helpers and Zebraw integration.
#import "theme/typst-theme-izzy.typ": (
  speaker-note,
  hidden-section,
  footnote,
  footnotes-display,
  card,
  rdimage,
  rdtable,
  zebraw,
  zebraw-init,
  zebraw-themes,
)

#let slides = {
  import "theme/typst-theme-izzy.typ": slides
  slides.with(font: "Libertinus Serif")
}
