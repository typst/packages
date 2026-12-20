#import "@preview/tdtr:0.6.1": tidy-tree-graph, tidy-tree-draws
#import "parse.typ": parse-node, root-body
#import "layout.typ": layout-node

/// Draw a semantic tableau from nested bullet lists.
///
/// - body (content): A list with one root and one or more formulas per item.
///   Give every formula a line number or leave every formula unnumbered.
/// - compact (bool): Reduce horizontal spacing between subtrees.
/// - spacing (array): Horizontal and vertical gaps between nodes.
/// - stroke (auto, stroke): Style of the lines joining nodes. Defaults to `0.5pt`
///   using the current text color.
/// - open (symbol, content): Symbol or content used to render open branch markers.
/// - closed (symbol, content): Symbol or content used to render closed branch markers.
/// -> content
#let tableau(
  body,
  compact: true,
  spacing: (1em, 1.6em),
  stroke: auto,
  open: sym.circle.small,
  closed: sym.times,
) = {
  let muted(body) = context {
    let fill = if type(text.fill) == color { text.fill.transparentize(45%) } else { text.fill }
    text(fill: fill, body)
  }
  let render-mark(val) = if type(val) == symbol { math.equation(val) } else { [#val] }

  // Line numbers must be unique across the tree. Each subtree gets its own
  // copy of the path, so a step cannot cite a sibling or a future line.
  let walk(body, state, path) = {
    let (steps, children) = parse-node(body)
    let rows = ()
    for step in steps {
      let note = step.refs.map(key => {
        assert(key in path, message: "Unknown line on this path: " + key)
        str(path.at(key))
      })
      let num = []
      if step.mark == none {
        let numbered = step.number != none
        if state.numbered == none { state.numbered = numbered }
        assert(state.numbered == numbered, message: "Number all formulas or none of them.")
      }
      if step.number != none {
        let key = str(step.number)
        assert(key not in state.used, message: "Duplicate line number: " + key)
        state.used.insert(key, true)
        path.insert(key, step.number)
        if step.name != none {
          assert(step.name.match(regex("^[0-9]+$")) == none, message: "Numeric labels are reserved for line numbers.")
          assert(step.name not in path, message: "Duplicate label: " + step.name)
          path.insert(step.name, step.number)
        }
        num = muted[#key.]
      }
      rows.push((
        num,
        if step.mark == "open" { render-mark(open) }
        else if step.mark == "closed" { render-mark(closed) }
        else { step.formula },
        if step.world == none { [] } else { [(#math.equation(step.world))] },
        if note.len() == 0 { [] } else { muted[(#note.join([,]))] },
      ))
    }
    let out = if rows.len() == 0 { [] } else { layout-node(rows) }
    for child in children {
      let (updated, subtree) = walk(child, state, path)
      state = updated
      out += list.item(subtree)
    }
    (state, out)
  }

  let (_, tree) = walk(root-body(body), (numbered: none, used: (:)), (:))
  // tdtr expects a sequence of list items, even for a single root.
  context tidy-tree-graph(
    [] + list.item(tree),
    text-size: 1em,
    node-stroke: none,
    node-inset: 0.3em,
    spacing: spacing,
    compact: compact,
    draw-edge: (
      tidy-tree-draws.south-north-draw-edge,
      (snap-to: (none, none), marks: "-", stroke: if stroke == auto { 0.5pt + text.fill } else { stroke }),
    ),
  )
}
