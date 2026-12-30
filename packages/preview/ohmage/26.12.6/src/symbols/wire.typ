#import "node.typ": node
#import "/src/deps.typ": cetz
#import "/src/utils.typ": zigzag
#import "/src/decorations.typ": decoration, resolve-direction, flow, label as place-label
#import cetz.draw: anchor, circle, content, group, hide, line, mark, set-style, get-ctx
#import cetz.styles: merge

// Save native function
#let typst-ratio = ratio

/// Electrical wire symbol to use inside a circuit
///
/// - bits (int): number of bit marks
/// - shape (str): wire routing style
/// - ratio (ratio): position of wire segments
/// - axis (str): axis of the shape
/// - i (str | dict): current decoration
/// - f (str | dict): flow decoration
/// - n (str): ends nodes types
/// - label (content | dict): text beside the wire; a dictionary sets `content`, `anchor`
///   (side, "north" or "south" relative to the wire's direction), `position` and `distance`
/// - name (str): symbol identifier
/// -> content
#let wire(bits: 0, shape: "direct", ratio: 50%, axis: "x", i: none, f: none, n: none, label: none, name: none, ..params) = {
    assert(label == none or type(label) in (type([]), str, dictionary), message: "label must be content, string or dictionary")
    assert(type(bits) == int, message: "bits must be an int")
    assert(params.pos().len() >= 2, message: "wires need at least two nodes")
    assert(n in (none, "*-", "*-*", "-*", "o-*", "*-o", "o-", "-o", "o-o"), message: "nodes must be none, *-*, o-*, o-o, o-, etc.")
    assert(type(ratio) in (typst-ratio, int, float, length), message: "ratio must be a ratio, a number or a length")
    assert(shape in ("direct", "zigzag", "dodge"), message: "shape must be 'direct', 'zigzag' or 'dodge'")

    group(name: name, ctx => {
        let style = cetz.styles.resolve(ctx.style.ohmage, merge: params.named(), root: "wire")
        let (ctx, ..nodes) = cetz.coordinate.resolve(ctx, ..params.pos())
        cetz.draw.stroke(style.stroke)

        // Drawing the wire using the shape parameter
        anchor("in", nodes.first())
        anchor("out", nodes.last())
        for (index, node) in nodes.enumerate() { anchor("p" + str(index), node) }
        let points = if shape == "zigzag" and nodes.len() >= 2 { (..zigzag(ctx, nodes, axis, ratio), nodes.last()) } else { nodes }
        // Drop repeated points (zigzag may already end on the last node), so corners count right
        let points = points.fold((), (acc, p) => if acc.len() > 0 and acc.last().slice(0, 2) == p.slice(0, 2) { acc } else { acc + (p,) })
        line(..points, name: "line")

        // Record the polyline in canvas coordinates for automatic junction dots (circuit(junctions: true))
        cetz.draw.set-ctx(ctx => {
            let canvas-points = points.map(p => cetz.util.apply-transform(ctx.transform, p))
            ctx.shared-state.ohmage-wires = ctx.shared-state.at("ohmage-wires", default: ()) + (canvas-points,)
            ctx
        })

        // Decorative nodes at the ends
        if n != none {
            if "*-" in n {
                node(none, nodes.first())
            } else if "o-" in n {
                node(none, nodes.first(), fill: false)
            }
            if "-*" in n {
                node(none, nodes.last())
            } else if "-o" in n {
                node(none, nodes.last(), fill: false)
            }
        }

        // Bus marking: one slash across the middle (visible on any wire direction), with the bit count beside it
        if bits > 0 {
            line((rel: (-0.12, -0.2), to: "line.50%"), (rel: (0.12, 0.2), to: "line.50%"))
            if bits > 1 {
                content((rel: (0.14, 0.2), to: "line.50%"), text(size: 0.75em, str(bits)), anchor: "south-west", padding: 0.02)
            }
        }

        // Current decoration
        if i != none {
            let i = merge(cetz.styles.resolve(ctx.style.ohmage.decoration, root: "current").wire, if type(i) == dictionary { i } else { (content: i) })
            i.stroke = cetz.util.resolve-stroke(if i.stroke != none { i.stroke } else { 0pt })
            i.anchor = resolve-direction(i.anchor)
            i.side = if i.anchor.y == "north" { 1 } else { -1 }
            get-ctx(ctx => {
                let info = cetz.path-util.point-at(ctx.nodes.line.drawables.first().segments, i.position)
                decoration(info.point, (rel: info.direction), ..i, one-node: true)
            })
        }

        // Flow decoration
        if f != none {
            let f = if type(f) == dictionary { f } else { (content: f) }
            // The current arrow and its label sit above the wire by default, so the flow goes below
            if i != none and "anchor" not in f { f.anchor = "south" }
            let f = merge(cetz.styles.resolve(ctx.style.ohmage.decoration, root: "flow").wire, f)
            f.stroke = cetz.util.resolve-stroke(if f.stroke != none { f.stroke } else { 0pt })
            f.anchor = resolve-direction(f.anchor)
            f.side = if f.anchor.y == "north" { 1 } else { -1 }
            get-ctx(ctx => {
                let info = cetz.path-util.point-at(ctx.nodes.line.drawables.first().segments, f.position)
                flow(info.point, (rel: info.direction), ..f, position: -f.length / 2)
            })
        }

        // Label beside the wire, on the side the current, flow and bit count leave free
        if label != none {
            let l = if type(label) == dictionary { label } else { (content: label) }
            let busy = i != none or (f != none and "anchor" not in (if type(f) == dictionary { f } else { (:) })) or bits > 1
            let side = l.at("anchor", default: if busy { "south" } else { "north" })
            get-ctx(ctx => {
                let info = cetz.path-util.point-at(ctx.nodes.line.drawables.first().segments, l.at("position", default: 50%))
                place-label(info.point, (rel: info.direction), content: l.content, anchor: side, distance: l.at("distance", default: if bits > 0 { 0.27 } else { 0.15 }))
            })
        }
    })
}


#let zwire(..params) = wire(shape: "zigzag", ..params)
#let swire(..params) = wire(shape: "zigzag", ratio: 100%, ..params)
