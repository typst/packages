#import "@preview/zebraw:0.6.3": *

#let izzy-speaker-note(body, generated: false) = metadata((
  kind: "izzy-speaker-note",
  body: body,
  generated: generated,
))

/// Attaches speaker-note content to the current slide.
///
/// Notes after a section heading belong to its divider slide. Put a note
/// after an explicit `pagebreak()` within a content slide to attach it to that
/// continuation. Enable note panels with `slides(speaker-notes: true)`.
#let speaker-note(body) = izzy-speaker-note(body)

// Footnotes run-in ------------------------------------------------------------
// Override #footnote to render entries in a compact run-in list at the bottom
// of the content. `newline: true` forces a line break before that entry.
// `break` is a Typst keyword, so the argument is named `newline`.
//
// This override must be defined at module scope because content passed to
// `slides(...)` is evaluated in the caller's scope before the function call.
// A wildcard import therefore shadows Typst's native `footnote` in the caller.
// The theme retains access to the native element through `izzy-native-footnote`.
#let izzy-native-footnote = footnote
#let izzy-fn-breaks = state("izzy-fn-breaks", ())

/// Replaces Typst's native `footnote` after a wildcard theme import.
///
/// It accepts the native footnote arguments plus `newline: true`, which starts
/// this entry on a new line in the theme's compact run-in footnote list.
#let footnote(..args) = {
  let brk = args.named().at("newline", default: false)
  // Forward every other named argument to the native footnote.
  let fwd = (:)
  for (k, v) in args.named() {
    if k != "newline" { fwd.insert(k, v) }
  }
  // A label reference does not create a numbered entry. Record the line-break
  // flag only for real notes to stay aligned with the global footnote counter.
  let is-ref = args.pos().len() > 0 and type(args.pos().first()) == label
  if not is-ref { izzy-fn-breaks.update(a => a + (brk,)) }
  izzy-native-footnote(..args.pos(), ..fwd)
}

// Whether page `pg` contains a call to #footnotes-display().
#let izzy-page-has-display(pg) = query(metadata).any(m => (
  type(m.value) == dictionary
    and m.value.at("kind", default: "") == "izzy-footnotes-display"
    and m.location().page() == pg
))

// Build the run-in list from footnote elements. Must be called in context.
#let izzy-render-notes(notes) = {
  let breaks = izzy-fn-breaks.final()
  set text(0.8em)
  let out = []
  for (index, note) in notes.enumerate() {
    let k = counter(izzy-native-footnote).at(note.location()).first()
    let brk = breaks.at(k - 1, default: false)
    let marker = super(numbering(note.numbering, k))
    if index > 0 {
      out += if brk { linebreak() } else { h(1em) }
    }
    out += marker + h(0.35em) + note.body
  }
  out
}

/// Renders the current page's footnotes at the call site instead of at the
/// bottom of the page. Without this call, footnotes remain at the bottom.
#let footnotes-display() = context {
  let pg = here().page()
  let notes = query(izzy-native-footnote).filter(n => n.location().page() == pg)
  if notes.len() > 0 {
    v(0.7em)
    izzy-render-notes(notes)
  }
  metadata((kind: "izzy-footnotes-display")) // Suppress the bottom list.
}

/// Creates a visible, numbered section slide excluded from the table of
/// contents. Its child slides remain visible in the section overview.
#let hidden-section(title) = heading(
  level: 1,
  outlined: false,
  title,
)

#let izzy-light-card-color(accent) = accent.lighten(90%).darken(2%)
#let izzy-card-fill = state("izzy-card-fill", izzy-light-card-color(blue))

/// Creates a full-width box with the deck's card fill and forwards other box options.
#let card(body, width: 100%, fill: auto, radius: 4pt, inset: 6pt, ..options) = context {
  box(
    width: width,
    fill: if fill == auto { izzy-card-fill.get() } else { fill },
    radius: radius,
    inset: inset,
    ..options,
    body,
  )
}

/// Wraps an image in a rounded box. Pass box options first, then image arguments.
#let rdimage(radius: 4pt, clip: true, ..box-options) = (..image-args) => {
  box(radius: radius, clip: clip, ..box-options, image(..image-args))
}

/// Wraps a table in a rounded box. Pass box options first, then table arguments.
#let rdtable(radius: 4pt, clip: true, stroke: 1pt, ..box-options) = (..table-args) => {
  box(radius: radius, clip: clip, stroke: stroke, ..box-options, table(..table-args))
}

/// Builds and styles a complete slide deck.
///
/// - `content` accepts arbitrary Typst content. Level-one headings create
///   section slides and level-two headings create content slides.
/// - `title` is required even when `first-slide` is `false`.
/// - `font` sets the presentation font; `subtitle` and `date` configure the
///   generated title slide.
/// - `authors` accepts one author or an array and supplies document metadata.
/// - `title-logo` accepts one item or an array. The same logos appear in
///   the title band and the center of contents and content slide footers.
/// - `ratio` controls one slide's width-to-height ratio. Slide height is fixed
///   at `10.5cm`.
/// - `accent-color` sets the decorative accent and defaults to blue.
/// - `dark-theme` enables an accent-tinted Solarized dark palette.
///   `text-color` and `bg-color` default to the selected palette's colors.
/// - `first-slide` controls automatic title-slide generation; `toc` controls
///   automatic table-of-contents generation.
/// - `speaker-notes` adds a notes panel beside every slide and therefore
///   doubles the physical PDF page width. Section notes appear on the divider
///   slide. Content-slide notes follow their `pagebreak()` segment.
/// - `title-note` and `toc-note` accept arbitrary content for their generated
///   slides. They do not enable speaker notes. Each is ignored when its related
///   generated slide is disabled, and the ToC note appears only on its first
///   physical page.
/// - `counter-total` selects `current / total` page numbering. The total
///   includes title, contents, section, content, and continuation pages.
/// - `contents-label` changes the ToC title and its footer label.
/// - `slide-label` changes the label shown only in speaker-note panels.
#let slides(
  content,
  title: none,
  font: "Alegreya",
  subtitle: none,
  date: none,
  authors: (),
  title-logo: (),
  ratio: 4 / 3,
  accent-color: blue,
  dark-theme: false,
  text-color: auto,
  first-slide: true,
  bg-color: auto,
  toc: true,
  speaker-notes: false,
  title-note: none,
  toc-note: none,
  counter-total: true,
  contents-label: [Contents],
  slide-label: [Slide],
) = {
  let height = 10.5cm
  let slide-width = ratio * height
  let notes-width = if speaker-notes { slide-width } else { 0pt }

  // The models use a 16 cm canvas and a 12 pt typographic unit.
  let model-scale = height / 16cm
  let unit = 12pt * model-scale
  let inset = 1.3cm * model-scale
  let cover-top = 10 * unit
  let header-top = 2 * unit
  let header-height = 4 * unit
  let footer-height = 2.6 * unit
  let logo-band-height = 5 * unit
  let body-width = slide-width - 2 * inset
  let body-top = 6.5 * unit
  let body-bottom = 3.5 * unit
  let panel-top = 4.5 * unit
  let panel-padding = 6pt
  let panel-footnote-gap = 5pt
  let footnote-bottom-trim = 5pt
  let slide-margins(side: inset, top: body-top, bottom: body-bottom) = (
    left: side,
    right: side + notes-width,
    top: top,
    bottom: bottom,
  )

  if type(title-logo) != array {
    title-logo = (title-logo,)
  }
  let title-logos = title-logo.filter(logo => logo != none)

  let palette = if dark-theme {
    let accent = rgb(accent-color).opacify(100%)
    let tint(base, amount) = color.mix((base, 100% - amount), (accent, amount), space: rgb)
    let background = tint(rgb("#002b36"), 12%)
    let surface = color.mix((background, 80%), (rgb("#073642"), 20%), space: rgb)
    let stroke = accent.lighten(35%)
    (
      background: background,
      text: tint(white, 24%),
      panel: tint(surface, 4%).transparentize(16%),
      card: tint(rgb("#073642"), 10%),
      block: tint(surface, 10%),
      header: tint(surface, 16%),
      reference: tint(surface, 20%),
      glow: accent,
      link-stroke: stroke,
      quote-stroke: stroke,
    )
  } else {
    (
      background: white,
      text: black,
      panel: accent-color.lighten(95%).transparentize(16%),
      card: izzy-light-card-color(accent-color),
      block: accent-color.lighten(90%),
      header: accent-color.lighten(65%),
      reference: accent-color.lighten(50%),
      glow: accent-color,
      link-stroke: accent-color,
      quote-stroke: accent-color.lighten(50%),
    )
  }
  let bg-color = if bg-color == auto { palette.background } else { bg-color }
  let text-color = if text-color == auto { palette.text } else { text-color }

  let band(band-height) = place(bottom, rect(
    width: 100%,
    height: band-height,
    fill: palette.block,
  ))
  let glow(alignment, dx, dy, angle, ellipse-width, ellipse-height, stops) = place(
    alignment,
    dx: dx * model-scale,
    dy: dy * model-scale,
    rotate(angle, ellipse(
      width: ellipse-width * model-scale,
      height: ellipse-height * model-scale,
      fill: gradient.radial(
        ..stops.map(((opacity, offset)) => (palette.glow.transparentize(100% - opacity), offset)),
        center: (50%, 50%),
        radius: 50%,
      ),
    )),
  )
  let slide-background(artwork, has-panel: false) = {
    let panel = if has-panel {
      context {
        let page-num = here().page()
        let footnote-area = query(metadata.where(value: "izzy-footnote-area")).find(marker => (
          marker.location().page() == page-num
        ))
        let bottom = height - body-bottom
        if footnote-area != none and not izzy-page-has-display(page-num) {
          bottom = calc.min(bottom, footnote-area.location().position().y - panel-footnote-gap)
        }
        if bottom > panel-top {
          place(top + left, dx: inset, dy: panel-top, rect(
            width: body-width,
            height: bottom - panel-top,
            radius: 4pt,
            fill: palette.panel,
            stroke: none,
          ))
        }
      }
    }

    place(top + left, block(
      width: slide-width,
      height: height,
      clip: true,
      artwork + panel,
    ))
  }
  let cover-stops = ((0%, 0%), (10%, 70%), (20%, 100%))
  let content-stops = ((0%, 0%), (2%, 80%), (12%, 100%))
  let title-background = slide-background(
    glow(top + right, -10cm, 9cm, -65deg, 500pt, 600pt, ((0%, 0%), (10%, 90%), (20%, 100%)))
      + glow(bottom + right, 150pt + 1.3cm, -60pt + 1cm, 20deg, 1050pt, 750pt, cover-stops)
      + band(logo-band-height),
  )
  let section-background = slide-background(
    glow(horizon + left, -150pt, -20pt, 67deg, 800pt, 700pt, cover-stops),
  )
  let content-artwork = (
    glow(top + left, -400pt, 5cm, -25deg, 800pt, 700pt, content-stops)
      + glow(bottom + right, 290pt, -4cm, -30deg, 450pt, 450pt, content-stops)
      + band(footer-height)
  )
  let content-background = slide-background(content-artwork, has-panel: true)
  let contents-background = slide-background(content-artwork)

  // Measure the content at its natural size before scaling either dimension.
  let fit(body, max-width, max-height) = {
    let size = measure(body)
    let factor = calc.min(
      1,
      max-width / calc.max(1pt, size.width),
      max-height / calc.max(1pt, size.height),
    )
    if factor < 1 { scale(factor * 100%, reflow: true, body) } else { body }
  }
  let logo-row(logos) = stack(dir: ltr, spacing: unit, ..logos.map(logo => align(horizon, logo)))

  // Setup
  set text(font: font, fill: text-color, 1em)
  set document(
    title: title,
    author: authors,
  )
  set heading(numbering: "1.a")
  let slide-counter(current, total) = if counter-total {
    [#current / #total]
  } else {
    current
  }

  let notes-panel = context {
    let page-num = here().page()
    let current = counter(page).at(here()).first()
    let total = counter(page).final().first()

    let section-headings = heading.where(level: 1)
    let slide-headings = heading.where(level: 2)
    let section = query(section-headings).rev().find(h => h.location().page() <= page-num)
    let subsection = query(slide-headings).rev().find(h => h.location().page() <= page-num)

    // The section layout may push trailing metadata to the following page.
    // Use document order to find the section that owns each note.
    let section-page = none
    let notes = ()
    for element in query(section-headings.or(slide-headings).or(metadata)) {
      if element.func() == heading {
        section-page = if element.level == 1 { element.location().page() } else { none }
      } else {
        let value = element.value
        if type(value) == dictionary and value.at("kind", default: "") == "izzy-speaker-note" {
          let on-section = section-page != none and not value.at("generated", default: false)
          let note-page = if on-section { section-page } else { element.location().page() }
          if note-page == page-num {
            notes.push(value.body)
          }
        }
      }
    }

    place(
      left + top,
      dx: slide-width,
      block(
        width: slide-width,
        height: height,
        fill: bg-color,
        inset: (x: 0.8cm, top: 0.8cm, bottom: 0.96cm),
      )[
        #block(
          width: 100%,
          fill: palette.header,
          inset: 8pt,
          radius: 2pt,
          below: 0.6em,
        )[
          #set text(0.85em)
          #if section != none { strong(section.body) } else { [—] }
          #v(0.3em)
          #if subsection != none { subsection.body } else { [—] }
          #v(0.3em)
          #text(weight: "bold")[#slide-label #slide-counter(current, total)]
        ]
        #if notes.len() > 0 {
          for note in notes {
            note
            v(0.5em)
          }
        } else {
          align(horizon)[—]
        }
      ],
    )
  }

  let slide-header(title-content, content-slide: false) = context {
    let offset = if content-slide { panel-padding } else { 0pt }
    let max-height = if content-slide { panel-top - header-top - 2pt } else { header-height }
    let text-edges = if content-slide { (bottom-edge: "descender") } else { (:) }
    let heading = block(
      width: body-width,
      text(2 * unit, weight: "bold", style: "italic", ..text-edges, title-content),
    )
    place(top + left, dx: -offset, dy: header-top, fit(heading, body-width, max-height))
  }

  let slide-footer(label, offset: 0pt, show-logos: false) = context {
    let current = counter(page).at(here()).first()
    let total = counter(page).final().first()
    let number = text(unit, style: "italic")[#slide-counter(current, total)]
    let number-width = measure(number).width
    let logos = if show-logos and title-logos.len() > 0 {
      let max-width = calc.min(0.4 * body-width, body-width - 2 * (number-width + unit))
      fit(logo-row(title-logos), max-width, 0.7 * footer-height)
    } else { [] }
    let logo-size = measure(logos)
    let label-width = if logo-size.width > 0pt {
      (body-width - logo-size.width) / 2 - unit
    } else {
      body-width - number-width - unit
    }
    let caption = block(width: label-width, text(unit, style: "italic", label))

    place(bottom + left, dx: -offset, dy: -unit, fit(caption, label-width, 1.25 * unit))
    if logo-size.width > 0pt {
      // Blending with the band color softens the logos and their transparent edges.
      let muted-logos = block(
        width: logo-size.width,
        height: logo-size.height,
        logos + place(top + left, rect(
          width: 100%,
          height: 100%,
          fill: palette.block.transparentize(50%),
          stroke: none,
        )),
      )
      place(bottom + center, block(height: footer-height, align(horizon, muted-logos)))
    }
    place(bottom + right, dx: offset, dy: -unit, number)
  }

  set page(
    fill: bg-color,
    width: slide-width + notes-width,
    height: height,
    margin: slide-margins(
      side: inset + panel-padding,
      top: panel-top + panel-padding,
      bottom: body-bottom + panel-padding,
    ),
    background: content-background,
    foreground: if speaker-notes { notes-panel } else { none },
    header-ascent: 0pt,
    footer-descent: 0pt,
    header: context {
      let physical-page = here().page()
      let headings = query(selector(heading.where(level: 2)))
      let heading = headings.rev().find(x => x.location().page() <= physical-page)

      let title-content = if heading != none {
        let continuation = physical-page - heading.location().page()
        [
          #heading.body
          #if continuation > 0 [
            #{ numbering("(i)", continuation + 1) }
          ]
        ]
      }

      slide-header(title-content, content-slide: true)
    },
    footer: context {
      let page-num = here().page()
      let section = query(heading.where(level: 1)).rev().find(h => h.location().page() <= page-num)
      slide-footer(
        if section != none { section.body } else { [—] },
        offset: panel-padding,
        show-logos: true,
      )
    },
  )

  izzy-card-fill.update(palette.card)

  show heading.where(level: 1): section => {
    pagebreak(weak: true)
    set page(
      header: none,
      footer: slide-footer(title),
      margin: slide-margins(top: cover-top),
      background: section-background,
    )
    context {
      let ordered = query(heading.where(level: 1).or(heading.where(level: 2)))
      let start = ordered.position(h => h.location() == section.location())
      let children = ()
      if start != none {
        for child in ordered.slice(start + 1) {
          if child.level == 1 { break }
          children.push(link(child.location(), child.body))
        }
      }

      block(width: 0.76 * slide-width)[
        #block(below: 0.6 * unit, text(
          3.3 * unit,
          weight: "bold",
          style: "italic",
          section.body,
        ))
        #if children.len() > 0 {
          set text(1.4 * unit, weight: "regular", style: "italic")
          enum(numbering: "1.", ..children)
        }
      ]
    }
  }
  show heading.where(level: 2): pagebreak(weak: true) // this is where the magic happens
  show heading: set text(1.1em)

  // ADDITIONAL STYLING --------------------------------------------------
  // Terms
  show terms.item: it => {
    stack(
      block(width: 100%, inset: 5pt, fill: palette.header, radius: (top: 0.2em, bottom: 0cm), strong(it.term)),
      block(width: 100%, inset: 5pt, fill: palette.block, radius: (top: 0cm, bottom: 0.2em), it.description),
    )
  }

  // Code
  set raw(theme: none)
  show raw.where(block: false): it => {
    box(fill: palette.block, inset: 1pt, radius: 1pt, baseline: 1pt)[#text(it)]
  }

  show: body => if dark-theme {
    zebraw-init(
      background-color: palette.block,
      highlight-color: palette.header,
      comment-color: palette.header.lighten(15%),
      lang-color: palette.header,
      body,
    )
  } else { body }

  show: zebraw.with(
    radius: 4pt,
    lang: false,
    hanging-indent: true,
  )

  // Bullet List
  show list: set list(marker: ([•], [‣], [-]))

  // Enum
  set enum(numbering: n => [*#n.*])

  set table(stroke: 0.5pt + palette.quote-stroke) if dark-theme

  // Quote
  set quote(block: true)
  show quote.where(block: true): it => {
    v(-5pt)
    block(
      fill: palette.block,
      inset: 5pt,
      radius: 1pt,
      stroke: (left: 3pt + palette.quote-stroke),
      width: 100%,
      outset: (left: -5pt, right: -5pt, top: 5pt, bottom: 5pt),
    )[#it]
    v(-5pt)
  }

  // Run-in footnotes (see the #footnote override above).
  // Native run-in layout is unavailable (typst#6965), and every footnote.entry
  // is a separate block. The first note on each page therefore renders the
  // complete run-in list while the remaining entries render nothing. This
  // keeps the list in the native footnote area and reserves the expected space.
  // Limitations: page grouping follows marker positions and may be imperfect
  // when many notes overflow; links to empty entries share one visual target.

  set izzy-native-footnote.entry(
    clearance: panel-padding + panel-footnote-gap,
    gap: 0pt, // Empty entries must not add inter-entry spacing.
    indent: 0pt,
    separator: {
      // A zero-height paragraph marks where the native footnote area starts,
      // including on pages where a long footnote continues.
      set par.line(numbering: _ => metadata("izzy-footnote-area"))
      par(box(width: 0pt, height: 0pt))
    },
  )

  show izzy-native-footnote.entry: it => context {
    let loc = it.note.location()
    if izzy-page-has-display(loc.page()) {
      [] // #footnotes-display() owns rendering on this page.
    } else {
      let notes = query(izzy-native-footnote).filter(n => n.location().page() == loc.page())
      let this-num = counter(izzy-native-footnote).at(loc).first()
      let first-num = counter(izzy-native-footnote).at(notes.first().location()).first()
      if this-num != first-num {
        [] // Non-first entries add no visible content.
      } else {
        // Let the final footnote line use part of the bottom margin.
        pad(bottom: -footnote-bottom-trim, izzy-render-notes(notes))
      }
    }
  }

  // Link
  show link: it => {
    if type(it.dest) != str {
      // Local Links
      it
    } else {
      underline(stroke: 0.5pt + palette.link-stroke)[#it] // Web Links
    }
  }

  // Outline
  set outline(
    target: heading.where(level: 1),
    indent: auto,
  )

  show outline: set heading(level: 2) // To not make the TOC heading a section slide by itself

  // Bibliography
  set bibliography(
    title: none,
  )

  // References
  show ref: it => {
    // Filter only for links, not for citations
    if it.element != none {
      let el = it.element
      set text(size: 0.7em)
      box(
        fill: palette.reference,
        outset: (x: 0.0em, y: 0.2em),
        radius: 0.8em,
        height: 0.8em,
        inset: (x: 0.5em),
      )[
        // if no supplement is passed
        #if el.func() == heading and it.supplement == auto {
          link(el.location(), el.body)
        } else if el.func() == heading {
          // if a supplement is passed
          link(el.location(), it.supplement.text)
        } else {
          // everything else (equations, figures etc)
          it
        }
      ]
    } else {
      // these are the citations
      return it
    }
  }

  if title == none {
    panic("A title is required")
  }

  if first-slide {
    set page(
      header: none,
      footer: none,
      margin: slide-margins(side: 0pt, top: 0pt, bottom: 0pt),
      background: title-background,
    )
    context {
      let title-width = 0.8 * slide-width
      let info-width = 0.76 * slide-width
      let info-top = 9cm * model-scale
      let band-top = height - logo-band-height
      let author-list = if type(authors) == array { authors } else { (authors,) }
      let info = block(width: info-width, align(right, stack(
        dir: ttb,
        spacing: 0.65 * unit,
        ..if author-list.len() > 0 {
          (text(1.7 * unit, style: "italic", author-list.join(", ")),)
        } else { () },
        ..if date != none { (text(1.5 * unit, date),) } else { () },
      )))
      let info = fit(info, info-width, band-top - info-top - unit)
      let info-height = measure(info).height
      let title-block = block(width: title-width, stack(
        dir: ttb,
        spacing: 1.7 * unit,
        text(3.3 * unit, weight: "bold", style: "italic", title),
        ..if subtitle != none {
          (text(2 * unit, style: "italic", subtitle),)
        } else { () },
      ))
      let title-block = fit(title-block, title-width, band-top - cover-top - info-height - 2 * unit)
      let title-bottom = cover-top + measure(title-block).height
      let logos = fit(logo-row(title-logos), body-width, 3 * unit)

      block(width: slide-width, height: height, breakable: false)[
        #place(top + left, dx: inset, dy: cover-top, title-block)
        #place(top + right, dx: -inset, dy: calc.max(info-top, title-bottom + unit), info)
        #place(bottom + left, dx: inset, block(
          width: body-width,
          height: logo-band-height,
          align(left + horizon, logos),
        ))
        #if title-note != none {
          izzy-speaker-note(title-note, generated: true)
        }
      ]
    }
  }

  if toc {
    set page(
      margin: slide-margins(),
      background: contents-background,
      header: slide-header(contents-label),
      footer: slide-footer(contents-label, show-logos: true),
    )
    if toc-note != none {
      izzy-speaker-note(toc-note, generated: true)
    }
    outline(title: contents-label)
  }
  content
}
