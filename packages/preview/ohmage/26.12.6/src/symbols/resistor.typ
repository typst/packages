#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import "/src/mini.typ": adjust-arrow, adjustable-arrow, radiation-arrows
#import cetz.draw: anchor, content, line, rect, set-style

/// Resistor symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - variable (bool): displays a diagonal arrow
/// - heatable (bool): transform to heater device
/// - adjustable (bool): display an orthogonal arrow
/// - preset (bool): display a diagonal arrow with flat tip
/// - sensor (bool): display a diagonal arrow with flat line
/// - photo (bool): display incoming light arrows (light-dependent resistor)
/// - marking (content): quantity the resistance depends on, written by the sensor line (e.g. $t degree$, $U$)
/// -> content
#let resistor(name, node, variable: false, heatable: false, adjustable: false, preset: false, sensor: false, photo: false, marking: none, ..params) = {
    assert(type(variable) == bool, message: "variable must be of type bool")
    assert(type(adjustable) == bool, message: "adjustable must be of type bool")

    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.width / 2, -style.height / 2), (style.width / 2, style.height / 2), io: position.len() < 2)

        set-style(stroke: style.stroke)
        if style.variant == "iec" or heatable {
            rect(
                (-style.width / 2, -style.height / 2),
                (
                    style.width / 2,
                    style.height / 2,
                ),
                fill: style.fill,
            )
        } else {
            let step = style.width / (style.zigs * 2)
            let sign = -1
            let x = style.width / 2
            line(
                (-x, 0),
                (rel: (step / 2, style.height / 2)),
                ..for _ in range(style.zigs * 2 - 1) {
                    ((rel: (step, style.height * sign)),)
                    sign *= -1
                },
                (x, 0),
            )
        }
        if variable {
            adjust-arrow("variable")
        } else if preset {
            adjust-arrow("preset")
        } else if sensor {
            adjust-arrow("sensor")
        } else if adjustable {
            adjustable-arrow((0, style.height / 2))
        }
        if photo {
            // Radiation arrows end 0.42 units down-left of their origin (-120deg, 12pt); keep the tips 0.12 above the body
            radiation-arrows((0.06, style.height / 2 + 0.49), reversed: true)
        }
        if marking != none {
            content((-style.width / 2, -style.height / 2), text(size: 0.8em, marking), anchor: "north-east", padding: 0.05)
        }
        if heatable {
            for i in range(3) {
                let x = style.width / 4 * (i + 1) - style.width / 2
                line((x, -style.height / 2), (x, style.height / 2))
            }
        }
    }

    // Constructor call
    symbol("resistor", name, node, draw: draw, ..params)
}

#let rheostat(name, node, ..params) = resistor(name, node, ..params, variable: true)
#let potentiometer(name, node, ..params) = resistor(name, node, ..params, adjustable: true)
#let ldr(name, node, ..params) = resistor(name, node, ..params, photo: true)
#let thermistor(name, node, ..params) = resistor(name, node, sensor: true, marking: $t degree$, ..params)
#let varistor(name, node, ..params) = resistor(name, node, sensor: true, marking: $U$, ..params)
#let heater(name, node, ..params) = resistor(name, node, ..params, heatable: true)
