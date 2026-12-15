/// Multi-line bi-colored "pills" (GitLab-style scoped labels) for Typst.
///
/// Renders compact, breakable two-part labels (key/value) with rounded
/// end-caps and a square-cornered, breakable middle that flows naturally
/// across line breaks.

// Private helper: luminance approximation (sRGB luma coefficients on gamma-encoded
// channels — close enough to pick legible ink, not true relative luminance).
#let _lum(c) = {
  let (r, g, b, ..) = rgb(c).components()
  0.2126 * (r / 100%) + 0.7152 * (g / 100%) + 0.0722 * (b / 100%)
}

// Private helper: picks black or white text for legibility on a given background.
#let _ink(bg) = if _lum(bg) > 0.55 { black } else { white }

// Private helper: best-effort plain text of some content.
#let _plain(it) = {
  if it == none { "" }
  else if type(it) == str { it }
  else if type(it) == symbol { str(it) }
  else if type(it) != content { "" }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(_plain).join() }
  else if it.has("body") { _plain(it.body) }
  else if it.has("child") { _plain(it.child) } // styled content, e.g. text(size: ..)[..]
  else if it == [ ] { " " }
  else { "" }
}

/// Creates a bi-colored pill (key and value).
///
/// `key` and `value` are positional; everything else (`primary`, `secondary`,
/// `radius`, `outline`, `height`, `drop`) is a named argument. The
/// trailing-block syntax — `#pill("env")[prod]` — passes the block as the
/// `value`.
///
/// -> content
#let pill(
  /// Content for the left (dark) half of the pill. -> content | str
  key,

  /// Content for the right (light) half of the pill. -> content | str
  value,

  /// Background color for the left half. -> color
  primary: rgb("#1f7a8c"),

  /// The right half color, or a ratio to lighten `primary` by.
  ///
  /// ```example
  /// #pill("env", "prod", secondary: 40%) \
  /// #pill("env", "prod", secondary: 80%) \
  /// #pill("env", "prod", secondary: rgb("#ffd166"))
  /// ```
  /// -> color | ratio
  secondary: 80%,

  /// Corner radius as a fraction of `height`: 100% = fully round ends,
  /// 0% = square ends.
  ///
  /// ```example
  /// #pill("env", "prod", radius: 0%) \
  /// #pill("env", "prod", radius: 30%) \
  /// #pill("env", "prod", radius: 100%)
  /// ```
  /// -> ratio
  radius: 30%,

  /// If `true`, draws a thin outline in the primary color around the pill.
  ///
  /// ```example
  /// #pill("priority", "high", outline: true) \
  /// #pill("priority", "high", outline: false)
  /// ```
  /// -> bool
  outline: true,

  /// Total pill height. You should not normally need to change this. -> length
  height: 1.15em,

  /// How far the fill sits below the baseline. You should not normally need
  /// to change this. -> length
  drop: 0.3em,
) = {
  // The pill is drawn inside `context`, which has no plain text, so a pill in a
  // heading would vanish from PDF bookmarks. This hidden copy of the text puts
  // it back. It is inline text at size 0, not a box: it takes no space and adds
  // no line-break opportunities (spaces become U+202F for the same reason).
  // It is a plain string, so labels, footnotes etc. are not duplicated.
  hide(text(
    size: 0pt,
    hyphenate: false,
    (_plain(key) + " " + _plain(value)).replace(regex("\\s+"), "\u{202F}"),
  ))
  context {
  let left-colour = primary
  let right-colour = if type(secondary) == color {
    secondary
  } else {
    primary.lighten(secondary)
  }

  // Convert to absolute lengths now. The caps use a different font size, so
  // em values would mean something else inside them.
  // Lots of manual fidgeting was needed to reach these values!
  let h = height.to-absolute()
  let d = drop.to-absolute()
  let r = calc.min(h * radius, h / 2)
  let t = if outline { 1pt } else { 0pt }
  let w = calc.max(r, 0.2em.to-absolute())

  // Invisible character, resized to be exactly `width` wide.
  // Top and bottom edges are zero so the huge font size doesn't make the line taller.
  // We need text here and not a box because boxes always allow a line break next to
  // them, while text follows the normal Unicode rules
  let blank(char, width) = {
    let unit = measure(text(size: 10pt, char)).width
    text(
      size: if unit > 0pt { 10pt * (width / unit) } else { 10pt },
      top-edge: 0pt,
      bottom-edge: 0pt,
      fill: black.transparentize(100%),
      char,
    )
  }

  // The caps are U+2800 (braille blank) with a highlight behind them.
  // Other options such as U+200B (zero-width space) or U+00A0 (non-breaking space) don't work:
  // Typst drops them at the end of a line, and sometimes justification stretches some of them.
  // Transparent fill is used in case the font has no such glyph.
  let cap-glyph = blank("\u{2800}", w)

  // Padding around the key/value seam. U+202F is used because
  // U+00A0 gets stretched in justified text.
  let pad = blank("\u{202F}", 0.2em.to-absolute())

  // The rounded end is drawn in a tiling used as the highlight fill.
  // highlight's own radius gets clamped to half the width.
  // The rect is wider than the tile so its inner side gets cut off flat.
  let cap(side, fill) = {
    let shape = rect(
      width: w + 2 * r + t,
      height: h - t,
      radius: if side == "l" { (left: calc.max(r - t / 2, 0pt)) } else { (right: calc.max(r - t / 2, 0pt)) },
      fill: fill,
      stroke: if outline { t + left-colour } else { none },
    )
    let dx = if side == "l" { t / 2 } else { w - t / 2 - (w + 2 * r + t) }
    let tile = tiling(
      size: (w, h),
      spacing: (h, h),
      relative: "self",

      box(
        width: w,
        height: h,
        clip: true, // Clip here ourselves: some PDF viewers don't clip tiles,
                    // and the overflow showed up as a thin line next to the cap
                    // usually to the left of the left cap.
        place(dx: dx, dy: t / 2, shape)
      ),
    )
    highlight(fill: tile, top-edge: h - d, bottom-edge: -d, cap-glyph)
  }

  // Edges move in by half the stroke so the outline lines up with the caps.
  // The small extent avoids thin gaps between the parts and should work in most situations.
  let middle(fill, body) = highlight(
    fill: fill,
    top-edge: h - d - t / 2,
    bottom-edge: -d + t / 2,
    extent: 0.3pt,
    stroke: if outline { (top: t + left-colour, bottom: t + left-colour) } else { none },
    text(_ink(fill), hyphenate: true, body),
  )

  cap("l", left-colour)
  middle(left-colour, [#sym.wj#key#pad])
  middle(right-colour, [#pad#value#sym.wj])
  cap("r", right-colour)
}
  }
}
