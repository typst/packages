#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, arc, circle, hide, line, mark, merge-path, rect, set-style

#let turn-radius = 0.12
#let lead-length = 0.35
#let winding-gap = 0.3
#let core-half-gap = 0.07

#let normalize-winding(winding) = {
    assert(type(winding) == dictionary and "name" in winding, message: "each winding needs at least a name")
    let side = winding.at("side", default: left)
    let side = if side in (left, "left") { "left" } else if side in (right, "right") { "right" } else {
        panic("winding side must be left or right")
    }
    let dot = winding.at("dot", default: none)
    assert(dot in (none, "start", "end"), message: "winding dot must be none, 'start' or 'end'")
    let turns = winding.at("turns", default: 4)
    assert(type(turns) == int and turns >= 1, message: "winding turns must be a positive integer")
    (name: winding.name, side: side, turns: turns, dot: dot, tap: winding.at("tap", default: false))
}

// One coil: `turns` half-circles stacked downwards from `top`, bulging towards the core,
// with horizontal leads pointing away from it. Anchors: <name>-start/-end/-tap, aliases <name>1/<name>2.
#let draw-winding(winding, top) = {
    let toward-core = if winding.side == "left" { 1 } else { -1 }
    let base-x = -toward-core * (core-half-gap + 0.08 + turn-radius)
    let lead-x = base-x - toward-core * lead-length
    let bottom = top - 2 * turn-radius * winding.turns
    let (start-angle, stop-angle) = if winding.side == "left" { (90deg, -90deg) } else { (90deg, 270deg) }
    for i in range(winding.turns) {
        arc((base-x, top - 2 * i * turn-radius), radius: turn-radius, start: start-angle, stop: stop-angle)
    }
    line((lead-x, top), (base-x, top))
    line((base-x, bottom), (lead-x, bottom))
    anchor(winding.name + "-start", (lead-x, top))
    anchor(winding.name + "-end", (lead-x, bottom))
    anchor(winding.name + "1", (lead-x, top))
    anchor(winding.name + "2", (lead-x, bottom))

    if winding.tap {
        let middle = top - 2 * turn-radius * calc.floor(winding.turns / 2)
        line((base-x, middle), (lead-x, middle))
        anchor(winding.name + "-tap", (lead-x, middle))
    }
    if winding.dot != none {
        // Polarity dot just outside the coil, next to the marked end
        let dot-y = if winding.dot == "start" { top + 0.1 } else { bottom - 0.1 }
        circle((base-x - toward-core * 0.12, dot-y), radius: 0.035, fill: black)
    }
}

/// Transformer symbol to use inside a circuit
///
/// Without `windings` it draws the IEC two-circle symbol. With `windings` it draws each coil
/// with its own number of turns on either side of the core, which also sets its height.
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - windings (none | array): coils as dictionaries (name, side: left | right, turns, dot: none | "start" | "end", tap)
/// - core (none | 'iron' | 'ferrite'): core drawn between the windings
/// -> content
#let transformer(name, node, windings: none, core: "iron", ..params) = {
    assert(core in (none, "iron", "ferrite"), message: "core must be none, 'iron' or 'ferrite'")
    if windings != none {
        let windings = windings.map(normalize-winding)
        let side-height(side) = {
            let coils = windings.filter(w => w.side == side)
            coils.fold(0, (total, w) => total + 2 * turn-radius * w.turns) + calc.max(0, coils.len() - 1) * winding-gap
        }
        let draw(ctx, position, style) = {
            let height = calc.max(side-height("left"), side-height("right"))
            let reach = core-half-gap + 0.08 + turn-radius + lead-length
            interface((-reach, -height / 2 - 0.2), (reach, height / 2 + 0.2))
            set-style(stroke: style.stroke)

            if core != none {
                let core-stroke = if core == "ferrite" { (dash: "dashed") } else { (:) }
                for x in (-core-half-gap / 2, core-half-gap / 2) {
                    line((x, height / 2 + 0.1), (x, -height / 2 - 0.1), stroke: core-stroke)
                }
            }
            // Each side is stacked top to bottom and centred on the core
            for side in ("left", "right") {
                let top = side-height(side) / 2
                for winding in windings.filter(w => w.side == side) {
                    draw-winding(winding, top)
                    top -= 2 * turn-radius * winding.turns + winding-gap
                }
            }
        }
        return symbol("transformer", name, node, draw: draw, ..params)
    }

    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.distance / 2 - style.radius, -style.radius), (style.distance / 2 + style.radius, style.radius), io: position.len() < 2)

        set-style(circle: (radius: style.radius))
        merge-path(
            join: false,
            stroke: none,
            fill: style.fill,
            {
                circle((-style.distance / 2, 0))
                circle((style.distance / 2, 0))
            },
        )

        set-style(stroke: style.stroke)
        circle((-style.distance / 2, 0))
        circle((style.distance / 2, 0))
    }

    // Constructor call
    symbol("transformer", name, node, draw: draw, ..params)
}
