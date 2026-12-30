#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": ac-sign
#import cetz.draw: anchor, circle, content, line, mark, polygon, rect

/// Round meter showing `measurand`; `arrow: true` crosses it with a diagonal arrow that
/// leaves the middle free for the text
#let round-meter(name, node, measurand: str, arrow: false, ..params) = {
    // Drawing function
    let draw(ctx, position, style) = {
        let r = style.radius
        // The same arrow as variable resistors (angle, length, mark), broken around the text
        let a = ctx.style.ohmage.arrow
        let half = cetz.util.resolve-number(ctx, a.length) / 2
        let at(d) = (d * calc.cos(a.angle), d * calc.sin(a.angle))
        // Bounds cover the arrow and stay symmetric so the leads stay level
        let reach = if arrow { calc.max(r, at(half).last()) } else { r }
        interface((-r, -reach), (r, reach), io: position.len() < 2)
        circle((0, 0), radius: r, fill: white, ..style)
        content((0, 0), measurand)
        if arrow {
            let gap = 0.55 * r
            line(at(-half), at(-gap), stroke: style.stroke)
            line(at(gap), at(half), stroke: style.stroke, mark: (end: a.symbol, scale: a.scale, fill: cetz.util.resolve-stroke(style.stroke).paint, stroke: 0pt))
        }
    }

    // Constructor call
    symbol("round-meter", name, node, draw: draw, ..params)
}

#let voltmeter(name, node, ..params) = round-meter(name, node, measurand: "V", ..params)
#let ammeter(name, node, ..params) = round-meter(name, node, measurand: "A", ..params)
#let ohmmeter(name, node, ..params) = round-meter(name, node, measurand: $Omega$, ..params)
#let wattmeter(name, node, ..params) = round-meter(name, node, measurand: "W", ..params)
