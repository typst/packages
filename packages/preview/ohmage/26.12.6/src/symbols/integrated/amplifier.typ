#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, content, line, set-style

/// Amplifier triangle with optional differential inputs and outputs, a cut tip (OTA),
/// gain resistor pins (instrumentation amplifier) and a gain control (VGA)
///
/// Anchors: `in` (one input) or `plus`/`minus` (two inputs), `out` (one output) or
/// `outp`/`outn` (two outputs), `rg1`/`rg2` with gain pins, `ctrl` with a gain control.
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - inputs (1 | 2): single-ended or differential input
/// - outputs (1 | 2): single-ended or differential output
/// - signs (bool): mark differential pins with + and -
/// - invert (bool): put the minus input at the bottom
/// - cut (bool): truncate the tip, as for a transconductance amplifier
/// - gain-pins (bool): add gain resistor pins on the top and bottom edges
/// - adjustable (bool): add a gain control arrow and pin
/// -> content
#let amplifier(name, node, inputs: 1, outputs: 1, signs: true, invert: false, cut: false, gain-pins: false, adjustable: false, ..params) = {
    assert(inputs in (1, 2) and outputs in (1, 2), message: "inputs and outputs must be 1 or 2")
    assert(params.pos().len() == 0, message: "amplifiers support only one node")

    let draw(ctx, position, style) = {
        let (w, h, d) = (style.width, style.height, style.sign-delta)
        let (left, right) = (-w / 2, w / 2)
        // Height of the slanted top edge at x (the bottom edge mirrors it)
        let edge(x) = h / 2 * (right - x) / w
        let tip = if cut { right - w / 3 } else { right }
        // The gain arrow is the variable-resistor arrow (angle, length, mark) centred on the body
        let a = ctx.style.ohmage.arrow
        // long enough to cross the whole triangle
        let half = calc.max(cetz.util.resolve-number(ctx, a.length) / 2, 0.7 * w)
        let at(d) = (d * calc.cos(a.angle), d * calc.sin(a.angle))
        if adjustable {
            // The arrow reaches beyond the body, so the bounds grow to include it
            interface((calc.min(left, at(-half).at(0)), calc.min(-h / 2, at(-half).at(1))), (right, calc.max(h / 2, at(half).at(1))))
        } else {
            interface((left, -h / 2), (right, h / 2))
        }
        set-style(stroke: style.stroke)

        let body = if cut { ((left, h / 2), (tip, edge(tip)), (tip, -edge(tip)), (left, -h / 2)) } else {
            ((left, h / 2), (right, 0), (left, -h / 2))
        }
        line(..body, close: true, fill: style.fill)

        let sign(at, kind) = {
            let s = style.sign-size
            line((at.at(0) - s, at.at(1)), (at.at(0) + s, at.at(1)), stroke: style.sign-stroke)
            if kind == "+" { line((at.at(0), at.at(1) - s), (at.at(0), at.at(1) + s), stroke: style.sign-stroke) }
        }

        if inputs == 1 {
            anchor("in", (left, 0))
        } else {
            let sgn = if invert { -1 } else { 1 }
            anchor("minus", (left, sgn * d))
            anchor("plus", (left, -sgn * d))
            if signs {
                sign((left + style.padding, sgn * d), "-")
                sign((left + style.padding, -sgn * d), "+")
            }
        }

        if outputs == 1 {
            if cut { line((tip, 0), (right, 0)) }
            anchor("out", (right, 0))
        } else {
            // Differential outputs leave the slanted edges where they cross y = ±d/2 and run to the right
            let y = d / 2
            let start = right - w * 2 * y / h
            line((start, y), (right, y))
            line((start, -y), (right, -y))
            anchor("outp", (right, y))
            anchor("outn", (right, -y))
            if signs {
                // Put the output signs where the triangle is tall enough to hold them with a margin
                let sign-x = right - w * 2 * (y + style.sign-size + 0.07) / h
                sign((sign-x, y), "+")
                sign((sign-x, -y), "-")
            }
        }

        if gain-pins {
            let x = left + w / 3
            line((x, edge(x)), (x, h / 2))
            line((x, -edge(x)), (x, -h / 2))
            anchor("rg1", (x, h / 2))
            anchor("rg2", (x, -h / 2))
        }

        if adjustable {
            let paint = cetz.util.resolve-stroke(style.stroke).paint
            line(at(-half), at(half), stroke: style.stroke, mark: (end: a.symbol, scale: a.scale, fill: paint, stroke: 0pt))
            line((0, -edge(0)), (0, -h / 2))
            anchor("ctrl", (0, -h / 2))
        }
    }

    symbol("opamp", name, node, draw: draw, ..params)
}

#let amp(name, node, ..params) = amplifier(name, node, inputs: 1, ..params)
#let fdopamp(name, node, ..params) = amplifier(name, node, inputs: 2, outputs: 2, ..params)
#let ota(name, node, ..params) = amplifier(name, node, inputs: 2, cut: true, ..params)
#let inamp(name, node, ..params) = amplifier(name, node, inputs: 2, gain-pins: true, ..params)
#let vga(name, node, ..params) = amplifier(name, node, inputs: 1, adjustable: true, ..params)
