#import "/src/symbol.typ": interface, symbol
#import "/src/deps.typ": cetz
#import cetz.draw: anchor, circle, content, line, rect, set-style

// Segments lit for each decimal digit
#let digit-segments = (
    "abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc", "abcdefg", "abcdfg",
)

/// Seven-segment display with segment pins `a` to `g` and `dp` on the left and the common pin `com` below
///
/// - name (str): symbol unique identifier
/// - node (coordinate): symbol position coordinates
/// - value (none | int): digit to show lit; none lights every segment
/// - dot (bool): light the decimal point
/// -> content
#let sevenseg(name, node, value: none, dot: false, ..params) = {
    assert(value == none or (type(value) == int and value >= 0 and value <= 9), message: "value must be none or a digit 0-9")
    assert(params.pos().len() == 0, message: "sevenseg supports only one node")
    let lit = if value == none { "abcdefg" } else { digit-segments.at(value) }

    let draw(ctx, position, style) = {
        let (w, h) = (1.7, 2.2)
        interface((-w / 2, -h / 2), (w / 2, h / 2))
        set-style(stroke: style.stroke)
        rect((-w / 2, -h / 2), (w / 2, h / 2), fill: style.fill)

        // Pins down the left side, each with its letter
        let pins = ("a", "b", "c", "d", "e", "f", "g", "dp")
        for (i, pin) in pins.enumerate() {
            let y = h / 2 - (i + 1) * h / (pins.len() + 1)
            anchor(pin, (-w / 2, y))
            content((-w / 2, y), text(size: 0.7em, pin), anchor: "west", padding: 0.08)
        }
        anchor("com", (0.2, -h / 2))

        // The digit itself, on the right half
        let (cx, cy, sw, sh, gap) = (0.3, 0.05, 0.24, 0.42, 0.04)
        let ends = (
            a: ((cx - sw, cy + sh), (cx + sw, cy + sh)),
            b: ((cx + sw, cy + sh), (cx + sw, cy)),
            c: ((cx + sw, cy), (cx + sw, cy - sh)),
            d: ((cx - sw, cy - sh), (cx + sw, cy - sh)),
            e: ((cx - sw, cy), (cx - sw, cy - sh)),
            f: ((cx - sw, cy + sh), (cx - sw, cy)),
            g: ((cx - sw, cy), (cx + sw, cy)),
        )
        for (segment, (from, to)) in ends {
            // Pull both ends in a little so neighbouring segments don't touch
            let shrink(p, q) = (p.at(0) + (q.at(0) - p.at(0)) * gap / 0.4, p.at(1) + (q.at(1) - p.at(1)) * gap / 0.4)
            let paint = if segment in lit { black } else { luma(215) }
            line(shrink(from, to), shrink(to, from), stroke: (paint: paint, thickness: 2.2pt, cap: "round"))
        }
        circle((cx + sw + 0.12, cy - sh), radius: 0.035, fill: if dot { black } else { luma(215) }, stroke: none)
    }

    symbol("flipflop", name, node, draw: draw, ..params)
}
