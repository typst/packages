#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, arc, circle, line, rect, set-style

/// Wire crossing without a connection: a horizontal and a vertical wire through one point,
/// the horizontal one hopping over the other unless jump is false.
/// Anchors: `west`, `east`, `north`, `south`.
#let crossing(name, node, jump: true, ..params) = {
    assert(params.pos().len() == 0, message: "crossing supports only one node")
    let draw(ctx, position, style) = {
        let (reach, r) = (0.35, 0.12)
        interface((-reach, -reach), (reach, reach))
        set-style(stroke: ctx.style.ohmage.wire.stroke)
        line((0, -reach), (0, reach))
        if jump {
            // Angular hop over the vertical wire
            line((-reach, 0), (-r, 0), (-0.55 * r, r), (0.55 * r, r), (r, 0), (reach, 0))
        } else {
            line((-reach, 0), (reach, 0))
        }
        anchor("west", (-reach, 0))
        anchor("east", (reach, 0))
        anchor("north", (0, reach))
        anchor("south", (0, -reach))
    }
    symbol("node", name, node, draw: draw, ..params)
}

/// IEC 60617 socket (female contact): a half circle open to the right, lead `in` on the left
#let socket(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "socket supports only one node")
    let draw(ctx, position, style) = {
        let r = 0.18
        interface((-0.4, -r), (r, r))
        set-style(stroke: ctx.style.ohmage.wire.stroke)
        line((-0.4, 0), (-r, 0))
        arc((0, r), radius: r, start: 90deg, stop: 270deg)
        anchor("in", (-0.4, 0))
    }
    symbol("node", name, node, draw: draw, ..params)
}

/// IEC 60617 plug (male contact): a lead ending in a solid bar, lead `in` on the left
#let plug(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "plug supports only one node")
    let draw(ctx, position, style) = {
        interface((-0.4, -0.06), (0.18, 0.06))
        set-style(stroke: ctx.style.ohmage.wire.stroke)
        line((-0.4, 0), (0, 0))
        rect((0, -0.05), (0.18, 0.05), fill: black)
        anchor("in", (-0.4, 0))
    }
    symbol("node", name, node, draw: draw, ..params)
}

/// BNC (coaxial) connector: a circle with the centre contact; signal lead `in` on the left,
/// shield lead `shield` below
#let bnc(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "bnc supports only one node")
    let draw(ctx, position, style) = {
        let r = 0.2
        interface((-0.5, -0.45), (r, r))
        set-style(stroke: ctx.style.ohmage.wire.stroke)
        circle((0, 0), radius: r)
        circle((0, 0), radius: 0.035, fill: black)
        line((-0.5, 0), (0, 0))
        line((0, -r), (0, -0.45))
        anchor("in", (-0.5, 0))
        anchor("shield", (0, -0.45))
    }
    symbol("node", name, node, draw: draw, ..params)
}
