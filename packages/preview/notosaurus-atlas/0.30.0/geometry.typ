// Points, rings and boxes in the atlas's units: a box's size, a longitude the short way round,
// a hull, a point in degrees, a region's outline, boxes joined and trimmed, an arrow's head.

#import "data.typ": *

// What the atlas places on a box of its own (the map, its zoom insets in its corners, the
// locator, the grid's frame, the scale, the north arrow, a legend's lines and arrows), laid out
// as on a plain page: from its top left, left to right, whatever the document around the map
// sets. A place() states no vertical alignment: in a grid's cell `align: horizon`, a shape
// larger than its box was centred on it (Spain, crossing the map's bottom edge, raised above
// France's border); in a text right to left, `start` the right edge, every shape against it
#let canvas(body) = {
  set align(top + left)
  set text(dir: ltr)
  body
}

#let size(b) = (b.at(2) - b.at(0)) * (b.at(3) - b.at(1))

// Points cut back into the lines they were joined from (`lines`: points each; `points` as
// many, in their order): a layer's points worked out at once, each line's its own again
#let split-as(points, lines) = {
  let out = ()
  let i = 0
  for line in lines {
    out.push(points.slice(i, i + line.len()))
    i += line.len()
  }
  out
}

// Groups' items worked out at once by `f` (a layer's points on the page, through the geometry
// plugin: a call for all), each group's its own again: split-as(f(groups.join()), groups), the
// groups cut back here (given once: a call hashes its arguments)
#let each-through(f, groups) = {
  let all = f(groups.join(default: ()))
  let out = ()
  let i = 0
  for group in groups {
    out.push(all.slice(i, i + group.len()))
    i += group.len()
  }
  out
}

// The box around rings of points (x0, y0, x1, y1); (0, 0, 0, 0) for no point
#let bounds(rings) = {
  let pts = rings.join(default: ())
  if pts.len() == 0 { return (0, 0, 0, 0) }
  (calc.min(..pts.map(q => q.at(0))), calc.min(..pts.map(q => q.at(1))),
   calc.max(..pts.map(q => q.at(0))), calc.max(..pts.map(q => q.at(1))))
}

// The frame's width (in degrees) from which a country is drawn with its coarse outline
#let COARSE = 120

// A regional map: one whose page shows the atlas's outlines' TOLERANCE (0.03°, the build's) this
// long at least, drawn with each country's fine ones (fine-outline: 0.01°): a region, a small
// country, an island (the Gulf of Morbihan, the Peloponnese's fingers); a country's whole, as ever
#let FINE-FROM = 0.75pt

// (and a frame no larger than this, in degrees across its longer side, its longitudes shortened
// as drawn: a region, an island, Greece, Scotland; a country's whole, France or the United
// Kingdom on a page of 17 cm, as ever, its SVG not doubled)
#let FINE-SPAN = 9
#let TOLERANCE-UNITS = 3

// Boxes joined (x0, y0, x1, y1 each): the box around them all
#let union(bs) = (calc.min(..bs.map(b => b.at(0))), calc.min(..bs.map(b => b.at(1))),
  calc.max(..bs.map(b => b.at(2))), calc.max(..bs.map(b => b.at(3))))

// Two boxes meeting (their edges too)
#let touches(b, c) = b.at(2) >= c.at(0) and b.at(0) <= c.at(2) and b.at(3) >= c.at(1) and b.at(1) <= c.at(3)

// A point within a box grown by `dx` each side, `dy` above and below (`dx` too by default)
#let within((x, y), b, dx: 0, dy: none) = {
  let dy = if dy == none { dx } else { dy }
  touches((b.at(0) - dx, b.at(1) - dy, b.at(2) + dx, b.at(3) + dy), (x, y, x, y))
}

// A water with the others of its name it touches (an ocean's north and south parts): one
// water, all its parts drawn; `parts` their indices
#let joined(items, found, top) = {
  let parts = found.filter(i => i == top or touches(items.at(i).b, items.at(top).b))
  if parts.len() == 1 { return (item: items.at(top), parts: parts) }
  let bs = parts.map(i => items.at(i).b)
  (item: items.at(top) + (
    r: parts.map(i => items.at(i).r).join(), at: parts.map(i => items.at(i).at).join(), index: parts,
    b: union(bs),
  ), parts: parts)
}

// A difference of longitude the short way round (the Pacific crossed, not the world)
#let east(dx) = calc.rem-euclid(dx + 180 * atlas-scale, 360 * atlas-scale) - 180 * atlas-scale

// Points drawn one after the other: each on the side of the 180th meridian nearest the one
// before (a way across the Pacific in one piece)
#let unwrapped(points) = {
  let out = ()
  for (x, y) in points {
    if out.len() > 0 { x = out.last().at(0) + east(x - out.last().at(0)) }
    if out.len() == 0 or out.last() != (x, y) { out.push((x, y)) }
  }
  out
}

// The longitudes boxes span on the world's circle: from the end of the widest gap between
// them round to its start (across the 180th meridian when the gap is elsewhere)
#let spread(boxes) = {
  let full = 360 * atlas-scale
  let spans = boxes.map(b => {
    let turns = calc.floor((b.at(0) + full / 2) / full)
    (b.at(0) - turns * full, b.at(2) - turns * full)
  }).sorted(key: b => b.at(0))
  let merged = ()
  for (a, b) in spans {
    if merged.len() > 0 and a <= merged.last().at(1) {
      merged.last() = (merged.last().at(0), calc.max(merged.last().at(1), b))
    } else { merged.push((a, b)) }
  }
  // The gap before each span (the first's: from the last's end round to it)
  let gaps = merged.enumerate().map(((i, (a, _))) => if i == 0 { a + full - merged.last().at(1) } else { a - merged.at(i - 1).at(1) })
  let widest = range(merged.len()).sorted(key: i => -gaps.at(i)).first()
  if gaps.at(widest) <= 0 { return (-full / 2, full / 2) }  // all the world
  (merged.at(widest).at(0), merged.at(widest - 1).at(1) + if widest == 0 { 0 } else { full })
}

// A country's rings without its copies of its far parts (their boxes): those within one of
// them, a tenth of a degree around (France's La Réunion within La Réunion's)
#let without-copies(rings, boxes) = rings.filter(ring => { let points = points-of(ring); not boxes.any(((x0, y0, x1, y1)) =>
  points.all(((x, y)) => x >= x0 - 10 and x <= x1 + 10 and y >= y0 - 10 and y <= y1 + 10)) })

// Points within rings, many at once (the atlas's or the page's, as given, a ring stored by
// delta too; even-odd, each: a ray to its east crossing its sides an odd number of times): for
// each, whether it is within one
#let within-rings(rings, points) = plugin-on-land(rings: rings, points: points)

// A round number for a legend: 1, 2 or 5 times a power of ten, the largest not above v
#let round-below(v) = {
  let e = calc.floor(calc.log(v))
  let p = calc.pow(10.0, e)
  let n = (5, 2, 1).find(m => m * p <= v)
  let r = (if n == none { 1 } else { n }) * p
  // (rounded to its own digits: 0.000005, never 4.9999999999999996e-6)
  if r >= 1 { int(calc.round(r)) } else { calc.round(r, digits: -e) }
}

// The outline of a few points spread on the page (a zone a few cities span: a megalopolis),
// rounded `r` around them: their convex hull, each corner an arc (one point: a circle; two:
// a band with round ends)
#let rounded-hull(points, r) = {
  let pts = points.dedup()
  // (Andrew's monotone chain)
  let cross(o, a, b) = ((a.at(0) - o.at(0)) / 1pt * (b.at(1) - o.at(1)) / 1pt - (a.at(1) - o.at(1)) / 1pt * (b.at(0) - o.at(0)) / 1pt)
  let sorted = pts.sorted(key: q => (q.at(0) / 1pt, q.at(1) / 1pt))
  let half(seq) = {
    let out = ()
    for q in seq {
      while out.len() >= 2 and cross(out.at(-2), out.at(-1), q) <= 0 { let _ = out.pop() }
      out.push(q)
    }
    out
  }
  let hull = if sorted.len() <= 1 { sorted } else {
    let (lower, upper) = (half(sorted), half(sorted.rev()))
    lower.slice(0, -1) + upper.slice(0, -1)
  }
  if hull.len() == 0 { return () }
  let n = hull.len()
  let (mx, my) = (hull.map(q => q.at(0)).sum() / n, hull.map(q => q.at(1)).sum() / n)
  // An edge's normal, away from the middle
  let normal(a, b) = {
    let (dx, dy) = ((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
    let l = calc.sqrt(dx * dx + dy * dy)
    let (nx, ny) = if l == 0 { (1.0, 0.0) } else { (dy / l, -dx / l) }
    let (ex, ey) = (((a.at(0) + b.at(0)) / 2 - mx) / 1pt, ((a.at(1) + b.at(1)) / 2 - my) / 1pt)
    if nx * ex + ny * ey < 0 { (-nx, -ny) } else { (nx, ny) }
  }
  let arc(v, from, sweep) = {
    let steps = calc.max(2, calc.ceil(calc.abs(sweep) / 15deg))
    range(steps + 1).map(j => {
      let a = from + sweep * j / steps
      (v.at(0) + r * calc.cos(a), v.at(1) + r * calc.sin(a))
    })
  }
  if n == 1 { return arc(hull.first(), 0deg, 360deg).slice(0, -1) }
  if n == 2 {
    // each end a half circle away from the other
    let (a, b) = (hull.first(), hull.last())
    let side(v, u) = {
      let out = calc.atan2((v.at(0) - u.at(0)) / 1pt, (v.at(1) - u.at(1)) / 1pt)
      arc(v, out - 90deg, 180deg)
    }
    return side(b, a) + side(a, b)
  }
  let out = ()
  for i in range(n) {
    let v = hull.at(i)
    let a1 = calc.atan2(..normal(hull.at(i - 1), v))
    let a2 = calc.atan2(..normal(v, hull.at(calc.rem(i + 1, n))))
    // the short way from one to the other (a convex corner turns less than half a turn)
    let d = a2 - a1
    let d = d - calc.round(d / 360deg) * 360deg
    out += arc(v, a1, d)
  }
  out
}

// A point by its latitude and longitude in degrees (north and east positive), as the atlas
// keeps its places; `what` the thing it is a point of, in a refusal
#let geo(q, what) = {
  if type(q) != array or q.len() != 2 or q.any(v => type(v) not in (int, float)) {
    panic(what + ": a point is (latitude, longitude) in degrees, north and east positive, (40.4, 116.6), not " + repr(q))
  }
  let (la, lo) = q
  if la < -90 or la > 90 or lo < -180 or lo > 180 {
    panic(what + ": a latitude is between -90 and 90 and a longitude between -180 and 180, not " + repr(q))
  }
  (lo * atlas-scale, la * atlas-scale)
}

// A region asked, as region-lookup found it (`a.at`: its country's code, its level, its index):
// its outline and box
#let region(a) = regions-file(a.at.code).at(a.at.level).at(a.at.index)

// On one axis: the part of (b0, b1) within d of (r0, r1), or its d nearest them
#let nearest(b0, b1, r0, r1, d) = if b1 < r0 - d { (calc.max(b0, b1 - d), b1) } else if b0 > r1 + d {
  (b0, calc.min(b1, b0 + d))
} else { (calc.max(b0, r0 - d), calc.min(b1, r1 + d)) }

// An area far larger than all the others together (Russia beside Europe's countries, in a
// group or shown: the Russian Empire beside the Congress of Vienna's Europe) framed only on
// its part nearest them, as large as half of them: the others stay large enough to see
// (`any`: every area may sprawl, a group's; else only one spanning a continent)
#let trimmed(boxes, any) = if boxes.len() < 2 { boxes } else {
  boxes.enumerate().map(((i, b)) => {
    let rest = union(boxes.enumerate().filter(((j, _)) => j != i).map(((_, c)) => c))
    // (shown countries alone: only one spanning a continent, Russia, Canada, China; never
    // France beside Haiti, nor a country holding the others, the United States and its states)
    let holds = b.at(0) <= rest.at(0) and b.at(1) <= rest.at(1) and b.at(2) >= rest.at(2) and b.at(3) >= rest.at(3)
    let sprawling = any or (b.at(2) - b.at(0) > 40 * atlas-scale and not holds)
    // (only one within the others' own size of them: Russia beside Europe's countries,
    // never Greenland beside Denmark, its part nearest them nothing but sea)
    let (dx, dy) = (rest.at(2) - rest.at(0), rest.at(3) - rest.at(1))
    let reaches = touches(b, (rest.at(0) - dx, rest.at(1) - dy, rest.at(2) + dx, rest.at(3) + dy))
    if sprawling and reaches and size(rest) > 0 and size(b) > 2 * size(rest) and size(union((rest, b))) > 4 * size(rest) {
      let (x0, x1) = nearest(b.at(0), b.at(2), rest.at(0), rest.at(2), (rest.at(2) - rest.at(0)) / 2)
      let (y0, y1) = nearest(b.at(1), b.at(3), rest.at(1), rest.at(3), (rest.at(3) - rest.at(1)) / 2)
      (x0, y0, x1, y1)
    } else { b }
  })
}

// The way from a point of the page to another: (x, y) a unit long, and its length in points
#let unit-of(a, b) = {
  let (dx, dy) = (b.at(0) - a.at(0), b.at(1) - a.at(1))
  let length = calc.sqrt(calc.pow(dx / 1pt, 2) + calc.pow(dy / 1pt, 2))
  if length == 0 { (1, 0, 0) } else { (dx / 1pt / length, dy / 1pt / length, length) }
}

// The latitudes a map's frame reaches at most, north or south (a projection's spans, the
// locator's frame): not POLAR, from which what is shown reaches a pole
#let LAT-MOST = 85

// A way on a plane cut at the meridian opposite its middle (`c`, the plane's middle meridian in
// atlas units; `full`, the world's width): each piece on its own side, the next from the other
// edge (Magellan's across the Pacific on Equal Earth's world: it ran off the page, the rest of the
// voyage with it)
#let seam-pieces(way, c, full) = {
  let half = full / 2
  let near(x) = x - full * calc.floor((x - c + half) / full)
  let out = ()
  let piece = ()
  for (i, (x, y)) in way.enumerate() {
    let b = (near(x), y)
    if i > 0 {
      let a = piece.last()
      if calc.abs(b.at(0) - a.at(0)) > half {
        // (its crossing: on the edge it leaves, then on the other)
        let (edge, other) = if b.at(0) > a.at(0) { (c - half, c + half) } else { (c + half, c - half) }
        let bx = b.at(0) + (if b.at(0) > a.at(0) { -full } else { full })
        let f = (edge - a.at(0)) / (bx - a.at(0))
        let at = a.at(1) + (b.at(1) - a.at(1)) * f
        piece.push((edge, at))
        out.push(piece)
        piece = ((other, at),)
      }
    }
    piece.push(b)
  }
  out.push(piece)
  out.filter(p => p.len() >= 2)
}

// (a box's edges, each cut in n: its southern and northern sides, its western and eastern)
#let edge-points(b, n) = range(n + 1).map(i => i / n).map(f => ((b.at(0) + (b.at(2) - b.at(0)) * f, b.at(1)),
  (b.at(0) + (b.at(2) - b.at(0)) * f, b.at(3)), (b.at(0), b.at(1) + (b.at(3) - b.at(1)) * f),
  (b.at(2), b.at(1) + (b.at(3) - b.at(1)) * f))).join()

// An arrowhead: its tip at `tip`, pointing along (ux, uy)
#let head(tip, ux, uy, size, colour) = {
  let (x, y) = tip
  let (bx, by) = (x - ux * size, y - uy * size)
  place(polygon(fill: colour, (x, y), (bx + uy * size * 0.45, by - ux * size * 0.45), (bx - uy * size * 0.45, by + ux * size * 0.45)))
}

// A line through points on the page, in a stroke
#let polyline(points, stroke) = place(curve(stroke: stroke, curve.move(points.first()), ..points.slice(1).map(curve.line)))

// A line of the page (its points) where it crosses x = at (axis 0) or y = at (axis 1): the
// other coordinate, none when it doesn't
#let crossing(points, axis, at) = {
  for (a, b) in points.windows(2) {
    let (va, vb) = (a.at(axis), b.at(axis))
    if (va - at) / 1pt * ((vb - at) / 1pt) <= 0 and va != vb {
      let t = (at - va) / (vb - va)
      return a.at(1 - axis) + (b.at(1 - axis) - a.at(1 - axis)) * t
    }
  }
  none
}
