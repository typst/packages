#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: line, rect, set-style

// Mechanical analogues of circuit elements, all placed between `in` and `out` along a line of force.

// Spring from x0 to x1 at height y: short straight ends and a sawtooth coil (steep rise,
// slanted fall), so it does not read as a resistor zigzag
#let spring-path(x0, x1, y, amp, turns: 5) = {
    let end = 0.12 * (x1 - x0)
    let (a, b) = (x0 + end, x1 - end)
    let step = (b - a) / turns
    let coil = range(turns).map(k => ((a + step * k + 0.15 * step, y + amp), (a + step * (k + 1), y - amp))).join()
    line((x0, y), (a, y), (a, y - amp), ..coil, (b, y), (x1, y))
}

// Cylinder open towards x0 with its closed wall towards x1, rod from x0 entering it; `head`
// draws what the rod ends in, at its tip
#let cylinder-path(x0, x1, y, half, head) = {
    let (open, wall) = (x0 + 0.42 * (x1 - x0), x0 + 0.85 * (x1 - x0))
    line((open, y + half), (wall, y + half), (wall, y - half), (open, y - half))
    line((wall, y), (x1, y))
    let tip = (open + wall) / 2
    line((x0, y), (tip, y))
    head(tip, y, half)
}

#let piston(tip, y, half) = line((tip, y - 0.75 * half), (tip, y + 0.75 * half))

#let flywheel(tip, y, half) = {
    let d = 0.6 * half
    line((tip - d, y), (tip, y + d), (tip + d, y), (tip, y - d), close: true)
}

#let mechanical(name, node, half, body, ..params) = {
    let draw(ctx, position, style) = {
        let hw = 0.75
        interface((-hw, -half), (hw, half), io: position.len() < 2)
        set-style(stroke: style.stroke)
        body(hw)
    }
    symbol("resistor", name, node, draw: draw, ..params)
}

/// Spring (compliance)
#let spring(name, node, ..params) = mechanical(name, node, 0.25, hw => spring-path(-hw, hw, 0, 0.22), ..params)

/// Damper (dashpot): a piston in a cylinder
#let damper(name, node, ..params) = mechanical(name, node, 0.25, hw => cylinder-path(-hw, hw, 0, 0.22, piston), ..params)

/// Inerter: a flywheel in a cylinder
#let inerter(name, node, ..params) = mechanical(name, node, 0.25, hw => cylinder-path(-hw, hw, 0, 0.22, flywheel), ..params)

/// Mass: a shaded block on the line of force
#let mass(name, node, ..params) = mechanical(name, node, 0.3, hw => {
    line((-hw, 0), (-0.35, 0))
    line((0.35, 0), (hw, 0))
    rect((-0.35, -0.3), (0.35, 0.3), fill: luma(225))
}, ..params)

/// Viscoelastic element (Kelvin-Voigt): a spring and a damper in parallel
#let viscoelastic(name, node, ..params) = mechanical(name, node, 0.45, hw => {
    let (x0, x1, y) = (-0.45, 0.45, 0.25)
    line((-hw, 0), (x0, 0))
    line((x1, 0), (hw, 0))
    line((x0, -y), (x0, y))
    line((x1, -y), (x1, y))
    spring-path(x0, x1, y, 0.12)
    cylinder-path(x0, x1, -y, 0.13, piston)
}, ..params)
