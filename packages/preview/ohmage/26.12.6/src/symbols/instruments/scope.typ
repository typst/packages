#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: line, rect, set-style

/// Oscilloscope: a box with a screen showing a trace, between `in` and `out` like a meter
#let oscilloscope(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, hh) = (0.6, 0.45)
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-hw, -hh), (hw, hh), fill: white)
        let (sw, sh) = (0.45, 0.32)
        rect((-sw, -sh), (sw, sh))
        line(..range(25).map(k => {
            let t = k / 24
            (-0.85 * sw + 1.7 * sw * t, 0.55 * sh * calc.sin(2 * calc.pi * t))
        }))
    }
    symbol("round-meter", name, node, draw: draw, ..params)
}
