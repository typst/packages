#import "../assertations.typ"
#import "../logic/limits.typ": compute-primitive-limits
#import "../logic/process-coordinates.typ": (
  all-data-coordinates, convert-bezier-curve, convert-rect,
)
#import "../process-styles.typ": twod-ify-alignment
#import "../logic/time.typ"
#import "../logic/bezier-arc.typ": bezier-arc
#import "rect.typ": normalize-rect
#import "path.typ": path-to-curve

/// Adds an ellipse or circle to the diagram.
/// 
/// The origin coordinates as well as width and height can either be given as
/// - _data coordinates_ (`int` or `float`),
/// - or _screen coordinates_ as absolute `length` coordinates from the top left 
///   corner of the data area, in percent relative to the data area (`ratio`),
///   or a combination of the latter two (a `relative`).
///
/// This way, the ellipse function serves both for plotting and as an 
/// annotation tool.
///
///
/// In the following example, we place two ellipses in data coordinates,
/// and a third one as an annotation exactly in the middle of the diagram.
///
/// ```example
/// #lq.diagram(
///   width: 3cm, height: 3cm,
///   lq.ellipse(3, 2, width: 6, height: 4, fill: yellow),
///   lq.ellipse(5, 5, width: 4, height: 2, angle: -45deg),
///   lq.ellipse(50%, 50%, width: 45%, height: 45%, stroke: blue)[
///     Center
///   ]
/// )
/// ```
/// 
/// The following example demonstrates the difference of ellipses in data and
/// screen coordinates with regards to axis transformations. While the
/// logarithmic y-axis scaling deforms the appearance of the ellipse, an ellipse
/// defined in screen coordinates is unaffected by axis transformations.
/// ```example
/// #lq.diagram(
///   yscale: "log",
///   lq.ellipse(
///     40, 11,
///     width: 20,
///     height: 10,
///     angle: 45deg,
///     stroke: red,
///   ),
///   lq.ellipse(50%, 50%, width: 45%, height: 45%)[Center]
/// )
/// ```
#let ellipse(
  /// The x coordinate of the origin can either be given in data coordinates (`float`
  /// or `datetime`) or a screen coordinates (`ratio`, `length`, or `relative`)
  /// and must be in the same category as @ellipse.y.
  ///
  /// When the origin is given in screen coordinates, @ellipse.align can be used
  /// to control the alignment of the ellipse at the origin.
  /// -> float | relative | datetime
  x,

  /// The y coordinate of the origin. See @ellipse.x.
  /// -> float | relative | datetime
  y,

  /// The width of the ellipse can either be given in data coordinates (`float`
  /// or `duration`) or a screen coordinates (`auto`, `ratio`, `length`, or `relative`)
  /// and must be in the same category as @ellipse.height. If width and height are
  /// data coordinates, the origin must also be in data coordinates.
  ///
  /// The width can only be a `duration` if @ellipse.x is of type `datetime`.
  ///
  /// If set to `auto`, the width will be determined by the content of the ellipse.
  /// -> auto | float | relative | duration
  width: auto,

  /// The height of the ellipse. See @ellipse.width for more information.
  /// The height can only be a `duration` if @ellipse.y is of type `datetime`.
  /// If set to `auto`, the height will be determined by the content of the ellipse.
  /// -> auto | float | relative | duration
  height: auto,

  /// How to align the ellipse at the origin. If @ellipse.angle is not `0deg`, 
  /// this must be `center + horizon`.
  /// -> alignment
  align: center + horizon,

  /// How to fill the ellipse.
  /// -> none | color | gradient | tiling
  fill: none,

  /// How to stroke the ellipse.
  /// -> auto | none | stroke
  stroke: auto,

  /// How much to pad the content of the ellipse. See the built-in [`std.ellipse#inset`](https://typst.app/docs/reference/visualize/ellipse/#parameters-inset).
  /// -> relative | dictionary
  inset: 5pt,

  /// The angle of rotation of the ellipse. For any other value than `0deg`,
  /// @ellipse.align must be set to `center + horizon`.
  /// -> angle
  angle: 0deg,

  /// The legend label for this plot. See @plot.label.
  /// -> content
  label: none,

  /// Whether to clip the plot to the data area. See @plot.clip.
  /// -> bool
  clip: true,

  /// Determines the $z$ position of this plot in the order of rendered diagram
  /// objects. See @plot.z-index.
  /// -> int | float
  z-index: 2,

  /// An optional body to place inside the ellipse. If `width` and/or `height`
  /// are set to `auto`, they will adapt to the content.
  ///
  /// This is only supported if @ellipse.width and @ellipse.height are given
  /// in screen coordinates (`ratio`, `length`, or `relative`).
  /// -> any
  ..body,
) = {
  assertations.assert-no-named(body, fn: "ellipse")

  let body = body.pos().at(0, default: none)

  let datetime-axes = (:)

  if type(width) == duration {
    assert(
      type(x) == datetime,
      message: "The ellipse width can only be a duration if the x-coordinate is a datetime",
    )
    width = width.seconds()
  }

  if type(height) == duration {
    assert(
      type(y) == datetime,
      message: "The ellipse height can only be a duration if the y-coordinate is a datetime",
    )
    height = height.seconds()
  }

  if type(x) == datetime {
    x = time.to-seconds(x).first()
    datetime-axes.x = true
  }
  if type(y) == datetime {
    y = time.to-seconds(y).first()
    datetime-axes.y = true
  }
  let is-screen-coordinate(coord) = (
    type(coord) in (ratio, relative, length) or coord == auto
  )
  let is-data-coordinate(coord) = type(coord) in (int, float)

  assert(
    (is-data-coordinate(x) and is-data-coordinate(y))
      or (is-screen-coordinate(x) and is-screen-coordinate(y)),
    message: "The ellipse origin coordinates must be either both data coordinates or both screen coordinates (ratio, length, relative)",
  )
  assert(
    (is-data-coordinate(width) and is-data-coordinate(height))
      or (is-screen-coordinate(width) and is-screen-coordinate(height)),
    message: "The ellipse width and height must be either both data coordinates or both screen coordinates (ratio, length, relative)",
  )
  if angle != 0deg {
    // Otherwise the origin is not well-defined
    assert(
      align == center + horizon,
      message: "With angles other than 0deg, the alignment must be center + horizon",
    )
  }
  align = twod-ify-alignment(align)
  let xlimits
  let ylimits
  let segments
  if type(width) in (int, float) {
    // Otherwise, the ellipse is not well-defined
    assert(
      type(x) in (int, float),
      message: "Setting the ellipse width/height in terms of data coordinates is only allowed if the origin x/y coordinates are given in data coordinates",
    )
    if align.x == left {
      x += width / 2
    } else if align.x == right {
      x -= width / 2
    }
    if align.y == bottom {
      y += height / 2
    } else if align.y == top {
      y -= height / 2
    }

    segments = bezier-arc(
      origin: (x, y),
      width: width,
      height: height,
      arc: 360deg,
      rotate: angle,
    )
    let bounding-polygon = segments.map(segment => segment.first())
    xlimits = compute-primitive-limits.with(bounding-polygon.map(x => x.at(0)))
    ylimits = compute-primitive-limits.with(bounding-polygon.map(x => x.at(1)))
  } else {
    xlimits = compute-primitive-limits.with((x,))
    ylimits = compute-primitive-limits.with((y,))
  }

  (
    x: x,
    y: y,
    plot: (plot, transform) => {
      if "make-legend" in plot {
        return std.ellipse(
          width: 100%,
          height: 100%,
          fill: fill,
          stroke: stroke,
        )
      }

      if type(width) in (int, float) {
        let transformed-segments = segments.map(v => {
          if type(v.at(0)) != array { return transform-point(..v, transform) }
          return convert-bezier-curve(v, transform)
        })

        place(
          std.curve(
            ..path-to-curve(
              closed: true,
              ..transformed-segments,
            ),
            fill: fill,
            stroke: stroke,
          ),
        )
      } else {
        let dx = x
        if type(dx) in (int, float) { dx = transform(dx, 1).at(0) }
        let dy = y
        if type(dy) in (int, float) { dy = transform(1, dy).at(1) }

        let ellipse = std.ellipse(
          fill: fill,
          stroke: stroke,
          inset: inset,
          width: width,
          height: height,
          body,
        )

        (ellipse, dx, dy) = normalize-rect(ellipse, dx: dx, dy: dy)
        place(dx: dx, dy: dy, std.rotate(
          angle,
          origin: center + horizon,
          place(align, ellipse),
        ))
      }
    },
    xlimits: xlimits,
    ylimits: ylimits,
    label: label,
    datetime: datetime-axes,
    legend: true,
    clip: clip,
    z-index: z-index,
  )
}
