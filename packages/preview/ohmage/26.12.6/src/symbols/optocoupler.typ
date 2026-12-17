#import "/src/deps.typ": cetz
#import "/src/symbols/diode.typ": diode
#import "/src/symbols/transistors/bjt.typ": bjt
#import cetz.draw: anchor, group, line, rect, set-origin

/// Optocoupler (IEEE 315 8.10.2): an LED and a phototransistor in one package, coupled by light
///
/// Anchors: `a` and `k` for the LED anode and cathode, `c` and `e` for the transistor.
///
/// - name (str): symbol unique identifier
/// - node (coordinate): position of the package centre
/// -> content
#let optocoupler(name, node, ..params) = group(name: name, ctx => {
    set-origin(node)
    // The dashed package outline also reserves the canvas space the nested symbols don't claim
    rect((-1.45, -1), (1.7, 1), stroke: (dash: "dashed", thickness: 0.4pt))
    diode("d", (-0.95, 0.6), (-0.95, -0.6), ..params)
    // The transistor's base bar sits at x = 0.17; the light arrows stop short of it
    // No base lead: the light arrows take that place
    bjt("q", (0.85, 0), base-lead: false, ..params)

    // Light from the diode to the transistor, clear of both
    let paint = cetz.util.resolve-stroke(ctx.style.ohmage.arrow.stroke).paint
    for dy in (0.13, -0.13) {
        line((-0.55, dy), (0.03, dy), mark: (end: ">", fill: paint, stroke: 0pt, scale: 0.7), stroke: ctx.style.ohmage.arrow.stroke)
    }

    anchor("a", "d.in")
    anchor("k", "d.out")
    anchor("c", "q.c")
    anchor("e", "q.e")
})
