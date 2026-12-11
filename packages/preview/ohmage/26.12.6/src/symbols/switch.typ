#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/wire.typ": wire
#import cetz.draw: anchor, circle, hide, line, mark, rect

/// Switch symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - closed (bool): switch state
/// -> content
#let switch(name, node, closed: false, ..params) = {
    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.width / 2, -0.2), (style.width / 2, 0.2), io: position.len() < 2)

        wire((-style.width / 2, 0), (radius: style.width / 2, angle: if closed { 0deg } else { style.angle }))
    }

    // Constructor call
    symbol("switch", name, node, draw: draw, ..params)
}

/// Circuit breaker: IEC draws the switch with a cross at the fixed contact, IEEE an arc over
/// two terminals
///
/// - closed (bool): breaker state (IEC style)
#let breaker(name, node, closed: false, ..params) = {
    let draw(ctx, position, style) = {
        let hw = style.width / 2
        interface((-hw, -0.25), (hw, 0.25), io: position.len() < 2)
        if style.variant == "iec" {
            wire((-hw, 0), (radius: hw, angle: if closed { 0deg } else { style.angle }))
            let d = 0.08
            line((hw - d, -d), (hw + d, d), stroke: style.stroke)
            line((hw - d, d), (hw + d, -d), stroke: style.stroke)
        } else {
            let (x, ring) = (0.6 * hw, 0.05)
            line((-hw, 0), (-x - ring, 0), stroke: style.stroke)
            line((x + ring, 0), (hw, 0), stroke: style.stroke)
            for t in (-x, x) { circle((t, 0), radius: ring, fill: white, stroke: style.stroke) }
            cetz.draw.arc((-x, 0.08), start: 180deg, stop: 0deg, radius: x, stroke: style.stroke)
        }
    }
    symbol("switch", name, node, draw: draw, ..params)
}

/// Reed switch: a make contact sealed in a glass capsule
///
/// - closed (bool): switch state
#let reed(name, node, closed: false, ..params) = {
    let draw(ctx, position, style) = {
        // A switch-width contact inside a sharp-cornered glass envelope
        let (hw, hh) = (style.width / 2 + 0.15, 0.26)
        let pivot = -style.width / 3
        let blade = 0.55
        let a = if closed { 0deg } else { 20deg }
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        rect((-hw, -hh), (hw, hh), stroke: style.stroke)
        line((-hw, 0), (pivot, 0), (pivot + blade * calc.cos(a), blade * calc.sin(a)), stroke: style.stroke)
        line((pivot + 0.75 * blade, 0), (hw, 0), stroke: style.stroke)
    }
    symbol("switch", name, node, draw: draw, ..params)
}

/// Rotary switch: a wiper on `in` that selects one of `channels` contacts `out1` (top) to
/// `outN` (bottom), spread over plus or minus `angle`
///
/// - channels (int): number of contacts
/// - angle (angle): half the angle the contacts span
/// - wiper (angle): direction of the wiper
#let rotary(name, node, channels: 5, angle: 45deg, wiper: 22.5deg, ..params) = {
    assert(params.pos().len() == 0, message: "a rotary switch supports only one node")
    assert(type(channels) == int and channels >= 2, message: "a rotary switch needs at least 2 channels")
    let (arm, dot) = (0.85, 0.06)
    let step = 2 * angle / (channels - 1)
    let contact(a) = (arm * calc.cos(a), arm * calc.sin(a))

    let draw(ctx, position, style) = {
        interface((-dot, -arm), (arm + dot, arm), io: false)
        line((0, 0), ((arm - dot) * calc.cos(wiper), (arm - dot) * calc.sin(wiper)), stroke: style.stroke)
        circle((0, 0), radius: dot, fill: cetz.util.resolve-stroke(style.stroke).paint, stroke: none)
        anchor("in", (-dot, 0))
        for i in range(channels) {
            let a = angle - i * step
            circle(contact(a), radius: dot, fill: white, stroke: style.stroke)
            anchor("out" + str(i + 1), (arm * calc.cos(a) + dot, arm * calc.sin(a)))
        }
    }
    symbol("switch", name, node, draw: draw, ..params)
}
