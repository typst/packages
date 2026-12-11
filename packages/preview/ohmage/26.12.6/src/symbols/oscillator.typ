#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": ac-sign
#import cetz.draw: anchor, circle, line, rect, rotate, scope, set-style

#let block-radius = 0.42

// Keep a waveform upright whatever the symbol's rotation
#let upright(ctx, body) = scope({
    rotate(-ctx.rotation)
    body
})

/// Oscillator: a circle with a sine wave, anchors `in` and `out`
#let oscillator(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "oscillator supports only one node")
    let draw(ctx, position, style) = {
        let r = block-radius
        interface((-r, -r), (r, r))
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        upright(ctx, ac-sign(ctx))
        anchor("in", (-r, 0))
        anchor("out", (r, 0))
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}

/// Voltage-controlled oscillator: a box with a sine wave and a tuning arrow,
/// control input `in` on the left and output `out` on the right
#let vco(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "vco supports only one node")
    let draw(ctx, position, style) = {
        let r = block-radius
        interface((-r, -r), (r, r))
        set-style(stroke: style.stroke)
        rect((-r, -r), (r, r), fill: style.fill)
        upright(ctx, ac-sign(ctx))
        let paint = cetz.util.resolve-stroke(style.stroke).paint
        line((-r * 0.7, -r * 0.7), (r * 0.7, r * 0.7), mark: (end: ">", fill: paint, scale: 0.5))
        anchor("in", (-r, 0))
        anchor("out", (r, 0))
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}

/// Crystal oscillator: a circle holding the crystal resonator, anchors `in` and `out`
#let xosc(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "xosc supports only one node")
    let draw(ctx, position, style) = {
        let r = block-radius
        interface((-r, -r), (r, r))
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        // Quartz plate between two electrodes, as in the crystal symbol
        rect((-0.07, -0.16), (0.07, 0.16))
        line((-0.14, -0.12), (-0.14, 0.12))
        line((0.14, -0.12), (0.14, 0.12))
        line((-r, 0), (-0.14, 0))
        line((0.14, 0), (r, 0))
        anchor("in", (-r, 0))
        anchor("out", (r, 0))
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}
