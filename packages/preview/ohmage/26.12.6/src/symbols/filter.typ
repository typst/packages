#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: line, rect, set-style

#let kinds = ("lowpass", "highpass", "bandpass", "bandstop", "allpass", "notch", "resonant")

// One sine period centred on (0, y), as the frequency marks of the IEC filter symbol
#let tilde(y, width, amp) = line(..range(21).map(k => {
    let t = k / 20
    (-width / 2 + width * t, y + amp * calc.sin(2 * calc.pi * t))
}))

// Frequency response sketched on small axes: gain against frequency, in straight segments
#let response(kind, h) = {
    let (x0, x1, lo, hi) = (-0.6 * h, 0.65 * h, -0.32 * h, 0.2 * h)
    line((x0, 0.55 * h), (x0, -0.6 * h), (x1, -0.6 * h))
    let (a, b, c, d) = (x0 + 0.3 * h, x0 + 0.5 * h, x0 + 0.75 * h, x0 + 0.95 * h)
    let points = if kind == "lowpass" {
        ((x0, hi), (b, hi), (c, lo), (x1, lo))
    } else if kind == "highpass" {
        ((x0, lo), (b, lo), (c, hi), (x1, hi))
    } else if kind == "bandpass" {
        ((x0, lo), (a, lo), (b, hi), (c, hi), (d, lo), (x1, lo))
    } else if kind == "bandstop" {
        ((x0, hi), (a, hi), (b, lo), (c, lo), (d, hi), (x1, hi))
    } else if kind == "allpass" {
        ((x0, hi), (x1, hi))
    } else if kind == "notch" {
        ((x0, hi), (b, hi), ((b + c) / 2, lo), (c, hi), (x1, hi))
    } else {
        ((x0, lo), (b, lo), ((b + c) / 2, 0.45 * h), (c, lo), (x1, lo))
    }
    line(..points)
}

/// Filter block. IEC style: three stacked frequency marks (high on top, low at the bottom),
/// the blocked bands struck through. IEEE style: a sketch of the frequency response.
/// `notch` and `resonant` are drawn as a response sketch in both styles.
///
/// - kind (str): "lowpass", "highpass", "bandpass", "bandstop", "allpass", "notch" or "resonant"
#let filter(name, node, kind: "lowpass", ..params) = {
    assert(kind in kinds, message: "kind must be one of " + kinds.join(", "))
    let draw(ctx, position, style) = {
        let h = style.size / 2
        interface((-h, -h), (h, h), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-h, -h), (h, h), fill: style.fill)
        if style.variant == "iec" and kind not in ("notch", "resonant") {
            let (gap, width, amp) = (0.5 * h, 0.9 * h, 0.12 * h)
            let blocked = (
                lowpass: (1,), highpass: (-1,), bandpass: (1, -1), bandstop: (0,), allpass: (),
            ).at(kind)
            for level in (1, 0, -1) {
                let y = level * gap
                tilde(y, width, amp)
                if level in blocked { line((-0.18 * h, y - 0.2 * h), (0.18 * h, y + 0.2 * h)) }
            }
        } else {
            response(kind, h)
        }
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

#let lowpass(name, node, ..params) = filter(name, node, kind: "lowpass", ..params)
#let highpass(name, node, ..params) = filter(name, node, kind: "highpass", ..params)
#let bandpass(name, node, ..params) = filter(name, node, kind: "bandpass", ..params)
#let bandstop(name, node, ..params) = filter(name, node, kind: "bandstop", ..params)
#let allpass(name, node, ..params) = filter(name, node, kind: "allpass", ..params)
#let notch(name, node, ..params) = filter(name, node, kind: "notch", ..params)
#let resonant(name, node, ..params) = filter(name, node, kind: "resonant", ..params)
