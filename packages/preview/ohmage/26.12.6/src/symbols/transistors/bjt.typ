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
/// - base-lead (auto | bool): draw a lead out of the base or gate; auto draws it except on phototransistors
/// - schottky (bool): Schottky-clamped transistor, hooks on both ends of the base bar
/// - emitters (int): number of emitters, anchors `e1` to `eN` (`e` is the first)
/// - collectors (int): number of collectors, anchors `c1` to `cN` (`c` is the first)
/// -> content
#let bjt(name, node, polarisation: "npn", envelope: false, photo: false, gate: false, base-lead: auto, schottky: false, emitters: 1, collectors: 1, ..params) = {
    assert(polarisation in ("npn", "pnp"), message: "polarisation must `npn` or `pnp`")
    assert(type(emitters) == int and emitters >= 1 and type(collectors) == int and collectors >= 1, message: "emitters and collectors must be positive integers")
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
        // The base (or IGBT gate) gets a short lead to wire to; phototransistors
        // usually have no base connection, so they skip it unless asked
        let has-lead = if base-lead == auto { gate or not photo } else { base-lead }
        let lead-end = (to: input, rel: (-0.35, 0))
        anchor("b", if envelope { (-style.radius, 0) } else if has-lead { lead-end } else { input })
        if gate { anchor("g", "b") }
        // Long names for the terminals: gate (IGBT), collector, emitter
        if gate { anchor("gate", "b") }
        anchor("collector", "c")
        anchor("emitter", "e")

        set-style(stroke: style.stroke)
        if envelope {
            circle((0, 0), radius: style.radius, fill: style.fill, name: "circle")
            wire(input, (-style.radius, 0))
        } else {
            hide(circle((0, 0), radius: style.radius, name: "circle"))
        }

        line((to: "base", rel: (0, -style.base-height / 2)), (to: "base", rel: (0, style.base-height / 2)))
        if schottky {
            // Schottky clamp: the base bar ends in hooks, as on a Schottky diode's cathode
            let (hb, k) = (style.base-height / 2, 0.08)
            line((to: "base", rel: (0, hb)), (to: "base", rel: (-k, hb)), (to: "base", rel: (-k, hb - k)))
            line((to: "base", rel: (0, -hb)), (to: "base", rel: (k, -hb)), (to: "base", rel: (k, -hb + k)))
        }
        // Extra emitters and collectors fan out from the base bar, each a little further along
        // spread evenly over 40 degrees beyond the usual leg
        let leg-step = 0.11
        let fan(n) = if n > 1 { 40deg / (n - 1) } else { 0deg }
        for k in range(1, emitters) {
            let tip = (-style.aperture * sgn - k * fan(emitters) * sgn, style.radius)
            anchor("e" + str(k + 1), tip)
            line((to: "base", rel: (0, -(style.base-distance + k * leg-step) * sgn)), tip, stroke: cetz.util.resolve-stroke(ctx.style.ohmage.wire.stroke).thickness, mark: center-mark(
                symbol: if sgn == -1 { "<" } else { ">" },
                stroke: 0pt,
                fill: cetz.util.resolve-stroke(style.stroke).paint,
            ))
        }
        for k in range(1, collectors) {
            let tip = (style.aperture * sgn + k * fan(collectors) * sgn, style.radius)
            anchor("c" + str(k + 1), tip)
            wire((to: "base", rel: (0, (style.base-distance + k * leg-step) * sgn)), tip)
        }
        anchor("e1", "e")
        anchor("c1", "c")
        if gate {
            line((to: input, rel: (0, -style.base-height / 2)), (to: input, rel: (0, style.base-height / 2)))
        }
        if has-lead and not envelope { line(input, lead-end) }
        if photo {
            // Arrows end at the base, or at the envelope when there is one
            // Light comes from the upper left towards the base: at -60deg the arrow tips end
            // (0.21, -0.37) from the origin, just above the base bar or at the envelope
            radiation-arrows((to: "base", rel: if envelope { (-0.5, 1.02) } else { (-0.33, 0.75) }), reversed: true, angle: -60deg)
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
    // An npn pair has collectors on top and steps down to the output transistor; a pnp pair is the mirror image
    let sgn = if polarisation == "npn" { 1 } else { -1 }
    bjt("q1", node, polarisation: polarisation, ..params)
    // The output transistor's base is fed straight from the driver's emitter, so it has no lead of its own
    bjt("q2", (rel: (0.9, -0.9 * sgn), to: node), polarisation: polarisation, base-lead: false, ..params)
    wire("q1.e", "q2.b", shape: "zigzag", axis: "y", ratio: 100%)
    let bus = (rel: (0, 0.5 * sgn), to: "q1.c")
    wire("q1.c", bus)
    wire(bus, "q2.c", shape: "zigzag", axis: "x", ratio: 100%)
    anchor("b", "q1.b")
    anchor("c", bus)
    anchor("e", "q2.e")
})
