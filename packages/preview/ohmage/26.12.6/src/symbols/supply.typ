#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/wire.typ": wire
#import cetz.draw: anchor, arc, circle, line, polygon, scale, scope, set-style

/// Ground symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let ground(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "ground supports only one node")

    // Drawing function
    let draw(ctx, position, style) = {
        wire((0, 0), (0, -style.distance))
        polygon(
            (0, -style.distance),
            3,
            anchor: "north",
            radius: style.radius,
            angle: -90deg,
            name: "polygon",
            stroke: style.stroke,
            fill: style.fill,
        )

        let (width, height) = cetz.util.measure(ctx, "polygon")
        interface((-width / 2, -height / 2), (width / 2, height / 2))
        anchor("default", (0, 0))
    }

    // Constructor call
    symbol("ground", name, node, draw: draw, ..params)
}

/// Frame symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let frame(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "frame supports only one node")

    // Drawing function
    let draw(ctx, position, style) = {
        wire((0, 0), (0, -style.distance))
        let delta = style.width / 2

        set-style(stroke: style.stroke)
        line((-style.width / 2, -style.distance), (style.width / 2, -style.distance))
        for i in (0, 1, 2) {
            line((-style.width / 2 + (1 - i) * .01 + i * delta, -style.distance), (
                rel: (angle: -style.angle - 90deg, radius: style.depth),
            ))
        }

        interface((-style.width / 2, style.distance), (style.width / 2, -style.distance))
        anchor("default", (0, 0))
    }

    // Constructor call
    symbol("frame", name, node, draw: draw, ..params)
}

/// Earth symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let earth(name, node, kind: "plain", tail: true, ..params) = {
    assert(params.pos().len() == 0, message: "earth supports only one node")
    assert(kind in ("plain", "protective", "noiseless"), message: "kind must be 'plain', 'protective' or 'noiseless'")

    // Drawing function
    let draw(ctx, position, style) = {
        // The protective earth's circle needs a longer lead so it stays clear of the node
        let lead = if not tail { 0 } else if kind == "protective" { style.distance + 0.15 } else { style.distance }
        if lead > 0 { wire((0, 0), (0, -lead)) }
        for i in (0, 1, 2) {
            line(
                (-style.width / 2 + i * style.delta, -lead - i * style.spacing),
                (style.width / 2 - i * style.delta, -lead - i * style.spacing),
                ..style,
            )
        }

        let r = style.width / 2 + 0.09
        let middle = -lead - style.spacing
        set-style(stroke: style.stroke)
        if kind == "protective" {
            // IEC 60417-5019: the earth symbol inside a circle
            circle((0, middle), radius: r)
        } else if kind == "noiseless" {
            // IEC 60417-5018: a half circle under the earth symbol, open at the top
            arc((-r, -lead), radius: r, start: 180deg, stop: 360deg)
        }

        let bottom = if kind == "plain" { -lead - style.spacing * 2 } else if kind == "protective" { middle - r } else { -lead - r }
        let half = if kind == "plain" { style.width / 2 } else { r }
        interface((-half, bottom), (half, if kind == "protective" { middle + r } else { -lead }))
        anchor("default", (0, 0))
    }

    // Constructor call
    symbol("earth", name, node, draw: draw, ..params)
}

/// Voltage supply symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - invert (bool): whether to vertically invert the symbol
/// -> content
#let vsupply(uid, name, node, invert: false, ..params) = {
    assert(params.pos().len() == 0, message: "vsupply supports only one node")

    // Drawing function
    let draw(ctx, position, style) = {
        let direction = if invert { -1 } else { 1 }
        let cos = calc.cos(style.angle) * style.radius
        let sin = calc.sin(style.angle) * style.radius
        scope({
            scale(y: direction)
            wire((0, 0), (0, style.distance))
            line((rel: (-sin, -cos), to: (0, style.distance)), (0, style.distance), (rel: (sin, -cos)), stroke: style.stroke)
        })
        interface((-sin, (style.distance - cos) * direction), (sin, style.distance * direction), (0, 0), (0, 0), io: false)
        anchor("default", (0, 0))
    }

    // Constructor call
    symbol(uid, name, node, draw: draw, ..params)
}

/// Rectangular ground symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// -> content
#let rground(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "rground supports only one node")

    // Drawing function
    let draw(ctx, position, style) = {
        wire((0, 0), (0, -style.distance))
        line((-style.width / 2, -style.distance), (style.width / 2, -style.distance))

        interface((-style.width / 2, style.distance), (style.width / 2, -style.distance))
        anchor("default", (0, 0))
    }

    // Constructor call
    symbol("rground", name, node, draw: draw, ..params)
}

#let vcc(name, node, ..params) = vsupply("vcc", name, node, ..params)
#let vee(name, node, ..params) = vsupply("vee", name, node, ..params, invert: true)

#let pground(name, node, ..params) = earth(name, node, kind: "protective", ..params)

#let nground(name, node, ..params) = earth(name, node, kind: "noiseless", ..params)

#let tlground(name, node, ..params) = earth(name, node, tail: false, ..params)
