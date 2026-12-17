// Shared layout primitives for text callouts and code callouts.
//
// Both `callout.typ` and `code-callout.typ` draw the same frames, so the frames
// live here once and each caller supplies its own colours, icon and title.

/// Renders an inline SVG string as a 1em icon tinted with `color`.
///
/// The baseline offset centres the icon on the cap height of the surrounding
/// text: a 1em box sits on the baseline, so shifting it down by 0.15em puts its
/// midpoint at 0.35em above the baseline -- the optical centre of capitals.
/// Wrapping the result in another baseline-shifted box compounds the offset and
/// drops the icon below the text, so callers pass this straight into `text`.
/// Pass `baseline: 0pt` when the icon is centred in a box of its own instead of
/// sitting on a line of text, and `size` to scale it against that box. A
/// `width` caps it too: the icon is scaled down to fit inside `width` x `size`.
#let svg-icon(svg, color, baseline: 0.15em, size: 1em, width: auto) = box(
  image(bytes(svg.replace("currentColor", color.to-hex())), height: size, width: width, fit: "contain"),
  baseline: baseline,
)

// Icon and title as a single run, for the styles that put them on one line.
// Sticky, so a page break never strands the title at the foot of a page with
// the body starting on the next.
#let _header(icon, title, title-style) = block(sticky: true, text(..title-style)[#icon#h(0.45em)#title])

// Languages Typst sets right-to-left when `text.dir` is `auto`.
#let _rtl-langs = ("ar", "dv", "fa", "he", "ks", "pa", "ps", "sd", "ug", "ur", "yi")

/// Draws the outer frame shared by every callout variant.
///
/// - style (string): "quarto", "github", "edstem", or anything else for "simple".
/// - accent (color): the accent bar, or the icon tile in "edstem".
/// - icon (content): the already-tinted icon.
/// - title (content, none): the resolved title; `none` omits it ("edstem" only).
/// - body (content): the callout contents.
/// - title-style (dictionary): named arguments forwarded to `text` for the title.
/// - header-fill (color, none): background of the quarto header strip.
/// - header-stroke (stroke, none): divider under the quarto header strip.
/// - body-fill (color, none): background behind the contents; in "edstem" this
///   is the tint of the whole block.
/// - border (color): colour of the non-accent borders.
/// - border-width (length): thickness of the non-accent borders.
/// - tile-fill (color, auto): the "edstem" icon tile; `auto` uses `accent`.
/// - tile-stroke (stroke, none): outline of the "edstem" icon tile.
#let shell(
  style,
  accent,
  icon,
  title,
  body,
  title-style: (:),
  header-fill: none,
  header-stroke: none,
  body-fill: none,
  border: rgb("#dee2e6"),
  border-width: 1pt,
  tile-fill: auto,
  tile-stroke: none,
) = context {
  // The accent and the edstem tile sit on the side the text starts from, so
  // right-to-left text mirrors them.
  let is-rtl = if text.dir == auto { text.lang in _rtl-langs } else { text.dir == rtl }
  let (start-side, end-side) = if is-rtl { ("right", "left") } else { ("left", "right") }

  if style == "quarto" {
    block(
      width: 100%,
      stroke: ((start-side): 4pt + accent, rest: border-width + border),
      inset: 0pt,
      radius: 4pt,
      clip: true,
      {
        set align(start)
        block(
          width: 100%,
          inset: (x: 1em, y: 0.5em),
          fill: header-fill,
          stroke: header-stroke,
          sticky: true,
          _header(icon, title, title-style),
        )
        block(
          width: 100%,
          fill: body-fill,
          inset: (x: 1em, top: 0.6em, bottom: 1em),
          above: 0pt, // remove native paragraph/block spacing
          body,
        )
      },
    )
  } else if style == "edstem" {
    // A ribbon: the icon tile hangs off the left edge of a flat tinted panel,
    // with a folded-back corner beneath the overhanging part. Square corners,
    // no border. Proportions are taken from the reference design:
    // a 1.75em tile sitting 0.35em below the panel top, overhanging it by
    // 1.05em, with the body text 1.4em in from the panel's own left edge.
    let tile = 1.75em
    let overhang = 1.05em
    let fold-height = 0.5em
    let drop = 0.35em
    let inset-left = 1.4em
    let inset-y = 0.85em

    block(width: 100%, {
      set align(start)

      pad(..((start-side): overhang), block(
        width: 100%,
        fill: body-fill,
        inset: ((start-side): inset-left, (end-side): 1em, y: inset-y),
        {
          // The ribbon is placed inside the panel, before its text, so it rides
          // on the panel's first page when the panel breaks (placed after it,
          // it would land on the page where the panel ends). Being the panel's
          // child, it paints over the panel's fill, and being placed it never
          // widens the panel or moves the text. Offsets are from the panel's
          // inner (inset) top-left corner back out to the tile's.
          let dx = (inset-left + overhang) * if is-rtl { 1 } else { -1 }
          // The fold's right angle sits against the panel.
          let (outer, inner) = if is-rtl { (overhang, 0pt) } else { (0pt, overhang) }
          place(
            top + start,
            dx: dx,
            dy: drop + tile - inset-y,
            polygon(
              fill: accent.transparentize(75%), // the shaded underside of the fold
              (outer, 0pt),
              (inner, 0pt),
              (inner, fold-height),
            ),
          )
          place(
            top + start,
            dx: dx,
            dy: drop - inset-y,
            box(
              width: tile,
              height: tile,
              fill: if tile-fill == auto { accent } else { tile-fill },
              stroke: tile-stroke,
              align(center + horizon, icon),
            ),
          )
          if title != none {
            block(sticky: true, text(..title-style, title))
            v(0.4em, weak: true)
          }
          body
        },
      ))
    })
  } else if style == "github" {
    block(
      width: 100%,
      stroke: ((start-side): 3pt + accent),
      fill: body-fill,
      inset: 1em,
      {
        set align(start)
        _header(icon, title, title-style)
        v(0.5em)
        body
      },
    )
  } else {
    // "simple", and any style we do not recognise
    block(
      width: 100%,
      stroke: ((start-side): 0.25em + accent),
      fill: body-fill,
      inset: (x: 1em, y: 0.8em),
      radius: 4pt,
      {
        set align(start)
        _header(icon, title, title-style)
        v(1.0em, weak: true)
        body
      },
    )
  }
}
