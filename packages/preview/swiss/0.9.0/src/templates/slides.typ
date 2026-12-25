// Slides: 16:9 presentations on the same grid and tokens.
//
//   = Section        -> section slide (dark, large number)
//   == Slide title   -> new slide with that title
// Everything between two headings is the content of one slide.

#import "../tokens.typ": resolve, merge, theme, u, pitch, line-gap
#import "../grid.typ": span-row-with, preview-grid, page-width
#import "../components.typ": old-name, names, author-meta, fill-of, one-of, base, content-rules, hrule-with, type-size-with, md, check-flags
#import "../band.typ": slots, page-band, number, logo-image
#import "../i18n.typ": format-date, str-for

// Presentation defaults; anything in `tokens` still wins.
#let presentation = (
  paper: "presentation-16-9",
  unit: 8mm,
  gutter: 6mm,
  margin: (left: 24mm, right: 16mm, top: 14mm, bottom: 18mm),
  size: (small: 12pt, body: 18pt, large: 28pt, display: 54pt),
  pitch: (small: 0.625, body: 1, large: 1.375, display: 2.5),
)

#let _section-state = state("swiss-slides-section", none)

// Pages without running footer: title, section, statement, focus slides.
#let _plain = <swiss-plain-slide>

// ---- Slide kinds ------------------------------------------------------------

/// A slide with one large statement, set in the display size.
/// Example: #statement[One sentence that stays.]
#let statement(body) = context {
  let t = theme.get()
  pagebreak(weak: true)
  [#metadata(none)#_plain]
  v(1fr)
  span-row-with(t, (t.columns - 2, type-size-with(t, "display", weight: "bold", body)))
  v(1fr)
  pagebreak(weak: true)
}

/// A full-bleed accent slide with white text.
/// Example: #focus[Questions?]
#let focus(body) = context {
  let t = theme.get()
  page(fill: t.accent, footer: none, {
    [#metadata(none)#_plain]
    set text(fill: white)
    v(1fr)
    span-row-with(t, (t.columns - 2, type-size-with(t, "display", weight: "bold", fill: white, body)))
    v(1fr)
  })
}

/// A slide filled edge to edge with an image, optional caption.
///   #full-image(image("photo.jpg"), caption: [Zurich, 1959])
/// - caption: none (default) | content. A small line over the picture, at the bottom
/// Example: #full-image(image("photo.jpg"), caption: [Zurich, 1959])
#let full-image(img, caption: none) = context {
  let t = theme.get()
  page(margin: 0pt, footer: none, {
    [#metadata(none)#_plain]
    set image(width: 100%, height: 100%, fit: "cover")
    img
    if caption != none {
      place(bottom + left, dx: t.margin.left, dy: -t.margin.bottom,
        box(fill: white, inset: u(t, 0.5), text(size: t.size.small, caption)))
    }
  })
}

// ---- Running parts ----------------------------------------------------------

// Running header and footer: not on title, section and other plain slides.
#let _not-plain() = not query(_plain).any(m => m.location().page() == here().page())

// Agenda: the sections, numbered like their section slides.
#let _agenda(t) = page(footer: none, context {
  [#metadata(none)#_plain]
  let sections = query(heading.where(level: 1))
  block(below: u(t, 1.5), type-size-with(t, "large", weight: "bold", str-for(t, "contents")))
  hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1))
  for (i, h) in sections.enumerate() {
    let num = if i < 9 { "0" + str(i + 1) } else { str(i + 1) }
    link(h.location(), span-row-with(t,
      (1, text(weight: "bold", fill: t.accent, num)),
      (9, h.body),
    ))
    v(u(t, 0.5), weak: true)
  }
})

#let _progress(t) = context {
  let n = here().page()
  let total = counter(page).final().first()
  if total > 1 and not query(_plain).any(m => m.location().page() == n) {
    place(bottom + left, rect(width: page-width() * n / total, height: t.stroke.heavy, fill: t.accent, stroke: none))
  }
}

// ---- Template -------------------------------------------------------------

/// 16:9 presentation: = makes a section slide, == starts a new slide.
///
/// - title, subtitle: shown on the title slide
/// - authors: string | content | array of strings (joined with commas)
/// - event: e.g. the conference or course
/// - date: auto (today) | datetime | content | none
/// - logo: none | path(..) | image(..). On the title slide; also `logo` in a
///   header or footer slot
/// - aspect: "16-9" (default) | "4-3"
/// - agenda: slide listing the sections after the title slide
/// - page-numbers: "1 / 1" (default) | "1" | none; the slide number in the footer
/// - footer: auto (title, section, slide number) | none | (left:, middle:,
///   right:, first:) slots | content (replaces the title)
/// - header: none (default) | slots | content, e.g. (right: logo)
/// - progress: thin accent progress bar at the bottom
/// - section-fill: "ink" (default) | "accent" | none, behind section slides
/// - tokens, accent: design overrides (merged over the presentation defaults)
/// - equation-numbering: "all" | "labelled" | none (default).
///   Which equations get a number: all, only those with a label, or none
/// - author, slide-numbers: (old name) stops the build with the new name
#let slides(
  title: none,
  subtitle: none,
  authors: none,
  event: none,
  date: auto,
  logo: none,
  aspect: "16-9",
  agenda: false,
  page-numbers: "1 / 1",
  footer: auto,
  header: none,
  progress: true,
  section-fill: "ink",
  equation-numbering: none,
  tokens: (:),
  accent: auto,
  author: auto,
  slide-numbers: auto,
  body,
) = {
  one-of("slides", "equation-numbering", equation-numbering, ("all", "labelled", none))
  old-name("slides", "author", author, "`authors` (a name or a list)")
  old-name("slides", "slide-numbers", slide-numbers, "`page-numbers: \"1 / 1\"`, `\"1\"` or `none`")
  one-of("slides", "page-numbers", page-numbers, ("1 / 1", "1", none))
  one-of("slides", "aspect", aspect, ("16-9", "4-3"))
  check-flags("slides", (agenda: agenda, progress: progress))
  let t = resolve(merge(merge(presentation, (paper: "presentation-" + aspect)), tokens), accent: accent, logo: logo)
  let logo = t.logo
  // A header needs room above the slide: a logo is one unit (8 mm) tall.
  if header != none { t.margin.top = calc.max(t.margin.top, u(t, 3)) }
  one-of("slides", "section-fill", section-fill, ("ink", "accent", "none", none))
  set document(title: if type(title) == str { title } else { none }, author: author-meta(authors))
  show: base.with(t)
  show: content-rules.with(t, equations: equation-numbering)
  set text(hyphenate: false)
  set page(
    header: page-band(t, kind: "header", when: _not-plain, rule: none, spans: (left: 6, right: 2),
      slots(header, (first: true), who: "slides", kind: "header")),
    // Plain content replaces the title only, in the title's style.
    footer: page-band(t, when: _not-plain, rule: none, spans: (left: 6, right: 2), slots(
      if type(footer) in (content, str) { (left: text(weight: "bold", fill: t.ink, md(footer))) } else { footer }, (
      left: text(weight: "bold", fill: t.ink, md(title)),
      middle: context _section-state.get(),
      right: number(t, style: page-numbers),
      first: true,
    ), who: "slides", keep: "right")),
    foreground: { if progress { _progress(t) }; preview-grid(t) },
  )
  set par(spacing: line-gap(t, 0.5))
  set list(spacing: line-gap(t, 0.25))
  set enum(spacing: line-gap(t, 0.25))
  set heading(numbering: none)

  // = Section
  show heading.where(level: 1): it => {
    let fill = fill-of(t, section-fill)
    let fg = if fill == none { t.ink } else { white }
    page(fill: fill, footer: none, context {
      let num = query(selector(heading.where(level: 1)).before(it.location())).len()
      // On this page, so the footer of the slide before keeps its section.
      _section-state.update(it.body)
      [#metadata(none)#_plain]
      set text(fill: fg)
      v(1fr)
      text(size: t.size.large, weight: "bold", fill: if fill == t.accent { white } else { t.accent },
        if num < 10 { "0" + str(num) } else { str(num) })
      v(u(t, 1))
      span-row-with(t, (t.columns - 2, type-size-with(t, "display", weight: "bold", fill: fg, it.body)))
      v(1fr)
    })
  }

  // == Slide title
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    block(below: u(t, 1.5), {
      type-size-with(t, "large", weight: "bold", it.body)
    })
  }
  show heading.where(level: 3): it => block(above: u(t, 1), below: u(t, 0.5), text(weight: "bold", fill: t.accent, it.body))

  // ---- Title slide
  page(footer: none, foreground: preview-grid(t), {
    [#metadata(none)#_plain]
    span-row-with(t,
      (3, logo-image(logo, u(t, 2), who: "slides")),
      (x: 7, span: 6, body: text(size: t.size.small, weight: "bold", if event != none { md(event) })),
    )
    v(1fr)
    hrule-with(t, strength: "heavy", color: t.accent, below: u(t, 1.5))
    span-row-with(t, (t.columns - 1, {
      type-size-with(t, "display", weight: "bold", md(title))
      if subtitle != none {
        v(u(t, 0.5))
        type-size-with(t, "large", fill: t.gray, md(subtitle))
      }
    }))
    v(u(t, 2))
    span-row-with(t,
      (6, names(authors)),
      (6, text(fill: t.gray, format-date(t, date))),
    )
  })
  if agenda { _agenda(t) }

  body
}
