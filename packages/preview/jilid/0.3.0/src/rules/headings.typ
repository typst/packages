#import "../state.typ": section, sections
#import "../pages/breaks.typ": opening-break
#import "../utils.typ": h1-title, heading-number, section-style, styled

// The heading look in each part:
// - Front matter: centered and never numbered.
// - Chapters: "BAB I" above the title, centered.
// - Appendices: "Lampiran 1. Title", on the left.
// Each chapter restarts the figure, table, code and equation counters.
#let heading-rules(cfg, body) = {
  let chapter = cfg.chapter
  let chapter-style = chapter
  for key in ("label", "numbering", "upper", "above", "below", "page-break") {
    let _ = chapter-style.remove(key)
  }
  let appendix-style = cfg.appendix
  for key in (
    "label",
    "short-label",
    "group-title",
    "numbering",
    "show-number",
    "upper",
  ) {
    let _ = appendix-style.remove(key)
  }
  set heading(
    numbering: (..nums) => heading-number(cfg, section.get(), nums.pos()),
    supplement: if cfg.section.label == none { [] } else { cfg.section.label },
  )

  show heading: it => {
    set text(weight: "bold")
    set par(first-line-indent: 0pt)

    if it.level == 1 {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: raw)).update(0)
      counter(math.equation).update(0)

      context {
        let sec = section.get()
        let numbered = it.numbering != none and sec != sections.front
        let appendix = sec == sections.back and numbered
        let title = h1-title(cfg, it.body, appendix: appendix)

        // "BAB I \ TITLE", "Lampiran 1. Title" or only the title.
        let n = if numbered { heading-number(cfg, sec, counter(heading).get()) }
        let label = if not numbered {
          title
        } else if appendix {
          let title = styled(appendix-style, title)
          if cfg.appendix.show-number and n != none [#n. #title] else { title }
        } else if n == none {
          title
        } else {
          [#n \ #title]
        }

        // The first appendix shares its page with the LAMPIRAN title.
        let first-appendix = appendix and counter(heading).get().first() == 1
        if chapter.page-break != false and not first-appendix {
          if sec == sections.main { opening-break(cfg) } else {
            pagebreak(weak: true)
          }
        }

        align(if appendix { left } else { center })[
          #v(chapter.above)
          #styled(chapter-style, [#label])
          #v(chapter.below)
        ]
      }
    } else {
      let style = section-style(cfg, it.level)
      let above = style.remove("above")
      let below = style.remove("below")
      let x = style.remove("indent")
      let up = style.remove("upper")
      let _ = style.remove("numbering")
      let _ = style.remove("label", default: none)
      let title = if up { upper(it.body) } else { it.body }
      v(above, weak: true)
      context {
        let n = heading-number(
          cfg,
          section.get(),
          counter(heading).get(),
          pattern: it.numbering,
        )
        if type(n) == str { n = n.trim() }
        styled(style, [#h(x)#if n != none [#n ]#title])
      }
      v(below, weak: true)
    }
  }

  body
}
