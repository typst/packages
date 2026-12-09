#import "/src/deps.typ": cetz
#import cetz.draw: bezier-through, catmull, circle, content, get-ctx, hobby, line, mark
#import cetz.styles: merge
#import cetz.vector: add, sub, norm, scale
#import "/src/utils.typ": get-full-length, resolve-relative, get-basis, opposite-anchor
#import calc: abs, sin, cos, pow, clamp, rem-euclid

/// Ensures that a direction has an x and y component.
///
/// - direction (string | dict): direction to resolve
/// -> dictionary
#let resolve-direction(direction) = {
    if type(direction) == dictionary { return direction }
    let vertical = "north"
    let horizontal = "east"
    if "south" in direction {
        vertical = "south"
    }
    if "west" in direction {
        horizontal = "west"
    }
    return (x: horizontal, y: vertical)
}

/// Returns decoration style
///
/// - ctx (context): canvas context object
/// - deco (dict): decoration parameters
/// - decor-type (string): decoration type
/// -> dictionary
#let resolve-decoration(ctx, deco, decor-type) = {
    let style = cetz.styles.resolve(ctx.style.ohmage.decoration, merge: deco, root: decor-type)
    style.stroke = cetz.util.resolve-stroke(if style.stroke != none { style.stroke } else { 0pt })
    if style.content != none { style.content = text(top-edge: "bounds", bottom-edge: "bounds", style.content) }
    style.anchor = resolve-direction(style.anchor)
    style.side = if style.anchor.y == "north" { 1 } else { -1 }
    style.distance = cetz.util.resolve-number(ctx, style.distance)
    style.label-distance = cetz.util.resolve-number(ctx, style.label-distance)
    if "indent" in style.keys() { style.indent = cetz.util.resolve-number(ctx, style.indent) }
    if "amplitude" in style.keys() { style.amplitude = cetz.util.resolve-number(ctx, style.amplitude) }
    if "label-anchor" in style.keys() {
        style.label-anchor = resolve-direction(
            if style.label-anchor == "outside" { style.anchor.y }
            else if style.label-anchor == "inside" { opposite-anchor(style.anchor.y) }
            else { style.label-anchor }
        )
        style.label-side = if style.label-anchor.y == "north" { 1 } else { -1 }
    }
    return style
}


/// Displays content at a distance from the point on a line
///
/// - from (vector): content anchor point
/// - to (vector): the end point of the guiding vector
/// - content: content to display
/// - anchor (string | dictionary): from below or from above
/// - distance (number): the distance from the content to 'from'
/// - binding-factor (float | int): the content edge binding factor
/// -> content
#let label(
    from,
    to,
    content: none,
    anchor: "north",
    distance: .2,
    binding-factor: 2.,
    ..params,
) = {
    get-ctx(ctx => {
        let content = params.pos().at(0, default: content)
        if content == none { return }
        let (ctx, from, to) = cetz.coordinate.resolve(ctx, from, to)
        let (w, h) = cetz.util.measure(ctx, content)
        let (dir, orth) = get-basis(from, to)
        let distance = cetz.util.resolve-number(ctx, distance)
        let side = if resolve-direction(anchor).y == "north" { 1 } else { -1 }
        let angle = cetz.vector.angle2(from, to)
        let s(angle) = {
            let angle = rem-euclid(angle / 1deg, 180)
            if angle in (0, 90) { 0 } else if angle < 90 { 1 } else { -1 }
        }
        let l = s(angle) * (w * abs(cos(angle)) - h * abs(sin(angle))) / 2
        let d = (w * abs(sin(angle)) + h * abs(cos(angle))) / 2
        let shift = -l * clamp(pow(sin(angle * 2), 2) * binding-factor, 0, 1) * side // Remove function discontinuities
        cetz.draw.content((to: from, rel: add(scale(orth, (distance + d) * side), scale(dir, shift))), content)
    })
}

/// Draws an arrow with content
///
/// - one-node (bool): only mark
/// -> content
#let decoration(one-node: false, ..params) = {
    get-ctx(ctx => {
        let pos = params.pos()
        assert(pos.len() in (2, 3), message: "positional args must contain at least 'start', 'end' and, if necessary, 'content'")
        let (ctx, start, end) = cetz.coordinate.resolve(ctx, pos.at(0), pos.at(1))
        let style = cetz.styles.resolve(ctx.style.ohmage.decoration, merge: params.named())
        style.stroke = cetz.util.resolve-stroke(if style.stroke != none { style.stroke } else { 0pt })
        style.label-distance = cetz.util.resolve-number(ctx, style.label-distance)
        style.amplitude = cetz.util.resolve-number(ctx, style.amplitude)
        style.anchor = resolve-direction(style.anchor)
        style.side = if style.anchor.y == "north" { 1 } else { -1 }
        style.label-anchor = resolve-direction(
            if style.label-anchor == "outside" { style.anchor.y }
            else if style.label-anchor == "inside" { opposite-anchor(style.anchor.y) }
            else { style.label-anchor }
        )
        style.label-side = if style.label-anchor.y == "north" { 1 } else { -1 }
        style.content = pos.at(2, default: style.content)
        label(
            if one-node { style.amplitude = 0; start } else { (start, style.label-ratio, end) },
            (rel: cetz.vector.sub(end, start)),
            ..style,
            distance: style.amplitude * style.label-side * style.side + style.label-distance,
            anchor: style.label-anchor,
        )
        if one-node {
            mark(
                start,
                end,
                symbol: style.symbol,
                stroke: 0pt,
                reverse: style.invert,
                anchor: "center",
                fill: style.stroke.paint,
                scale: style.scale,
            )
            return
        }
        (if style.amplitude == 0 { line.with(start, end) }
        else { hobby.with(start, ((start, 50%, end), style.amplitude * style.side, 90deg, end), end) })(
            mark: (
                (if style.invert { "start" } else { "end" }): style.symbol,
                stroke: 0pt,
                fill: style.stroke.paint,
                scale: style.scale,
            ),
            stroke: style.stroke,
        )
    })
}

/// Flow decoration
///
/// -> content
#let flow(..params) = {
    get-ctx(ctx => {
        let style = resolve-decoration(ctx, params.named(), "flow")
        let pos = params.pos()
        let (ctx, ..nodes) = cetz.coordinate.resolve(ctx, ..pos.slice(0, 2))
        let (dir, orth) = get-basis(..nodes)
        let angle = cetz.vector.angle2(..nodes)
        let (w, h) = cetz.util.measure(ctx, style.content)
        let d = w * abs(sin(angle)) + h * abs(cos(angle))
        let offset = if style.label-side * style.side == -1 {style.label-distance + d } else { 0 }
        style.position = get-full-length(cetz.vector.dist(..nodes), resolve-relative(ctx, style.position))
        pos.at(0) = add(nodes.at(0), scale(dir, style.position))
        pos.at(0) = add(pos.at(0), scale(orth, (style.indent + offset) * style.side))
        pos.at(1) = add(pos.at(0), scale(dir, style.length))
        decoration(..pos, ..style, amplitude: 0)
    })
}

/// Voltage decoration
///
/// - on-side (bool): decoration is always at a distance of `indent` from line
/// -> content
#let voltage(on-side: false, ..params) = {
    get-ctx(ctx => {
        let style = resolve-decoration(ctx, params.named(), "voltage")
        let pos = params.pos()
        let (ctx, ..nodes) = cetz.coordinate.resolve(ctx, ..pos.slice(0, 2))
        let (dir, orth) = get-basis(..nodes)
        let angle = cetz.vector.angle2(..nodes)
        let (w, h) = cetz.util.measure(ctx, style.content)
        let d = w * abs(sin(angle)) + h * abs(cos(angle))
        let offset = if style.label-side * style.side == -1 {style.label-distance - style.amplitude + d } else { 0 }
        style.width = get-full-length(cetz.vector.dist(..nodes), resolve-relative(ctx, style.width))
        style.position = get-full-length(cetz.vector.dist(..nodes), resolve-relative(ctx, style.position))
        pos.at(0) = add(nodes.at(0), scale(dir, style.position - style.width / 2))
        pos.at(1) = add(nodes.at(0), scale(dir, style.position + style.width / 2))
        if on-side or style.shape in ("curved", "signs") {
            pos.at(0) = add(pos.at(0), scale(orth, (style.indent + offset) * style.side))
            pos.at(1) = add(pos.at(1), scale(orth, (style.indent + offset) * style.side))
        }
        if (style.shape == "curved") {
            decoration(..pos, ..style)
        } else if (style.shape == "straight") {
            style.amplitude = 0
            decoration(..pos, ..style)
        } else if (style.shape == "signs") {
            // Polarity signs at both ends (+ at the start unless inverted) and the label between them
            let (plus, minus) = if style.invert { (pos.at(1), pos.at(0)) } else { (pos.at(0), pos.at(1)) }
            content(plus, $+$)
            content(minus, $-$)
            content((pos.at(0), 50%, pos.at(1)), style.content)
        } else {
            panic("voltage shape must be 'curved', 'straight' or 'signs'")
        }
    })
}
