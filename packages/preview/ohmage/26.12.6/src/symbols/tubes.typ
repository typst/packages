#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, circle, content, line, set-style

// Vacuum tubes: an envelope circle of radius r with the electrodes inside and leads
// reaching `lead` beyond the envelope.
#let (r, lead) = (0.75, 0.3)

// Where a vertical line at x leaves the envelope (top or bottom)
#let exit-y(x, sign) = sign * calc.sqrt(r * r - x * x)

/// Vacuum tube with `grids` grids between cathode and anode: 0 is a diode, 1 a triode,
/// 2 a tetrode, 3 a pentode. Anchors `anode` (top), `cathode` (bottom), `g1` (nearest the
/// cathode) to `gN` (left); with `heater: true` also `f1` and `f2` (bottom).
///
/// - grids (int): number of grids, 0 to 3
/// - heater (bool): draw the heater filament under the cathode
#let vtube(name, node, grids: 1, heater: false, ..params) = {
    assert(params.pos().len() == 0, message: "a tube supports only one node")
    assert(type(grids) == int and grids >= 0 and grids <= 3, message: "grids must be 0 to 3")
    let draw(ctx, position, style) = {
        interface((-r - lead, -r - lead), (r + lead, r + lead))
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        // Anode plate and its lead up
        line((-0.3, 0.42), (0.3, 0.42))
        line((0, 0.42), (0, r + lead))
        anchor("anode", (0, r + lead))
        // Cathode: a bar bent down at its right end, lead down
        let kx = 0.22
        line((-0.3, -0.35), (kx, -0.35), (kx, exit-y(kx, -1) - lead))
        anchor("cathode", (kx, exit-y(kx, -1) - lead))
        // Grids: dashed, evenly between cathode and anode, each led out to the left
        for i in range(grids) {
            let y = -0.15 + i * (0.4 / calc.max(grids, 1))
            line((-0.32, y), (0.32, y), stroke: (dash: "dashed"))
            line((-0.32, y), (-r - lead, y))
            anchor("g" + str(i + 1), (-r - lead, y))
        }
        if grids > 0 { anchor("grid", "g1") }
        if heater {
            // Filament: a V under the cathode with its two leads down
            line((-0.25, exit-y(-0.25, -1) - lead), (-0.25, -0.5), (-0.1, -0.6), (0.05, -0.5), (0.05, exit-y(0.05, -1) - lead))
            anchor("f1", (-0.25, exit-y(-0.25, -1) - lead))
            anchor("f2", (0.05, exit-y(0.05, -1) - lead))
        }
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}

#let diode-tube(name, node, ..params) = vtube(name, node, grids: 0, ..params)
#let triode(name, node, ..params) = vtube(name, node, grids: 1, ..params)
#let tetrode(name, node, ..params) = vtube(name, node, grids: 2, ..params)
#let pentode(name, node, ..params) = vtube(name, node, grids: 3, ..params)

/// Nixie tube: a glowing digit under a mesh anode; anchors `anode` (top) and `cathode` (bottom)
///
/// - digit (content): the digit shown
#let nixie(name, node, digit: [8], ..params) = {
    assert(params.pos().len() == 0, message: "a nixie tube supports only one node")
    let draw(ctx, position, style) = {
        interface((-r, -r - lead), (r, r + lead))
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        // Mesh anode across the top
        for x in (-0.3, -0.15, 0, 0.15, 0.3) { line((x, 0.38), (x + 0.08, 0.5)) }
        line((-0.32, 0.44), (0.4, 0.44))
        line((0, 0.5), (0, r + lead))
        anchor("anode", (0, r + lead))
        content((0, -0.08), text(size: 1.4em, digit))
        line((0, -0.45), (0, -r - lead))
        anchor("cathode", (0, -r - lead))
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}

/// Dynode of an electron multiplier: an angular electrode, its lead `lead` below
#let dynode(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "a dynode supports only one node")
    let draw(ctx, position, style) = {
        interface((-0.35, -0.45), (0.35, 0.2))
        set-style(stroke: style.stroke)
        line((-0.35, 0.2), (-0.18, 0), (0.18, 0), (0.35, 0.2))
        line((0, 0), (0, -0.45))
        anchor("lead", (0, -0.45))
        anchor("default", (0, 0))
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}

/// Magnetron: a slotted anode ring around the cathode, output coupling `out` on the right,
/// cathode leads `k1` and `k2` below
#let magnetron(name, node, ..params) = {
    assert(params.pos().len() == 0, message: "a magnetron supports only one node")
    let draw(ctx, position, style) = {
        interface((-r, -r - lead), (r + lead, r))
        set-style(stroke: style.stroke)
        circle((0, 0), radius: r, fill: style.fill)
        let ring = 0.45
        circle((0, 0), radius: ring)
        for k in range(8) {
            let a = k * 45deg + 22.5deg
            line((a, ring), (a, ring + 0.15))
        }
        circle((0, 0), radius: 0.12)
        line((ring, 0), (r + lead, 0))
        anchor("out", (r + lead, 0))
        for (x, pin) in ((-0.06, "k1"), (0.06, "k2")) {
            line((x, -0.11), (x, exit-y(x, -1) - lead))
            anchor(pin, (x, exit-y(x, -1) - lead))
        }
    }
    symbol("acmotor", name, node, draw: draw, ..params)
}
