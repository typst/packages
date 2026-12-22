#import "@preview/marginalia:0.3.1"

/// Default configuration, merged with whatever @setup receives.
#let default-config = (
  book: false,
  text-style: (size: 8pt),
  par-style: (justify: false, leading: 0.5em, spacing: 0.8em),
  caption-vpos: (image: "bottom", table: "bottom"),
)

#let config = state("scholiast:config", default-config)

/// The running sidenote counter.
///
/// Reset it per chapter with ```typc sidenote-counter.update(0)```.
/// -> counter
#let sidenote-counter = counter("scholiast:sidenote")

/// Throwaway counter used when a caller supplies an explicit number, so that a
/// marker can be rendered without disturbing @sidenote-counter.
#let fixed-counter = counter("scholiast:fixed")

/// Configure the page geometry and note styling.
///
/// Wraps `marginalia.setup`, so the geometry arguments are marginalia's: each
/// margin is described as `far` (page edge to note column), `width` (the note
/// column itself) and `sep` (note column to text block).
///
/// ```typ
/// #show: setup.with(book: true)
/// ```
/// -> content
#let setup(
  /// Inner (left) margin: ```typc (far: .., width: .., sep: ..)```.
  /// -> dictionary
  inner: (far: 10mm, width: 30mm, sep: 6mm),
  /// Outer (right) margin, described like `inner`.
  /// -> dictionary
  outer: (far: 10mm, width: 30mm, sep: 6mm),
  /// Top margin.
  /// -> length
  top: 25mm,
  /// Bottom margin.
  /// -> length
  bottom: 25mm,
  /// Two-sided layout: margins alternate, and `"outer"`/`"inner"` become
  /// meaningful.
  /// -> bool
  book: false,
  /// Minimum vertical gap between adjacent notes.
  /// -> length
  clearance: 12pt,
  /// Merged into the default text style of note bodies.
  /// -> dictionary
  text-style: (:),
  /// Merged into the default paragraph style of note bodies.
  /// -> dictionary
  par-style: (:),
  /// -> content
  body,
) = {
  config.update(_ => (
    book: book,
    text-style: (: ..default-config.text-style, ..text-style),
    par-style: (: ..default-config.par-style, ..par-style),
    caption-vpos: default-config.caption-vpos,
  ))

  show: marginalia.setup.with(
    inner: inner,
    outer: outer,
    top: top,
    bottom: bottom,
    book: book,
    clearance: clearance,
  )

  body
}

/// Set the default vertical position of side captions for a figure kind.
///
/// LaTeX equivalent: `\sidecaptionvpos{figure}{c}`.
/// -> content
#let set-caption-vpos(
  /// A figure kind: ```typc image```, ```typc table```, ```typc raw```, or the
  /// LaTeX spellings ```typc "figure"``` and ```typc "table"```.
  /// -> str | function
  kind,
  /// ```typc "top"```, ```typc "centre"``` or ```typc "bottom"```; the LaTeX
  /// abbreviations ```typc "t"```, ```typc "c"```, ```typc "b"``` also work.
  /// -> str
  pos,
) = {
  let pos = (t: "top", c: "centre", b: "bottom", center: "centre").at(pos, default: pos)
  assert(
    pos in ("top", "centre", "bottom"),
    message: "vpos must be one of \"top\", \"centre\", \"bottom\" (or \"t\", \"c\", \"b\").",
  )
  let key = if kind == "figure" { "image" } else if type(kind) == str { kind } else { repr(kind) }
  config.update(c => {
    c.caption-vpos.insert(key, pos)
    c
  })
}
