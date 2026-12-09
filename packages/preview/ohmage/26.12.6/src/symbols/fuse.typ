#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/wire.typ": wire
#import cetz.draw: anchor, circle, floating, line, rect, set-style

/// Fuse symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - supply (bool): mark the supply side (the `in` end) with a filled band (IEC 60617)
/// - asymmetric (bool): older name for `supply`
/// -> content
#let fuse(name, node, supply: false, asymmetric: false, ..params) = {
    assert(type(supply) == bool and type(asymmetric) == bool, message: "supply must be of type bool")
    let supply = supply or asymmetric

    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.width / 2, -style.height / 2), (style.width / 2, style.height / 2), io: position.len() < 2)

        rect((-style.width / 2, -style.height / 2), (style.width / 2, style.height / 2), stroke: style.stroke, fill: style.fill)
        wire((-style.width / 2, 0), (style.width / 2, 0))

        if supply {
            rect((-style.width / 2, -style.height / 2), (-style.width / 2 + float(style.asymmetry * style.width), style.height / 2), stroke: none, fill: style.stroke.paint)
        }
    }

    // Constructor call
    symbol("fuse", name, node, draw: draw, ..params)
}

#let afuse(name, node, ..params) = fuse(name, node, ..params, supply: true)

/// Wiggly fuse (ANSI/IEEE style): one full sine period of wire across the fuse width
#let wfuse(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let hw = style.width / 2
        let amp = style.height / 2
        interface((-hw, -amp), (hw, amp), io: position.len() < 2)
        let points = range(41).map(k => {
            let t = k / 40
            (-hw + 2 * hw * t, amp * calc.sin(2 * calc.pi * t))
        })
        line(..points, stroke: style.stroke)
    }
    symbol("fuse", name, node, draw: draw, ..params)
}
