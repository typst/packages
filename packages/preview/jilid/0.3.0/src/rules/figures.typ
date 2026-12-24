#import "@preview/zebraw:0.6.3": zebraw
#import "../state.typ": section, sections
#import "../utils.typ": styled

// The number of the `n`-th item at `loc`.
// It gives "2.3" in a chapter and "3" in the front matter.
// `render-appendix` numbers the items in appendices.
#let figure-number(loc, n) = {
  let chapter = counter(heading).at(loc).first()
  if section.at(loc) == sections.main [#chapter.#n] else [#n]
}

// Rules for figures, captions, equations and code blocks.
#let figure-rules(cfg, body) = {
  let caption = cfg.caption
  let gap = caption.remove("gap")
  let hook = caption.remove("render")
  set figure(gap: gap, placement: none)

  let default-caption(it) = if it.supplement == [] {
    [*#it.number:* #it.body]
  } else {
    [*#it.supplement #it.number:* #it.body]
  }
  let render-caption = if hook == auto { default-caption } else { hook }
  show figure.caption: it => styled(
    caption,
    render-caption((
      supplement: it.supplement,
      number: context it.counter.display(it.numbering),
      body: it.body,
      kind: it.kind,
    )),
  )

  let number(n) = context figure-number(here(), n)

  set figure(numbering: number)

  set math.equation(
    numbering: n => [(#number(n))],
    supplement: if cfg.equation.label == none { [] } else {
      cfg.equation.label
    },
    block: true,
  )
  show math.equation.where(block: true): set block(above: 1.5em, below: 2.5em)

  show figure.where(kind: image): set figure(
    supplement: if cfg.figure.label == none { [] } else { cfg.figure.label },
  )
  show figure.where(kind: table): set figure(
    supplement: if cfg.table.label == none { [] } else { cfg.table.label },
  )
  show figure.where(kind: raw): set figure(
    supplement: if cfg.code.label == none { [] } else { cfg.code.label },
  )

  let img = figure.where(kind: image)
  show img: set block(above: cfg.figure.above) if cfg.figure.above != auto
  show img: set block(below: cfg.figure.below) if cfg.figure.below != auto

  show figure.where(kind: table): it => {
    set figure.caption(position: top)
    set align(center)
    it
  }
  show figure.where(kind: raw): it => {
    set figure.caption(position: top)
    set align(left)
    it
  }
  show figure.where(kind: image): it => {
    set align(center)
    it
  }

  let z = cfg.code.zebraw
  show: it => if z == false {
    show raw.where(block: true): r => block(
      fill: cfg.code.fill,
      inset: 8pt,
      radius: 3pt,
      width: 100%,
      r,
    )
    it
  } else {
    let options = if type(z) == dictionary { z } else { (:) }
    zebraw(background-color: cfg.code.fill, ..options, it)
  }
  let style = cfg.code
  for key in ("label", "zebraw", "fill") { let _ = style.remove(key) }
  if style.font == auto { let _ = style.remove("font") }
  show raw: set text(..style)

  body
}
