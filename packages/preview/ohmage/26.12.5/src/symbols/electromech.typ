#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/integrated/digital.typ": dblock
#import cetz.draw: anchor, arc, circle, group, hide, line, rect, set-origin, set-style

// Contacts of a single-pole double-throw switch, shared by spdt, dpdt and relay
#let spdt-geometry(style) = (half-w: style.width * 0.55, half-h: style.width * 0.35)

/// Single-pole double-throw switch: common terminal `com` on the left, contacts `up` and `down` on the right
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - throw ('up' | 'down'): contact the blade touches
/// -> content
#let spdt(name, node, throw: "up", ..params) = {
    assert(throw in ("up", "down"), message: "throw must be 'up' or 'down'")
    assert(params.pos().len() == 0, message: "spdt supports only one node")

    let draw(ctx, position, style) = {
        let (half-w, half-h) = spdt-geometry(style)
        interface((-half-w, -half-h), (half-w, half-h))
        set-style(stroke: style.stroke)
        let contact-x = half-w * 0.35
        line((contact-x, half-h), (half-w, half-h))
        line((contact-x, -half-h), (half-w, -half-h))
        line((-half-w, 0), (contact-x, if throw == "up" { half-h } else { -half-h }), name: "blade")
        anchor("com", (-half-w, 0))
        anchor("up", (half-w, half-h))
        anchor("down", (half-w, -half-h))
    }

    symbol("switch", name, node, draw: draw, ..params)
}

/// Double-pole double-throw switch: two spdt poles moved together
///
/// Anchors: `com1`, `up1`, `down1` for the top pole and `com2`, `up2`, `down2` for the bottom one.
#let dpdt(name, node, throw: "up", ..params) = group(name: name, {
    set-origin(node)
    // shortcut: nested symbols don't size the canvas on their own, so reserve the full extent explicitly
    hide(rect((-0.55, -0.95), (0.55, 0.95)))
    spdt("p1", (0, 0.55), throw: throw, ..params)
    spdt("p2", (0, -0.55), throw: throw, ..params)
    line("p1.blade.50%", "p2.blade.50%", stroke: (dash: "dashed", thickness: 0.4pt))
    for pole in ("1", "2") {
        for pin in ("com", "up", "down") { anchor(pin + pole, "p" + pole + "." + pin) }
    }
})

/// Relay: a coil (anchors `a1`, `a2`) driving a changeover contact (anchors `com`, `no`, `nc`)
#let relay(name, node, ..params) = group(name: name, ctx => {
    set-origin(node)
    hide(rect((-1.15, -0.85), (0.65, 0.85)))
    let stroke = cetz.util.resolve-stroke(ctx.style.ohmage.wire.stroke)
    rect((-1.05, -0.4), (-0.6, 0.4), stroke: stroke, name: "coil")
    line((-0.825, 0.4), (-0.825, 0.75))
    line((-0.825, -0.4), (-0.825, -0.75))
    // Contact stands upright beside the coil (common at the bottom, NO and NC on top), as in IEC drawings
    spdt("k", (0.1, 0), throw: "down", angle: 90deg, ..params)
    // Mechanical link: horizontal from the coil, meeting the blade at an angle at its middle
    line(("coil.east", "|-", "k.blade.50%"), "k.blade.50%", stroke: (dash: "dashed", thickness: 0.4pt))
    anchor("a1", (-0.825, 0.75))
    anchor("a2", (-0.825, -0.75))
    anchor("com", "k.com")
    anchor("no", "k.up")
    anchor("nc", "k.down")
})

/// Loudspeaker: a voice coil box and a cone, leads `a` and `b` on the left
#let speaker(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "speaker supports only one node")
    let draw(ctx, position, style) = {
        interface((-0.5, -0.45), (0.35, 0.45))
        set-style(stroke: style.stroke)
        rect((-0.15, -0.2), (0.05, 0.2), fill: style.fill)
        line((0.05, 0.2), (0.35, 0.45), (0.35, -0.45), (0.05, -0.2))
        line((-0.15, 0.1), (-0.5, 0.1))
        line((-0.15, -0.1), (-0.5, -0.1))
        anchor("a", (-0.5, 0.1))
        anchor("b", (-0.5, -0.1))
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Microphone: a circle with a diaphragm line on its left side
#let microphone(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let r = 0.3
        interface((-r, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        line((-r, r), (-r, -r))
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Buzzer: a dome on a flat base, leads leaving the base ends
#let buzzer(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let r = 0.32
        // Symmetric box so the leads meet the base at the axis
        interface((-r, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        line((-r, 0), (r, 0))
        arc((r, 0), radius: r, start: 0deg, stop: 180deg, fill: style.fill)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Pin header: a box with numbered pins `pin1`, `pin2`, ... on its west side
#let connector(name, node, pins: 4, title: none, ..params) = dblock(
    name,
    node,
    title: title,
    west: range(1, pins + 1).map(i => (name: "pin" + str(i), content: str(i))),
    ..params,
)

/// Test point: a short lead ending in an open circle; connect to anchor `in`
#let testpoint(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "testpoint supports only one node")
    let draw(ctx, position, style) = {
        interface((-0.1, 0), (0.1, 0.45))
        set-style(stroke: style.stroke)
        line((0, 0), (0, 0.3))
        circle((0, 0.38), radius: 0.08, fill: white)
        anchor("in", (0, 0))
    }
    symbol("resistor", name, node, draw: draw, ..params)
}
