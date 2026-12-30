#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, circle, content, line, rect, set-style

// Square block on one or two nodes; `inside` draws the marking and receives the half side
#let square-block(name, node, inside, ..params) = {
    let draw(ctx, position, style) = {
        let h = style.size / 2
        interface((-h, -h), (h, h), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-h, -h), (h, h), fill: style.fill)
        inside(h)
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

// Round block (summing point, mixer) with pins on its four sides: `in` (left), `out` (right),
// `top` and `bottom` for further inputs
#let round-block(name, node, inside, ..params) = {
    let draw(ctx, position, style) = {
        let r = 0.3
        interface((-r, -r), (r, r), io: position.len() < 2)
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        inside(r)
        anchor("top", (0, r))
        anchor("bottom", (0, -r))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// Summing point of a block diagram: a circle split by a plus cross. Pins `in`, `out`, `top`, `bottom`.
#let adder(name, node, ..params) = round-block(name, node, r => {
    line((-r, 0), (r, 0))
    line((0, -r), (0, r))
}, ..params)

/// Mixer (multiplier): a circle with a diagonal cross. Pins `in`, `out`, `top`, `bottom`.
#let mixer(name, node, ..params) = round-block(name, node, r => {
    let d = r / calc.sqrt(2)
    line((-d, -d), (d, d))
    line((-d, d), (d, -d))
}, ..params)

/// Phase shifter: a block marked with the phase change
#let phaseshifter(name, node, ..params) = square-block(name, node, h => content((0, 0), $Delta phi$), ..params)

/// Attenuator with a pi network inside: series element on top, shunt elements at both ends
#let piattenuator(name, node, ..params) = square-block(name, node, h => {
    let (y, w, t) = (0.4 * h, 0.28 * h, 0.11 * h)
    line((-0.75 * h, y), (0.75 * h, y))
    rect((-w, y - t), (w, y + t), fill: white)
    for x in (-0.5 * h, 0.5 * h) {
        line((x, y), (x, -0.6 * h))
        rect((x - t, -0.1 * h - w), (x + t, -0.1 * h + w), fill: white)
    }
    line((-0.75 * h, -0.6 * h), (0.75 * h, -0.6 * h))
}, ..params)

/// Attenuator with a T network inside: two series elements and a shunt element between them
#let tattenuator(name, node, ..params) = square-block(name, node, h => {
    let (y, w, t) = (0.4 * h, 0.22 * h, 0.11 * h)
    line((-0.75 * h, y), (0.75 * h, y))
    for x in (-0.4 * h, 0.4 * h) { rect((x - w, y - t), (x + w, y + t), fill: white) }
    line((0, y), (0, -0.6 * h))
    rect((-t, -0.1 * h - 1.3 * w), (t, -0.1 * h + 1.3 * w), fill: white)
    line((-0.75 * h, -0.6 * h), (0.75 * h, -0.6 * h))
}, ..params)

/// Fast Fourier transform block
#let fft(name, node, ..params) = square-block(name, node, h => content((0, 0), text(size: 0.8em)[FFT]), ..params)

/// Digital signal processor block
#let dsp(name, node, ..params) = square-block(name, node, h => content((0, 0), text(size: 0.8em)[DSP]), ..params)

/// Sine table (lookup) block: one sine period across the block
#let sinetable(name, node, ..params) = square-block(name, node, h => {
    line(..range(25).map(k => {
        let t = k / 24
        (-0.7 * h + 1.4 * h * t, 0.45 * h * calc.sin(2 * calc.pi * t))
    }))
}, ..params)

/// Sigmoid (soft limiter) block: an S-shaped transfer curve on axes
#let sigmoid(name, node, ..params) = square-block(name, node, h => {
    line((-0.7 * h, 0), (0.7 * h, 0))
    line((0, -0.7 * h), (0, 0.7 * h))
    line(..range(25).map(k => {
        let x = -0.65 * h + 1.3 * h * k / 24
        (x, 0.5 * h * calc.tanh(4 * x / h))
    }))
}, ..params)

/// Saturation (hard limiter) block: a straight transfer line clipped flat at both ends
#let saturation(name, node, ..params) = square-block(name, node, h => {
    line((-0.7 * h, 0), (0.7 * h, 0))
    line((0, -0.7 * h), (0, 0.7 * h))
    line((-0.65 * h, -0.45 * h), (-0.3 * h, -0.45 * h), (0.3 * h, 0.45 * h), (0.65 * h, 0.45 * h))
}, ..params)

/// Two-port network: a block between `in` and `out` with optional text inside
///
/// - body (content): text inside the block
#let twoport(name, node, body: none, ..params) = square-block(name, node, h => {
    if body != none { content((0, 0), body) }
}, ..params)

/// Four-port network: a block with leads `port1` (top left), `port2` (bottom left),
/// `port3` (top right) and `port4` (bottom right)
///
/// - body (content): text inside the block
#let fourport(name, node, body: none, ..params) = {
    assert(params.pos().len() == 0, message: "a four-port network supports only one node")
    let draw(ctx, position, style) = {
        let h = style.size / 2
        let (lead, y) = (0.35, 0.5 * h)
        interface((-h - lead, -h), (h + lead, h))
        set-style(stroke: style.stroke)
        rect((-h, -h), (h, h), fill: style.fill)
        if body != none { content((0, 0), body) }
        for (pin, x, sy) in (("port1", -1, 1), ("port2", -1, -1), ("port3", 1, 1), ("port4", 1, -1)) {
            line((x * h, sy * y), (x * (h + lead), sy * y))
            anchor(pin, (x * (h + lead), sy * y))
        }
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}
