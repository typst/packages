#import "ast.typ": *
#import "live-context.typ": safe-live-context
#let math-body-funcs = (
  math.lr, math.underline, math.overline, math.cancel,
  math.limits, math.scripts, math.mid, math.stretch,
)
#let math-annot-funcs = (
  math.underbrace, math.overbrace, math.underbracket, math.overbracket,
  math.underparen, math.overparen, math.undershell, math.overshell,
)
#let take-slot(slots, idx) = {
  let val = slots.at(idx, default: none)
  (if val != none { val } else { [] }, idx + 1)
}
#let map-seq(items, fn, slots, idx) = {
  let out = ()
  for item in items {
    let (clean, next) = fn(item, slots, idx)
    out.push(clean)
    idx = next
  }
  (out, idx)
}
#let sanitize-leaf(node) = if node.func() in safe-leaves {
  if not node.has("label") {
    node
  } else if node.func() == h {
    h(node.amount)
  } else if node.func() == smartquote {
    smartquote(double: node.at("double", default: true))
  } else { node.func()() }
} else if node.func() == text {
  if node.has("text") { text(node.text) } else { [] }
} else if node.func() == symbol-func {
  if node.has("label") and node.has("text") { text(node.text) } else { node }
} else if node.func() == raw {
  let fields = node.fields()
  let source = fields.remove("text")
  let _ = fields.remove("label", default: none)
  raw(..fields, source)
} else if node.func() == metadata {
  if node.has("label") { [] } else { node }
} else { none }
// Recursively strip footnotes, labels, context closures, and counter/state updates
// inside math ASTs while preserving mathematical structure and labeled leaves.
#let sanitize-math(node, slots, idx, keep-ctx: false) = {
  let rec(n, s, i) = sanitize-math(n, s, i, keep-ctx: keep-ctx)
  if type(node) != content or node == [] {
    (node, idx)
  } else if node.func() in stateful-funcs {
    ([], idx)
  } else if node.func() == context-func {
    if keep-ctx { (safe-live-context(node), idx) } else { take-slot(slots, idx) }
  } else if node.func() == sequence-func {
    let (items, next) = map-seq(node.children, rec, slots, idx)
    (items.join(), next)
  } else if node.func() == styled-func {
    if node.has("label") or has-unsafe(node.child) {
      rec(node.child, slots, idx)
    } else { (node, idx) }
  } else if not has-unsafe(node) {
    (node, idx)
  } else if sanitize-leaf(node) != none {
    (sanitize-leaf(node), idx)
  } else if node.func() == math.root {
    let index = node.at("index", default: none)
    let (c-idx, i1) = if index != none { rec(index, slots, idx) } else { (none, idx) }
    let (c-rad, i2) = rec(node.radicand, slots, i1)
    (math.root(c-idx, c-rad), i2)
  } else if node.func() == math.frac {
    let (c-num, i1) = rec(node.num, slots, idx)
    let (c-den, i2) = rec(node.denom, slots, i1)
    (math.frac(c-num, c-den), i2)
  } else if node.func() == math.binom {
    let (c-up, i1) = rec(node.upper, slots, idx)
    let (c-lo, i2) = map-seq(node.lower, rec, slots, i1)
    (math.binom(c-up, ..c-lo), i2)
  } else if node.func() == math.attach {
    let fields = node.fields()
    let (base, cur) = rec(fields.remove("base"), slots, idx)
    let _ = fields.remove("label", default: none)
    let clean = (:)
    for (k, v) in fields {
      let (cv, next) = rec(v, slots, cur)
      clean.insert(k, cv)
      cur = next
    }
    (math.attach(base, ..clean), cur)
  } else if node.func() == math.accent {
    let fields = node.fields()
    let (base, next) = rec(fields.remove("base"), slots, idx)
    let acc = fields.remove("accent")
    let _ = fields.remove("label", default: none)
    (math.accent(base, acc, ..fields), next)
  } else if node.func() in math-body-funcs {
    let fn = node.func()
    let fields = node.fields()
    let (inner, next) = rec(fields.remove("body"), slots, idx)
    let _ = fields.remove("label", default: none)
    (fn(..fields, inner), next)
  } else if node.func() in math-annot-funcs {
    let fn = node.func()
    let (body, i1) = rec(node.body, slots, idx)
    let annot = node.at("annotation", default: none)
    let (c-ann, i2) = if annot != none { rec(annot, slots, i1) } else { (none, i1) }
    (fn(body, c-ann), i2)
  } else if node.func() in (math.vec, math.cases) {
    let fn = node.func()
    let fields = node.fields()
    let (items, next) = map-seq(fields.remove("children"), rec, slots, idx)
    let _ = fields.remove("label", default: none)
    (fn(..fields, ..items), next)
  } else if node.func() == math.mat {
    let fields = node.fields()
    let rows = fields.remove("rows")
    let _ = fields.remove("label", default: none)
    let (clean-rows, cur) = ((), idx)
    for row in rows {
      let (items, next) = map-seq(row, rec, slots, cur)
      clean-rows.push(items)
      cur = next
    }
    (math.mat(..fields, ..clean-rows), cur)
  } else if node.func() == math.class {
    let (inner, next) = rec(node.body, slots, idx)
    (math.class(node.class, inner), next)
  } else if node.func() == math.op {
    let fields = node.fields()
    let (inner, next) = rec(fields.remove("text"), slots, idx)
    let _ = fields.remove("label", default: none)
    (math.op(..fields, inner), next)
  } else if node.func() in inline-wrappers {
    let fn = node.func()
    let fields = node.fields()
    let inner = fields.remove("body")
    let _ = fields.remove("label", default: none)
    let (clean, next) = rec(inner, slots, idx)
    (fn(..fields, clean), next)
  } else if node.has("body") {
    rec(node.body, slots, idx)
  } else {
    ([], idx)
  }
}
