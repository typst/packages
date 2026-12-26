#import "design.typ": zero
#import "ast.typ": sequence-func, space-func, styled-func, stateful-funcs, inline-wrappers
#import "table-floor.typ": safe-measure
// Flatten inline content into spaces, styled text pieces, and atomic inline items.
#let inline-tokens(node, wrap: x => x) = if node == none or node == [] {
  ()
} else if type(node) == str {
  let parts = node.split(regex("\\s+"))
  let out = ()
  for (i, part) in parts.enumerate() {
    if i > 0 { out.push((space: true)) }
    if part != "" { out.push((space: false, content: wrap(part), text: part, wrap: wrap)) }
  }
  out
} else if node.func() in stateful-funcs {
  ()
} else if node.func() in (space-func, linebreak, parbreak) {
  ((space: true),)
} else if node.func() == text and node.has("text") {
  inline-tokens(node.text, wrap: wrap)
} else if node.func() in inline-wrappers {
  let fn = node.func()
  let fields = node.fields()
  let inner = fields.remove("body")
  let _ = fields.remove("label", default: none)
  inline-tokens(inner, wrap: x => wrap(fn(..fields, x)))
} else if node.func() == link {
  let dest = node.dest
  inline-tokens(node.body, wrap: x => wrap(link(dest, x)))
} else if node.func() == raw and not node.at("block", default: false) {
  let fields = node.fields()
  let source = fields.remove("text")
  let _ = fields.remove("label", default: none)
  inline-tokens(source, wrap: x => wrap(raw(..fields, x)))
} else if node.func() == sequence-func {
  node.children.map(child => inline-tokens(child, wrap: wrap)).flatten()
} else {
  ((space: false, content: wrap(node), text: none, wrap: wrap),)
}
// Group non-space tokens into whitespace-separated words, preserving formatting.
#let word-groups(node) = {
  let groups = ()
  let current = ()
  for token in inline-tokens(node) {
    if token.space {
      if current.len() > 0 { groups.push(current); current = () }
    } else {
      current.push(token)
    }
  }
  if current.len() > 0 { groups.push(current) }
  groups
}
#let render-group(group) = group.map(token => token.content).join()
#let render-groups(groups) = groups.map(render-group).join([ ])
// Tag probe strings measured inside `show text` so they bypass recursion without
// leaving any internal label in the rendered document.
#let probe-text(s) = [#text(s)<monash-soft-broken>]
#let wrapped-lines(s, budget) = {
  let one = safe-measure(probe-text("A")).height
  let step = safe-measure([#probe-text("A")\ #probe-text("A")]).height - one
  let h = safe-measure(probe-text(s), width: budget).height
  if step <= zero { 1 } else { 1 + calc.round((h - one) / step) }
}
// Break only indivisible runs wider than `budget`, keeping native CJK breaks intact.
#let fix-segment(seg, budget) = {
  let sw = safe-measure(probe-text(seg)).width
  if budget <= zero or sw <= budget { return seg }
  let lines = wrapped-lines(seg, budget)
  if lines <= 1 { return seg.clusters().join("\u{200b}") }
  if lines >= calc.ceil(sw / budget) { return seg }
  let cs = seg.clusters()
  if cs.len() <= 2 { return cs.join("\u{200b}") }
  let mid = calc.quo(cs.len(), 2)
  fix-segment(cs.slice(0, mid).join(), budget) + fix-segment(cs.slice(mid).join(), budget)
}
// Insert soft break opportunities into one overflowing token, preserving hyphen/slash
// breaks when they suffice and falling back to cluster breaks otherwise.
#let break-long-str(s, budget) = {
  let w = safe-measure(probe-text(s)).width
  if budget <= zero or w <= budget { return s }
  let segs = s.matches(regex("[^-/]+[-/]?|[-/]")).map(m => m.text)
  let out = segs.map(seg => fix-segment(seg, budget)).join(default: "")
  if wrapped-lines(out, budget) < calc.ceil(w / budget) {
    s.clusters().join("\u{200b}")
  } else { out }
}
#let split-run-str(s, wrap, factor) = {
  if s.trim() == "" { return ((sep: true),) }
  let out = ()
  if s.starts-with(regex("[ \t\r\n]")) { out.push((sep: true)) }
  for (i, m) in s.matches(regex("[^ \t\r\n]+")).enumerate() {
    if i > 0 { out.push((sep: true)) }
    out.push((sep: false, item: wrap(m.text), factor: factor))
  }
  if s.ends-with(regex("[ \t\r\n]")) { out.push((sep: true)) }
  out
}
#let flat-run-items(node, wrap: x => x, factor: 1.0) = if node == none or node == [] {
  ()
} else if type(node) == str {
  split-run-str(node, wrap, factor)
} else if node.func() in stateful-funcs or node.func() in (space-func, linebreak, parbreak, h, v) {
  ((sep: true),)
} else if node.func() == text and node.has("text") {
  split-run-str(node.text, wrap, factor)
} else if node.func() == styled-func {
  let st = node.func()
  let probe = probe-text("W")
  let ws = safe-measure(st(probe, node.styles)).width
  let wp = safe-measure(probe).width
  let scale = if ws <= zero or wp <= zero { 0.0 } else { ws / wp }
  if scale <= 0 { () } else { flat-run-items(node.child, wrap: wrap, factor: factor * scale) }
} else if node.func() in inline-wrappers {
  let fn = node.func()
  let fields = node.fields()
  let inner = fields.remove("body")
  let _ = fields.remove("label", default: none)
  flat-run-items(inner, wrap: x => wrap(fn(..fields, x)), factor: factor)
} else if node.func() == link {
  flat-run-items(node.body, wrap: wrap, factor: factor)
} else if node.func() == raw and not node.at("block", default: false) {
  let fields = node.fields()
  let source = fields.remove("text")
  let _ = fields.remove("label", default: none)
  split-run-str(source, x => wrap(raw(..fields, x)), factor)
} else if node.func() == sequence-func {
  node.children.map(c => flat-run-items(c, wrap: wrap, factor: factor)).flatten()
} else { ((sep: true),) }
// True if adjacent styled or inline fragments form one unbreakable run wider than `budget`.
#let has-joined-overflow(node, budget) = {
  if budget <= zero or node == none or node == [] { return false }
  let (count, width) = (0, zero)
  for entry in flat-run-items(node) {
    if entry.sep {
      if count >= 2 and width > budget { return true }
      (count, width) = (0, zero)
    } else {
      count += 1
      width += safe-measure(entry.item).width * entry.factor
    }
  }
  count >= 2 and width > budget
}
// Measure each text node in its actual styled font and slice only overflowing tokens,
// leaving surrounding multi-word text contiguous so user show rules keep matching.
#let soft-break-text(it, budget, join-break: false) = {
  let s = it.text
  if budget <= zero or s.contains("\u{200b}") { return it }
  let lead = join-break and s != "" and not s.starts-with(regex("[ \t\r\n]"))
  if safe-measure(probe-text(s)).width <= budget {
    return if lead { "\u{200b}" + s } else { it }
  }
  let out = ()
  let cursor = 0
  let changed = false
  for m in s.matches(regex("[^ \t\r\n]+")) {
    if safe-measure(probe-text(m.text)).width > budget {
      let rep = break-long-str(m.text, budget)
      if rep != m.text {
        if m.start > cursor { out.push(s.slice(cursor, m.start)) }
        out.push(rep)
        cursor = m.end
        changed = true
      }
    }
  }
  if not changed {
    if lead { "\u{200b}" + s } else { it }
  } else {
    if cursor < s.len() { out.push(s.slice(cursor)) }
    let res = out.join()
    if lead { "\u{200b}" + res } else { res }
  }
}
