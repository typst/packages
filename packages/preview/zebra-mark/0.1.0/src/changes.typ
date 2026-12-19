// Revision (track-changes) primitives: add, del, replace, hl.
// Live prose stays outside `context` so PDF bookmarks and line wrapping remain intact.

#import "state.typ": default-types
#import "core.typ": (
  _lbl-ctx,
  _lbl-tail-open,
  _lbl-tail-close,
  is-empty,
  get-config,
  is-rtl-context,
  resolve-i18n,
  normalize-list,
  resolve-type-style,
  passes-filter,
  is-visible-in-mode,
  compute-item-number,
  compute-tail-number,
  render-inline-badge,
  emit-mark-meta,
  wrap-mark,
  split-leading-space,
  is-block-leading,
  inject-inline-meta,
  wrap-live-span,
)

#let _render-change-note-tail(
  kind,
  by-list,
  tag-list,
  note-body,
  color,
  dict,
  show-num,
  num,
  leading-gap: true,
) = {
  if is-empty(note-body) { return none }
  let badge = render-inline-badge(
    kind,
    num,
    by-list,
    tag-list,
    color,
    dict,
    show-num: show-num,
  )
  let gap = if leading-gap { h(0.18em) } else { none }
  let note-size = calc.min(text.size, 10.5pt)
  [#gap#text(fill: color, weight: "regular", style: "normal", size: note-size)[[#badge #note-body]]]
}

// Deferred draft-mode note tail for split primitives (`add`, `replace`, `hl`).
// Uses balanced tail markers via `compute-tail-number` so nested edits keep exact indices.
#let _make-tail-ctx(kind, by-list, tag-list, note-body, color-override: auto) = {
  if is-empty(note-body) { return none }
  [#context {
    let cfg = get-config()
    if cfg.mode != "draft" { return none }
    if not passes-filter(cfg, kind, by-list, tag-list) { return none }
    let style = resolve-type-style(cfg, kind)
    let color = if color-override != auto { color-override } else { style.color }
    let dict = resolve-i18n(cfg)
    let num = if cfg.numbering { compute-tail-number(kind, here()) } else { none }
    let rendered = _render-change-note-tail(
      kind,
      by-list,
      tag-list,
      note-body,
      color,
      dict,
      cfg.numbering,
      num,
    )
    [#rendered#metadata(kind)#_lbl-tail-close]
  }#_lbl-ctx]
}

/// Mark newly added content.
/// - `draft` / `diff` / `revised`: colored text (blue by default)
/// - `final`: plain text
#let add(by: none, tag: none, note: none, body) = {
  let eff-note = if is-empty(note) { none } else { note }
  let by-list = normalize-list(by)
  let tag-list = normalize-list(tag)
  let (lead, rest) = split-leading-space(body)

  let meta-ctx = [#context {
    let cfg = get-config()
    let style = resolve-type-style(cfg, "add")
    let visible = (
      is-visible-in-mode(cfg.mode, "change", "add")
        and passes-filter(cfg, "add", by-list, tag-list)
    )
    let margin-vis = if cfg.mode == "revised" {
      visible and tag-list.len() > 0
    } else {
      visible
    }
    let meta = emit-mark-meta(
      kind: "add",
      category: "change",
      visible: visible,
      margin-visible: margin-vis,
      by: by-list,
      tags: tag-list,
      body: body,
      note: eff-note,
      color: style.color,
      symbol: style.symbol,
    )
    if cfg.mode == "draft" and visible and eff-note != none {
      [#meta#metadata("add")#_lbl-tail-open]
    } else {
      meta
    }
  }#_lbl-ctx]

  let blk-lead = is-block-leading(rest)
  let anchored = if blk-lead { rest } else { inject-inline-meta(meta-ctx, rest) }
  let pre-meta = if blk-lead { meta-ctx } else { none }
  let live = wrap-live-span(
    (style: "text", kind: "add", category: "change", by: by-list, tags: tag-list),
    anchored,
    text(fill: default-types.add.color)[#anchored],
  )
  let tail-ctx = _make-tail-ctx("add", by-list, tag-list, eff-note)
  wrap-mark([#lead#pre-meta#live#tail-ctx])
}

/// Mark deleted content.
/// - `draft` / `diff`: red strikethrough (or red left-bordered block when `block: true`)
/// - `revised` / `final`: omitted with zero layout impact
#let del(by: none, tag: none, note: none, block: false, old) = {
  let eff-note = if is-empty(note) { none } else { note }
  let by-list = normalize-list(by)
  let tag-list = normalize-list(tag)

  let ctx = [#context {
    let cfg = get-config()
    let style = resolve-type-style(cfg, "del")
    let visible = (
      is-visible-in-mode(cfg.mode, "change", "del")
        and passes-filter(cfg, "del", by-list, tag-list)
    )
    let meta = emit-mark-meta(
      kind: "del",
      category: "change",
      visible: visible,
      margin-visible: visible,
      by: by-list,
      tags: tag-list,
      old: old,
      note: eff-note,
      color: style.color,
      del-color: style.color,
      symbol: style.symbol,
      is-block: block,
    )
    if not visible { return meta }

    let tail = if cfg.mode == "draft" and eff-note != none {
      let dict = resolve-i18n(cfg)
      let num = if cfg.numbering { compute-item-number("del", here()) } else { none }
      _render-change-note-tail(
        "del",
        by-list,
        tag-list,
        eff-note,
        style.color,
        dict,
        cfg.numbering,
        num,
        leading-gap: not block,
      )
    } else {
      none
    }

    if block {
      let rtl-mode = is-rtl-context()
      std.block(
        width: 100%,
        inset: if rtl-mode { (right: 0.75em, left: 0.5em, y: 0.45em) } else { (left: 0.75em, right: 0.5em, y: 0.45em) },
        outset: 0pt,
        stroke: if rtl-mode { (right: 2pt + style.color, rest: none) } else { (left: 2pt + style.color, rest: none) },
        fill: style.color.lighten(95%),
        radius: if rtl-mode { (left: 3pt, rest: 0pt) } else { (right: 3pt, rest: 0pt) },
        {
          set par(first-line-indent: 0pt, justify: false)
          set std.block(stroke: none, inset: 0pt, outset: 0pt, fill: none, radius: 0pt)
          place(top + left, dy: 0.5em, meta)
          text(fill: style.color.darken(8%))[#old]
          if tail != none {
            std.block(above: 0.35em, below: 0pt, breakable: false, tail)
          }
        },
      )
    } else {
      let (lead-old, rest-old) = split-leading-space(old)
      [#lead-old#strike(stroke: 0.75pt + style.color, text(fill: style.color)[#inject-inline-meta(meta, rest-old)])#tail]
    }
  }#_lbl-ctx]

  wrap-mark(ctx)
}

/// Replace old content with new content.
/// - `draft` / `diff`: red strikethrough `old` followed by blue `new`
/// - `revised`: hides `old`, highlights `new` in blue (identical layout to `final`)
/// - `final`: plain `new` only
#let replace(by: none, tag: none, note: none, old, new) = {
  let eff-note = if is-empty(note) { none } else { note }
  let by-list = normalize-list(by)
  let tag-list = normalize-list(tag)
  let (lead-old, rest-old) = split-leading-space(old)
  let (lead-new, rest-new) = split-leading-space(new)

  let make-meta(cfg) = {
    let style = resolve-type-style(cfg, "replace")
    let visible = (
      is-visible-in-mode(cfg.mode, "change", "replace")
        and passes-filter(cfg, "replace", by-list, tag-list)
    )
    let margin-vis = if cfg.mode == "revised" {
      visible and tag-list.len() > 0
    } else {
      visible
    }
    let meta = emit-mark-meta(
      kind: "replace",
      category: "change",
      visible: visible,
      margin-visible: margin-vis,
      by: by-list,
      tags: tag-list,
      old: old,
      body: new,
      note: eff-note,
      color: style.color,
      del-color: style.del-color,
      symbol: style.symbol,
    )
    let open-ev = if cfg.mode == "draft" and visible and eff-note != none {
      [#metadata("replace")#_lbl-tail-open]
    } else {
      none
    }
    (style: style, visible: visible, payload: [#meta#open-ev])
  }

  // Emit `meta` inside struck `old` when `old` is visible, otherwise inside `live-new`
  // right after `new`'s first inline token.
  let has-old = not is-empty(rest-old)
  let head-ctx = [#context {
    let cfg = get-config()
    let r = make-meta(cfg)
    if r.visible and cfg.mode in ("draft", "diff") and has-old {
      let gap = if not is-empty(rest-new) and lead-new == none and not is-block-leading(rest-new) {
        h(0.2em)
      } else {
        none
      }
      [#lead-old#strike(stroke: 0.75pt + r.style.del-color, text(fill: r.style.del-color)[#inject-inline-meta(r.payload, rest-old)])#gap]
    } else {
      none
    }
  }#_lbl-ctx]

  let new-meta-ctx = [#context {
    let cfg = get-config()
    let r = make-meta(cfg)
    if r.visible and cfg.mode in ("draft", "diff") and has-old {
      none
    } else {
      r.payload
    }
  }#_lbl-ctx]

  let blk-lead = is-block-leading(rest-new)
  let anchored-new = if blk-lead { rest-new } else { inject-inline-meta(new-meta-ctx, rest-new) }
  let pre-new-meta = if blk-lead { new-meta-ctx } else { none }
  let live-new = wrap-live-span(
    (style: "text", kind: "replace", category: "change", by: by-list, tags: tag-list),
    anchored-new,
    text(fill: default-types.replace.color)[#anchored-new],
  )
  let tail-ctx = _make-tail-ctx("replace", by-list, tag-list, eff-note)
  wrap-mark([#head-ctx#lead-new#pre-new-meta#live-new#tail-ctx])
}

/// Highlight a span of text.
/// - `draft` / `diff` / `revised`: highlighted background
/// - `final`: plain text
#let hl(by: none, tag: none, note: none, color: auto, body) = {
  let eff-note = if is-empty(note) { none } else { note }
  let by-list = normalize-list(by)
  let tag-list = normalize-list(tag)
  let (lead, rest) = split-leading-space(body)
  let default-fill = if color == auto { default-types.hl.fill } else { color }

  let meta-ctx = [#context {
    let cfg = get-config()
    let style = resolve-type-style(cfg, "hl")
    let effective-fill = if color == auto { style.fill } else { color }
    let accent = if color == auto or type(color) != std.color { style.color } else { color.darken(55%) }
    let visible = (
      is-visible-in-mode(cfg.mode, "change", "hl")
        and passes-filter(cfg, "hl", by-list, tag-list)
    )
    let margin-vis = if cfg.mode == "revised" {
      visible and tag-list.len() > 0
    } else {
      visible
    }
    let meta = emit-mark-meta(
      kind: "hl",
      category: "change",
      visible: visible,
      margin-visible: margin-vis,
      by: by-list,
      tags: tag-list,
      body: body,
      note: eff-note,
      color: accent,
      fill: effective-fill,
      symbol: style.symbol,
    )
    if cfg.mode == "draft" and visible and eff-note != none {
      [#meta#metadata("hl")#_lbl-tail-open]
    } else {
      meta
    }
  }#_lbl-ctx]

  let blk-lead = is-block-leading(rest)
  let anchored = if blk-lead { rest } else { inject-inline-meta(meta-ctx, rest) }
  let pre-meta = if blk-lead { meta-ctx } else { none }
  let live = wrap-live-span(
    (style: "hl", kind: "hl", category: "change", by: by-list, tags: tag-list, custom-fill: color),
    anchored,
    highlight(fill: default-fill)[#anchored],
  )
  let tail-color = if color == auto or type(color) != std.color { auto } else { color.darken(55%) }
  let tail-ctx = _make-tail-ctx("hl", by-list, tag-list, eff-note, color-override: tail-color)
  wrap-mark([#lead#pre-meta#live#tail-ctx])
}
