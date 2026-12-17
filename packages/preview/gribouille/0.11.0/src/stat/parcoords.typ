///! Parallel-coordinates statistic: wide rows to one path per row.
///!
///! Each input row becomes one path across the listed variables. Every
///! variable is rescaled over the whole panel, so the paths are comparable on
///! one y axis, and the variable names become a discrete `x`. Pair with
///! \@geom-path.

#import "../utils/aes-resolve.typ": stat-output-mapping
#import "../utils/types.typ": parse-number
#import "../utils/errors.typ": fail-enum, fail-type, fail-unknown-column
#import "../utils/group.typ": group-key
#import "../data.typ": column-names

#let _SCALES = ("uniminmax", "std", "none")

// Mean, sample standard deviation, minimum and maximum of a variable's
// numeric cells.
#let _summary(values) = {
  let n = values.len()
  if n == 0 { return none }
  let mean = values.sum() / n
  let sd = if n > 1 {
    calc.sqrt(values.map(v => calc.pow(v - mean, 2)).sum() / (n - 1))
  } else {
    0
  }
  (mean: mean, sd: sd, lo: calc.min(..values), hi: calc.max(..values))
}

// A constant variable has no spread to rescale: it sits mid-range under
// `uniminmax` and on the centre under `std`.
#let _rescale(v, s, method) = {
  if method == "none" { return v }
  if method == "std" {
    return if s.sd == 0 { 0.0 } else { (v - s.mean) / s.sd }
  }
  if s.hi == s.lo { 0.5 } else { (v - s.lo) / (s.hi - s.lo) }
}

// `vars` has no default: the constructor runs bare to read its parameter
// defaults, so a missing `vars` is reported by `setup` instead.
#let _check-vars(vars) = {
  if type(vars) != array or vars.len() < 2 or vars.any(v => type(v) != str) {
    fail-type(
      "stat-parcoords",
      "vars",
      vars,
      "an array of at least two column names",
    )
  }
}

/// Parallel-coordinates statistic: one path per row across several columns.
///
/// Reads the columns named in `vars` and emits one point per row and variable: `x` is the variable name, `y` the rescaled value, and `group` the row number, so one `geom-path` draws one path per row. Every other column of the row is kept, so `colour` can map to a column that is not a variable. A missing or non-numeric cell drops that point and joins its neighbours. The rescaling is computed over the whole panel, not per colour group. A discrete axis lists its levels alphabetically, so give the x scale `limits: vars` to keep the variables in the order you wrote them.
///
/// - vars: Names of the columns to put on the x axis (at least two). Required.
/// - scale: How each variable is rescaled. `"uniminmax"` maps its minimum to 0 and its maximum to 1. `"std"` subtracts the mean and divides by the sample standard deviation. `"none"` keeps the raw values.
///
/// Returns: Statistic object with `name: "parcoords"`, consumed by geom layers (usually `geom-path`).
///
/// See also: `geom-path`, `stat-connect`.
///
/// Three measurements of two species, one path per observation.
///
/// ```typst
/// #let d = (
///   (len: 5.1, wid: 3.5, ht: 1.4, sp: "a"),
///   (len: 4.9, wid: 3.0, ht: 1.4, sp: "a"),
///   (len: 4.7, wid: 3.2, ht: 1.3, sp: "a"),
///   (len: 7.0, wid: 3.2, ht: 4.7, sp: "b"),
///   (len: 6.4, wid: 3.2, ht: 4.5, sp: "b"),
///   (len: 6.9, wid: 3.1, ht: 4.9, sp: "b"),
/// )
/// #let vars = ("len", "wid", "ht")
/// #plot(
///   data: d,
///   mapping: aes(colour: "sp"),
///   layers: (geom-path(stat: stat-parcoords(vars: vars)),),
///   scales: scales(x: scale-discrete(limits: vars)),
///   width: 10cm,
///   height: 6cm,
/// )
/// ```
#let stat-parcoords(vars: none, scale: "uniminmax") = {
  if vars != none { _check-vars(vars) }
  if type(scale) != str or scale not in _SCALES {
    fail-enum("stat-parcoords", "scale", scale, _SCALES)
  }
  (kind: "stat", name: "parcoords", params: (vars: vars, scale: scale))
}

// Panel-level pass: the per-variable summaries every group is rescaled with.
#let setup(data, mapping, params: (:)) = {
  let vars = params.at("vars", default: none)
  _check-vars(vars)
  let columns = column-names(data)
  for v in vars {
    if columns.len() > 0 and v not in columns {
      fail-unknown-column("stat-parcoords", "vars", v, columns)
    }
  }
  let summaries = (:)
  for v in vars {
    let cells = data
      .map(r => parse-number(r.at(v, default: none)))
      .filter(c => c != none)
    summaries.insert(v, _summary(cells))
  }
  params + (summaries: summaries)
}

#let apply(data, mapping, params: (:)) = {
  let new-mapping = stat-output-mapping(
    mapping,
    (x: "x", y: "y", group: "group"),
  )
  let vars = params.at("vars", default: ())
  let method = params.at("scale", default: "uniminmax")
  let summaries = params.at("summaries", default: (:))
  let out = ()
  // One partition per colour or group value reaches `apply`, so the partition
  // key keeps the row numbers of different partitions apart.
  let prefix = if data.len() > 0 {
    group-key(data.first(), mapping)
  } else {
    ""
  }
  for (i, row) in data.enumerate() {
    let id = prefix + ":" + str(i)
    for v in vars {
      let cell = parse-number(row.at(v, default: none))
      if cell == none { continue }
      out.push(
        row
          + (
            x: v,
            y: _rescale(cell, summaries.at(v), method),
            group: id,
          ),
      )
    }
  }
  (data: out, mapping: new-mapping)
}
