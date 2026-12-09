#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, arc, circle, content, line, rect

// A pin is a string (used as anchor name, lowercased, and as label) or a dictionary
// (name: anchor name, content: label, clock: draw a clock wedge, number: pin number shown by its leg).
#let normalize-pin(pin) = {
    if type(pin) == str { return (name: lower(pin), content: pin, clock: false, number: none) }
    assert(type(pin) == dictionary and "name" in pin, message: "a pin must be a string or a dictionary with a name")
    (
        name: pin.name,
        content: pin.at("content", default: pin.name),
        clock: pin.at("clock", default: false),
        number: pin.at("number", default: none),
    )
}

// Evenly spaced positions strictly between `from` and `to`, starting next to `from`
#let spread(count, from, to) = range(count).map(i => from + (i + 1) * (to - from) / (count + 1))

/// Generic digital block: a box with labelled pins on its west, east and south sides
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - title (content): qualifying symbol drawn at the top (e.g. "MUX", $Sigma$)
/// - west (array): input pins, top to bottom
/// - east (array): output pins, top to bottom
/// - south (array): control pins, left to right
/// - taper (none | 'east' | 'west'): side narrowed in IEEE style (multiplexers narrow the output side)
/// - legs (float): length of the pin legs on the west and east sides; anchors sit at their ends
/// - notch (bool): draw a pin-1 notch in the top edge, as on an IC package
/// -> content
#let dblock(name, node, title: none, west: (), east: (), south: (), taper: none, legs: 0, notch: false, ..params) = {
    assert(params.pos().len() == 0, message: "digital blocks support only one node")
    assert(taper in (none, "east", "west"), message: "taper must be none, 'east' or 'west'")
    let (west, east, south) = (west.map(normalize-pin), east.map(normalize-pin), south.map(normalize-pin))

    let draw(ctx, position, style) = {
        let (pad, step) = (style.padding, style.spacing)
        let wedge = step * 0.3
        let size(body) = cetz.util.measure(ctx, body)
        let widest(pins) = pins.fold(0, (widest, pin) => calc.max(widest, size(pin.content).at(0)))

        // Bands: title (below a notch, if any) on top, south pin labels at the bottom, side pins in between
        let notch-radius = 0.13
        let notch-band = if notch { notch-radius + 0.05 } else { 0 }
        let title-band = notch-band + if title != none { size(title).at(1) + 2 * pad } else { 0 }
        let south-band = if south.len() > 0 { step } else { 0 }
        let rows = calc.max(west.len(), east.len(), 1)
        let height = calc.max(style.height, title-band + (rows + 1) * step + south-band)
        let width = calc.max(
            style.width,
            widest(west) + widest(east) + 2 * pad + step + if west.any(pin => pin.clock) { wedge } else { 0 },
            if title != none { size(title).at(0) + 4 * pad } else { 0 },
            (south.len() + 1) * step,
        )
        let (left, right, top, bottom) = (-width / 2, width / 2, height / 2, -height / 2)
        interface((left - legs, bottom), (right + legs, top))

        // How far each side's corners are pulled in (IEEE trapezoid), and the slanted bottom edge
        let narrow = if taper != none and style.variant == "ieee" { calc.min(height * 0.15, title-band) } else { 0 }
        let (inset-west, inset-east) = if taper == "west" { (narrow, 0) } else if taper == "east" { (0, narrow) } else { (0, 0) }
        let bottom-at(x) = bottom + inset-west + (inset-east - inset-west) * (x - left) / width
        line((left, top - inset-west), (right, top - inset-east), (right, bottom + inset-east), (left, bottom + inset-west), close: true, fill: style.fill, stroke: style.stroke)
        if notch { line((-notch-radius, top), (0, top - notch-radius), (notch-radius, top), stroke: style.stroke) }
        if title != none { content((0, top - narrow / 2 - notch-band), title, anchor: "north", padding: pad) }

        // A pin leg runs outward from the box edge; its number sits on top of it, outside the box
        let leg(pin, edge, y, out) = {
            if legs > 0 {
                line((edge, y), (edge + out * legs, y), stroke: style.stroke)
                if pin.number != none {
                    content((edge + out * legs / 2, y), text(size: 0.65em, pin.number), anchor: "south", padding: 0.03)
                }
            }
            anchor(pin.name, (edge + out * legs, y))
        }

        // A narrowed side loses its inset at both ends, so its pins stay clear of the slanted corners
        let band(inset) = (top - calc.max(title-band, inset), bottom + calc.max(south-band, inset) + if inset > 0 { south-band } else { 0 })
        for (pin, y) in west.zip(spread(west.len(), ..band(inset-west))) {
            leg(pin, left, y, -1)
            content((left, y), pin.content, anchor: "west", padding: pad + if pin.clock { wedge } else { 0 })
            if pin.clock { line((left, y + wedge), (left + wedge, y), (left, y - wedge), stroke: style.stroke) }
        }
        for (pin, y) in east.zip(spread(east.len(), ..band(inset-east))) {
            leg(pin, right, y, 1)
            content((right, y), pin.content, anchor: "east", padding: pad)
        }
        for (pin, x) in south.zip(spread(south.len(), left, right)) {
            anchor(pin.name, (x, bottom-at(x)))
            content((x, bottom-at(x)), pin.content, anchor: "south", padding: pad * 0.5)
        }
    }

    symbol("flipflop", name, node, draw: draw, ..params)
}

#let indexed(prefix, label, count) = range(count).map(i => (name: prefix + str(i), content: $#label _#i$))
#let select-pins(count) = indexed("s", "S", calc.max(1, calc.ceil(calc.log(count, base: 2))))

#let hadder(name, node, ..params) = dblock(name, node, title: "HA", west: ("A", "B"), east: ("S", "C"), ..params)

#let fadder(name, node, ..params) = dblock(
    name,
    node,
    title: $Sigma$,
    west: ("A", "B", (name: "cin", content: $C_"in"$)),
    east: ("S", (name: "cout", content: $C_"out"$)),
    ..params,
)

#let mux(name, node, inputs: 4, ..params) = dblock(
    name,
    node,
    title: "MUX",
    west: indexed("d", "D", inputs),
    east: ("Y",),
    south: select-pins(inputs),
    taper: "east",
    ..params,
)

#let demux(name, node, outputs: 4, ..params) = dblock(
    name,
    node,
    title: "DEMUX",
    west: ("D",),
    east: indexed("y", "Y", outputs),
    south: select-pins(outputs),
    taper: "west",
    ..params,
)

#let encoder(name, node, inputs: 4, ..params) = dblock(
    name,
    node,
    title: "ENC",
    west: indexed("d", "D", inputs),
    east: indexed("y", "Y", calc.ceil(calc.log(inputs, base: 2))),
    ..params,
)

#let decoder(name, node, inputs: 2, ..params) = dblock(
    name,
    node,
    title: "DEC",
    west: indexed("a", "A", inputs),
    east: indexed("y", "Y", calc.pow(2, inputs)),
    ..params,
)

#let counter(name, node, bits: 4, ..params) = dblock(
    name,
    node,
    title: "CTR",
    west: ((name: "clk", content: "", clock: true), (name: "rst", content: "R")),
    east: indexed("q", "Q", bits),
    ..params,
)

#let shiftreg(name, node, bits: 4, ..params) = dblock(
    name,
    node,
    title: "SRG",
    west: ("D", (name: "clk", content: "", clock: true)),
    east: indexed("q", "Q", bits),
    ..params,
)

#let comparator(name, node, ..params) = dblock(
    name,
    node,
    title: "COMP",
    west: ("A", "B"),
    east: ((name: "gt", content: $A > B$), (name: "eq", content: $A = B$), (name: "lt", content: $A < B$)),
    ..params,
)

#let register(name, node, bits: 4, ..params) = dblock(
    name,
    node,
    title: "RG",
    west: indexed("d", "D", bits) + ((name: "clk", content: "", clock: true),),
    east: indexed("q", "Q", bits),
    ..params,
)

#let alu(name, node, ops: 2, ..params) = dblock(
    name,
    node,
    title: "ALU",
    west: ("A", "B", (name: "cin", content: $C_"in"$)),
    east: ("Y", (name: "cout", content: $C_"out"$)),
    south: indexed("s", "S", ops),
    ..params,
)

/// Dual in-line package: pins `pin1` to `pinN` numbered like the real chip, down the left side
/// and back up the right side, so pin N sits top right. `labels` maps pin numbers to function names.
#let dip(name, node, pins: 8, labels: (:), title: none, ..params) = {
    assert(type(pins) == int and pins >= 2 and calc.even(pins), message: "a DIP needs an even number of pins")
    let side = int(pins / 2)
    // Number outside by the leg (as on a datasheet), function label inside when given
    let pin(n) = (name: "pin" + str(n), content: labels.at(str(n), default: ""), number: str(n))
    dblock(
        name,
        node,
        title: title,
        west: range(1, side + 1).map(pin),
        east: range(pins, side, step: -1).map(pin),
        legs: 0.3,
        notch: true,
        ..params,
    )
}

/// Quad flat package: `pins` (a multiple of 4) spread over four sides with legs, numbered
/// counterclockwise from `pin1` at the top of the left side, like the real chip; a dot in
/// the top-left corner marks pin 1. `labels` maps pin numbers to names.
#let qfp(name, node, pins: 16, labels: (:), title: none, ..params) = {
    assert(params.pos().len() == 0, message: "a QFP supports only one node")
    assert(type(pins) == int and pins >= 4 and calc.rem(pins, 4) == 0, message: "a QFP needs a multiple of 4 pins")
    let per-side = int(pins / 4)
    let leg-length = 0.3

    let draw(ctx, position, style) = {
        let (pad, step) = (style.padding, style.spacing)
        let size(body) = cetz.util.measure(ctx, body)
        let label(n) = labels.at(str(n), default: "")
        let widest = range(1, pins + 1).fold(0, (w, n) => calc.max(w, size(label(n)).at(0)))
        let title-size = if title != none { size(title) } else { (0, 0) }
        // Labels grow inward from every side: pins keep clear of the corners so neighbouring
        // sides' labels cannot cross, and the title sits in what is left in the middle
        let corner = if widest > 0 { calc.max(step, widest + 2 * pad) } else { step }
        let side = calc.max(
            2 * corner + (per-side - 1) * step,
            2 * (widest + pad) + calc.max(title-size.at(0), title-size.at(1)) + 2 * pad,
        )
        let h = side / 2
        interface((-h - leg-length, -h - leg-length), (h + leg-length, h + leg-length))

        rect((-h, -h), (h, h), fill: style.fill, stroke: style.stroke)
        // Pin-1 dot in the free corner, as printed on the package
        circle((-h + 0.45 * step, h - 0.45 * step), radius: 0.06, fill: cetz.util.resolve-stroke(style.stroke).paint, stroke: none)
        if title != none { content((0, 0), title) }

        // Each side: where its i-th pin sits, the outward direction, and the text rotation
        let offsets = range(per-side).map(i => ((per-side - 1) / 2 - i) * step)
        let sides = (
            (at: i => (-h, offsets.at(i)), out: (-1, 0), angle: 0deg),
            (at: i => (-offsets.at(i), -h), out: (0, -1), angle: 90deg),
            (at: i => (h, -offsets.at(i)), out: (1, 0), angle: 0deg),
            (at: i => (offsets.at(i), h), out: (0, 1), angle: 90deg),
        )
        for (s, side-def) in sides.enumerate() {
            for i in range(per-side) {
                let n = s * per-side + i + 1
                let (x, y) = (side-def.at)(i)
                let (dx, dy) = side-def.out
                let tip = (x + dx * leg-length, y + dy * leg-length)
                line((x, y), tip, stroke: style.stroke)
                anchor("pin" + str(n), tip)
                // Number beside the leg, label inside the body starting at the edge
                let mid = (x + dx * leg-length / 2, y + dy * leg-length / 2)
                content(mid, text(size: 0.65em, str(n)), angle: side-def.angle, anchor: "south", padding: 0.03)
                let inward = if dx + dy < 0 { "west" } else { "east" }
                content((x, y), label(n), angle: side-def.angle, anchor: inward, padding: pad)
            }
        }
    }

    symbol("flipflop", name, node, draw: draw, ..params)
}
