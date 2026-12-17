#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": radiation-arrows
#import "/src/symbols/wire.typ": wire
#import cetz.draw: anchor, arc, circle, line, merge-path, polygon, scope, set-style, translate

/// Diode symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - type ('emitting' | 'receiving' | 'tunnel' | 'zener' | 'schottky'): subvariants of diode
/// -> content
#let diode(name, node, type: none, ..params) = {
    assert((type in ("emitting", "receiving", "tunnel", "zener", "schottky", "cc") or type == none), message: "type must be tunnel, zener, schottky, cc, ...")

    // Drawing function
    let draw(ctx, position, style) = {
        translate((-style.radius / 4, 0))
        interface((-style.radius / 2, -style.radius), (style.radius, style.radius), io: position.len() < 2)

        set-style(stroke: style.stroke)
        polygon((0, 0), 3, radius: style.radius, fill: if style.variant == "ieee" { cetz.util.resolve-stroke(style.stroke).paint } else { none })
        if style.variant == "iec" {
            wire((0deg, style.radius), (180deg, style.radius / 2))
        }

        // Diode specific lines - horizontal lines orthogonal to cathode
        if (type in ("tunnel", "zener", "schottky", "cc")) {
            merge-path(close: false, {
                // Top lines
                if type == "schottky" {
                    line((style.radius + style.tunnel-length, style.width - style.tunnel-length), (rel: (0, style.tunnel-length)), (rel: (-style.tunnel-length, 0)))
                } else if type == "tunnel" {
                    line((style.radius - style.tunnel-length, style.width), (style.radius, style.width))
                } else if type == "cc" {
                    line((style.radius - style.tunnel-length * 0.7, style.width), (rel: (1.4 * style.tunnel-length, 0)))
                }

                // Main cathode line (vertical)
                line((style.radius, style.width), (style.radius, -style.width))

                // Bottom lines
                if type == "zener" {
                    line((style.radius - style.tunnel-length, -style.width), (style.radius, -style.width))
                } else if type == "schottky" {
                    line((style.radius, -style.width), (style.radius - style.tunnel-length, -style.width), (rel: (0, style.tunnel-length)))
                } else if type == "tunnel" {
                    line((style.radius - style.tunnel-length, -style.width), (style.radius, -style.width))
                } else if type == "cc" {
                    line((style.radius - style.tunnel-length * 0.7, -style.width), (rel: (1.4 * style.tunnel-length, 0)))
                }
            })
        } else {
            // Main cathode line (vertical)
            line((style.radius, style.width), (style.radius, -style.width))
        }

        if type in ("emitting", "receiving") {
            let reversed = (type == "receiving")
            radiation-arrows((to: (0, 0), rel: (0.25, 0.72)), reversed: reversed)
        }
    }

    // Constructor call
    symbol("diode", name, node, draw: draw, ..params)
}

#let led(name, node, ..params) = diode(name, node, ..params, type: "emitting")
#let photodiode(name, node, ..params) = diode(name, node, ..params, type: "receiving")
#let tunnel(name, node, ..params) = diode(name, node, ..params, type: "tunnel")
#let zener(name, node, ..params) = diode(name, node, ..params, type: "zener")
#let schottky(name, node, ..params) = diode(name, node, ..params, type: "schottky")
#let ccdiode(name, node, ..params) = diode(name, node, ..params, type: "cc")

// Diode triangle, filled for IEEE; `angle: 180deg` points it left
#let diode-triangle(center, style, angle: 0deg) = {
    let ieee = style.variant == "ieee"
    polygon(center, 3, angle: angle, radius: style.radius, fill: if ieee { cetz.util.resolve-stroke(style.stroke).paint } else { none })
}

// Cathode bar at x with avalanche bends: top bends to +x, bottom to -x
#let avalanche-bar(x, style) = {
    let t = style.tunnel-length
    line((x + t, style.width), (x, style.width), (x, -style.width), (x - t, -style.width))
}

/// Varactor (varicap) diode: diode with a capacitor plate after the cathode
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let varactor(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let gap = style.tunnel-length
        translate((-style.radius / 4 - gap / 2, 0))
        interface((-style.radius / 2, -style.radius), (style.radius + gap, style.radius), io: position.len() < 2)
        set-style(stroke: style.stroke)
        diode-triangle((0, 0), style)
        if style.variant == "iec" { line((-style.radius / 2, 0), (style.radius, 0)) }
        line((style.radius, style.width), (style.radius, -style.width))
        let plate-x = style.radius + gap
        if style.variant == "ieee" {
            // IEEE 315 capacitive indicator: curved plate bulging towards the diode, touching plate-x at the axis
            let angle = 40deg
            let plate-radius = style.width / calc.sin(angle)
            arc((plate-x + plate-radius * (1 - calc.cos(angle)), style.width), radius: plate-radius, start: 180deg - angle, stop: 180deg + angle)
        } else {
            line((plate-x, style.width), (plate-x, -style.width))
        }
    }
    symbol("diode", name, node, draw: draw, ..params)
}

/// Transient voltage suppression diode
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - bidirectional (bool): two opposing avalanche diodes sharing one bar
/// -> content
#let tvs(name, node, bidirectional: false, ..params) = {
    let draw(ctx, position, style) = {
        let r = style.radius
        set-style(stroke: style.stroke)
        if bidirectional {
            interface((-1.5 * r, -r), (1.5 * r, r), io: position.len() < 2)
            diode-triangle((-r, 0), style)
            diode-triangle((r, 0), style, angle: 180deg)
            if style.variant == "iec" { line((-1.5 * r, 0), (1.5 * r, 0)) }
            avalanche-bar(0, style)
        } else {
            translate((-r / 4, 0))
            interface((-r / 2, -r), (r, r), io: position.len() < 2)
            diode-triangle((0, 0), style)
            if style.variant == "iec" { line((-r / 2, 0), (r, 0)) }
            avalanche-bar(r, style)
        }
    }
    symbol("diode", name, node, draw: draw, ..params)
}

/// SCR (thyristor): diode with a gate lead leaving the cathode side
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - gate ('cathode' | 'anode'): side the gate leaves from; 'anode' is the N-gate thyristor (IEEE 315 8.6.12)
/// -> content
#let scr(name, node, gate: "cathode", ..params) = {
    assert(gate in ("cathode", "anode"), message: "gate must be 'cathode' or 'anode'")
    let draw(ctx, position, style) = {
        let r = style.radius
        translate((-r / 4, 0))
        interface((-r / 2, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        diode-triangle((0, 0), style)
        if style.variant == "iec" { line((-r / 2, 0), (r, 0)) }
        line((r, style.width), (r, -style.width))
        // Gate leaves the axis at the triangle's tip (cathode) or base (anode), bends, then runs perpendicular to it
        let (start, side) = if gate == "cathode" { ((r, 0), 1) } else { ((-r / 2, 0), -1) }
        let knee = (start.at(0) + side * 0.3, -0.3)
        anchor("gate", (knee.at(0), -0.75))
        anchor("g", "gate")
        line(start, knee, "gate")
    }
    symbol("diode", name, node, draw: draw, ..params)
}

// Bar half-spacing `a` and triangle half-height `h` of the antiparallel pair
#let antiparallel-dims(style) = (0.75 * style.radius, calc.sqrt(3) / 2 * style.radius)

// Two antiparallel diodes between two bars, shared by DIAC and TRIAC
#let antiparallel(position, style) = {
    let r = style.radius
    let (a, h) = antiparallel-dims(style)
    interface((-a, -2 * h), (a, 2 * h), io: position.len() < 2)
    diode-triangle((-r / 4, h), style)
    diode-triangle((r / 4, -h), style, angle: 180deg)
    line((-a, 2 * h), (-a, -2 * h))
    line((a, 2 * h), (a, -2 * h))
}

/// DIAC: bidirectional trigger diode, two antiparallel diodes between two bars
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let diac(name, node, ..params) = {
    let draw(ctx, position, style) = {
        set-style(stroke: style.stroke)
        antiparallel(position, style)
    }
    symbol("diode", name, node, draw: draw, ..params)
}

/// TRIAC: DIAC with a gate lead on the MT1 (out) side
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let triac(name, node, ..params) = {
    let draw(ctx, position, style) = {
        set-style(stroke: style.stroke)
        antiparallel(position, style)
        let (a, h) = antiparallel-dims(style)
        // Gate leaves the MT1 side at the axis, like the SCR gate, then runs perpendicular to it
        let knee = (a + 0.3, -0.3)
        anchor("gate", (a + 0.3, -2 * h - 0.3))
        anchor("g", "gate")
        line((a, 0), knee, "gate")
    }
    symbol("diode", name, node, draw: draw, ..params)
}
