#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/protection.typ": arrowhead
#import cetz.draw: anchor, circle, content, line, rect, set-style

// The square instruments share the round meters' radius, so a row of meters lines up.

// Scale mark in the upper part of a square instrument: a baseline with three ticks and a needle.
#let scale-mark(r) = {
    let y = 0.35 * r
    line((-0.6 * r, y), (0.6 * r, y))
    for x in (-0.6 * r, -0.3 * r, 0, 0.3 * r, 0.6 * r) { line((x, y), (x, y + 0.18 * r)) }
    line((-0.1 * r, y), (0.3 * r, y + 0.5 * r))
}

// Square instrument body: sharp-cornered box with the scale mark; `extra` draws the rest
// and receives the half side `r` and the stroke paint.
#let instrument(name, node, extra, ..params) = {
    let draw(ctx, position, style) = {
        let r = style.radius
        interface((-r, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-r, -r), (r, r), fill: white)
        scale-mark(r)
        extra(r, cetz.util.resolve-stroke(style.stroke).paint)
    }
    symbol("round-meter", name, node, draw: draw, ..params)
}

/// Square meter: the measurand under a scale mark
///
/// - measurand (content): text in the box (e.g. "V", "A")
#let smeter(name, node, measurand: [], ..params) = instrument(name, node, (r, paint) => {
    content((0, -0.3 * r), measurand)
}, ..params)

// Through conductor with a direction arrow, shared by the current and power probes
#let through(r, paint) = {
    line((-r, 0), (r, 0))
    arrowhead((0.15 * r, 0), 1, paint, length: 0.32 * r, half: 0.14 * r)
}

// Probe terminal: a small open ring
#let ring(r) = 0.07 * r

/// Current probe: the current passes straight through, an arrow shows its direction
#let qiprobe(name, node, ..params) = instrument(name, node, through, ..params)

/// Voltage probe: two terminals marked + and -, not connected inside
#let qvprobe(name, node, ..params) = instrument(name, node, (r, paint) => {
    let x = 0.55 * r
    line((-r, 0), (-x, 0))
    line((x, 0), (r, 0))
    circle((-x + ring(r), 0), radius: ring(r))
    circle((x - ring(r), 0), radius: ring(r))
    content((-x + ring(r), -0.35 * r), text(size: 0.7em, $+$))
    content((x - ring(r), -0.35 * r), text(size: 0.7em, $-$))
}, ..params)

/// Power probe: current through, plus voltage terminals `plus` and `minus` on the bottom edge
#let qpprobe(name, node, ..params) = instrument(name, node, (r, paint) => {
    through(r, paint)
    for (x, pin, sign, side) in ((-0.5 * r, "plus", $+$, -1), (0.5 * r, "minus", $-$, 1)) {
        line((x, -r), (x, -0.55 * r))
        circle((x, -0.55 * r + ring(r)), radius: ring(r), fill: paint)
        content((x + side * 0.3 * r, -0.72 * r), text(size: 0.7em, sign))
        anchor(pin, (x, -r))
    }
}, ..params)

/// Current tap: the line steps over the tap point, a dot whose bottom is anchor `tap`
#let currtap(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let h = 0.3
        let dot = 0.08
        interface((-h, -h), (h, h), io: position.len() < 2)
        set-style(stroke: style.stroke)
        line((-h, 0), (-0.6 * h, 0), (-0.6 * h, 0.8 * h), (0.6 * h, 0.8 * h), (0.6 * h, 0), (h, 0))
        circle((0, 0), radius: dot, fill: cetz.util.resolve-stroke(style.stroke).paint)
        anchor("tap", (0, -dot))
    }
    symbol("round-meter", name, node, draw: draw, ..params)
}

/// Thermocouple: two different metals meeting at a junction, one of them drawn thick
#let thermocouple(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, depth) = (0.25, 0.35)
        interface((-hw, -depth), (hw, depth), io: position.len() < 2)
        set-style(stroke: style.stroke)
        let s = cetz.util.resolve-stroke(style.stroke)
        line((0, -depth), (hw, 0))
        line((-hw, 0), (0, -depth), stroke: (paint: s.paint, thickness: 2.5 * s.thickness, cap: "round"))
    }
    symbol("round-meter", name, node, draw: draw, ..params)
}
