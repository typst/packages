#import "deps.typ": cetz
#import "decorations.typ": decoration, resolve-decoration, flow, voltage
#import "symbols/node.typ": node
#import "symbols/wire.typ": wire
#import "styles.typ": default
#import "utils.typ": get-label-anchor, opposite-anchor, resolve-relative, get-full-length
#import cetz.styles: merge
#import cetz.draw: anchor, circle, copy-anchors, for-each-anchor, get-ctx, group, hide, move-to, on-layer, rect, scope

#let typst-angle = angle

/// Low-level function for creating circuit symbols. Used internally for all built-in symbols and can also be used to create custom ones.
///
/// https://github.com/hkngln/ohmage#custom
///
/// - draw (func): drawing function
/// - label (content | dict): label content
/// - i (content | dict): current decoration
/// - f (content | dict): flow decoration
/// - u (content | dict): voltage decoration
/// - n (str): ends nodes types
/// - position (ratio): position of the symbol
/// - scale (float): scaling factor
/// - angle (angle): rotation angle
/// - pin (str): anchor that lands on the node instead of the symbol's origin (one-node symbols)
/// - debug (bool): debug mode (displays anchors)
/// -> content
#let symbol(
    uid,
    name,
    draw: none,
    label: none,
    i: none,
    f: none,
    u: none,
    n: none,
    position: 50%,
    angle: 0deg,
    pin: none,
    debug: none,
    ..params,
) = {
    assert(pin == none or (type(pin) == str and params.pos().len() == 1), message: "pin must be an anchor name, for symbols placed with one node")
    assert(params.pos().len() in (1, 2), message: "only 1 or 2 nodes are accepted")
    assert(params.pos().len() == 1 or angle == 0deg, message: "cannot use rotate argument with 2 nodes")
    assert(type(name) == str, message: "identifier must be a string")
    assert(type(angle) == typst-angle, message: "rotation must an angle")
    assert(label == none or type(label) in (content, str, dictionary), message: "label must content, dictionary or string")
    assert("variant" not in params.named() or params.named().variant in ("ieee", "ansi", "iec", "alt", auto), message: "variant must be 'iec', 'ieee', 'ansi', 'alt' or auto")
    assert(i == none or type(i) in (dictionary, content), message: "'i' parameter must be content or dictionary")
    assert(f == none or type(f) in (dictionary, content), message: "'f' parameter must be content or dictionary")
    assert(u == none or type(u) in (dictionary, content), message: "'u' parameter must be content or dictionary")
    assert(n in (none, "*-", "*-*", "-*", "o-*", "*-o", "o-", "-o", "o-o"), message: "nodes must be none, *-*, o-*, o-o, o-, etc.")

    group(name: name, ctx => {
        let keep-style = ctx.style
        let style = cetz.styles.resolve(ctx.style.ohmage, merge: params.named(), root: uid)
        let stroke = style.at("stroke", default: default.stroke)
        style.stroke = cetz.util.resolve-stroke(if stroke != none { stroke } else { 0pt })
        style.scale = style.at("scale", default: default.scale)
        if type(style.scale) in (float, int) { style.scale = (x: style.scale, y: style.scale) }
        // ANSI Y32.2 and IEEE 315 are the same standard
        if style.at("variant", default: none) == "ansi" { style.variant = "ieee" }
        let (ctx, ..nodes) = cetz.coordinate.resolve(ctx, ..params.pos())
        let origin = nodes.first()
        let params-angle = angle
        if nodes.len() == 2 {
            anchor("in", nodes.first())
            anchor("out", nodes.last())
            params-angle = cetz.vector.angle2(..nodes)
            origin = (nodes.first(), position, nodes.last())
        }

        // Symbol
        on-layer(1, {
            group(name: "symbol", {
                // Placing by a pin: draw an invisible copy at the node, then shift by the pin's offset
                if pin != none {
                    cetz.draw.floating(hide(group(name: "pin-probe", {
                        cetz.draw.set-origin(origin)
                        cetz.draw.rotate(params-angle)
                        cetz.draw.scale(..style.scale)
                        draw(ctx + (rotation: params-angle), nodes, style)
                    })))
                }
                get-ctx(probe-ctx => {
                let origin = if pin == none { origin } else {
                    let (_, at-node, at-pin) = cetz.coordinate.resolve(probe-ctx, origin, "pin-probe." + pin)
                    cetz.vector.add(at-node, cetz.vector.sub(at-node, at-pin))
                }

                // Origin
                cetz.draw.set-origin(origin)

                // Rotation
                cetz.draw.rotate(params-angle)
                let ctx = ctx + (rotation: params-angle)

                // Scaling
                cetz.draw.scale(..style.scale)

                // Symbol's draw function
                draw(ctx, nodes, style)
                // A negative scale mirrors the bounds rectangle with the drawing, which would leave
                // "north" at the bottom; swap the names back so they keep meaning the visible side
                let flip(name) = {
                    let name = if style.scale.y < 0 { name.replace("north", "N").replace("south", "north").replace("N", "south") } else { name }
                    if style.scale.x < 0 { name.replace("east", "E").replace("west", "east").replace("E", "west") } else { name }
                }
                for side in ("center", "north", "south", "east", "west", "north-east", "north-west", "south-east", "south-west") {
                    anchor(flip(side), "bounds." + side)
                }
                })
            })
        })

        copy-anchors("symbol")

        // Label
        let label-style = if label != none {
            cetz.styles.resolve(
                ctx.style.ohmage.at(uid, default: (label: (:))),
                base: ctx.style.ohmage.label,
                merge: if type(label) == dictionary { label } else { (content: label) },
                root: "label",
            )
        }
        on-layer(0, {
            if label != none {
                let anchor = get-label-anchor(params-angle)
                let resolved-anchor = if type(label-style.anchor) == str and "south" in label-style.anchor { opposite-anchor(anchor) } else { anchor }
                cetz.draw.content(
                    if type(label-style.anchor) == str { "symbol." + label-style.anchor } else { label-style.anchor },
                    anchor: label-style.at("align", default: resolved-anchor),
                    label-style.content,
                    padding: label-style.distance,
                )
            }
        })

        // Symbol decorations
        get-ctx(ctx => {
            if nodes.len() == 2 {
                wire("in", "symbol.west")
                wire("symbol.east", "out")
                let dir = cetz.vector.sub(..nodes.rev())
                let as-dict(deco) = if type(deco) == dictionary { deco } else { (content: deco) }
                // Defaults keep decorations apart: without an explicit anchor, the flow arrow takes the
                // lead the current arrow leaves free, and the voltage goes opposite the label and current
                let i-anchor = if i != none { resolve-decoration(ctx, as-dict(i), "current").anchor }
                let label-on-top = label-style != none and type(label-style.anchor) == str and "north" in label-style.anchor
                if i != none {
                    let i = resolve-decoration(ctx, as-dict(i), "current")
                    let mark-position = (if i.anchor.x == "west" {
                        ("symbol.west", i.distance, "in")
                    } else {
                        ("symbol.east", i.distance, "out")
                    }, (rel: dir))
                    decoration(..mark-position, ..i, one-node: true)
                }
                if f != none {
                    let f = as-dict(f)
                    if i-anchor != none and "anchor" not in f {
                        f.anchor = if i-anchor.x == "west" { "north-east" } else { "north-west" }
                    }
                    let f = resolve-decoration(ctx, f, "flow")
                    if f.anchor.x == "west" {
                        flow(("symbol.west", f.distance, "in"), (rel: dir), ..f, position: -f.length)
                    } else {
                        flow(("symbol.east", f.distance, "out"), (rel: dir), ..f, position: 0)
                    }
                }
                if u != none {
                    let u = as-dict(u)
                    let i-on-top = i-anchor != none and i-anchor.y == "north"
                    if (label-on-top or i-on-top) and "anchor" not in u { u.anchor = "south-east" }
                    let u = resolve-decoration(ctx, u, "voltage")
                    let start = ("symbol.west", u.slip, "in")
                    let end = ("symbol.east", u.slip, "out")
                    let height = cetz.vector.dist(..cetz.coordinate.resolve(ctx, "symbol.north", "symbol.south").slice(1, 3))
                    voltage(start, end, ..u, on-side: true, width: 100%, indent: u.distance + height / 2)
                }
                if n != none {
                    if "*-" in n {
                        node("", "in")
                    } else if "o-" in n {
                        node("", "in", fill: false)
                    }
                    if "-*" in n {
                        node("", "out")
                    } else if "-o" in n {
                        node("", "out", fill: false)
                    }
                }
            } else {
                if u != none {
                    let u = resolve-decoration(ctx, if type(u) == dictionary { u } else { (content: u) }, "voltage")
                    assert(type(u.slip) != ratio, message: "'slip' cannot be ratio for symbol with one node")
                    let start = ("symbol.west", -u.slip, (rel: (angle, 1)))
                    let end = ("symbol.east", u.slip, (rel: (angle, 1)))
                    let height = cetz.vector.dist(..cetz.coordinate.resolve(ctx, "symbol.north", "symbol.south").slice(1, 3))
                    voltage(start, end, ..u, on-side: true, width: 100%, indent: u.distance + height / 2)
                }
            }
        })

        // Bringing back the current style
        cetz.draw.set-style(..keep-style)
    })

    get-ctx(ctx => {
        // Show symbol anchors in debug mode
        let debug = if debug == none { ctx.style.ohmage.debug.enabled } else { debug }
        if (debug) {
            on-layer(1, ctx => {
                let style = ctx.style.ohmage.debug
                for-each-anchor(name, exclude: ("start", "end", "mid", "symbol", "line", "bounds", "gl", "0", "1"), name => {
                    circle((), radius: style.radius, stroke: style.stroke)
                    cetz.draw.content((rel: (0, style.shift)), box(inset: style.inset, text(style.font, name, fill: style.fill)), angle: style.angle)
                })
            })
        }
        // Set previous coordinate
        move-to(cetz.coordinate.resolve(ctx, ..params.pos()).last())
    })
}

// TODO: update this to more modern and resilient function (with "wirein" and "wireout" anchors)
/// Low-level symbol interface to automate wiring and positioning. Will be replaced in the future.
#let interface(node1, node2, ..params, io: false) = {
    hide(rect(node1, node2, name: "bounds"))
    if io {
        let (node3, node4) = (0, 0)
        if params.pos().len() == 2 {
            (node3, node4) = params.pos()
        } else {
            (node3, node4) = ("bounds.west", "bounds.east")
        }

        anchor("in", node3)
        anchor("out", node4)
    }
}
