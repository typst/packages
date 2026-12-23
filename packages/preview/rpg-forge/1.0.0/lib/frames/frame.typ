// Frame engine: draws the box around a component, following the theme.
//
// A theme describes its frames in `theme.frames`, one entry per usage
// (callout, sidebar, read-aloud, stat-block…). An entry is either:
// - a dictionary of frame settings, or
// - a function `(theme, accent) => dictionary`, so that the frame follows the
//   theme colours even after `customize` (recommended).
// Missing settings come from `default-frame`.
//
// Settings:
//   fill, stroke, radius, inset : as for `block`
//   inner-stroke : a second border inside the first one (double frame), or none
//   inner-gap    : space between the two borders
//   background   : content stretched behind the whole frame (e.g. an SVG texture), or none.
//                  A frame with a background is never split across columns or pages.
//   backdrop-shape : a function `fill => content` drawing the backdrop (see
//                  backdrop.typ) in the shape of `background`, stretched like it;
//                  none draws a rectangle with `radius`
//   corners      : content drawn in the top-left corner and mirrored in the other
//                  three (ornaments), or none
//   corner-size  : size of each corner ornament
//   title-style  : "bar" (coloured band at the top) or "inline" (coloured title text)
//   title-fill   : colour of the band ("bar") or of the title text ("inline")
//   title-ink    : colour of the title text on the band ("bar")
//   title-font   : font of the title
//   title-size   : size of the title, or auto (1em on a bar, 1.1em inline)
//   title-align  : alignment of the title
//   title-case   : none or "upper"
//   title-prefix : content shown before the title (e.g. "// "), or none
//   breakable    : whether the frame may be split across columns or pages
//   spacing      : space above and below the frame
//
// Fixed corners + patterned edges (a "nine-slice" frame) are obtained with
// `corners` and a `stroke` whose paint is a `tiling`.

#let default-frame(theme, accent) = (
  fill: none,
  stroke: 0.6pt + accent,
  radius: 2pt,
  inset: (x: 8pt, y: 6pt),
  inner-stroke: none,
  inner-gap: 2.5pt,
  background: none,
  backdrop-shape: none,
  corners: none,
  corner-size: 14pt,
  title-style: "bar",
  title-fill: accent,
  title-ink: theme.colors.on-primary,
  title-font: theme.fonts.heading,
  title-size: auto,
  title-align: start,
  title-case: none,
  title-prefix: none,
  breakable: true,
  spacing: 1em,
)

// Returns the complete settings of the frame `name` for `theme`.
// `name` may be an array of names: the first one defined by the theme is used,
// e.g. ("npc", "stat-block") lets a theme style NPCs apart from creatures.
#let resolve-frame(theme, name, accent: auto) = {
  let accent = if accent == auto { theme.colors.primary } else { accent }
  let names = if type(name) == array { name } else { (name,) }
  let frames = theme.at("frames", default: (:))
  let style = (:)
  for n in names {
    if n in frames {
      style = frames.at(n)
      break
    }
  }
  if type(style) == function { style = style(theme, accent) }
  default-frame(theme, accent) + style
}

// The four corners: alignment and mirroring of the top-left ornament.
#let _corners = (
  (top + left, 100%, 100%),
  (top + right, -100%, 100%),
  (bottom + left, 100%, -100%),
  (bottom + right, -100%, -100%),
)

// The top edge of the title font, when it is a font role of the theme.
#let _title-edge(theme, s) = {
  let edges = theme.fonts.at("top-edge", default: (:))
  for (role, font) in theme.fonts {
    if role != "top-edge" and font == s.title-font and role in edges { return edges.at(role) }
  }
  "cap-height"
}

#let _title(s, title) = {
  let title = if s.title-prefix != none { [#s.title-prefix#title] } else { title }
  if s.title-case == "upper" { upper(title) } else { title }
}

// Draws `body` in the frame `name` of `theme`, with an optional `title`.
#let frame(theme, name, title: none, accent: auto, body) = {
  let s = resolve-frame(theme, name, accent: accent)
  let backdrop = theme.at("backdrop-fill", default: none)
  // A shaped backdrop is drawn with the background, inside the frame.
  let shaped = backdrop != none and s.background != none and s.backdrop-shape != none
  let has-bar = title != none and s.title-style == "bar"
  let has-inline = title != none and s.title-style == "inline"

  let inner = {
    if has-bar {
      block(width: 100%, fill: s.title-fill, inset: s.inset, above: 0pt, below: 0pt, sticky: true,
        align(s.title-align, text(font: s.title-font, top-edge: _title-edge(theme, s), fill: s.title-ink, weight: "bold", size: if s.title-size == auto { 1em } else { s.title-size }, _title(s, title))))
    }
    block(width: 100%, inset: s.inset, above: 0pt, below: 0pt, breakable: s.breakable, {
      if has-inline {
        block(width: 100%, below: 0.6em, sticky: true,
          align(s.title-align, text(font: s.title-font, top-edge: _title-edge(theme, s), fill: s.title-fill, weight: "bold", size: if s.title-size == auto { 1.1em } else { s.title-size }, _title(s, title))))
      }
      body
    })
  }
  if s.inner-stroke != none {
    inner = pad(s.inner-gap, block(width: 100%, stroke: s.inner-stroke, radius: s.radius,
      above: 0pt, below: 0pt, breakable: s.breakable, inner))
  }

  // `bg-height`: height of the stretched background, or none.
  let framed(bg-height) = block(
    width: 100%,
    fill: s.fill,
    stroke: s.stroke,
    radius: s.radius,
    clip: true,
    breakable: s.breakable and bg-height == none,
    above: s.spacing,
    below: s.spacing,
    {
      if bg-height != none {
        if shaped { place(top + left, block(width: 100%, height: bg-height, (s.backdrop-shape)(backdrop))) }
        place(top + left, block(width: 100%, height: bg-height, s.background))
      }
      inner
      if s.corners != none {
        for (alignment, sx, sy) in _corners {
          place(alignment, box(width: s.corner-size, height: s.corner-size,
            scale(x: sx, y: sy, s.corners)))
        }
      }
    },
  )

  let result = if s.background == none {
    framed(none)
  } else {
    // The background needs the height of the frame: measure the content first.
    // A frame with a background is therefore never split across columns or pages.
    block(above: s.spacing, below: s.spacing,
      layout(size => framed(measure(inner, width: size.width).height)))
  }

  // Backdrop (see backdrop.typ): a light background under the whole frame.
  if backdrop == none or shaped { result } else {
    block(width: 100%, fill: backdrop, radius: s.radius, above: s.spacing, below: s.spacing,
      breakable: s.breakable and s.background == none, result)
  }
}
