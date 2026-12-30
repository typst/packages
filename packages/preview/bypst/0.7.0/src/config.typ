// ===================================================================
// BYPST — CONFIGURATION (colors, fonts, sizes, spacing)
// Branding and tuning constants. No dependencies; imported by the
// other theme modules.
// ===================================================================

// ===================================================================
// INSTITUTIONAL SHORTCUTS
// ===================================================================

#let bips-en = [Leibniz Institute for Prevention Research and Epidemiology --- BIPS]
#let bips-de = [Leibniz-Institut für Präventionsforschung und Epidemiologie --- BIPS]

// ===================================================================
// COLOR DEFINITIONS
// ===================================================================

#let bips-blue = rgb(23, 99, 170)
#let bips-logo-blue = rgb(65, 125, 177)
#let bips-text-gray = rgb(66, 66, 66)
#let bips-orange = rgb(250, 133, 55)
#let bips-green = rgb(49, 210, 57)

// ===================================================================
// TYPOGRAPHY CONFIGURATION
// ===================================================================

// Font families (with fallbacks for systems without Fira fonts)
// Typst bundles no sans font, so cover each OS: Arial (Windows/macOS), DejaVu
// Sans (Linux). Each missing family warns, so keep the chain short.
#let font-family-text = ("Fira Sans", "Arial", "DejaVu Sans")
#let font-family-code = ("Fira Mono", "DejaVu Sans Mono")
#let font-family-math = ("New Computer Modern Math",)

// Main content styling
#let font-size-base = 18pt
#let font-color-base = bips-text-gray

#let font-size-small = 14pt

#let font-size-tiny = 12pt
#let font-size-large = 22pt
#let font-size-huge = 26pt

// Em ratios for the size helpers (small/tiny/large/huge), derived from the
// pt sizes above so there is a single source. Used em-relative so the helpers
// scale automatically with base-size and any surrounding text size.
#let font-em-small = font-size-small / font-size-base
#let font-em-tiny = font-size-tiny / font-size-base
#let font-em-large = font-size-large / font-size-base
#let font-em-huge = font-size-huge / font-size-base

// Heading styling (sizes are em-based in show rules, so they scale with base-size)
// h1: 1.11em, h2: 1em, h3: 1em (h3 distinguished by color, not size)
#let heading-color-1 = bips-blue
#let heading-weight-1 = "bold"
#let heading-color-2 = bips-blue
#let heading-weight-2 = "bold"
#let heading-color-3 = bips-text-gray
#let heading-weight-3 = "bold"

// Slide title and subtitle styling
#let font-size-slide-title = 26pt
#let font-size-slide-title-only = 30pt  // Slightly larger when no subtitle
#let font-color-slide-title = bips-blue
#let font-weight-slide-title = 600

// Height of the title area (keeps the divider at a consistent position).
// Tuned with _title-divider-gap so the divider meets the logo's lower edge:
// 1.55cm top margin + 1.6cm + 0.35cm gap = 3.5cm = logo bottom (3cm @ dy 0.5cm).
#let slide-title-area-height = 1.6cm

#let font-size-slide-subtitle = 20pt
#let font-color-slide-subtitle = bips-blue
#let font-weight-slide-subtitle = "regular"

// Title slide styling
#let font-size-title-slide-main = 26pt
#let font-color-title-slide-main = bips-blue
#let font-weight-title-slide-main = 500

#let font-size-title-slide-subtitle = 20pt
#let font-color-title-slide-subtitle = bips-blue
#let font-weight-title-slide-subtitle = 400

#let font-size-title-slide-author = 20pt
#let font-color-title-slide-author = bips-blue
#let font-weight-title-slide-author = 500

#let font-size-title-slide-institution = 18pt
#let font-color-title-slide-institution = bips-text-gray
#let font-weight-title-slide-institution = "regular"

#let font-size-title-slide-date = 16pt
#let font-color-title-slide-date = bips-text-gray
#let font-weight-title-slide-date = "regular"

// Section slide styling
#let font-size-section-slide = 40pt
#let font-color-section-slide = bips-blue
#let font-weight-section-slide = "bold"

// Outline slide styling. Entries are `outline-max-size` (em of the body text),
// kept below the slide title; when they would overflow `outline-fill-height`
// of the content area they shrink, down to `outline-min-size`.
#let font-color-outline = bips-blue
#let font-weight-outline = "medium"
#let font-color-outline-number = font-color-base
#let outline-max-size = 1.3
#let outline-min-size = 0.7 // ~14 entries fit at this size
#let outline-fill-height = 0.85
#let outline-row-gap = 0.9 // em, between entries
#let outline-number-gap = 0.6em // between a section number and its title

// Thanks slide styling
#let font-size-thanks-slide-main = 24pt
#let font-color-thanks-slide-main = bips-blue
#let font-weight-thanks-slide-main = "bold"

#let font-size-thanks-slide-website = 20pt
#let font-color-thanks-slide-website = bips-blue
#let font-weight-thanks-slide-website = "regular"

#let font-size-thanks-slide-contact = 14pt
#let font-color-thanks-slide-contact = bips-text-gray
#let font-weight-thanks-slide-contact = "regular"

// Page number styling
#let font-size-page-number = 18pt
#let font-color-page-number = bips-text-gray
#let font-weight-page-number = "regular"

// Code styling
#let font-scale-code-inline = 1
#let font-scale-code-block = 0.8

// Footnote entry text size, as a fraction of the base body size
#let font-scale-footnote = 0.8

// Secondary text at the slide bottom (footnotes, slide-note): lighter than
// body text so it recedes behind the slide content.
#let font-color-footnote = luma(110)
#let footnote-separator-stroke = 0.5pt + luma(160)

// Distance from the content area's bottom edge down to slide-note's top
#let slide-note-gap = 0.25em

// Placeholder box for figures not yet available
#let placeholder-fill = luma(245)
#let placeholder-stroke = (paint: luma(160), dash: "dashed")

// Bottom page margin, shared by theme.typ's config-page and slides.typ's
// header config-page (both set explicit margins that must match).
#let page-margin-bottom = 1.55cm

// Deck progress bar (opt-in via bips-theme(progress-bar: true)).
// The track reuses the same tint as the table header fill in theme.typ.
#let progress-bar-height = 3pt
#let progress-bar-fill = bips-blue
#let progress-bar-track = bips-blue.lighten(85%)

// Footer descent that lands the bar flush with the bottom page edge: the
// bottom page margin less the bar's own height.
#let progress-bar-descent = page-margin-bottom - progress-bar-height

// List and enumeration spacing
#let list-spacing = 0.6em
#let enum-spacing = 0.6em
#let terms-spacing = 0.6em

#let bips-website = "www.leibniz-bips.de"

// Chrome strings the theme renders itself, keyed by `text.lang`. Anything
// missing — an absent language, an absent key — falls back to the English
// entry, so a deck in an unsupported language still reads sensibly.
#let theme-strings = (
  en: (
    thanks: "Thank you for your attention!",
    contact: "Contact",
    references: "References",
    outline: "Outline",
    institution: bips-en,
    address: [Achterstraße 30\ 28359 Bremen\ Germany],
  ),
  de: (
    thanks: "Vielen Dank für Ihre Aufmerksamkeit!",
    contact: "Kontakt",
    references: "Literatur",
    outline: "Gliederung",
    institution: bips-de,
    address: [Achterstraße 30\ 28359 Bremen\ Deutschland],
  ),
)

// Block quote styling. A thinner, lighter rule than `callout`'s 4pt accent,
// and no fill, so a quote never reads as a callout.
#let quote-rule-width = 2pt
#let quote-rule-color = bips-blue.lighten(50%)
#let quote-inset = 1em
#let quote-attribution-color = bips-blue

// Figure caption size, as a fraction of the surrounding text size.
#let caption-scale = 0.8

// Emphasis and strong text styling
#let font-color-emphasis = bips-blue
#let font-color-strong = bips-blue
