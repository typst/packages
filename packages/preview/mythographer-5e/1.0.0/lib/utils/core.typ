#import "style.typ": default-resolved

/// Stack of active template configurations. `dnd-template` pushes its merged
/// config when its body starts and pops it when the body ends, so a scoped
/// `#show: dnd-template.with(is-first: false, ...)` only affects its scope.
#let config-stack = state("mythographer-config-stack", ())

/// Runs `body` with `self` as the active configuration.
#let with-config(self, body) = {
  config-stack.update(s => s + (self,))
  body
  config-stack.update(s => s.slice(0, -1))
}

/// The active configuration: the innermost `dnd-template`'s, or
/// the 2014 defaults outside of any template. Requires context.
#let current-config() = {
  let s = config-stack.get()
  if s.len() > 0 { s.last() } else { default-resolved }
}

/// Wraps the body of a component so that it receives the active
/// configuration (`self`) where it is placed. Works at any depth: inside
/// `align`, `box`, `grid`, lists, other components, `context`, etc.
#let fn-wrapper(fn) = context fn(current-config())
