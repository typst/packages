// Thème SPH (Example Public Health Institute, ex-Laboratory) pour typstage.
// Copie de src/typstage/iplesp.typ, renommée : seuls le dossier d'assets
// (assets/iplesp/ -> assets/sph/) et les noms de logo par défaut ("iplesp"
// -> "sph", "iplesp-sante" -> "sph-sante") changent, le reste (native-
// render-transition, layout, header, title-slide) est identique. Le thème
// iplesp a vocation à disparaître (l'institut a changé de nom) ; les deux
// thèmes coexistent le temps de la transition -- voir ce fichier pour tout
// commentaire d'origine sur la mécanique typstage elle-même (Phase 5,
// PLAN-FUSION.md, dérivation du header-body-gap, etc.), inchangée ici.

#import "@preview/typstage:0.3.0" as tstg
#import "../shared/visuals.typ" as visuals
#import "../shared/sph-palette.typ" as palette
#import "core.typ": (
  typstage-config-state, build-mapping,
  sorbonne-footer-content, native-render-transition,
  alert, muted, subtle,
  highlight-box, alert-box, example-box, algorithm-box, themed-block,
  slide-break, make-slide-break,
)

// --- Header: three-logo bar, or a single override logo ---------------------
#let sph-logos-bar(colors) = {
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

#let sph-section(
  colors, mapping, text-font, section-numbering,
  part-numbering-format, numbering-format,
  dark-mode, transition-part-layout, transition-section-layout, transition-roadmap-width,
  t, geo, s,
) = {
  let conf = (
    mapping: mapping,
    dark-mode: dark-mode,
    text-font: text-font,
    marker-color: colors.marker,
    show-header-numbering: section-numbering == none,
    part-numbering-format: part-numbering-format,
    numbering-format: numbering-format,
    background-color: colors.transition-fill,
    transition-text-color: colors.primary,
    transition-active-color: colors.primary,
    transition-title-color: colors.primary,
    transition-part-layout: transition-part-layout,
    transition-section-layout: transition-section-layout,
    transition-roadmap-width: transition-roadmap-width,
    inactive-opacity: 0.4,
    completed-opacity: 0.4,
    transition-title-size: 2.2em,
    transition-num-size: 5em,
    // geo.margin/t.size, not hand-picked constants: the same values that
    // already drive the ordinary-slide logo bar (see sph-title-logo's own
    // doc comment below), so this bar can't drift from that one the way the
    // old 1.8em/0.9em inset did.
    transition-logo-func: (c) => place(top + left,
      block(width: 100%, inset: (x: geo.margin.left, top: geo.margin.top),
        text(size: t.size, sph-logos-bar(colors)))),
  )
  native-render-transition(s, conf)
}

// --- Title slide -------------------------------------------------------

#let sph-title-slide(colors, dark-mode, title-text-color, title-accent-color, t, s, geo) = {
  let conf = (
    dark-mode: dark-mode,
    primary-color: colors.primary,
    title-bg-light: colors.primary.lighten(80%),
    title-bg-dark: colors.primary.darken(60%),
    // Same geo.margin/t.size fix as transition-logo-func above.
    title-logo-func: (c) => place(top + left,
      block(width: 100%, inset: (x: geo.margin.left, top: geo.margin.top),
        text(size: t.size, sph-logos-bar(colors)))),
  )

  rect(fill: visuals.title-slide-bg-fill(conf), stroke: none, width: 100%, height: 100%)
  set text(fill: title-text-color, ..if t.font != none { (font: t.font) } else { (:) })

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
#let sph-title-logo(colors, text-size, title-smallcaps) = it => stack(dir: ttb, spacing: 0.5em,
  text(size: text-size, sph-logos-bar(colors)),
  if title-smallcaps { smallcaps(it) } else { it },
)

// --- Public entry point ------------------------------------------------

/// SPH look, on typstage. Used the same way `sph-template` is used in
/// typst-unofficial-sorbonne-presentation: `#show: sph-typstage-template.with(title: .., ...)`.
///
/// No annex mode here, for the same reason core.typ's sorbonne-typstage-template
/// has none: presentate's appendix() resets pagination state that belongs to
/// presentate specifically. See that function's own doc comment.
#let sph-typstage-template(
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
    "sph-typstage-template: aspect-ratio is \"16-9\" or \"4-3\", not "
    + repr(aspect-ratio))
  let slide-height = if aspect-ratio == "4-3" {
    tstg.slide-width * 3 / 4
  } else { auto }

  let resolved-theme = palette.resolve-theme(theme)
  let final-primary = if primary-color != none { primary-color } else { resolved-theme.primary }
  let final-alert = if alert-color != none { alert-color } else { resolved-theme.alert }

  let final-marker-color = if dark-mode { white } else { final-primary }

  let resolve-logo(override, trans-override, def-path) = {
    if dark-mode {
      if trans-override != none { trans-override }
      else if override != none { override }
      else { image("../../assets/sph/" + def-path + "-white.png", height: 2.2em) }
    } else {
      if override != none { override }
      else { image("../../assets/sph/" + def-path + ".png", height: 2.2em) }
    }
  }
  let final-logo-left = resolve-logo(logo-left, logo-left-transition, "inserm")
  let final-logo-center = resolve-logo(logo-center, logo-center-transition, "sph")
  let final-logo-right = resolve-logo(logo-right, logo-right-transition, "sph-sante")

  let colors = (
    primary: final-primary,
    marker: final-marker-color,
    alert: final-alert,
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

  let title-text-color = if dark-mode { palette.sph-darktext } else { palette.sph-text }
  let title-accent-color = if dark-mode { palette.sph-darktext } else { final-primary }

  let author-block = if author == none and affiliation == none { none } else {
    stack(dir: ttb, spacing: 0.6em,
      if author != none { text(size: 1.2em, weight: "bold", fill: title-text-color, author) },
      if affiliation != none { text(size: 1em, fill: title-text-color.transparentize(20%), affiliation) },
    )
  }

  let header-margin-top = 0.7375 * text-size
  let header-body-gap = 3.595 * text-size

  let my-theme = tstg.theme(
    paper: if dark-mode { palette.sph-darkbg } else { white },
    ink: if dark-mode { palette.sph-darktext } else { palette.sph-text },
    strong: colors.primary, accent: colors.primary,
    inverted: dark-mode,
    muted: gray.darken(10%), font: text-font,
    size: text-size,
    title-size: text-size * 1.25,
    head-gap: header-body-gap,
    // Clears the shared footer; see core.typ's own foot-gap.
    foot-gap: 3 * text-size,
    title-fill: if dark-mode { palette.sph-darktext } else { palette.sph-text },
    header: "plain",
    footer: "fraction", progress: progress,
    title-slide: (t, s, geo) => sph-title-slide(
      colors, dark-mode, title-text-color, title-accent-color, t, s, geo,
    ),
    section: (t, s, geo) => sph-section(
      colors, mapping, text-font, section-numbering,
      part-numbering-format, numbering-format,
      dark-mode, transition-part-layout, transition-section-layout, transition-roadmap-width,
      t, geo, s,
    ),
  )

  show <ts-slide-title>: sph-title-logo(colors, text-size, title-smallcaps)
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
