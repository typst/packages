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

// Numbered frames are figures, such that they can be referenced, and this
// numbering identifies them.
#let frame-numbering(..numbers) = numbering("1", ..numbers)

#let frame(content, kind: none, counter: none, title: none, fill-header: none, fill-body: none, radius: 0.2em) = {
  if kind != none {
    let id = lower(kind)
    return figure(kind: id, supplement: kind, numbering: frame-numbering, frame(
      content,
      counter: [#kind #context std.counter(figure.where(kind: id)).display()],
      title: title,
      fill-header: fill-header,
      fill-body: fill-body,
      radius: radius,
    ))
  }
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

#let definition = frame.with(kind: "Definition")
#let theorem = frame.with(kind: "Theorem")
#let lemma = frame.with(kind: "Lemma")
#let corollary = frame.with(kind: "Corollary")
#let proposition = frame.with(kind: "Proposition")
#let conjecture = frame.with(kind: "Conjecture")
#let remark = frame.with(kind: "Remark")
#let example = frame.with(kind: "Example")
#let exercise = frame.with(kind: "Exercise")
#let algorithm = frame.with(kind: "Algorithm")
#let assumption = frame.with(kind: "Assumption")
#let hypothesis = frame.with(kind: "Hypothesis")

// Figures are centered, but not the content of numbered frames.
#let show-boxes(body) = {
  show figure: it => if it.numbering == frame-numbering {
    set align(start)
    it.body
  } else {
    it
  }
  body
}
