#import "@preview/oxifmt:1.0.0": strfmt

#let _into_css_color(c) = {
  if type(c) == str {
    c
  } else if type(c) == color {
    c.to-hex()
  } else if c == none {
    "none"
  } else {
    panic(
      strfmt(
        "type of `fill` shall be either `str`, `color` or `none`, find {}",
        repr(type(c)),
      ),
    )
  }
}

/// Return a dictionary containing styles of SVG path
///
/// - scale (int, float, ratio): scale to be applied to SVG path, additional px -> pt is already considered.
/// - fill (str, color, none):
/// - fill-opacity (str, int, float, ratio):
/// - stroke (str, color, none):
/// - stroke-width (str, int, length): notice that if in length it must be a absolute length.
/// - extra (str, none):
/// -> dictionary
#let svg-path-styles(
  scale: 1.0,
  fill: "black",
  fill-opacity: "100%",
  stroke: none,
  stroke-width: "0",
  extra: "",
) = {
  assert(
    type(scale) in (int, float, ratio),
    message: "`scale` must be numeric.",
  )
  let fill = _into_css_color(fill)
  let stroke = _into_css_color(stroke)
  assert(
    type(fill-opacity) == str
      or (
        type(fill-opacity) in (ratio, int, float)
          and 0. <= float(fill-opacity)
          and float(fill-opacity) <= 1.
      ),
    message: strfmt(
      "`fill-opacity` shall be `str`, `ratio`, or a number in [0, 1], find {:?}",
      fill-opacity,
    ),
  )
  let stroke-width = if type(stroke-width) == str {
    stroke-width
  } else if type(stroke-width) in (int, float) {
    // px
    stroke-width
  } else if type(stroke-width) == length {
    stroke-width / 1pt * 1 / 0.75
  } else {
    panic(
      strfmt(
        "type of `stroke-width` shall be either `str`, `int`, `float`, or `length`, find {}",
        repr(type(stroke-width)),
      ),
    )
  }
  assert(
    type(extra) in (none, str),
    message: strfmt(
      "type of `extra` shall be `none` or `str`, find {}",
      repr(type(extra)),
    ),
  )
  (
    scale: float(scale) * 1.0 / 0.75, // additional pt -> px factor.
    fill: fill,
    fill-opacity: fill-opacity,
    stroke: stroke,
    stroke-width: stroke-width,
    extra: extra,
  )
}

#let _styles-applier(styles) = {
  let scale = styles.scale
  (template, metrics) => strfmt(
    template,
    ..svg-path-styles(),
    ..metrics
      .keys()
      .zip(
        metrics.values().map(it => it * scale),
      )
      .to-dict(),
    ..styles,
  )
}

#let _into-styles-applier(styles) = if styles == auto {
  _styles-applier(svg-path-styles())
} else if type(styles) == dictionary {
  _styles-applier(styles)
} else if type(styles) == function {
  styles
} else {
  panic(strfmt(
    "type of `styles` must be `dictionary`, `function`, or `auto`, find {}",
    repr(type(styles)),
  ))
}
