#import "core.typ": node, anchor, transition, scene, render, numeric
#import "text-data.typ": valid-tokens, tokenization-data, subword-data, span-data, dependency-data

#let word-width(word) = calc.max(1.2, word.clusters().len() * 0.21 + 0.45)
#let word-layout(tokens, widths: auto, gap: 0.3) = {
  assert(valid-tokens(tokens), message: "nlpict: tokens must be nonempty strings")
  assert(numeric(gap) and gap >= 0, message: "nlpict: token gap must be nonnegative")
  let widths = if widths == auto { tokens.map(word-width) } else { widths }
  assert(type(widths) == array and widths.len() == tokens.len() and widths.all(w => numeric(w) and w > 0 and w < calc.inf),
    message: "nlpict: widths must contain one positive finite number per token")
  let cursor = 0
  let boxes = ()
  for (i, token) in tokens.enumerate() {
    boxes.push((left: cursor, right: cursor + widths.at(i), center: cursor + widths.at(i) / 2, width: widths.at(i)))
    cursor += widths.at(i) + gap
  }
  (boxes: boxes, width: cursor - gap)
}

#let tokenization-scene(source, tokens, offsets: auto, show-offsets: true, char-width: 0.42) = {
  let data = tokenization-data(source, tokens, offsets: offsets)
  assert(numeric(char-width) and char-width >= 0.3, message: "nlpict: char-width must be at least 0.3")
  let result = scene(nodes: (
    (..node("source/title", [Source characters · dots mark whitespace], shape: "none", at: (data.characters.len() * char-width / 2, 0.85)), width-span: (0, data.characters.len() * char-width)),
  ))
  let offset-lanes = ()
  for (i, character) in data.characters.enumerate() {
    let tags = ()
    for (t, pair) in data.offsets.enumerate() {
      if pair.at(0) <= i and i < pair.at(1) { tags += ("token/" + str(t),) }
    }
    if character.trim() == "" { tags += ("whitespace",) }
    result.nodes.push(node("source/" + str(i), if character.trim() == "" { [·] } else { [#character] },
      at: ((i + 0.5) * char-width, -0.3), size: (char-width, 0.6), shape: "rect", role: "character", tags: tags))
  }
  for (i, pair) in data.offsets.enumerate() {
    let group = "token/" + str(i)
    let left = pair.at(0) * char-width + 0.03
    let right = pair.at(1) * char-width - 0.03
    let middle = (left + right) / 2
    let id = "bounds/" + str(i)
    let offset-width = 0.65 + (str(pair.at(0)).clusters().len() + str(pair.at(1)).clusters().len()) * 0.23
    let lane = 0
    while lane < offset-lanes.len() and offset-lanes.at(lane).any(label =>
      calc.abs(label.center - middle) < (label.width + offset-width) / 2 + 0.15) { lane += 1 }
    if lane == offset-lanes.len() { offset-lanes.push(()) }
    offset-lanes.at(lane).push((center: middle, width: offset-width))
    result.nodes += (
      anchor(id + "/lt", (left, -0.7), tags: (group,)), anchor(id + "/lb", (left, -0.95), tags: (group,)),
      anchor(id + "/rb", (right, -0.95), tags: (group,)), anchor(id + "/rt", (right, -0.7), tags: (group,)),
      anchor(id + "/middle", (middle, -0.95), tags: (group,)),
      node("tokens/" + str(i), [#(tokens.at(i))], at: (middle, -2), shape: "rect",
        size: (right - left, 0.7), role: "token", tags: (group,)),
      (..node("offsets/" + str(i), [\[#(pair.at(0)), #(pair.at(1)))], at: (middle, -2.9 - lane * 0.7),
        shape: "none", tags: (group,), visible: show-offsets), label-lanes: "offsets"),
    )
    result.edges += (
      transition(id + "/lt", id + "/lb", arrow: false, id: id + "/left", tags: (group,)),
      transition(id + "/lb", id + "/rb", arrow: false, id: id + "/bar", tags: (group,)),
      transition(id + "/rb", id + "/rt", arrow: false, id: id + "/right", tags: (group,)),
      transition(id + "/middle", "tokens/" + str(i), id: "alignment/" + str(i), tags: (group,)),
    )
  }
  (..result, data: data)
}

#let tokenization(source, tokens, offsets: auto, show-offsets: true, char-width: 0.42, ..style) = {
  render(tokenization-scene(source, tokens, offsets: offsets, show-offsets: show-offsets, char-width: char-width), ..style)
}

#let subword-scene(words, pieces, show-indices: true) = {
  let data = subword-data(words, pieces)
  let result = scene()
  let left = 0
  for (i, word) in words.enumerate() {
    let part-widths = pieces.at(i).map(word-width)
    let part-width = part-widths.sum() + (part-widths.len() - 1) * 0.18
    let width = calc.max(part-width, word-width(word))
    let middle = left + width / 2
    let group = "word/" + str(i)
    result.nodes.push(node("words/" + str(i), [#word], at: (middle, -0.35), shape: "rect",
      size: (calc.min(width, calc.max(word-width(word), width * 0.7)), 0.7), role: "token", tags: (group,)))
    let cursor = left + (width - part-width) / 2
    for (j, piece) in pieces.at(i).enumerate() {
      let index = data.ranges.at(i).at(0) + j
      let id = "pieces/" + str(index)
      let center = cursor + part-widths.at(j) / 2
      let tags = (group, "piece/" + str(i) + "/" + str(j))
      result.nodes += (
        node(id, [#piece], at: (center, -2.2), shape: "rect", size: (part-widths.at(j), 0.7), role: "token", tags: tags),
        node("indices/" + str(index), [#index], at: (center, -3.1), shape: "none", tags: tags, visible: show-indices),
      )
      result.edges.push(transition("words/" + str(i), id, id: "alignment/" + str(index), tags: tags))
      cursor += part-widths.at(j) + 0.18
    }
    left += width + 0.65
  }
  result.nodes += (
    (..node("words/title", [Words], shape: "none", at: ((left - 0.65) / 2, 0.9)), width-span: (0, left - 0.65)),
    (..node("pieces/title", [Subword pieces], shape: "none", at: ((left - 0.65) / 2, -4.1)), width-span: (0, left - 0.65)),
  )
  (..result, data: data)
}

#let subword-tokenization(words, pieces, show-indices: true, ..style) = render(subword-scene(words, pieces, show-indices: show-indices), ..style)

#let span-scene(tokens, spans, bio: auto, widths: auto, gap: 0.3) = {
  let auto-width = widths == auto
  let data = span-data(tokens, spans, bio: bio)
  let widths = if widths == auto and data.bio != none {
    tokens.enumerate().map(((i, token)) => calc.max(word-width(token), word-width(data.bio.at(i))))
  } else { widths }
  let layout = word-layout(tokens, widths: widths, gap: gap)
  let result = scene()
  for (i, token) in tokens.enumerate() {
    let box = layout.boxes.at(i)
    let tags = ("token/" + str(i), ..data.spans.filter(s => s.start <= i and i < s.end).map(s => "spans/" + s.id))
    result.nodes.push((..node("tokens/" + str(i), [#token], at: (box.center, -0.35), shape: "rect",
      size: (box.width, 0.7), role: "token", tags: tags), auto-width: if auto-width { auto } else { false }))
    if data.bio != none {
      result.nodes.push((..node("bio/" + str(i), [#(data.bio.at(i))], at: (box.center, -1.5),
        shape: "rect", size: (box.width, 0.65), role: "token", tags: tags), auto-width: if auto-width { auto } else { false }))
    }
  }
  for s in data.spans {
    let id = "spans/" + s.id
    let left = layout.boxes.at(s.start).left + 0.04
    let right = layout.boxes.at(s.end - 1).right - 0.04
    let y = 0.65 + s.lane * 1.1
    result.nodes += (
      anchor(id + "/lt", (left, y)), anchor(id + "/lb", (left, 0.15)),
      anchor(id + "/rt", (right, y)), anchor(id + "/rb", (right, 0.15)),
      (..node(id + "/label", [#(s.label)], at: ((left + right) / 2, y + 0.45),
        shape: "rect", size: (right - left, 0.55), role: "annotation", tags: ("span-labels",)), width-span: (left, right)),
    )
    result.edges += (
      transition(id + "/lb", id + "/lt", arrow: false, id: id + "/left"),
      transition(id + "/lt", id + "/rt", arrow: false, id: id + "/bar"),
      transition(id + "/rt", id + "/rb", arrow: false, id: id + "/right"),
    )
  }
  (..result, data: data)
}

#let span-annotations(tokens, spans, bio: auto, widths: auto, gap: 0.3, ..style) = render(span-scene(tokens, spans, bio: bio, widths: widths, gap: gap), ..style)

#let dependency-scene(tokens, heads, relations, pos: none, widths: auto, gap: 0.45, arc-rise: 0.55) = {
  let auto-width = widths == auto
  let data = dependency-data(tokens, heads, relations)
  let layout = word-layout(tokens, widths: widths, gap: gap)
  assert(pos == none or (valid-tokens(pos) and pos.len() == tokens.len()), message: "nlpict: one POS label per token required")
  assert(numeric(arc-rise) and arc-rise > 0, message: "nlpict: arc-rise must be positive")
  let result = scene()
  let ports = (:)
  for (i, token) in tokens.enumerate() {
    let box = layout.boxes.at(i)
    let incidents = data.arcs.filter(a => a.head == i or a.dependent == i).map(a => (
      dependent: a.dependent, other: if a.head == i { a.dependent } else { a.head },
      role: if a.head == i { "from" } else { "to" },
    ))
    if i == data.root { incidents.push((dependent: i, other: i, role: "to")) }
    let tags = ("token/" + str(i), ..incidents.map(a => "arc/" + str(a.dependent)))
    result.nodes.push(node("tokens/" + str(i), [#token], at: (box.center, -0.35), shape: "rect", size: (box.width, 0.7), role: "token", auto-width: if auto-width { auto } else { false }, tags: tags))
    if pos != none {
      result.nodes.push(node("pos/" + str(i), [#(pos.at(i))], at: (box.center, -1.25), shape: "none", tags: tags))
    }
    // Farther arcs use the outer ports on each side, preserving nesting.
    let ordered = incidents.sorted(key: a => (if a.other < i { 0 } else if a.other == i { 1 } else { 2 }, -a.other))
    for (slot, incident) in ordered.enumerate() {
      let id = "arc/" + str(incident.dependent) + "/" + incident.role
      let x = box.left + box.width * (0.15 + 0.7 * (slot + 1) / (incidents.len() + 1))
      ports.insert(id, (x, 0.05))
      result.nodes.push(anchor(id, (x, 0.05), tags: ("token/" + str(i),)))
    }
  }
  let placed = ()
  let maximum = 1.4
  for a in data.arcs.sorted(key: a => (a.right - a.left, a.dependent)) {
    let id = "arc/" + str(a.dependent)
    let p = ports.at(id + "/from")
    let q = ports.at(id + "/to")
    let left = calc.min(p.at(0), q.at(0))
    let right = calc.max(p.at(0), q.at(0))
    let distance = right - left
    let height = calc.max(1.2, arc-rise * distance)
    // Cubics with controls at 1/3 and 2/3 have y=3Ht(1-t). Retain
    // at least each nested arc's height/span ratio, so it stays enclosed.
    for inner in placed {
      if left <= inner.left and inner.right <= right {
        height = calc.max(height, distance * inner.height / (inner.right - inner.left))
      }
    }
    let x = (p.at(0) + q.at(0)) / 2
    let width = calc.max(0.8, a.label.clusters().len() * 0.21 + 0.3)
    while placed.any(label => calc.abs(label.x - x) < (width + label.width) / 2 + 0.15
      and calc.abs(label.y - (0.05 + 0.75 * height + 0.28)) < 0.6) { height += 0.8 }
    placed.push((id: id, x: x, y: 0.05 + 0.75 * height + 0.28, width: width,
      left: left, right: right, height: height, from: p.at(0), to: q.at(0)))
    maximum = calc.max(maximum, height)
    result.edges.push(transition(id + "/from", id + "/to", body: [#(a.label)],
      bend: if q.at(0) > p.at(0) { height } else { -height }, id: id,
      tags: ("relations", "token/" + str(a.head), "token/" + str(a.dependent))))
  }
  let root-id = "arc/" + str(data.root)
  let root-x = ports.at(root-id + "/to").at(0)
  result.nodes.push((..node("root", [ROOT], at: (root-x, maximum + 1), shape: "none", tags: (root-id,)), dependency-root: true))
  result.edges.push(transition("root", root-id + "/to", body: [#(relations.at(data.root))], id: root-id,
    label-position: 0.15, label-offset: (0.45, 0), label-gap: 2pt, tags: ("relations", "token/" + str(data.root))))
  // Transparent labels need clear space above their own arc and away from
  // other arcs. Search along each curve after all arch heights are known.
  let samples = ()
  for a in placed {
    samples += range(81).map(i => {
      let t = i / 80
      (a.from + (a.to - a.from) * t, 0.05 + 3 * a.height * t * (1 - t))
    })
  }
  let labels = ()
  for a in placed.sorted(key: a => -a.width) {
    let best = none
    let score = calc.inf
    for offset in (0.28, 0.5, 0.75) {
      for t in (0.5, 0.35, 0.65, 0.2, 0.8) {
        let x = a.from + (a.to - a.from) * t
        let y = 0.05 + 3 * a.height * t * (1 - t) + offset
        if labels.any(b => calc.abs(b.x - x) < (a.width + b.width) / 2 + 0.12 and calc.abs(b.y - y) < 0.55) { continue }
        let hits = samples.filter(p => calc.abs(p.at(0) - x) < a.width / 2 + 0.06 and calc.abs(p.at(1) - y) < 0.25).len()
        let cost = hits * 100 + calc.abs(t - 0.5) + offset - 0.28
        if cost < score { score = cost; best = (position: t, offset: offset, x: x, y: y) }
      }
      if score == 0 { break }
    }
    if best != none {
      labels.push((x: best.x, y: best.y, width: a.width))
      result.edges = result.edges.map(e => if e.id == a.id {
        (..e, label-position: best.position, label-offset: (0, best.offset))
      } else { e })
    }
  }
  (..result, edges: result.edges.map(e => if e.bend == 0 { e } else {
    (..e, nested: data.projective, measured-label: true)
  }), data: data)
}

#let dependencies(tokens, heads, relations, pos: none, widths: auto, gap: 0.45, arc-rise: 0.55, ..style) = {
  render(dependency-scene(tokens, heads, relations, pos: pos, widths: widths, gap: gap, arc-rise: arc-rise), ..style)
}
