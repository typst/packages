// Example theme for typstage, built on the *same* drawing code presentate's
// theme uses for title-slide content and footer drawing: src/shared/
// visuals.typ and src/shared/faculties.typ (color/logo table). The section/
// transition drawing itself (native-render-transition/native-roadmap below)
// is a typstage-only twin of shared/visuals.typ's base-render-transition,
// not a call into it -- see their own doc comments for why.
//
// Originally ported from typst-sorbonne-typstage/src/core.typ (now
// archived) as PLAN-FUSION.md's Phase 1, using a hidden-heading bridge
// (`sorbonne-tag`/`find-hidden-heading`) so typst-navigator's
// `render-transition`/`progressive-outline` -- both written against a real
// Typst `heading` element -- had something to query, since typstage
// consumes a deck's own headings before layout and leaves none behind.
// PLAN-FUSION.md's Phase 5 removed that bridge entirely: typstage 0.1.2's
// own introspection (`s.parents`/`s.number` on the section record,
// `tstg.info().levels`, `tstg.deck-outline()`) gives native-render-
// transition/native-roadmap everything the bridge existed to fake, with no
// query and no dependence on Typst's multi-pass convergence to see every
// hidden heading.
//
// Known gap, unchanged since the spike: presentate's `mapping` (and so
// native-render-transition's role logic, inherited from shared/visuals.typ's
// own drawing conventions) tops out at 3 roles (part/section/subsection). A
// deck whose `slide-level` implies more than 3 structural levels has no
// mapped role, and hence no transition slide, for the extra ones. Not
// exercised by any deck built so far.

#import "@preview/typstage:0.3.0" as tstg
#import "../shared/visuals.typ" as visuals
#import "../shared/faculties.typ" as faculties
#import "../shared/faculties.typ": sorbonne-text

// --- Config state, for content helpers reached from anywhere in the deck ---
//
// presentate's alert()/muted()/subtle()/base-box() (src/core.typ,
// unchanged there) read a global config-state the template sets once at
// the top; typstage has no equivalent of its own (nothing else in this
// file has needed one -- every other piece reaches colors/dark-mode as a
// plain closure argument, set up once per theme() call). This is the one
// built purely for these and the box family below, all callable from
// anywhere in a deck the same way presentate's are.
#let typstage-config-state = state("sorbonne-typstage-config", none)

/// Bold text in the theme's alert color. Mirrors presentate's alert().
#let alert(body) = context {
  let c = typstage-config-state.get()
  text(fill: c.colors.alert, weight: "bold", body)
}

/// Muted (gray, dark-mode-aware) text. Mirrors presentate's muted().
#let muted(body) = context {
  let c = typstage-config-state.get()
  let color = if c.dark-mode { luma(70%) } else { gray }
  text(fill: color, body)
}

/// Even more muted than muted(). Mirrors presentate's subtle().
#let subtle(body) = context {
  let c = typstage-config-state.get()
  let color = if c.dark-mode { luma(50%) } else { gray.lighten(40%) }
  text(fill: color, body)
}

/// A manual continuation slide. Mirrors presentate's slide-break(), for the
/// same reason: content too long for one slide, split by hand rather than
/// shrunk with fit().
///
/// Unlike presentate, this can't recover the enclosing slide's own title on
/// its own -- typstage consumes a deck's `==` headings while building its
/// slide list (present.typ's split-body walks the *unlaid-out* content
/// directly, before a heading's `depth` field is ever resolved), so by the
/// time this function runs, the original heading is no longer a queryable
/// element in the document; confirmed directly: `query(heading.where(...))`
/// finds nothing here, even for a heading already on the page above. `title`
/// is asked for explicitly instead of guessed at.
///
/// `depth` can't be read from typstage-config-state the way title was hoped
/// to be, either, and for a related reason: split-body walks the body's
/// *children* directly, before anything is laid out, so it never sees inside
/// a `context` block at all -- a `context { ... heading(depth: ...) }`
/// reaches split-body as an opaque context element, not a heading, and is
/// filed as ordinary content of the *current* slide rather than starting a
/// new one; confirmed directly: the break printed as a plain second heading
/// running on within the same slide, and the deck still had only as many
/// pages as slides written with `==`. So `depth` is a plain, non-context
/// parameter instead, matching `sorbonne-typstage-template`'s own default
/// `slide-level: 3` -- a deck using a different one has to pass it here too.
///
/// A slide, to typstage, is nothing but a heading at `slide-level` --
/// confirmed the same way: a `heading()` *call* (not written as `==`
/// markup) is picked up by split-body exactly like one would be, provided it
/// is built with `depth:`, not `level:` (the latter fails -- "field
/// \"depth\" in heading is not known at this point" -- for the same reason
/// `query` finds nothing above: a function-built heading has no resolved
/// `level` yet either, only the `depth` actually passed in). `outlined:
/// false` keeps it out of typstage's own `contents()`, the same way a
/// presentate continuation slide does not duplicate in that engine's table
/// of contents.
#let slide-break(title, depth: 3) = heading(depth: depth, outlined: false, title + [ (cont.)])

/// A slide-break() bound to one `depth`, for a deck that would rather write
/// its own `slide-level` once than repeat `depth: ..` on every break.
///
///   #let slide-break = make-slide-break(2)   // once, matching slide-level: 2
///   ...
///   #slide-break([A long slide])             // no depth: here or below
///
/// Still a plain value, not a read of the deck's actual `slide-level` --
/// that route is closed for the same reason `slide-break`'s own `depth`
/// isn't read from state (see its doc comment). This only saves the
/// repetition; it does not lift the constraint that the number written here
/// has to match `slide-level` by hand.
#let make-slide-break(depth) = (title) => slide-break(title, depth: depth)

// --- Boxes: highlight-box/alert-box/example-box/algorithm-box/themed-block -
//
// typstage's own card()/callout() are NOT what these wrap -- they are a
// different, typstage-native widget family (colored bar + surface, or a
// tinted accent-bordered note), with no equivalent of presentate's five
// named, pre-colored variants: a deck picks a color by hand each time
// ("card(color: red)"), there is no "alert-box" that already means red.
// (callout()'s title defaults to the document word for "note", the one
// place typstage's own API gestures at a named variant, but that is a
// default *title*, not a distinct function with its own default color.)
//
// Ported instead: these five call shared/visuals.typ's box-draw directly,
// the same pure drawing function presentate's own base-box (src/core.typ,
// unchanged there) calls -- so a typstage highlight-box and a presentate
// highlight-box render pixel-identically, not just similarly, unlike
// card()/callout(). Titles/colors/fill-mode defaults copied verbatim from
// there.
#let base-box(title: none, body, color: black, fill-mode: "outline") = context {
  let c = typstage-config-state.get()
  visuals.box-draw(c.dark-mode, title, body, color, fill-mode)
}

/// Titled, colored callout box. Mirrors presentate's highlight-box().
#let highlight-box(title: "Key Point", fill-mode: "outline", body, color: blue) = {
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

/// Mirrors presentate's alert-box().
#let alert-box(title: "Warning", fill-mode: "outline", body, color: red) = {
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

/// Mirrors presentate's example-box().
#let example-box(title: "Example", fill-mode: "outline", body, color: rgb("#2E7D32")) = {
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

/// Mirrors presentate's algorithm-box(): a monospaced, numbered-step box.
#let algorithm-box(title: "Algorithm", fill-mode: "outline", body, color: rgb("#455A64"), font: none) = context {
  let c = typstage-config-state.get()
  let resolved-font = if font != none { font } else { c.code-font }
  let algorithm-body = {
    set text(font: resolved-font, size: 0.9em)
    show enum: it => {
      grid(
        columns: (1.5em, 1fr),
        column-gutter: 0.8em,
        row-gutter: 0.5em,
        ..it.children.enumerate().map(((i, child)) => (
          align(right, text(fill: gray, str(i + 1) + ":")),
          child.body
        )).flatten()
      )
    }
    body
  }
  base-box(title: title, algorithm-body, color: color, fill-mode: fill-mode)
}

/// Mirrors presentate's themed-block(): a box in the theme's own primary
/// color, for when none of the four named colors above fit.
#let themed-block(title: none, fill-mode: "outline", body) = context {
  let c = typstage-config-state.get()
  base-box(title: title, body, color: c.colors.primary, fill-mode: fill-mode)
}

// presentate-style mapping (part/section/subsection -> heading level),
// derived from typstage's own slide-level. See the module doc comment above
// for the 3-role ceiling this inherits from shared/visuals.typ.
// The roles are filled the way presentate's own themes fill them, from
// `section` downwards -- `part` appears only once a deck really has three
// structural levels. That is presentate's convention, not an arbitrary one:
// sorbonne-template's own default is `(section: 1, subsection: 2)`, and its
// bundled demos read `(section: 1)`, `(section: 1, subsection: 2)` and
// `(part: 1, section: 2, subsection: 3)` for one, two and three levels. It
// also makes typstage's own default slide-level (3) land exactly on
// presentate's own default mapping, so the same deck structured the same way
// gets the same transitions from either engine.
//
// Filling from `part` downwards instead would give a one-level deck nothing
// but parts, and a part transition draws no roadmap -- the deck would silently
// lose its table-of-contents-on-every-transition, which is the feature most
// people come to this theme for.
#let build-mapping(slide-level) = {
  let structural-depth = calc.max(0, calc.min(slide-level - 1, 3))
  let roles = if structural-depth >= 3 { ("part", "section", "subsection") }
              else { ("section", "subsection") }
  let m = (:)
  for i in range(structural-depth) {
    m.insert(roles.at(i), i + 1)
  }
  m
}

// --- Phase 5 (PLAN-FUSION.md): native-introspection replacement for the
// heading bridge above --------------------------------------------------
//
// typstage 0.1.2 hands a section's own theme callback everything the
// sorbonne-tag/find-hidden-heading bridge exists only to fake: `s.parents`/
// `s.depth`/`s.number` directly on the section record, and
// `tstg.info().levels`/`tstg.deck-outline()` for the surrounding structure
// -- all computed by typstage itself in one pass, no `query()`, no
// dependence on Typst's multi-pass convergence to see every hidden
// heading (the exact mechanism behind the "layout did not converge"/
// "state(\"navigator-config\") did not converge" warning class this
// package tests against). native-render-transition/native-roadmap below
// are typstage-only twins of shared/visuals.typ's base-render-transition
// (left untouched there -- it is shared with presentate) and
// nav.progressive-outline's roadmap rendering, sourced from this data
// instead of from real headings. `is-annex` is not carried over: typstage
// has no annex mode (see sorbonne-typstage-template's own doc comment).
//
// Built and validated alongside the old bridge (still defined below,
// unused) before that code is deleted -- see PLAN-FUSION.md's Phase 5
// non-regression protocol.

/// Which mapping role (part/section/subsection) owns a given absolute
/// heading depth, or `none` if that depth isn't mapped.
#let role-for-depth(mapping, depth) = {
  let role = none
  for (r, lvl) in mapping { if lvl == depth { role = r; break } }
  role
}

/// The roadmap list inside a section/subsection transition: every
/// subsection under the currently active section, styled active/completed/
/// coming by position relative to `s` (the section record for the slide
/// being rendered). `none` when `mapping` has no subsection level or the
/// current section has no children yet.
///
/// Mirrors nav.render-transition's own roadmap styling exactly: all three
/// states share the same weight/color, differing only by opacity (100%
/// active, `inactive-opacity` upcoming, `completed-opacity` done) --
/// confirmed from that function's own text-styles construction
/// (`common-active`/`inactive-style`/`completed-style` in transition.typ),
/// not navigator-config's separate (and differently-shaped)
/// progressive-outline.text-styles, which never applies here.
#let native-roadmap(s, mapping, numbering-format, active-color, inactive-opacity, completed-opacity, show-numbering) = context {
  let section-lvl = mapping.at("section", default: none)
  let subsection-lvl = mapping.at("subsection", default: none)
  if section-lvl == none or subsection-lvl == none { return none }

  let d = tstg.info()
  let outline = tstg.deck-outline()
  let section-number = d.levels.at(section-lvl - 1).number
  let matched = outline.enumerate().find(((i, e)) => (
    e.depth == section-lvl and e.number == section-number
  ))
  if matched == none { return none }
  let (start, _) = matched

  // A subsection (or deeper) closes only when a heading of the same or
  // shallower depth appears -- the same rule typstage's own present.typ
  // uses to bound one section's run of children.
  let siblings = ()
  for e in outline.slice(start + 1) {
    if e.depth <= section-lvl { break }
    if e.depth == subsection-lvl { siblings.push(e) }
  }
  if siblings.len() == 0 { return none }

  let section-index = d.levels.at(section-lvl - 1).index
  let active-number = if s.depth == subsection-lvl { s.number } else { none }
  let (v-between, indent) = if subsection-lvl == 3 { (0.3em, 3em) } else { (0.5em, 1.5em) }

  let items = ()
  let seen-active = false
  for (i, e) in siblings.enumerate() {
    let is-active = active-number != none and e.number == active-number
    let is-completed = active-number != none and not is-active and not seen-active
    if is-active { seen-active = true }
    let opacity = if is-active { 1.0 } else if is-completed { completed-opacity } else { inactive-opacity }
    let label = if show-numbering {
      numbering(numbering-format, section-index, i + 1) + " " + e.title
    } else { e.title }
    items.push(block(
      width: 100%, inset: (top: if i == 0 { 0pt } else { v-between }, left: indent),
      text(weight: "bold", fill: active-color.transparentize((1.0 - opacity) * 100%), size: 1.2em, label)
    ))
  }
  grid(columns: (1fr,), ..items)
}

/// Typstage-only twin of shared/visuals.typ's base-render-transition,
/// drawing the same two cases (part transition / section transition with
/// roadmap) from `s`/`info()`/`deck-outline()` instead of a real heading +
/// nav.render-transition's `(roadmap, h, active)`. `conf` carries the same
/// keys sorbonne-section/iplesp-section already build (mapping, colors,
/// layout knobs), plus `inactive-opacity`/`completed-opacity` (the two
/// values each theme used to set via navigator-config's own
/// `transitions.style`, now threaded here directly since nav.render-
/// transition is no longer called at all).
#let native-render-transition(s, conf) = context {
  // The transition background: nav.render-transition used to draw this
  // itself, via the theme's own navigator-config `slide-func` (fill:
  // colors.transition-fill, resolved through `theme-colors.primary`) --
  // that whole path is gone along with the render-transition call, so it
  // is drawn directly here instead, from `conf.background-color`.
  place(rect(fill: conf.background-color, stroke: none, width: 100%, height: 100%))

  let mapping = conf.mapping
  let is-dark = conf.dark-mode
  let text-color = if is-dark { conf.at("dark-text", default: white) } else { conf.at("transition-text-color", default: white) }
  set text(fill: text-color, font: conf.text-font)

  if conf.at("transition-logo-func", default: none) != none {
    (conf.transition-logo-func)(conf)
  }

  let active-color = if is-dark { white } else { conf.at("transition-active-color", default: white) }
  let muted-text = text-color.transparentize(40%)
  let title-text = if is-dark { white } else { conf.at("transition-title-color", default: white) }
  let role = role-for-depth(mapping, s.depth)

  if role == "part" {
    let num = numbering(conf.part-numbering-format, s.number)

    if conf.at("transition-part-layout", default: "centered") == "grid" {
      align(center + horizon, block(width: 90%, grid(
        columns: (auto, 1fr),
        column-gutter: 3em,
        align: horizon,
        stack(dir: ttb, spacing: 0.5em,
          if conf.show-header-numbering {
            text(size: 1.2em, weight: "bold", fill: muted-text, smallcaps(conf.at("part-title", default: [Part])))
            text(size: 6em, weight: "bold", fill: muted-text, num)
          }
        ),
        block(
          inset: (left: 2em, y: 0.5em),
          stroke: (left: 2pt + muted-text),
          text(size: 2.8em, weight: "bold", fill: title-text, upper(s.title))
        )
      )))
    } else {
      align(center + horizon, stack(
        spacing: 1.5em,
        if conf.show-header-numbering {
          text(size: 6em, weight: "bold", fill: muted-text, num)
        },
        text(size: 3em, weight: "bold", fill: title-text, upper(s.title))
      ))
    }

  } else {
    // --- CASE 2: SECTION TRANSITION (with roadmap) ---
    let part-lvl = mapping.at("part", default: none)
    let active-part = if part-lvl != none and s.depth > part-lvl { s.parents.at(part-lvl - 1) } else { none }

    let section-lvl = mapping.at("section", default: 1)
    let section-title = if s.depth == section-lvl { s.title } else { s.parents.at(section-lvl - 1) }
    let section-index = tstg.info().levels.at(section-lvl - 1).index
    let fmt-num = numbering(conf.numbering-format, section-index)

    let roadmap-visible = native-roadmap(
      s, mapping, conf.numbering-format, active-color,
      conf.inactive-opacity, conf.completed-opacity,
      conf.show-header-numbering,
    )

    if conf.at("transition-section-layout", default: "stack") == "grid" {
      pad(x: 3em, stack(
        dir: ttb,
        v(22%),
        if active-part != none {
          block(inset: (bottom: 2em), text(size: 1.2em, weight: "bold", fill: muted-text, upper(active-part)))
        },
        grid(
          columns: (auto, 1fr),
          column-gutter: 3em,
          if conf.show-header-numbering {
            text(size: conf.at("transition-num-size", default: 6em), weight: "bold", fill: muted-text, fmt-num)
          },
          block(
            inset: (left: 2em, y: 0.5em),
            stroke: (left: 2pt + muted-text),
            stack(spacing: 1em,
              text(size: conf.at("transition-title-size", default: 2.5em), weight: "bold", fill: title-text, upper(section-title)),
              block(width: 80%, align(left, roadmap-visible))
            )
          )
        )
      ))
    } else {
      if active-part != none {
        place(top + right, pad(top: 2.5em, right: 3em, text(size: 0.8em, fill: muted-text, weight: "bold", upper(active-part))))
      }
      pad(x: 2em, stack(
        dir: ttb,
        v(15%),
        align(center, stack(
          spacing: 0.8em,
          if conf.show-header-numbering {
            text(size: conf.at("transition-num-size", default: 6em), weight: "bold", fill: muted-text, fmt-num)
          },
          text(size: conf.at("transition-title-size", default: 2.2em), weight: "bold", fill: title-text, smallcaps(section-title)),
          v(1.2em),
          block(width: conf.at("transition-roadmap-width", default: 60%), align(left, roadmap-visible))
        ))
      ))
    }
  }
}

// --- Section slide: delegates its drawing to shared/visuals.typ ------------

#let sorbonne-section(
  colors, mapping, text-font, section-numbering,
  part-numbering-format, numbering-format,
  dark-mode, transition-part-layout, transition-section-layout, transition-roadmap-width,
  s,
) = {
  // Phase 5: native-render-transition (this file) replaces the old
  // hidden-heading + shared/visuals.typ's base-render-transition path --
  // see that function's own doc comment. No `set text(size: heading-scale
  // * 1em)` needed either: that was only ever canceling nav.render-
  // transition's own `1em / scale` reset from the *inside*, a round trip
  // native-render-transition doesn't do at all (confirmed directly:
  // typstage's own theme.typ sets `text(size: t.size * k, ...)` right
  // before calling a theme's `section:`, with no per-level scaling of its
  // own -- unlike a real Typst heading's ambient show-rule scale, which is
  // the only thing that cancellation ever existed to reproduce).
  let conf = (
    mapping: mapping,
    dark-mode: dark-mode,
    text-font: text-font,
    marker-color: colors.marker,
    // Mirrors the spike's own `numbered-in-title` guard: when the
    // caller already baked a number into the title via typstage's
    // `section-numbering`, don't also draw the ghost numeral.
    show-header-numbering: section-numbering == none,
    part-numbering-format: part-numbering-format,
    numbering-format: numbering-format,
    background-color: colors.transition-fill,
    // Always white, dark-mode or not -- same as presentate's own
    // sorbonne-template: a transition's background is always the
    // (possibly darkened) primary color, never the page's own dark-bg,
    // so white text keeps working either way.
    transition-text-color: white,
    transition-active-color: white,
    transition-title-color: white,
    transition-part-layout: transition-part-layout,
    transition-section-layout: transition-section-layout,
    transition-roadmap-width: transition-roadmap-width,
    // The two navigator-config `transitions.style` opacity values Example
    // used to set globally in sorbonne-typstage-template -- threaded here
    // directly now that nav.render-transition (which used to read them
    // off navigator-config) is no longer called.
    inactive-opacity: 0.6,
    completed-opacity: 0.6,
    transition-logo-func: (c) => visuals.place-logo(colors.logo-transition, colors.logo-pos.transition),
  )
  native-render-transition(s, conf)
}

// --- Title slide: delegates its logo-slot + body composition to
// shared/visuals.typ; the full-bleed background rect is typstage's own to
// draw (there is no `empty-slide`/`set page(fill:)` equivalent here) -------

#let sorbonne-title-slide(colors, dark-mode, t, s, geo) = {
  let conf = (
    dark-mode: dark-mode,
    primary-color: colors.primary,
    title-logo-func: (c) => place(bottom + right, pad(bottom: 2em, right: 2.2em,
      visuals.set-logo(colors.logo-transition, height: 3em))),
  )

  // Plain flow rect, not place()d: it must consume all flow room so
  // everything drawn after it is forced through place() instead -- see the
  // archived spike's own comment on this for the trap it avoids.
  rect(fill: visuals.title-slide-bg-fill(conf), stroke: none, width: 100%, height: 100%)
  set text(fill: white, ..if t.font != none { (font: t.font) } else { (:) })

  // Sizes match presentate's own sorbonne-title-slide (src/themes/
  // sorbonne.typ) exactly -- title 2.5em/subtitle 1.4em/stack-spacing
  // 1.2em/v-gap 1.5em/date 0.9em. The values previously here (2.1em/
  // 1.25em/1.1em/1.3em/0.85em) were the archived spike's own independent
  // choice, never reconciled with presentate's real numbers: on the
  // default 24pt ambient (typstage's own, before the text-size fix above)
  // 2.1em happened to land within 1% of presentate's 2.5em-at-20pt by
  // sheer coincidence of two compounding errors: fixing the ambient alone
  // would have under-sized the title by the same ~16% the multiplier itself
  // was already off by, so both needed fixing together.
  visuals.title-slide-content(conf, {
    place(horizon, pad(x: 3em, y: 2em, stack(dir: ttb, spacing: 1.2em,
      text(size: 2.5em, weight: "bold", smallcaps(s.title)),
      if s.subtitle != none { text(size: 1.4em, style: "italic", s.subtitle) },
      v(1.5em),
      if s.author != none { s.author },
      if s.date != none {
        text(size: 0.9em, fill: white.transparentize(20%), s.date)
      },
    )))
  })
}

// --- Footer: breadcrumb + slide number, via a label show rule --------------
//
// Drawn through shared/visuals.typ's base-footer-draw (the same 3-column
// grid + separator line presentate's own footer uses), wrapped in a block
// that corrects for typstage's own footer-slot width. The slot this show
// rule replaces content inside is anchored flush with typstage's right
// margin by `slide-chrome`'s own `am-ende` helper (see the spike's original
// comment, kept in full in the archived typst-sorbonne-typstage/src/core.typ,
// for why this must be a `show <ts-slide-footer>:` rule and not the
// `style:` hook, and why the width needs this correction at all): a plain
// `width: 100%` on the replacement content resolves against that already
// right-anchored wrapper, not the slide, and runs off the left edge.
// `base-footer-draw` draws its own `block(width: 100%, ...)`; nesting it in
// this corrected-width block makes that inner 100% resolve correctly, with
// no need to touch the shared function itself.
#let sorbonne-footer-content(colors, conf, text-size, mapping, part-numbering-format, numbering-format, resolved-short-title, resolved-short-author) = it => context {
  // Set *before* crumb is built, not after: matches the old
  // nav.progressive-outline-based version's own reasoning -- relative
  // sizes below (0.8em) must resolve against this, not whatever was
  // ambient before the show rule fired.
  set text(size: text-size)
  let d = tstg.info()

  // Phase 5: built directly off `d.levels` -- every level's own current
  // title/number is already sitting there, precomputed by typstage in one
  // pass. No heading, no query, no find-hidden-heading. Mirrors
  // presentate's own breadcrumb() (src/core.typ) as closely as typstage's
  // data allows: level 1 (part) bold, levels 2/3 regular, all in
  // colors.marker -- text-styles keyed by absolute level like the old
  // version, not by role.
  let fg-color = if conf.dark-mode { white.darken(20%) } else { gray.darken(20%) }
  let sep-color = if conf.dark-mode { gray.darken(40%) } else { gray.lighten(50%) }
  let section-lvl = mapping.at("section", default: 1)

  let crumb-parts = ()
  for lvl in d.levels {
    if lvl.title == none { continue }
    let role = role-for-depth(mapping, lvl.depth)
    let num = if role == "part" {
      numbering(part-numbering-format, lvl.number)
    } else {
      // Section/subsection: the full tuple from the section level down to
      // this one (never the part index) -- e.g. (2,) for a section, (2, 3)
      // for its 3rd subsection. Matches the old heading.numbering closure's
      // own `n.slice(start-idx)` result exactly (verified: both always drop
      // only the leading part component, regardless of how many levels
      // that leaves).
      let nums = range(section-lvl, lvl.depth + 1).map(dpt => d.levels.at(dpt - 1).index)
      numbering(numbering-format, ..nums)
    }
    let weight = if lvl.depth == 1 { "bold" } else { "regular" }
    // `box(...)` (inline, sizes to its own natural width) keeps one
    // entry's own number+title from splitting mid-phrase if the whole
    // breadcrumb doesn't fit its column -- matching the old
    // nav.progressive-outline-based version's own behavior, where each
    // item was a `block(width: auto, ...)` for exactly the same reason.
    // A plain `text()` here would let Typst's ordinary paragraph wrap
    // break *inside* a multi-word title instead (confirmed: it did,
    // splitting "First child" as "First" / "child" on a narrow test
    // deck's footer -- verified against a real presentate compile of a
    // similarly long breadcrumb, which keeps every entry whole).
    crumb-parts.push(box(text(weight: weight, fill: colors.marker, num + " " + lvl.title)))
  }

  let crumb = if crumb-parts.len() == 0 { none } else {
    text(size: 0.8em, fill: fg-color, crumb-parts.join(text(fill: sep-color, "  /  ")))
  }
  let num = if d.slide.numbered { [#d.slide.number / #d.slide.total] }

  // The label this show rule replaces sits inside slide-chrome's own
  // am-ende(bottom, m, dy: -13pt*k, ..) placement (theme.typ), which reads,
  // for a left-to-right deck: `place(bottom + end, dx: -m.right, dy: ..,
  // content)`. Content is laid out inside slide-chrome's own
  // `block(width: geo.width, ..)`, so base-footer-draw's `block(width:
  // 100%, ..)` resolves against the *full* canvas width regardless of
  // margin -- confirmed directly: an earlier version of this fix left the
  // width uncorrected and the block ran from `-m.right` (off the left edge)
  // to `geo.width - m.right`, needing `width: 100% - 2*m` just to stop
  // overflowing. That correction alone still left the box's *position*
  // offset by the canvas margin from the true edge (measured: a combined
  // ~82pt gap, margin + base-footer-draw's own 2.5em inset, against
  // presentate's real ~50pt with zero page margin -- only its own 2.5em
  // inset).
  //
  // move(dx: .., ..) rather than a width/pad trick: it is a pure post-
  // layout shift, so it cancels `am-ende`'s own `dx: -m.right` exactly
  // without touching how base-footer-draw's inner 100% resolves (a
  // pad(x: -m, ..) attempt did touch it -- Typst's negative padding does
  // not symmetrically grow the space percentages resolve against the way
  // width correction does, and the footer ran off both edges instead).
  // Net effect with the two dx's added together: the block's right edge
  // lands at the canvas's true right edge (0, not -m.right), so its left
  // edge lands at 0 too, matching presentate's zero-margin page exactly.
  // 2.5 * text-size here must match whatever the canvas's own left/right
  // margin actually is (tstg.presentation.with(margin:) below) -- it is
  // canceling *that*, not a fixed constant of its own.
  //
  // dy is the same idea for the vertical axis, needed for a different
  // reason: am-ende's own `dy: -13pt * k` is a fixed constant, not
  // derived from margin.bottom at all (confirmed by testing: setting
  // margin.bottom on tstg.presentation.with(..) moved nothing -- unlike
  // margin.top, which theme.typ's `kopf` genuinely reads). There is no
  // theme/margin parameter that reaches it, so this is the only lever.
  // 0.648 * text-size is empirical, measured against a real compile of
  // presentate's footer (~13pt gap at the 20pt default) -- there is no
  // presentate formula to mirror here since am-ende's constant has no
  // analogue on that side either.
  move(dx: 2.5 * text-size, dy: 0.648 * text-size,
    visuals.base-footer-draw(conf, crumb, num))
}

// --- Header: institution logo beside the title, via a label show rule ------
//
// The logo's page position comes from visuals.sorbonne-logo-positions, shared
// with presentate and with sorbonne-section's own transition logo: it depends
// neither on the title's number of lines nor on the kind of slide.
//
// This rule's content starts at the canvas margin (theme.typ's `kopf-teile`:
// margin.left, margin.top), hence the two subtractions. Every length is
// absolute (a multiple of text-size), because the ambient em here is the
// *title's* size, not the deck's.
//
// The title starts at 8 * text-size from the page edge, where presentate's own
// header puts it (2em inset + 4.5em logo + 1.5em gutter). The spacer column
// centers a short title on the logo; a taller one grows downward.
#let sorbonne-title-logo(colors, text-size, title-smallcaps, margin-left, margin-top) = it => {
  let pos = colors.logo-pos.slide
  grid(
    columns: (8 * text-size - margin-left, 1fr), align: (left + top, horizon),
    box(width: 100%, height: 2 * (pos.center - margin-top),
      visuals.place-logo(colors.logo-slide, pos, dx: -margin-left, dy: -margin-top)),
    if title-smallcaps { smallcaps(it) } else { it },
  )
}

// --- Public entry point ------------------------------------------------------

/// Example look, on typstage. Used the same way `sorbonne-template` is
/// used in typst-unofficial-sorbonne-presentation: `#show: sorbonne-typstage-template.with(title: .., ...)`.
///
/// Phase 2 (PLAN-FUSION.md): dark-mode and the size/color overrides below
/// are new here; each formula is copied verbatim from presentate's own
/// sorbonne-template (src/themes/sorbonne.typ), not re-derived, so the two
/// stay in lockstep if that file's own defaults ever change.
///
/// Annex mode is deliberately NOT here. presentate's appendix() resets
/// counter(heading)/logical-slide-counter -- pagination state that belongs
/// to presentate specifically. typstage tracks its own structural state
/// independently (deck-outline(), s.number, tstg.info().levels), with no
/// "reset the running count partway through the deck" concept of its own;
/// resetting only the hidden bridge heading's own counter(heading) (the
/// one lever this file has) would desync it from typstage's real numbering
/// instead of fixing anything. Matches PLAN-FUSION.md's own assessment of
/// this gap: a mechanism to design, not a port. Left for a follow-up.
#let sorbonne-typstage-template(
  title: none,
  subtitle: none,
  author: none,
  affiliation: none,
  date: datetime.today().display(),
  faculty: "sante",
  aspect-ratio: "16-9",
  primary-color: none,
  alert-color: none,
  logo-slide: none,
  logo-transition: none,
  slide-level: 3,
  section-numbering: none,
  // Matches presentate's own sorbonne-template defaults (src/themes/
  // sorbonne.typ) exactly. Previously hardcoded here rather than exposed --
  // fixed as a follow-up to PLAN-FUSION.md's Phase 5 (found while writing
  // this package's own typstage mapping demos).
  numbering-format: "1.1",
  part-numbering-format: "I",
  title-smallcaps: true,
  transition-part-layout: "centered",
  transition-section-layout: "stack",
  transition-roadmap-width: 60%,
  footer-title: true,
  footer-author: true,
  short-title: none,
  short-author: none,
  text-font: "Fira Sans",
  text-size: 20pt,
  code-font: ("Fira Code", "DejaVu Sans Mono"),
  dark-mode: false,
  progress: "none",
  ..rest,
  body,
) = {
  assert(aspect-ratio in ("16-9", "4-3"), message:
    "sorbonne-typstage-template: aspect-ratio is \"16-9\" or \"4-3\", not "
    + repr(aspect-ratio))
  // typstage has no paper names: a deck's geometry is width/height in points
  // on presentation(), and its own canvas() derives everything else from the
  // width (config.typ) -- including `scale`, by which theme.typ multiplies
  // every size it draws, `text-size` included. So 4:3 is expressed the way
  // typstage's own config.typ documents it: same width, height * 3/4 instead
  // of * 9/16. Keeping the width fixed keeps scale at exactly 1, which is
  // what makes the whole header/footer/body calibration below (all of it
  // solved against a real 16:9 presentate compile) hold unchanged at 4:3
  // too -- only the extra vertical room is new.
  //
  // This is the one place the two engines' 4:3 differ on paper: presentate
  // sets `paper: "presentation-4-3"` (280 x 210mm), which is *narrower* than
  // its own 16:9 (297 x 167mm), so its 4:3 text is physically larger
  // relative to the slide. Here the slide keeps 297mm of width and grows to
  // 222.75mm tall. Same ratio, same on any projector; different millimetres
  // on a ruler.
  let slide-height = if aspect-ratio == "4-3" {
    tstg.slide-width * 3 / 4
  } else { auto }

  let entry = faculties.resolve-faculty(faculty)
  let final-primary = if primary-color != none { primary-color } else { entry.primary }

  // Same three formulas as presentate's sorbonne-template, verbatim:
  // marker-color lightens per faculty in dark mode (there is no dark
  // variant of the faculty palette itself to fall back on instead);
  // alert defaults to marker-color in dark mode rather than the faculty's
  // own (light-mode-tuned) alert color; transition-fill is simply the
  // primary, darkened, everywhere transitions/section backgrounds are
  // drawn from it.
  let final-marker-color = if dark-mode {
    if faculty == "univ" { final-primary.lighten(60%) }
    else if faculty == "sante" { final-primary.lighten(50%) }
    else { final-primary.lighten(30%) }
  } else { final-primary }
  let final-alert = if alert-color != none { alert-color }
    else if dark-mode { final-marker-color }
    else { entry.alert }
  let final-transition-fill = if dark-mode { final-primary.darken(40%) } else { final-primary }

  // logo-transition/logo-slide may be a path string, already-resolved
  // content, or none (use the faculty default) -- set-logo (shared/
  // visuals.typ) is what call sites use to draw these, and it already
  // handles all three uniformly, the same normalization presentate's own
  // resolution does before handing values to set-logo there.
  let final-logo-transition = if logo-transition != none { logo-transition } else { entry.logo-transition }
  // Dark mode falls back to the (already light-colored) transition logo
  // for the ordinary-slide header too, same as presentate: there is no
  // separate "dark logo-slide" asset, and the transition variant already
  // reads correctly against a dark background.
  let final-logo-slide = if logo-slide != none { logo-slide }
    else if dark-mode { final-logo-transition } else { entry.logo-slide }

  let colors = (
    primary: final-primary,
    marker: final-marker-color,
    alert: final-alert,
    transition-fill: final-transition-fill,
    logo-transition: final-logo-transition,
    logo-slide: final-logo-slide,
    logo-pos: visuals.sorbonne-logo-positions(entry, dark-mode,
      // dark mode reuses a custom logo-transition on ordinary slides (above)
      custom-slide: logo-slide != none or (dark-mode and logo-transition != none),
      custom-transition: logo-transition != none,
      em: text-size),
  )
  // For alert()/muted()/subtle() above, called from wherever in the deck --
  // set once, here, same as presentate's own config-state.update() in
  // core-template.
  typstage-config-state.update(c => (colors: colors, dark-mode: dark-mode, code-font: code-font))
  let mapping = build-mapping(slide-level)

  let resolved-short-title = if short-title != none { short-title } else { title }
  let resolved-short-author = if short-author != none { short-author } else { author }

  let footer-conf = (
    dark-mode: dark-mode,
    footer-author: footer-author,
    footer-title: footer-title,
    short-author: resolved-short-author,
    short-title: resolved-short-title,
  )

  // typstage's presentation() takes one `author:` content slot, unlike
  // presentate which threads conf.author/conf.affiliation as separate
  // values all the way to sorbonne-title-slide's own stack (spacing:
  // 1.2em between every item, author and affiliation included -- no
  // special tighter grouping between just those two). This inner stack's
  // own spacing is set to that same 1.2em so the composed block reads
  // identically once dropped into the outer stack, and the sizes (1.2em/
  // 1em) match presentate's conf.author/conf.affiliation text() calls
  // exactly (were 1.1em/0.95em, the archived spike's own choice).
  let author-block = if author == none and affiliation == none { none } else {
    stack(dir: ttb, spacing: 1.2em,
      if author != none { text(size: 1.2em, weight: "bold", author) },
      if affiliation != none { text(size: 1em, affiliation) },
    )
  }

  // Vertical positions calibrated against a real compile of presentate's
  // own theme, not derived from typstage's or presentate's source alone --
  // the two engines don't reserve header/body space the same way (see
  // each comment below), so the target is "lands on the same pixels",
  // solved from real measurements, written down here:
  //
  //  - presentate's ordinary-slide header places its title text
  //    (header-inset-top, 0.8em) below the *physical page edge* --
  //    base-header-draw is drawn via `set page(foreground: ..)`, which
  //    ignores page margins entirely, so this is independent of
  //    margin-top. Measured on a real compile: title cap-height starts
  //    ~1.3 * text-size below the page top.
  //  - typstage's own header instead starts at the *canvas margin*
  //    (dy: m.top in theme.typ's slide-body), so matching presentate's
  //    title position means finding the canvas margin-top that lands
  //    there -- not copying presentate's own margin-top (4.5em), which
  //    answers a different question (how far down *body content* starts,
  //    not the title). Measured gap between typstage's own dy and its
  //    rendered cap-height (a font/layout-stack constant, not text-size):
  //    ~0.45 * title-size.
  //  - presentate's body content starts margin-top (4.5em) + the body
  //    block's own inset (0.5em) below the page top = 5 * text-size,
  //    confirmed directly against a real compile (measured 100.3pt at the
  //    20pt default, 5 * 20 = 100). typstage's own body content starts at
  //    canvas-margin-top + title-size * 1.35 + head-gap -- solving for
  //    head-gap against that same 5 * text-size target is what the
  //    formula below does.
  //
  // Both scale with text-size so a caller who changes it keeps a
  // consistent (if not perfectly re-derived) result, rather than fixing
  // pixel offsets valid only at the 20pt default.
  //
  // The footer has no equivalent margin-based lever at all: its vertical
  // position comes from am-ende's own fixed `dy: -13pt * k` (theme.typ),
  // not from margin.bottom -- confirmed by testing (setting margin.bottom
  // moved nothing). See sorbonne-footer-content's own move(dy: ..) for
  // that fix instead.
  let header-margin-top = 0.7375 * text-size
  let header-body-gap = 2.575 * text-size

  // presentate's own dark-mode default background (shared/visuals.typ's
  // own fallback wherever conf.dark-bg is read: rect(20%), rgb("#21232c")).
  // paper/ink swap to it/white in dark mode -- the same two values
  // core-template's own set page(fill:)/set text(fill:) switch to -- and
  // inverted: dark-mode tells typstage's own card()/callout() to use their
  // dark-surface branch instead of a light one on a dark background.
  let dark-bg = rgb("#21232c")

  let my-theme = tstg.theme(
    paper: if dark-mode { dark-bg } else { white },
    ink: if dark-mode { white } else { sorbonne-text },
    strong: colors.primary, accent: colors.primary,
    inverted: dark-mode,
    muted: gray.darken(10%), font: text-font,
    // Both explicit: typstage's own theme() defaults (size: 24pt,
    // title-size: 31pt) don't match presentate's -- left alone, every em
    // in the title slide, transitions and body text (all sized relative to
    // `size`) reads uniformly larger than presentate's real output, and
    // the ordinary-slide header (sized directly off `title-size`, see
    // theme.typ's `kopf`/`titel-text`) sits visibly lower, eating into the
    // body's own room. presentate's own header title is `text(size:
    // 1.25em, ...)` relative to conf.text-size -- title-size mirrors that
    // formula exactly, rather than hardcoding its resulting 25pt, so a
    // caller who changes text-size gets a consistently-scaled header too.
    size: text-size,
    title-size: text-size * 1.25,
    // See header-body-gap's own derivation above: cancels typstage's own
    // canvas-margin-top + title-size*1.35 reservation and replaces it with
    // presentate's real one (5 * text-size from the page top).
    head-gap: header-body-gap,
    // Room kept free at the bottom, the same 3em presentate reserves (its
    // page margin-bottom). typstage's default (24pt) fits its own footer, but
    // ours starts ~2.4 * text-size above the edge: content could run under it
    // without typstage counting the slide as too full. Must stay above that.
    foot-gap: 3 * text-size,
    // presentate's own sorbonne-header: fg-color is white in dark mode,
    // conf.text-color (sorbonne-text) otherwise -- the ordinary-slide
    // title text needs to switch the same way the page background does.
    title-fill: if dark-mode { white } else { sorbonne-text },
    header: "plain",
    footer: "fraction", progress: progress,
    title-slide: (t, s, geo) => sorbonne-title-slide(colors, dark-mode, t, s, geo),
    section: (t, s, geo) => sorbonne-section(
      colors, mapping, text-font, section-numbering,
      part-numbering-format, numbering-format,
      dark-mode, transition-part-layout, transition-section-layout, transition-roadmap-width,
      s,
    ),
  )

  show <ts-slide-title>: sorbonne-title-logo(colors, text-size, title-smallcaps, 2.5 * text-size, header-margin-top)
  show <ts-slide-footer>: sorbonne-footer-content(colors, footer-conf, text-size, mapping, part-numbering-format, numbering-format, resolved-short-title, resolved-short-author)

  // presentate colors its list/enum markers with conf.marker-color (see
  // src/core.typ's own set list(marker:)/set enum(numbering:), unchanged
  // there); typstage has no equivalent of its own, so a plain #list/#enum
  // in body content picked up t.ink (the theme's general text color,
  // sorbonne-text -- a dark navy) instead, reading as a color mismatch
  // even though every other element (card, callout, the transitions'
  // marker-color-based roadmap/numeral) was already using colors.marker
  // correctly via strong:/accent: on tstg.theme() above. Mirrored here,
  // same formulas (marker-color, not the raw primary -- lightened per
  // faculty in dark mode, see colors' own derivation above), so a plain
  // "- item"/"+ item" list matches presentate without every deck having
  // to restyle its own lists.
  set list(marker: ([•], [‣], [–]).map(m => text(fill: colors.marker, m)))
  set enum(numbering: (n) => text(fill: colors.marker, weight: "bold", str(n) + "."))

  show: tstg.presentation.with(
    title: title, subtitle: subtitle, author: author-block, date: date,
    theme: my-theme, slide-level: slide-level, section-numbering: section-numbering,
    // width left at typstage's own default on purpose; see aspect-ratio's
    // own derivation at the top of this function.
    height: slide-height,
    // left/right: 2.5 * text-size, matching presentate's real body-text
    // inset (apply-layout's body-inset-x, 2.5em default) -- body content
    // has no separate inset mechanism of its own the way the header and
    // footer do (both correct their own horizontal position independently
    // above; see their own comments), so it is entirely at the mercy of
    // whatever this canvas margin is.
    // top: recalibrated; see header-margin-top's own derivation above.
    // bottom: untouched (typstage's own default) on purpose -- nothing in
    // an ordinary slide's layout reads it (confirmed above), so changing
    // it would be a no-op dressed up as a fix.
    margin: (
      left: 2.5 * text-size, right: 2.5 * text-size,
      top: header-margin-top, bottom: tstg.slide-margin,
    ),
    ..rest,
  )
  body
}
