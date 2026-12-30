#import "/src/deps.typ": cetz
#import "/src/styles.typ": default
#import "/src/junctions.typ": draw-junctions

/// CeTZ native canvas wrapper
///
/// https://github.com/hkngln/ohmage#getting-started
///
/// - drawing (none, array, element): canvas content, typically containing the circuit elements
/// - junctions (bool): draw a dot wherever three or more wires meet or a wire ends on another
/// -> content
#let circuit(drawing, padding: 0.03, junctions: false, ..params) = {
    // CeTZ sizes the canvas from path geometry only, so half of a stroke on the edge would be clipped
    cetz.canvas(padding: padding, ..params, {
        // Init style directory
        cetz.draw.set-ctx(ctx => {
            ctx.style.insert("ohmage", default)
            return ctx
        })
        drawing
        if junctions { draw-junctions() }
    })
}
