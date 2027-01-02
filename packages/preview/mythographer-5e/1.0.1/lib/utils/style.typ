// 2014 / 2024 styles: how the configs given to `dnd-template` become the
// config that components read.
//
// The looks live in the edition presets (lib/styles/). The dicts a user
// passes are overrides: the top-level `style` picks the document's edition,
// each theme group's `style` (`auto`: the document's) picks the preset that
// group starts from, and the user's values are merged over it. So switching a
// group's style swaps its whole look, and an override applies to either one.
#import "../config.typ": default-config-14, default-config-24, ungrouped
#import "../styles/presets.typ": group-preset, group-styles, preset, styles
#import "utils.typ": add-dicts

#let missing = <mythographer-missing>

#let check(style, where) = {
  // a group's own styles: `theme.monster` / `monster` can be "2014-modern"
  let extra = group-styles.at(where.split(".").last(), default: ())
  assert(
    style == auto or style in styles or style in extra,
    message: where + ": style must be " + (styles.map(str) + extra.map(repr)).join(", ") + " or auto, got " + repr(style),
  )
  style
}

/// The entries of `d` that differ from `base`, recursively.
#let strip(d, base) = {
  let out = (:)
  for (k, v) in d {
    let bv = if type(base) == dictionary { base.at(k, default: missing) } else { missing }
    if v == bv { continue }
    if type(v) == dictionary and type(bv) == dictionary {
      let sub = strip(v, bv)
      if sub.len() > 0 { out.insert(k, sub) }
    } else {
      out.insert(k, v)
    }
  }
  out
}

/// Number of leaf values in a nested dictionary.
#let leaves(d) = d.values().map(v => if type(v) == dictionary { leaves(v) } else { 1 }).sum(default: 0)

/// The overrides of one config dict. The `style` keys are kept when set
/// (not `auto`).
///
/// A full copy of a default config (it has all of its top-level keys), as
/// `merge-dicts(default-config-14, (..))` or `easy-colors` make, keeps only
/// what differs from the default it was made from (the closer of the two):
/// its copied values must not pin that edition's look when a group, or the
/// document, switches style. Any other dict is taken as written.
#let overrides-of(d) = {
  if d == default-config-14 or d == default-config-24 { return (style: d.style) }
  let out = if default-config-14.keys().all(k => k in d) {
    let a = strip(d, default-config-14)
    let b = strip(d, default-config-24)
    if leaves(b) < leaves(a) { b } else { a }
  } else { d }
  let s = check(d.at("style", default: auto), "config")
  if s != auto { out.insert("style", s) } else if "style" in out { let _ = out.remove("style") }
  let theme = d.at("theme", default: (:))
  if type(theme) == dictionary {
    for (k, g) in theme {
      if type(g) != dictionary or k in ungrouped { continue }
      let s = check(g.at("style", default: auto), "theme." + k)
      let t = out.at("theme", default: (:))
      let og = t.at(k, default: (:))
      if s == auto {
        if "style" in og { let _ = og.remove("style"); t.insert(k, og); out.insert("theme", t) }
        continue
      }
      t.insert(k, og + (style: s))
      out.insert("theme", t)
    }
  }
  out
}

/// The config that components read, from the dicts given to `dnd-template`
/// (merged left to right). Every theme group has its resolved `style`.
#let resolve(..dicts) = {
  let overrides = dicts.pos().map(overrides-of).fold((:), add-dicts)
  let doc-style = overrides.at("style", default: 2024)
  let base = if doc-style == 2024 { default-config-24 } else { default-config-14 }
  let self = add-dicts(base, overrides)
  self.style = doc-style
  let user-theme = overrides.at("theme", default: (:))
  for (k, g) in self.theme {
    if type(g) != dictionary or k in ungrouped { continue }
    let user = user-theme.at(k, default: (:))
    let s = user.at("style", default: auto)
    let s = if s == auto { doc-style } else { s }
    let group = if s == doc-style { g } else { add-dicts(group-preset(s, k), user) }
    group.style = s
    self.theme.insert(k, group)
  }
  self
}

/// The config of `dnd-template` without arguments: 2024.
#let default-resolved = resolve()

/// A theme group of the resolved config `self` in another style, keeping the
/// user's overrides: for a component's per-call `style:` argument. `config`
/// is the call's `config:`, merged last; its `style` key is used when `style`
/// is `auto`.
#let group(self, name, style: auto, config: (:)) = {
  let g = self.theme.at(name)
  let style = if style != auto { style } else { config.at("style", default: auto) }
  let _ = check(style, name)
  if style == auto { style = g.style }
  let out = if style == g.style {
    if config == (:) { return g }
    add-dicts(g, config)
  } else {
    let user = strip(g, group-preset(g.style, name))
    add-dicts(add-dicts(group-preset(style, name), user), config)
  }
  out.style = style
  out
}
