#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, content, line

// A pin is a string (used as anchor name, lowercased, and as label) or a dictionary
// (name: anchor name, content: label, clock: draw a clock wedge).
#let normalize-pin(pin) = {
    if type(pin) == str { return (name: lower(pin), content: pin, clock: false) }
    assert(type(pin) == dictionary and "name" in pin, message: "a pin must be a string or a dictionary with a name")
    (name: pin.name, content: pin.at("content", default: pin.name), clock: pin.at("clock", default: false))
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
/// -> content
#let dblock(name, node, title: none, west: (), east: (), south: (), taper: none, ..params) = {
    assert(params.pos().len() == 0, message: "digital blocks support only one node")
    assert(taper in (none, "east", "west"), message: "taper must be none, 'east' or 'west'")
    let (west, east, south) = (west.map(normalize-pin), east.map(normalize-pin), south.map(normalize-pin))

    let draw(ctx, position, style) = {
        let (pad, step) = (style.padding, style.spacing)
        let wedge = step * 0.3
        let size(body) = cetz.util.measure(ctx, body)
        let widest(pins) = pins.fold(0, (widest, pin) => calc.max(widest, size(pin.content).at(0)))

        // Bands: title on top, south pin labels at the bottom, side pins in between
        let title-band = if title != none { size(title).at(1) + 2 * pad } else { 0 }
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
        interface((left, bottom), (right, top))

        // How far each side's corners are pulled in (IEEE trapezoid), and the slanted bottom edge
        let narrow = if taper != none and style.variant == "ieee" { calc.min(height * 0.15, title-band) } else { 0 }
        let (inset-west, inset-east) = if taper == "west" { (narrow, 0) } else if taper == "east" { (0, narrow) } else { (0, 0) }
        let bottom-at(x) = bottom + inset-west + (inset-east - inset-west) * (x - left) / width
        line((left, top - inset-west), (right, top - inset-east), (right, bottom + inset-east), (left, bottom + inset-west), close: true, fill: style.fill, stroke: style.stroke)
        if title != none { content((0, top - narrow / 2), title, anchor: "north", padding: pad) }

        // A narrowed side loses its inset at both ends, so its pins stay clear of the slanted corners
        let band(inset) = (top - calc.max(title-band, inset), bottom + calc.max(south-band, inset) + if inset > 0 { south-band } else { 0 })
        for (pin, y) in west.zip(spread(west.len(), ..band(inset-west))) {
            anchor(pin.name, (left, y))
            content((left, y), pin.content, anchor: "west", padding: pad + if pin.clock { wedge } else { 0 })
            if pin.clock { line((left, y + wedge), (left + wedge, y), (left, y - wedge), stroke: style.stroke) }
        }
        for (pin, y) in east.zip(spread(east.len(), ..band(inset-east))) {
            anchor(pin.name, (right, y))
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
