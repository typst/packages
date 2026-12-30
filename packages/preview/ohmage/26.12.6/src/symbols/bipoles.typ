#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": adjust-arrow
#import cetz.draw: anchor, arc, circle, line, rect, set-style

/// Generic impedance: an empty box, optionally tunable (arrow), slashed or crossed
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - mark (none | 'tunable' | 'slash' | 'cross'): marking inside or across the box
/// -> content
#let generic(name, node, mark: none, ..params) = {
    assert(mark in (none, "tunable", "slash", "cross"), message: "mark must be none, 'tunable', 'slash' or 'cross'")
    let draw(ctx, position, style) = {
        // A little shorter than the resistor body, so the two stay distinguishable
        let (w, h) = (0.85 * style.width, style.height)
        interface((-w / 2, -h / 2), (w / 2, h / 2), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-w / 2, -h / 2), (w / 2, h / 2), fill: style.fill)
        if mark == "slash" { line((-w / 2, -h / 2), (w / 2, h / 2)) }
        if mark == "cross" {
            line((-w / 2, -h / 2), (w / 2, h / 2))
            line((-w / 2, h / 2), (w / 2, -h / 2))
        }
        if mark == "tunable" { adjust-arrow("variable") }
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

#let tgeneric(name, node, ..params) = generic(name, node, mark: "tunable", ..params)
#let sgeneric(name, node, ..params) = generic(name, node, mark: "slash", ..params)
#let xgeneric(name, node, ..params) = generic(name, node, mark: "cross", ..params)

/// Memristor: a box holding a square-wave path, with a solid band at the `out` end
#let memristor(name, node, ..params) = {
    let draw(ctx, position, style) = {
        // Resistor body; the band marks the `out` end
        let (hw, hh) = (style.width / 2, style.height / 2)
        let band = 0.8 * hw
        let amp = 0.45 * hh
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-hw, -hh), (hw, hh), fill: style.fill)
        // Two square-wave periods between the `in` edge and the band
        let x(t) = -hw + (band + hw) * t
        line(
            (-hw, 0), (x(0.15), 0), (x(0.15), amp), (x(0.32), amp), (x(0.32), -amp), (x(0.49), -amp),
            (x(0.49), amp), (x(0.66), amp), (x(0.66), -amp), (x(0.83), -amp), (x(0.83), 0), (band, 0),
        )
        rect((band, -hh), (hw, hh), fill: cetz.util.resolve-stroke(style.stroke).paint)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Constant phase element: two parallel chevron plates pointing to `out`, like a capacitor
/// whose plates are bent
#let cpe(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, hh, depth) = (0.22, 0.32, 0.16)
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        // Each plate's vertex is where its lead meets it
        let plate(x) = line((x - depth, hh), (x, 0), (x - depth, -hh))
        plate(-0.04)
        plate(hw)
        line((-hw, 0), (-0.04, 0))
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Electrolytic capacitor in the rectangular style: a hollow plate (+) and a solid plate (-)
#let ecapacitor(name, node, ..params) = {
    let draw(ctx, position, style) = {
        // Plate length and gap from the capacitor style; each plate is a thin bar
        let (gap, hh, bar) = (style.distance, style.width / 2, 0.09)
        let hw = gap / 2 + bar
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-hw, -hh), (-gap / 2, hh))
        rect((gap / 2, -hh), (hw, hh), fill: cetz.util.resolve-stroke(style.stroke).paint)
    }
    symbol("capacitor", name, node, draw: draw, ..params)
}

/// Nullator (virtual short, zero voltage and current): an ellipse
#let nullator(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, hh) = (0.45, 0.22)
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        circle((0, 0), radius: (hw, hh), fill: style.fill)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Norator (any voltage and current): the outline of two overlapping circles
#let norator(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (r, c) = (0.22, 0.15)
        interface((-c - r, -r), (c + r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        // The circles cross at x = 0; each keeps the arc on its outer side
        let a = calc.atan2(c, calc.sqrt(r * r - c * c))
        arc((c + r * calc.cos(180deg - a), r * calc.sin(180deg - a)), radius: r, start: 180deg - a, stop: -180deg + a)
        arc((-c + r * calc.cos(a), r * calc.sin(a)), radius: r, start: a, stop: 360deg - a)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Short circuit: a plain wire between `in` and `out`
#let short(name, node, ..params) = {
    let draw(ctx, position, style) = {
        interface((-0.3, -0.05), (0.3, 0.05), io: position.len() < 2)
        line((-0.3, 0), (0.3, 0), stroke: style.stroke)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Open circuit: nothing drawn between `in` and `out`, which stay connectable
#let open(name, node, ..params) = {
    let draw(ctx, position, style) = {
        interface((-0.3, -0.05), (0.3, 0.05), io: position.len() < 2)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}
