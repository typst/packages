#import "core.typ": node, transition, enclosure, diagram, scene, render, edge-geometry, add
#import "weight-labels.typ": layout-weights, weight-size

// weights[layer][target][source], biases[layer][target].
#let network(layers, weights: none, biases: none, labels: none,
  layer-labels: none, gap: auto, diameter: 1.6, weight-placement: "auto",
  weight-style: "inline", ..style) = {
  assert(weight-placement in ("auto", "fixed"), message: "nlpict: weight-placement must be auto or fixed")
  assert(weight-style in ("inline", "plain"), message: "nlpict: weight-style must be inline or plain")
  assert(type(layers) == array and layers.len() >= 2 and layers.all(n => type(n) == int and n > 0),
    message: "nlpict: layers must contain at least two positive integer counts")
  let auto-gap = gap == auto
  let gap = if auto-gap { (4, 2.3) } else { gap }
  assert(gap.len() == 2 and gap.all(x => x > 0), message: "nlpict: gap must contain two positive numbers")
  if weights != none {
    assert(weights.len() == layers.len() - 1, message: "nlpict: one weight matrix per layer connection required")
    for (l, matrix) in weights.enumerate() {
      assert(matrix.len() == layers.at(l + 1) and matrix.all(row => row.len() == layers.at(l)),
        message: "nlpict: weights must have shape [layer][target][source]")
    }
  }
  if biases != none {
    assert(biases.len() == layers.len() - 1, message: "nlpict: one bias vector per non-input layer required")
    for (l, values) in biases.enumerate() {
      assert(values.len() == layers.at(l + 1), message: "nlpict: bias count must match target layer")
    }
  }
  if labels != none {
    assert(labels.len() == layers.len(), message: "nlpict: one label array per layer required")
    for (l, values) in labels.enumerate() {
      assert(values.len() == layers.at(l), message: "nlpict: node label count must match layer")
    }
  }
  assert(layer-labels == none or layer-labels.len() == layers.len(), message: "nlpict: layer caption count must match layers")
  let nodes = ()
  let edges = ()
  let id(l, i) = "l" + str(l) + "n" + str(i)
  for (l, count) in layers.enumerate() {
    for i in range(count) {
      let body = if labels != none { labels.at(l).at(i) }
        else if l == 0 { $x_#i$ }
        else if biases != none { $b = #(biases.at(l - 1).at(i))$ }
        else if l == layers.len() - 1 { $y_#i$ }
        else { $h_#i$ }
      nodes.push(node(id(l, i), body, at: (l * gap.at(0), ((count - 1) / 2 - i) * gap.at(1)),
        size: (diameter, diameter), tags: ("layer/" + str(l), "neuron/" + str(l) + "/" + str(i))))
      if l > 0 {
        for j in range(layers.at(l - 1)) {
          edges.push(transition(id(l - 1, j), id(l, i),
            body: if weights == none { none } else { $#(weights.at(l - 1).at(i).at(j))$ },
            label-position: 0.35, id: "weights/" + str(l - 1) + "/" + str(i) + "/" + str(j)))
        }
      }
    }
    if layer-labels != none {
      nodes.push(node("caption" + str(l), layer-labels.at(l), shape: "none",
        at: (l * gap.at(0), calc.max(..layers) * gap.at(1) / 2 + 0.5)))
    }
  }
  if weights == none or (weight-placement == "fixed" and weight-style == "plain") {
    return diagram(nodes, edges: edges, ..style)
  }
  context {
    let nodes = nodes
    let options = style.named()
    let font = options.at("font", default: "New Computer Modern Math")
    set text(font: font, size: options.at("text-size", default: 11pt))
    show math.equation: set text(font: font)
    let unit = options.at("unit", default: 1cm)
    let inline = weight-style == "inline"
    let placed = edges.map(e => if inline { (..e, label-offset: (0, 0)) } else { e })
    if weight-placement == "auto" {
      let layout = layout-weights(nodes, edges, unit: unit, inline: inline)
      // A dense labelled network needs more space than its unlabelled outline.
      // Expand only automatic spacing; explicit user-supplied gaps stay fixed.
      if auto-gap {
        for attempt in range(6) {
          if layout.complete { break }
          nodes = nodes.map(n => (..n, at: (n.at.at(0) * 1.25, n.at.at(1))))
          layout = layout-weights(nodes, edges, unit: unit, inline: inline)
        }
      }
      placed = layout.edges
    }
    if inline {
      let lookup = nodes.map(n => (n.id, n)).to-dict()
      let split = ()
      for (index, e) in placed.enumerate() {
        let id = "weight" + str(index)
        let g = edge-geometry(lookup.at(e.from), lookup.at(e.to), e)
        nodes.push(node(id, e.body, at: add(g.label, e.label-offset), shape: "rect",
          size: weight-size(e.body, unit: unit, inline: true), fill: none, tags: (e.id,)))
        // Splitting the edge leaves its label box transparent, with no line
        // running behind its own weight. Both segments remain collinear.
        split.push((..e, id: e.id + "/in", to: id, body: none, arrow: false))
        split.push((..e, id: e.id + "/out", from: id, body: none))
      }
      diagram(nodes, edges: split, ..style)
    } else {
      diagram(nodes, edges: placed, ..style)
    }
  }
}

// Each step supplies arbitrary content for its input, hidden state, and output.
#let recurrent-scene(steps, cell: [RNN], memory: false, gap: 3.2) = {
  assert(type(steps) == array and steps.len() > 0, message: "nlpict: recurrent needs at least one step")
  assert(gap > 1.6, message: "nlpict: recurrent gap must exceed cell width (1.6)")
  let nodes = ()
  let edges = ()
  for (i, step) in steps.enumerate() {
    assert(type(step) == dictionary, message: "nlpict: each recurrent step must be a dictionary")
    let id = "step" + str(i)
    let x = i * gap
    nodes.push(node(id, cell, shape: "rect", size: (1.6, 1), at: (x, 0)))
    if step.at("input", default: none) != none {
      nodes.push(node(id + "x", step.input, shape: "none", at: (x, -1.7)))
      edges.push(transition(id + "x", id))
    }
    if step.at("output", default: none) != none {
      nodes.push(node(id + "y", step.output, shape: "none", at: (x, 1.8)))
      edges.push(transition(id, id + "y"))
    }
    if i > 0 {
      let previous = "step" + str(i - 1)
      edges.push(transition(previous, id, body: step.at("hidden", default: $h_#i$), label-gap: 3pt, tags: ("hidden",)))
      if memory {
        edges.push(transition(previous, id, body: step.at("memory", default: $c_#i$),
          via: ((x - gap + 0.6, 1), (x - 0.6, 1)), label-offset: (0, 0.18), label-gap: 3pt, tags: ("memory",)))
      }
    }
  }
  scene(nodes: nodes, edges: edges)
}

#let recurrent(steps, cell: [RNN], memory: false, gap: 3.2, ..style) = {
  render(recurrent-scene(steps, cell: cell, memory: memory, gap: gap), ..style)
}

// The standard non-peephole LSTM: c_t = f_t*c_(t-1) + i_t*g_t,
// h_t = o_t*tanh(c_t). Branches are explicit nodes so connections are unambiguous.
#let lstm-scene(detail: "expanded", gate-fill: white, operation-fill: white, cell-fill: rgb("f6f5fb")) = {
  assert(detail in ("expanded", "compact"), message: "nlpict: detail must be expanded or compact")
  let label(id, body, at) = node(id, body, at: at, shape: "none")
  let gate(id, body, at) = node(id, body, at: at, shape: "rect", size: (1.25, 0.85), fill: gate-fill)
  let op(id, body, at) = node(id, body, at: at, size: (0.6, 0.6), fill: operation-fill)
  let junction(id, at) = node(id, [], at: at, size: (0.09, 0.09), fill: rgb("333333"))
  let nodes = (
    label("c-prev", $c_(t-1)$, (-2.4, 4)),
    op("forget-mul", $times$, (1, 4)), op("add", $+$, (4, 4)),
    junction("c-branch", (6.2, 4)), label("c", $c_t$, (9.4, 4)),
    gate("f", $sigma$, (1, 1)),
    gate("o", $sigma$, (7, 1)), gate("tanh", $tanh$, (6.2, 2.8)),
    op("out-mul", $times$, (7.4, 2.8)), junction("h-branch", (8.4, 2.8)),
    label("h", $h_t$, (9.4, 2.8)), label("y", $h_t$, (8.4, 5.5)),
    node("cat", [cat], at: (-0.5, -0.7), size: (0.9, 0.9)),
    label("h-prev", $h_(t-1)$, (-2.4, -0.7)), label("x", $x_t$, (-0.5, -2.1)),
    junction("f-in", (1, -0.7)), junction("o-in", (7, -0.7)),
  )
  let edges = (
    transition("c-prev", "forget-mul"), transition("forget-mul", "add"),
    transition("add", "c-branch", arrow: false), transition("c-branch", "c"),
    transition("f", "forget-mul", body: $f_t$, label-offset: (-0.45, 0), label-gap: 3pt),
    transition("c-branch", "tanh"),
    transition("tanh", "out-mul"),
    transition("o", "out-mul", body: $o_t$, label-offset: (0.45, 0), label-gap: 3pt),
    transition("out-mul", "h-branch", arrow: false), transition("h-branch", "h"),
    transition("h-branch", "y"), transition("h-prev", "cat"), transition("x", "cat"),
    transition("cat", "f-in", arrow: false),
    transition("f-in", "f"), transition("o-in", "o"),
  )
  if detail == "expanded" {
    nodes += (gate("i", $sigma$, (3, 1)), gate("g", $tanh$, (4.8, 1)), op("write-mul", $times$, (4, 2.8)),
      junction("i-in", (3, -0.7)), junction("g-in", (4.8, -0.7)))
    edges += (
      transition("f-in", "i-in", arrow: false), transition("i-in", "g-in", arrow: false),
      transition("g-in", "o-in", arrow: false),
      transition("i-in", "i"), transition("g-in", "g"),
      transition("i", "write-mul", body: $i_t$, label-offset: (-0.45, 0), label-gap: 3pt),
      transition("g", "write-mul", body: $g_t$, label-offset: (0.45, 0), label-gap: 3pt),
      transition("write-mul", "add"),
    )
  } else {
    nodes += (node("update", $i_t dot.op g_t$, at: (4, 1), shape: "rect", size: (1.8, 0.85), fill: gate-fill),
      junction("update-in", (4, -0.7)))
    edges += (transition("f-in", "update-in", arrow: false), transition("update-in", "o-in", arrow: false),
      transition("update-in", "update"), transition("update", "add"))
  }
  let groups = (
    forget: ("c-prev", "f", "forget-mul", "add"),
    update: ("i", "g", "write-mul", "update", "add"),
    output: ("c-branch", "tanh", "o", "out-mul", "h-branch", "h", "y"),
  )
  nodes = nodes.map(n => (..n, tags: (..n.tags, ..groups.pairs().filter(((name, ids)) => n.id in ids).map(((name, ids)) => name))))
  edges = edges.map(e => (..e, tags: (..e.tags, ..groups.pairs().filter(((name, ids)) => e.from in ids and e.to in ids).map(((name, ids)) => name))))
  scene(nodes: nodes, edges: edges,
    enclosures: (enclosure((-1.3, -1.4), (8.6, 4.7), fill: cell-fill),))
}

#let lstm-cell(detail: "expanded", gate-fill: white, operation-fill: white, cell-fill: rgb("f6f5fb"), ..style) = {
  render(lstm-scene(detail: detail, gate-fill: gate-fill, operation-fill: operation-fill, cell-fill: cell-fill), ..style)
}
