#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, circle, hide, line, rect, set-style

/// Hall element (IEEE 315 8.9): a plate with a cross, current leads `w`/`x` at its ends
/// and Hall voltage leads `y`/`z` across its middle
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - envelope (bool): displays the circle envelope
/// -> content
#let hall(name, node, envelope: true, ..params) = {
    assert(params.pos().len() == 0, message: "hall supports only one node")

    let draw(ctx, position, style) = {
        let (half-w, half-h) = (style.width * 0.32, style.height * 0.27)
        let radius = half-w * 1.25
        let reach = radius + 0.35
        interface((-reach, -reach), (reach, reach))
        set-style(stroke: style.stroke)

        if envelope { circle((0, 0), radius: radius, fill: style.fill) } else { hide(circle((0, 0), radius: radius)) }
        line((-reach, 0), (reach, 0))
        line((0, -reach), (0, reach))
        rect((-half-w, -half-h), (half-w, half-h), fill: if style.fill == none { white } else { style.fill })
        let cross = half-h * 0.45
        line((-cross, -cross), (cross, cross))
        line((-cross, cross), (cross, -cross))

        anchor("w", (-reach, 0))
        anchor("x", (reach, 0))
        anchor("y", (0, reach))
        anchor("z", (0, -reach))
    }

    symbol("resistor", name, node, draw: draw, ..params)
}
