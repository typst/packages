// Ladder diagram drawing functions (LD, IEC 61131-3), to be called inside a CeTZ
// `canvas`.
//
// - `contact`, `coil` and `branch` return a dictionary describing an element. They
//   draw nothing.
// - `rung` takes an array of elements, computes their horizontal positions, and
//   draws them with the wires between them. `rails` draws the two power rails.
// - `place` draws one contact or coil at a given position.
// - `block` draws a function block at a given position.
//
// Names starting with an underscore are internal and may change.

#import "@preview/cetz:0.5.3": draw

// Dimensions of the symbols, in canvas units.
#let _contact-h = 0.28 // half the height of the contact bars
#let _contact-w = 0.22 // half the distance between the contact bars
#let _coil-w = 0.42 // half the width of a coil
#let _branch-w = 1.5 // half the width of a parallel group
#let _branch-pitch = 1.9 // vertical distance between parallel branches
#let _label-dy = 0.5 // height of a label above the center of its symbol

// Contact kinds, with the sign drawn between the bars. "nc" has a diagonal line
// instead of a sign.
#let _contact-signs = (
  no: none,
  nc: none,
  rising: sym.arrow.t,
  falling: sym.arrow.b,
  lt: [<],
  gt: [>],
  le: sym.lt.eq,
  ge: sym.gt.eq,
  eq: [=],
  ne: sym.eq.not,
)

// Coil kinds, with the letter drawn between the parentheses.
#let _coil-signs = ("coil": none, "set": [S], "reset": [R])

#let _check-kind(function, kind, signs) = assert(
  kind in signs,
  message: function + ": unknown kind " + repr(kind) + ", expected one of " + signs.keys().join(", "),
)

// --- Elements ----------------------------------------------------------------

/// Describe a contact.
/// - label: operand written above the symbol, or `none`.
/// - kind: "no" (normally open), "nc" (normally closed), "rising" or "falling"
///   (edges), or a comparison: "lt", "gt", "le", "ge", "eq", "ne".
#let contact(label, kind: "no") = {
  _check-kind("contact", kind, _contact-signs)
  (type: "contact", kind: kind, label: label)
}

/// Describe a coil.
/// - label: operand written above the symbol, or `none`.
/// - kind: "coil", "set" or "reset".
#let coil(label, kind: "coil") = {
  _check-kind("coil", kind, _coil-signs)
  (type: "coil", kind: kind, label: label)
}

/// Describe a parallel group (OR).
/// - items: array of contacts and coils, one per branch, from top to bottom. A
///   branch holds a single element, and groups cannot be nested.
#let branch(items) = {
  assert(
    type(items) == array and items.all(it => it.type in ("contact", "coil")),
    message: "branch: expected an array of contacts and coils",
  )
  (type: "branch", items: items)
}

// Distance from the center of an element to the point where the wire stops.
#let _half-width(node) = {
  if node.type == "contact" { _contact-w } else if node.type == "coil" { _coil-w } else { _branch-w }
}

// --- Drawing one symbol ------------------------------------------------------

#let _draw-contact(center, node) = {
  import draw: *
  let g = _contact-w
  let h = _contact-h
  line((rel: (-g, -h), to: center), (rel: (-g, h), to: center))
  line((rel: (g, -h), to: center), (rel: (g, h), to: center))
  if node.kind == "nc" {
    line((rel: (-g, -h), to: center), (rel: (g, h), to: center))
  } else {
    let m = _contact-signs.at(node.kind)
    if m != none { content(center, text(size: 9pt, m)) }
  }
  if node.label != none { content((rel: (0, _label-dy), to: center), anchor: "south", node.label) }
}

#let _draw-coil(center, node) = {
  import draw: *
  content((rel: (-0.26, 0), to: center), text(size: 17pt)[\(])
  content((rel: (0.26, 0), to: center), text(size: 17pt)[\)])
  let m = _coil-signs.at(node.kind)
  if m != none { content(center, m) }
  if node.label != none { content((rel: (0, _label-dy), to: center), anchor: "south", node.label) }
}

/// Draw one contact or coil centered at `center`, without wires.
#let place(center, node) = {
  if node.type == "contact" { _draw-contact(center, node) } else { _draw-coil(center, node) }
}

// --- Function blocks ---------------------------------------------------------

// The heights of `n` pins evenly spread from `top` down to `bot`.
#let _spread(n, top, bot) = {
  if n == 1 { ((top + bot) / 2,) } else { range(n).map(i => top - i * (top - bot) / (n - 1)) }
}

/// Draw a function block (timer, counter, ...): a rectangle with input pins on the
/// left and output pins on the right. A block is drawn on its own: it cannot be an
/// element of a `rung`.
/// - center: center of the rectangle.
/// - title: content shown near the top, such as [TON].
/// - inputs / outputs: arrays of pin labels, from top to bottom.
/// - w / h: width and height of the rectangle.
/// - pin: length of the pins.
/// - name: CeTZ group name of the rectangle.
#let block(center, title, inputs: (), outputs: (), w: 3.4, h: 3.4, pin: 1.0, name: "fb") = {
  import draw: *
  let hw = w / 2
  let hh = h / 2
  group(name: name, {
    rect((rel: (-hw, -hh), to: center), (rel: (hw, hh), to: center))
  })
  content((rel: (0, hh - 0.55), to: center), title)
  let itop = hh - 1.2
  let ibot = -hh + 0.5
  let iy = _spread(inputs.len(), itop, ibot)
  for (i, lbl) in inputs.enumerate() {
    let y = iy.at(i)
    line((rel: (-hw, y), to: center), (rel: (-hw - pin, y), to: center))
    content((rel: (-hw - pin - 0.1, y), to: center), anchor: "east", lbl)
  }
  let oy = _spread(outputs.len(), itop, ibot)
  for (i, lbl) in outputs.enumerate() {
    let y = oy.at(i)
    line((rel: (hw, y), to: center), (rel: (hw + pin, y), to: center))
    content((rel: (hw + pin + 0.1, y), to: center), anchor: "west", lbl)
  }
}

// --- Rails and rungs ---------------------------------------------------------

/// Draw the two power rails, at `x0` and `x1`, from `ytop` down to `ybot`.
#let rails(x0, x1, ytop, ybot) = {
  import draw: *
  line((x0, ytop), (x0, ybot))
  line((x1, ytop), (x1, ybot))
}

/// Draw a rung at height `y`: elements in series (AND), evenly spaced between the
/// rails.
/// - elements: array of contacts, coils and parallel groups, from left to right. The
///   first branch of a group is on the rung and the others are below it.
/// - x0 / x1: positions of the left and right rails.
#let rung(y, elements, x0: 0, x1: 12) = {
  import draw: *
  let n = elements.len()
  let span = x1 - x0
  let xs = ()
  for i in range(n) { xs.push(x0 + (i + 1) * span / (n + 1)) }

  // Wires from the left rail, between the elements, to the right rail.
  let prev = (x0, y)
  for (i, node) in elements.enumerate() {
    let cx = xs.at(i)
    let hw = _half-width(node)
    line(prev, (cx - hw, y))
    prev = (cx + hw, y)
  }
  line(prev, (x1, y))

  for (i, node) in elements.enumerate() {
    let cx = xs.at(i)
    if node.type == "branch" {
      let m = node.items.len()
      // Vertical wires on both sides of the group.
      let ylow = y - (m - 1) * _branch-pitch
      line((cx - _branch-w, y), (cx - _branch-w, ylow))
      line((cx + _branch-w, y), (cx + _branch-w, ylow))
      // Each branch: its element, wired to both sides.
      for (j, it) in node.items.enumerate() {
        let by = y - j * _branch-pitch
        let hw = _half-width(it)
        line((cx - _branch-w, by), (cx - hw, by))
        line((cx + hw, by), (cx + _branch-w, by))
        place((cx, by), it)
      }
    } else {
      place((cx, y), node)
    }
  }
}
