#import "design.typ": monash-black
#let sequence-func = [].func()
#let space-func = [ ].func()
#let symbol-func = [~].func()
#let styled-func = text(fill: monash-black)[].func()
#let context-func = (context []).func()
#let counter-update-func = counter("unofficial-monash-report-probe").step().func()
#let state-update-func = state("unofficial-monash-report-probe", 0).update(0).func()
#let stateful-funcs = (footnote, counter-update-func, state-update-func)
#let inline-wrappers = (
  emph, strong, underline, strike, overline, smallcaps, sub, super, highlight,
)
#let safe-leaves = (space-func, linebreak, parbreak, h, smartquote)
#let walk-any(node, pred) = {
  let val(v) = if type(v) == content {
    walk-any(v, pred)
  } else if type(v) == array { v.any(val) } else { false }
  if type(node) != content or node == [] {
    false
  } else if pred(node) {
    true
  } else if node.func() == sequence-func {
    node.children.any(c => walk-any(c, pred))
  } else if node.func() == styled-func {
    walk-any(node.child, pred)
  } else if node.func() in safe-leaves or node.func() in (text, symbol-func, raw, metadata) {
    false
  } else { node.fields().values().any(val) }
}
#let has-context(node) = walk-any(node, n => n.func() == context-func)
#let has-unsafe(node) = walk-any(
  node,
  n => n.has("label") or n.func() in stateful-funcs or n.func() == context-func,
)
