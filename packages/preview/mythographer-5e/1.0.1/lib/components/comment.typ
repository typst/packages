#import "../utils/core.typ"
#import "../utils/utils.typ"
#import "../utils/frames.typ": notched-frame

/// Formats comments.
///
/// === Usage:
/// ```typst
/// #dnd-comment[
///   = This is a comment box!
///   A `dnd-comment` is a box for minimal highlighting of text.
///   It lacks the ornamentation of `dnd-sidebar`, but it can
///   be broken across columns.
/// ]
/// ```
///
/// === Config structure:
/// ```
/// (
///   background: (block-fn-arguments): background block style,
///   heading: (
///     level-1: (
///       text: (text-fn-arguments),
///       text-style: (text-fn-arguments),
///     ),
///   ),
///   text: (text-fn-arguments): main body text style,
///   frame: none, or a double frame (2024): (stroke, inner, gap, shape,
///     notch, fill, inset, spacing); `shape` is one corner shape ("square",
///     "concave", "chamfer", "step") or one per corner (`top-left`, ..);
///     a comment too tall for its column falls
///     back to the plain `background` box, which can break,
///   badge: (fill, stroke, size, text, dx, dy): the look of `badge:`; its
///     center is at (dx, dy) from the top-left of the box's content,
/// )
/// ```
/// - config (dict):
/// - badge (none, content, int): a number (or any content) in a disc on the
///   top-left corner, as the numbered notes of the core books.
/// - body (content):
/// -> formatted comment
///
#let dnd-comment(config: (:), badge: none, body) = core.fn-wrapper(self => {
  self = self.theme.commentbox
  if config != (:) {
    self = utils.merge-dicts(self, config)
  }

  set heading(outlined: false, numbering: none)

  show heading.where(level: 1): it => {
    set text(..self.heading.level-1.text)
    utils.call-if-fn(self.heading.level-1.text-style, [#it.body])
    linebreak()
  }

  let disc = if badge != none {
    let b = self.badge
    let r = b.size / 2
    place(top + left, dx: b.dx - r, dy: b.dy - r, circle(radius: r, fill: b.fill, stroke: b.stroke, inset: 0pt)[
      #set align(center + horizon)
      #text(..b.text, if type(badge) == int { str(badge) } else { badge })
    ])
  }
  let plain = block(..self.background)[
    #set text(..self.text)
    #disc
    #body
  ]

  // a partial frame (e.g. `(frame: (shape: "chamfer"))` where the style has
  // none) gets the missing keys from these
  let frame-defaults = (
    stroke: 1pt + self.text.at("fill", default: black),
    inner: none,
    gap: 2pt,
    shape: "concave",
    notch: 6pt,
    fill: none,
    inset: (x: 1em, y: 0.8em),
    spacing: 1em,
  )
  let frame = self.at("frame", default: none)
  let frame = if type(frame) == dictionary { frame-defaults + frame } else { frame }
  // (no `return` here: it would skip the heading rules above)
  if frame == none { plain } else {
    layout(size => {
      let inner = block(width: size.width, inset: frame.inset, breakable: false)[
        #set text(..self.text)
        #body
      ]
      let h = measure(inner).height
      // taller than the column: the frame can't break, so a plain box
      if h > size.height { return plain }
      block(width: size.width, height: h, above: frame.spacing, below: frame.spacing, breakable: false, {
        notched-frame(
          size.width,
          h,
          notch: frame.notch,
          shape: frame.at("shape", default: "concave"),
          stroke: frame.stroke,
          inner: frame.inner,
          gap: frame.gap,
          fill: frame.fill,
        )
        inner
        disc
      })
    })
  }
})
