#import "@preview/bullseye:0.1.0": *

// Layout consumes already numbered entries. Keep measurement out of HTML.
#let label-slot(entries, width, highlight) = {
  if width != auto {
    assert(type(width) == length and width.to-absolute() >= 0pt,
      message: "label-width must be auto or a nonnegative length.")
  }
  let labelled = entries.filter(entry => entry.marker != none)
  if labelled.len() == 0 { return none }
  if width != auto { return width.to-absolute() }
  calc.max(..labelled.map(entry => measure(highlight(entry.marker, entry.ref)).width))
}

#let paragraphs(entries, highlight, label-sep, label-width) = {
  set par(first-line-indent: 0pt)
  let width = label-slot(entries, label-width, highlight)
  // Freeze em lengths before a highlighter can change the font size.
  let gap = if width != none { label-sep.to-absolute() }
  let indent = par.hanging-indent
  for entry in entries {
    // Anchor the top of the paragraph, independent of how highlight wraps it.
    entry.anchor
    if width == none {
      par(highlight(entry.body, entry.ref))
    } else {
      let marker = if entry.marker == none { [] } else { entry.marker }
      let prefix = box(width: width, align(right, marker)) + h(gap)
      par(hanging-indent: width + gap + indent, highlight(prefix + entry.body, entry.ref))
    }
  }
}

#let html-list(entries, highlight) = {
  html.elem("ul", attrs: (class: "bibliography"), {
    for entry in entries {
      let prefix = if entry.marker == none { [] } else {
        [#html.elem("span", attrs: (class: "reference-label"), entry.marker) ]
      }
      html.elem("li", entry.anchor + highlight(prefix + entry.body, entry.ref))
    }
  })
}

#let render-bibliography(entries, title, outlined, highlight, label-sep, label-width) = {
  if target() == "html" {
    if title != none {
      html.elem("h2", attrs: (class: "reference-heading"), title)
    }
    if entries.len() > 0 { html-list(entries, highlight) }
  } else {
    if title != none {
      heading(title, numbering: none, outlined: outlined)
    }
    if entries.len() > 0 {
      // Only the inner edges suppress spacing. Let surrounding blocks
      // determine their own gaps and keep the entries in the main flow.
      if title == none {
        block(height: 0pt, below: 0pt, sticky: true)[]
      }
      paragraphs(entries, highlight, label-sep, label-width)
      // The next prose paragraph starts a fresh sequence for indentation.
      block(height: 0pt, above: 0pt)[]
    }
  }
}
