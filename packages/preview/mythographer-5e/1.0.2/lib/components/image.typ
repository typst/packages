#import "../utils/core.typ"
#import "../utils/style.typ" as edition
#import "../utils/utils.typ"
#import "../utils/frames.typ": frame-curve, thickness

/// An image in a frame, with an optional caption over it or next to it.
///
/// === Usage:
/// ```typst
/// #dnd-image(image("cave.jpg"), caption: [Sinister shapes lurk near the cave.])
/// #dnd-image(image("map.png"), caption: [The marsh], position: "below", height: 6cm)
/// ```
///
/// === Config structure (`theme.image`):
/// ```
/// (
///   frame: (
///     stroke: the outer line (none: no frame), shape, notch: its corners
///       ("square", "concave", "chamfer", "step", or one per corner) and their size,
///     inner: the inner line (or none), inner-offset: its distance inside the
///       outer line, inner-shape, inner-notch: its corners,
///     inset: from the outer line to the picture (0pt: the picture runs to
///       the outer line, and the inner line is drawn over it),
///     corner: content centered on each outer corner (or none),
///     clip: "outer" or "inner": the line the picture is cut to (to its
///       shape: nothing is drawn outside it),
///   ),
///   caption: (
///     text-style: function applied to the caption (or none),
///     align: left, center or right, width: of the caption, relative to the image,
///     inside: (text, backdrop, inset, header, footer): captions over the image;
///       `backdrop` is the color a gradient behind the caption fades to (or a
///       gradient, a fill, or none),
///     outside: (text, gap, header, footer): captions above or below it,
///   ),
///   spacing: space above and below,
/// )
/// ```
/// - img (content): the picture: an `image(..)`, or any content.
/// - caption (none, content): the caption.
/// - position (str): where the caption goes: "bottom" or "top" (over the
///   image), "below" or "above" (outside the frame).
/// - align (auto, alignment): left, center or right (`auto`: the config's).
/// - width (relative): the width of the whole frame.
/// - height (auto, length): the height of the picture; the image fills it
///   (`fit: "cover"`).
/// - frame (auto, bool): `false` draws no frame.
/// - header, footer (auto, none, content): an ornament above / below the
///   caption (`auto`: the config's for that position).
/// - style (auto, int): 2014 or 2024 look for this call.
/// - config (dict): overrides of `theme.image`.
#let dnd-image(
  img,
  caption: none,
  position: "bottom",
  align: auto,
  width: 100%,
  height: auto,
  frame: auto,
  header: auto,
  footer: auto,
  style: auto,
  config: (:),
) = {
assert(
  position in ("bottom", "top", "below", "above"),
  message: "dnd-image: `position` must be \"bottom\", \"top\", \"below\" or \"above\"; got " + repr(position),
)
core.fn-wrapper(self => {
  let cfg = edition.group(self, "image", style: style, config: config)
  let fr = cfg.frame
  let cap = cfg.caption
  let inside = position in ("bottom", "top")
  let place-cfg = if inside { cap.inside } else { cap.outside }
  let cap-align = if align == auto { cap.align } else { align }
  let header = if header == auto { place-cfg.header } else { header }
  let footer = if footer == auto { place-cfg.footer } else { footer }
  let draw-frame = frame != false and fr.stroke != none

  // the caption block: header, text, footer
  let caption-block = if caption == none { none } else {
    std.align(cap-align, block(width: cap.width, {
      set std.align(cap-align)
      set text(..place-cfg.text)
      set par(justify: false)
      set text(hyphenate: false)
      if header != none { block(below: 0.45em, std.align(center, header)) }
      utils.maybe-apply-style(cap.text-style, caption)
      if footer != none { block(above: 0.45em, std.align(center, footer)) }
    }))
  }

  layout(size => {
    let total = if type(width) == ratio { size.width * (width / 100%) } else if type(width) == relative { width.length + size.width * (width.ratio / 100%) } else { width }
    // the frame box: the outer line on its edge, corner ornaments centered
    // on its corners (so they stick out by half their size)
    let corner-size = if draw-frame and fr.corner != none { measure(fr.corner) } else { (width: 0pt, height: 0pt) }
    let out = if draw-frame { calc.max(corner-size.width, corner-size.height) / 2 } else { 0pt }
    let t = if draw-frame { thickness(fr.stroke) } else { 0pt }
    let inset = if draw-frame { fr.inset } else { 0pt }
    let box-w = total - 2 * out
    let pic-w = box-w - 2 * (t + inset)

    let pic = box(width: pic-w, height: height, clip: true, {
      set image(width: 100%, height: if height == auto { auto } else { 100% }, fit: "cover")
      img
    })
    let pic-h = measure(pic).height
    let box-h = pic-h + 2 * (t + inset)
    let p0 = out + t + inset // the picture's offset in the frame

    let total-h = box-h + 2 * out
    let x0 = out
    let y0 = out
    let x1 = out + box-w
    let y1 = out + box-h
    let oi = t + (if draw-frame { fr.inner-offset } else { 0pt }) + (if draw-frame { thickness(fr.inner) } else { 0pt }) / 2

    // over the picture: a backdrop for legibility, then the caption
    let anchor = if position == "bottom" { std.bottom } else { std.top }
    let backdrop = if inside and caption-block != none {
      let b = place-cfg.backdrop
      // a color: a gradient from transparent to it, towards the caption;
      // a gradient is used as given (flipped for top captions)
      let b = if type(b) == color { gradient.linear(b.transparentize(100%), b, angle: 90deg) } else { b }
      if type(b) == gradient and position == "top" { gradient.linear(..b.stops(), angle: 270deg) } else { b }
    }
    let caption-over(fill, body) = place(top + left, dx: p0, dy: p0, box(width: pic-w, height: pic-h, place(anchor,
      block(width: 100%, fill: fill, inset: place-cfg.inset, body),
    )))

    // The picture and its backdrop, as laid out in the frame box. The
    // backdrop is sized by measuring the caption, not by laying it out
    // twice (its labels, footnotes, .. would be duplicated).
    let painting = box(width: total, height: total-h, {
      place(top + left, dx: p0, dy: p0, pic)
      if backdrop != none {
        let cap-h = measure(block(width: pic-w, inset: place-cfg.inset, caption-block)).height
        place(top + left, dx: p0, dy: p0, box(width: pic-w, height: pic-h, place(anchor, block(width: 100%, height: cap-h, fill: backdrop))))
      }
    })

    // The picture is cut to the outer line, or to the inner one (`clip:
    // "inner"`: the page shows between the lines). Typst clips only to
    // rectangles, so a shaped line is drawn filled with the painting (a tiling
    // as large as the frame box): nothing is drawn outside it.
    let clip-inner = draw-frame and fr.at("clip", default: "outer") == "inner" and fr.inner != none
    let (clip-shape, clip-r, clip-o) = if not draw-frame { ("square", 0pt, 0pt) } else if clip-inner {
      (fr.inner-shape, fr.inner-notch, oi)
    } else if fr.inset > 0pt {
      // the picture inside the lines: its own edges, with the outer corners
      (fr.shape, fr.notch, t + fr.inset)
    } else { (fr.shape, fr.notch, t / 2) }
    let shaped = clip-shape != "square" and clip-r > 0pt

    let framed = box(width: total, height: total-h, {
      if shaped {
        place(top + left, frame-curve(
          x0, y0, x1, y1, shape: clip-shape, r: clip-r, o: clip-o,
          fill: tiling(size: (total, total-h), relative: "parent", painting),
        ))
      } else {
        place(top + left, painting)
      }
      if inside and caption-block != none { caption-over(none, caption-block) }
      if draw-frame {
        if fr.inner != none {
          place(top + left, frame-curve(x0, y0, x1, y1, shape: fr.inner-shape, r: fr.inner-notch, o: oi, stroke: fr.inner))
        }
        place(top + left, frame-curve(x0, y0, x1, y1, shape: fr.shape, r: fr.notch, o: t / 2, stroke: fr.stroke))
        if fr.corner != none {
          for (x, y) in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)) {
            place(top + left, dx: x - corner-size.width / 2, dy: y - corner-size.height / 2, fr.corner)
          }
        }
      }
    })

    block(width: total, above: cfg.spacing, below: cfg.spacing, breakable: false, {
      if position == "above" and caption-block != none { block(width: 100%, below: place-cfg.gap, caption-block) }
      framed
      if position == "below" and caption-block != none { block(width: 100%, above: place-cfg.gap, caption-block) }
    })
  })
})
}
