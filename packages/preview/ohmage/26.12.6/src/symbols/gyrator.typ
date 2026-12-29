#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, arc, content, line, rect, set-style
#import "/src/symbols/wire.typ": wire
#import "/src/mini.typ": generic-arrow

/// Gyrator symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - invert (bool): reverses the direction of the arrows
/// -> content
#let gyrator(name, node, invert: false, ..params) = {
    assert(type(invert) == bool, message: "invert must be of type bool")

    // Set sane defaults for the label argument
    let args = params.named()
    if "label" not in args {
        args = args + (label: (content: $ pi $, anchor: "center", align: "center"))
    } else if type(args.label) == dictionary {
        args = args + (label: (anchor: "center", align: "center") + args.label)
    } else if args != none {
        args = args + (label: (content: args.label, anchor: "center", align: "center"))
    }

    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.width / 2, -style.height / 2), (style.width / 2, style.height / 2), io: position.len() < 2)

        set-style(stroke: style.stroke)
        rect((-style.width / 2, -style.height / 2), (style.width / 2, style.height / 2))

        generic-arrow((0, style.height / 4), reversed: invert, length: 0.75 * style.width)
        generic-arrow((0, -style.height / 4), reversed: not invert, length: 0.5 * style.width)
    }

    // Constructor call
    symbol("gyrator", name, node, draw: draw, ..args, ..params.pos())
}

/// Ideal gyrator symbol to use inside a circuit
///
/// - name (str): symbole unique identifier
/// - node (coordinate): symbol position coordinates
/// - invert (bool): reverses the direction of the arrows
/// -> content
#let igyrator(name, node, invert: false, ..params) = {
    assert(type(invert) == bool, message: "invert must be of type bool")
    assert(params.pos().len() == 0, message: "igyrator supports only one node")

    // Drawing function
    let draw(ctx, position, style) = {
        interface((-style.width / 2, -style.height / 2), (style.width / 2, style.height / 2), io: false)

        anchor("A1", (-style.width / 2, style.height / 2))
        anchor("A2", (-style.width / 2, -style.height / 2))
        anchor("B1", (style.width / 2, style.height / 2))
        anchor("B2", (style.width / 2, -style.height / 2))

        anchor("label", (0, style.height / 2 + 0.1))

        wire("A1", "A2")
        wire("B1", "B2")

        set-style(stroke: style.stroke)
        arc((-style.width / 2, 0), radius: style.height / 6, start: 90deg, stop: -90deg, anchor: "chord-center", fill: style.fill)
        arc((style.width / 2, 0), radius: style.height / 6, start: 90deg, stop: 270deg, anchor: "chord-center", fill: style.fill)

        if "label" in params.named() {
            generic-arrow("label", reversed: invert)
        }
    }

    // Constructor call
    symbol("igyrator", name, node, draw: draw, ..params)
}
