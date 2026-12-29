#import "@preview/sos-ugent-style:1.0.0": (
  utils,
  modules, // TODO: clean up API
)
#import utils: i18n-page-numbering
#import modules.styling.elements: (
  ugent-show-outlines,
  ugent-caption,
  ugent-heading-rules,
  ugent-heading-numbering,
  ugent-bibliography-theme,
)
#import modules.utils.links: color-links
#import modules.utils.smart-referencing: (
  heading-ref,
  default-contextual-ref-supplement-handlers,
  unnumbered-subheading-ref,
  math-ref-to-eq-number,
)

#let font-size = 11pt // Guidelines: 11 or 12
#let font-default = "Liberation Sans"

// TODO for ugent-doc:
// - ugent-doc lengths
// - ugent-doc strut
// - titlepage (in elements.typ)

// Entry point of the ugent-doc theme
#let ugent-doc-style(
  /// The title of your document: content
  title: none,
  /// The authors of your document: an array of strings
  authors: none,
  language: "nl", // convenience
  faculty: none,

  // UTIL OPTIONS
  /// none | dict | (todo: function --> use as init-glossary, can be 'preconfigured' by `.with()`)
  font: font-default, // use none to disable
  font-size: font-size,
  glossary-entries: none,
  color-external-links: auto,
  color-internal-links: none,

  /// Capitalize heading references? From 'see chapter 3 and annex A' to 'see Chapter 3 and Annex A'
  /// Remark you can always use `:cap` and `:nocap` modifiers.
  default-capitalize-heading-refs: false,
  reference-unnumbered-subheadings: false,

  body,
) = {
  // Set the properties of the main PDF file (only part of template for convenience).
  let document-args = if title != none { (title: title) } + if authors != none { (author: authors) }
  set document(..document-args)

  // Set the basic page properties.
  set page(
      paper: "a4",
      // TODO: how to best present this choice in the API: (maybe "book" vs "digital")?
      // - if on paper: use inside/outside
      // - if only digitally: left/right
      /* MPP educational master */
      //margin: (inside: 2cm, outside: 3cm, rest: 2.5cm),
      margin: (right: 2cm, left: 3cm, rest: 2.5cm),
      // TODO: what is the most common margin setting accross all faculties
      // *for documents*? What about dissertations? update both accordingly
      // - present API or clear documentation on default & on how to change it
      /* Dissertation faculty EA */
      // margin: (all: 2.5cm),
      // margin: (inside: 4cm, outside: 1cm, rest: 2.5cm), // Interpreted correctly??
  )

  // Set the basic paragraph properties.
  set par(
      // line spacing. Should be similar to baselinestretch=1.15 in LaTeX (TODO: verify)
      leading: 1em,
      // Disable justification, according to @polleflietScorenMetJe2023[pg. 286] and @VerzorgJeLayout
      //justify: true,            // LaTeX look, but less readable
      linebreaks: "optimized",    // Still try to optimize placement by considering the whole paragraph
      // Only ever use blank line as seperation @polleflietScorenMetJe2023[pg. 299] and @TekststructuurIndelingHoofdstukken
      //first-line-indent: 1.8em, // LaTeX look, but not desired at UGent (TODO: or only in Dutch?)
      spacing: 1.6em,
  )

  // Set the basic text properties.
  set text(font: font) if font != none
  set text(size: font-size) if font-size != none
  set text(
      lang: language,
      fallback: true,
      hyphenate: false,
  )

  // Enable colored links. Need to be before `init-glossary` to prevent coloring glossy refs.
  show: color-links.with(external: color-external-links, internal: color-internal-links)

  // Initialize the glossary if used (not a simple if, due to scoping of show)
  show: body => {
    if glossary-entries != none {
      // Late import, don't make dependency if not used
      import utils: glossy
      show: glossy().init-glossary.with(glossary-entries, term-links: true)
      body
    } else {
      body
    }
  }

  // Style outlines & fix state
  show outline: it => {
    let in-outline = state("in-outline", false)
    in-outline.update(true)
    it
    in-outline.update(false)
  }
  show: ugent-show-outlines

  // Referencing headings
  show ref: unnumbered-subheading-ref.with(
    behaviour: if reference-unnumbered-subheadings { "ref-superheading" }
               else { "panic" })
  show ref: heading-ref.with(
    contextual-supplement-handlers: default-contextual-ref-supplement-handlers(capitalize: default-capitalize-heading-refs),
  )  // Nice formatting for heading references

  body
}

/// A version of ugent-doc-style enhanced with page numbering, ugent headings,
/// nice mathematical references and some default figure settings.
#let ugent-doc-style-enhanced(
  // DUAL USE
  title: none,
  author: none,
  faculty: none,
  secondary-faculty: none,

  // DISSERTATION OPTIONS
  language: "nl",
  ..kwargs,
  body,
) = {
  show: ugent-doc-style.with(
    title: title,
    authors: author,
    faculty: faculty,
    language: language,
    ..kwargs
  )

  // Set the pages to show as "# of #" by default (effectivelly starting in body to end).
  set page(numbering: i18n-page-numbering)

  // Default heading outside sections
  show: ugent-heading-rules
  show: ugent-bibliography-theme

  // Number equations and references to equations.
  set math.equation(numbering: "(1)")
  // Create the automatic references WITH parentheses, like "Vergelijking (15)"
  show ref: math-ref-to-eq-number

  // Some default figure settings (ugent captions, can span multiple pages and aligned at the center)
  show figure.caption: ugent-caption.with(align: "center")
  show figure: set block(breakable: true)
  show figure: align.with(center)

  body
}
