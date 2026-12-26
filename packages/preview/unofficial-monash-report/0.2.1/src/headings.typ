#import "design.typ": *
#import "page.typ": in-outline
#import "ast.typ": has-context
#import "sanitize.typ": capture-contexts
#let heading-style(o, body) = {
  set heading(numbering: "1.1")
  show heading: it => {
    let major = it.level == 1
    // Only numbered chapters restart numbering; unnumbered ones continue it.
    if major and o.mode == "report" and it.numbering != none {
      // Reset every figure kind in the document, including custom ones. Questions
      // keep counting across chapters.
      context {
        let kinds = (image, table, raw, "theorem") + query(figure).map(f => f.kind)
        for kind in kinds.dedup().filter(kind => kind != "question") {
          counter(figure.where(kind: kind)).update(0)
        }
      }
      counter(math.equation).update(0)
    }
    context {
      let extra = if major and in-outline.get() { contents-heading-extra } else { zero }
      block(
        inset: (top: if major { chapter-title-inset } else { zero }),
        above: if major { heading-above } else { section-above },
        below: if major { heading-below + extra } else { section-below },
        sticky: true,
      )[
        #set text(
          font: o.heading-font, top-edge: title-top-edge,
          bottom-edge: if major { title-bottom-edge } else { section-bottom-edge },
          size: scaled(o, if major { chapter-size } else if it.level == 2 {
            section-size
          } else { subsection-size }),
          hyphenate: false,
          weight: if major { light-weight } else { "bold" },
          fill: if major { o.accent } else { monash-black },
        )
        #set par(justify: false, leading: if major { chapter-leading } else { section-leading })
        #show math.equation: set text(font: o.math-font)
        #if it.numbering != none {
          text(fill: o.accent, counter(heading).display(it.numbering))
          h(number-gap)
        }#if has-context(it.body) { capture-contexts(it.location(), it.body) } else { it.body }
      ]
    }
  }
  body
}
