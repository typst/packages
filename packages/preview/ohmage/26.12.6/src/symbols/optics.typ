#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, line, rect, set-style

/// Optical fibre: a cladding tube around the core, between `in` and `out`
#let fibre(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, hh) = (0.7, 0.12)
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        line((-hw, hh), (hw, hh))
        line((-hw, -hh), (hw, -hh))
        line((-hw, 0), (hw, 0), stroke: (dash: "dashed", thickness: 0.5pt))
        line((-hw, -hh), (-hw, hh))
        line((hw, -hh), (hw, hh))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}

/// Mach-Zehnder modulator: the light splits into two arms that join again; the drive
/// electrode over the upper arm is anchor `rf`
#let mzm(name, node, ..params) = {
    let draw(ctx, position, style) = {
        let (hw, hh, arm) = (0.9, 0.5, 0.22)
        interface((-hw, -hh), (hw, hh), io: position.len() < 2)
        set-style(stroke: style.stroke)
        rect((-hw, -hh), (hw, hh), fill: style.fill)
        let (a, b) = (-0.55 * hw, 0.55 * hw)
        line((-hw, 0), (a, 0), (a + 0.15, arm), (b - 0.15, arm), (b, 0), (hw, 0))
        line((a, 0), (a + 0.15, -arm), (b - 0.15, -arm), (b, 0))
        // Drive electrode over the upper arm, its lead to the top edge
        rect((-0.3, arm + 0.06), (0.3, arm + 0.12), fill: cetz.util.resolve-stroke(style.stroke).paint)
        line((0, arm + 0.12), (0, hh + 0.3))
        anchor("rf", (0, hh + 0.3))
    }
    symbol("power-converter", name, node, draw: draw, ..params)
}
