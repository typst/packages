#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: circle, line, rect, set-style

// Filled arrowhead with its tip at `tip`, pointing along `dir` (1: right, -1: left)
#let arrowhead(tip, dir, paint, length: 0.15, half: 0.07) = {
    let (x, y) = tip
    line((x, y), (x - dir * length, y + half), (x - dir * length, y - half), close: true, fill: paint, stroke: none)
}

// Two arrowheads facing each other across `gap`, fed from leads reaching to plus or minus `reach`
#let facing-arrows(reach, gap, paint) = {
    let (length, half) = (0.2, 0.09)
    line((-reach, 0), (-gap - length, 0))
    line((reach, 0), (gap + length, 0))
    arrowhead((-gap, 0), 1, paint, length: length, half: half)
    arrowhead((gap, 0), -1, paint, length: length, half: half)
}

/// Spark gap: two arrowheads pointing at each other across a small gap
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - enclosed (bool): draw the gap inside a circle
/// - dot (bool): add the gas-filled dot under the gap
/// -> content
#let sparkgap(name, node, enclosed: false, dot: false, ..params) = {
    let draw(ctx, position, style) = {
        let hw = style.width / 2
        interface((-hw, -hw), (hw, hw), io: position.len() < 2)
        set-style(stroke: style.stroke)
        let paint = cetz.util.resolve-stroke(style.stroke).paint
        if enclosed { circle((0, 0), radius: hw, fill: style.fill) }
        facing-arrows(hw, 0.05, paint)
        if dot { circle((0, -0.22), radius: 0.045, fill: paint, stroke: none) }
    }
    symbol("fuse", name, node, draw: draw, ..params)
}

/// Gas-filled surge arrester: IEC draws the fuse box with an arrow from `in` to its centre,
/// IEEE a circle holding two facing arrows and the gas dot
#let surgearrester(name, node, ..params) = {
    let draw(ctx, position, style) = {
        set-style(stroke: style.stroke)
        let paint = cetz.util.resolve-stroke(style.stroke).paint
        let hw = style.width / 2
        if style.variant == "iec" {
            let hh = style.height / 2
            interface((-hw, -hh), (hw, hh), io: position.len() < 2)
            rect((-hw, -hh), (hw, hh), fill: style.fill)
            line((-hw, 0), (-0.2, 0))
            arrowhead((0, 0), 1, paint, length: 0.2, half: 0.09)
        } else {
            interface((-hw, -hw), (hw, hw), io: position.len() < 2)
            circle((0, 0), radius: hw, fill: style.fill)
            facing-arrows(hw, 0.05, paint)
            circle((0, -0.22), radius: 0.045, fill: paint, stroke: none)
        }
    }
    symbol("fuse", name, node, draw: draw, ..params)
}
