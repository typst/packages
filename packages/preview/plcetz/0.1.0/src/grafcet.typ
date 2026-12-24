// GRAFCET drawing functions (EN 60848), to be called inside a CeTZ `canvas`.
//
// - `step` and `transition` return a dictionary describing a node. They draw
//   nothing.
// - `sequence` and `divergence` take arrays of these dictionaries, compute every
//   position from one origin, and draw the nodes and the links between them.
// - `place` draws one node at a given position.
// - Each node is drawn in a named CeTZ group. Its anchors (`<name>.north`,
//   `.south`, `.east`, `.west`, `.center`) can be used to attach links, jumps and
//   actions.
//
// Names starting with an underscore are internal and may change.

#import "@preview/cetz:0.5.3": draw

// Default side length of a step.
#let _step-size = 1.0
// Default vertical distance between the centers of consecutive nodes.
#let _default-pitch = 2.0

// --- Nodes -------------------------------------------------------------------

/// Describe a step.
/// - id: the number or label shown inside the square.
/// - name: CeTZ group name, or `none` to use the name chosen by the function that
///   draws the step.
/// - initial: draw the double border of an initial step.
/// - active: draw a filled dot in the lower-right corner.
/// - size: side length of the square.
#let step(id, name: none, initial: false, active: false, size: _step-size) = (
  kind: "step",
  id: id,
  name: name,
  initial: initial,
  active: active,
  size: size,
)

/// Describe a transition: a short horizontal bar with its condition on the right.
/// - label: the transition condition (réceptivité).
/// - name: CeTZ group name, as for `step`. The group contains the bar only.
/// - bar: length of the bar.
#let transition(label, name: none, bar: 0.5) = (
  kind: "transition",
  label: label,
  name: name,
  bar: bar,
)

// --- Drawing one node --------------------------------------------------------

// The name given to the node by the caller, or else `default`.
#let _name-of(node, default) = if node.name != none { node.name } else { default }

#let _place-step(pos, node, gname) = {
  import draw: *
  let h = node.size / 2
  // The outer square is the bounding box of the group, so the group anchors lie
  // on its border.
  group(name: gname, {
    rect((rel: (-h, -h), to: pos), (rel: (h, h), to: pos))
    if node.initial {
      let o = 0.08
      rect((rel: (-h + o, -h + o), to: pos), (rel: (h - o, h - o), to: pos))
    }
    content(pos, text(weight: "bold", [#node.id]))
    if node.active {
      circle((rel: (h - 0.2, -h + 0.2), to: pos), radius: 0.08, fill: black)
    }
  })
}

#let _place-transition(pos, node, gname) = {
  import draw: *
  let b = node.bar / 2
  // The label is drawn outside the group: inside it, it would widen the bounding
  // box and move the north and south anchors off the vertical link.
  group(name: gname, {
    line((rel: (-b, 0), to: pos), (rel: (b, 0), to: pos))
  })
  content((rel: (b + 0.25, 0), to: pos), anchor: "west", node.label)
}

/// Draw one step or transition centered at `pos`.
/// - name: CeTZ group name. Overrides the node's own `name:`; if both are `none`,
///   the group is called "node".
#let place(pos, node, name: none) = {
  let gname = if name != none { name } else { _name-of(node, "node") }
  if node.kind == "step" { _place-step(pos, node, gname) } else { _place-transition(pos, node, gname) }
}

// --- Sequences and branches --------------------------------------------------

/// Draw nodes from top to bottom and link each one to the next.
/// - origin: center of the first node.
/// - items: array of steps and transitions, in order.
/// - name: node i is named "<name>-<i>" (from 0) unless it has its own `name:`.
/// - pitch: vertical distance between the centers of consecutive nodes.
#let sequence(origin, items, name: "g", pitch: _default-pitch) = {
  import draw: *
  let names = ()
  for (i, node) in items.enumerate() {
    let pos = (rel: (0, -i * pitch), to: origin)
    let gname = _name-of(node, name + "-" + str(i))
    names.push(gname)
    place(pos, node, name: gname)
  }
  for i in range(items.len() - 1) {
    line(names.at(i) + ".south", names.at(i + 1) + ".north")
  }
}

/// Draw parallel branches between a divergence bar and a convergence bar.
///
/// - Sequence selection (divergence en OU): single bars. Each branch starts and
///   ends with a transition. Use `double: false` without `enable` or `sync`.
/// - Simultaneous sequences (divergence en ET): double bars. Each branch starts
///   and ends with a step. Use `double: true`, with the shared transitions above
///   and below the branches in `enable` and `sync`.
///
/// Parameters:
/// - origin: (x, y) center of the first node above the branches. The branches are
///   centered horizontally on x.
/// - branches: array of branches, from left to right. Each branch is an array of
///   nodes.
/// - top / bottom: step above / below the bars, or `none`.
/// - enable / sync: transition just above the divergence bar / just below the
///   convergence bar, or `none`.
/// - double: draw double bars.
/// - dx: horizontal distance between branches.
/// - pitch: vertical distance between node centers within a branch.
/// - gap: vertical distance between a bar and the nodes next to it.
/// - name: prefix of the node names: "<name>-top", "<name>-en", "<name>-sync",
///   "<name>-bot", and "<name>-b<i>-<j>" for node j of branch i (both from 0). A
///   node that has its own `name:` keeps it.
#let divergence(
  origin,
  branches,
  top: none,
  bottom: none,
  enable: none,
  sync: none,
  double: false,
  dx: 4,
  pitch: _default-pitch,
  gap: 1.0,
  name: "d",
) = {
  import draw: *
  let (ox, oy) = origin
  let h = _step-size / 2
  let n = branches.len()
  let top-name = if top != none { _name-of(top, name + "-top") }
  let enable-name = if enable != none { _name-of(enable, name + "-en") }
  let sync-name = if sync != none { _name-of(sync, name + "-sync") }
  let bottom-name = if bottom != none { _name-of(bottom, name + "-bot") }

  // Nodes above the divergence bar.
  let y = oy
  if top != none {
    place((ox, y), top, name: top-name)
    y = y - h - gap
  }
  if enable != none {
    place((ox, y), enable, name: enable-name)
    if top != none { line(top-name + ".south", enable-name + ".north") }
    y = y - gap
  }
  let ydiv = y
  if enable != none {
    line(enable-name + ".south", (ox, ydiv))
  } else if top != none {
    line(top-name + ".south", (ox, ydiv))
  }

  // Branch x positions and the bar half-width.
  let xs = ()
  for i in range(n) { xs.push(ox + (i - (n - 1) / 2) * dx) }
  let bar-half = (n - 1) * dx / 2 + 0.5

  let draw-bar(yy) = {
    if double {
      line((ox - bar-half, yy + 0.07), (ox + bar-half, yy + 0.07))
      line((ox - bar-half, yy - 0.07), (ox + bar-half, yy - 0.07))
    } else {
      line((ox - bar-half, yy), (ox + bar-half, yy))
    }
  }
  draw-bar(ydiv)

  // The branches, all starting at the same height.
  let ybtop = ydiv - gap
  let lasts = ()
  let bottoms = ()
  for (i, br) in branches.enumerate() {
    let x = xs.at(i)
    let bnames = ()
    for (j, node) in br.enumerate() {
      let gname = _name-of(node, name + "-b" + str(i) + "-" + str(j))
      place((x, ybtop - j * pitch), node, name: gname)
      bnames.push(gname)
    }
    for j in range(br.len() - 1) {
      line(bnames.at(j) + ".south", bnames.at(j + 1) + ".north")
    }
    line((x, ydiv), bnames.first() + ".north")
    lasts.push(bnames.last())
    bottoms.push(ybtop - (br.len() - 1) * pitch)
  }

  // Convergence bar, below the longest branch.
  let yconv = calc.min(..bottoms) - gap
  draw-bar(yconv)
  for (i, lname) in lasts.enumerate() {
    line(lname + ".south", (xs.at(i), yconv))
  }

  // Nodes below the convergence bar.
  let y2 = yconv
  if sync != none {
    y2 = y2 - gap
    place((ox, y2), sync, name: sync-name)
    line((ox, yconv), sync-name + ".north")
  }
  if bottom != none {
    y2 = y2 - gap
    place((ox, y2), bottom, name: bottom-name)
    if sync != none {
      line(sync-name + ".south", bottom-name + ".north")
    } else {
      line((ox, yconv), bottom-name + ".north")
    }
  }
}

/// Draw a straight link, without arrowhead, between two anchors or coordinates.
#let link(a, b) = {
  import draw: *
  line(a, b)
}

/// Draw a jump: a link with an arrowhead that leaves `from`, runs vertically at a
/// horizontal distance `dx`, and enters `to`. It is used to skip steps (saut
/// d'étape) or to go back to an earlier one (reprise de séquence).
///
/// - from / to: anchors or coordinates.
/// - dx: horizontal offset of the vertical segment from `from`; negative is left.
/// - label: transition condition, or `none`. It is written to the left of a small
///   bar in the middle of the vertical segment.
/// - mark: CeTZ mark drawn at the end.
/// - enter: how the arrow reaches `to`.
///   - "north": `to` is a north anchor. The arrow comes down onto it from `rise`
///     above. Suits a step that has no link above it.
///   - "west": `to` is a west anchor, or an east anchor if `dx` is positive. The
///     arrow arrives horizontally. Suits a step that already has a link above it,
///     which a "north" arrow would overlap.
/// - rise: height of the last vertical segment when `enter` is "north".
#let jump(from, to, dx: -1.6, label: none, mark: ">", rise: 0.45, enter: "north") = {
  // CeTZ also exports a `mark`, which hides the parameter after the import.
  let end-mark = mark
  import draw: *
  assert(
    enter in ("north", "west"),
    message: "jump: expected `enter` to be \"north\" or \"west\", got " + repr(enter),
  )
  let c1 = (rel: (dx, 0), to: from)
  let arm-end = none
  if enter == "west" {
    arm-end = (c1, "|-", to) // x of c1, y of `to`
    line(from, c1, arm-end, to, mark: (end: end-mark))
  } else {
    let above = (rel: (0, rise), to: to)
    arm-end = (rel: (dx, 0), to: above)
    line(from, c1, arm-end, above, to, mark: (end: end-mark))
  }
  if label != none {
    // Middle of the vertical segment, as a CeTZ interpolated coordinate.
    let mid = (c1, 50%, arm-end)
    line((rel: (-0.18, 0), to: mid), (rel: (0.18, 0), to: mid))
    content((rel: (-0.28, 0), to: mid), anchor: "east", label)
  }
}

// --- Actions -----------------------------------------------------------------

/// Draw several continuous actions in a row of boxes to the right of a step.
/// - step-name: name of the step, already drawn.
/// - orders: array of content, one box each. A box is as wide as its content.
/// - lead: length of the link between the step and the first box.
/// - pad: padding between the content and the box border.
/// - name: box i is named "<name>-<i>". `auto` means "<step-name>-act".
#let actions(step-name, orders, lead: 0.9, pad: 0.16, name: auto) = {
  import draw: *
  let base = if name != auto { name } else { step-name + "-act" }
  let start = (rel: (lead, 0), to: step-name + ".east")
  line(step-name + ".east", start)
  for (i, o) in orders.enumerate() {
    let gn = base + "-" + str(i)
    let pos = if i == 0 { start } else { (base + "-" + str(i - 1)) + ".east" }
    content(pos, o, frame: "rect", padding: pad, anchor: "west", name: gn)
  }
}

/// Draw one action, with an optional qualifier, to the right of a step.
/// - step-name: name of the step, already drawn.
/// - body: the action. The box is as wide as this content.
/// - qual: qualifier shown in a cell on the left ("C", "D", "L", "S", "R", ...), or
///   `none` for a plain continuous action.
/// - above: content written above the box, joined to it by a tick: the condition
///   of a conditional action, or the duration for "D" and "L".
/// - lead: length of the link between the step and the box.
/// - pad: padding between the content and the box border.
/// - qual-w: width of the qualifier cell.
/// - name: name of the box. `auto` means "<step-name>-act".
#let action(step-name, body, qual: none, above: none, lead: 0.9, pad: 0.16, qual-w: 0.5, name: auto) = {
  import draw: *
  let base = if name != auto { name } else { step-name + "-act" }
  let start = (rel: (lead, 0), to: step-name + ".east")
  line(step-name + ".east", start)
  // Leave room for the qualifier cell on the left of the box.
  let bx = if qual != none { (rel: (qual-w, 0), to: start) } else { start }
  content(bx, body, frame: "rect", padding: pad, anchor: "west", name: base)
  if qual != none {
    rect((rel: (-qual-w, 0), to: base + ".north-west"), base + ".south-west")
    content((rel: (-qual-w / 2, 0), to: base + ".west"), text(weight: "bold", qual))
  }
  if above != none {
    let topx = if qual != none {
      (rel: (-qual-w / 2, 0), to: base + ".north-west")
    } else {
      (rel: (0.3, 0), to: base + ".north-west")
    }
    line(topx, (rel: (0, 0.4), to: topx))
    content((rel: (0, 0.55), to: topx), anchor: "south", above)
  }
}
