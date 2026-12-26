#import "design.typ": zero
#import "ast.typ": *
#import "live-context.typ": safe-live-context
#import "math-sanitize.typ": take-slot, map-seq, sanitize-leaf, sanitize-math
#let tile-style-wrappers = (emph, strong, smallcaps)
#let trim-pieces(items) = {
  let (a, b) = (0, items.len())
  while a < b and items.at(a) == [ ] { a += 1 }
  while b > a and items.at(b - 1) == [ ] { b -= 1 }
  items.slice(a, b).join()
}
// Reconstruct captured context slots (preserving contextual equations and math structures).
#let read-ctx(key) = {
  let slots = ()
  let (cd, skip) = (0, 0)
  let eq-stack = ()
  for m in query(metadata) {
    if type(m.value) != dictionary { continue }
    let v = m.value
    if v.at("monash-ctx-d", default: none) == key {
      if v.delta > 0 {
        if eq-stack.len() > 0 {
          if cd == eq-stack.last().cd { eq-stack.at(-1).slots.push(()) }
        } else if cd == 0 { slots.push(()) }
      }
      cd += v.delta
    } else if v.at("monash-ctx-skip", default: none) == key {
      skip += v.delta
    } else if v.at("monash-ctx-eq-s", default: none) == key {
      if cd > 0 and skip == 0 and (eq-stack.len() == 0 or cd > eq-stack.last().cd) {
        eq-stack.push((kind: "eq", cd: cd, fields: v.fields, inner: v.inner, slots: ()))
      }
    } else if v.at("monash-ctx-eq-e", default: none) == key {
      if eq-stack.len() > 0 and eq-stack.last().kind == "eq" and eq-stack.last().cd == cd {
        let frame = eq-stack.pop()
        let resolved = frame.slots.map(trim-pieces)
        let body = sanitize-math(frame.inner, resolved, 0).first()
        let piece = math.equation(..frame.fields, body)
        if eq-stack.len() > 0 {
          if cd > eq-stack.last().cd and eq-stack.last().slots.len() > 0 {
            eq-stack.at(-1).slots.at(-1).push(piece)
          }
        } else if slots.len() > 0 { slots.at(-1).push(piece) }
      }
    } else if v.at("monash-ctx-m-s", default: none) == key {
      if cd > 0 and skip == 0 and (eq-stack.len() == 0 or cd > eq-stack.last().cd) {
        eq-stack.push((kind: "math", cd: cd, node: v.node, slots: ()))
      }
    } else if v.at("monash-ctx-m-e", default: none) == key {
      if eq-stack.len() > 0 and eq-stack.last().kind == "math" and eq-stack.last().cd == cd {
        let frame = eq-stack.pop()
        let resolved = frame.slots.map(trim-pieces)
        let piece = sanitize-math(frame.node, resolved, 0).first()
        if eq-stack.len() > 0 {
          if cd > eq-stack.last().cd and eq-stack.last().slots.len() > 0 {
            eq-stack.at(-1).slots.at(-1).push(piece)
          }
        } else if slots.len() > 0 { slots.at(-1).push(piece) }
      }
    } else if v.at("monash-ctx", default: none) == key and cd > 0 and skip == 0 {
      if eq-stack.len() > 0 {
        if cd > eq-stack.last().cd and eq-stack.last().slots.len() > 0 {
          eq-stack.at(-1).slots.at(-1).push(v.piece)
        }
      } else if slots.len() > 0 { slots.at(-1).push(v.piece) }
    }
  }
  slots.map(trim-pieces)
}
#let sanitize-node(node, slots, idx, keep-ctx, wrap: x => x) = {
  if type(node) != content or node == [] {
    (node, idx)
  } else if node.func() in stateful-funcs {
    ([], idx)
  } else if node.func() == context-func {
    if keep-ctx { (safe-live-context(node, wrap: wrap), idx) } else { take-slot(slots, idx) }
  } else if node.func() == sequence-func {
    let step(n, s, i) = sanitize-node(n, s, i, keep-ctx, wrap: wrap)
    let (items, next) = map-seq(node.children, step, slots, idx)
    (items.join(), next)
  } else if node.func() == styled-func {
    if node.has("label") or has-unsafe(node.child) {
      sanitize-node(node.child, slots, idx, keep-ctx, wrap: wrap)
    } else { (node, idx) }
  } else if sanitize-leaf(node) != none {
    (sanitize-leaf(node), idx)
  } else if node.func() in (ref, cite) {
    if not node.has("label") and not has-unsafe(node) {
      (node, idx)
    } else {
      let fields = node.fields()
      let primary = fields.remove(if node.func() == ref { "target" } else { "key" })
      let _ = fields.remove("label", default: none)
      let cur = idx
      if "supplement" in fields and type(fields.supplement) == content {
        let (clean, next) = sanitize-node(fields.supplement, slots, cur, keep-ctx, wrap: wrap)
        fields.supplement = clean
        cur = next
      }
      ((node.func())(primary, ..fields), cur)
    }
  } else if node.func() in inline-wrappers {
    let fn = node.func()
    let fields = node.fields()
    let inner = fields.remove("body")
    let _ = fields.remove("label", default: none)
    let inner-wrap = if fn in tile-style-wrappers {
      x => wrap(fn(..fields, x))
    } else if fn in (sub, super) {
      let sfields = fields
      sfields.baseline = zero
      x => wrap(fn(..sfields, x))
    } else { wrap }
    let (clean, next) = sanitize-node(inner, slots, idx, keep-ctx, wrap: inner-wrap)
    (fn(..fields, clean), next)
  } else if node.func() == link {
    let (clean, next) = sanitize-node(node.body, slots, idx, keep-ctx, wrap: wrap)
    (link(node.dest, clean), next)
  } else if node.func() == math.equation {
    let is-block = node.at("block", default: false)
    if not has-unsafe(node) and not is-block {
      (node, idx)
    } else {
      let fields = node.fields()
      let inner = fields.remove("body")
      let _ = fields.remove("label", default: none)
      fields.block = false
      fields.numbering = none
      let (clean, next) = sanitize-math(inner, slots, idx, keep-ctx: keep-ctx)
      (math.equation(..fields, clean), next)
    }
  } else if node.func() == box {
    let inner = node.at("body", default: none)
    if not has-unsafe(node) {
      (node, idx)
    } else {
      let fields = node.fields()
      let _ = fields.remove("body", default: none)
      let _ = fields.remove("label", default: none)
      let (clean, next) = sanitize-node(inner, slots, idx, keep-ctx, wrap: wrap)
      (box(..fields, clean), next)
    }
  } else if node.has("body") {
    sanitize-node(node.body, slots, idx, keep-ctx, wrap: wrap)
  } else {
    ([], idx)
  }
}
// Strip footnotes, labels, context closures, and state updates before measuring
// or rendering headings and metadata in running heads and contents entries.
#let sanitize-head(node, hloc: none, keep-context: false) = {
  let slots = if not keep-context and hloc != none and has-context(node) {
    read-ctx(hloc)
  } else { () }
  sanitize-node(node, slots, 0, keep-context).first()
}
#let mark-one(key, c) = {
  show context-func: inner => if inner.has("label") and inner.label == <monash-internal-ctx> {
    inner
  } else {
    metadata((monash-ctx-d: key, delta: 1))
    inner
    metadata((monash-ctx-d: key, delta: -1))
  }
  c
}
#let mark-contexts(key, node) = if not has-context(node) {
  node
} else if node.func() == context-func {
  mark-one(key, node)
} else if node.func() == sequence-func {
  node.children.map(c => mark-contexts(key, c)).join()
} else if node.func() in inline-wrappers and not node.has("label") {
  let fn = node.func()
  let fields = node.fields()
  let inner = fields.remove("body")
  fn(..fields, mark-contexts(key, inner))
} else if node.func() == link and not node.has("label") {
  link(node.dest, mark-contexts(key, node.body))
} else if node.func() in (ref, cite) and not node.has("label") {
  let fields = node.fields()
  let primary = fields.remove(if node.func() == ref { "target" } else { "key" })
  if "supplement" in fields and type(fields.supplement) == content {
    fields.supplement = mark-contexts(key, fields.supplement)
  }
  (node.func())(primary, ..fields)
} else {
  mark-one(key, node)
}
// Capture evaluated visible content (text, maths, quotes) of context blocks once at
// their real site, skipping footnotes and internal ref contexts while keeping labels.
#let capture-contexts(key, node) = {
  let cap-math(m) = {
    metadata((monash-ctx-m-s: key, node: m))
    m
    metadata((monash-ctx-m-e: key))
  }
  show footnote: fn => {
    metadata((monash-ctx-skip: key, delta: 1))
    fn
    metadata((monash-ctx-skip: key, delta: -1))
  }
  show math.equation: eq => {
    let fields = eq.fields()
    let inner = fields.remove("body")
    let _ = fields.remove("label", default: none)
    fields.block = false
    fields.numbering = none
    metadata((monash-ctx-eq-s: key, fields: fields, inner: inner))
    eq
    metadata((monash-ctx-eq-e: key))
  }
  show math.frac: cap-math
  show math.root: cap-math
  show math.binom: cap-math
  show math.attach: cap-math
  show math.accent: cap-math
  show math.vec: cap-math
  show math.mat: cap-math
  show math.cases: cap-math
  show math.lr: cap-math
  show math.underline: cap-math
  show math.overline: cap-math
  show math.cancel: cap-math
  show math.underbrace: cap-math
  show math.overbrace: cap-math
  show math.underbracket: cap-math
  show math.overbracket: cap-math
  show math.underparen: cap-math
  show math.overparen: cap-math
  show math.undershell: cap-math
  show math.overshell: cap-math
  show math.limits: cap-math
  show math.scripts: cap-math
  show math.mid: cap-math
  show math.stretch: cap-math
  show math.op: cap-math
  show math.class: cap-math
  show smartquote: q => {
    metadata((monash-ctx: key, piece: smartquote(double: q.at("double", default: true))))
    q
  }
  show symbol-func: sym => {
    metadata((monash-ctx: key, piece: if sym.has("text") { text(sym.text) } else { sym }))
    sym
  }
  show text: t => {
    metadata((monash-ctx: key, piece: text(t.text)))
    t
  }
  show space-func: s => {
    metadata((monash-ctx: key, piece: [ ]))
    s
  }
  mark-contexts(key, node)
}
