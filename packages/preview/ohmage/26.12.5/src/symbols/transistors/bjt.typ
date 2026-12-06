#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": center-mark, radiation-arrows
#import "/src/symbols/wire.typ": wire
#import cetz.draw: anchor, circle, content, group, hide, line, mark, rect, set-style, translate

/// Bipolar Junction Transistor symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - polarisation ('npn' | 'pnp'): transistor polarisation
/// - envelope (bool): displays a circle envelope around the symbol
/// - photo (bool): adds incoming light arrows (phototransistor)
/// - gate (bool): adds an insulated gate beside the base bar (IGBT); the gate is anchor `g` (and `b`)
/// -> content
#let bjt(name, node, polarisation: "npn", envelope: false, photo: false, gate: false, ..params) = {
    assert(polarisation in ("npn", "pnp"), message: "polarisation must `npn` or `pnp`")
    assert(type(envelope) == bool, message: "envelope must be of type bool")
    assert(params.pos().len() == 0, message: "bjt supports only one node")

    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.radius, -style.radius), (style.radius, style.radius))

        translate((-calc.cos(style.aperture) * style.radius, 0))

        let sgn = if polarisation == "npn" { 1 } else { -1 }
        anchor("base", ((-style.radius, 0), 30%, (style.radius, 0)))
        anchor("e", (-style.aperture * sgn, style.radius))
        anchor("c", (style.aperture * sgn, style.radius))
        // An IGBT's gate is a second bar left of the base, insulated from it
        let gate-gap = style.base-distance
        let input = if gate { (to: "base", rel: (-gate-gap, 0)) } else { "base" }
        anchor("b", if envelope { (-style.radius, 0) } else { input })
        if gate { anchor("g", "b") }

        set-style(stroke: style.stroke)
        if envelope {
            circle((0, 0), radius: style.radius, fill: style.fill, name: "circle")
            wire(input, (-style.radius, 0))
        } else {
            hide(circle((0, 0), radius: style.radius, name: "circle"))
        }

        line((to: "base", rel: (0, -style.base-height / 2)), (to: "base", rel: (0, style.base-height / 2)))
        if gate {
            line((to: input, rel: (0, -style.base-height / 2)), (to: input, rel: (0, style.base-height / 2)))
        }
        if photo {
            // Arrows end at the base, or at the envelope when there is one
            radiation-arrows((to: "base", rel: if envelope { (-0.5, 0.78) } else { (-0.2, 0.62) }), reversed: true)
        }
        line((to: "base", rel: (0, -style.base-distance * sgn)), "e", stroke: cetz.util.resolve-stroke(ctx.style.ohmage.wire.stroke).thickness, mark: center-mark(
            symbol: if sgn == -1 { "<" } else { ">" },
            stroke: 0pt,
            fill: cetz.util.resolve-stroke(style.stroke).paint,
        ))
        wire((to: "base", rel: (0, style.base-distance * sgn)), "c")

        if params.named().at("label", default: none) != none {
            content((style.radius, 0), params.named().at("label"), anchor: "west", padding: if envelope { 0.2 } else { -0.1 })
        }
    }

    // Constructor call
    symbol("bjt", name, node, draw: draw, ..params, label: none)
}

#let pnp(name, node, ..params) = bjt(name, node, polarisation: "pnp", ..params)
#let npn(name, node, ..params) = bjt(name, node, polarisation: "npn", ..params)
#let igbt(name, node, ..params) = bjt(name, node, gate: true, ..params)
#let phototransistor(name, node, ..params) = bjt(name, node, photo: true, ..params)

/// Darlington pair: two transistors with joined collectors, the first emitter driving the second base
///
/// - name (str): symbol unique identifier
/// - node (coordinate): position of the driver transistor
/// - polarisation ('npn' | 'pnp'): transistor polarisation
/// -> content
#let darlington(name, node, polarisation: "npn", ..params) = group(name: name, {
    // shortcut: nested symbols don't size the canvas on their own, so reserve the full extent explicitly
    hide(rect((rel: (-0.8, -1.7), to: node), (rel: (1.75, 1.2), to: node)))
    bjt("q1", node, polarisation: polarisation, ..params)
    bjt("q2", (rel: (0.9, -0.9), to: node), polarisation: polarisation, ..params)
    wire("q1.e", "q2.b", shape: "zigzag", axis: "y", ratio: 100%)
    wire("q1.c", (rel: (0, 0.5), to: "q1.c"))
    wire((rel: (0, 0.5), to: "q1.c"), "q2.c", shape: "zigzag", axis: "x", ratio: 100%)
    anchor("b", "q1.b")
    anchor("c", (rel: (0, 0.5), to: "q1.c"))
    anchor("e", "q2.e")
})
