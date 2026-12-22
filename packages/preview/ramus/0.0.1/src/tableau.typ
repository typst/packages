#import "parse.typ": parse-node, root-body
#import "layout.typ": render-tree

/// Draw a semantic tableau from nested bullet lists.
///
/// - body (content): A list with one root and one or more formulas per item.
///   Give every formula a line number or leave every formula unnumbered.
/// - compact (bool): Reduce horizontal spacing between subtrees.
/// - spacing (length, array): Horizontal and vertical gaps between nodes, or a
///   single length applied to both axes.
/// - stroke (auto, none, stroke, color, length, dictionary): Style of the lines
///   joining nodes. Unspecified fields default to `0.5pt`, the current text
///   color, and round caps.
/// - open (symbol, content): Symbol or content used to render open branch markers.
/// - closed (symbol, content): Symbol or content used to render closed branch markers.
/// -> content
#let tableau(
  body,
  compact: true,
  spacing: (1.3em, 1.5em),
  stroke: auto,
  open: sym.circle.small,
  closed: sym.times,
) = {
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
        num = [#key.]
      }
      rows.push((
        num,
        if step.mark == "open" { render-mark(open) }
        else if step.mark == "closed" { render-mark(closed) }
        else { step.formula },
        if step.world == none { [] } else { [(#math.equation(step.world))] },
        if note.len() == 0 { [] } else { [(#note.join([,]))] },
      ))
    }
    let subtrees = ()
    for child in children {
      let (updated, subtree) = walk(child, state, path)
      state = updated
      subtrees.push(subtree)
    }
    (state, (rows: rows, children: subtrees))
  }

  let root = root-body(body)
  if root == none { return [] }
  let (_, tree) = walk(root, (numbered: none, used: (:)), (:))
  render-tree(tree, spacing: spacing, stroke: stroke, compact: compact)
}
