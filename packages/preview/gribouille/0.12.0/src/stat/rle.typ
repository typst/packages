///! Run-length statistic: collapse runs of a repeated value into rect rows.
///!
///! Mirrors ggh4x's `stat_rle`. Rows are sorted by `x`, consecutive rows that
///! carry the same `label` value form one run, and each run becomes one row
///! spanning `xmin` to `xmax` over the full panel height, ready for
///! \@geom-rect.

#import "../utils/aes-resolve.typ": stat-output-mapping
#import "../utils/types.typ": is-missing, parse-number
#import "../utils/errors.typ": fail-enum, fail-type

// Distance between two neighbouring positions, used to give the outer runs
// an extent. A single position has no neighbour, so it gets a unit width.
#let _end-gap(xs, at-end) = {
  let n = xs.len()
  if n < 2 { return 1 }
  if at-end { xs.at(n - 1) - xs.at(n - 2) } else { xs.at(1) - xs.at(0) }
}

/// Run-length statistic: one rect row per run of equal values.
///
/// Consumes `x` and `label`. `x` must be numeric or a date: a row with a categorical `x` is dropped. Rows are sorted by `x`, and consecutive rows with the same `label` value form a run. Each output row holds the run's extent in `xmin` and `xmax`, the full panel height in `ymin` and `ymax`, the run's value in `_value`, its number of rows in `_length`, and a `group` column that numbers the runs. A row whose `label` is missing ends the run in progress and yields no output row. Map `fill` to `after-stat("_value")` to colour the runs by their value, and pair the stat with `geom-rect`.
///
/// - align: Where a run's edges fall. `"center"` puts the boundary between two runs half way between the last `x` of one and the first `x` of the next, and extends the outer runs by half the nearest gap. `"start"` starts a run at its first `x` and ends it at the first `x` of the next run, so the last run ends one gap after its last `x`.
/// - keep: Which run values to output. `auto` keeps every run. Any other value keeps the runs with that value, and an array keeps the runs whose value is in it. For example, `keep: true` leaves the stretches where a condition holds.
///
/// Returns: Statistic object with `name: "rle"`, consumed by geom layers (usually `geom-rect`). A layer that draws only these rects trains no `y` axis, so pair it with a layer that maps `y`.
///
/// See also: `geom-rect`, `stat-difference`, `after-stat`.
///
/// Shade the stretches of a series that stay above a threshold.
///
/// ```typst
/// #let d = range(1, 25).map(i => {
///   let y = calc.sin(i * 0.6)
///   (x: i, y: y, high: y > 0.3)
/// })
/// #plot(
///   data: d,
///   mapping: aes(x: "x"),
///   layers: (
///     geom-rect(
///       mapping: aes(label: "high"),
///       stat: stat-rle(keep: true),
///       fill: rgb("#fdb863"),
///       alpha: 0.5,
///     ),
///     geom-line(mapping: aes(y: "y")),
///   ),
///   width: 12cm,
///   height: 6cm,
/// )
/// ```
///
/// Colour every run by its value and start each run at its first `x`.
///
/// ```typst
/// #let d = range(1, 13).map(i => (
///   x: i,
///   season: ("winter", "spring", "summer", "autumn").at(calc.quo(i - 1, 3)),
///   temp: 10 + 8 * calc.sin(i * 0.52),
/// ))
/// #plot(
///   data: d,
///   mapping: aes(x: "x", label: "season"),
///   layers: (
///     geom-rect(
///       mapping: aes(fill: after-stat("_value")),
///       stat: stat-rle(align: "start"),
///       alpha: 0.6,
///     ),
///     geom-line(mapping: aes(y: "temp")),
///   ),
///   width: 12cm,
///   height: 3cm,
/// )
/// ```
#let stat-rle(align: "center", keep: auto) = {
  if type(align) != str or align not in ("center", "start") {
    fail-enum("stat-rle", "align", align, ("center", "start"))
  }
  (kind: "stat", name: "rle", params: (align: align, keep: keep))
}

#let apply(data, mapping, params: (:)) = {
  let new-mapping = stat-output-mapping(
    mapping,
    (
      x: "x",
      xmin: "xmin",
      xmax: "xmax",
      ymin: "ymin",
      ymax: "ymax",
      group: "group",
    ),
  )
  if mapping == none { return (data: (), mapping: new-mapping) }
  let x-col = mapping.at("x", default: none)
  let label-col = mapping.at("label", default: none)
  if x-col == none or label-col == none {
    return (data: (), mapping: new-mapping)
  }

  let pts = data
    .map(r => (x: parse-number(r.at(x-col, default: none)), row: r))
    .filter(p => p.x != none)
    .sorted(key: p => p.x)
  if pts.len() == 0 { return (data: (), mapping: new-mapping) }

  // Split into runs of equal value. A missing value closes the run and
  // opens a gap, so it never joins the runs on either side.
  let runs = ()
  for (i, p) in pts.enumerate() {
    let v = p.row.at(label-col, default: none)
    if is-missing(v) { v = none }
    let last = runs.len() - 1
    if i > 0 and runs.at(last).value == v {
      runs.at(last).last = i
    } else {
      runs.push((value: v, first: i, last: i))
    }
  }

  let xs = pts.map(p => p.x)
  let align = params.at("align", default: "center")
  let keep = params.at("keep", default: auto)
  let wanted = if keep == auto {
    none
  } else if type(keep) == array {
    keep
  } else {
    (keep,)
  }
  let keeps = v => v != none and (wanted == none or v in wanted)

  let rows = ()
  for (ri, run) in runs.enumerate() {
    if not keeps(run.value) { continue }
    let first-x = xs.at(run.first)
    let last-x = xs.at(run.last)
    let prev = if ri > 0 { runs.at(ri - 1) } else { none }
    let next = if ri < runs.len() - 1 { runs.at(ri + 1) } else { none }
    let (x0, x1) = if align == "start" {
      (
        first-x,
        if next != none {
          xs.at(next.first)
        } else {
          last-x + _end-gap(xs, true)
        },
      )
    } else {
      (
        if prev != none {
          (xs.at(prev.last) + first-x) / 2
        } else {
          first-x - _end-gap(xs, false) / 2
        },
        if next != none {
          (last-x + xs.at(next.first)) / 2
        } else {
          last-x + _end-gap(xs, true) / 2
        },
      )
    }
    rows.push((
      x: (x0 + x1) / 2,
      xmin: x0,
      xmax: x1,
      ymin: -float.inf,
      ymax: float.inf,
      _value: run.value,
      _length: run.last - run.first + 1,
      group: str(ri),
    ))
  }
  (data: rows, mapping: new-mapping)
}
