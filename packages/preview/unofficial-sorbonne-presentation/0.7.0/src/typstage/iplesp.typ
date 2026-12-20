// DÉPRÉCIÉ (2026-10-29, v0.7.0) : l'Laboratory a été renommé Example Public
// Health Institute (SPH). Utiliser `sph-typstage-template` à la place (src/typstage/sph.typ,
// identique à ce thème hormis le nom et les logos). Ce fichier sera supprimé
// dans une version future -- voir PLAN-DEPRECATE-Laboratory.md (Phase B).
//
// Laboratory theme for typstage, mirroring core.typ's own Example port: same
// shared/visuals.typ drawing code, same native-render-transition (Phase 5,
// PLAN-FUSION.md) built from typstage 0.1.2's own introspection instead of
// a hidden-heading bridge -- reused as-is from core.typ. See that file's
// own module comment for the full rationale, unchanged here.
//
// What differs from Example, all straight from presentate's own
// src/themes/iplesp.typ, verbatim where a shared/visuals.typ hook already
// takes the value generically (title-bg-light/dark, header-layout: "stack",
// transition-part/section-layout: "grid" -- none of these needed a code
// change in shared/visuals.typ, only different conf values, confirmed by
// reading that file's own signatures before writing this):
//   - No faculty: an 8-color `theme:` palette instead (src/shared/
//     iplesp-palette.typ), each paired with a fixed alert color.
//   - Three logos (left/center/right), not one -- iplesp-logos-bar below,
//     with the same single-logo-override escape hatch (`logo-slide:`)
//     presentate's own iplesp-logos-bar has.
//   - Ordinary-slide header is "stack" (logo bar above the title), not
//     "grid" (logo beside it).
//   - Title-slide and section-transition backgrounds are a *pale tint* of
//     the accent color in light mode (`.lighten(80%)`), not the solid
//     accent Example uses -- so their text is colored/dark, not white.
//   - Both transition-part-layout and transition-section-layout default to
//     "grid" (Example: "centered"/"stack").
//
// Not ported, matching PLAN-FUSION.md's own scope for the fused package's
// first typstage release (Example only) and this file's own parity target
// (whatever Example's typstage port already has, no further): focus-slide,
// ending-slide, annex mode, per-slide subtitles (iplesp-header's own
// resolve-current-slide-meta().subtitle has no typstage equivalent -- a
// typstage slide's title show-rule receives only the title), math-font.

#import "@preview/typstage:0.3.0" as tstg
#import "../shared/visuals.typ" as visuals
#import "../shared/iplesp-palette.typ" as palette
#import "core.typ": (
  typstage-config-state, build-mapping,
  sorbonne-footer-content, native-render-transition,
  alert, muted, subtle,
  highlight-box, alert-box, example-box, algorithm-box, themed-block,
  slide-break, make-slide-break,
)

// --- Header: three-logo bar, or a single override logo ---------------------
//
// Mirrors presentate's own iplesp-logos-bar (src/themes/iplesp.typ) exactly,
// down to the double height-wrap on the default asset branch (the fallback
// image() already carries height: 2.2em, and the align() wrapper below sets
// it again via set-logo -- redundant but harmless, and confirmed presentate
// does the same: its own set-logo re-wraps get-logo()'s already-sized
// result the same way). colors.logo-left/-center/-right and colors.
// logo-slide are already fully resolved (dark-mode fallback included) by
// the time this runs -- see iplesp-typstage-template's own resolve-logo,
// unlike presentate's get-logo, which resolves inline on every call because
// presentate's dark-mode can differ page to page (handout mode); typstage's
// cannot, so resolving once up front is equivalent and simpler.
#let iplesp-logos-bar(colors) = {
  if colors.logo-slide != none {
    align(center + horizon, visuals.set-logo(colors.logo-slide, height: 2.5em))
  } else {
    grid(
      columns: (1fr, 1fr, 1fr), align: horizon,
      align(left, visuals.set-logo(colors.logo-left, height: 2.2em)),
      align(center, visuals.set-logo(colors.logo-center, height: 2.2em)),
      align(right, visuals.set-logo(colors.logo-right, height: 2.2em)),
    )
  }
}

// --- Section slide: delegates its drawing to shared/visuals.typ ------------
// Identical in structure to core.typ's sorbonne-section; only the conf
// values differ (grid layouts both levels, colored not white transition
// text, the three-logo bar top-right instead of one logo top-left).

#let iplesp-section(
  colors, mapping, text-font, section-numbering,
  part-numbering-format, numbering-format,
  dark-mode, transition-part-layout, transition-section-layout, transition-roadmap-width,
  t, geo, s,
) = {
  // Phase 5: native-render-transition (core.typ) replaces the old
  // hidden-heading + shared/visuals.typ's base-render-transition path --
  // see that function's own doc comment for why no ambient-scale
  // reproduction is needed here any more either.
  let conf = (
    mapping: mapping,
    dark-mode: dark-mode,
    text-font: text-font,
    marker-color: colors.marker,
    show-header-numbering: section-numbering == none,
    part-numbering-format: part-numbering-format,
    numbering-format: numbering-format,
    background-color: colors.transition-fill,
    // Unlike Example's always-white: matches presentate's own
    // iplesp-template conf (transition-text/active/title-color: all
    // final-primary, no dark-mode branch of their own).
    // native-render-transition's dark-mode branch falls back to
    // conf.dark-text (left unset here, so plain white) regardless of
    // these -- the same asymmetry presentate's own conf has, since its
    // dark-mode transition-fill (.darken(60%)) is dark enough for white
    // text either way.
    transition-text-color: colors.primary,
    transition-active-color: colors.primary,
    transition-title-color: colors.primary,
    transition-part-layout: transition-part-layout,
    transition-section-layout: transition-section-layout,
    transition-roadmap-width: transition-roadmap-width,
    // The two navigator-config `transitions.style` opacity values
    // iplesp-typstage-template used to set globally -- threaded here
    // directly now that nav.render-transition is no longer called.
    inactive-opacity: 0.4,
    completed-opacity: 0.4,
    // Missing in the first port: presentate's own iplesp-template
    // (src/themes/iplesp.typ) overrides both, smaller than
    // shared/visuals.typ's own generic defaults (2.5em/2.2em title,
    // 6em num, depending on transition-*-layout) -- without these two,
    // this theme's section/subsection transition numeral and title
    // rendered visibly larger than presentate's real output.
    transition-title-size: 2.2em,
    transition-num-size: 5em,
    // geo.margin/t.size, not hand-picked constants: the same values that
    // already drive the ordinary-slide logo bar (see iplesp-title-logo's own
    // doc comment below), so this bar can't drift from that one the way the
    // old 1.8em/0.9em inset did.
    transition-logo-func: (c) => place(top + left,
      block(width: 100%, inset: (x: geo.margin.left, top: geo.margin.top),
        text(size: t.size, iplesp-logos-bar(colors)))),
  )
  native-render-transition(s, conf)
}

// --- Title slide -------------------------------------------------------

#let iplesp-title-slide(colors, dark-mode, title-text-color, title-accent-color, t, s, geo) = {
  let conf = (
    dark-mode: dark-mode,
    primary-color: colors.primary,
    title-bg-light: colors.primary.lighten(80%),
    title-bg-dark: colors.primary.darken(60%),
    // Same geo.margin/t.size fix as transition-logo-func above.
    title-logo-func: (c) => place(top + left,
      block(width: 100%, inset: (x: geo.margin.left, top: geo.margin.top),
        text(size: t.size, iplesp-logos-bar(colors)))),
  )

  rect(fill: visuals.title-slide-bg-fill(conf), stroke: none, width: 100%, height: 100%)
  set text(fill: title-text-color, ..if t.font != none { (font: t.font) } else { (:) })

  // Sizes match presentate's own iplesp-title-slide exactly: title 2.8em,
  // subtitle 1.4em, stack-spacing 1.5em, date 0.9em.
  visuals.title-slide-content(conf, {
    place(horizon, pad(x: 3em, stack(dir: ttb, spacing: 1.5em,
      text(size: 2.8em, weight: "bold", fill: title-accent-color, smallcaps(s.title)),
      if s.subtitle != none {
        text(size: 1.4em, style: "italic", fill: title-text-color.transparentize(20%), s.subtitle)
      },
      v(1.5em),
      grid(
        columns: (2fr, 1fr), align: (left, right),
        if s.author != none { s.author },
        if s.date != none {
          align(bottom + right, text(size: 0.9em, fill: title-text-color.transparentize(20%), s.date))
        },
      ),
    )))
  })
}

// --- Header: logo bar above the title (typstage's "stack" header-layout
// equivalent), via a label show rule -----------------------------------
//
// text(size: text-size, ..) around the logo bar only -- confirmed directly
// (theme.typ, its own `titel-text = text(size: t.title-size * k, ...,
// [#s.title <ts-slide-title>])`) that this show rule's replacement runs
// *inside* that same text(size: title-size * k) wrapper, not at the deck's
// base text-size: title-size is 1.25 * text-size (see the template's own
// tstg.theme() call below), so iplesp-logos-bar's em-sized logos -- 2.2em,
// the same literal value presentate's own iplesp-logos-bar uses, which
// *is* drawn at base text-size there -- rendered 25% taller than
// presentate's real output until this reset. Found from a direct report
// that the logo row read taller in typstage, with less room left for the
// title/body below; reverified against examples/demo-iplesp.pdf after the
// fix. The title text itself (`it`) is left at the ambient title-size on
// purpose -- that one is the header title's own real size, not a bug.
#let iplesp-title-logo(colors, text-size, title-smallcaps) = it => stack(dir: ttb, spacing: 0.5em,
  text(size: text-size, iplesp-logos-bar(colors)),
  if title-smallcaps { smallcaps(it) } else { it },
)

// --- Public entry point ------------------------------------------------

/// Laboratory look, on typstage. Used the same way `iplesp-template` is used in
/// typst-unofficial-sorbonne-presentation: `#show: iplesp-typstage-template.with(title: .., ...)`.
///
/// No annex mode here, for the same reason core.typ's sorbonne-typstage-template
/// has none: presentate's appendix() resets pagination state that belongs to
/// presentate specifically. See that function's own doc comment.
#let iplesp-typstage-template(
  title: none,
  subtitle: none,
  author: none,
  affiliation: none,
  date: datetime.today().display(),
  aspect-ratio: "16-9",
  theme: "blue",
  primary-color: none,
  alert-color: none,
  logo-slide: none,
  logo-left: none,
  logo-center: none,
  logo-right: none,
  logo-left-transition: none,
  logo-center-transition: none,
  logo-right-transition: none,
  slide-level: 3,
  section-numbering: none,
  // Matches presentate's own iplesp-template defaults (src/themes/
  // iplesp.typ) exactly. Previously hardcoded here rather than exposed --
  // fixed as a follow-up to PLAN-FUSION.md's Phase 5.
  numbering-format: "1.1",
  part-numbering-format: "I",
  title-smallcaps: true,
  transition-part-layout: "grid",
  transition-section-layout: "grid",
  transition-roadmap-width: 60%,
  footer-title: true,
  footer-author: true,
  short-title: none,
  short-author: none,
  text-font: "Lato",
  text-size: 20pt,
  code-font: ("Fira Code", "DejaVu Sans Mono"),
  dark-mode: false,
  progress: "none",
  ..rest,
  body,
) = {
  assert(aspect-ratio in ("16-9", "4-3"), message:
    "iplesp-typstage-template: aspect-ratio is \"16-9\" or \"4-3\", not "
    + repr(aspect-ratio))
  // See core.typ's own sorbonne-typstage-template for the full derivation;
  // unchanged here.
  let slide-height = if aspect-ratio == "4-3" {
    tstg.slide-width * 3 / 4
  } else { auto }

  let resolved-theme = palette.resolve-theme(theme)
  let final-primary = if primary-color != none { primary-color } else { resolved-theme.primary }
  // No dark-mode-specific fallback here, unlike Example's alert -- matches
  // presentate's own iplesp-template exactly: an explicit override always
  // wins, otherwise the theme's own paired alert color, dark mode or not.
  let final-alert = if alert-color != none { alert-color } else { resolved-theme.alert }

  // marker-color: plain white in dark mode (no per-faculty lighten formula
  // to mirror -- Laboratory has no faculty concept), final-primary in light
  // mode. Matches presentate's own conf.marker-color exactly.
  let final-marker-color = if dark-mode { white } else { final-primary }

  // logo-*-transition falls back to the plain logo-* override, then to the
  // bundled asset -- "-white" suffixed in dark mode. Resolved once here
  // (dark-mode is static per typstage compile, unlike presentate's own
  // per-page handout branch), unlike presentate's get-logo, which resolves
  // inline on every call for exactly that reason it doesn't need to hold
  // here. def-path/height match presentate's own get-logo exactly.
  let resolve-logo(override, trans-override, def-path) = {
    if dark-mode {
      if trans-override != none { trans-override }
      else if override != none { override }
      else { image("../../assets/iplesp/" + def-path + "-white.png", height: 2.2em) }
    } else {
      if override != none { override }
      else { image("../../assets/iplesp/" + def-path + ".png", height: 2.2em) }
    }
  }
  let final-logo-left = resolve-logo(logo-left, logo-left-transition, "inserm")
  let final-logo-center = resolve-logo(logo-center, logo-center-transition, "iplesp")
  let final-logo-right = resolve-logo(logo-right, logo-right-transition, "iplesp-sante")

  let colors = (
    primary: final-primary,
    marker: final-marker-color,
    alert: final-alert,
    // Pale tint in light mode, not solid: matches presentate's own
    // conf.transition-fill for Laboratory exactly (Example's is solid/
    // darkened; this theme's is lightened/darkened).
    transition-fill: if dark-mode { final-primary.darken(60%) } else { final-primary.lighten(80%) },
    logo-slide: logo-slide,
    logo-left: final-logo-left,
    logo-center: final-logo-center,
    logo-right: final-logo-right,
  )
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

  // dark-mode ? iplesp-darktext : iplesp-text -- the ambient title-slide
  // text color; and the *accent* color used for the line/main title, which
  // is colored (final-primary) rather than iplesp-text in light mode.
  // Matches presentate's own iplesp-title-slide exactly (two different
  // colors, not one).
  let title-text-color = if dark-mode { palette.iplesp-darktext } else { palette.iplesp-text }
  let title-accent-color = if dark-mode { palette.iplesp-darktext } else { final-primary }

  // Spacing 0.6em (not core.typ's Example 1.2em): matches presentate's own
  // iplesp-title-slide stack(spacing: 0.6em, author, affiliation) exactly.
  // Colors baked in here, at template-call time, since typstage's
  // presentation() takes one already-resolved author: content slot --
  // unlike presentate's iplesp-title-slide, which colors them at draw time
  // because conf.dark-mode there could (in principle) differ per handout
  // page; typstage's cannot, so this is equivalent.
  let author-block = if author == none and affiliation == none { none } else {
    stack(dir: ttb, spacing: 0.6em,
      if author != none { text(size: 1.2em, weight: "bold", fill: title-text-color, author) },
      if affiliation != none { text(size: 1em, fill: title-text-color.transparentize(20%), affiliation) },
    )
  }

  // header-margin-top: unchanged from core.typ's own sorbonne-typstage-
  // template -- the canvas-margin-top lever it corrects is unaffected by
  // what gets drawn inside the reserved space, only by where that space
  // starts, which is the same for both themes.
  //
  // header-body-gap is NOT the same 2.575 * text-size Example uses,
  // though, and this one genuinely differs: Example's header show-rule
  // draws ONE row (logo beside title, "grid" header-layout); Laboratory's own
  // draws TWO, stacked (iplesp-logos-bar above the title, "stack"
  // header-layout) -- confirmed the difference matters by testing: at
  // Example's own 2.575 * text-size, Laboratory's title visibly overlapped the
  // slide body below it (measured directly against a real presentate
  // compile of the same content: presentate's own title-to-body gap is
  // ~59px at 110ppi/20pt; typstage's, with the unmodified constant, was
  // negative -- the two blocks touched). 5.275 * text-size (2.575 + a
  // further 2.7, close to the logo bar's own height plus its 0.5em stack
  // spacing to the title) reproduces that same ~59px gap; reverified after
  // the change, no more overlap, and the two engines' output matches
  // closely enough to read as the same slide.
  let header-margin-top = 0.7375 * text-size
  let header-body-gap = 3.595 * text-size

  let my-theme = tstg.theme(
    paper: if dark-mode { palette.iplesp-darkbg } else { white },
    ink: if dark-mode { palette.iplesp-darktext } else { palette.iplesp-text },
    strong: colors.primary, accent: colors.primary,
    inverted: dark-mode,
    muted: gray.darken(10%), font: text-font,
    size: text-size,
    title-size: text-size * 1.25,
    head-gap: header-body-gap,
    // Clears the shared footer; see core.typ's own foot-gap.
    foot-gap: 3 * text-size,
    title-fill: if dark-mode { palette.iplesp-darktext } else { palette.iplesp-text },
    header: "plain",
    footer: "fraction", progress: progress,
    title-slide: (t, s, geo) => iplesp-title-slide(
      colors, dark-mode, title-text-color, title-accent-color, t, s, geo,
    ),
    section: (t, s, geo) => iplesp-section(
      colors, mapping, text-font, section-numbering,
      part-numbering-format, numbering-format,
      dark-mode, transition-part-layout, transition-section-layout, transition-roadmap-width,
      t, geo, s,
    ),
  )

  show <ts-slide-title>: iplesp-title-logo(colors, text-size, title-smallcaps)
  // sorbonne-footer-content (core.typ) is fully generic despite its name --
  // reused as-is; see this file's own module comment.
  show <ts-slide-footer>: sorbonne-footer-content(colors, footer-conf, text-size, mapping, part-numbering-format, numbering-format, resolved-short-title, resolved-short-author)

  set list(marker: ([•], [‣], [–]).map(m => text(fill: colors.marker, m)))
  set enum(numbering: (n) => text(fill: colors.marker, weight: "bold", str(n) + "."))

  show: tstg.presentation.with(
    title: title, subtitle: subtitle, author: author-block, date: date,
    theme: my-theme, slide-level: slide-level, section-numbering: section-numbering,
    height: slide-height,
    margin: (
      left: 2.5 * text-size, right: 2.5 * text-size,
      top: header-margin-top, bottom: tstg.slide-margin,
    ),
    ..rest,
  )
  body
}
