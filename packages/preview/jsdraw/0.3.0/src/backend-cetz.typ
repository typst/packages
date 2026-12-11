// CeTZ backend: every jsdraw command becomes the equivalent CeTZ primitive.
// Command format: see js/shim.js (flat arrays, world coordinates).
#import "@preview/cetz:0.5.3"
#import "common.typ": stroke-of, fill-of, draw-labels, draw-marker

#let _arc-mode = (open: "OPEN", pie: "PIE", chord: "CLOSE")
#let _rule = (nonzero: "non-zero", evenodd: "even-odd")

// Pairs (x, y) from a flat coordinate array.
#let _pairs(a) = a.chunks(2)

// One subpath [closed, sx, sy, "L", x, y, "Q", ..., "C", ...] as CeTZ elements (for merge-path).
#let _subpath(sub) = {
  import cetz.draw: *
  let cur = (sub.at(1), sub.at(2))
  let i = 3
  let n = sub.len()
  while i < n {
    let k = sub.at(i)
    if k == "L" {
      let p = (sub.at(i + 1), sub.at(i + 2))
      line(cur, p)
      cur = p
      i += 3
    } else if k == "Q" {
      let p = (sub.at(i + 3), sub.at(i + 4))
      bezier(cur, p, (sub.at(i + 1), sub.at(i + 2)))
      cur = p
      i += 5
    } else {
      let p = (sub.at(i + 5), sub.at(i + 6))
      bezier(cur, p, (sub.at(i + 1), sub.at(i + 2)), (sub.at(i + 3), sub.at(i + 4)))
      cur = p
      i += 7
    }
  }
}

/// `keep` (optional, pick mode): (cmds: (bool, ..), labels: (bool, ..)); hidden elements keep their
/// bounds, so the figure has exactly the same size and position.
#let render-cetz(fig, unit: 1cm, scope: (:), keep: none, marker: none) = {
  let label-scope = scope
  let styles = fig.styles.map(s => (stroke: stroke-of(s), fill: fill-of(s), fill-rule: _rule.at(s.rule)))
  cetz.canvas(length: unit, {
    import cetz.draw: *
    for (ci, c) in fig.cmds.enumerate() {
      let k = c.at(0)
      let st = styles.at(c.at(1))
      let el = if k == "L" {
        line(.._pairs(c.slice(3)), close: c.at(2) == 1, stroke: st.stroke, fill: st.fill, fill-rule: st.fill-rule)
      } else if k == "R" {
        rect((c.at(2), c.at(3)), (c.at(4), c.at(5)), stroke: st.stroke, fill: st.fill)
      } else if k == "E" {
        circle((c.at(2), c.at(3)), radius: (c.at(4), c.at(5)), stroke: st.stroke, fill: st.fill)
      } else if k == "A" {
        arc((c.at(2), c.at(3)), start: c.at(5) * 1deg, delta: c.at(6) * 1deg, radius: c.at(4),
          mode: _arc-mode.at(c.at(7)), anchor: "origin", stroke: st.stroke, fill: st.fill)
      } else if k == "B" {
        let p = _pairs(c.slice(2))
        if p.len() == 3 { bezier(p.at(0), p.at(2), p.at(1), stroke: st.stroke, fill: st.fill) }
        else { bezier(p.at(0), p.at(3), p.at(1), p.at(2), stroke: st.stroke, fill: st.fill) }
      } else if k == "P" {
        merge-path(join: false, stroke: st.stroke, fill: st.fill, fill-rule: st.fill-rule, {
          for sub in c.at(2) {
            merge-path(close: sub.at(0) == 1, _subpath(sub))
          }
        })
      } else {
        panic("jsdraw: unknown command type " + repr(k))
      }
      if keep == none or keep.cmds.at(ci) { el } else { hide(el, bounds: true) }
    }
    // Labels are always drawn above the geometry (same as the SVG backend).
    draw-labels(cetz, fig.labels, label-scope, keep: if keep == none { none } else { keep.labels })
    draw-marker(cetz, fig, marker)
  })
}
