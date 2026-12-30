# Ohmage

> **Ohmage is a fork of [Zap](https://codeberg.org/grangelouis/zap)** by [Louis Grange](https://codeberg.org/grangelouis). Zap is no longer maintained, so I picked it up to keep it going.
>
> The original design and symbols are the work of Louis Grange and the [Zap contributors](https://codeberg.org/grangelouis/zap/activity/contributors). Ohmage starts from Zap 0.6.0 and keeps its full commit history.

Ohmage draws electronic circuit diagrams in Typst. The symbols follow IEC and IEEE/ANSI conventions, and the syntax stays out of your way: you place a component between two points, name it, and connect the next one to its pins.

[Manual](https://hkngln.github.io/ohmage/) · [Symbol catalog](https://github.com/hkngln/ohmage/blob/v26.12.6/SYMBOLS.md) · [Examples](https://github.com/hkngln/ohmage/tree/v26.12.6/examples) · [Changelog](https://github.com/hkngln/ohmage/releases)

## Quick start

```typst
#import "@preview/ohmage:26.12.6"

#ohmage.circuit({
    import ohmage: *

    node("B", (0, 0))
    resistor("r1", "B", (rel: (0, 4)), i: $i_1$)
})
```

Every symbol takes a name and one or two points. Two-point symbols such as resistors and diodes expose `in` and `out`; one-point symbols such as transistors and op-amps expose their pins, for example `"q1.b"` for a transistor's base. Pass `variant: "ieee"` to switch a symbol, or the whole circuit, from the default IEC style.

## Examples

### Operational amplifier

![Operational amplifier example](https://github.com/hkngln/ohmage/raw/v26.12.6/examples/example1.svg)

### Microcontroller

![Microcontroller example](https://github.com/hkngln/ohmage/raw/v26.12.6/examples/example2.svg)

### Logic circuit

![Logic circuit example](https://github.com/hkngln/ohmage/raw/v26.12.6/examples/example3.svg)

## What's in it

Over 200 symbols: passives and sensors, diodes and thyristors, BJTs, IGBTs, MOSFETs, JFETs, HEMTs and ISFETs, optocouplers, sources and grounds, op-amps and amplifiers, ADCs and DACs, logic gates, flip-flops, counters and other digital blocks, IC packages, relays, switches, meters and probes, filters and signal blocks, RF and microwave parts, lamps, vacuum tubes, mechanical analogues and audio parts, plus sparks (prebuilt subcircuits such as amplifiers and bridges). The [symbol catalog](https://github.com/hkngln/ohmage/blob/v26.12.6/SYMBOLS.md) shows each one in IEC and IEEE style next to the code that draws it. If something is missing, you can build your own symbol with `symbol` and `interface`, the same way the built-in ones are made in [`src/symbols`](https://github.com/hkngln/ohmage/tree/v26.12.6/src/symbols); the [custom symbols guide](https://github.com/hkngln/ohmage/blob/v26.12.6/docs/custom-symbols.md) walks through it.

## Contributing

Contributions are welcome, whether it's a new symbol, a fix or a better example. Please read the [contribution guide](https://github.com/hkngln/ohmage/blob/v26.12.6/CONTRIBUTING.md) first; it explains the branch flow and how the symbol catalog is generated.

## Legal

Ohmage is licensed under [MIT](LICENSE). The symbols are drawn from scratch. They follow IEC and IEEE conventions for familiarity, but Ohmage is not affiliated with or certified by any standards body, so check the official standards when your work has to comply with them.
