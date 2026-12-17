#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/symbols/wire.typ": wire
#import cetz.draw: anchor, circle, content, floating, hide, line, mark, scale, set-origin, set-style, translate

#let mosfet(
    name,
    node,
    channel: "n",
    envelope: false,
    mode: "enhancement",
    bulk: "internal",
    body-diode: false,
    double-gate: false,
    ..params,
) = {
    assert(type(envelope) == bool, message: "envelope must be of type bool")
    assert(not double-gate or bulk == none, message: "a double-gate MOSFET needs bulk: none (the second gate takes the bulk side)")
    assert(mode in ("enhancement", "depletion"), message: "mode must be `enhancement` or `depletion`")
    assert(channel in ("p", "n"), message: "channel must be `p` or `n`")
    assert(bulk in ("internal", "external", none), message: "substrate must be `internal`, `external` or none")

    // Drawing function
    let draw(ctx, position, style) = {
        let (height, width, base-width, base-spacing, radius) = style
        let diode-x = 0.4
        interface((-height, -width / 2), (if body-diode { diode-x + 0.15 } else { 0 }, width / 2))

        let center = (-height / 2, 0)

        anchor("d", (0, width / 2))
        anchor("s", (0, -width / 2))
        if bulk == "external" {
            anchor("bulk", (0, 0))
        }

        set-style(stroke: style.stroke)
        if envelope {
            circle(center, radius: radius, fill: style.fill, name: "c")
        } else {
            hide(circle((0, 0), radius: radius, fill: style.fill, name: "c"))
        }

        if mode == "enhancement" {
            let bar-length = (base-width - 2 * base-spacing) / 3
            for i in range(3) {
                line((-height, -base-width / 2 + i * (bar-length + base-spacing)), (rel: (0, bar-length)))
            }
        } else {
            line((-height, -base-width / 2), (rel: (0, base-width)))
        }
        if bulk == "internal" {
            wire((0, 0), (0, -width / 2))
        }
        wire("d", (rel: (0, 0)), (rel: (-height, 0)))
        wire("s", (rel: (0, 0)), (rel: (-height, 0)))

        anchor("gl", (rel: (-3 * height / 4, width / 2), to: center))

        if bulk != none {
            wire((-height, 0), (rel: (height, 0)))
            mark(((-height, 0), 50%, (rel: (height, 0))), (-height, 0), symbol: if (channel == "n") { ">" } else { "<" }, fill: black, anchor: "center")
            wire("gl", (rel: (0, -width)), (rel: (-height / 4, 0)))
            anchor("g", (rel: (-height, -width / 2), to: center))
        } else {
            wire("gl", (rel: (0, -width / 2)), (rel: (0, -width / 2)))
            wire((rel: (0, -width / 2)), (rel: (-height / 2, 0)))
            anchor("g", (rel: (-height / 2, -width / 2)))

            mark(
                (
                    -height / 2,
                    if (channel == "n") { -width / 2 } else { width / 2 },
                ),
                (rel: (height, 0)),
                symbol: if (channel == "n") { ">" } else { "<" },
                fill: black,
                anchor: "center",
            )
        }

        if double-gate {
            // Second gate plate on the other side of the channel, its lead to `g2` between drain and source
            let x = -height + style.base-distance
            line((x, -0.3), (x, 0.3))
            line((x, 0), (0, 0))
            anchor("g2", (0, 0))
        }

        if body-diode {
            // Parallel diode from source to drain (n-channel) or drain to source (p-channel)
            let (s, up) = (0.12, if channel == "n" { 1 } else { -1 })
            line((0, width / 2), (diode-x, width / 2), (diode-x, -width / 2), (0, -width / 2))
            let (tip, back) = (s * up, -0.8 * s * up)
            line((diode-x - s, back), (diode-x + s, back), (diode-x, tip), close: true, fill: cetz.util.resolve-stroke(style.stroke).paint)
            line((diode-x - s, tip), (diode-x + s, tip))
        }
    }

    // Constructor call
    symbol("mosfet", name, node, draw: draw, ..params)
}

/// High-electron-mobility transistor: a double channel bar (the two-dimensional electron gas)
/// with the gate on it; anchors `g`, `d`, `s`
#let hemt(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "hemt supports only one node")
    let draw(ctx, position, style) = {
        let (h, w, bw) = (style.height, style.width, style.base-width)
        let gap = 0.08
        let lead = 0.55
        interface((-h - gap - lead, -w / 2), (0, w / 2))
        set-style(stroke: style.stroke)
        line((-h, -bw / 2), (-h, bw / 2))
        line((-h - gap, -bw / 2), (-h - gap, bw / 2))
        line((-h, w / 2), (0, w / 2))
        line((-h, -w / 2), (0, -w / 2))
        line((-h - gap, 0), (-h - gap - lead, 0))
        anchor("d", (0, w / 2))
        anchor("s", (0, -w / 2))
        anchor("g", (-h - gap - lead, 0))
    }
    symbol("mosfet", name, node, draw: draw, ..params)
}

/// Ion-sensitive FET: an enhancement MOSFET whose gate sits in an open electrolyte container,
/// biased through the reference electrode `ref` (also `g`) entering from above; anchors `d`, `s`
#let isfet(name, node, channel: "n", ..params) = {
    assert(params.pos().len() == 0, message: "isfet supports only one node")
    assert(channel in ("n", "p"), message: "channel must be `n` or `p`")
    let draw(ctx, position, style) = {
        let (h, w, bw, sp, gd) = (style.height, style.width, style.base-width, style.base-spacing, style.base-distance)
        let (left, wall, top) = (-h - 0.65, -h - gd / 2, 0.65)
        interface((left, -w / 2 - 0.2), (0, 1.05))
        set-style(stroke: style.stroke)
        // Enhancement channel in three segments, drain, source and bulk with the channel arrow
        let bar = (bw - 2 * sp) / 3
        for i in range(3) { line((-h, -bw / 2 + i * (bar + sp)), (rel: (0, bar))) }
        line((-h, w / 2), (0, w / 2))
        line((-h, -w / 2), (0, -w / 2))
        line((-h, 0), (0, 0))
        line((0, 0), (0, -w / 2))
        mark(((-h, 0), 50%, (0, 0)), (-h, 0), symbol: if channel == "n" { ">" } else { "<" }, fill: cetz.util.resolve-stroke(style.stroke).paint, anchor: "center")
        // Gate plate inside the open container, reference electrode dipping into it
        line((-h - gd, -bw / 2), (-h - gd, bw / 2))
        line((left, top), (left, -w / 2 - 0.2), (wall, -w / 2 - 0.2), (wall, top))
        let ref-x = (left + wall) / 2 - 0.05
        line((ref-x, 1.05), (ref-x, 0))
        anchor("ref", (ref-x, 1.05))
        anchor("g", (ref-x, 1.05))
        anchor("d", (0, w / 2))
        anchor("s", (0, -w / 2))
    }
    symbol("mosfet", name, node, draw: draw, ..params)
}

#let pmos(name, node, ..params) = mosfet(name, node, channel: "p", ..params)
#let nmos(name, node, ..params) = mosfet(name, node, channel: "n", ..params)
#let pmosd(name, node, ..params) = mosfet(name, node, channel: "p", mode: "depletion", ..params)
#let nmosd(name, node, ..params) = mosfet(name, node, channel: "n", mode: "depletion", ..params)
