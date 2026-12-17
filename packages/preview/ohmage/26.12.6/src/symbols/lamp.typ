#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": adjust-arrow
#import cetz.draw: anchor, arc, circle, line, merge-path, rect, set-style

/// Lamp symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let lamp(name, node, ..params) = {
    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.radius, -style.radius), (style.radius, style.radius), io: position.len() < 2)

        set-style(stroke: style.stroke)
        circle((0, 0), radius: style.radius)
        line((45deg, style.radius), (-135deg, style.radius))
        line((135deg, style.radius), (-45deg, style.radius))
    }

    // Constructor call
    symbol("lamp", name, node, draw: draw, ..params)
}

/// Neon (glow) lamp: two facing electrodes in a gas-filled envelope, the gas marked by a dot
#let neonlamp(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let r = cetz.util.resolve-number(ctx, style.radius) * 1.3
        interface((-r, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        let (x, hh) = (0.22 * r, 0.5 * r)
        line((-r, 0), (-x, 0))
        line((r, 0), (x, 0))
        line((-x, -hh), (-x, hh))
        line((x, -hh), (x, hh))
        circle((0, -0.7 * r), radius: 0.08 * r, fill: cetz.util.resolve-stroke(style.stroke).paint, stroke: none)
    }
    symbol("lamp", name, node, draw: draw, ..params)
}

/// Incandescent bulb: the leads rise into the envelope and meet at an angular filament
#let bulb(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let r = cetz.util.resolve-number(ctx, style.radius) * 1.3
        interface((-r, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        let x = 0.45 * r
        line((-r, 0), (-x, 0), (-x, 0.25 * r), (-0.22 * r, 0.6 * r), (0, 0.25 * r), (0.22 * r, 0.6 * r), (x, 0.25 * r), (x, 0), (r, 0))
    }
    symbol("lamp", name, node, draw: draw, ..params)
}
