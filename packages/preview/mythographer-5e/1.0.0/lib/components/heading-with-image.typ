#import "../utils/core.typ"
#import "../utils/lang.typ"
#import "../utils/utils.typ"
#import "../utils/flex-heading.typ"
#import "../external.typ"
#import "../template/heading.typ": opener-2024

#let dnd-image-heading-part(config: (:), img, title-styled, title-unstyled: none) = core.fn-wrapper(self => {
  if config != (:) {
    self = utils.merge-dicts(self, config)
  }

  // the picture fills the page; the rule stays inside the background (page
  // wide, it also stretched the title's ornament, the 2024 flourish)
  set page(
    background: {
      set image(height: 100%, width: 100%, fit: "cover")
      img
    },
    footer: none,
  )

  heading(depth: 1)[
    #if title-unstyled != none {
      flex-heading.flex-heading(title-styled, title-unstyled)
    } else {
      title-styled
    }
  ]
})

#let dnd-image-heading-section(
  config: (:),
  img,
  depth,
  title-styled,
  offset: 0em,
  title-unstyled: none,
  img-height: auto,
  img-width: auto,
  img-fit: "cover",
  alignment: center,
) = core.fn-wrapper(self => {
  if config != (:) {
    self = utils.merge-dicts(self, config)
  }

  show heading.where(level: 2): it => context {
    if self.theme.heading.style == 2024 {
      return align(alignment, opener-2024(self.theme.heading.level-2, it, show-label: self.show-chapter, key: "chapter"))
    }
    align(alignment)[
      #text(..self.theme.heading.level-2.text)[
        #if self.show-chapter {
          [#smallcaps[#lang.tr("chapter") #counter(heading).get().last(): #it.body]]
        } else {
          it.body
        }
      ]
    ]
  }

  pagebreak()

  context {
    let page-width = page.width

    set image(fit: img-fit, height: img-height, width: page-width)

    // TODO: find a way to automate this "7.5em"
    place(
      dy: -7.5em,
      top + center,
      img,
    )

    v(measure(img).height - 6.5em)
    v(-offset)
    // TODO: here we may add a "separator" for the heading and the body
  }

  [
    #heading(depth: depth)[
      #if title-unstyled != none {
        flex-heading.flex-heading(title-styled, title-unstyled)
      } else {
        title-styled
      }
    ]
  ]
})
