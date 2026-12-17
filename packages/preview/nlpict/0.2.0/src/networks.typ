#import "core.typ": node, transition, enclosure, diagram, scene, render, edge-geometry, add
#import "weight-labels.typ": layout-weights, weight-size
#import "themes.typ": classic, minimal, resolve-theme, property, typography

// weights[layer][target][source], biases[layer][target].
#let network(layers, weights: none, biases: none, labels: none,
  layer-labels: none, gap: auto, diameter: 1.6, weight-placement: "auto",
  weight-style: "inline", theme: minimal, show-labels: auto, arrows: auto, ..style) = {
  assert(weight-placement in ("auto", "fixed"), message: "nlpict: weight-placement must be auto or fixed")
  assert(weight-style in ("inline", "plain"), message: "nlpict: weight-style must be inline or plain")
  assert(type(layers) == array and layers.len() >= 2 and layers.all(n => type(n) == int and n > 0),
    message: "nlpict: layers must contain at least two positive integer counts")
  let theme = resolve-theme(theme)
  let numerical = weights != none or biases != none
  let show-labels = if show-labels != auto { show-labels } else if numerical or labels != none { true }
    else { property(theme, "neuron", "show-labels", fallback: true) }
  assert(type(show-labels) == bool, message: "nlpict: show-labels must be auto or a boolean")
  assert(arrows in (auto, true, false), message: "nlpict: arrows must be auto or a boolean")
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
      nodes.push(node(id(l, i), if show-labels { body } else { hide(body) }, role: "neuron", at: (l * gap.at(0), ((count - 1) / 2 - i) * gap.at(1)),
        size: (diameter, diameter), tags: ("layer/" + str(l), "neuron/" + str(l) + "/" + str(i))))
      if l > 0 {
        for j in range(layers.at(l - 1)) {
          edges.push(transition(id(l - 1, j), id(l, i),
            body: if weights == none { none } else { $#(weights.at(l - 1).at(i).at(j))$ },
            label-position: 0.35, arrow: arrows, role: if numerical { "calculation-edge" } else { "network-edge" }, id: "weights/" + str(l - 1) + "/" + str(i) + "/" + str(j)))
        }
      }
    }
    if layer-labels != none {
      nodes.push(node("caption" + str(l), layer-labels.at(l), shape: "none", role: "layer-caption",
        at: (l * gap.at(0), calc.max(..layers) * gap.at(1) / 2 + 0.5)))
    }
  }
  let options = style.named()
  typography(theme: theme, font: options.at("font", default: auto),
    math-font: options.at("math-font", default: auto),
    math-style: options.at("math-style", default: auto), text-size: options.at("text-size", default: auto),
    text-fill: options.at("text-fill", default: auto), context {
    let nodes = nodes
    let unit = options.at("unit", default: 1cm)
    // Sans-serif captions can be wider than mathematical neuron labels. Grow
    // automatic layer spacing from actual caption bounds in this same context.
    if auto-gap and layer-labels != none {
      let widths = layer-labels.map(body => measure(body).width / unit)
      let needed = calc.max(gap.at(0), ..range(1, widths.len()).map(i =>
        (widths.at(i - 1) + widths.at(i)) / 2 + 0.4))
      nodes = nodes.map(n => (..n, at: (n.at.at(0) * needed / gap.at(0), n.at.at(1))))
    }
    if weights == none or (weight-placement == "fixed" and weight-style == "plain") {
      return diagram(nodes, edges: edges, theme: theme, ..style)
    }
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
        nodes.push(node(id, e.body, at: add(g.label, e.label-offset), shape: "rect", role: "weight-label",
          size: weight-size(e.body, unit: unit, inline: true), fill: none, tags: (e.id,)))
        // Splitting the edge leaves its label box transparent, with no line
        // running behind its own weight. Both segments remain collinear.
        split.push((..e, id: e.id + "/in", to: id, body: none, arrow: false))
        split.push((..e, id: e.id + "/out", from: id, body: none))
      }
      diagram(nodes, edges: split, theme: theme, ..style)
    } else {
      diagram(nodes, edges: placed, theme: theme, ..style)
    }
  })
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
    nodes.push(node(id, cell, role: "recurrent-cell", shape: "rect", size: (1.6, 1), at: (x, 0)))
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
      edges.push(transition(previous, id, body: step.at("hidden", default: $h_#i$), label-gap: 3pt, role: "hidden-state", tags: ("hidden",)))
      if memory {
        edges.push(transition(previous, id, body: step.at("memory", default: $c_#i$),
          via: ((x - gap + 0.6, 1), (x - 0.6, 1)), label-offset: (0, 0.18), label-gap: 3pt, role: "cell-state", tags: ("memory",)))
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
#let lstm-scene(detail: "expanded", gate-fill: auto, operation-fill: auto, cell-fill: auto) = {
  assert(detail in ("expanded", "compact"), message: "nlpict: detail must be expanded or compact")
  let label(id, body, at, role: "label") = node(id, body, at: at, shape: "none", role: role)
  let gate(id, body, at, role: "gate") = node(id, body, at: at, shape: "rect", size: (1.25, 0.85), fill: gate-fill, role: role)
  let op(id, body, at) = node(id, body, at: at, size: (0.6, 0.6), fill: operation-fill, role: "operator")
  let junction(id, at) = node(id, [], at: at, size: (0.09, 0.09), role: "junction")
  let nodes = (
    label("c-prev", role: "cell-state", $c_(t-1)$, (-2.4, 4)),
    op("forget-mul", $times$, (1, 4)), op("add", $+$, (4, 4)),
    junction("c-branch", (6.2, 4)), label("c", role: "cell-state", $c_t$, (9.4, 4)),
    gate("f", $sigma$, (1, 1)),
    gate("o", $sigma$, (7, 1)), gate("tanh", role: "activation", $tanh$, (6.2, 2.8)),
    op("out-mul", $times$, (7.4, 2.8)), junction("h-branch", (8.4, 2.8)),
    label("h", role: "hidden-state", $h_t$, (9.4, 2.8)), label("y", role: "hidden-state", $h_t$, (8.4, 5.5)),
    node("cat", [cat], role: "operator", at: (-0.5, -0.7), size: (0.9, 0.9)),
    label("h-prev", role: "hidden-state", $h_(t-1)$, (-2.4, -0.7)), label("x", $x_t$, (-0.5, -2.1)),
    junction("f-in", (1, -0.7)), junction("o-in", (7, -0.7)),
  )
  let edges = (
    transition("c-prev", "forget-mul", role: "cell-state"), transition("forget-mul", "add", role: "cell-state"),
    transition("add", "c-branch", role: "cell-state", arrow: false), transition("c-branch", "c", role: "cell-state"),
    transition("f", "forget-mul", body: $f_t$, label-offset: (-0.45, 0), label-gap: 3pt),
    transition("c-branch", "tanh"),
    transition("tanh", "out-mul"),
    transition("o", "out-mul", body: $o_t$, label-offset: (0.45, 0), label-gap: 3pt),
    transition("out-mul", "h-branch", role: "hidden-state", arrow: false), transition("h-branch", "h", role: "hidden-state"),
    transition("h-branch", "y", role: "hidden-state"), transition("h-prev", "cat", role: "hidden-state"), transition("x", "cat"),
    transition("cat", "f-in", arrow: false),
    transition("f-in", "f"), transition("o-in", "o"),
  )
  if detail == "expanded" {
    nodes += (gate("i", $sigma$, (3, 1)), gate("g", role: "activation", $tanh$, (4.8, 1)), op("write-mul", $times$, (4, 2.8)),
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
    nodes += (node("update", $i_t dot.op g_t$, at: (4, 1), shape: "rect", size: (1.8, 0.85), fill: gate-fill, role: "gate"),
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
    enclosures: (enclosure((-1.3, -1.4), (8.6, 4.7), fill: cell-fill, role: "enclosure"),))
}

#let lstm-cell(detail: "expanded", gate-fill: auto, operation-fill: auto, cell-fill: auto, ..style) = {
  render(lstm-scene(detail: detail, gate-fill: gate-fill, operation-fill: operation-fill, cell-fill: cell-fill), ..style)
}
