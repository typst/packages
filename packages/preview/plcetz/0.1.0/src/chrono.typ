// Timing diagrams (chronograms), to be drawn inside a CeTZ `canvas`.
//
// `track` and `ramp` return a dictionary describing one signal. They draw nothing.
// `chronogram` draws an array of signals, one below the other, on a shared time
// axis.

#import "@preview/cetz:0.5.3": draw

/// Describe a binary signal.
/// - label: content shown to the right of the signal.
/// - samples: array of 0 and 1, one per time slot. All slots have the same width.
/// - color: color of the line and of the label.
#let track(label, samples, color: black) = (
  kind: "digital",
  label: label,
  samples: samples,
  color: color,
)

/// Describe a signal made of straight segments, such as the elapsed time of a
/// timer.
/// - label: content shown to the right of the signal.
/// - points: array of (t, v) pairs, both from 0 to 1: t is a fraction of the width
///   and v a fraction of the height. Two points with the same t draw a vertical
///   edge.
/// - color: color of the line and of the label.
/// - ref: `none`, or a (v, label) pair that draws a dotted horizontal line at v with
///   its label on the left.
#let ramp(label, points, color: black, ref: none) = (
  kind: "ramp",
  label: label,
  points: points,
  color: color,
  ref: ref,
)

/// Draw signals one below the other on a shared time axis.
/// - origin: (x, y) of the left end of the first signal, at level 0.
/// - tracks: array of `track` and `ramp` signals, from top to bottom.
/// - width: length of the signals.
/// - track-h: vertical distance between two signals.
/// - amp: height of level 1 above level 0.
/// - guides: array of fractions of the width, from 0 to 1. A dashed vertical line is
///   drawn at each.
/// - time: label of the time axis, or `none` to leave out the axis.
#let chronogram(origin, tracks, width: 6, track-h: 1.3, amp: 0.6, guides: (), time: [time]) = {
  import draw: *
  let (x0, y0) = origin
  let n = tracks.len()

  // Time axis, above the first track.
  if time != none {
    let ya = y0 + amp + 0.5
    line((x0, ya), (x0 + width + 0.6, ya), mark: (end: ">"))
    content((x0 + width + 0.7, ya), anchor: "west", time)
  }

  // Dashed vertical guides across all signals.
  let ybot = y0 - (n - 1) * track-h - 0.2
  let ytop = y0 + amp + 0.5
  for f in guides {
    line((x0 + f * width, ytop), (x0 + f * width, ybot), stroke: (dash: "dashed", paint: gray))
  }

  for (j, tr) in tracks.enumerate() {
    let base = y0 - j * track-h
    let kind = tr.kind
    // Dotted reference line.
    if kind == "ramp" and tr.ref != none {
      let (rv, rlabel) = tr.ref
      line(
        (x0, base + rv * amp),
        (x0 + width, base + rv * amp),
        stroke: (dash: "dotted", paint: gray),
      )
      content((x0 - 0.25, base + rv * amp), anchor: "east", text(size: 0.75em, fill: gray, rlabel))
    }
    let pts = ()
    if kind == "ramp" {
      for (t, v) in tr.points { pts.push((x0 + t * width, base + v * amp)) }
    } else {
      let m = tr.samples.len()
      let dt = width / m
      for (i, s) in tr.samples.enumerate() {
        let y = base + s * amp
        pts.push((x0 + i * dt, y))
        pts.push((x0 + (i + 1) * dt, y))
      }
    }
    line(..pts, stroke: tr.color)
    content((x0 + width + 0.3, base + amp / 2), anchor: "west", text(fill: tr.color, tr.label))
  }
}
