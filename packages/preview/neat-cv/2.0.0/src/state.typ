// Global state for theme and author information
#let __st-theme = state("theme")
#let __st-author = state("author")
#let __st-profile-picture = state("profile-picture", none)

// ---- Constants ----
/// Scaling factor to apply to the body font size to obtain the side-content font size.
#let SIDE_CONTENT_FONT_SIZE_SCALE = 0.78
/// Scaling factor to apply to the body font size to obtain the item-pills font size.
#let ITEM_PILLS_FONT_SIZE_SCALE = 0.92
/// Scaling factor to apply to the body font size to obtain the footer font size.
#let FOOTER_FONT_SIZE_SCALE = 0.7
/// Gap between the header (colored block at the top) and body
#let HEADER_BODY_GAP = 6mm
/// Diameter of the profile picture when it goes inside the header
#let HEADER_PICTURE_SIZE = 2.5cm
/// Horizontal page margin
#let HORIZONTAL_PAGE_MARGIN = 12mm
/// Vertical page margin
#let VERTICAL_PAGE_MARGIN = 15mm
/// Height of the level bar
#let LEVEL_BAR_HEIGHT = 3pt
/// Width of the left column in an `entry()` or `publication()`
#let ENTRY_LEFT_COLUMN_WIDTH = 5.9em
/// Scaling factor for the date/year left column in entries and publications
#let ENTRY_DATE_FONT_SIZE_SCALE = 0.8
/// Scaling factor for the main content column in entries and publications
#let ENTRY_CONTENT_FONT_SIZE_SCALE = 0.85
/// Width of the thin sidebar variant
#let THIN_SIDE_WIDTH = 1cm

/// User-tunable layout sizes for the CV and letter via the `layout-overrides` parameter.
#let DEFAULT_LAYOUT_SIZES = (
  /// Width of the sidebar in `cv-with-side`
  side-width: 4.3cm,
  /// Bottom padding of the header block (controls header height)
  header-padding: 7mm,
  /// Gap between the header (colored block at the top) and body
  header-body-gap: HEADER_BODY_GAP,
  /// Horizontal page margin
  page-margin-x: HORIZONTAL_PAGE_MARGIN,
  /// Vertical page margin
  page-margin-y: VERTICAL_PAGE_MARGIN,
)

/// Global state holding the merged layout sizes, set by `cv()`.
#let __st-layout-sizes = state("layout-sizes", DEFAULT_LAYOUT_SIZES)

/// Default style options shared by `cv()` and `letter()`.
#let DEFAULT_STYLE = (
  /// Profile picture
  /// -> image | none
  profile-picture: none,
  /// Accent color for highlights
  /// -> color
  accent-color: rgb("#408abb"),
  /// Main text color
  /// -> color
  font-color: rgb("#222222"),
  /// Color for header background
  /// -> color
  header-color: luma(50),
  /// Date string for footer
  /// -> string | auto
  date: auto,
  /// Font for headings
  /// -> string
  heading-font: "Fira Sans",
  /// Font(s) for body text
  /// -> array
  body-font: ("Noto Sans", "Roboto"),
  /// Font size for body text
  /// -> length
  body-font-size: 10.5pt,
  /// Paper size
  /// -> string
  paper-size: "us-letter",
  /// Layout overrides (see `DEFAULT_LAYOUT_SIZES`)
  /// -> dictionary
  layout-overrides: (:),
  /// Show the contact information in the header
  /// -> boolean
  header-contact: false,
  /// Extra line below the default footer (e.g. a data processing consent)
  /// -> content | none
  footer-note: none,
  /// Optional custom footer
  /// -> content | auto
  footer: auto,
)


/// Dot separator used between inline items (footer, position list, etc.)
#let DOT_SEPARATOR = box(inset: (x: 0.5em), sym.dot.c)


// ---- Utilities ----
/// Calculate/scale the length of stroke elements, as strokes are visual
/// elements and should have a constant length.
///
/// -> length
#let __stroke_length(x) = x * 1pt

/// Color for secondary text (dates, locations, notes, footer).
///
/// -> color
#let __muted-color(theme) = theme.font-color.lighten(35%)

/// Faint tint of an accent color, for thin lines and outlines.
///
/// -> color
#let __faint-accent(color) = color.lighten(50%)

/// Pale tint of an accent color, used as the background of level bars.
///
/// -> color
#let __track-color(color) = color.lighten(78%)

/// Stroke for the thin decorative lines.
///
/// -> stroke
#let __hairline(theme) = (
  __faint-accent(theme.accent-color) + __stroke_length(0.5)
)
