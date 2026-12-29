// Inline and anchored notes, block placeholder, and custom note factory.

#import "state.typ": default-types
#import "core.typ": (
  _lbl-ctx,
  _lbl-tail-open,
  _lbl-tail-close,
  is-empty,
  get-config,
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

#let _render-note(
  kind,
  fallback-color,
  fallback-symbol,
  by: none,
  on: none,
  tag: none,
  height: none,
  width: auto,
  is-block: false,
  body,
) = {
  let eff-on = if is-empty(on) { none } else { on }
  let has-body = not is-empty(body)
  let by-list = normalize-list(by)
  let tag-list = normalize-list(tag)
  let as-block = is-block or height != none or width != auto
  let box-width = if width == auto { 100% } else { width }
  let box-height = if height != none { height } else { auto }

  let render-block-box(badge, style, inner-meta, is-short) = block(
    width: box-width,
    height: box-height,
    fill: style.color.lighten(95%),
    stroke: (paint: style.color.lighten(25%), thickness: 0.9pt, dash: "dashed"),
    radius: 4pt,
    inset: if is-short { (x: 0.75em, y: 0.2em) } else { (x: 1em, y: 0.5em) },
    outset: 0pt,
    breakable: false,
    clip: height != none and height != auto,
    {
      set par(first-line-indent: 0pt, justify: false)
      set block(stroke: none, inset: 0pt, outset: 0pt, fill: none, radius: 0pt)
      set text(weight: "regular", style: "normal", size: calc.min(text.size, 10.5pt))
      if inner-meta != none {
        if is-short {
          place(horizon + left, dy: 0.3em, inner-meta)
        } else {
          place(top + left, dy: 0.85em, inner-meta)
        }
      }
      align(center + horizon, {
        if not has-body {
          badge
        } else if is-short {
          [#badge #text(fill: style.color)[#body]]
        } else {
          stack(dir: ttb, spacing: 0.4em, badge, text(fill: style.color)[#body])
        }
      })
    },
  )

  if eff-on != none {
    let (lead-on, rest-on) = split-leading-space(eff-on)

    // Inject bare metadata right after the anchor's first inline token (and before any nested mark)
    // so `@label` resolves to this note while preserving kerning, ligatures, and line breaking.
    let meta-ctx = [#context {
      let cfg = get-config()
      let style = resolve-type-style(
        cfg,
        kind,
        fallback-color: fallback-color,
        fallback-symbol: fallback-symbol,
      )
      let visible = (
        is-visible-in-mode(cfg.mode, "note", kind)
          and passes-filter(cfg, kind, by-list, tag-list)
      )
      let meta = emit-mark-meta(
        kind: kind,
        category: "note",
        visible: visible,
        margin-visible: visible,
        by: by-list,
        tags: tag-list,
        body: body,
        anchor: eff-on,
        color: style.color,
        symbol: style.symbol,
        is-block: as-block,
      )
      if visible { [#meta#metadata(kind)#_lbl-tail-open] } else { meta }
    }#_lbl-ctx]

    // Anchor prose stays outside `context` so PDF bookmarks and line wrapping remain intact.
    // Block-leading anchors keep `meta-ctx` before `anchor-el` so `context` never sits inside `highlight`.
    let blk-lead = is-block-leading(rest-on)
    let anchored-on = if blk-lead { rest-on } else { inject-inline-meta(meta-ctx, rest-on) }
    let pre-meta = if blk-lead { meta-ctx } else { none }
    let anchor-el = wrap-live-span(
      (
        style: "anchor",
        kind: kind,
        category: "note",
        by: by-list,
        tags: tag-list,
        fallback-color: fallback-color,
      ),
      anchored-on,
      highlight(fill: fallback-color.lighten(87%))[#anchored-on],
    )

    let note-ctx = [#context {
      let cfg = get-config()
      let visible = (
        is-visible-in-mode(cfg.mode, "note", kind)
          and passes-filter(cfg, kind, by-list, tag-list)
      )
      if not visible { return none }

      let style = resolve-type-style(
        cfg,
        kind,
        fallback-color: fallback-color,
        fallback-symbol: fallback-symbol,
      )
      let dict = resolve-i18n(cfg)
      let num = if cfg.numbering { compute-tail-number(kind, here()) } else { none }
      let is-short = as-block and type(height) == length and height.to-absolute() < 1.5cm
      let show-colon = if as-block { is-short and has-body } else { has-body }
      let note-size = calc.min(text.size, 10.5pt)
      let badge = render-inline-badge(
        kind,
        num,
        by-list,
        tag-list,
        style.color,
        dict,
        show-num: cfg.numbering,
        show-colon: show-colon,
        box-fill: if as-block { white.transparentize(20%) } else { luma(246) },
        box-stroke: if as-block { 0.45pt + style.color.lighten(55%) } else { none },
      )
      let close-ev = [#metadata(kind)#_lbl-tail-close]
      if as-block {
        [#render-block-box(badge, style, none, is-short)#close-ev]
      } else {
        [#h(0.18em)#text(fill: style.color, weight: "regular", style: "normal", size: note-size)[[#badge#if has-body [ #body]]]#close-ev]
      }
    }#_lbl-ctx]

    return wrap-mark([#lead-on#pre-meta#anchor-el#note-ctx])
  }

  let note-ctx = [#context {
    let cfg = get-config()
    let style = resolve-type-style(
      cfg,
      kind,
      fallback-color: fallback-color,
      fallback-symbol: fallback-symbol,
    )
    let visible = (
      is-visible-in-mode(cfg.mode, "note", kind)
        and passes-filter(cfg, kind, by-list, tag-list)
    )
    let meta = emit-mark-meta(
      kind: kind,
      category: "note",
      visible: visible,
      margin-visible: visible,
      by: by-list,
      tags: tag-list,
      body: body,
      anchor: none,
      color: style.color,
      symbol: style.symbol,
      is-block: as-block,
    )
    if not visible { return meta }

    let dict = resolve-i18n(cfg)
    let num = if cfg.numbering { compute-item-number(kind, here()) } else { none }
    let is-short = as-block and type(height) == length and height.to-absolute() < 1.5cm
    let show-colon = if as-block { is-short and has-body } else { has-body }
    let note-size = calc.min(text.size, 10.5pt)
    let badge = render-inline-badge(
      kind,
      num,
      by-list,
      tag-list,
      style.color,
      dict,
      show-num: cfg.numbering,
      show-colon: show-colon,
      box-fill: if as-block { white.transparentize(20%) } else { luma(246) },
      box-stroke: if as-block { 0.45pt + style.color.lighten(55%) } else { none },
    )

    if as-block {
      render-block-box(badge, style, meta, is-short)
    } else {
      // Place `#meta` inside `[` so wrapped notes keep the margin marker on their actual first line.
      text(fill: style.color, weight: "regular", style: "normal", size: note-size)[[#meta#badge#if has-body [ #body]]]
    }
  }#_lbl-ctx]

  wrap-mark(note-ctx)
}

#let _make-note(kind, color: rgb("#6b7280"), symbol: auto) = {
  (by: none, on: none, tag: none, body) => {
    _render-note(kind, color, symbol, by: by, on: on, tag: tag, body)
  }
}

/// Factory for defining a custom note type.
///
/// Example:
/// ```typst
/// #let question = zebra-new-note("question", color: teal.darken(15%), symbol: [?])
/// #question(by: "alice")[Should we move this proof to the appendix?]
/// ```
#let zebra-new-note(kind, color: rgb("#6b7280"), symbol: auto) = {
  assert(
    type(kind) == str and kind.len() > 0,
    message: "zebra-mark: zebra-new-note kind must be a non-empty string.",
  )
  assert(
    kind not in default-types,
    message: "zebra-mark: '" + kind + "' is a built-in mark type; customize it via zebra-init(types: (" + kind + ": (...))) instead.",
  )
  _make-note(kind, color: color, symbol: symbol)
}

/// Action item to address before publication (blocked in `strict` mode by default).
#let todo = _make-note(
  "todo",
  color: default-types.todo.color,
  symbol: default-types.todo.symbol,
)

/// Record of a completed fix or resolved task.
#let fixed = _make-note(
  "fixed",
  color: default-types.fixed.color,
  symbol: default-types.fixed.symbol,
)

/// Reviewer or collaborator comment.
#let comment = _make-note(
  "comment",
  color: default-types.comment.color,
  symbol: default-types.comment.symbol,
)

/// General internal note or reminder.
#let note = _make-note(
  "note",
  color: default-types.note.color,
  symbol: default-types.note.symbol,
)

/// Placeholder for missing content (blocked in `strict` mode by default).
/// Renders inline unless `block: true`, `height`, or `width` is specified.
#let placeholder(
  by: none,
  on: none,
  tag: none,
  height: none,
  width: auto,
  block: false,
  body,
) = {
  _render-note(
    "placeholder",
    default-types.placeholder.color,
    default-types.placeholder.symbol,
    by: by,
    on: on,
    tag: tag,
    height: height,
    width: width,
    is-block: block,
    body,
  )
}
