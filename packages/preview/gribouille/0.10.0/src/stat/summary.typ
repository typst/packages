///! Summary statistic backing \@geom-pointrange and friends.
///!
///! Reduces the y values of every distinct x level (or the x values of every
///! y level, or both axes of a whole group for `axis: "centroid"`) to a centre
///! and a band, using one of the summary helpers in `src/utils/summaries.typ`.

#import "../utils/types.typ": axis-discrete, is-missing, level-key, parse-number
#import "../utils/summaries.typ": _apply-summary, check-weighted-fun
#import "../utils/errors.typ": fail, fail-enum
#import "../utils/group.typ": group-aesthetics

/// Per-axis reduction to a central value and an uncertainty band.
///
/// The output shape is controlled by `axis`:
///
/// - `"y"` — bucket rows by their raw `x` value and emit one `(x, y, ymin, ymax)` row per bucket.
/// - `"x"` — transpose: bucket rows by their raw `y` value and emit one `(x, xmin, xmax, y)` row per bucket.
/// - `"both"` (default) — bucket rows by their raw `x` value as with `"y"`, and also set `xmin = xmax` to the bucket's parsed `x` whenever it is numeric, so horizontal-error geoms still find valid keys.
/// - `"centroid"` — reduce `x` and `y` separately over each group and emit one bivariate row `(x, y, xmin, xmax, ymin, ymax)` per group, for example a mean and standard deviation cross per species. Both `x` and `y` must be numeric.
///
/// `fun` accepts a string name dispatched through `summarise` (`"mean-se"`, `"mean-cl-normal"`, `"mean-cl-boot"`, `"mean-sd"`, `"median-hilow"`, `"mean"`, `"median"`, `"quantile"`, `"quantiles"`) or a Typst callable of the form `(values, ..fun-args) -> (y, ymin, ymax)`. With a `weight` mapping, `mean`, `mean-se`, `mean-sd`, and `mean-cl-normal` use the weights, and the other named helpers fail. A callable then receives the weights as `weights:`, so it must accept `weights` or a sink such as `..args`.
///
/// - fun: Summary helper name or callable returning `(y, ymin, ymax)`.
/// - fun-args: Keyword arguments forwarded to the helper or callable, for example `(multiplier: 2)` for `mean-se` or `(conf: 0.5)` for `median-hilow`.
/// - axis: Output axis: `"both"` (default), `"x"`, `"y"`, or `"centroid"`.
///
/// Returns: Statistic object with `name: "summary"`, consumed by geom layers.
///
/// See also: `stat-summary-bin`, `stat-boxplot`.
///
/// Mean and standard-error summary per group, drawn as a line and ribbon stack.
///
/// ```typst
/// #let d = ()
/// #for grp in ("a", "b", "c") {
///   for i in range(20) {
///     d.push((grp: grp, y: calc.sin(i) + i / 10))
///   }
/// }
/// #plot(
///   data: d,
///   mapping: aes(x: "grp", y: "y"),
///   layers: (
///     geom-line(stat: stat-summary(fun: "mean-se")),
///     geom-ribbon(stat: stat-summary(fun: "mean-se"), alpha: 0.5),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
///
/// `stat: "summary"` is equivalent to `stat: stat-summary()` with defaults (`fun: "mean-se"`). Use the constructor to choose a different reducer or pass `fun-args`.
///
/// ```typst
/// #let d = ()
/// #for grp in ("a", "b", "c") {
///   for i in range(20) {
///     d.push((grp: grp, y: calc.sin(i) + i / 10))
///   }
/// }
/// #plot(
///   data: d,
///   mapping: aes(x: "grp", y: "y"),
///   layers: (
///     geom-pointrange(
///       size: 3pt,
///       stat: stat-summary(fun: "median-hilow", fun-args: (conf: 0.5)),
///     ),
///   ),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let stat-summary(fun: "mean-se", fun-args: (:), axis: "both") = (
  kind: "stat",
  name: "summary",
  params: (fun: fun, "fun-args": fun-args, axis: axis),
)

#let _pass-aesthetics = group-aesthetics + ("label",)

#let _with-pass(target, mapping) = {
  for aes in _pass-aesthetics {
    let col = mapping.at(aes, default: none)
    if col != none { target.insert(aes, col) }
  }
  target
}

#let _weights-of(data, weight-col) = {
  if weight-col == none { return none }
  data.map(r => r.at(weight-col, default: none))
}

#let _bivariate-row(data, x-col, y-col, fun, fun-args, mapping, weight-col) = {
  let bmap = _with-pass(
    (x: "x", y: "y", xmin: "xmin", xmax: "xmax", ymin: "ymin", ymax: "ymax"),
    mapping,
  )
  let rows = data.filter(r => (
    parse-number(r.at(x-col, default: none)) != none
      and parse-number(r.at(y-col, default: none)) != none
  ))
  if rows.len() == 0 { return (data: (), mapping: bmap) }
  let weights = _weights-of(rows, weight-col)
  let sx = _apply-summary(
    "stat-summary",
    fun,
    rows.map(r => r.at(x-col)),
    fun-args: fun-args,
    weights: weights,
  )
  let sy = _apply-summary(
    "stat-summary",
    fun,
    rows.map(r => r.at(y-col)),
    fun-args: fun-args,
    weights: weights,
  )
  if sx.y == none or sy.y == none { return (data: (), mapping: bmap) }
  (
    data: (
      (
        x: sx.y,
        y: sy.y,
        xmin: sx.ymin,
        xmax: sx.ymax,
        ymin: sy.ymin,
        ymax: sy.ymax,
      ),
    ),
    mapping: bmap,
  )
}

#let _bucket-by(data, key-col, discrete) = {
  let buckets = (:)
  let order = ()
  // A missing cell is the missing level of a discrete column. On a continuous one
  // it has no position, so its row is left out.
  for row in data {
    let v = row.at(key-col, default: none)
    if is-missing(v) and not discrete { continue }
    let key = level-key(v)
    if key in buckets {
      let bucket = buckets.at(key)
      bucket.push(row)
      buckets.insert(key, bucket)
    } else {
      buckets.insert(key, (row,))
      order.push(key)
    }
  }
  (buckets: buckets, order: order)
}

#let apply(data, mapping, params: (:)) = {
  let base-mapping = (x: "x", y: "y", ymin: "ymin", ymax: "ymax")
  if mapping == none { return (data: (), mapping: base-mapping) }
  check-weighted-fun(
    "stat-summary",
    params.at("fun", default: "mean-se"),
    mapping.at("weight", default: none),
  )
  let x-col = mapping.at("x", default: none)
  let y-col = mapping.at("y", default: none)
  if x-col == none or y-col == none {
    return (data: (), mapping: base-mapping)
  }
  if data.len() == 0 { return (data: (), mapping: base-mapping) }

  let fun = params.at("fun", default: "mean-se")
  let fun-args = params.at("fun-args", default: (:))
  let axis = params.at("axis", default: "both")
  let axes = ("both", "x", "y", "centroid")
  if not axes.contains(axis) {
    fail-enum("stat-summary", "axis", axis, axes)
  }
  let weight-col = mapping.at("weight", default: none)

  if axis == "centroid" {
    for col in (x-col, y-col) {
      let cells = data
        .map(r => r.at(col, default: none))
        .filter(v => not is-missing(v))
      if cells.len() > 0 and cells.all(v => parse-number(v) == none) {
        fail(
          "stat-summary",
          "axis \"centroid\" needs numeric x and y; column \""
            + str(col)
            + "\" holds "
            + repr(cells.first()),
          hint: "Use `axis: \"y\"` for one summary per discrete x value.",
        )
      }
    }
    return _bivariate-row(
      data,
      x-col,
      y-col,
      fun,
      fun-args,
      mapping,
      weight-col,
    )
  }

  if axis == "x" {
    let xmap = (x: "x", y: "y", xmin: "xmin", xmax: "xmax")
    xmap = _with-pass(xmap, mapping)
    let bucketed = _bucket-by(
      data,
      y-col,
      axis-discrete(params.at("discrete", default: none), "y", data, y-col),
    )
    let out = ()
    for key in bucketed.order {
      let rows = bucketed.buckets.at(key)
      let xs = rows.map(r => r.at(x-col, default: none))
      let weights = _weights-of(rows, weight-col)
      let summary = _apply-summary(
        "stat-summary",
        fun,
        xs,
        fun-args: fun-args,
        weights: weights,
      )
      if summary.y == none { continue }
      let raw-y = rows.first().at(y-col, default: none)
      let parsed-y = parse-number(raw-y)
      let y-value = if parsed-y != none { parsed-y } else { raw-y }
      out.push((
        x: summary.y,
        xmin: summary.ymin,
        xmax: summary.ymax,
        y: y-value,
      ))
    }
    return (data: out, mapping: xmap)
  }

  // Per-x bucket path. Buckets are emitted in first-appearance order so the
  // downstream x scale keeps the input's level ordering.
  let out-mapping = base-mapping
  out-mapping = _with-pass(out-mapping, mapping)
  let emit-x-band = axis == "both"
  if emit-x-band {
    out-mapping.insert("xmin", "xmin")
    out-mapping.insert("xmax", "xmax")
  }
  let bucketed = _bucket-by(
    data,
    x-col,
    axis-discrete(params.at("discrete", default: none), "x", data, x-col),
  )
  let out = ()
  for key in bucketed.order {
    let rows = bucketed.buckets.at(key)
    let ys = rows.map(r => r.at(y-col, default: none))
    let weights = _weights-of(rows, weight-col)
    let summary = _apply-summary(
      "stat-summary",
      fun,
      ys,
      fun-args: fun-args,
      weights: weights,
    )
    if summary.y == none { continue }

    let raw-x = rows.first().at(x-col, default: none)
    let parsed-x = parse-number(raw-x)
    let x-value = if parsed-x != none { parsed-x } else { raw-x }

    let row = (
      x: x-value,
      y: summary.y,
      ymin: summary.ymin,
      ymax: summary.ymax,
    )
    if emit-x-band and parsed-x != none {
      row.insert("xmin", parsed-x)
      row.insert("xmax", parsed-x)
    }
    out.push(row)
  }

  (data: out, mapping: out-mapping)
}
