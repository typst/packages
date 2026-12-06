#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": center-mark
#import cetz.draw: anchor, circle, hide, line, set-style

/// Unijunction transistor (IEEE 315 8.6.8): a base bar with leads at both ends and a slanted emitter
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - base ('n' | 'p'): base type; the emitter arrow points into an N base and out of a P base
/// - envelope (bool): displays a circle envelope around the symbol
/// -> content
#let ujt(name, node, base: "n", envelope: false, ..params) = {
    assert(base in ("n", "p"), message: "base must be 'n' or 'p'")
    assert(params.pos().len() == 0, message: "ujt supports only one node")

    let draw(ctx, position, style) = {
        let r = style.radius
        let half = style.base-height / 2
        interface((-r, -r), (r, r))
        set-style(stroke: style.stroke)

        if envelope { circle((0, 0), radius: r, fill: style.fill) } else { hide(circle((0, 0), radius: r)) }

        // Base bar; B2 and B1 leave its top and bottom straight to the right (IEEE 315 8.6.8)
        line((0, half), (0, -half))
        line((0, half * 0.85), (r, half * 0.85))
        line((0, -half * 0.85), (r, -half * 0.85))
        anchor("b2", (r, half * 0.85))
        anchor("b1", (r, -half * 0.85))

        // Emitter comes down from the upper left and meets the bar just above its middle,
        // the arrowhead at the bar pointing in for an N base and out for a P base
        let entry = (0, half * 0.2)
        anchor("e", (-r, half * 0.2 + r * 0.55))
        let paint = cetz.util.resolve-stroke(style.stroke).paint
        line("e", entry, mark: (end: if base == "n" { ">" } else { "<" }, fill: paint, stroke: 0pt, scale: 0.9))
    }

    symbol("bjt", name, node, draw: draw, ..params)
}
