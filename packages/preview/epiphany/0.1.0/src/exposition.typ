// Primitives that explain before they formalize: a question that opens a section, a picture
// beside its words, frames of a process, pseudocode storyboards, words beside symbols, cards, an
// inline colour key, and the one-line takeaway. Each idea then gets its formal statement from
// environments.typ, so a reader can check the picture against the mathematics.

#import "theme.typ": picture-html, theme, web
#import "pseudocode.typ": pseudocode

#let div(class, body, ..attrs) = html.elem("div", attrs: (class: class, ..attrs.named()), body)

/// The problem a section solves, asked before any answer is given: an italic line with a rule in
/// the PDF (kept on the page with what follows), a `<div class="ep-question">` on the web.
#let question(body) = context if web() { div("ep-question", body) } else { block(
  sticky: true,
  above: 1em,
  below: 1em,
  inset: (left: 12pt, y: 2pt),
  stroke: (left: 2.5pt + theme().accent.lighten(45%)),
  text(12pt, style: "italic", fill: theme().accent, body),
) }

/// A picture beside the words that explain it, vertically centred on each other. `side` places
/// the picture (`left` or `right`), so consecutive scenes can alternate; `width` is its share of
/// the line. On narrow screens the web version stacks the picture under the words.
#let scene(visual, body, side: right, width: 44%) = context if web() {
  let w = if type(width) == ratio { str(calc.round(width / 1%)) + "%" } else { "44%" }
  let class = if side == left { "ep-scene ep-picture-left" } else { "ep-scene" }
  div(class, style: "--picture: " + w, {
    div("ep-words", body)
    div("ep-picture", picture-html(visual))
  })
} else {
  let picture = align(center + horizon, visual)
  let words = align(horizon, body)
  block(breakable: false, above: 1.1em, below: 1.1em, grid(
    columns: if side == right { (1fr, width) } else { (width, 1fr) },
    column-gutter: 1.5em,
    ..if side == right { (words, picture) } else { (picture, words) },
  ))
}

/// Frames of one process in time order, read left to right like an animation. Each frame is
/// `(visual, label)`; with a caption the strip is a numbered figure that `@label` can reference.
/// `arrows: false` makes it a side-by-side comparison.
// A figure's label attaches to the element it follows, so a captioned figure is built outside
// `context`; only its body depends on the output.
#let filmstrip(..frames, caption: none, arrows: true) = {
  let strip = context if web() {
    div("ep-filmstrip" + if arrows { " ep-arrows" } else { "" }, frames.pos().map(((visual, label)) =>
      html.elem("figure", attrs: (class: "ep-frame"), {
        picture-html(visual)
        html.elem("figcaption", label)
      })).join())
  } else {
    let fs = frames.pos()
    let n = fs.len()
    let columns = range(2 * n - 1).map(k => if calc.even(k) { 1fr } else { auto })
    let pictures = range(2 * n - 1).map(k => if calc.even(k) {
      align(center + horizon, fs.at(int(k / 2)).at(0))
    } else {
      align(center + horizon, text(13pt, fill: theme().muted, if arrows [→]))
    })
    let labels = range(2 * n - 1).map(k => if calc.even(k) {
      align(center, { set par(justify: false); text(8pt, fs.at(int(k / 2)).at(1)) })
    } else { [] })
    grid(columns: columns, column-gutter: 0.45em, row-gutter: 0.45em, ..pictures, ..labels)
  }
  if caption != none { figure(strip, kind: image, caption: caption) }
  else { context if web() { strip } else { block(breakable: false, above: 1.1em, below: 1.1em, strip) } }
}

#let step-counter = counter("epiphany-step")

/// A storyboard step: on the left the algorithm, with the lines this step is about in focus, and
/// the narration; on the right what those lines do, so the reader never has to look elsewhere.
/// `code` is `(label: <alg:...>, lines: ...)`, or `none` for a step no pseudocode line covers;
/// `focus` the line numbers; `window` elides lines far from the focus (see `pseudocode`);
/// `width` the picture's share of the line. Steps are numbered within a `story`.
#let step(title, code: none, focus: none, window: none, width: 48%, visual, body) = context if web() {
  step-counter.step()
  let attrs = (class: "ep-step")
  if code != none { attrs.insert("data-code", str(code.label)) }
  if focus != none { attrs.insert("data-focus", focus.filter(x => type(x) == int).map(str).join(",")) }
  html.elem("section", attrs: attrs, {
    div("ep-step-head", {
      html.elem("span", attrs: (class: "ep-step-n"), context step-counter.display())
      html.elem("span", attrs: (class: "ep-step-title"), title)
      if code != none { html.elem("span", attrs: (class: "ep-step-ref"), ref(code.label)) }
    })
    div("ep-step-body", {
      div("ep-step-text", {
        if code != none { pseudocode(code.lines, focus: focus, notes: false, window: window) }
        div("ep-narration", body)
      })
      div("ep-picture", picture-html(visual))
    })
  })
} else { block(
  breakable: false,
  width: 100%,
  above: 1.3em,
  below: 1.3em,
  context {
    let t = theme()
    step-counter.step()
    block(below: 0.5em, stroke: (bottom: 0.5pt + luma(200)), inset: (bottom: 3pt), width: 100%)[
      #text(fill: t.accent, weight: "bold")[#context step-counter.display() #h(0.4em) #title]
      #h(1fr)
      #if code != none { text(8pt, fill: t.muted, ref(code.label)) }
    ]
    let narration = text(9.5pt, body)
    grid(
      columns: (1fr, width),
      column-gutter: 1.4em,
      // End-of-line notes would wrap in a half-width column; the narration carries them.
      if code != none {
        set text(8.5pt)
        block(fill: luma(250), inset: (x: 4pt, y: 5pt), radius: 2pt, width: 100%,
          pseudocode(code.lines, focus: focus, notes: false, window: window))
        v(0.2em)
        narration
      } else { narration },
      align(center, visual),
    )
  },
) }
/// Starts a new story: the next `step` is numbered 1.
#let story() = step-counter.update(0)

/// Plain words beside the symbols that say the same thing, one idea per row: a two-column table
/// headed "In words" and "In symbols". Use it for notation, and before a definition. With a
/// `caption` it is a numbered table that `@label` can reference and the list of tables names.
#let translate(caption: none, ..rows) = {
  let words = context if web() {
    div("ep-translate", table(columns: 2, table.header[In words][In symbols], ..rows.pos().flatten()))
  } else {
    table(
      columns: (1fr, 1fr),
      inset: (x: 6pt, y: 5pt),
      align: left + horizon,
      table.header[In words][In symbols],
      ..rows.pos().flatten(),
    )
  }
  if caption != none { figure(words, kind: table, caption: caption) }
  else { context if web() { words } else { block(breakable: false, above: 1em, below: 1em, words) } }
}

/// The section's idea in one sentence, to close it: a tinted box headed "In one line." in the
/// PDF, an `<aside class="ep-takeaway">` on the web.
#let takeaway(body) = context if web() {
  html.elem("aside", attrs: (class: "ep-takeaway"))[#html.elem("strong")[In one line.] #body]
} else { block(
  width: 100%,
  above: 1.3em,
  below: 1.5em,
  inset: (x: 12pt, y: 8pt),
  radius: 3pt,
  fill: theme().accent.lighten(93%),
)[#text(weight: "bold", fill: theme().accent)[In one line.] #body] }

/// Short items of equal weight in a grid, each `(title, body)`: options, strategies, cases.
/// `columns` applies to the PDF; the web fits as many as the width allows.
#let cards(columns: 3, ..items) = context if web() {
  div("ep-cards", style: "--columns: " + str(columns), items.pos().map(((title, body)) =>
    div("ep-card", { html.elem("strong", title); div("ep-card-body", body) })).join())
} else { grid(
  columns: (1fr,) * columns,
  gutter: 0.7em,
  ..items.pos().map(((title, body)) => block(
    breakable: false, // a card read across a page break loses its title
    width: 100%,
    inset: 8pt,
    radius: 3pt,
    stroke: 0.5pt + luma(205),
    fill: luma(252),
  )[#set par(justify: false); #text(weight: "bold", fill: theme().accent, title) \ #text(9pt, body)]),
) }

/// An inline colour key that matches a figure's marks, so the text can name them: `shape` is
/// `"dot"`, `"cross"`, `"line"` or `"dash"`.
#let swatch(colour, shape: "dot") = context if web() {
  html.elem("span", attrs: (class: "ep-swatch ep-swatch-" + shape, style: "--swatch: " + colour.to-hex()), if shape == "cross" [×])
} else { box(baseline: 0.05em, if shape == "dot" {
  circle(radius: 0.32em, fill: colour)
} else if shape == "cross" {
  text(fill: colour, weight: "bold")[×]
} else if shape == "line" {
  line(length: 1.1em, stroke: 1.4pt + colour, start: (0pt, -0.3em))
} else {
  line(length: 1.1em, stroke: (paint: colour, thickness: 1pt, dash: "dashed"), start: (0pt, -0.3em))
}) }
