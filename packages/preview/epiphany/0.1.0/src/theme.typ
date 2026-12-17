// The colours every primitive draws with in the PDF, set once per document by
// `report(theme: ...)`, and the switch between the two outputs a document has: a paged PDF, and
// HTML for the web. On the web, colours come from web/epiphany.css; `report` passes the theme
// entries a document overrides on as CSS custom properties (`--ep-accent` and so on).

/// Every colour the primitives use in the PDF, by role. Override any of them with
/// `report(theme: (accent: rgb("#5b3f8c")))`.
#let default-theme = (
  accent: rgb("#1f4e79"), // headings, step titles, references
  muted: luma(100), // secondary text: line numbers, page header
  comment: luma(135), // pseudocode notes
  dimmed: luma(175), // pseudocode lines out of focus
  focus: rgb("#fdf0c8"), // background of pseudocode lines in focus
  focus-rule: rgb("#d39b00"), // their left rule
  danger: rgb("#a1260d"), // pitfalls
  definition: rgb("#1f4e79"),
  result: rgb("#3a6b1f"), // lemmas, theorems, propositions
  invariant: rgb("#8a5a00"),
  implementation: rgb("#5b3f8c"),
)

#let theme-state = state("epiphany-theme", default-theme)

/// The current document's theme; call inside `context`.
#let theme() = theme-state.get()

/// Whether the document is being exported as HTML (`typst compile --features html --format
/// html`); call inside `context`. In HTML every primitive emits plain elements with `ep-` classes
/// and no colours or layout of its own, for web/epiphany.css to style.
#let web() = target() == "html"

/// A Typst drawing (shapes, grids, plots) that also appears on the web: an inline SVG in HTML,
/// unchanged in the PDF. In HTML a drawing needs absolute sizes, because a relative width has no
/// container to resolve against. `scene`, `step`, `filmstrip` and `live` frame their pictures
/// this way already.
#let drawing(body) = context if web() { html.frame(body) } else { body }

/// A picture for HTML output: an image as it is, any other content as an inline SVG.
#let picture-html(visual) = if type(visual) == content and visual.func() == image { visual } else { html.frame(visual) }
