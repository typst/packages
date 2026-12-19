// Document initialization (`zebra-init`), native `@label` / `zebra-ref` support,
// replay suppression (`zebra-suppress`), and strict-mode validation.

#import "state.typ": _zm-cfg
#import "core.typ": (
  _lbl-item,
  _lbl-span,
  _lbl-init-end,
  is-empty,
  get-config,
  validate-filter,
  validate-margin,
  validate-lang,
  normalize-list,
  format-page-num,
  resolve-i18n,
  resolve-type-style,
  passes-filter,
  is-visible-in-mode,
  kind-label,
  compute-item-number,
  is-mark-seq,
  unwrap-live-span,
  has-mark-label,
  strip-mark-labels,
  zebra-suppress,
)
#import "margin.typ": _zebra-margin-layer
#import "summary.typ": zebra-summary

#let _valid-modes = ("draft", "diff", "revised", "final")
#let _valid-sorts = ("document", "type", "author")
#let _valid-summaries = (auto, true, false)

#let _render-mark-ref(target-label, target-loc, supplement: auto) = context {
  let cfg = get-config()
  let dict = resolve-i18n(cfg)
  let after = query(selector(_lbl-item).after(target-loc, inclusive: true))

  if after.len() == 0 {
    return text(fill: rgb("#b91c1c"))[#dict.dangling-ref]
  }

  let item = after.first()
  let v = item.value

  // Treat mark refs uniformly in `revised` and `final` to preserve layout parity and strict checks.
  if not v.at("visible", default: false) or cfg.mode in ("revised", "final") {
    if cfg.strict and cfg.mode in ("revised", "final") {
      panic(
        "zebra-mark (strict mode): dangling reference @"
          + str(target-label)
          + " points to a hidden '"
          + v.kind
          + "' mark on page "
          + format-page-num(item.location())
          + "."
      )
    }
    return text(fill: rgb("#b91c1c"))[#dict.dangling-ref]
  }

  let num = if cfg.numbering { compute-item-number(v.kind, item.location()) } else { none }
  let prefix = if supplement == auto {
    kind-label(v.kind, dict)
  } else if supplement == none {
    none
  } else {
    supplement
  }
  let has-prefix = not is-empty(prefix)
  let eff-prefix = if not has-prefix and num == none { kind-label(v.kind, dict) } else { prefix }
  let show-prefix = not is-empty(eff-prefix)

  link(item.location())[#if show-prefix [#eff-prefix]#if show-prefix and num != none [ ]#if num != none [#num]]
}

/// Explicitly reference a labeled mark (e.g., `#zebra-ref(<my-todo>)`).
/// Native `@my-todo` syntax is supported automatically when `zebra-init` is active.
#let zebra-ref(target, supplement: auto) = context {
  let matches = query(target)
  if matches.len() == 0 {
    panic("zebra-mark: label <" + str(target) + "> does not exist in the document.")
  }
  assert(
    is-mark-seq(matches.first()),
    message: "zebra-mark: label <" + str(target) + "> does not point to a zebra-mark element.",
  )
  _render-mark-ref(target, matches.first().location(), supplement: supplement)
}

#let _run-strict-check(cfg) = {
  if not cfg.strict or cfg.mode not in ("revised", "final") { return none }
  let all = query(selector(_lbl-item))
  let blockers = ()
  for item in all {
    let v = item.value
    if v.kind in cfg.strict-types {
      blockers.push(v.kind + " (p." + format-page-num(item.location()) + ")")
    }
  }
  if blockers.len() > 0 {
    panic(
      "zebra-mark (strict mode in '"
        + cfg.mode
        + "'): "
        + str(blockers.len())
        + " unresolved mark(s) remain — "
        + blockers.join(", ")
        + "."
    )
  }
}

/// Initialize `zebra-mark` for a document via a show rule:
///
/// ```typst
/// #show: zebra-init.with(mode: "draft")
/// ```
///
/// Place after your template's `#set page(...)` rules so the automatic summary
/// inherits your page settings and `page.foreground` is not overwritten.
#let zebra-init(
  mode: "draft",
  numbering: true,
  margin: auto,
  sort: "document",
  summary: auto,
  filter: auto,
  lang: auto,
  strict: false,
  strict-types: ("todo", "placeholder"),
  types: (:),
  doc,
) = {
  assert(
    mode in _valid-modes,
    message: "zebra-mark: invalid mode '" + str(mode) + "'. Expected one of: draft, diff, revised, final.",
  )
  assert(
    sort in _valid-sorts,
    message: "zebra-mark: invalid sort '" + str(sort) + "'. Expected one of: document, type, author.",
  )
  validate-margin(margin)
  assert(
    summary in _valid-summaries,
    message: "zebra-mark: invalid summary '" + repr(summary) + "'. Expected one of: auto, true, false.",
  )
  validate-filter(filter)
  validate-lang(lang)

  let cfg = (
    mode: mode,
    numbering: numbering,
    margin: margin,
    sort: sort,
    summary: summary,
    filter: filter,
    lang: lang,
    strict: strict,
    strict-types: normalize-list(strict-types),
    types: types,
  )

  // Live prose styling without `context` keeps PDF bookmarks clean while honoring `mode`,
  // `filter`, and `types` overrides at compile time.
  show _lbl-span: it => {
    let (meta, raw) = unwrap-live-span(it)
    let kind = meta.kind
    let vis = (
      is-visible-in-mode(mode, meta.category, kind)
        and passes-filter(cfg, kind, meta.by, meta.tags)
    )
    if not vis { return raw }
    let style = resolve-type-style(
      cfg,
      kind,
      fallback-color: meta.at("fallback-color", default: none),
    )
    if meta.style == "text" {
      text(fill: style.color)[#raw]
    } else if meta.style == "hl" {
      let custom = meta.at("custom-fill", default: auto)
      let fill = if custom == auto { style.fill } else { custom }
      highlight(fill: fill)[#raw]
    } else if meta.style == "anchor" {
      highlight(fill: style.color.lighten(87%))[#raw]
    } else {
      raw
    }
  }

  show outline.entry: entry => {
    let orig-body = entry.body()
    if not has-mark-label(orig-body) {
      entry
    } else {
      let clean-body = strip-mark-labels(orig-body)
      let inner = if entry.fill != none {
        [#clean-body #box(width: 1fr, entry.fill) #sym.wj#entry.page()]
      } else {
        [#clean-body#h(1fr)#sym.wj#entry.page()]
      }
      link(
        entry.element.location(),
        entry.indented(entry.prefix(), inner),
      )
    }
  }

  show outline: it => zebra-suppress(it)

  show ref: it => {
    if is-mark-seq(it.element) {
      _render-mark-ref(it.target, it.element.location(), supplement: it.supplement)
    } else {
      it
    }
  }

  set page(foreground: _zebra-margin-layer(from-init: true)) if (mode != "final" and margin != none)

  _zm-cfg.update(cfg)

  doc

  // Run strict checks and auto summary at most once (for the innermost `zebra-init`),
  // reading the active config so nested template + user `zebra-init` calls never duplicate
  // summaries or evaluate stale outer options.
  context {
    if query(selector(_lbl-init-end).before(here(), inclusive: false)).len() > 0 {
      return none
    }
    let active = get-config()
    _run-strict-check(active)
    let should-summarize = (
      active.summary == true or (active.summary == auto and active.mode == "draft")
    )
    if should-summarize {
      zebra-summary()
    }
  }
  [#metadata(none)#_lbl-init-end]
}
