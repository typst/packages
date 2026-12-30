#import "geom.typ": clip-rect, clip-diamond, clip-ellipse, clip-triangle
#import "heads.typ": head-mark
#import "heads_crow.typ": crow-mark
#import "shape_person.typ": couple-sign

#let draw-edge(e, by-id) = {
  let from-id = e.at("from")
  let to-id = e.at("to")

  if from-id == to-id or not (from-id in by-id) or not (to-id in by-id) {
    []
  } else {
    let from = by-id.at(from-id)
    let to = by-id.at(to-id)
    let cx1 = from.at("x") + from.at("w") / 2
    let cy1 = from.at("y") + from.at("h") / 2
    let cx2 = to.at("x") + to.at("w") / 2
    let cy2 = to.at("y") + to.at("h") / 2
    // Bend points (`via`, board pixels) route a line around other nodes; the
    // line leaves and enters the end nodes toward the nearest bend.
    let via = e.at("via", default: ())
    let (fx, fy) = if via.len() > 0 { (via.first().at(0), via.first().at(1)) } else { (cx2, cy2) }
    let (tx, ty) = if via.len() > 0 { (via.last().at(0), via.last().at(1)) } else { (cx1, cy1) }
    let clip(n) = {
      let outline = n.at("outline", default: "box")
      if outline == "diamond" { clip-diamond } else if outline == "ellipse" { clip-ellipse } else if outline == "triangle" { clip-triangle } else { clip-rect }
    }
    let start = clip(from)(cx1, cy1, from.at("w"), from.at("h"), fx, fy)
    let end = clip(to)(cx2, cy2, to.at("w"), to.at("h"), tx, ty)
    let points = (start,) + via.map(p => (p.at(0), p.at(1))) + (end,)
    // A bend on a node's border repeats the clipped end.
    let kept = (points.first(),)
    for p in points.slice(1) {
      let q = kept.last()
      if calc.abs(p.at(0) - q.at(0)) + calc.abs(p.at(1) - q.at(1)) >= 1 { kept.push(p) }
    }
    if kept.len() == 1 { kept.push(end) }
    let points = kept
    // The label sits on the longest part of the line (the gap it crosses),
    // halfway or at `label-at`; heads follow the end segments.
    let seg-len(a, b) = calc.sqrt(calc.pow(b.at(0) - a.at(0), 2) + calc.pow(b.at(1) - a.at(1), 2))
    let mid = 0
    let best = -1
    for i in range(points.len() - 1) {
      let l = seg-len(points.at(i), points.at(i + 1))
      if l > best + 0.5 { mid = i; best = l }
    }
    let x1 = points.at(mid).at(0)
    let y1 = points.at(mid).at(1)
    let x2 = points.at(mid + 1).at(0)
    let y2 = points.at(mid + 1).at(1)
    let t = e.at("label-at", default: 0.5)
    let label-x = x1 + (x2 - x1) * t
    let label-y = y1 + (y2 - y1) * t
    let head-angle = calc.atan2(end.at(0) - points.at(-2).at(0), end.at(1) - points.at(-2).at(1))
    let tail-angle = calc.atan2(start.at(0) - points.at(1).at(0), start.at(1) - points.at(1).at(1))
    let dx = x2 - x1
    let dy = y2 - y1
    let angle = calc.atan2(dx, dy)
    let head = e.at("head", default: "none")
    let tail = e.at("tail", default: "none")
    let style = e.at("style", default: "solid")
    let dash = if style == "dashed" { "dashed" } else if style == "dotted" { "dotted" } else { "solid" }
    let stroke = (paint: rgb("#555555"), thickness: 1pt, dash: dash)
    let mark(kind, x, y, a) = {
      if kind.starts-with("crow-") or kind.starts-with("zero-") {
        crow-mark(kind, x, y, a)
      } else {
        head-mark(kind, x, y, a)
      }
    }
    let words = e.at("label", default: "")
    let sign = e.at("sign", default: none)
    let label = if sign == none { words } else if words == "" {
      couple-sign(sign)
    } else if calc.abs(dx) >= calc.abs(dy) {
      // The years stand under the sign on a level line, else beside it.
      stack(dir: ttb, spacing: 2pt, couple-sign(sign), text(size: 8pt, words))
    } else {
      stack(dir: ltr, spacing: 3pt, couple-sign(sign), text(size: 8pt, words))
    }

    [
      #for i in range(points.len() - 1) {
        let a = points.at(i)
        let b = points.at(i + 1)
        place(top + left)[#line(start: (a.at(0) * 1pt, a.at(1) * 1pt), end: (b.at(0) * 1pt, b.at(1) * 1pt), stroke: stroke)]
      }
      #mark(head, end.at(0), end.at(1), head-angle)
      #mark(tail, start.at(0), start.at(1), tail-angle)
      #if label != "" {
        context {
          let b = box(fill: white, inset: 2pt)[#label]
          let m = measure(b)
          let w = m.width / 1pt
          let h = m.height / 1pt
          let len = calc.sqrt(dx * dx + dy * dy)
          let ux = if len == 0 { 1 } else { dx / len }
          let uy = if len == 0 { 0 } else { dy / len }
          // extent of the label box along the line direction
          let along = calc.abs(ux) * w + calc.abs(uy) * h
          let across = calc.abs(uy) * w + calc.abs(ux) * h
          // midpoint of the visible segment between the card borders; a segment
          // shorter than the label puts the label beside the line, stepped along
          // the perpendicular (pointing up, left on a vertical line) until its box
          // clears both cards
          let (nx, ny) = if ux > 0 { (uy, -ux) } else { (-uy, ux) }
          let mx = label-x
          let my = label-y
          let hits(c, lx, ly) = (
            lx + w / 2 > c.at("x") and lx - w / 2 < c.at("x") + c.at("w")
              and ly + h / 2 > c.at("y") and ly - h / 2 < c.at("y") + c.at("h")
          )
          let off = 0
          if len < along + 4 {
            off = across / 2 + 2
            while off < 600 and (hits(from, mx + nx * off, my + ny * off) or hits(to, mx + nx * off, my + ny * off)) {
              off += 4
            }
          }
          place(top + left, dx: (mx + nx * off - w / 2) * 1pt, dy: (my + ny * off - h / 2) * 1pt, b)
        }
      }
    ]
  }
}
