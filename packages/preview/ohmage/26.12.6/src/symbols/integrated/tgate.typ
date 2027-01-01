#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, circle, line, set-style

/// CMOS transmission gate: two opposing triangles between `in` and `out`, with the
/// control `ctrl` below and, when dual, the inverted control `ctrlb` (with a bubble) above
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - dual (bool): draw both the control and the inverted control
/// -> content
#let tgate(name, node, dual: true, ..params) = {
    let draw(ctx, position, style) = {
        let (w, h) = (style.width, style.min-height)
        let reach = h / 2 + 0.3
        interface((-w / 2, -reach), (w / 2, reach), io: position.len() < 2)
        set-style(stroke: style.stroke)
        // Fill both triangles first so the through-wire underneath is hidden, then draw both outlines
        let right-pointing = ((-w / 2, h / 2), (-w / 2, -h / 2), (w / 2, 0))
        let left-pointing = ((w / 2, h / 2), (w / 2, -h / 2), (-w / 2, 0))
        let fill = if style.fill == none { white } else { style.fill }
        for body in (right-pointing, left-pointing) { line(..body, close: true, fill: fill, stroke: none) }
        for body in (right-pointing, left-pointing) { line(..body, close: true) }

        // The triangles cross at (0, ±h/4); controls leave from there
        line((0, -h / 4), (0, -reach))
        anchor("ctrl", (0, -reach))
        if dual {
            let r = ctx.style.ohmage.invert.radius
            circle((0, h / 4 + r), radius: r, fill: white, stroke: ctx.style.ohmage.invert.stroke)
            line((0, h / 4 + 2 * r), (0, reach))
            anchor("ctrlb", (0, reach))
        }
        if position.len() < 2 {
            anchor("in", (-w / 2, 0))
            anchor("out", (w / 2, 0))
        }
    }
    symbol("logic", name, node, draw: draw, ..params)
}
