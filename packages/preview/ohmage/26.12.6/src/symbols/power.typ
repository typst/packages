#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": ac-sign, dc-sign
#import cetz.draw: content, line, rect, rotate, scale, scope, translate

// Current-type mark for one side of a converter, kept upright whatever the symbol's rotation
#let quantity-mark(ctx, at, kind, phases) = scope({
    translate(at)
    rotate(-ctx.rotation)
    // With a phase count, centre the "3~" pair on the mark point so it fits whichever way the box is turned
    let counted = kind == "ac" and phases > 1
    if counted { translate((0.07, 0)) }
    scale(if counted { 0.4 } else { 0.5 })
    if kind == "dc" { dc-sign(ctx) } else {
        ac-sign(ctx)
        if counted { content((-0.4, 0), text(size: 0.8em, str(phases)), anchor: "east") }
    }
})

/// Power converter block (IEC 60617): a square split by a diagonal, the input
/// current type in the upper-left half and the output current type in the lower-right half
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - input ('ac' | 'dc'): current type on the input side
/// - output ('ac' | 'dc'): current type on the output side
/// - phases (int): number of phases written before the AC marks (1 draws none)
/// -> content
#let power-converter(name, node, input: "ac", output: "dc", phases: 1, ..params) = {
    assert(input in ("ac", "dc") and output in ("ac", "dc"), message: "input and output must be 'ac' or 'dc'")
    assert(type(phases) == int and phases >= 1, message: "phases must be a positive integer")

    let draw(ctx, position, style) = {
        let half = style.size / 2
        interface((-half, -half), (half, half), io: position.len() < 2)
        rect((-half, -half), (half, half), fill: style.fill, stroke: style.stroke)
        line((-half, -half), (half, half), stroke: style.stroke)
        // Marks sit between the triangle's centroid (1/3) and the quarter point (1/2), clear of the edges and the diagonal
        let k = half * 0.42
        quantity-mark(ctx, (-k, k), input, phases)
        quantity-mark(ctx, (k, -k), output, phases)
    }

    symbol("power-converter", name, node, draw: draw, ..params)
}

#let acdc(name, node, ..params) = power-converter(name, node, input: "ac", output: "dc", ..params)
#let dcac(name, node, ..params) = power-converter(name, node, input: "dc", output: "ac", ..params)
#let dcdc(name, node, ..params) = power-converter(name, node, input: "dc", output: "dc", ..params)
#let acac(name, node, ..params) = power-converter(name, node, input: "ac", output: "ac", ..params)
