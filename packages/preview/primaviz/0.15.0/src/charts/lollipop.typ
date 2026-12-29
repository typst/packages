// lollipop.typ - Lollipop charts (vertical and horizontal)
#import "../theme.typ": _resolve-ctx, get-color
#import "../util.typ": normalize-data
#import "../validate.typ": validate-simple-data
#import "../primitives/frame.typ": cartesian-frame
#import "../primitives/axes.typ": value-axis, baseline-axis, category-axis, fit-label-size, value-text
#import "../primitives/layout.typ": resolve-size, pin
#import "../primitives/paths.typ": place-dot
#import "../primitives/row-chart.typ": row-chart

/// Renders a vertical lollipop chart with a thin stem and circle dot per category.
///
/// A lollipop chart is like a bar chart but uses a thin line (stem) capped by a
/// filled circle (dot) instead of a filled bar. Useful for ranked or comparison data
/// where a cleaner look is desired.
///
/// - data (dictionary, array): Label-value pairs as dict or array of tuples
/// - width (auto, length, ratio, relative): Chart width
/// - height (auto, length, ratio, relative): Chart height
/// - dot-size (length): Diameter of the dot at the end of each stem
/// - stem-width (auto, length): Thickness of the stem line; `auto` uses the theme's `stroke-thick`
/// - title (none, content): Optional chart title
/// - subtitle (none, content): Optional subtitle below the title
/// - show-values (bool): Display value labels above dots
/// - x-label (none, content): X-axis title
/// - y-label (none, content): Y-axis title
/// - annotations (none, array): Optional annotation descriptors
/// - theme (none, dictionary): Theme overrides
/// -> content
#let lollipop-chart(
  data,
  width: auto,
  height: auto,
  dot-size: 8pt,
  stem-width: auto,
  title: none,
  subtitle: none,
  show-values: true,
  x-label: none,
  y-label: none,
  annotations: none,
  theme: none,
) = context {
  layout(size => {
  validate-simple-data(data, "lollipop-chart")
  let t = _resolve-ctx(theme)
  let stem-width = if stem-width == auto { t.stroke-thick } else { stem-width }
  let norm = normalize-data(data)
  let (labels, values) = (norm.labels, norm.values)
  if values.len() == 0 { return }
  let (width, height) = resolve-size(width, height, size, n: values.len(), theme: t)
  let strs = if show-values { values.map(v => value-text(v, t)) }

  cartesian-frame(width, height, t,
    x: category-axis(labels, title: x-label),
    y: baseline-axis(calc.min(0, ..values), calc.max(0, ..values), y-label, pad: if show-values { 1.2 * t.value-label-size + dot-size / 2 + t.label-offset } else { dot-size / 2 }),
    baseline: (y: 0), annotations: annotations, title: title, subtitle: subtitle,
    reserve: (top: if show-values { t.value-label-size + t.label-offset } else { 0pt }),
    p => {
      let (px, py) = (p.px, p.py)
      let vsize = if show-values { fit-label-size(strs, p.X.pitch, t.value-label-size) }
      for (i, val) in values.enumerate() {
        let (cx, y-end, color) = (px(i), py(val), get-color(t, i))
        place(left + top, line(start: (cx, py(0)), end: (cx, y-end), stroke: color + stem-width))
        place-dot(cx, y-end, dot-size / 2, fill: color)
        if vsize != none {
          let above = val >= 0
          place(left + top, dx: cx - p.X.pitch / 2, dy: y-end + (if above { -1 } else { 1 }) * (dot-size / 2 + t.label-offset),
            pin(width: p.X.pitch, align: center + if above { bottom } else { top },
              text(size: vsize, fill: t.text-color)[#strs.at(i)]))
        }
      }
    },
  )
  })
}

/// Renders a horizontal lollipop chart with category labels on the y-axis.
///
/// Like a horizontal bar chart but uses a thin line (stem) from the y-axis and a
/// filled circle (dot) at the value endpoint. Every row is labelled: `height: auto`
/// grows the chart with the number of rows; a fixed height shrinks the labels to the
/// theme's `category-label-min-size` (5pt unless set) and thins them only below that.
///
/// - data (dictionary, array): Label-value pairs as dict or array of tuples
/// - width (auto, length, ratio, relative): Chart width
/// - height (auto, length, ratio, relative): Chart height; `auto` gives every row room for its label
/// - dot-size (length): Diameter of the dot at the end of each stem
/// - stem-width (auto, length): Thickness of the stem line; `auto` uses the theme's `stroke-thick`
/// - title (none, content): Optional chart title
/// - subtitle (none, content): Optional subtitle below the title
/// - show-values (bool): Display value labels beside dots
/// - x-label (none, content): X-axis title
/// - y-label (none, content): Y-axis title
/// - annotations (none, array): Optional annotation descriptors
/// - theme (none, dictionary): Theme overrides
/// -> content
#let horizontal-lollipop-chart(
  data,
  width: auto,
  height: auto,
  dot-size: 8pt,
  stem-width: auto,
  title: none,
  subtitle: none,
  show-values: true,
  x-label: none,
  y-label: none,
  annotations: none,
  theme: none,
) = context {
  layout(size => {
  validate-simple-data(data, "horizontal-lollipop-chart")
  let t = _resolve-ctx(theme)
  let stem-width = if stem-width == auto { t.stroke-thick } else { stem-width }
  let norm = normalize-data(data)
  if norm.values.len() == 0 { return }
  row-chart(norm.labels, norm.values, width, height, size, t,
    title: title, subtitle: subtitle, x-label: x-label, y-label: y-label, annotations: annotations,
    show-values: show-values, reach: dot-size / 2,
    (i, y, x-from, x-to, color, row-h) => {
      place(left + top, line(start: (x-from, y), end: (x-to, y), stroke: color + stem-width))
      place-dot(x-to, y, dot-size / 2, fill: color)
    },
  )
  })
}
