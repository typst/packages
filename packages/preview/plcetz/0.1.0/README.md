# plcetz

Draw the diagrams used in industrial automation with
[CeTZ](https://typst.app/universe/package/cetz). The package has three modules:

- `grafcet`: GRAFCET charts (EN 60848), with steps, transitions, sequence
  selection, simultaneous sequences, actions and jumps.
- `ladder`: ladder diagrams (LD, IEC 61131-3), with contacts, coils, series and
  parallel rungs, and function blocks.
- `chrono`: timing diagrams, for example to show the behavior of an action or a
  timer.

You list the elements and give one origin per diagram. The package computes the
position of each element and draws the links between them.

## Usage

Call the functions inside a CeTZ `canvas`. Import CeTZ 0.5.3, the version that
plcetz uses: elements made with one version of CeTZ may not compile in the canvas of
another.

### GRAFCET

![GRAFCET chart with an initial step, two transitions, an action with a delay, and a jump back to the initial step](images/grafcet.png)

```typ
#import "@preview/cetz:0.5.3": canvas
#import "@preview/plcetz:0.1.0": grafcet

#canvas({
  grafcet.sequence((0, 0), (
    grafcet.step(0, initial: true, name: "idle"),
    grafcet.transition[start],
    grafcet.step(1, name: "run"),
    grafcet.transition[stop],
  ), name: "s")
  grafcet.action("run", [Motor], qual: "D", above: [5 s])
  let end = (rel: (0, -0.5), to: "s-3.south")
  grafcet.link("s-3.south", end)
  grafcet.jump(end, "idle.north", dx: -2)
})
```

### Ladder

![Ladder rung with two parallel contacts, a normally closed contact and a coil](images/ladder.png)

```typ
#import "@preview/cetz:0.5.3": canvas
#import "@preview/plcetz:0.1.0": ladder

#canvas({
  ladder.rails(0, 12, 1.2, -2.4)
  ladder.rung(0, (
    ladder.branch((ladder.contact([Start]), ladder.contact([Motor]))),
    ladder.contact([Stop], kind: "nc"),
    ladder.coil([Motor]),
  ))
})
```

### Timing diagram

![Timing diagram of a step, a condition, and the action that is on when both are on](images/chrono.png)

```typ
#import "@preview/cetz:0.5.3": canvas
#import "@preview/plcetz:0.1.0": chrono

#canvas({
  chrono.chronogram((0, 0), (
    chrono.track([Step 7], (0, 1, 1, 1, 1, 0)),
    chrono.track([Condition], (0, 0, 1, 1, 0, 0)),
    chrono.track([Action], (0, 0, 1, 1, 0, 0), color: red),
  ), guides: (2 / 6, 4 / 6))
})
```

More examples: [GRAFCET](examples/grafcet.typ), [ladder](examples/ladder.typ),
[timing diagrams](examples/chrono.typ).

## Reference

Lengths and coordinates are in canvas units. The comments in the source files
describe every parameter.

### `grafcet`

`step` and `transition` describe a node. The other functions draw.

| Function | Purpose |
| --- | --- |
| `step(id, name: none, initial: false, active: false, size: 1.0)` | A step. `initial` adds the double border, `active` adds a dot. |
| `transition(label, name: none, bar: 0.5)` | A transition with its condition. |
| `place(pos, node, name: none)` | Draw one node at `pos`. |
| `sequence(origin, items, name: "g", pitch: 2.0)` | Draw nodes from top to bottom, linked. |
| `divergence(origin, branches, top: none, bottom: none, enable: none, sync: none, double: false, dx: 4, pitch: 2.0, gap: 1.0, name: "d")` | Draw parallel branches between two bars. |
| `actions(step-name, orders, lead: 0.9, pad: 0.16, name: auto)` | Draw a row of continuous actions next to a step. |
| `action(step-name, body, qual: none, above: none, lead: 0.9, pad: 0.16, qual-w: 0.5, name: auto)` | Draw one action, with an optional qualifier and a condition or duration above it. |
| `jump(from, to, dx: -1.6, label: none, mark: ">", rise: 0.45, enter: "north")` | Draw a link with an arrowhead that goes around other nodes. `enter` is `"north"` or `"west"`. |
| `link(a, b)` | Draw a straight link. |

`divergence` covers two structures:

- Sequence selection (*divergence en OU*): keep `double: false`. Each branch starts
  and ends with a transition.
- Simultaneous sequences (*divergence en ET*): set `double: true`. Each branch starts
  and ends with a step, and the shared transitions go in `enable` and `sync`.

Each node is a named CeTZ group, so you can attach your own drawings to anchors such
as `"run.east"`. A node uses its own `name:` if it has one. Otherwise the name is
built from the `name:` of the diagram:

| Node | Name |
| --- | --- |
| Node `i` of a sequence | `<name>-<i>` |
| Node `j` of branch `i` of a divergence | `<name>-b<i>-<j>` |
| `top`, `enable`, `sync`, `bottom` of a divergence | `<name>-top`, `<name>-en`, `<name>-sync`, `<name>-bot` |

Numbers start at 0. Give each diagram in the same canvas a different `name:`.

### `ladder`

`contact`, `coil` and `branch` describe an element. The other functions draw.

| Function | Purpose |
| --- | --- |
| `contact(label, kind: "no")` | A contact: `"no"`, `"nc"`, `"rising"`, `"falling"`, or a comparison `"lt"`, `"gt"`, `"le"`, `"ge"`, `"eq"`, `"ne"`. |
| `coil(label, kind: "coil")` | A coil: `"coil"`, `"set"` or `"reset"`. |
| `branch(items)` | A parallel group with one contact or coil per branch. |
| `rails(x0, x1, ytop, ybot)` | Draw the two power rails. |
| `rung(y, elements, x0: 0, x1: 12)` | Draw elements in series between the rails. |
| `block(center, title, inputs: (), outputs: (), w: 3.4, h: 3.4, pin: 1.0, name: "fb")` | Draw a function block. |
| `place(center, node)` | Draw one contact or coil without wires. |

Limitations: a parallel branch holds a single element, parallel groups cannot be
nested, and a function block cannot be an element of a rung.

### `chrono`

`track` and `ramp` describe a signal. `chronogram` draws.

| Function | Purpose |
| --- | --- |
| `track(label, samples, color: black)` | A binary signal. `samples` is an array of 0 and 1. |
| `ramp(label, points, color: black, ref: none)` | A signal made of straight segments through `(t, v)` points, both from 0 to 1. `ref: (v, label)` draws a horizontal reference line. |
| `chronogram(origin, tracks, width: 6, track-h: 1.3, amp: 0.6, guides: (), time: [time])` | Draw signals on a shared time axis. `guides` are fractions of the width where a dashed vertical line is drawn. |

## License

MIT, see [LICENSE](LICENSE).
