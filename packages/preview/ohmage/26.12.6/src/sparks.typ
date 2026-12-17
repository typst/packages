// Sparks: small subcircuits used again and again, drawn from ohmage symbols.
// Each spark is a group placed at `node` and exposes anchors to wire it into a circuit.

#import "/src/deps.typ": cetz
#import "/src/symbols/resistor.typ": resistor
#import "/src/symbols/capacitor.typ": capacitor
#import "/src/symbols/diode.typ": diode
#import "/src/symbols/switch.typ": switch
#import "/src/symbols/motor.typ": dcmotor
#import "/src/symbols/supply.typ": ground
#import "/src/symbols/integrated/opamp.typ": opamp
#import "/src/symbols/wire.typ": wire
#import "/src/symbols/node.typ": node as dot
#import cetz.draw: anchor, group, set-origin

/// Voltage divider: two resistors in series from `in` (top) to `gnd` (bottom), tapped at `out`
///
/// - r1, r2 (content): labels of the upper and lower resistor
/// - height (float): distance from `in` to `gnd`
#let voltage-divider(name, node, r1: $R_1$, r2: $R_2$, height: 4, ..params) = group(name: name, {
    set-origin(node)
    let mid = (0, -height / 2)
    resistor("r1", (0, 0), mid, label: r1, ..params)
    resistor("r2", mid, (0, -height), label: r2, ..params)
    wire(mid, (1, -height / 2))
    dot("", mid)
    anchor("in", (0, 0))
    anchor("out", (1, -height / 2))
    anchor("gnd", (0, -height))
})

/// RC low-pass filter: series resistor from `in` to `out`, capacitor from `out` to the common rail
/// between `gnd-in` and `gnd-out`
///
/// - r, c (content): labels of the resistor and the capacitor
#let rc-lowpass(name, node, r: $R$, c: $C$, ..params) = group(name: name, {
    set-origin(node)
    resistor("r", (0, 0), (2, 0), label: r, ..params)
    wire((2, 0), (3, 0))
    capacitor("c", (2, 0), (2, -1.5), label: c, ..params)
    wire((0, -1.5), (3, -1.5))
    dot("", (2, 0))
    dot("", (2, -1.5))
    anchor("in", (0, 0))
    anchor("out", (3, 0))
    anchor("gnd-in", (0, -1.5))
    anchor("gnd-out", (3, -1.5))
})

/// Inverting amplifier: input resistor to the minus input, feedback resistor over the op-amp
/// from the output, plus input grounded. Anchors `in` and `out`.
///
/// - rin, rf (content): labels of the input and feedback resistors
#let inverting-amplifier(name, node, rin: $R_1$, rf: $R_f$, ..params) = group(name: name, {
    set-origin(node)
    opamp("u", (2.5, 0), pin: "minus", ..params)
    resistor("rin", (0, 0), (2, 0), label: rin, ..params)
    wire((2, 0), "u.minus")
    wire("u.out", (rel: (0.4, 0)), name: "o")
    wire((2, 0), (2, 1.4))
    resistor("rf", (2, 1.4), ("o.out", "|-", (2, 1.4)), label: rf, ..params)
    wire("rf.out", "o.out")
    wire("u.plus", (rel: (-0.4, 0)), name: "p")
    ground("g", "p.out")
    wire("o.out", (rel: (0.6, 0)), name: "out")
    dot("", (2, 0))
    dot("", "o.out")
    anchor("in", (0, 0))
    anchor("out", "out.out")
})

/// Non-inverting amplifier: input on the plus input, feedback divider from the output
/// to the minus input and ground. Anchors `in` and `out`.
///
/// - r1, rf (content): labels of the ground and feedback resistors
#let noninverting-amplifier(name, node, r1: $R_1$, rf: $R_f$, ..params) = group(name: name, {
    set-origin(node)
    opamp("u", (2, 0), pin: "plus", invert: true, ..params)
    wire((0, 0), "u.plus")
    wire("u.minus", (rel: (-0.4, 0)), name: "m")
    wire("m.out", (rel: (0, -1.3)), name: "fb")
    wire("u.out", (rel: (0.4, 0)), name: "o")
    // Labels outward: r1's to the left, rf's under it, away from each other and the op-amp
    resistor("r1", "fb.out", (rel: (0, -1.6)), label: (content: r1, anchor: "south"), ..params)
    ground("g", "r1.out")
    resistor("rf", "fb.out", ("o.out", "|-", "fb.out"), label: (content: rf, anchor: "south"), ..params)
    wire("rf.out", "o.out")
    wire("o.out", (rel: (0.6, 0)), name: "out")
    dot("", "fb.out")
    dot("", "o.out")
    anchor("in", (0, 0))
    anchor("out", "out.out")
})

/// H-bridge: four switches around a load (a DC motor by default), supply rail on top (`vcc`)
/// and return rail at the bottom (`gnd`)
///
/// - load (function): two-node symbol drawn between the bridge's midpoints
/// - width, height (float): bridge size
#let hbridge(name, node, load: dcmotor, width: 3, height: 3, ..params) = group(name: name, {
    set-origin(node)
    let (w, h) = (width, height)
    for (x, s) in ((0, "a"), (w, "b")) {
        switch("s" + s + "1", (x, h), (x, h / 2), ..params)
        switch("s" + s + "2", (x, h / 2), (x, 0), ..params)
        dot("", (x, h / 2))
    }
    load("load", (0, h / 2), (w, h / 2), ..params)
    wire((0, h), (w, h))
    wire((0, 0), (w, 0))
    anchor("vcc", (w / 2, h))
    anchor("gnd", (w / 2, 0))
})

/// Rectifier bridge: four diodes in a diamond, AC inputs `ac1` (left) and `ac2` (right),
/// DC output `plus` (top) and `minus` (bottom)
///
/// - size (float): half the diamond's diagonal
#let rectifier-bridge(name, node, size: 1.2, ..params) = group(name: name, {
    set-origin(node)
    let (l, r, t, b) = ((-size, 0), (size, 0), (0, size), (0, -size))
    diode("d1", l, t, ..params)
    diode("d2", r, t, ..params)
    diode("d3", b, l, ..params)
    diode("d4", b, r, ..params)
    for p in (l, r, t, b) { dot("", p) }
    anchor("ac1", l)
    anchor("ac2", r)
    anchor("plus", t)
    anchor("minus", b)
})
