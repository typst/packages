// beautitled - Beautiful title styling package for Typst
// ============================================================================
// A comprehensive package for styling headings with many distinctive themes
// All styles are PRINT-FRIENDLY (minimal ink usage)
// ============================================================================

// Import all styles
#import "typography.typ": heading-face, colon-space, part-number, chapter-number, chapter-tag, section-number, subsection-number, subsubsection-number, _sticky-title, _with-anchor, _carries-anchor
#import "styles/titled.typ": style-titled
#import "styles/classic.typ": style-classic
#import "styles/modern.typ": style-modern
#import "styles/elegant.typ": style-elegant
#import "styles/bold.typ": style-bold
#import "styles/creative.typ": style-creative
#import "styles/minimal.typ": style-minimal
#import "styles/magazine.typ": style-magazine
#import "styles/technical.typ": style-technical
#import "styles/vintage.typ": style-vintage
#import "styles/schoolbook.typ": style-schoolbook
#import "styles/notes.typ": style-notes
#import "styles/clean.typ": style-clean
#import "styles/academic.typ": style-academic
#import "styles/textbook.typ": style-textbook
#import "styles/scholarly.typ": style-scholarly
#import "styles/classical.typ": style-classical
#import "styles/educational.typ": style-educational
#import "styles/structured.typ": style-structured
#import "styles/folio.typ": style-folio
#import "styles/terrace.typ": style-terrace
#import "styles/anchor.typ": style-anchor

// ============================================================================
// Available Styles Reference (22 styles)
// ============================================================================
//
// NEXT GENERATION:
//   folio       - Quiet contemporary editorial
//   terrace     - Tight number-and-title grid with generous top spacing
//   anchor      - Clarity-first common-region rail and compact tag
//
// LEGACY / ORIGINAL:
//   titled      - Boxed sections with floating labels (default)
//
// GENERAL PURPOSE:
//   classic     - Traditional with underlines
//   modern      - Clean geometric with accent
//   elegant     - Refined with ornaments
//   bold        - Strong left border
//   creative    - Student portfolio style
//   minimal     - Ultra-clean
//   vintage     - Classic book ornaments
//
// EDUCATIONAL:
//   schoolbook  - Textbook style
//   notes       - Course notes
//   clean       - Maximum simplicity
//
// ACADEMIC:
//   technical   - Documentation
//   academic    - Professional academic
//   textbook    - Bold numbers, clear hierarchy
//   scholarly   - Centered with thin rules
//   classical   - Small caps, minimal
//   educational - Left border with numbers
//   structured  - Boxed numbers
//   magazine    - Editorial style
//
// ============================================================================

// The original registry is exported separately so compatibility-sensitive
// documents can explicitly restrict style choices to the unchanged collection.
#let beautitled-legacy-styles = (
  // Original
  titled: style-titled,
  // General
  classic: style-classic,
  modern: style-modern,
  elegant: style-elegant,
  bold: style-bold,
  creative: style-creative,
  minimal: style-minimal,
  vintage: style-vintage,
  // Educational
  schoolbook: style-schoolbook,
  notes: style-notes,
  clean: style-clean,
  // Academic
  technical: style-technical,
  academic: style-academic,
  textbook: style-textbook,
  scholarly: style-scholarly,
  classical: style-classical,
  educational: style-educational,
  structured: style-structured,
  magazine: style-magazine,
)

#let beautitled-next-styles = (
  folio: style-folio,
  terrace: style-terrace,
  anchor: style-anchor,
)

// Complete style registry. Existing keys still point to their original
// renderers; the next-generation collection is strictly additive.
#let beautitled-styles = (
  // Next generation
  folio: style-folio,
  terrace: style-terrace,
  anchor: style-anchor,
  // Legacy / original
  titled: style-titled,
  classic: style-classic,
  modern: style-modern,
  elegant: style-elegant,
  bold: style-bold,
  creative: style-creative,
  minimal: style-minimal,
  vintage: style-vintage,
  schoolbook: style-schoolbook,
  notes: style-notes,
  clean: style-clean,
  technical: style-technical,
  academic: style-academic,
  textbook: style-textbook,
  scholarly: style-scholarly,
  classical: style-classical,
  educational: style-educational,
  structured: style-structured,
  magazine: style-magazine,
)

// Spacing is part of the design for these lower-set chapter-opening styles.
// Explicit values passed to beautitled-setup are applied afterwards and win.
#let beautitled-spacing-profiles = (
  terrace: (
    chapter-above: 5.5em,
    chapter-below: 1.35em,
    section-above: 1.4em,
    section-below: 0.65em,
    subsection-above: 1em,
    subsection-below: 0.5em,
    chapter-pagebreak: true,
  ),
  anchor: (
    chapter-above: 6em,
    chapter-below: 1.6em,
    section-above: 1.55em,
    section-below: 0.7em,
    subsection-above: 1.05em,
    subsection-below: 0.5em,
    chapter-pagebreak: true,
  ),
)

// ============================================================================
// Global Configuration State
// ============================================================================

#let beautitled-config = state("beautitled-config", (
  style: "titled",  // Default to original titled style

  // Color palette
  primary-color: rgb("#2c3e50"),
  secondary-color: rgb("#7f8c8d"),
  accent-color: rgb("#2980b9"),
  background-color: white,

  // Typography
  heading-font: none,
  body-font: none,

  // Font sizes
  part-size: 24pt,
  chapter-size: 18pt,
  section-size: 14pt,
  subsection-size: 12pt,
  subsubsection-size: 11pt,

  // Sticky headings
  sticky-headings: true,

  // Numbering
  enable-parts: false,  // Native = Heading becomes a part when enabled
  show-part-number: true,
  show-chapter-number: true,
  show-section-number: true,
  show-subsection-number: true,
  show-chapter-in-section: true,  // Show "Ch. X : Title" in section labels (titled style)
  ref-numbering: "heading",  // "heading" = the number as the style prints it; "full" = 3.4, 3.4.1
  part-numbering: auto,
  chapter-numbering: auto,
  section-numbering: auto,
  subsection-numbering: auto,
  subsubsection-numbering: auto,

  // Prefixes (localization)
  part-prefix: "Partie",
  chapter-prefix: "Chapitre",
  section-prefix: "Section",
  subsection-prefix: "Sous-section",
  subsubsection-prefix: "Paragraphe",

  // Appendix (see beautitled-appendix)
  appendix: false,  // set by beautitled-appendix: chapters from there on are appendices
  appendix-numbering: "A",  // numbering of appendix chapters: A, B, C...
  appendix-prefix: auto,  // auto = "Annexe", "Appendix"... following the chapter prefix or the text language

  // Spacing
  part-above: 2em,
  part-below: 1.2em,
  chapter-above: 1.5em,
  chapter-below: 0.8em,
  section-above: 1em,
  section-below: 0.5em,
  subsection-above: 0.8em,
  subsection-below: 0.4em,
  subsubsection-above: auto,  // auto = same as subsection-above
  subsubsection-below: auto,  // auto = same as subsection-below

  // Space between a heading number and its title (auto = the style's own)
  part-number-gap: auto,
  chapter-number-gap: auto,
  section-number-gap: auto,
  subsection-number-gap: auto,
  subsubsection-number-gap: auto,

  // Page breaks
  part-pagebreak: true,    // Automatic page break before parts (inline mode)
  chapter-pagebreak: false, // Automatic page break before chapters
  part-fullpage: true,     // LaTeX-style: part gets its own centered page
  chapter-reset-per-part: true, // false = chapters keep counting across parts

  // TOC styling
  toc-title: auto,  // auto = "Table of Contents" in the text language; none = no title
  lof-title: auto,  // beautitled-figures title; auto = "List of Figures" in the text language
  lot-title: auto,  // beautitled-tables title; auto = "List of Tables" in the text language
  toc-style: none,  // none = use same as style, or specify different style name
  toc-indent: 1em,
  toc-part-size: 14pt,
  toc-chapter-size: 14pt,
  toc-section-size: 11.5pt,
  toc-subsection-size: 10pt,
  toc-fill: repeat[.],
  toc-show-subsections: true,
  // Space before each table-of-contents entry of a level (auto = the TOC style's own)
  toc-part-above: auto,
  toc-chapter-above: auto,
  toc-section-above: auto,
  toc-subsection-above: auto,
))

// ============================================================================
// Setup Function
// ============================================================================

#let beautitled-setup(
  style: none,
  primary-color: none,
  secondary-color: none,
  accent-color: none,
  background-color: none,
  heading-font: none,
  body-font: none,
  part-size: none,
  chapter-size: none,
  section-size: none,
  subsection-size: none,
  subsubsection-size: none,
  sticky-headings: none,
  enable-parts: none,
  show-part-number: none,
  show-chapter-number: none,
  show-section-number: none,
  show-subsection-number: none,
  show-chapter-in-section: none,
  ref-numbering: none,
  part-numbering: none,
  chapter-numbering: none,
  section-numbering: none,
  subsection-numbering: none,
  subsubsection-numbering: none,
  part-prefix: none,
  chapter-prefix: none,
  section-prefix: none,
  subsection-prefix: none,
  subsubsection-prefix: none,
  appendix-numbering: none,
  appendix-prefix: none,
  part-above: none,
  part-below: none,
  chapter-above: none,
  chapter-below: none,
  section-above: none,
  section-below: none,
  subsection-above: none,
  subsection-below: none,
  subsubsection-above: none,
  subsubsection-below: none,
  part-number-gap: none,
  chapter-number-gap: none,
  section-number-gap: none,
  subsection-number-gap: none,
  subsubsection-number-gap: none,
  part-pagebreak: none,
  chapter-pagebreak: none,
  part-fullpage: none,
  chapter-reset-per-part: none,
  toc-title: auto,  // auto = keep current; none = no title
  lof-title: auto,
  lot-title: auto,
  toc-style: none,
  toc-indent: none,
  toc-part-size: none,
  toc-chapter-size: none,
  toc-section-size: none,
  toc-subsection-size: none,
  toc-fill: auto,  // auto = keep current; none = no leader
  toc-show-subsections: none,
  toc-part-above: none,
  toc-chapter-above: none,
  toc-section-above: none,
  toc-subsection-above: none,
) = {
  beautitled-config.update(cfg => {
    let new = cfg
    if style != none {
      new.style = style
      if style in beautitled-spacing-profiles {
        let profile = beautitled-spacing-profiles.at(style)
        new.chapter-above = profile.chapter-above
        new.chapter-below = profile.chapter-below
        new.section-above = profile.section-above
        new.section-below = profile.section-below
        new.subsection-above = profile.subsection-above
        new.subsection-below = profile.subsection-below
        new.chapter-pagebreak = profile.chapter-pagebreak
      }
    }
    if primary-color != none { new.primary-color = primary-color }
    if secondary-color != none { new.secondary-color = secondary-color }
    if accent-color != none { new.accent-color = accent-color }
    if background-color != none { new.background-color = background-color }
    if heading-font != none { new.heading-font = heading-font }
    if body-font != none { new.body-font = body-font }
    if part-size != none { new.part-size = part-size }
    if chapter-size != none { new.chapter-size = chapter-size }
    if section-size != none { new.section-size = section-size }
    if subsection-size != none { new.subsection-size = subsection-size }
    if subsubsection-size != none { new.subsubsection-size = subsubsection-size }
    if sticky-headings != none { new.sticky-headings = sticky-headings }
    if enable-parts != none { new.enable-parts = enable-parts }
    if show-part-number != none { new.show-part-number = show-part-number }
    if show-chapter-number != none { new.show-chapter-number = show-chapter-number }
    if show-chapter-in-section != none { new.show-chapter-in-section = show-chapter-in-section }
    if show-section-number != none { new.show-section-number = show-section-number }
    if show-subsection-number != none { new.show-subsection-number = show-subsection-number }
    if ref-numbering != none {
      assert(ref-numbering in ("heading", "full"),
        message: "beautitled-setup: ref-numbering must be \"heading\" or \"full\", got " + repr(ref-numbering))
      new.ref-numbering = ref-numbering
    }
    if part-numbering != none { new.part-numbering = part-numbering }
    if chapter-numbering != none { new.chapter-numbering = chapter-numbering }
    if section-numbering != none { new.section-numbering = section-numbering }
    if subsection-numbering != none { new.subsection-numbering = subsection-numbering }
    if subsubsection-numbering != none { new.subsubsection-numbering = subsubsection-numbering }
    if part-prefix != none { new.part-prefix = part-prefix }
    if chapter-prefix != none { new.chapter-prefix = chapter-prefix }
    if section-prefix != none { new.section-prefix = section-prefix }
    if subsection-prefix != none { new.subsection-prefix = subsection-prefix }
    if subsubsection-prefix != none { new.subsubsection-prefix = subsubsection-prefix }
    if appendix-numbering != none { new.appendix-numbering = appendix-numbering }
    if appendix-prefix != none { new.appendix-prefix = appendix-prefix }
    if part-above != none { new.part-above = part-above }
    if part-below != none { new.part-below = part-below }
    if chapter-above != none { new.chapter-above = chapter-above }
    if chapter-below != none { new.chapter-below = chapter-below }
    if section-above != none { new.section-above = section-above }
    if section-below != none { new.section-below = section-below }
    if subsection-above != none { new.subsection-above = subsection-above }
    if subsection-below != none { new.subsection-below = subsection-below }
    if part-pagebreak != none { new.part-pagebreak = part-pagebreak }
    if chapter-pagebreak != none { new.chapter-pagebreak = chapter-pagebreak }
    if part-fullpage != none { new.part-fullpage = part-fullpage }
    if chapter-reset-per-part != none { new.chapter-reset-per-part = chapter-reset-per-part }
    // auto, not none, means "not given" here: none is a real value (no title)
    if toc-title != auto { new.toc-title = toc-title }
    if lof-title != auto { new.lof-title = lof-title }
    if lot-title != auto { new.lot-title = lot-title }
    if toc-style != none { new.toc-style = toc-style }
    if toc-indent != none { new.toc-indent = toc-indent }
    if toc-part-size != none { new.toc-part-size = toc-part-size }
    if toc-chapter-size != none { new.toc-chapter-size = toc-chapter-size }
    if toc-section-size != none { new.toc-section-size = toc-section-size }
    if toc-subsection-size != none { new.toc-subsection-size = toc-subsection-size }
    if toc-fill != auto { new.toc-fill = toc-fill }
    if toc-show-subsections != none { new.toc-show-subsections = toc-show-subsections }
    if subsubsection-above != none { new.subsubsection-above = subsubsection-above }
    if subsubsection-below != none { new.subsubsection-below = subsubsection-below }
    if part-number-gap != none { new.part-number-gap = part-number-gap }
    if chapter-number-gap != none { new.chapter-number-gap = chapter-number-gap }
    if section-number-gap != none { new.section-number-gap = section-number-gap }
    if subsection-number-gap != none { new.subsection-number-gap = subsection-number-gap }
    if subsubsection-number-gap != none { new.subsubsection-number-gap = subsubsection-number-gap }
    if toc-part-above != none { new.toc-part-above = toc-part-above }
    if toc-chapter-above != none { new.toc-chapter-above = toc-chapter-above }
    if toc-section-above != none { new.toc-section-above = toc-section-above }
    if toc-subsection-above != none { new.toc-subsection-above = toc-subsection-above }
    new
  })
}

// ============================================================================
// Counters and State
// ============================================================================

#let part-counter = counter("beautitled-part")
#let chapter-counter = counter("beautitled-chapter")
#let section-counter = counter("beautitled-section")
#let subsection-counter = counter("beautitled-subsection")
#let subsubsection-counter = counter("beautitled-subsubsection")

// Physical heading occurrence counters, including unnumbered headings.
#let part-occurrence-counter = counter("beautitled-part-occurrence")
#let chapter-occurrence-counter = counter("beautitled-chapter-occurrence")
#let section-occurrence-counter = counter("beautitled-section-occurrence")
#let subsection-occurrence-counter = counter("beautitled-subsection-occurrence")
#let subsubsection-occurrence-counter = counter("beautitled-subsubsection-occurrence")

// State to prevent show rule recursion
#let _beautitled-internal = state("beautitled-internal", false)

// Protected dot separator for numbering (prevents decimal-comma regex from matching)
#let _numsep = "\u{2060}.\u{2060}"

// Bare heading numbers, without the punctuation a renderer adds around them.
// A style whose headings print a number in another form (with the chapter,
// in roman numerals...) declares it under its `numbers` key, and its own
// renderers use the same functions: beautitled-ref reads them too, so a
// reference prints the number the reader sees on the heading.
#let _default-numbers = (
  part: n => numbering("I", n),
  chapter: n => [#n],
  section: (ch, sec) => [#sec],
  subsection: (ch, sec, sub) => [#str(sec)#_numsep#str(sub)],
  subsubsection: (ch, sec, sub, subsub) => [#str(sec)#_numsep#str(sub)#_numsep#str(subsub)],
)

// ref-numbering: "full": hierarchical numbers, whatever the style prints.
// The chapter part is a letter in the appendix (chapter-tag).
#let _full-numbers(cfg) = (
  part: n => numbering("I", n),
  chapter: n => [#n],
  section: (ch, sec) => if ch > 0 { [#chapter-tag(ch, cfg)#_numsep#str(sec)] } else { [#str(sec)] },
  subsection: (ch, sec, sub) => if ch > 0 { [#chapter-tag(ch, cfg)#_numsep#str(sec)#_numsep#str(sub)] } else { [#str(sec)#_numsep#str(sub)] },
  subsubsection: (ch, sec, sub, subsub) => if ch > 0 { [#chapter-tag(ch, cfg)#_numsep#str(sec)#_numsep#str(sub)#_numsep#str(subsub)] } else { [#str(sec)#_numsep#str(sub)#_numsep#str(subsub)] },
)

// Render a heading number from its counter values (`nums`, outermost first)
// with the number forms `forms`. A configured pattern (section-numbering:
// "1.1"...) takes precedence, exactly as on the heading itself, because both
// go through the same *-number helper.
#let _heading-number(env-type, nums, cfg, forms) = {
  if env-type == "part" {
    part-number(nums.at(0), cfg, fallback: (forms.part)(nums.at(0)))
  } else if env-type == "chapter" {
    chapter-number(nums.at(0), cfg, fallback: (forms.chapter)(nums.at(0)))
  } else if env-type == "section" {
    let (ch, sec) = nums
    section-number(ch, sec, cfg, fallback: (forms.section)(ch, sec))
  } else if env-type == "subsection" {
    let (ch, sec, sub) = nums
    subsection-number(ch, sec, sub, cfg, fallback: (forms.subsection)(ch, sec, sub))
  } else if env-type == "subsubsection" {
    let (ch, sec, sub, subsub) = nums
    subsubsection-number(ch, sec, sub, subsub, cfg, fallback: (forms.subsubsection)(ch, sec, sub, subsub))
  } else {
    none
  }
}

// Reference marker emitted next to a labelled heading. Must be called inside
// the heading's context block, after the counters have been stepped: the
// marker's own location is what beautitled-ref reads the counters at.
//
// That indirection is what makes native headings work. `== Titre <sec-a>`
// keeps its label on the original heading element, which the show rule places
// *before* section-counter.step() — reading counters there yields numbers one
// short. The marker sits after the step, so both entry points agree.
//
// from-init: true means the document already carries the label (it came from a
// native heading); re-emitting it here would make it ambiguous and break
// counter(page).at() and link(). The label is only a lookup key in that case.
#let _ref-marker(label, env-type, show-num, title, from-init) = {
  let meta = metadata((
    kind: "_btl-ref-meta",
    target-key: str(label),
    env-type: env-type,
    show-num: show-num,
    title: title,
  ))
  if from-init { meta } else { [#meta #label] }
}

// Counter values for a level, read at the current position. Must be called
// inside a context block, after the level's counters have been stepped.
#let _heading-nums(env-type) = {
  if env-type == "part" { (part-counter.get().first(),) }
  else if env-type == "chapter" { (chapter-counter.get().first(),) }
  else if env-type == "section" {
    (chapter-counter.get().first(), section-counter.get().first())
  } else if env-type == "subsection" {
    (chapter-counter.get().first(), section-counter.get().first(),
     subsection-counter.get().first())
  } else {
    (chapter-counter.get().first(), section-counter.get().first(),
     subsection-counter.get().first(), subsubsection-counter.get().first())
  }
}

/// Reset all counters to 0
#let reset-counters() = {
  part-counter.update(0)
  chapter-counter.update(0)
  section-counter.update(0)
  subsection-counter.update(0)
  subsubsection-counter.update(0)
  part-occurrence-counter.update(0)
  chapter-occurrence-counter.update(0)
  section-occurrence-counter.update(0)
  subsection-occurrence-counter.update(0)
  subsubsection-occurrence-counter.update(0)
}

// ============================================================================
// Internal: Get style renderer
// ============================================================================

#let get-style-renderer(style-name) = {
  if style-name in beautitled-styles {
    beautitled-styles.at(style-name)
  } else {
    beautitled-styles.at("titled")
  }
}

#let _is-counted(numbered) = numbered != false

// Mirror the internal counters into Typst's native counter(heading).
// The show-rule interception (init mode) and the internal outline headings
// leave counter(heading) at arbitrary values, so packages that read it —
// theorem numbering, exercise-bank's number-prefix, running headers... —
// would see garbage. Emitted at the end of every heading function, after the
// internal heading element, so it always has the last word.
#let _sync-heading-counter() = context {
  let cfg = beautitled-config.get()
  let vals = ()
  if cfg.enable-parts {
    vals.push(part-counter.get().first())
  }
  vals.push(chapter-counter.get().first())
  vals.push(section-counter.get().first())
  vals.push(subsection-counter.get().first())
  vals.push(subsubsection-counter.get().first())
  // Native heading states don't carry trailing zero levels
  while vals.len() > 1 and vals.last() == 0 {
    vals = vals.slice(0, vals.len() - 1)
  }
  counter(heading).update((..args) => vals)
}

// ============================================================================
// Part Heading
// ============================================================================

#let _default-part-style(title, num, cfg, show-num) = {
  let primary = cfg.primary-color
  let secondary = cfg.secondary-color
  let accent = cfg.accent-color

  block(width: 100%, above: 0pt, below: 0pt)[
    #align(center)[
      #if show-num [
        #text(size: 12pt, weight: "bold", fill: accent, tracking: 0.12em)[#upper(cfg.part-prefix) #part-number(num, cfg)]
        #v(0.45em)
      ]
      #text(size: cfg.part-size, weight: "bold", fill: primary)[#title]
      #v(0.45em)
      #line(length: 35%, stroke: 0.8pt + secondary)
    ]
  ]
}

#let part(
  title,
  numbered: auto,
  label: none,
  fullpage: auto,
  image: none,
  image-caption: none,
  image-position: "below",  // "above" or "below" the title
  from-init: false,
) = {
  beautitled-config.update(cfg => {
    let new = cfg
    new.enable-parts = true
    new
  })
  let counted = _is-counted(numbered)
  if counted {
    part-counter.step()
  }
  part-occurrence-counter.step()
  context if beautitled-config.get().chapter-reset-per-part { chapter-counter.update(0) }
  section-counter.update(0)
  subsection-counter.update(0)
  subsubsection-counter.update(0)
  chapter-occurrence-counter.update(0)
  section-occurrence-counter.update(0)
  subsection-occurrence-counter.update(0)
  subsubsection-occurrence-counter.update(0)

  context {
    let cfg = beautitled-config.get()
    let style = get-style-renderer(cfg.style)
    let num = part-counter.get().first()
    let show-num = if numbered == auto { cfg.show-part-number } else { numbered }
    let use-fullpage = if fullpage == auto { cfg.part-fullpage } else { fullpage }

    let outline-title = if show-num {
      [#cfg.part-prefix #part-number(num, cfg)#colon-space(): #title]
    } else {
      title
    }

    let meta-and-heading = {
      if label != none {
        _ref-marker(label, "part", show-num, title, from-init)
      }
      place(hide[#heading(level: 1, numbering: heading.numbering, outlined: true, bookmarked: true, outline-title) <_btl-internal>])
    }

    if use-fullpage {
      // LaTeX-style: part gets its own vertically-centred page
      pagebreak(weak: true)
      let img-block = if image != none {
        v(2em)
        if image-caption != none {
          figure(image, caption: image-caption, numbering: none, supplement: none)
        } else {
          image
        }
      }
      let title-block = if "part" in style {
        (style.part)(title, num, cfg, show-num)
      } else {
        _default-part-style(title, num, cfg, show-num)
      }
      v(1fr)
      align(center)[
        #if image-position == "above" and image != none { img-block }
        #title-block
        #if image-position != "above" and image != none { img-block }
      ]
      meta-and-heading
      v(1fr)
      pagebreak(weak: true)
    } else {
      if cfg.part-pagebreak and part-occurrence-counter.get().first() > 1 {
        pagebreak(weak: true)
      }
      v(cfg.part-above)
      if "part" in style {
        (style.part)(title, num, cfg, show-num)
      } else {
        _default-part-style(title, num, cfg, show-num)
      }
      meta-and-heading
      v(cfg.part-below)
    }
    _sync-heading-counter()
  }
}

// ============================================================================
// Chapter Heading
// ============================================================================

#let chapter(title, numbered: auto, label: none, from-init: false) = {
  let counted = _is-counted(numbered)
  if counted {
    chapter-counter.step()
  }
  chapter-occurrence-counter.step()
  section-counter.update(0)
  subsection-counter.update(0)
  subsubsection-counter.update(0)
  section-occurrence-counter.update(0)
  subsection-occurrence-counter.update(0)
  subsubsection-occurrence-counter.update(0)

  context {
    let cfg = beautitled-config.get()
    let style = get-style-renderer(cfg.style)
    let num = chapter-counter.get().first()
    let show-num = if numbered == auto { cfg.show-chapter-number } else { numbered }

    let outline-title = if show-num { [#cfg.chapter-prefix #chapter-number(num, cfg)#colon-space(): #title] } else { title }
    let outline-level = if cfg.enable-parts { 2 } else { 1 }

    // Page break before chapter if enabled
    if cfg.chapter-pagebreak and chapter-occurrence-counter.get().first() > 1 {
      pagebreak(weak: true)
    }

    // When called from beautitled-init the heading goes in the normal content flow so
    // that hydra and query() see it at the correct page position (top of the new page
    // right after the break, before any spacing). When used standalone, a local
    // show rule hides it; it stays in the flow (not placed) so that it moves to
    // the next page together with a title that does.
    let anchor = if from-init {
      [#heading(level: outline-level, numbering: heading.numbering, outlined: true, bookmarked: true, outline-title) <_btl-internal>]
    } else {
      { show heading: none; [#heading(level: outline-level, numbering: heading.numbering, outlined: true, bookmarked: true, outline-title) <_btl-internal>] }
    }
    // A title made sticky by _sticky-title emits the heading itself (see there).
    let rendered = (style.chapter)(title, num, _with-anchor(cfg, anchor), show-num)
    if not _carries-anchor(rendered) { anchor }

    v(cfg.chapter-above)
    rendered

    if label != none {
      _ref-marker(label, "chapter", show-num, title, from-init)
    }
    v(cfg.chapter-below)
    _sync-heading-counter()
  }
}

// ============================================================================
// Section Heading
// ============================================================================

#let section(title, numbered: auto, label: none, from-init: false) = {
  let counted = _is-counted(numbered)
  if counted {
    section-counter.step()
  }
  section-occurrence-counter.step()
  subsection-counter.update(0)
  subsubsection-counter.update(0)
  subsection-occurrence-counter.update(0)
  subsubsection-occurrence-counter.update(0)

  context {
    let cfg = beautitled-config.get()
    let style = get-style-renderer(cfg.style)
    let ch-num = chapter-counter.get().first()
    let sec-num = section-counter.get().first()
    let show-num = if numbered == auto { cfg.show-section-number } else { numbered }

    let outline-title = if show-num {
      if ch-num > 0 { [#section-number(ch-num, sec-num, cfg, fallback: [#chapter-tag(ch-num, cfg)#_numsep#str(sec-num)]) #title] }
      else { [#section-number(ch-num, sec-num, cfg, fallback: [#str(sec-num).]) #title] }
    } else { title }
    let outline-level = if cfg.enable-parts { 3 } else { 2 }

    let anchor = if from-init {
      [#heading(level: outline-level, numbering: heading.numbering, outlined: true, bookmarked: true, outline-title) <_btl-internal>]
    } else {
      { show heading: none; [#heading(level: outline-level, numbering: heading.numbering, outlined: true, bookmarked: true, outline-title) <_btl-internal>] }
    }
    let rendered = (style.section)(title, ch-num, sec-num, _with-anchor(cfg, anchor), show-num)
    if not _carries-anchor(rendered) { anchor }
    v(cfg.section-above)
    rendered
    if label != none {
      _ref-marker(label, "section", show-num, title, from-init)
    }
    v(cfg.section-below)
    _sync-heading-counter()
  }
}

// ============================================================================
// Subsection Heading
// ============================================================================

#let subsection(title, numbered: auto, label: none, from-init: false) = {
  let counted = _is-counted(numbered)
  if counted {
    subsection-counter.step()
  }
  subsection-occurrence-counter.step()
  subsubsection-counter.update(0)
  subsubsection-occurrence-counter.update(0)

  context {
    let cfg = beautitled-config.get()
    let style = get-style-renderer(cfg.style)
    let ch-num = chapter-counter.get().first()
    let sec-num = section-counter.get().first()
    let subsec-num = subsection-counter.get().first()
    let show-num = if numbered == auto { cfg.show-subsection-number } else { numbered }

    let outline-title = if show-num {
      [#subsection-number(ch-num, sec-num, subsec-num, cfg, fallback: [#str(sec-num)#_numsep#str(subsec-num)]) #title]
    } else { title }
    let outline-level = if cfg.enable-parts { 4 } else { 3 }

    let anchor = if from-init {
      [#heading(level: outline-level, numbering: heading.numbering, outlined: cfg.toc-show-subsections, bookmarked: true, outline-title) <_btl-internal>]
    } else {
      { show heading: none; [#heading(level: outline-level, numbering: heading.numbering, outlined: cfg.toc-show-subsections, bookmarked: true, outline-title) <_btl-internal>] }
    }
    let rendered = (style.subsection)(title, ch-num, sec-num, subsec-num, _with-anchor(cfg, anchor), show-num)
    if not _carries-anchor(rendered) { anchor }
    v(cfg.subsection-above)
    rendered
    if label != none {
      _ref-marker(label, "subsection", show-num, title, from-init)
    }
    v(cfg.subsection-below)
    _sync-heading-counter()
  }
}

// ============================================================================
// Subsubsection Heading
// ============================================================================

#let subsubsection(title, numbered: auto, label: none, from-init: false) = {
  let counted = _is-counted(numbered)
  if counted {
    subsubsection-counter.step()
  }
  subsubsection-occurrence-counter.step()

  context {
    let cfg = beautitled-config.get()
    let style = get-style-renderer(cfg.style)
    let ch-num = chapter-counter.get().first()
    let sec-num = section-counter.get().first()
    let subsec-num = subsection-counter.get().first()
    let subsubsec-num = subsubsection-counter.get().first()
    let show-num = if numbered == auto { cfg.show-subsection-number } else { numbered }

    let outline-title = if show-num {
      [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#_numsep#str(subsec-num)#_numsep#str(subsubsec-num)]) #title]
    } else { title }
    let outline-level = if cfg.enable-parts { 5 } else { 4 }

    let anchor = if from-init {
      [#heading(level: outline-level, numbering: heading.numbering, outlined: false, bookmarked: true, outline-title) <_btl-internal>]
    } else {
      { show heading: none; [#heading(level: outline-level, numbering: heading.numbering, outlined: false, bookmarked: true, outline-title) <_btl-internal>] }
    }
    let style-cfg = _with-anchor(cfg, anchor)
    let rendered = if "subsubsection" in style {
      (style.subsubsection)(title, ch-num, sec-num, subsec-num, subsubsec-num, style-cfg, show-num)
    } else {
      text(weight: "semibold", size: 10pt, _sticky-title(style-cfg)[
        #if show-num [#subsubsection-number(ch-num, sec-num, subsec-num, subsubsec-num, cfg, fallback: [#str(sec-num)#_numsep#str(subsec-num)#_numsep#str(subsubsec-num)]) #h(0.4em)]
        #title
      ])
    }
    if not _carries-anchor(rendered) { anchor }
    v(if cfg.subsubsection-above == auto { cfg.subsection-above } else { cfg.subsubsection-above })
    rendered
    if label != none {
      _ref-marker(label, "subsubsection", show-num, title, from-init)
    }
    v(if cfg.subsubsection-below == auto { cfg.subsection-below } else { cfg.subsubsection-below })
    _sync-heading-counter()
  }
}

// ============================================================================
// Appendix
// ============================================================================

// Default word for an appendix chapter. It follows the chapter prefix when
// it is one of the known ones (the presets set it whatever the text language
// is), the text language otherwise. Must be called inside context.
#let _appendix-default-prefix(cfg) = {
  let by-chapter = (
    "Chapitre": "Annexe",
    "Chapter": "Appendix",
    "Kapitel": "Anhang",
    "Capitolo": "Appendice",
    "Capítulo": "Apéndice",
  )
  let by-lang = (fr: "Annexe", en: "Appendix", de: "Anhang", it: "Appendice", es: "Apéndice")
  let prefix = cfg.chapter-prefix
  if type(prefix) == str and prefix in by-chapter { by-chapter.at(prefix) }
  else { by-lang.at(text.lang, default: "Appendix") }
}

/// Start the appendix, as `\appendix` does in LaTeX: the chapters that
/// follow are numbered A, B, C… and named with the appendix prefix ("Annexe
/// A", "Appendix A"), in their headings, the table of contents and
/// references. Where a style prints the chapter in section numbers, sections
/// read A.1, A.2…, and so do custom patterns such as `section-numbering:
/// "1.1"`. Chapter numbering starts again from A.
///
/// Works with direct #chapter calls and with native `=` headings under
/// beautitled-init (with parts enabled, the chapters are the `==` headings).
///
/// Parameters:
///   prefix    - Word before the letter: auto = appendix-prefix if set,
///               otherwise "Annexe", "Appendix", "Anhang"… following the
///               chapter prefix or the text language; none = the letter alone
///   numbering - Numbering of the appendix chapters (default "A", or
///               appendix-numbering): "A", "I", "A.", a function…
///   ..setup   - Any beautitled-setup option, applied from here on: a style
///               or colours of their own for the appendices
#let beautitled-appendix(prefix: auto, numbering: auto, ..setup) = {
  assert(setup.pos().len() == 0,
    message: "beautitled-appendix: takes no positional arguments; give a title with #chapter or a heading after it")
  if setup.named().len() > 0 { beautitled-setup(..setup.named()) }
  context {
    let cfg = beautitled-config.get()
    let word = if prefix != auto { prefix }
      else if cfg.at("appendix-prefix", default: auto) != auto { cfg.appendix-prefix }
      else { _appendix-default-prefix(cfg) }
    beautitled-config.update(c => {
      let new = c
      new.appendix = true
      new.chapter-prefix = if word == none { [] } else { word }
      if numbering != auto { new.appendix-numbering = numbering }
      new
    })
  }
  chapter-counter.update(0)
  section-counter.update(0)
  subsection-counter.update(0)
  subsubsection-counter.update(0)
  _sync-heading-counter()
}

// ============================================================================
// Heading Reference
// ============================================================================

/// Reference a labelled beautitled heading (part, chapter, section, subsection, subsubsection).
///
/// The heading must be called with a label parameter, e.g.:
///   #chapter(label: <intro>)[Introduction]
///   See #beautitled-ref(<intro>) for context.
///
/// Parameters:
///   target        - The label of the heading to reference
///   show-page     - Include a page number (default: false)
///   page-prefix   - Prefix before page number (default: "p. ")
///   short         - Omit the prefix word, show number only (default: false)
///   supplement    - Replaces the prefix word: auto keeps it, none drops it
///                   (default: auto)
///
/// Under beautitled-init, plain `@label` references use this function too.
#let beautitled-ref(
  target,
  show-page: false,
  page-prefix: "p. ",
  short: false,
  supplement: auto,
) = context {
  let cfg = beautitled-config.get()
  let key = str(target)

  let hits = query(metadata).filter(m => {
    let v = m.value
    type(v) == dictionary and v.at("kind", default: none) == "_btl-ref-meta" and v.at("target-key", default: none) == key
  })

  if hits.len() == 0 {
    [??]
  } else {
    let hit = hits.first()
    let info = hit.value
    let env-type = info.env-type
    let show-num = info.show-num
    // Counters are read at the marker, not at the label: a native heading
    // carries its label before the counters are stepped (see _ref-marker).
    let loc = hit.location()

    // Whether the target is an appendix is read where it stands, not where
    // the reference does: "Annexe A" from chapter 1, "Chapitre 2" from the
    // appendix
    let target-cfg = beautitled-config.at(loc)
    let cfg = cfg + (
      appendix: target-cfg.at("appendix", default: false),
      appendix-numbering: target-cfg.at("appendix-numbering", default: "A"),
      chapter-prefix: target-cfg.chapter-prefix,
    )
    let prefix-key = env-type + "-prefix"
    let num-text = if not show-num {
      info.title
    } else if env-type in ("part", "chapter", "section", "subsection", "subsubsection") {
      let nums = if env-type == "part" {
        (part-counter.at(loc).first(),)
      } else if env-type == "chapter" {
        (chapter-counter.at(loc).first(),)
      } else if env-type == "section" {
        (chapter-counter.at(loc).first(), section-counter.at(loc).first())
      } else if env-type == "subsection" {
        (chapter-counter.at(loc).first(), section-counter.at(loc).first(),
         subsection-counter.at(loc).first())
      } else {
        (chapter-counter.at(loc).first(), section-counter.at(loc).first(),
         subsection-counter.at(loc).first(), subsubsection-counter.at(loc).first())
      }
      let forms = if cfg.ref-numbering == "full" { _full-numbers(cfg) } else {
        // A style's number forms may depend on the configuration (chapter-tag)
        let style-forms = get-style-renderer(cfg.style).at("numbers", default: (:))
        if type(style-forms) == function { style-forms = style-forms(cfg) }
        _default-numbers + style-forms
      }
      let num = _heading-number(env-type, nums, cfg, forms)
      let prefix = if supplement == auto { cfg.at(prefix-key, default: none) } else { supplement }
      if short or prefix in (none, []) { num } else { [#prefix #num] }
    } else {
      [??]
    }

    let page-text = if show-page {
      let pg = counter(page).at(loc).first()
      [ (#page-prefix#pg)]
    } else {
      []
    }

    link(target)[#num-text#page-text]
  }
}

#let btl-ref = beautitled-ref

/// Show rule routing native `@label` references to beautitled headings through
/// beautitled-ref. Applied by beautitled-init; documents that only use direct
/// heading calls can enable it with `#show ref: beautitled-show-ref`.
///
/// Without it, `@label` fails: native headings carry no numbering (beautitled
/// renders its own), and direct calls attach the label to a metadata marker.
/// `@label[Sec.]` replaces the prefix word; page-form references and labels
/// beautitled does not know are left to Typst.
#let beautitled-show-ref(it) = {
  if it.element == none or it.at("form", default: "normal") != "normal" { return it }
  context {
    let key = str(it.target)
    let known = query(metadata).any(m => {
      let v = m.value
      type(v) == dictionary and v.at("kind", default: none) == "_btl-ref-meta" and v.at("target-key", default: none) == key
    })
    if known {
      beautitled-ref(it.target, supplement: it.supplement)
    } else { it }
  }
}

// ============================================================================
// Table of Contents / Outline
// ============================================================================

// TOC style renderers - each matches its corresponding heading style
// Using block with above/below spacing instead of v() to avoid overlap issues
#let toc-styles = (
  // Folio style — bookish editorial measure with a fixed folio column
  folio: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    let accent = cfg.accent-color
    (
      title: (title, alignment) => {
        heading-face(cfg)[
          #block(width: 100%, below: 1.35em)[
            #line(length: 100%, stroke: 0.45pt + secondary.lighten(34%))
            #v(0.62em)
            #align(alignment)[
              #text(size: cfg.chapter-size + 4pt, weight: "regular", fill: primary)[#title]
            ]
            #v(0.58em)
            #line(length: 100%, stroke: 0.85pt + primary)
          ]
        ]
      },
      body: body => heading-face(cfg)[#body],
      part: it => {
        block(above: 1.2em, below: 0.5em)[
          #grid(
            columns: (1fr, 2.7em),
            gutter: 0.9em,
            align: (left + bottom, right + bottom),
            text(size: cfg.toc-part-size, weight: "medium", fill: primary, tracking: 0.06em)[
              #link(it.location)[#smallcaps[#it.body]]
            ],
            text(size: cfg.toc-part-size, weight: "light", fill: accent)[#it.page],
          )
          #v(0.3em)
          #line(length: 100%, stroke: 0.65pt + primary)
        ]
      },
      chapter: it => {
        block(above: 0.82em, below: 0.2em)[
          #grid(
            columns: (1fr, 2.7em),
            gutter: 0.9em,
            align: (left + bottom, right + bottom),
            text(size: cfg.toc-chapter-size, weight: "medium", fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-chapter-size + 1pt, weight: "light", fill: accent)[#it.page],
          )
          #v(0.26em)
          #line(length: 100%, stroke: 0.4pt + secondary.lighten(34%))
        ]
      },
      section: it => {
        block(above: 0.2em, below: 0.1em, inset: (left: cfg.toc-indent))[
          #grid(
            columns: (1fr, 2.7em),
            gutter: 0.9em,
            align: (left + horizon, right + horizon),
            text(size: cfg.toc-section-size, fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-section-size, fill: secondary)[#it.page],
          )
        ]
      },
      subsection: it => {
        block(above: 0.1em, below: 0.12em, inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, style: "italic", fill: secondary)[
            #link(it.location)[#it.body]
            #h(1fr)#it.page
          ]
        ]
      },
    )
  },

  // Terrace style — one explicit Swiss grid, shared by title and every level
  terrace: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    let accent = cfg.accent-color
    (
      title: (title, alignment) => {
        heading-face(cfg)[
          #block(width: 100%, below: 1.25em)[
            #grid(
              columns: (2.65em, 1fr, 2.35em),
              gutter: 0.65em,
              align: (right + bottom, left + bottom, right + bottom),
              line(length: 100%, stroke: 1.35pt + accent),
              align(alignment)[
                #text(size: cfg.chapter-size + 3pt, weight: "semibold", fill: primary)[#title]
              ],
              [],
            )
            #v(0.48em)
            #grid(
              columns: (2.65em, 1fr),
              gutter: 0.65em,
              line(length: 100%, stroke: 1.35pt + accent),
              line(length: 100%, stroke: 0.45pt + secondary.lighten(38%)),
            )
          ]
        ]
      },
      body: body => heading-face(cfg)[#body],
      part: it => {
        block(above: 1.15em, below: 0.42em)[
          #grid(
            columns: (2.65em, 1fr, 2.35em),
            gutter: 0.65em,
            align: (right + horizon, left + horizon, right + horizon),
            line(length: 100%, stroke: 1.35pt + accent),
            text(size: cfg.toc-part-size, weight: "semibold", fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-part-size, fill: accent)[#it.page],
          )
        ]
      },
      chapter: it => {
        block(above: 0.72em, below: 0.16em)[
          #grid(
            columns: (2.65em, 1fr, 2.35em),
            gutter: 0.65em,
            align: (right + horizon, left + horizon, right + horizon),
            line(length: 100%, stroke: 1.35pt + accent),
            text(size: cfg.toc-chapter-size, weight: "semibold", fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-chapter-size, fill: secondary)[#it.page],
          )
          #v(0.28em)
          #grid(
            columns: (2.65em, 1fr),
            gutter: 0.65em,
            line(length: 100%, stroke: 1.35pt + accent),
            line(length: 100%, stroke: 0.4pt + secondary.lighten(42%)),
          )
        ]
      },
      section: it => {
        block(above: 0.18em, below: 0.1em)[
          #grid(
            columns: (2.65em, 1fr, 2.35em),
            gutter: 0.65em,
            align: (right + horizon, left + horizon, right + horizon),
            [],
            text(size: cfg.toc-section-size, fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-section-size, fill: secondary)[#it.page],
          )
        ]
      },
      subsection: it => {
        block(above: 0.08em, below: 0.1em)[
          #grid(
            columns: (2.65em, 1fr, 2.35em),
            gutter: 0.65em,
            align: (right + horizon, left + horizon, right + horizon),
            [],
            text(size: cfg.toc-subsection-size, fill: secondary)[
              #h(cfg.toc-indent)#link(it.location)[#it.body]
            ],
            text(size: cfg.toc-subsection-size, fill: secondary)[#it.page],
          )
        ]
      },
    )
  },

  // Anchor style — chapter groups hang from a shared rail and page marker
  anchor: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    let accent = cfg.accent-color
    (
      title: (title, alignment) => {
        heading-face(cfg)[
          #block(
            width: 100%,
            below: 1.25em,
            stroke: (left: 2pt + accent),
            inset: (left: 0.95em, y: 0.22em),
          )[
            #align(alignment)[
              #text(size: cfg.chapter-size + 4pt, weight: "medium", fill: primary)[#title]
            ]
          ]
        ]
      },
      body: body => heading-face(cfg)[#body],
      part: it => {
        block(
          above: 1.15em,
          below: 0.48em,
          stroke: (left: 2.4pt + accent),
          fill: accent.lighten(94%),
          inset: (left: 0.82em, right: 0.55em, y: 0.48em),
        )[
          #grid(
            columns: (1fr, 2.35em),
            gutter: 0.8em,
            align: (left + horizon, center + horizon),
            text(size: cfg.toc-part-size, weight: "semibold", fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-part-size, weight: "medium", fill: accent)[#it.page],
          )
        ]
      },
      chapter: it => {
        block(
          above: 0.92em,
          below: 0pt,
          stroke: (left: 1.6pt + accent, bottom: 0.4pt + secondary.lighten(40%)),
          inset: (left: 0.82em, right: 0.15em, top: 0.38em, bottom: 0.34em),
        )[
          #grid(
            columns: (1fr, 2.35em),
            gutter: 0.8em,
            align: (left + horizon, center + horizon),
            text(size: cfg.toc-chapter-size, weight: "semibold", fill: primary)[
              #link(it.location)[#it.body]
            ],
            box(
              width: 2.15em,
              height: 2.15em,
              radius: 999pt,
              stroke: 0.7pt + accent,
              align(center + horizon)[
                #text(size: cfg.toc-section-size, weight: "medium", fill: accent)[#it.page]
              ],
            ),
          )
        ]
      },
      section: it => {
        block(
          above: 0pt,
          below: 0pt,
          stroke: (left: 0.55pt + secondary.lighten(42%)),
          inset: (left: cfg.toc-indent + 0.82em, right: 0.15em, y: 0.18em),
        )[
          #grid(
            columns: (1fr, 2.35em),
            gutter: 0.8em,
            align: (left + horizon, center + horizon),
            text(size: cfg.toc-section-size, fill: primary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-section-size, fill: secondary)[#it.page],
          )
        ]
      },
      subsection: it => {
        block(
          above: 0pt,
          below: 0pt,
          stroke: (left: 0.55pt + secondary.lighten(42%)),
          inset: (left: cfg.toc-indent * 2 + 0.82em, right: 0.15em, y: 0.12em),
        )[
          #grid(
            columns: (1fr, 2.35em),
            gutter: 0.8em,
            align: (left + horizon, center + horizon),
            text(size: cfg.toc-subsection-size, fill: secondary)[
              #link(it.location)[#it.body]
            ],
            text(size: cfg.toc-subsection-size, fill: secondary)[#it.page],
          )
        ]
      },
    )
  },

  // Default/titled style
  titled: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.6em, stroke: (left: 2pt + cfg.accent-color), inset: (left: 0.5em))[
          #text(size: cfg.toc-chapter-size, weight: "black", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, weight: "bold", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, weight: "bold", fill: secondary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
    )
  },

  // Classic style
  classic: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.5em, below: 0.2em)[
          #text(size: cfg.toc-chapter-size, weight: "black", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
          #line(length: 100%, stroke: 0.5pt + secondary)
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, weight: "bold", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, fill: secondary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
    )
  },

  // Modern style
  modern: (cfg) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.6em)[
          #box(width: 3pt, height: 0.9em, fill: accent)
          #h(0.4em)
          #text(size: cfg.toc-chapter-size, weight: "bold", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, fill: primary)[
            #text(fill: accent)[▸] #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, fill: secondary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
    )
  },

  // Elegant style
  elegant: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.5em)[
          #text(size: cfg.toc-chapter-size, weight: "bold", fill: primary, tracking: 0.05em)[
            #link(it.location)[#smallcaps[#it.body]]
            #box(width: 1fr, repeat[#h(0.3em)·])
            #it.page
          ]
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, fill: primary, style: "italic")[
            #link(it.location)[#it.body]
            #box(width: 1fr, repeat[#h(0.3em)·])
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, fill: secondary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, repeat[#h(0.3em)·])
            #it.page
          ]
        ]
      },
    )
  },

  // Bold style
  bold: (cfg) => {
    let primary = cfg.primary-color
    let accent = cfg.accent-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.5em, stroke: (left: 3pt + accent), inset: (left: 0.6em))[
          #text(size: cfg.toc-chapter-size, weight: "black", fill: primary)[
            #link(it.location)[#upper(it.body)]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, weight: "bold", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, fill: secondary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
    )
  },

  // Minimal style
  minimal: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.4em)[
          #text(size: cfg.toc-chapter-size, weight: "regular", fill: primary)[
            #link(it.location)[#it.body]
            #h(1fr)
            #it.page
          ]
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, fill: primary)[
            #link(it.location)[#it.body]
            #h(1fr)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, fill: secondary)[
            #link(it.location)[#it.body]
            #h(1fr)
            #it.page
          ]
        ]
      },
    )
  },

  // Scholarly style
  scholarly: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.6em, below: 0.3em)[
          #text(size: cfg.toc-chapter-size, weight: "bold", fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      section: it => {
        block(inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-section-size, fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(inset: (left: cfg.toc-indent * 2))[
          #text(size: cfg.toc-subsection-size, fill: secondary, style: "italic")[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
    )
  },

  // Simple style - clean flat list with dots
  simple: (cfg) => {
    let primary = cfg.primary-color
    let secondary = cfg.secondary-color
    (
      chapter: it => {
        block(above: 0.4em)[
          #text(size: cfg.toc-chapter-size, fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      section: it => {
        block(above: 0.4em)[
          #text(size: cfg.toc-section-size, fill: primary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
      subsection: it => {
        block(above: 0.3em, inset: (left: cfg.toc-indent))[
          #text(size: cfg.toc-subsection-size, fill: secondary)[
            #link(it.location)[#it.body]
            #box(width: 1fr, cfg.toc-fill)
            #it.page
          ]
        ]
      },
    )
  },
)

#let _toc-with-part(renderer, cfg) = {
  let primary = cfg.primary-color
  let accent = cfg.accent-color

  let part-renderer = if "part" in renderer {
    renderer.part
  } else {
    it => {
      // No leader: the rule below already ties the title to its page, and
      // a dotted fill on the part line read as noise in every legacy style.
      block(above: 0.9em, below: 0.35em)[
        #align(center)[
          #text(size: cfg.toc-part-size, weight: "bold", fill: primary)[
            #link(it.location)[#it.body]
            #h(1fr)
            #it.page
          ]
          #line(length: 100%, stroke: 0.6pt + accent)
        ]
      ]
    }
  }

  let result = (
    part: part-renderer,
    chapter: renderer.chapter,
    section: renderer.section,
    subsection: renderer.subsection,
  )

  // Newer TOC systems can coordinate the title and the outline typography.
  // Older renderers deliberately keep the historical generic title treatment.
  if "title" in renderer { result.title = renderer.title }
  if "body" in renderer { result.body = renderer.body }
  result
}

// Get TOC style renderer, fallback to titled style
#let get-toc-style(style-name, cfg) = {
  let renderer = if style-name in toc-styles {
    (toc-styles.at(style-name))(cfg)
  } else {
    (toc-styles.at("titled"))(cfg)
  }
  _toc-with-part(renderer, cfg)
}

// An outline entry as the TOC renderers read it: the text shown, where it
// links to, and its page number. For a heading the text is its body (the
// number is already part of it); for a figure, its supplement, number and
// caption, since the figure's own body is the image or the table itself.
#let _toc-entry(it, separator: [ -- ]) = {
  let el = it.element
  let body = if el.func() == figure {
    let caption = if el.caption == none { none } else { el.caption.body }
    let prefix = it.prefix()
    if prefix == none { caption }
    else if caption == none { prefix }
    else { [#prefix#separator#caption] }
  } else {
    el.body
  }
  (body: body, location: el.location(), page: it.page(), level: it.level)
}

// The title of a TOC-like list in the style of `toc-renderer`.
#let _toc-title(toc-renderer, cfg, title, alignment) = {
  if "title" in toc-renderer {
    (toc-renderer.title)(title, alignment)
  } else {
    align(alignment)[
      #text(size: cfg.chapter-size, weight: "bold", fill: cfg.primary-color)[#title]
    ]
    v(1em)
  }
}

#let _toc-style-name(style, cfg) = {
  if style != none { style } else if cfg.toc-style != none { cfg.toc-style } else { cfg.style }
}

// Space before a TOC entry: toc-<level>-above overrides the TOC style's own
// spacing. The wrapper's own spacing replaces the entry's (block spacing at
// the edge of a container is dropped), and below: 0pt leaves the gap to the
// next entry to that entry's own "above".
#let _toc-spaced(cfg, level, body) = {
  let above = cfg.at("toc-" + level + "-above", default: auto)
  if above == auto { body } else { block(above: above, below: 0pt, body) }
}

// Default title of the table of contents, in the text language.
// Must be called inside context.
#let _toc-default-title() = (
  en: "Table of Contents",
  fr: "Table des matières",
  de: "Inhaltsverzeichnis",
  it: "Indice",
  es: "Índice",
).at(text.lang, default: "Table of Contents")

/// Styled table of contents
#let beautitled-toc(
  title: auto,  // auto = use config toc-title, none = no title, or custom string
  depth: 3,
  style: none,  // Override style for TOC only
  title-align: center,  // Title alignment: center, left, right
) = context {
  let cfg = beautitled-config.get()
  let actual-title = if title == auto { cfg.toc-title } else { title }
  let actual-title = if actual-title == auto { _toc-default-title() } else { actual-title }
  let toc-renderer = get-toc-style(_toc-style-name(style, cfg), cfg)
  let has-parts = cfg.enable-parts or part-counter.final().first() > 0

  // Title (only if provided)
  if actual-title != none { _toc-title(toc-renderer, cfg, actual-title, title-align) }

  // Custom outline rendering based on style.
  // Typst 0.14 does not reliably match outline.entry.where(level: ...),
  // so branch on the entry level inside a single show rule.
  show outline.entry: it => {
    let e = _toc-entry(it)
    if has-parts {
      if it.level == 1 {
        _toc-spaced(cfg, "part", (toc-renderer.part)(e))
      } else if it.level == 2 {
        _toc-spaced(cfg, "chapter", block(inset: (left: cfg.toc-indent))[#(toc-renderer.chapter)(e)])
      } else if it.level == 3 {
        _toc-spaced(cfg, "section", block(inset: (left: cfg.toc-indent))[#(toc-renderer.section)(e)])
      } else if it.level == 4 {
        _toc-spaced(cfg, "subsection", block(inset: (left: cfg.toc-indent))[#(toc-renderer.subsection)(e)])
      } else {
        it
      }
    } else {
      if it.level == 1 {
        _toc-spaced(cfg, "chapter", (toc-renderer.chapter)(e))
      } else if it.level == 2 {
        _toc-spaced(cfg, "section", (toc-renderer.section)(e))
      } else if it.level == 3 {
        _toc-spaced(cfg, "subsection", (toc-renderer.subsection)(e))
      } else {
        it
      }
    }
  }

  let toc-body = outline(
    title: none,
    depth: depth,
    indent: auto,
  )

  if "body" in toc-renderer {
    (toc-renderer.body)(toc-body)
  } else {
    toc-body
  }
}

// Default title of a list of figures of `kind`, in the text language.
#let _figures-title(kind, cfg) = {
  let key = if kind == image { "lof-title" } else if kind == table { "lot-title" } else { none }
  if key == none { return none }
  let configured = cfg.at(key, default: auto)
  if configured != auto { return configured }
  let titles = (
    en: ("List of Figures", "List of Tables"),
    fr: ("Table des figures", "Liste des tableaux"),
    de: ("Abbildungsverzeichnis", "Tabellenverzeichnis"),
    it: ("Elenco delle figure", "Elenco delle tabelle"),
    es: ("Índice de figuras", "Índice de tablas"),
  )
  let pair = titles.at(text.lang, default: titles.en)
  if kind == image { pair.at(0) } else { pair.at(1) }
}

/// Styled list of figures (or of tables, listings, any figure kind), in the
/// look of the table of contents: same title treatment, one entry per figure
/// with its number, caption and page.
///
/// - kind: figure kind to list (image, table, raw, or a custom kind)
/// - target: what to list instead, as for outline() (e.g. a selector
///   matching several kinds); auto = figure.where(kind: kind)
/// - title: auto = lof-title / lot-title (default "List of Figures" / "List
///   of Tables", in the text language), none = no title, or any content
/// - level: which TOC level the entries look like: "chapter", "section"
///   (default) or "subsection"
/// - separator: between the figure number and its caption
#let beautitled-figures(
  kind: image,
  target: auto,
  title: auto,
  style: none,
  title-align: center,
  level: "section",
  separator: [ -- ],
) = context {
  assert(level in ("chapter", "section", "subsection"),
    message: "beautitled-figures: level must be \"chapter\", \"section\" or \"subsection\", got " + repr(level))
  let cfg = beautitled-config.get()
  let actual-title = if title == auto { _figures-title(kind, cfg) } else { title }
  let toc-renderer = get-toc-style(_toc-style-name(style, cfg), cfg)

  if actual-title != none { _toc-title(toc-renderer, cfg, actual-title, title-align) }

  show outline.entry: it => (toc-renderer.at(level))(_toc-entry(it, separator: separator))
  let body = outline(
    title: none,
    target: if target == auto { figure.where(kind: kind) } else { target },
  )
  if "body" in toc-renderer { (toc-renderer.body)(body) } else { body }
}

/// Styled list of tables: beautitled-figures(kind: table).
#let beautitled-tables = beautitled-figures.with(kind: table)

// ============================================================================
// Running Header
// ============================================================================

/// Return the formatted title of the current chapter (or section) for use in a
/// page header.  Works with both beautitled-init (native `= Heading` syntax) and
/// direct beautitled function calls.
///
/// Parameters:
///   level  - Logical heading level to display (1 = chapter, 2 = section, …)
#let beautitled-header(level: 1) = context {
  let cfg = beautitled-config.get()
  let target-level = if cfg.enable-parts { level + 1 } else { level }
  let current-page = here().page()
  let candidates = query(heading.where(level: target-level, outlined: true)).filter(h =>
    h.has("label") and str(h.label) == "_btl-internal" and h.location().page() <= current-page
  )
  if candidates.len() == 0 { [] }
  else { candidates.last().body }
}

/// Whether a chapter (or a part) starts on the current page. Needs a context.
/// Lets a page header or footer stay bare on opening pages, as books do:
///
///   #set page(header: context if not beautitled-opening-page() [ ... ])
#let beautitled-opening-page() = {
  let current-page = here().page()
  let chapter-level = if beautitled-config.get().enable-parts { 2 } else { 1 }
  query(<_btl-internal>).any(h =>
    h.func() == heading and h.level <= chapter-level and h.location().page() == current-page
  )
}

// ============================================================================
// Show Rule Initialization
// ============================================================================

// Marks the native headings that did not ask for `numbering: none`.
#let _auto-numbering(..nums) = none

#let beautitled-init(doc) = {
  // Transform native Typst headings to beautitled styled versions.
  //
  // _btl-internal headings: emitted in-flow by beautitled functions (from-init:true)
  // and are rendered as zero-size by returning [].
  //
  // Counter undo: Typst auto-increments counter(heading) for every heading element,
  // including the original intercepted heading AND the _btl-internal one. We undo the
  // first increment so only the _btl-internal heading counts (prevents doubled numbering).
  //
  // counter(heading) is a multi-level counter. Its update function receives the full
  // counter state as separate positional arguments (one per active level). We must only
  // decrement the component that matches the heading's level.
  show ref: beautitled-show-ref
  // `= Title` and heading(numbering: none)[Title] both read `numbering: none`.
  // An explicit argument wins over a show-set rule: after this one, only the
  // explicit ones still read none, and they are drawn unnumbered.
  show heading.where(level: 1, numbering: none): set heading(numbering: _auto-numbering)
  show heading.where(level: 2, numbering: none): set heading(numbering: _auto-numbering)
  show heading.where(level: 3, numbering: none): set heading(numbering: _auto-numbering)
  show heading.where(level: 4, numbering: none): set heading(numbering: _auto-numbering)
  show heading.where(level: 5, numbering: none): set heading(numbering: _auto-numbering)
  // A native #outline(...) (a list of figures, of tables, a plain table of
  // contents) brings its own title as a level-1 heading. Without this rule it
  // went through the interception below and became a numbered chapter: it
  // showed up in the table of contents and shifted every chapter number.
  // It is drawn as a TOC title instead, in the TOC style.
  show outline: it => {
    show heading: set heading(numbering: none) // the title steps no counter
    show heading: h => context {
      let cfg = beautitled-config.get()
      let toc-renderer = get-toc-style(_toc-style-name(none, cfg), cfg)
      _toc-title(toc-renderer, cfg, h.body, center)
    }
    it
  }
  // The title of a #bibliography(...) is a level-1 heading too: with parts
  // enabled it became a part of its own. It is an unnumbered chapter instead.
  show bibliography: it => {
    show heading.where(level: 1): h => context {
      if h.has("label") and str(h.label) == "_btl-internal" { [] }
      else if beautitled-config.get().enable-parts { chapter(h.body, numbered: false, from-init: true) }
      else { h }
    }
    it
  }
  show heading.where(level: 1): it => {
    if it.has("label") and str(it.label) == "_btl-internal" { [] }
    else {
      // Forwarded so the heading function can emit its reference metadata.
      // The label stays on this original element (from-init: true keeps the
      // heading function from re-emitting it and making it ambiguous).
      let lbl = if it.has("label") { it.label } else { none }
      let numbered = if it.numbering == none { false } else { auto }
      counter(heading).update((..args) => {
        let v = args.pos()
        (calc.max(0, v.at(0) - 1), ..v.slice(1))
      })
      context {
        let cfg = beautitled-config.get()
        if cfg.enable-parts { part(it.body, numbered: numbered, label: lbl, from-init: true) }
        else { chapter(it.body, numbered: numbered, label: lbl, from-init: true) }
      }
    }
  }
  show heading.where(level: 2): it => {
    if it.has("label") and str(it.label) == "_btl-internal" { [] }
    else {
      // Forwarded so the heading function can emit its reference metadata.
      // The label stays on this original element (from-init: true keeps the
      // heading function from re-emitting it and making it ambiguous).
      let lbl = if it.has("label") { it.label } else { none }
      let numbered = if it.numbering == none { false } else { auto }
      counter(heading).update((..args) => {
        let v = args.pos()
        if v.len() < 2 { return v }
        (v.at(0), calc.max(0, v.at(1) - 1), ..v.slice(2))
      })
      context {
        let cfg = beautitled-config.get()
        if cfg.enable-parts { chapter(it.body, numbered: numbered, label: lbl, from-init: true) }
        else { section(it.body, numbered: numbered, label: lbl, from-init: true) }
      }
    }
  }
  show heading.where(level: 3): it => {
    if it.has("label") and str(it.label) == "_btl-internal" { [] }
    else {
      // Forwarded so the heading function can emit its reference metadata.
      // The label stays on this original element (from-init: true keeps the
      // heading function from re-emitting it and making it ambiguous).
      let lbl = if it.has("label") { it.label } else { none }
      let numbered = if it.numbering == none { false } else { auto }
      counter(heading).update((..args) => {
        let v = args.pos()
        if v.len() < 3 { return v }
        (v.at(0), v.at(1), calc.max(0, v.at(2) - 1), ..v.slice(3))
      })
      context {
        let cfg = beautitled-config.get()
        if cfg.enable-parts { section(it.body, numbered: numbered, label: lbl, from-init: true) }
        else { subsection(it.body, numbered: numbered, label: lbl, from-init: true) }
      }
    }
  }
  show heading.where(level: 4): it => {
    if it.has("label") and str(it.label) == "_btl-internal" { [] }
    else {
      // Forwarded so the heading function can emit its reference metadata.
      // The label stays on this original element (from-init: true keeps the
      // heading function from re-emitting it and making it ambiguous).
      let lbl = if it.has("label") { it.label } else { none }
      let numbered = if it.numbering == none { false } else { auto }
      counter(heading).update((..args) => {
        let v = args.pos()
        if v.len() < 4 { return v }
        (v.at(0), v.at(1), v.at(2), calc.max(0, v.at(3) - 1), ..v.slice(4))
      })
      context {
        let cfg = beautitled-config.get()
        if cfg.enable-parts { subsection(it.body, numbered: numbered, label: lbl, from-init: true) }
        else { subsubsection(it.body, numbered: numbered, label: lbl, from-init: true) }
      }
    }
  }
  show heading.where(level: 5): it => {
    if it.has("label") and str(it.label) == "_btl-internal" { [] }
    else {
      // Forwarded so the heading function can emit its reference metadata.
      // The label stays on this original element (from-init: true keeps the
      // heading function from re-emitting it and making it ambiguous).
      let lbl = if it.has("label") { it.label } else { none }
      let numbered = if it.numbering == none { false } else { auto }
      context {
        let cfg = beautitled-config.get()
        if cfg.enable-parts {
          counter(heading).update((..args) => {
            let v = args.pos()
            if v.len() < 5 { return v }
            (v.at(0), v.at(1), v.at(2), v.at(3), calc.max(0, v.at(4) - 1), ..v.slice(5))
          })
          subsubsection(it.body, numbered: numbered, label: lbl, from-init: true)
        } else if it.numbering == _auto-numbering {
          // Not a beautitled level here: drawn as Typst does without numbering.
          counter(heading).update((..args) => {
            let v = args.pos()
            if v.len() < 5 { return v }
            v.slice(0, 4)
          })
          block(it.body)
        } else { it }
      }
    }
  }
  // Suppress original headings from outline (beautitled creates its own entries)
  set heading(outlined: false, bookmarked: false)
  doc
}

// ============================================================================
// Preset Configurations
// ============================================================================

/// French academic preset
#let preset-french = beautitled-setup.with(
  part-prefix: "Partie",
  chapter-prefix: "Chapitre",
  section-prefix: "Section",
  subsection-prefix: "Sous-section",
  subsubsection-prefix: "Paragraphe",
  appendix-prefix: "Annexe",
)

/// English preset
#let preset-english = beautitled-setup.with(
  part-prefix: "Part",
  chapter-prefix: "Chapter",
  section-prefix: "Section",
  subsection-prefix: "Subsection",
  subsubsection-prefix: "Paragraph",
  appendix-prefix: "Appendix",
)

/// German academic preset
#let preset-german = beautitled-setup.with(
  part-prefix: "Teil",
  chapter-prefix: "Kapitel",
  section-prefix: "Abschnitt",
  subsection-prefix: "Unterabschnitt",
  subsubsection-prefix: "Absatz",
  appendix-prefix: "Anhang",
)

/// No numbering preset
#let preset-no-numbers = beautitled-setup.with(
  show-part-number: false,
  show-chapter-number: false,
  show-section-number: false,
  show-subsection-number: false,
)

// ============================================================================
// Color Themes
// ============================================================================

/// Ocean blue theme
#let theme-ocean = beautitled-setup.with(
  primary-color: rgb("#1a5276"),
  secondary-color: rgb("#5dade2"),
  accent-color: rgb("#2980b9"),
)

/// Forest green theme
#let theme-forest = beautitled-setup.with(
  primary-color: rgb("#1e8449"),
  secondary-color: rgb("#82e0aa"),
  accent-color: rgb("#27ae60"),
)

/// Royal purple theme
#let theme-royal = beautitled-setup.with(
  primary-color: rgb("#6c3483"),
  secondary-color: rgb("#bb8fce"),
  accent-color: rgb("#8e44ad"),
)

/// Monochrome theme
#let theme-mono = beautitled-setup.with(
  primary-color: rgb("#2c3e50"),
  secondary-color: rgb("#7f8c8d"),
  accent-color: rgb("#34495e"),
)

/// Warm theme
#let theme-warm = beautitled-setup.with(
  primary-color: rgb("#a04000"),
  secondary-color: rgb("#dc7633"),
  accent-color: rgb("#d35400"),
)

/// Coral theme
#let theme-coral = beautitled-setup.with(
  primary-color: rgb("#c0392b"),
  secondary-color: rgb("#e74c3c"),
  accent-color: rgb("#e74c3c"),
)
