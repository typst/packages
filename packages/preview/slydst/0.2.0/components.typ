#let default-color = blue.darken(40%)

// The layout space and the title color, set by `slides`.
#let config = state("slydst", (space: 1.6cm, color: default-color))

// The pages of a slide end at a section, a slide or such a mark.
#let slide-end = [#metadata(none)<slydst-slide-end>]

#let title-slide(content) = {
  set page(header: none, footer: none)
  set align(horizon)
  slide-end
  context v(-config.get().space / 2)
  content
  pagebreak(weak: true)
}

#let standout(content, fill: default-color.lighten(20%)) = {
  pagebreak(weak: true)
  context {
    let space = config.get().space
    set page(header: none, footer: none, fill: fill)
    set align(center + horizon)
    // As section titles: Typst's 1.4em for headings, enlarged by `slides`
    set text(1.4em * 1.1 * 1.2, weight: "bold", fill: white)
    slide-end
    v(-space / 2)
    content
  }
  pagebreak(weak: true)
}

#let frame(content, counter: none, title: none, fill-header: none, fill-body: none, radius: 0.2em) = {
  if fill-header == none and fill-body == none {
    fill-header = default-color.lighten(75%)
    fill-body = default-color.lighten(85%)
  } else if fill-header == none {
    fill-header = fill-body.darken(10%)
  } else if fill-body == none {
    fill-body = fill-header.lighten(50%)
  }
  if radius == none {
    radius = 0pt
  }
  let header = {
    if counter != none and title != none [*#counter:* #title.]
    else if counter != none [*#counter.*]
    else if title != none [*#title.*]
  }

  show stack: set block(breakable: false, above: 0.8em, below: 0.5em)
  stack(
    ..if header != none {
      (
        block(
          width: 100%,
          inset: (x: 0.6em, top: 0.35em, bottom: 0.45em),
          fill: fill-header,
          radius: (top: radius, bottom: 0cm),
          header,
        ),
      )
    },
    block(
      width: 100%,
      inset: (x: 0.6em, top: 0.45em, bottom: 0.45em),
      fill: fill-body,
      radius: if header == none { radius } else { (top: 0cm, bottom: radius) },
      content,
    ),
  )
}

// The boxes are figures, such that they can be referenced.
#let kinds = (
  definition: "Definition",
  theorem: "Theorem",
  lemma: "Lemma",
  corollary: "Corollary",
  proposition: "Proposition",
  remark: "Remark",
  algorithm: "Algorithm",
)
#let boxed(kind) = (content, title: none, ..options) => figure(
  kind: kind,
  supplement: kinds.at(kind),
  frame(
    content,
    counter: [#kinds.at(kind) #context counter(figure.where(kind: kind)).display()],
    title: title,
    ..options,
  ),
)
#let definition = boxed("definition")
#let theorem = boxed("theorem")
#let lemma = boxed("lemma")
#let corollary = boxed("corollary")
#let proposition = boxed("proposition")
#let remark = boxed("remark")
#let algorithm = boxed("algorithm")

// Figures are centered, but not the content of boxes.
#let show-boxes(body) = {
  show kinds.keys().map(kind => figure.where(kind: kind)).reduce((a, b) => a.or(b)): it => {
    set align(start)
    it.body
  }
  body
}
