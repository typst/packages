#import "../config.typ"
#import "../utils/core.typ"
#import "../utils/utils.typ"

/// Formats sidebar.
/// `=` for the sidebar title.
///
/// === Usage:
/// ```typst
/// #dnd-sidebar()[
/// = Behold the DndSidebar!
/// A simple sidebar.
/// ]
/// ```
///
/// === Config structure:
/// ```
/// (
///   background: (fill): background fill color,
///   edge: (fill): edge fill color,
///   heading: (
///     level-1: (
///       text: (text-fn-arguments),
///       text-style: (text-fn-arguments),
///     ),
///   text: (text-fn-arguments): main body text style,
/// )
/// ```
/// - config (dict):
/// - float (bool, alignment, auto): where the sidebar goes, like a LaTeX float
///   specifier: `false` where it's written ([h]), `top` ([t]), `bottom` ([b]),
///   `auto` or `true` the nearer of the two ([tb]). A float that doesn't fit
///   moves to the next column or page, as in LaTeX.
/// - scope (str): `"column"` (default) floats in its column; `"parent"` spans
///   all the columns, like LaTeX's starred floats (`figure*`).
/// - to-bottom (bool): kept for compatibility, same as `float: bottom`.
/// - body (content):
/// -> formatted sidebar
///
#let dnd-sidebar(config: (:), float: false, scope: "column", to-bottom: false, body) = core.fn-wrapper(self => {
  let placement = if float == false { none } else if to-bottom { bottom } else if float == true { auto } else { float }
  assert(
    placement in (none, auto, top, bottom),
    message: "dnd-sidebar: `float` must be false, true, top, bottom or auto; got " + repr(float),
  )
  assert(
    scope in ("column", "parent"),
    message: "dnd-sidebar: `scope` must be \"column\" or \"parent\"; got " + repr(scope),
  )

  self = self.theme.sidebar
  if config != (:) {
    self = utils.merge-dicts(self, config)
  }

  set heading(outlined: false, numbering: none)

  show heading.where(level: 1): it => {
    set text(..self.heading.level-1.text)
    utils.call-if-fn(self.heading.level-1.text-style, [#it.body#linebreak()])
  }

  // Unbreakable, so the edges stay attached to the box, unless the sidebar is
  // taller than a whole column/page: then it must break or it would overflow.
  let custom(title, body) = layout(size => {
    // Blocks rather than a stack/box, so a sidebar too tall for a page can break.
    let sidebar = [
      #block(spacing: 0.3pt)[
        #grid(columns: 3)[
          #polygon(
            fill: self.edge.fill,
            (0em, 0.5em),
            (1em, 0em),
            (1em, 0.5em),
          )
        ][
          #h(1fr)
        ][
          #polygon(
            fill: self.edge.fill,
            (0em, 0.5em),
            (-1em, 0em),
            (-1em, 0.5em),
          )
        ]
      ]
      #block(
        width: 100%,
        spacing: 0.3pt,
        breakable: true,
        fill: self.background.fill,
        stroke: (
          top: 0.65pt + self.edge.fill,
          bottom: 0.65pt + self.edge.fill,
        ),
        inset: (
          top: 5pt,
          bottom: 5pt,
          left: 8pt,
          right: 8pt,
        ),
      )[
        #set text(..self.text)
        #body
      ]
      #block(spacing: 0.3pt)[
        #grid(columns: 3)[
          #polygon(
            fill: self.edge.fill,
            (0em, 0em),
            (1em, 0em),
            (1em, 0.5em),
          )
        ][
          #h(1fr)
        ][
          #polygon(
            fill: self.edge.fill,
            (0em, 0em),
            (-1em, 0em),
            (-1em, 0.5em),
          )
        ]
      ]
    ]
    let fits = measure(block(width: size.width, sidebar)).height <= size.height
    block(breakable: not fits, width: 100%, sidebar)
  })

  if placement == none {
    custom(title, body)
  } else {
    place(placement, float: true, scope: scope, custom(title, body))
  }
})

