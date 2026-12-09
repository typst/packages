#import "/src/deps.typ": cetz

// Points closer than this (canvas units) are the same point
#let tolerance = 1e-3

#let same(a, b) = calc.abs(a.at(0) - b.at(0)) < tolerance and calc.abs(a.at(1) - b.at(1)) < tolerance

// Whether p lies on segment a-b strictly between its ends
#let inside(p, a, b) = {
    if same(p, a) or same(p, b) { return false }
    let (ax, ay) = (a.at(0), a.at(1))
    let (dx, dy) = (b.at(0) - ax, b.at(1) - ay)
    let (px, py) = (p.at(0) - ax, p.at(1) - ay)
    let length2 = dx * dx + dy * dy
    if length2 == 0 { return false }
    let cross = dx * py - dy * px
    let t = (px * dx + py * dy) / length2
    calc.abs(cross) / calc.sqrt(length2) < tolerance and t > 0 and t < 1
}

/// Points where three or more wire ends meet, or where a wire ends on another wire.
/// Each wire is a polyline; at a point, an end counts 1, and a corner or a pass-through counts 2.
/// Bare crossings (no wire ends there) get no dot.
///
/// - wires (array): polylines, each an array of points
/// -> array
#let find-junctions(wires) = {
    let ends = wires.map(w => (w.first(), w.last())).join()
    let found = ()
    for p in (if ends == none { () } else { ends }) {
        if found.any(q => same(p, q)) { continue }
        let degree = 0
        for w in wires {
            if same(w.first(), p) { degree += 1 }
            if same(w.last(), p) { degree += 1 }
            for v in w.slice(1, -1) { if same(v, p) { degree += 2 } }
            for (a, b) in w.windows(2) { if inside(p, a, b) { degree += 2 } }
        }
        if degree >= 3 { found.push(p) }
    }
    found
}

/// Draw a junction dot at every junction of the wires recorded so far
#let draw-junctions() = cetz.draw.get-ctx(ctx => {
    let style = ctx.style.ohmage.node
    for p in find-junctions(ctx.shared-state.at("ohmage-wires", default: ())) {
        let local = cetz.util.revert-transform(ctx.transform, p)
        cetz.draw.circle(local, radius: style.radius, fill: style.fill, stroke: none)
    }
})
