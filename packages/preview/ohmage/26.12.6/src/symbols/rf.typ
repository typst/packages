#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/instruments/round-meter.typ": round-meter
#import cetz.draw: anchor, arc, circle, content, line, rect, set-style

// Square RF block of half side h with leads to the given pins; `inside` draws the marking.
// `pins` maps anchor names to (side point, lead end) pairs in local coordinates.
#let rf-block(name, node, h, pins, inside, ..params) = {
    assert(params.pos().len() == 0, message: "this RF block supports only one node")
    let draw(ctx, position, style) = {
        let ends = pins.values().map(p => p.last())
        let xs = ends.map(p => p.at(0)) + (-h, h)
        let ys = ends.map(p => p.at(1)) + (-h, h)
        interface((calc.min(..xs), calc.min(..ys)), (calc.max(..xs), calc.max(..ys)))
        set-style(stroke: style.stroke)
        rect((-h, -h), (h, h), fill: style.fill)
        for (pin, (start, end)) in pins {
            line(start, end)
            anchor(pin, end)
        }
        inside(h, cetz.util.resolve-stroke(style.stroke).paint)
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// Microstrip line: a thin strip between `in` and `out`
#let microstrip(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, hh) = (0.6, 0.09)
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        rect((-hw, -hh), (hw, hh), stroke: style.stroke, fill: luma(200))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// Microstrip stub on one node, rising from it: open end, shorted to ground, or radial (a fan)
///
/// - kind (str): "open", "short" or "radial"
/// - length (float): stub length
#let mstub(name, node, kind: "open", length: 1, ..params) = {
    assert(kind in ("open", "short", "radial"), message: "kind must be 'open', 'short' or 'radial'")
    assert(params.pos().len() == 0, message: "a stub supports only one node")
    let draw(ctx, position, style) = {
        let hw = 0.09
        let top = if kind == "radial" { length + 0.35 } else { length }
        interface((-0.4, 0), (0.4, top))
        set-style(stroke: style.stroke)
        rect((-hw, 0), (hw, length), fill: luma(200))
        if kind == "short" {
            // Ground bars across the end
            for (i, w) in ((0, 0.3), (1, 0.2), (2, 0.1)) { line((-w, length + 0.08 * i), (w, length + 0.08 * i)) }
        } else if kind == "radial" {
            line((-hw, length), (-0.3, length + 0.35), (0.3, length + 0.35), (hw, length), close: true, fill: luma(200))
        }
        anchor("default", (0, 0))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// RF port terminal: a small box with a dot, lead `in` on the left
#let rfport(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "a port supports only one node")
    let draw(ctx, position, style) = {
        let h = 0.18
        interface((-0.5, -h), (h, h))
        set-style(stroke: style.stroke)
        line((-0.5, 0), (-h, 0))
        rect((-h, -h), (h, h), fill: style.fill)
        circle((0, 0), radius: 0.05, fill: cetz.util.resolve-stroke(style.stroke).paint, stroke: none)
        anchor("in", (-0.5, 0))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// Matching network: a block between `in` and `out` marked with a two-way arrow
#let match(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let h = style.size / 2
        interface((-h, -h), (h, h), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-h, -h), (h, h), fill: style.fill)
        content((0, 0.12), $Z$)
        let paint = cetz.util.resolve-stroke(style.stroke).paint
        line((-0.6 * h, -0.4 * h), (0.6 * h, -0.4 * h), mark: (start: ">", end: ">", fill: paint, scale: 0.4))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// Wilkinson divider: input `in` forks to `out1` and `out2`, with the isolation resistor between the arms
#let wilkinson(name, node, ..params) = {
    let h = 0.5
    let y = 0.45 * h
    rf-block(name, node, h, ("in": ((-h, 0), (-h - 0.35, 0)), out1: ((h, y), (h + 0.35, y)), out2: ((h, -y), (h + 0.35, -y))), (h, paint) => {
        line((-h, 0), (-0.4 * h, 0), (0.1 * h, y), (h, y))
        line((-0.4 * h, 0), (0.1 * h, -y), (h, -y))
        line((0.55 * h, y), (0.55 * h, -y))
        rect((0.55 * h - 0.06, -0.15), (0.55 * h + 0.06, 0.15), fill: white)
    }, ..params)
}

/// Power splitter: input `in` forks to `out1` and `out2`
#let splitter(name, node, ..params) = {
    let h = 0.5
    let y = 0.45 * h
    rf-block(name, node, h, ("in": ((-h, 0), (-h - 0.35, 0)), out1: ((h, y), (h + 0.35, y)), out2: ((h, -y), (h + 0.35, -y))), (h, paint) => {
        line((-h, 0), (-0.2 * h, 0), (0.3 * h, y), (h, y))
        line((-0.2 * h, 0), (0.3 * h, -y), (h, -y))
    }, ..params)
}

/// Directional coupler: two coupled lines, `port1` to `port2` on top (through), `port3` and `port4` below (coupled)
#let coupler(name, node, ..params) = {
    let h = 0.5
    let y = 0.45 * h
    rf-block(name, node, h, (
        port1: ((-h, y), (-h - 0.35, y)), port2: ((h, y), (h + 0.35, y)),
        port3: ((-h, -y), (-h - 0.35, -y)), port4: ((h, -y), (h + 0.35, -y)),
    ), (h, paint) => {
        line((-h, y), (h, y))
        line((-h, -y), (-0.5 * h, -y), (-0.5 * h, -0.08), (0.5 * h, -0.08), (0.5 * h, -y), (h, -y))
    }, ..params)
}

/// Bias tee: RF `in` and RF+DC `out` through a series capacitor, DC fed at `dc` (bottom) through an inductor
#let biast(name, node, ..params) = {
    let h = 0.5
    let y = 0.2 * h
    rf-block(name, node, h, ("in": ((-h, y), (-h - 0.35, y)), out: ((h, y), (h + 0.35, y)), dc: ((0.35 * h, -h), (0.35 * h, -h - 0.35))), (h, paint) => {
        let gap = 0.05
        line((-h, y), (-0.3 * h - gap, y))
        line((-0.3 * h - gap, y - 0.15), (-0.3 * h - gap, y + 0.15))
        line((-0.3 * h + gap, y - 0.15), (-0.3 * h + gap, y + 0.15))
        line((-0.3 * h + gap, y), (h, y))
        // Inductor: a column of half-circle turns down to the DC pin
        let x = 0.35 * h
        let r = 0.07
        line((x, y), (x, y - 0.06))
        for k in range(3) {
            let top = y - 0.06 - 2 * r * k
            arc((x, top), start: 90deg, stop: -90deg, radius: r)
        }
        line((x, y - 0.06 - 6 * r), (x, -h))
    }, ..params)
}

/// RF detector: a diode inside a block between `in` and `out`
#let detector(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let h = style.size / 2
        interface((-h, -h), (h, h), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-h, -h), (h, h), fill: style.fill)
        let s = 0.22
        line((-h, 0), (-s, 0))
        line((-s, -s), (-s, s), (s, 0), close: true)
        line((s, -s), (s, s))
        line((s, 0), (h, 0))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// SWR meter: a round meter reading SWR
#let swrmeter(name, node, ..params) = round-meter(name, node, measurand: text(size: 0.7em)[SWR], ..params)

/// Dipole antenna: two arms on a T, fed at `a` and `b` (the two feed leads below)
#let dipole(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "an antenna supports only one node")
    let draw(ctx, position, style) = {
        let (arm, gap, feed) = (0.6, 0.08, 0.6)
        interface((-arm - gap, 0), (arm + gap, feed))
        set-style(stroke: style.stroke)
        line((-gap, 0), (-gap, feed), (-gap - arm, feed))
        line((gap, 0), (gap, feed), (gap + arm, feed))
        anchor("a", (-gap, 0))
        anchor("b", (gap, 0))
        anchor("default", (0, 0))
    }
    symbol("antenna", name, node, draw: draw, ..params)
}

/// Loop antenna: a square loop on two feed leads `a` and `b`
#let loop-antenna(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "an antenna supports only one node")
    let draw(ctx, position, style) = {
        let (s, gap, feed) = (0.35, 0.08, 0.4)
        interface((-s, 0), (s, feed + 2 * s))
        set-style(stroke: style.stroke)
        line((-gap, 0), (-gap, feed), (-s, feed), (-s, feed + 2 * s), (s, feed + 2 * s), (s, feed), (gap, feed), (gap, 0))
        anchor("a", (-gap, 0))
        anchor("b", (gap, 0))
        anchor("default", (0, 0))
    }
    symbol("antenna", name, node, draw: draw, ..params)
}

/// Radiated waves: three concentric arcs opening to the right of the node
///
/// - spread (angle): half the opening angle
#let waves(name, node, spread: 35deg, ..params) = {
    assert(params.pos().len() == 0, message: "waves support only one node")
    let draw(ctx, position, style) = {
        interface((0, -0.5), (0.6, 0.5))
        set-style(stroke: style.stroke)
        for r in (0.2, 0.38, 0.56) {
            arc((r * calc.cos(-spread), r * calc.sin(-spread)), start: -spread, stop: spread, radius: r)
        }
        anchor("default", (0, 0))
    }
    symbol("antenna", name, node, draw: draw, ..params)
}
