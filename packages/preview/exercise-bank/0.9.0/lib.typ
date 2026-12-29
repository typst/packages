// exercise-bank - Exercise Package for Typst
// Handles exercises with metadata, content, and solutions
// Supports multiple display modes and filtering

// =============================================================================
// External Package Imports
// =============================================================================

#import "@preview/tiaoma:0.4.0": qrcode as _tiaoma-qrcode
#import "@preview/wrap-it:0.1.1": wrap-content as _wrap-content

// =============================================================================
// State and Counters
// =============================================================================

#let optional-star-icon(size: 0.62em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #polygon(
    fill: fill,
    (0.50 * size, 0.00 * size),
    (0.62 * size, 0.34 * size),
    (0.98 * size, 0.35 * size),
    (0.69 * size, 0.56 * size),
    (0.79 * size, 0.91 * size),
    (0.50 * size, 0.70 * size),
    (0.21 * size, 0.91 * size),
    (0.31 * size, 0.56 * size),
    (0.02 * size, 0.35 * size),
    (0.38 * size, 0.34 * size),
  )
]

// Diagonal dumbbell (haltère, fitness-icon convention): marks exercises whose
// correction will be handed out — students train on their own with the corrigé.
// Solid silhouette, readable at badge size; students learn the icon, no
// explanatory text needed.
#let corr-given-icon(size: 0.75em) = box(width: size, height: size, inset: 0pt)[
  #place(top + left, rotate(-45deg, origin: center, box(width: size, height: size)[
    #place(top + left, dx: 0.02 * size, dy: 0.28 * size,
      rect(width: 0.17 * size, height: 0.44 * size, fill: black, radius: 0.04 * size))
    #place(top + left, dx: 0.81 * size, dy: 0.28 * size,
      rect(width: 0.17 * size, height: 0.44 * size, fill: black, radius: 0.04 * size))
    #place(top + left, dx: 0.17 * size, dy: 0.425 * size,
      rect(width: 0.66 * size, height: 0.15 * size, fill: black))
  ]))
]

// Difficulty icons, one per level of the default scale (same drawn-icon
// convention as the markers above). The level-to-icon mapping is fully
// configurable via difficulty-scale.

// Level 1 (introductory): seedling
#let difficulty-seedling-icon(size: 0.75em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #place(top + left, dx: 0.46 * size, dy: 0.40 * size,
    rect(width: 0.10 * size, height: 0.55 * size, fill: fill))
  #place(top + left, polygon(fill: fill,
    (0.51 * size, 0.52 * size),
    (0.10 * size, 0.44 * size),
    (0.24 * size, 0.10 * size),
  ))
  #place(top + left, polygon(fill: fill,
    (0.51 * size, 0.52 * size),
    (0.92 * size, 0.44 * size),
    (0.78 * size, 0.10 * size),
  ))
]

// Level 2 (standard): pencil
#let difficulty-pencil-icon(size: 0.75em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #place(top + left, rotate(45deg, origin: center, box(width: size, height: size)[
    #place(top + left, dx: 0.40 * size, dy: 0.02 * size,
      rect(width: 0.20 * size, height: 0.62 * size, fill: fill, radius: (top: 0.05 * size)))
    #place(top + left, polygon(fill: fill,
      (0.40 * size, 0.70 * size),
      (0.60 * size, 0.70 * size),
      (0.50 * size, 0.96 * size),
    ))
  ]))
]

// Level 3 (exam-type): target
#let difficulty-target-icon(size: 0.75em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #place(center + horizon, circle(radius: 0.42 * size, stroke: 0.09 * size + fill))
  #place(center + horizon, circle(radius: 0.14 * size, fill: fill))
]

// Level 4 (advanced): mountain
#let difficulty-mountain-icon(size: 0.75em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #place(top + left, polygon(fill: fill,
    (0.00 * size, 0.90 * size),
    (0.36 * size, 0.16 * size),
    (0.60 * size, 0.62 * size),
    (0.50 * size, 0.90 * size),
  ))
  #place(top + left, polygon(fill: fill,
    (0.34 * size, 0.90 * size),
    (0.66 * size, 0.34 * size),
    (1.00 * size, 0.90 * size),
  ))
]

// Level 5 (expert): star
#let difficulty-star-icon(size: 0.72em, fill: black) = optional-star-icon(size: size, fill: fill)

// Arrow icons for the clickable exercise <-> correction links
#let solution-link-icon(size: 0.7em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #place(top + left, dx: 0pt, dy: 0.40 * size,
    rect(width: 0.55 * size, height: 0.20 * size, fill: fill))
  #place(top + left, polygon(fill: fill,
    (0.50 * size, 0.14 * size),
    (1.00 * size, 0.50 * size),
    (0.50 * size, 0.86 * size),
  ))
]

#let solution-backlink-icon(size: 0.7em, fill: black) = box(width: size, height: size, inset: 0pt)[
  #place(top + left, polygon(fill: fill,
    (0.50 * size, 0.14 * size),
    (0.00 * size, 0.50 * size),
    (0.50 * size, 0.86 * size),
  ))
  #place(top + left, dx: 0.45 * size, dy: 0.40 * size,
    rect(width: 0.55 * size, height: 0.20 * size, fill: fill))
]

// Built-in 5-level difficulty scale: keys are strings ("1".."5"); each entry
// provides the badge color ("color" mode) and a tinted icon ("symbols" mode).
#let default-difficulty-scale = (
  "1": (color: rgb("#2e7d32"), symbol: difficulty-seedling-icon(fill: rgb("#2e7d32"))),
  "2": (color: rgb("#c62828"), symbol: difficulty-pencil-icon(fill: rgb("#c62828"))),
  "3": (color: rgb("#1565c0"), symbol: difficulty-target-icon(fill: rgb("#1565c0"))),
  "4": (color: rgb("#6a1b9a"), symbol: difficulty-mountain-icon(fill: rgb("#6a1b9a"))),
  "5": (color: rgb("#212121"), symbol: difficulty-star-icon(fill: rgb("#212121"))),
)

// Global exercise counter
#let exo-counter = counter("exo-counter")

// Global display counter: never reset, used to build document-unique label
// names for the exercise <-> correction links (exo-counter restarts per
// section, so its values collide across chapters)
#let exo-display-counter = counter("exo-display-counter")

// Configuration state
#let exo-config = state("exo-config", (
  // Display control
  "display": "both",              // "ex" (exercises only), "sol" (solutions/corrections only), "both"
  "corrDisplay": "solution",   // "solution", "correction", "mixed"
  "corrLoc": "after",          // "after", "pagebreak", "end-section", "end-chapter"
  "sol-loc": auto,             // location for solutions only; auto = follow corrLoc
                               // (e.g. sol-loc: "after" + corr-loc: "end-chapter")
  // Labels
  "solution-label": "Solution",
  "correction-label": "Correction",
  "exercise-label": "Exercise",
  // Counter behavior
  "counter-reset": "section",    // "section", "chapter", "global"
  "number-prefix": none,         // none, or "heading" to prefix exercise numbers with the
                                 // current level-1 heading number (e.g. "3.5")
  "number-separator": ".",       // Separator between chapter prefix and exercise number
  "number-prefix-depth": 1,      // With number-prefix "heading": how many heading levels
                                 // make up the prefix (2 = "3.2" for section 2 of chapter 3)
  // Exercise titles
  "title-separator": [ -- ],     // Between "Exercise 1" and the title
  "title-format": auto,          // auto, or function (title) => content
  "points-label": "pts",         // Unit after the points ("pts", "points")
  "points-position": "below",    // "below" (under the badge or label), "right" (right end
                                 // of the header line) or "badge" (next to the badge,
                                 // without widening the label column)
  "points-format": auto,         // auto, "score" ("…… / 4 pts", left blank for the mark),
                                 // or function (points, label) => content
  "title-in-solutions": false,   // Repeat the title on solution/correction boxes
  // Header spacing (full-width styles and badge-position "above"; auto = style default)
  "underline-gap": auto,         // Header lower edge -> rule centre; auto follows header-rule-gap
  "underline-below": auto,       // Rule centre -> body upper edge; auto follows header-body-gap
  "header-rule-gap": auto,       // underline style: space between the label and the rule
  "header-body-gap": auto,       // Space between the header (label/rule) and the statement
  // Display options
  "show-metadata": false,
  "show-id": false,              // Show exercise UID below the badge
  "show-competencies": false,    // Show competency tags below exercise
  "display-mode": "exercise",    // "exercise" (default exo-box) or "exam" (g-exam question)
  // Visual styling
  "badge-style": "box",          // "box", "circled", "filled-circle", "pill", "tag", "margin", "border-accent", "underline", "rounded-box", "header-card"
  "badge-position": "margin",    // Where the badge sits relative to the statement:
                                 // "margin" (own left column, the text is indented for the
                                 // whole height of the exercise) or "above" (badge alone on a
                                 // header line, the text runs the full width underneath —
                                 // saves a lot of width in narrow columns and with enumerations)
  "badge-color": black,          // Color for exercise badges
  "solution-color": rgb("#4a7c59"),    // Color for solution badges (green)
  "correction-color": rgb("#4a7c59"),  // Color for correction badges (green)
  "label-font-size": 12pt,       // Font size for badge label text
  "margin-position": auto,       // Position of content margin from left (auto = computed from label size)
  "label-extra": 1cm,            // Extra space for labels to extend into left margin
  "badge-scale": 1.0,            // Multiplies the built-in badge paddings (and the diameter of
                                 // the circle styles): 0.6 for discreet badges, 1.5 for big ones.
                                 // The label text keeps its own size (label-font-size)
  "badge-pad-x": auto,           // Explicit horizontal padding inside the badge (overrides badge-scale)
  "badge-pad-y": auto,           // Explicit vertical padding; the badge height is
                                 // label-font-size + 2 * badge-pad-y (overrides badge-scale)
  "badge-radius": auto,          // Explicit corner radius (auto = the style's own, scaled)
  "margin-label-width": 3.35cm,  // Width of the side-label column of badge-style "margin"
  "margin-label-gutter": 0.55cm, // Gap between that column and the statement
  "margin-fold-below": auto,     // Below this measure the "margin" style folds its side label
                                 // onto a header line so the statement keeps the full width
                                 // (auto = 3 * margin-label-width + gutter; 0pt = never fold).
                                 // badge-position "above" folds it whatever the width
  "page-break": "none",          // "none", "before", "after", "around" - page break behavior for exercises
  // Draft mode
  "draft-mode": false,                            // Show placeholders for empty corrections/solutions
  "correction-placeholder": [_To be completed_],  // Placeholder when correction is empty (draft mode)
  "solution-placeholder": [_To be completed_],    // Placeholder when solution is empty (draft mode)
  // Spacing parameters
  "exercise-above": 0.8em,    // Space above exercise boxes
  "exercise-below": 0.8em,    // Space below exercise boxes
  "solution-above": 0.8em,    // Space above solution boxes
  "solution-below": 0.8em,    // Space below solution boxes
  "correction-above": 0.8em,  // Space above correction boxes
  "correction-below": 0.8em,  // Space below correction boxes
  "advanced-symbol": "*",     // Symbol shown before label for advanced exercises (none to disable)
  "optional-symbol": optional-star-icon(), // Symbol shown before label for optional exercises (none to disable)
  "corr-given-symbol": corr-given-icon(),  // Symbol shown before label when the correction will be handed out (none to disable)
  // Difficulty encoding
  "difficulty-display": "color",  // How the difficulty: level shows on exercises:
                                  // "color" (badge takes the level color),
                                  // "stars" (N small stars before the label, numeric levels),
                                  // "symbols" (one icon per level), "none"
  "difficulty-scale": auto,       // auto = built-in 5-level scale; or dict key -> (color: .., symbol: ..)
  "difficulty-position": "below", // Where stars/symbols go: "below" the badge (keeps the
                                  // badge compact) or "badge" (inline, before the label)
  // Solution presentation
  "solution-style": auto,         // auto = badge box; "inline" = epigraph-like short rule +
                                  // content right under the statement (only for sol-loc "after")
  "inline-rule-length": 3cm,      // Length of the rule above inline solutions
  "inline-label": auto,           // Small margin label next to inline solutions:
                                  // auto = solution-label, none to hide, or custom content
  // Deferred correction section (corr-loc "end-section" / "end-chapter")
  "corr-columns": 1,              // Number of columns the collected corrections are set in
  "corr-columns-gutter": 4%,      // Gutter between those columns
  "corr-columns-rule": none,      // Stroke for a vertical separator between them (e.g. 0.5pt + gray)
  "corr-columns-badge-position": auto, // Badge position inside the correction columns:
                                  // auto = "above" when corr-columns > 1 (badges cost no column
                                  // width), or "margin" / "above" to force one
  // Exercise <-> correction links (for deferred corrections)
  "link-solutions": false,        // Clickable icon on the exercise jumping to its deferred
                                  // solution/correction, and a back-link on the correction
  "link-icon": solution-link-icon(),         // Icon next to the exercise badge (none to hide)
  "backlink-icon": solution-backlink-icon(), // Icon next to the correction badge (none to hide)
  "link-style": "icon",           // "icon" (arrow next to the badge) or "page"
                                  // ("Solution p. 30" textbook-style reference at the
                                  // top right of the statement)
  "page-ref-format": auto,        // auto, or function (label, page) => content
  "page-ref-color": auto,         // Color of the page reference; auto = exercise badge color
  // QR codes
  "show-qr": true,            // Master toggle for per-exercise QR codes
  "qr-size": 1.5cm,           // Target QR code size (shrinks to fit the label margin if needed)
  "qr-min-size": 1cm,         // Never shrink below this (a smaller QR is hard to scan);
                              // if the label margin is narrower, the QR extends into the page margin
  "qr-color": black,          // QR module color
  "qr-caption": none,         // Optional small caption below every QR code (e.g. [Corrigé])
  "qr-position": "auto",      // "auto" (per badge style: label margin or wrapped),
                              // "wrap" (always wrap the exercise content around the QR) or
                              // "tasks" (overlay the QR; a taskize #tasks body flows around it)
  // Exercise groups (exo-group)
  "group-style": "rule",      // "rule" (bold title over a thin grey rule), "letter" ("A. Title")
                              // or "range" (title, and the exercises it covers on the right)
  "group-numbering": "A.",    // Numbering pattern of the "letter" style
  "group-reset": false,       // true: exercise numbers restart at 1 in each group
  "group-outlined": false,    // true: groups appear in the table of contents
  "group-above": 1.4em,       // Space above a group title
  "group-below": 0.7em,       // Space between a group title and its first exercise
  "group-range": auto,        // "range" style: (first, last, count) => content;
                              // auto = "exercices 1 à 4" / "exercises 1–4" by text language
))

// Registry of all exercises (for filtering)
#let exo-registry = state("exo-registry", ())

// Exercises pending solution display (for end-section/end-chapter modes)
#let exo-pending-solutions = state("exo-pending-solutions", ())

// ID counter for auto-generation
#let exo-id-counter = counter("exo-id-counter")

// Exam configuration state (for exam display mode)
#let exam-config = state("exam-config", (
  "show-solutions": false,  // Whether to show solutions in exam
  "solution-label": "Solution",
  // Solution box styling
  "solution-fill": rgb("#e8f5e9"),
  "solution-stroke": 0.8pt + rgb("#4a7c59"),
  "solution-radius": 3pt,
  "solution-inset": 8pt,
  "solution-label-color": rgb("#2e5a3a"),
  // Question styling (for custom question wrappers)
  "question-spacing": 1em,
))

// Custom solution box for exams (fully customizable)
// Defined early so it's available in exo-show/exo-select when in exam mode
#let exam-solution-box(body) = context {
  let exam-cfg = exam-config.get()
  if exam-cfg.show-solutions {
    block(
      width: 100%,
      inset: exam-cfg.solution-inset,
      fill: exam-cfg.solution-fill,
      stroke: exam-cfg.solution-stroke,
      radius: exam-cfg.solution-radius,
      [
        #text(weight: "bold", fill: exam-cfg.solution-label-color)[#exam-cfg.solution-label:]
        #v(4pt)
        #body
      ]
    )
  }
}

// =============================================================================
// Configuration Function
// =============================================================================

#let exo-setup(
  // Display control
  display: none,           // "ex", "sol", "both"
  corr-display: none,    // "solution", "correction", "mixed"
  corr-loc: none,        // "after", "pagebreak", "end-section", "end-chapter"
  sol-loc: none,         // same values as corr-loc, or auto (= follow corr-loc); solutions only
  // Labels
  solution-label: none,
  correction-label: none,
  exercise-label: none,
  // Counter behavior
  counter-reset: none,
  number-prefix: auto,     // auto = keep current; none, or "heading" for chapter-prefixed numbers
  number-separator: none,  // Separator between chapter prefix and number (default ".")
  number-prefix-depth: none, // Heading levels in a "heading" prefix (default 1)
  // Exercise titles
  title-separator: auto,   // Between "Exercise 1" and the title (auto = keep current)
  title-format: none,      // auto or function (title) => content
  points-label: none,      // Unit after the points ("pts", "points")
  points-position: none,   // "below", "right" or "badge"
  points-format: none,     // auto, "score" or function (points, label) => content
  title-in-solutions: none, // Repeat the title on solution/correction boxes
  // Header spacing
  underline-gap: none,     // Header lower edge -> rule centre (auto = legacy option/default)
  underline-below: none,   // Rule centre -> body upper edge (auto = legacy option/default)
  header-rule-gap: none,   // underline style: label -> rule (auto = style default)
  header-body-gap: none,   // header -> statement (auto = style default)
  // Display options
  show-metadata: none,
  show-id: none,
  show-competencies: none,
  display-mode: none,  // "exercise" or "exam"
  // Visual styling
  badge-style: none,   // "box", "circled", "filled-circle", "pill", "tag", "margin", "border-accent", "underline", "rounded-box", "header-card"
  badge-position: none, // "margin" (badge in its own left column) or "above"
                        // (badge on a header line, statement full width below)
  badge-color: none,   // Color for exercise badges
  solution-color: none,   // Color for solution badges
  correction-color: none, // Color for correction badges
  label-font-size: none,
  badge-scale: none,   // Multiplies the built-in badge paddings (1.0 = default size)
  badge-pad-x: none,   // Explicit badge padding, overriding badge-scale
  badge-pad-y: none,   // (auto puts the shape's own value back)
  badge-radius: none,  // Explicit badge corner radius (auto = the style's own)
  margin-label-width: none,   // Side-label column of badge-style "margin"
  margin-label-gutter: none,
  margin-fold-below: none,    // Fold that side label onto a header line below this
                              // measure (auto = computed; 0pt = never fold)
  margin-position: none,
  label-extra: none,
  page-break: none,    // "none", "before", "after", "around"
  // Draft mode
  draft-mode: none,
  correction-placeholder: none,
  solution-placeholder: none,
  // Spacing parameters
  exercise-above: none,
  exercise-below: none,
  solution-above: none,
  solution-below: none,
  correction-above: none,
  correction-below: none,
  advanced-symbol: none,  // Symbol for advanced exercises (use "*", "†", emoji, etc.)
  optional-symbol: none,  // Symbol for optional exercises (use [★], [⛰], etc.)
  corr-given-symbol: none,  // Symbol for exercises whose correction is handed out
  // Difficulty encoding
  difficulty-display: none,  // "color", "stars", "symbols", "none"
  difficulty-scale: none,    // auto (built-in scale) or dict key -> (color: .., symbol: ..)
  difficulty-position: none, // "below" (under the badge) or "badge" (inline)
  // Solution presentation
  solution-style: none,      // auto (badge box) or "inline" (epigraph-like rule)
  inline-rule-length: none,  // Length of the rule above inline solutions
  inline-label: auto,        // Small margin label for inline solutions (none to hide)
  // Deferred correction section
  corr-columns: none,            // Number of columns for the collected corrections
  corr-columns-gutter: none,
  corr-columns-rule: auto,       // Vertical separator between them, e.g. 0.5pt + gray
                                 // (none removes a separator set earlier)
  corr-columns-badge-position: auto,  // auto = "above" as soon as there are 2+ columns
  // Exercise <-> correction links
  link-solutions: none,      // true/false
  link-icon: auto,           // Icon on the exercise (auto = keep current, none to hide)
  backlink-icon: auto,       // Icon on the correction (auto = keep current, none to hide)
  link-style: none,          // "icon" or "page" ("Solution p. 30" reference)
  page-ref-format: none,     // auto or function (label, page) => content
  page-ref-color: none,      // Color of the page reference (auto = badge color)
  // QR codes
  show-qr: none,          // Master toggle for per-exercise QR codes
  qr-size: none,          // Target QR code size
  qr-min-size: none,      // Minimum QR code size (may overflow narrow label margins)
  qr-color: none,         // QR module color
  qr-caption: auto,       // Small caption below every QR code (none to remove)
  qr-position: none,      // "auto" (per badge style), "wrap" (always wrap content)
  // Exercise groups (exo-group)
  group-style: none,      // "rule", "letter" or "range"
  group-numbering: none,  // Pattern of the "letter" style (default "A.")
  group-reset: none,      // true: exercise numbers restart in each group
  group-outlined: none,   // true: groups appear in the table of contents
  group-above: none,      // Space above a group title
  group-below: none,      // Space below a group title
  group-range: none,      // "range" style: (first, last, count) => content, or auto
                          // or "tasks" (overlay; taskize #tasks bodies flow around the QR)
) = {
  exo-config.update(cfg => {
    let new = cfg
    if display != none { new.display = display }
    if corr-display != none { new.corrDisplay = corr-display }
    if corr-loc != none { new.corrLoc = corr-loc }
    if sol-loc != none { new.sol-loc = sol-loc }
    if solution-label != none { new.solution-label = solution-label }
    if correction-label != none { new.correction-label = correction-label }
    if exercise-label != none { new.exercise-label = exercise-label }
    if counter-reset != none { new.counter-reset = counter-reset }
    if number-prefix != auto { new.number-prefix = number-prefix }
    if number-separator != none { new.number-separator = number-separator }
    if number-prefix-depth != none { new.number-prefix-depth = number-prefix-depth }
    if title-separator != auto { new.title-separator = title-separator }
    if title-format != none { new.title-format = title-format }
    if points-label != none { new.points-label = points-label }
    if points-position != none {
      assert(
        points-position in ("below", "right", "badge"),
        message: "points-position must be \"below\", \"right\" or \"badge\"",
      )
      new.points-position = points-position
    }
    if points-format != none { new.points-format = points-format }
    if title-in-solutions != none { new.title-in-solutions = title-in-solutions }
    if underline-gap != none { new.underline-gap = underline-gap }
    if underline-below != none { new.underline-below = underline-below }
    if header-rule-gap != none { new.header-rule-gap = header-rule-gap }
    if header-body-gap != none { new.header-body-gap = header-body-gap }
    if show-metadata != none { new.show-metadata = show-metadata }
    if show-id != none { new.show-id = show-id }
    if show-competencies != none { new.show-competencies = show-competencies }
    if display-mode != none { new.display-mode = display-mode }
    if badge-style != none { new.badge-style = badge-style }
    if badge-position != none { new.badge-position = badge-position }
    if badge-color != none { new.badge-color = badge-color }
    if solution-color != none { new.solution-color = solution-color }
    if correction-color != none { new.correction-color = correction-color }
    if label-font-size != none { new.label-font-size = label-font-size }
    if badge-scale != none { new.badge-scale = badge-scale }
    if badge-pad-x != none { new.badge-pad-x = badge-pad-x }
    if badge-pad-y != none { new.badge-pad-y = badge-pad-y }
    if badge-radius != none { new.badge-radius = badge-radius }
    if margin-label-width != none { new.margin-label-width = margin-label-width }
    if margin-label-gutter != none { new.margin-label-gutter = margin-label-gutter }
    if margin-fold-below != none { new.margin-fold-below = margin-fold-below }
    if margin-position != none { new.margin-position = margin-position }
    if label-extra != none { new.label-extra = label-extra }
    if page-break != none { new.page-break = page-break }
    if draft-mode != none { new.draft-mode = draft-mode }
    if correction-placeholder != none { new.correction-placeholder = correction-placeholder }
    if solution-placeholder != none { new.solution-placeholder = solution-placeholder }
    // Spacing parameters
    if exercise-above != none { new.exercise-above = exercise-above }
    if exercise-below != none { new.exercise-below = exercise-below }
    if solution-above != none { new.solution-above = solution-above }
    if solution-below != none { new.solution-below = solution-below }
    if correction-above != none { new.correction-above = correction-above }
    if correction-below != none { new.correction-below = correction-below }
    if advanced-symbol != none { new.advanced-symbol = advanced-symbol }
    if optional-symbol != none { new.optional-symbol = optional-symbol }
    if corr-given-symbol != none { new.corr-given-symbol = corr-given-symbol }
    if difficulty-display != none { new.difficulty-display = difficulty-display }
    if difficulty-scale != none { new.difficulty-scale = difficulty-scale }
    if difficulty-position != none { new.difficulty-position = difficulty-position }
    if solution-style != none { new.solution-style = solution-style }
    if inline-rule-length != none { new.inline-rule-length = inline-rule-length }
    if inline-label != auto { new.inline-label = inline-label }
    if corr-columns != none { new.corr-columns = corr-columns }
    if corr-columns-gutter != none { new.corr-columns-gutter = corr-columns-gutter }
    if corr-columns-rule != auto { new.corr-columns-rule = corr-columns-rule }
    if corr-columns-badge-position != auto { new.corr-columns-badge-position = corr-columns-badge-position }
    if link-solutions != none { new.link-solutions = link-solutions }
    if link-icon != auto { new.link-icon = link-icon }
    if backlink-icon != auto { new.backlink-icon = backlink-icon }
    if link-style != none { new.link-style = link-style }
    if page-ref-format != none { new.page-ref-format = page-ref-format }
    if page-ref-color != none { new.page-ref-color = page-ref-color }
    if show-qr != none { new.show-qr = show-qr }
    if qr-size != none { new.qr-size = qr-size }
    if qr-min-size != none { new.qr-min-size = qr-min-size }
    if qr-color != none { new.qr-color = qr-color }
    if qr-caption != auto { new.qr-caption = qr-caption }
    if qr-position != none { new.qr-position = qr-position }
    if group-style != none {
      assert(group-style in ("rule", "letter", "range"),
        message: "exo-setup: group-style must be \"rule\", \"letter\" or \"range\", got " + repr(group-style))
      new.group-style = group-style
    }
    if group-numbering != none { new.group-numbering = group-numbering }
    if group-reset != none { new.group-reset = group-reset }
    if group-outlined != none { new.group-outlined = group-outlined }
    if group-above != none { new.group-above = group-above }
    if group-below != none { new.group-below = group-below }
    if group-range != none { new.group-range = group-range }
    new
  })
  // A literal prefix starts a new series ("Série 3" -> 3.1, 3.2, ...): the
  // numbering restarts with it
  if type(number-prefix) in (int, content) or (type(number-prefix) == str and number-prefix not in ("heading", "chapter", "section")) {
    exo-counter.update(0)
    counter("exo-group-counter").update(0)  // group letters restart too
  }
}

// =============================================================================
// Counter Reset Hooks
// =============================================================================

// Group letters (exo-group, "letter" style) restart wherever exercise
// numbers do. The counter is named here: exo-group-counter is defined later.
#let _exo-group-reset() = counter("exo-group-counter").update(0)

#let exo-reset-counter() = {
  exo-counter.update(0)
  _exo-group-reset()
}

#let exo-section-start() = {
  context {
    let cfg = exo-config.get()
    if cfg.counter-reset == "section" {
      exo-counter.update(0)
      _exo-group-reset()
    }
  }
}

#let exo-chapter-start() = {
  context {
    let cfg = exo-config.get()
    if cfg.counter-reset == "chapter" or cfg.counter-reset == "section" {
      exo-counter.update(0)
      _exo-group-reset()
    }
  }
  exo-pending-solutions.update(())
}

// =============================================================================
// Advanced Exercise Label Helper
// =============================================================================

// Build exercise label with optional advanced symbol prefix
#let get-exercise-label(cfg, metadata) = {
  let label = cfg.exercise-label
  if cfg.advanced-symbol != none {
    let is-advanced = metadata.at("advanced", default: false)
    if is-advanced {
      [#cfg.advanced-symbol~#label]
    } else {
      label
    }
  } else {
    label
  }
}

// =============================================================================
// Difficulty Helpers
// =============================================================================

// Resolve the difficulty scale entry (color/symbol dict) for an exercise
#let get-difficulty-entry(cfg, metadata) = {
  let diff = metadata.at("difficulty", default: none)
  if diff == none { return none }
  let scale = cfg.at("difficulty-scale", default: auto)
  if scale == auto { scale = default-difficulty-scale }
  scale.at(str(diff), default: none)
}

// Badge color for an exercise: the difficulty color in "color" mode,
// otherwise auto (= use the configured badge-color)
#let get-exercise-badge-color(cfg, metadata) = {
  if cfg.at("difficulty-display", default: "color") == "color" {
    let entry = get-difficulty-entry(cfg, metadata)
    if entry != none and entry.at("color", default: none) != none {
      return entry.color
    }
  }
  auto
}

// Difficulty marker for "stars"/"symbols" display modes (none otherwise)
#let get-difficulty-marker(cfg, metadata) = {
  let mode = cfg.at("difficulty-display", default: "color")
  if mode != "stars" and mode != "symbols" { return none }
  let diff = metadata.at("difficulty", default: none)
  if diff == none { return none }
  let entry = get-difficulty-entry(cfg, metadata)
  let color = if entry != none { entry.at("color", default: black) } else { black }
  if mode == "stars" {
    // One small star per level; requires a numeric difficulty
    if str(diff).match(regex("^[0-9]+$")) == none { return none }
    let n = calc.min(int(str(diff)), 5)
    if n < 1 { return none }
    box(stack(dir: ltr, spacing: 0.06em,
      ..range(n).map(_ => optional-star-icon(size: 0.52em, fill: color))))
  } else if entry != none {
    entry.at("symbol", default: none)
  }
}

// Difficulty marker rendered below the badge (difficulty-position: "below",
// the default: keeps the badge compact instead of widening the label margin)
#let get-difficulty-badge-sub(cfg, metadata) = {
  if cfg.at("difficulty-position", default: "below") == "below" {
    get-difficulty-marker(cfg, metadata)
  }
}

#let get-exercise-marker(cfg, metadata, extra: none) = {
  let markers = ()
  if cfg.at("difficulty-position", default: "below") == "badge" {
    let diff-marker = get-difficulty-marker(cfg, metadata)
    if diff-marker != none {
      markers.push(diff-marker)
    }
  }
  if cfg.optional-symbol != none and metadata.at("optional", default: false) {
    markers.push(cfg.optional-symbol)
  }
  if cfg.at("corr-given-symbol", default: none) != none and metadata.at("corr-given", default: false) {
    markers.push(cfg.at("corr-given-symbol"))
  }
  if extra != none {
    markers.push(extra)
  }
  if markers.len() > 0 { markers.join(h(2.5pt)) }
}

// =============================================================================
// Number Formatting
// =============================================================================

// beautitled interop, without importing it: its state and counters are looked
// up by name. With `enable-parts`, `=` is a part and `==` a chapter.
// Must be called inside context.
#let _beautitled-parts() = {
  // A state's initial value is the one given where it is read, and
  // beautitled's update closures then run on it: it must be a dictionary they
  // can assign keys into (they only ever assign, never read)
  let c = state("beautitled-config", (enable-parts: false)).get()
  type(c) == dictionary and c.at("enable-parts", default: false) == true
}

// (chapter, section) numbers: beautitled's own counters once it has numbered a
// chapter (they stay right with parts enabled, where counter(heading) starts
// with the part), counter(heading) otherwise. Must be called inside context.
#let _chapter-section() = {
  let chap = counter("beautitled-chapter").get().first()
  if chap > 0 {
    (chap, counter("beautitled-section").get().first())
  } else {
    let h = counter(heading).get()
    (h.at(0, default: 0), h.at(1, default: 0))
  }
}

// Displayed exercise number, optionally prefixed by a chapter number.
// number-prefix may be "heading" (current heading number, number-prefix-depth
// levels deep), a counter (e.g. beautitled's chapter-counter, which bypasses
// counter(heading)), a function () => value evaluated in context, or a literal
// value (int, string or content: a series number such as 3).
// Must be called inside context.
#let format-exo-number(cfg, num) = {
  let prefix = cfg.at("number-prefix", default: none)
  if prefix == none { return [#num] }
  let chap = if prefix == "chapter" {
    _chapter-section().first()
  } else if prefix == "section" {
    // "chapter.section"; before the first section of a chapter, the chapter alone
    let (c, s) = _chapter-section()
    if s == 0 { c } else if c == 0 { s } else { str(c) + "." + str(s) }
  } else if prefix == "heading" {
    let depth = cfg.at("number-prefix-depth", default: 1)
    let levels = counter(heading).get()
    if depth <= 1 {
      levels.first()
    } else {
      // Pad missing levels with 0 so "3.0.5" never silently becomes "3.5"
      let parts = range(depth).map(i => levels.at(i, default: 0))
      if parts.all(p => p == 0) { 0 } else { parts.map(str).join(".") }
    }
  } else if type(prefix) == function {
    prefix()
  } else if type(prefix) == counter {
    // Custom heading packages often keep their own
    prefix.get().first()
  } else {
    prefix
  }
  let show-prefix = if chap == none { false } else if type(chap) == int { chap > 0 } else { true }
  if show-prefix {
    [#chap#cfg.at("number-separator", default: ".")#num]
  } else {
    [#num]
  }
}

// =============================================================================
// References to displayed exercises
// =============================================================================

// Record the number actually passed to the badge, rather than reconstructing
// it from bank order. The zero-size marker lives in the number on the header,
// so its page follows page/column breaks and is never measured by wrap-it.
// Shared labels are queried as a collection; links use each marker's location.
#let _exo-reference-data(id, number, cfg, topic, group: none) = {
  let part = none
  let part-label = none
  if _beautitled-parts() {
    let num = counter("beautitled-part").get().first()
    if num > 0 {
      let part-cfg = state("beautitled-config", (enable-parts: false)).get()
      let pattern = part-cfg.at("part-numbering", default: auto)
      part = numbering(if pattern == auto { "I" } else { pattern }, num)
      part-label = part-cfg.at("part-prefix", default: "Part")
    }
  }
  (
    id: id,
    number: number,
    supplement: cfg.exercise-label,
    group: group,
    topic: topic,
    part: part,
    part-label: part-label,
  )
}

#let _exo-reference-marker(info) = [#metadata(info) <_exb-reference>]

// Cite a rendered exercise, forwards or backwards, within the compiled
// document. An optional label on exo/exo-show/exo-select/exo-filter selects that display
// call; occurrence selects among repeated displays (1-based, document order).
// Missing/hidden exercises produce an unlinked ?? placeholder.
#let exo-cite(
  id,
  pos-label: none,
  topic: none,
  occurrence: 1,
  show-page: true,
  show-part: false,
  prefix: auto,
  page-prefix: "p. ",
  part-prefix: auto,
  ..targets,
) = context {
  assert(targets.named().len() == 0 and targets.pos().len() <= 1,
    message: "exo-cite accepts at most one display label after the id")
  let pos-label = if targets.pos().len() > 0 {
    assert(pos-label == none, message: "exo-cite display label was supplied twice")
    targets.pos().first()
  } else { pos-label }
  assert(type(occurrence) == int and occurrence > 0,
    message: "exo-cite occurrence must be a positive integer")
  assert(pos-label == none or type(pos-label) == label,
    message: "exo-cite pos-label must be a label or none")
  let hits = query(<_exb-reference>).filter(it => it.value.id == id)
  if topic != none {
    hits = hits.filter(it => it.value.topic == topic)
  }
  if pos-label != none {
    let groups = query(pos-label)
    if groups.len() == 1 {
      // A label on the call attaches to its sequence, before the initial step.
      let group = exo-display-counter.at(groups.first().location()).first() + 1
      hits = hits.filter(it => it.value.group == group)
    } else {
      hits = ()
    }
  }
  let hit = hits.at(occurrence - 1, default: none)
  let found = hit != none
  let info = if found { hit.value } else { (
    number: [??], supplement: exo-config.get().exercise-label,
    part: none, part-label: none,
  ) }
  let supplement = if prefix == auto { info.supplement } else { prefix }
  let body = if supplement in (none, []) { info.number } else { [#supplement~#info.number] }
  let details = ()
  if show-page {
    let page-text = if found {
      let loc = hit.location()
      let pattern = loc.page-numbering()
      let pattern = if pattern == none { "1" } else { pattern }
      if sys.version >= version(0, 15, 0) {
        counter(page).display(pattern, at: loc)
      } else {
        numbering(pattern, ..counter(page).at(loc))
      }
    } else { [??] }
    details.push([#page-prefix#page-text])
  }
  if show-part and info.part != none {
    let supplement = if part-prefix == auto { info.part-label } else { part-prefix }
    details.push(if supplement in (none, []) { info.part } else { [#supplement~#info.part] })
  }
  if details.len() > 0 { body += [ (#details.join([, ]))] }
  if found { link(hit.location(), body) } else { body }
}

// =============================================================================
// Visual Styling
// =============================================================================

// Calculate the maximum badge width for consistent margins
#let calc-badge-width(label, number, font-size) = {
  let badge = box(
    stroke: 0.8pt,
    inset: (x: 4pt, y: 3pt),
    text(weight: "bold", size: font-size)[#label #number],
  )
  measure(badge).width
}

// =============================================================================
// QR Codes
// =============================================================================

// Build the QR code shown next to an exercise.
// `qr` is a URL string (rendered with tiaoma) or arbitrary content (used as-is).
// `max-width` caps the width so the QR shrinks to fit narrow label margins
// instead of overflowing them.
#let make-exo-qr(qr, cfg, max-width: none) = {
  if qr == none or not cfg.at("show-qr", default: true) { return none }
  let size = cfg.at("qr-size", default: 1.5cm)
  let min-size = cfg.at("qr-min-size", default: 1cm)
  if max-width != none and size > max-width {
    // Shrink to fit the label margin, but never below min-size: a smaller QR
    // is hard to scan, so past that point it extends into the page margin
    size = calc.max(max-width, calc.min(min-size, size))
  }
  if size <= 0pt { return none }
  let code = if type(qr) == str {
    _tiaoma-qrcode(qr, width: size, options: (fg-color: cfg.at("qr-color", default: black)))
  } else {
    box(width: size, qr)
  }
  let caption = cfg.at("qr-caption", default: none)
  box({
    code
    if caption != none {
      v(2pt, weak: true)
      align(center, box(width: size, text(size: 6.5pt, fill: luma(100), hyphenate: false, caption)))
    }
  })
}

// =============================================================================
// Badge Styles
// =============================================================================

// Badge geometry ------------------------------------------------------------
// Every built-in badge shape declares its own paddings and corner radius; the
// document scales them with `badge-scale` or replaces them outright with
// `badge-pad-x` / `badge-pad-y` / `badge-radius`. The label text is *not*
// touched here: its size stays `label-font-size`, so a smaller scale gives a
// tighter badge around the same number, not smaller digits.
#let badge-metrics(cfg) = (
  scale: cfg.at("badge-scale", default: 1.0),
  pad-x: cfg.at("badge-pad-x", default: auto),
  pad-y: cfg.at("badge-pad-y", default: auto),
  radius: cfg.at("badge-radius", default: auto),
)

// Resolve one shape's defaults against those settings.
#let badge-geom(metrics, pad-x: 4pt, pad-y: 4pt, radius: 0pt) = {
  let scale = metrics.at("scale", default: 1.0)
  let px = metrics.at("pad-x", default: auto)
  let py = metrics.at("pad-y", default: auto)
  let r = metrics.at("radius", default: auto)
  (
    x: if px == auto { pad-x * scale } else { px },
    y: if py == auto { pad-y * scale } else { py },
    radius: if r == auto { radius * scale } else { r },
  )
}

// Style: box (default) - Rectangle with stroke
#let badge-box(label, number, font-size, color, is-solution, label-marker: none, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: 4pt, pad-y: 4pt, radius: 0pt)
  let fill-color = if is-solution { color.lighten(85%) } else { white }
  let label-text = text(weight: "bold", size: font-size, fill: color)[#label~#number]
  let label-content = if label-marker == none {
    label-text
  } else {
    grid(
      // auto width: the marker cell may hold several icons (e.g. ★ + ⊙)
      columns: (auto, auto),
      column-gutter: 3pt,
      align: (center + horizon, left + horizon),
      box(height: 0.75em, align(center + horizon, label-marker)),
      label-text,
    )
  }
  box(
    height: font-size + 2 * g.y,
    stroke: 0.8pt + color,
    fill: fill-color,
    radius: g.radius,
    inset: (x: g.x, y: 0pt),
  )[
    #align(horizon)[#label-content]
  ]
}

// Style: circled - Number in a circle (no label)
#let badge-circled(label, number, font-size, color, is-solution, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: font-size / 2, pad-y: font-size / 2)
  let size = font-size + 2 * g.y
  box(
    width: size,
    height: size,
    stroke: 1.2pt + color,
    radius: 50%,
    align(center + horizon)[
      #text(weight: "bold", size: font-size, fill: color)[#number]
    ]
  )
}

// Style: filled-circle - Number in a filled circle
#let badge-filled-circle(label, number, font-size, color, is-solution, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: font-size / 2, pad-y: font-size / 2)
  let size = font-size + 2 * g.y
  box(
    width: size,
    height: size,
    fill: color,
    radius: 50%,
    align(center + horizon)[
      #text(weight: "bold", size: font-size, fill: white)[#number]
    ]
  )
}

// Style: pill - Rounded pill shape
#let badge-pill(label, number, font-size, color, is-solution, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: 10pt, pad-y: 4pt, radius: 12pt)
  let stroke-color = 0.8pt + color
  let fill-color = if is-solution { color.lighten(85%) } else { rgb("#f3f4f6") }
  box(
    stroke: stroke-color,
    fill: fill-color,
    radius: g.radius,
    inset: (x: g.x, y: g.y),
  )[#text(weight: "medium", size: font-size, fill: color)[#label~#number]]
}

// Style: tag - Arrow-shaped tag
#let badge-tag(label, number, font-size, color, is-solution, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: 8pt, pad-y: 5pt, radius: 3pt)
  let arrow-width = 8pt * metrics.at("scale", default: 1.0)
  let tag-height = font-size + 2 * g.y
  let fill-color = color
  stack(dir: ltr, spacing: 0pt,
    box(
      height: tag-height,
      fill: fill-color,
      radius: (left: g.radius, right: 0pt),
      inset: (x: g.x, y: 0pt),
    )[
      #align(horizon)[
        #text(weight: "bold", size: font-size, fill: white)[#label~#number]
      ]
    ],
    box(
      width: arrow-width,
      height: tag-height,
    )[
      #polygon(
        fill: fill-color,
        (0pt, 0pt),
        (arrow-width, tag-height / 2),
        (0pt, tag-height),
      )
    ]
  )
}

// Style: rect - Number in a compact outlined rectangle (no label)
#let badge-rect(label, number, font-size, color, is-solution, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: 6pt, pad-y: 4pt, radius: 0pt)
  let fill-color = if is-solution { color.lighten(85%) } else { white }
  box(
    height: font-size + 2 * g.y,
    stroke: 0.8pt + color,
    fill: fill-color,
    radius: g.radius,
    inset: (x: g.x, y: 0pt),
    align(horizon, text(weight: "bold", size: font-size, fill: color)[#number]),
  )
}

// Style: filled-rect - Number in a compact filled rectangle
#let badge-filled-rect(label, number, font-size, color, is-solution, metrics: (:)) = {
  let g = badge-geom(metrics, pad-x: 6pt, pad-y: 4pt, radius: 2pt)
  box(
    height: font-size + 2 * g.y,
    fill: color,
    radius: g.radius,
    inset: (x: g.x, y: 0pt),
    align(horizon, text(weight: "bold", size: font-size, fill: white)[#number]),
  )
}

// Attach marker icons (optional star, difficulty, link arrow...) to the left
// of any badge shape
#let badge-with-marker(badge, marker) = {
  if marker == none { return badge }
  box(grid(
    columns: (auto, auto),
    column-gutter: 3pt,
    align: (center + horizon, center + horizon),
    box(height: 0.75em, align(center + horizon, marker)),
    badge,
  ))
}

// Get badge based on style name (for badge-based styles only).
// `style` may also be a function (label, number, font-size, color,
// is-solution) => content for fully custom badges.
#let get-badge(style, label, number, font-size, color, is-solution, label-marker: none, metrics: (:)) = {
  if type(style) == function {
    // Custom badge functions keep the documented 5-argument contract: the
    // geometry settings are the built-in shapes' business, not theirs
    badge-with-marker(style(label, number, font-size, color, is-solution), label-marker)
  } else if style == "circled" {
    badge-with-marker(badge-circled(label, number, font-size, color, is-solution, metrics: metrics), label-marker)
  } else if style == "filled-circle" {
    badge-with-marker(badge-filled-circle(label, number, font-size, color, is-solution, metrics: metrics), label-marker)
  } else if style == "rect" {
    badge-with-marker(badge-rect(label, number, font-size, color, is-solution, metrics: metrics), label-marker)
  } else if style == "filled-rect" {
    badge-with-marker(badge-filled-rect(label, number, font-size, color, is-solution, metrics: metrics), label-marker)
  } else if style == "pill" {
    badge-with-marker(badge-pill(label, number, font-size, color, is-solution, metrics: metrics), label-marker)
  } else if style == "tag" {
    badge-with-marker(badge-tag(label, number, font-size, color, is-solution, metrics: metrics), label-marker)
  } else {
    // Default: box
    badge-box(label, number, font-size, color, is-solution, label-marker: label-marker, metrics: metrics)
  }
}

// Compute default margin based on badge style and longest label with 3-digit
// number. The badge is measured as it will actually be drawn (same shape, same
// `badge-scale` / padding settings), so a rescaled badge moves the margin with it.
#let calc-default-margin(font-size: 12pt, style: "box", labels: auto, metrics: (:)) = {
  let labels = if labels == auto {
    ("Exercise", "Solution", "Correction", "Exercice", "Corrigé")
  } else {
    labels
  }

  let max-width = 0pt
  for label in labels {
    let width = measure(get-badge(style, label, 100, font-size, black, false, metrics: metrics)).width
    if width > max-width { max-width = width }
  }
  max-width + 16pt
}

// Check if style is a "full-width" style (wraps content instead of badge+content grid)
// =============================================================================
// Page corner (exo-corner)
// =============================================================================

// Zone taken by the last exo-corner: (page:, left:, bottom:), in absolute
// page coordinates, the gap included. A page-level QR code or logo placed at
// the top right of a sheet, above or next to the first exercise.
#let _exo-corner-zone = state("exo-corner-zone", none)

// Place `body` at the right edge of the current column, at the current
// position in the flow, without taking any room in it. Exercise headers
// (rules, title lines, boxes) that start beside it stop short of it, and
// exercise statements flow around it, until the flow is past its bottom
// edge. `gap` is the blank kept around it (left and below).
#let exo-corner(body, gap: 8pt) = place(right, box(context {
  let pos = here().position()
  let size = measure(body)
  body
  _exo-corner-zone.update((
    page: pos.page,
    left: pos.x - gap,
    bottom: pos.y + size.height + gap,
  ))
}))

// Room the corner zone takes at `pos` in a region of width `width`, as
// (width:, height:) measured from `pos`; none when the zone is elsewhere.
#let _corner-reserve(zone, pos, width) = {
  if zone == none or pos.page != zone.page or pos.y >= zone.bottom { return none }
  let right = pos.x + width
  // A corner beside the region takes part of its width, never all of it.
  // Positions are not known yet on the first layout pass (everything sits at
  // the page origin), which reads as a corner across the whole width: taking
  // it at face value sends the following passes off course.
  if right <= zone.left or right - zone.left >= width { return none }
  (width: right - zone.left, height: zone.bottom - pos.y)
}

// Lay `body` out at the full width, or short of the corner zone when it
// starts beside it (an exercise header line, a rule, a sheet title block).
#let exo-corner-fit(body) = context {
  let zone = _exo-corner-zone.get()
  // no exo-corner before this point: nothing to avoid. Reading the position
  // anyway costs a layout pass per header and makes long documents miss the
  // convergence limit.
  if zone == none { return body }
  // read here rather than inside `layout`: a context created only once the
  // zone is known would learn its own position one layout pass later
  let pos = here().position()
  // the same structure whether the zone applies or not: what follows must
  // not move from one layout pass to the next for that reason alone
  layout(available => {
    let r = _corner-reserve(zone, pos, available.width)
    block(width: if r == none { available.width } else { available.width - r.width }, body)
  })
}

// Push what follows below the corner zone when it starts beside it: a framed
// exercise cannot draw its frame around the zone. `above` is the spacing the
// frame itself carries: below the zone it gets the block's default spacing
// instead, as when the frame sat in a wrapper block.
#let _corner-clear(above: auto) = context {
  let zone = _exo-corner-zone.get()
  if zone == none { return }
  let pos = here().position()
  if pos.page != zone.page or pos.y >= zone.bottom { return }
  layout(available => {
    let r = _corner-reserve(zone, pos, available.width)
    if r != none {
      v(r.height)
      // a block's spacing falls back to the paragraph spacing
      let default = if block.above == auto { par.spacing } else { block.above }
      if above != auto and type(default) in (length, relative) and type(above) in (length, relative) {
        v(default - above)
      }
    }
  })
}

#let is-fullwidth-style(style) = {
  type(style) == str and style in ("margin", "border-accent", "underline", "rounded-box", "header-card")
}

// =============================================================================
// Full-Width Styles (wrap entire content)
// =============================================================================

// Keep a badge header line with what follows it: at a column or page break the
// header must never stay behind on its own. `block(sticky: true)` does exactly
// that from Typst 0.13 on; on older compilers it silently degrades to a plain
// block rather than raising the package's minimum compiler version.
#let sticky-block(above: 0pt, below: 0pt, body, ..args) = {
  if sys.version >= version(0, 13, 0) {
    block(above: above, below: below, sticky: true, body, ..args)
  } else {
    block(above: above, below: below, body, ..args)
  }
}

// Spacing arguments of an exercise's outer block: `auto` leaves the block's
// own default (and the document's set rules) in place.
#let _spacing-args(above, below) = {
  let args = (:)
  if above != auto { args.insert("above", above) }
  if below != auto { args.insert("below", below) }
  args
}

// Style: margin - Side label with rule in the margin.
// For the solution variant the QR (if any) is already wrapped into the body.
//
// The side label costs `label-width` on every line of the statement, which a
// two-column measure cannot afford: below `fold-below` (and whenever the
// document asks for badge-position "above") the label folds onto a header line
// under the rule instead, and the statement keeps the full width. `fold` is
// none for the automatic decision, or true/false to force it.
#let style-margin(
  label, number, body, font-size, color, is-solution,
  qr: none,
  sub: none,    // Line right under the side label (e.g. the points)
  aside: none,  // Right end of the label line once folded, of the statement's
                // first line otherwise (e.g. the points)
  label-width: 3.35cm,
  gutter: 0.55cm,
  fold-below: auto,
  fold: none,
  above: auto,  // Spacing of the exercise as a whole
  below: auto,
) = {
  if is-solution {
    block(
      .._spacing-args(above, below),
      width: 100%,
      inset: (x: 8pt, y: 6pt),
      stroke: 0.55pt + color,
      radius: 2pt,
      breakable: true,
    )[
      #text(size: font-size, weight: "bold", fill: color)[#label~#number]
      #v(0.4em)
      #text(size: 9pt)[#body]
    ]
  } else {
    let side-label = text(size: font-size, weight: "bold", fill: color)[#label~#number:]
    let folded-label = if aside == none { side-label } else { [#side-label#h(6pt)#aside] }
    let folded = {
      // Header line: the rule runs the whole measure, the label sits under it
      // on the right, the statement keeps the full width below
      sticky-block(width: 100%, breakable: false, exo-corner-fit({
        line(length: 100%, stroke: 0.45pt + color)
        v(-0.2em)
        align(right, folded-label)
        if sub != none { block(above: 0.15em, width: 100%, align(right, sub)) }
        if qr != none { v(0.45em); align(right, qr) }
      }))
      block(above: 0.35em, width: 100%, body)
    }
    let sided = grid(
      columns: (label-width, 1fr),
      column-gutter: gutter,
      align: top,
      // Each column opens with a rule that must not stay behind on its own at
      // a break: it would hold a preceding sticky group title back with it.
      [
        #block(sticky: true, line(length: 100%, stroke: 0.45pt + color))
        #v(-0.2em)
        #align(right)[#side-label]
        #if sub != none { block(above: 0.15em, width: 100%, align(right, sub)) }
        #if qr != none {
          v(0.45em)
          align(right, qr)
        }
      ],
      [
        #block(sticky: true, line(length: 0pt, stroke: 0.45pt + white))
        #v(-0.2em)
        // In a block of its own, the statement starts at the same height as the
        // side label whatever it opens with: a block with its own `above` (a
        // taskize #tasks call, a list, an equation) would otherwise replace the
        // paragraph spacing the label is set with and climb above it.
        #block(width: 100%, if aside == none { body } else {
          exo-corner-fit(grid(columns: (1fr, auto), column-gutter: 8pt, body, aside))
        })
      ],
    )
    // Automatic: fold as soon as the statement column would be narrower than
    // twice the label column
    let threshold = if fold-below == auto { 3 * label-width + gutter } else { fold-below }
    // Always through `layout`, whose spacing follows the block set rules: it
    // takes the exercise spacing, which is reset to the document's inside.
    context {
      let (outer-above, outer-below) = (block.above, block.below)
      set block(.._spacing-args(above, below))
      layout(size => {
        set block(above: outer-above, below: outer-below)
        if fold == true or (fold == none and size.width < threshold) { folded } else { sided }
      })
    }
  }
}

// =============================================================================
// Exercise Groups
// =============================================================================

#let exo-group-counter = counter("exo-group-counter")

// Supplement that tells a group's table-of-contents heading apart from the
// document's own headings (both carry the <_btl-internal> label).
#let _exo-group-supplement = [Exercise group]

// Default text of the "range" style, in the text language.
#let _exo-group-range-text(first, last, count) = context {
  let fr = text.lang == "fr"
  if count == 1 {
    if fr [exercice #first] else [exercise #first]
  } else if count == 2 {
    if fr [exercices #first et #last] else [exercises #first and #last]
  } else {
    if fr [exercices #first à #last] else [exercises #first–#last]
  }
}

/// Title of a group of exercises ("Résoudre une équation du premier degré"),
/// placed before the exercises it gathers. Three looks (exo-setup group-style):
/// "rule", a bold title over a thin grey rule; "letter", "A. Title"; "range",
/// the title with the exercises it covers on the right. The title always stays
/// with its first exercise across a page break.
///
/// Exercise numbers continue from group to group unless group-reset: true.
/// Groups stay out of the table of contents unless group-outlined: true; they
/// are then listed one level below the heading they follow.
#let exo-group(title) = {
  exo-group-counter.step()
  context {
    if exo-config.get().at("group-reset", default: false) { exo-counter.update(0) }
  }
  context {
    let cfg = exo-config.get()
    let n = exo-group-counter.get().first()
    let style = cfg.at("group-style", default: "rule")
    let me = here()
    let label-text = if style == "letter" {
      [#numbering(cfg.at("group-numbering", default: "A."), n)#h(0.6em)#title]
    } else { title }

    // Table of contents: a hidden heading. The <_btl-internal> label keeps
    // beautitled-init from turning it into a section and exo-auto-chapter from
    // treating it as a section boundary. Being unnumbered, it does not step
    // counter(heading), so heading-based exercise numbers are not shifted.
    let outline-anchor = if cfg.at("group-outlined", default: false) {
      let before = query(selector(heading).before(me)).filter(h => h.supplement != _exo-group-supplement)
      let level = if before.len() > 0 { before.last().level + 1 } else { 1 }
      place(hide[#heading(level: level, outlined: true, bookmarked: true, numbering: none,
        supplement: _exo-group-supplement, label-text) <_btl-internal>])
    }

    // "range": the exercises between this group and the next group or heading.
    let range = if style == "range" {
      let ends = query(selector(<_exb-group>).or(heading).after(me)).filter(e =>
        not (e.func() == heading and e.supplement == _exo-group-supplement)
        and not (e.func() == metadata and e.value.n == n))
      let sel = selector(<_exb-reference>).after(me)
      if ends.len() > 0 { sel = sel.before(ends.first().location(), inclusive: false) }
      let hits = query(sel)
      if hits.len() > 0 {
        let fmt = cfg.at("group-range", default: auto)
        let fmt = if fmt == auto { _exo-group-range-text } else { fmt }
        fmt(hits.first().value.number, hits.last().value.number, hits.len())
      }
    }

    let heading-text = text(weight: "bold", label-text)
    sticky-block(
      above: cfg.at("group-above", default: 1.4em),
      below: cfg.at("group-below", default: 0.7em),
      width: 100%,
      stroke: if style == "rule" { (bottom: 0.5pt + luma(160)) } else { none },
      inset: if style == "rule" { (bottom: 0.3em) } else { 0pt },
      {
        // Move the TOC and PDF bookmark anchor with the sticky title.
        outline-anchor
        if range != none {
          grid(columns: (1fr, auto), column-gutter: 1em, align: (left + bottom, right + bottom),
            heading-text, text(size: 0.9em, fill: luma(90), range))
        } else { heading-text }
      },
    )
    [#metadata((kind: "exb-group", n: n)) <_exb-group>]
  }
}


// Header line followed by the body at an exact distance (header-body-gap):
// both sit in blocks of their own so the paragraph spacing does not add up
// with the requested gap
#let _header-then-body(header, body, gap) = {
  sticky-block(width: 100%, breakable: false, exo-corner-fit(header))
  block(above: gap, below: 0pt, width: 100%, breakable: true, body)
}

// Style: border-accent - Left vertical bar with inline header
#let style-border-accent(label, number, body, font-size, color, is-solution, gaps: (:), above: auto, below: auto) = {
  let bar-color = color
  let header = text(weight: "bold", size: font-size, fill: bar-color)[#label~#number]
  let body-gap = gaps.at("body", default: auto)
  block(
    .._spacing-args(above, below),
    stroke: (left: 3pt + bar-color),
    inset: (left: 12pt, y: 8pt),
    width: 100%,
  )[
    #if body-gap == auto [
      #context {
        set text(size: calc.max(font-size, text.size))
        context sticky-block(below: par.spacing.to-absolute(), exo-corner-fit(header))
      }
      #v(0.3em)
      #body
    ] else {
      _header-then-body(header, body, body-gap)
    }
  ]
}

// Style: underline - Bold header with underline
#let style-underline(label, number, body, font-size, color, is-solution, gaps: (:), above: auto, below: auto) = context {
  let line-color = color
  let rule-gap = gaps.at("rule", default: auto)
  let body-gap = gaps.at("body", default: auto)
  let header = text(weight: "bold", size: font-size + 1pt, fill: line-color)[#label~#number]
  let rule = line(length: 100%, stroke: 0.8pt + line-color)
  // Legacy default par.spacing was resolved in the header's font size, then
  // v(-0.3em) in the surrounding size. Freeze that geometry independently of
  // the document's paragraph spacing. The horizontal rule has zero flow height
  // (its 0.8pt stroke extends 0.4pt on each side of its centre).
  let rule-gap = if rule-gap == auto { 1.2 * calc.max(font-size + 1pt, text.size) - 0.3em } else { rule-gap }
  let body-gap = if body-gap == auto { 1.7em } else { body-gap }
  block(.._spacing-args(above, below), width: 100%, {
    sticky-block(width: 100%, breakable: false, exo-corner-fit({
      block(spacing: 0pt, width: 100%, header)
      block(above: rule-gap, below: 0pt, width: 100%, rule)
    }))
    block(above: body-gap, below: 0pt, width: 100%, breakable: true, body)
  })
}

// Style: rounded-box - Clean rounded border around entire exercise
#let style-rounded-box(label, number, body, font-size, color, is-solution, gaps: (:), above: auto, below: auto) = {
  let border-color = color
  let header = text(weight: "bold", size: font-size, fill: border-color)[#label~#number]
  let body-gap = gaps.at("body", default: auto)
  block(
    .._spacing-args(above, below),
    width: 100%,
    stroke: 1.2pt + border-color,
    radius: 10pt,
    inset: 12pt,
  )[
    #if body-gap == auto [
      #context {
        set text(size: calc.max(font-size, text.size))
        context sticky-block(below: par.spacing.to-absolute(), exo-corner-fit(header))
      }
      #v(2pt)
      #body
    ] else {
      _header-then-body(header, body, body-gap)
    }
  ]
}

// Style: header-card - Rounded box with colored header strip
#let style-header-card(label, number, body, font-size, color, is-solution, gaps: (:), above: auto, below: auto) = {
  let body-gap = gaps.at("body", default: auto)
  let header-color = color
  block(
    .._spacing-args(above, below),
    width: 100%,
    stroke: 1pt + header-color,
    radius: 8pt,
    clip: true,
  )[
    #sticky-block(
      width: 100%,
      breakable: false,
      below: auto,
      fill: header-color,
      inset: (x: 12pt, y: 6pt),
    )[
      #text(weight: "bold", size: font-size, fill: white)[#label~#number]
    ]
    #block(
      width: 100%,
      inset: (x: 12pt, top: if body-gap == auto { 8pt } else { body-gap }, bottom: 12pt),
      above: 0pt,
    )[#body]
  ]
}

// Wrap exercise content around a QR code at the top right.
// columns (1fr, auto) keep the QR flush right even when the content is short.
#let qr-wrap-body(qr, body) = _wrap-content(
  box(inset: (left: 10pt, bottom: 6pt), qr),
  body,
  align: top + right,
  column-gutter: 0pt,
  columns: (1fr, auto),
)

// Shared state key read by taskize (>= 0.2.8): a top-right zone that the next
// #tasks call flows around (first rows narrowed, rest full width). This is the
// only coupling between the two packages — the state key, not an import.
#let _taskize-wrap-zone = state("taskize-wrap-zone", none)

// qr-position: "tasks" — overlay the QR at the top right (zero flow height)
// and publish the zone for the body's #tasks block. wrap-it can only flow
// plain text around the QR; a taskize grid is one opaque block to it, so the
// whole grid used to land below a reserved QR-height row. Here taskize itself
// splits its rows around the zone instead. Bodies without a #tasks block do
// not avoid the overlay — "tasks" is opt-in for taskize-based content.
// True when a body holds no block-level content at all, i.e. no #tasks call:
// then the whole of it has to keep clear of the overlay.
#let _is-all-inline(body) = {
  if type(body) != content { return true }
  let f = repr(body.func())
  if f == "styled" { return _is-all-inline(body.child) }
  if f == "sequence" { return body.children.all(_is-all-inline) }
  f in (
    "text", "space", "smartquote", "linebreak", "h", "parbreak",
    "strong", "emph", "sub", "super", "underline", "overline", "strike",
    "highlight", "link", "ref", "equation",
  )
}

// True when the first block of a body is a #tasks call, i.e. content that
// flows around a published wrap zone by itself. taskize's tasks() — and a
// wrapper defined as `= context {...}` around it — arrives as a contextual
// element; anything else (figure, table, list) would run under the zone.
#let _starts-with-flowing-block(body) = {
  if type(body) != content { return false }
  let f = repr(body.func())
  if f == "styled" { return _starts-with-flowing-block(body.child) }
  if f == "sequence" {
    for child in body.children {
      let g = repr(child.func())
      // spacing and zero-size elements (state updates, metadata, labels)
      if g in ("space", "parbreak", "linebreak", "h", "v", "metadata", "state-update", "counter-update", "place") { continue }
      if g == "text" and child.text.trim() == "" { continue }
      return _starts-with-flowing-block(child)
    }
    return false
  }
  f == "context"
}

// Split a body into its first block (after any leading spacing) and what
// follows it, for the corner zone: the first block goes beside the zone.
#let _split-first-block(body) = {
  if type(body) != content { return (none, body) }
  let f = repr(body.func())
  if f == "styled" {
    let (h, t) = _split-first-block(body.child)
    let g = body.func()
    return (
      if h != none { g(h, body.styles) },
      if t != none { g(t, body.styles) },
    )
  }
  if f != "sequence" { return (body, none) }
  let skip = ("space", "parbreak", "linebreak", "h", "v", "metadata", "state-update", "counter-update", "place")
  let children = body.children
  let i = 0
  while i < children.len() {
    let c = children.at(i)
    let g = repr(c.func())
    if g in skip or (g == "text" and c.text.trim() == "") { i += 1 } else { break }
  }
  if i == children.len() { return (none, body) }
  let (h, t) = _split-first-block(children.at(i))
  let after = children.slice(i + 1)
  (
    (children.slice(0, i) + (h,)).filter(c => c != none).join(),
    ((t,) + after).filter(c => c != none).join(),
  )
}

// Split a body into the run of inline content that opens it and the rest.
// An exercise usually reads "instruction sentence, then #tasks": the sentence
// is inline and ends at the paragraph break, the tasks block follows.
#let _split-leading-text(body) = {
  if type(body) != content { return (none, body) }
  // A body carrying `set` rules arrives wrapped in a styled node; split what
  // is inside and put the styles back on both halves.
  if repr(body.func()) == "styled" {
    let (h, t) = _split-leading-text(body.child)
    if h == none { return (none, body) }
    let f = body.func()
    return (f(h, body.styles), f(t, body.styles))
  }
  if repr(body.func()) != "sequence" {
    return (none, body)
  }
  let inline-funcs = (
    "text", "space", "smartquote", "linebreak", "h",
    "strong", "emph", "sub", "super", "underline", "overline", "strike",
    "highlight", "link", "ref", "styled",
  )
  let head = ()
  let rest = ()
  let in-head = true
  for child in body.children {
    if not in-head { rest.push(child); continue }
    let f = repr(child.func())
    if f == "parbreak" { in-head = false; continue }
    let inline = f in inline-funcs or (f == "equation" and not child.at("block", default: true))
    if inline { head.push(child) } else { in-head = false; rest.push(child) }
  }
  let has-ink = head.any(c => {
    let f = repr(c.func())
    if f in ("space", "h") { false } else if f == "text" { c.text.trim() != "" } else { true }
  })
  if not has-ink or rest.len() == 0 { return (none, body) }
  (head.join(), rest.join())
}

// A body flows around a zone at its top right: the zone is (width:, height:),
// measured from the top of the body, and nothing is drawn there by this
// function (the caller places whatever occupies it).
//
// Text placed before a #tasks call is not part of the grid taskize lays out,
// so it would run straight under the zone. It is therefore set at a reduced
// width for as long as the zone lasts, and only the height the zone still
// occupies below it is published as the wrap zone. In a wide single column
// the sentence is one line and the tasks grid gets nearly the whole zone; in
// a narrow column it takes two or three lines and the zone shrinks
// accordingly.
//
// Only a #tasks call knows how to flow around the published zone. Any other
// block (figure, table, list) opening the body, or opening what follows its
// leading text, is moved down below the zone rather than drawn under it.
#let _flow-around(zone, body) = {
  let (lead, rest) = _split-leading-text(body)
  // A body that is all text (no tasks call) is entirely "lead": it has to keep
  // clear of the zone on its own.
  let (lead, rest) = if lead == none and rest != none and _is-all-inline(body) {
    (body, none)
  } else {
    (lead, rest)
  }

  // What follows the leading text, with `height` of the zone still to clear
  let flow-rest(rest, height) = {
    if rest == none or height <= 0pt { rest } else if _starts-with-flowing-block(rest) {
      _taskize-wrap-zone.update((width: zone.width, height: height))
      rest
      _taskize-wrap-zone.update(none)
    } else {
      block(above: 0pt, below: 0pt, height: height, width: 100%)
      rest
    }
  }

  if lead == none {
    flow-rest(body, zone.height)
  } else {
    layout(available => {
      let narrow-width = available.width - zone.width
      let lead-height = measure(block(width: narrow-width, lead)).height
      if lead-height >= zone.height {
        // The text runs past the zone: let wrap-it flow it around an
        // invisible stand-in, so it returns to the full width once it is
        // clear of it, instead of staying narrow to the end.
        _wrap-content(
          box(width: zone.width, height: zone.height),
          lead,
          align: top + right,
          column-gutter: 0pt,
          columns: (1fr, auto),
        )
        if rest != none { rest }
      } else {
        // The text fits beside the zone; the height the zone still occupies
        // below it is left for what follows.
        block(width: narrow-width, lead)
        flow-rest(rest, zone.height - lead-height)
      }
    })
  }
}

// The corner zone, by layout alone. The opening text and the #tasks call
// that follows it sit in the left column of a grid whose right column is an
// empty cell as tall as the zone: they stay clear of it, and what comes next
// starts below it. The tasks rows keep the narrowed width to their end. A
// split around the zone (narrow rows, then full width ones) would need their
// heights, and a measured grid only settles one layout pass after the
// document it is matched against: on top of the passes the zone itself takes
// (its position), that is one pass too many for the document to converge.
// Any other block opening the body is moved down below the zone.
#let _corner-flow(zone, body) = {
  let (lead, rest) = _split-leading-text(body)
  let (lead, rest) = if lead == none and rest != none and _is-all-inline(body) {
    (body, none)
  } else {
    (lead, rest)
  }
  let (first, after) = if rest == none { (none, none) } else { _split-first-block(rest) }
  let (first, after) = if first != none and _starts-with-flowing-block(first) {
    (first, after)
  } else {
    (none, rest)
  }
  grid(
    columns: (1fr, zone.width),
    column-gutter: 0pt,
    align: top,
    {
      if lead != none { lead }
      if lead != none and first != none { parbreak() }
      if first != none { first }
    },
    box(height: zone.height),
  )
  if after != none { after }
}

// qr-position: "tasks" — the QR is an overlay of zero flow height, and the
// body flows around the zone it occupies (see _flow-around). `reserve` is the
// corner zone already taken at the top of the body: the QR goes right under
// it and the body flows around both.
#let qr-overlay-body(qr, body) = context {
  let padded = box(inset: (left: 10pt, bottom: 6pt), qr)
  let size = measure(padded)
  place(top + right, padded)
  _flow-around((width: size.width, height: size.height), body)
}

// Attach a top-right floater (QR code, page reference) to a body, honoring
// qr-position: "tasks" (taskize flows around it) vs the wrap-it default, and
// let the body flow around the corner zone when it starts beside it.
#let qr-attach-body(qr, body, cfg) = context {
  let zone = _exo-corner-zone.get()
  let plain = if qr == none { body } else if cfg.at("qr-position", default: "auto") == "tasks" {
    qr-overlay-body(qr, body)
  } else {
    qr-wrap-body(qr, body)
  }
  // the position is read only when there is a corner zone to avoid (see
  // exo-corner-fit)
  if zone == none { return plain }
  let pos = here().position()
  if pos.page != zone.page or pos.y >= zone.bottom { return plain }
  // the floater, if any, goes right under the corner zone, and the body
  // flows around both
  let padded = if qr != none { box(inset: (left: 10pt, bottom: 6pt), qr) }
  let size = if qr != none { measure(padded) }
  layout(available => {
    let r = _corner-reserve(zone, pos, available.width)
    if r == none { plain } else if qr == none { _corner-flow(r, body) } else {
      place(top + right, dy: r.height, padded)
      _corner-flow((width: calc.max(size.width, r.width), height: r.height + size.height), body)
    }
  })
}

// Get full-width style block
// For the "margin" style the QR code goes below the side label; for the other
// full-width styles the exercise content wraps around the QR at the top right.
#let get-fullwidth-style(
  style, label, number, body, font-size, color, is-solution,
  qr: none,
  margin-sub: none,
  margin-aside: none,
  margin-label-width: 3.35cm,
  margin-label-gutter: 0.55cm,
  margin-fold-below: auto,
  margin-fold: none,
  gaps: (:),  // (rule: header-rule-gap, body: header-body-gap)
  above: auto,  // Spacing of the exercise as a whole
  below: auto,
) = {
  if style == "margin" {
    style-margin(
      label, number, body, font-size, color, is-solution,
      above: above,
      below: below,
      qr: qr,
      sub: margin-sub,
      aside: margin-aside,
      label-width: margin-label-width,
      gutter: margin-label-gutter,
      fold-below: margin-fold-below,
      fold: margin-fold,
    )
  } else if qr != none {
    get-fullwidth-style(style, label, number, qr-wrap-body(qr, body), font-size, color, is-solution,
      gaps: gaps, above: above, below: below)
  } else if style == "border-accent" {
    style-border-accent(label, number, body, font-size, color, is-solution, gaps: gaps, above: above, below: below)
  } else if style == "underline" {
    style-underline(label, number, body, font-size, color, is-solution, gaps: gaps, above: above, below: below)
  } else if style == "rounded-box" {
    style-rounded-box(label, number, body, font-size, color, is-solution, gaps: gaps, above: above, below: below)
  } else if style == "header-card" {
    style-header-card(label, number, body, font-size, color, is-solution, gaps: gaps, above: above, below: below)
  } else {
    // Fallback - should not happen
    body
  }
}

// Compute margin for badge layout (fits "Correction 100")
#let compute-margin(font-size: 11pt) = {
  let test-badge = box(
    stroke: 0.8pt,
    inset: (x: 4pt, y: 3pt),
    text(weight: "bold", size: font-size)[Correction 100],
  )
  measure(test-badge).width + 12pt
}

// Layout function for custom badge styles
#let exo-layout(badge, body, margin: auto) = context {
  let m = if margin == auto { compute-margin() } else { margin }
  grid(
    columns: (m, 1fr),
    column-gutter: 8pt,
    align(right + top)[#badge],
    body,
  )
}

// Resolve the effective margin position from the config (must be called
// inside context: measures the configured labels)
#let calc-margin-pos(cfg) = {
  if cfg.margin-position == auto {
    // Let the widest badge use the label-extra space in the page margin
    // instead of indenting all content by its full width
    let needed = calc-default-margin(
      font-size: cfg.label-font-size,
      style: cfg.badge-style,
      labels: (cfg.exercise-label, cfg.solution-label, cfg.correction-label),
      metrics: badge-metrics(cfg),
    )
    calc.max(needed - cfg.label-extra, 0pt)
  } else {
    cfg.margin-position
  }
}

// Competency tag styling
#let competency-tag(comp) = {
  box(
    fill: rgb("#e3f2fd"),
    stroke: 0.5pt + rgb("#1976d2"),
    radius: 3pt,
    inset: (x: 4pt, y: 2pt),
    text(size: 8pt, fill: rgb("#1565c0"))[#comp]
  )
}

#let exo-box(
  label: "Exercice",
  number: 1,
  body,
  box-type: "exercise",    // "exercise", "solution", or "correction"
  exercise-id: none,       // For UID display
  show-id: false,          // Whether to show the UID
  competencies: (),        // List of competencies
  show-competencies: false, // Whether to show competencies
  points: none,            // Points for exam mode
  points-label: auto,      // Label for points (auto = points-label of the configuration)
  label-marker: none,      // Optional marker displayed before the badge label
  badge-sub: none,         // Optional marker displayed right below the badge (e.g., difficulty)
  margin-content: none,    // Optional content below the badge (e.g., QR code, remarks)
  qr: none,                // QR code: URL string (rendered with tiaoma) or content
  badge-color: auto,       // Override the badge color (e.g., difficulty color); auto = config
  header-right: none,      // Content pinned to the right of the badge line (badge-position:
                           // "above" only — the page reference, which would otherwise have to
                           // be wrapped into the statement itself)
  badge-position: auto,    // Override the configured badge position for this box only
                           // (auto = follow the configuration). Passed as an argument rather
                           // than set through exo-setup so that a caller which already read
                           // the config — the deferred correction section — does not write
                           // back into it, which would close a cycle in the introspection graph
  title: none,             // Optional exercise title ("Exercise 1 – Pythagorean theorem")
  ref-data: none,          // Captured by display callers before any body measurement
) = context {
  let cfg = exo-config.get()
  let number = if box-type == "exercise" and exercise-id != none {
    let info = if ref-data != none { ref-data } else {
      _exo-reference-data(exercise-id, number, cfg, none)
    }
    [#_exo-reference-marker(info)#number]
  } else { number }

  // Title: inline in the header of the full-width styles (after
  // title-separator, in the header's own weight), or as a bold line next to
  // the badge for the badge styles
  let title-fmt = cfg.at("title-format", default: auto)
  let title-inline = if title != none {
    if title-fmt == auto { title } else { title-fmt(title) }
  }
  let title-strong = if title != none {
    if title-fmt == auto { strong(title) } else { title-fmt(title) }
  }

  // Points: under the badge or label ("below"), at the right end of the header
  // line ("right") or next to the badge ("badge")
  let points-content = if points != none {
    let unit = if points-label == auto { cfg.at("points-label", default: "pts") } else { points-label }
    let fmt = cfg.at("points-format", default: auto)
    if fmt == "score" {
      // Blank for the mark, then the scale: "…… / 4 pts"
      text(style: "italic", weight: "regular")[#box(width: 2.2em, repeat[.])~/~#points~#unit]
    } else if fmt == auto and is-fullwidth-style(cfg.badge-style) {
      // Full-width headers: same colour and size as the header text, so the
      // points stay readable on a filled strip (header-card)
      text(style: "italic", weight: "regular")[(#points #unit)]
    } else if fmt == auto {
      text(size: 9pt, fill: rgb("#555"), style: "italic")[(#points #unit)]
    } else { fmt(points, unit) }
  }
  let points-position = cfg.at("points-position", default: "below")
  let points-right = points-content != none and points-position == "right"
  let points-next = points-content != none and points-position == "badge"
  let points-below = points-content != none and not (points-right or points-next)
  let header-body-gap = cfg.at("header-body-gap", default: auto)

  // Determine the color based on box type
  let actual-color = if box-type == "solution" {
    cfg.solution-color
  } else if box-type == "correction" {
    cfg.correction-color
  } else if badge-color != auto {
    badge-color
  } else {
    cfg.badge-color
  }

  // Is this a solution or correction (for styling purposes)?
  let is-solution = box-type == "solution" or box-type == "correction"

  // Determine spacing based on box type
  let (space-above, space-below) = if box-type == "solution" {
    (cfg.solution-above, cfg.solution-below)
  } else if box-type == "correction" {
    (cfg.correction-above, cfg.correction-below)
  } else {
    (cfg.exercise-above, cfg.exercise-below)
  }

  // Competencies display
  let comp-block = if show-competencies and competencies.len() > 0 {
    v(4pt)
    for comp in competencies {
      competency-tag(comp)
      h(4pt)
    }
  }

  // ID display
  let id-display = if show-id and exercise-id != none {
    text(size: 7pt, fill: rgb("#666666"), style: "italic")[#exercise-id]
  }

  // Full body with competencies
  let full-body = {
    set par(first-line-indent: 0cm)
    body
    if show-competencies and competencies.len() > 0 { comp-block }
    if show-id and exercise-id != none {
      v(4pt)
      id-display
    }
  }

  let qr-pos = cfg.at("qr-position", default: "auto")

  let badge-pos = if badge-position == auto {
    cfg.at("badge-position", default: "margin")
  } else {
    badge-position
  }

  // Check if this is a full-width style
  if is-fullwidth-style(cfg.badge-style) {
    // Use full-width layout (style wraps the content)
    // Full-width styles have no label column: below-badge markers join the
    // inline ones
    let label-marker = if badge-sub == none { label-marker } else if label-marker == none {
      badge-sub
    } else {
      label-marker + h(2.5pt) + badge-sub
    }
    // Markers (optional star, difficulty icon...) prefix the header label;
    // header-card draws its label on a filled strip, so the marker sits on a
    // small white chip to stay visible
    let label = if label-marker == none { label } else {
      let marker = box(height: 0.75em, align(center + horizon, label-marker))
      if cfg.badge-style == "header-card" {
        marker = box(fill: white, radius: 2pt, inset: (x: 2.5pt, y: 1.5pt),
          box(height: 0.65em, align(center + horizon, label-marker)))
      }
      [#marker~#label]
    }
    // "margin" places the QR in its side-label column (unless qr-position
    // is "wrap", or for its label-less solution variant); the others get it
    // at full qr-size since the content area is wide
    let qr-block = none
    if cfg.badge-style == "margin" and qr-pos != "wrap" and not is-solution {
      qr-block = make-exo-qr(qr, cfg, max-width: cfg.at("margin-label-width", default: 3.35cm))
      full-body = qr-attach-body(none, full-body, cfg)
    } else {
      full-body = qr-attach-body(make-exo-qr(qr, cfg), full-body, cfg)
    }
    // "margin": the side label is too narrow to carry the points next to it,
    // "below" and "badge" both give them their own line under it (above the
    // QR code, if any); "right" goes to the end of the label line once folded,
    // to the right of the statement's first line otherwise (see style-margin)
    let margin-in-body = cfg.badge-style == "margin" and not is-solution
    let points-in-side = margin-in-body and (points-below or points-next)
    // The page reference (link-style "page") gets a right-aligned line of its
    // own above the statement: the full-width styles have no badge line to pin
    // it to, and wrapping the statement around it is what used to destabilise
    // the layout (see attach-page-ref)
    if header-right != none {
      full-body = {
        block(width: 100%, spacing: 0pt, exo-corner-fit(align(right, header-right)))
        v(2pt, weak: true)
        full-body
      }
    }
    // Title: the side label of "margin" is too narrow for it, so it opens the
    // statement there; the other styles carry it in their header line
    let number = number
    if title != none {
      if margin-in-body {
        full-body = {
          block(spacing: 0pt, below: 0.6em, title-strong)
          full-body
        }
      } else {
        if points-next { number = [#number#h(6pt)#points-content] }
        number = [#number#cfg.at("title-separator", default: [ -- ])#title-inline]
      }
    } else if points-next and not margin-in-body {
      number = [#number#h(6pt)#points-content]
    }
    // Header line of the other full-width styles: points at its right end, or
    // on a second line right under it (no gap, unlike a line of the statement)
    if points-right and not margin-in-body { number = [#number#h(1fr)#points-content] }
    if points-below and not margin-in-body { number = [#number\ #points-content] }

    // No wrapper block: on Typst 0.13 a breakable wrapper can lay out an empty
    // first fragment, which keeps a preceding sticky group title behind on its
    // own. The style's own outer element carries the exercise spacing instead,
    // so it still collapses with its neighbours as the wrapper's did.
    // A frame cannot be drawn around the corner zone: the exercise starts
    // below it
    if cfg.badge-style in ("rounded-box", "header-card") { _corner-clear(above: space-above) }
    get-fullwidth-style(
      cfg.badge-style,
      label,
      number,
      full-body,
      cfg.label-font-size,
      actual-color,
      is-solution,
      qr: qr-block,
      margin-sub: if points-in-side { points-content },
      margin-aside: if margin-in-body and points-right { points-content },
      margin-label-width: cfg.at("margin-label-width", default: 3.35cm),
      margin-label-gutter: cfg.at("margin-label-gutter", default: 0.55cm),
      margin-fold-below: cfg.at("margin-fold-below", default: auto),
      // badge-position "above" is a document-wide statement that the badge
      // must not cost column width: the side label folds with it
      margin-fold: if badge-pos == "above" { true } else { none },
      gaps: (
        rule: if cfg.at("underline-gap", default: auto) != auto {
          cfg.underline-gap
        } else { cfg.at("header-rule-gap", default: auto) },
        body: if cfg.badge-style == "underline" and cfg.at("underline-below", default: auto) != auto {
          cfg.underline-below
        } else { header-body-gap },
      ),
      above: space-above,
      below: space-below,
    )
  } else {
    // Use badge + grid layout
    let badge = get-badge(
      cfg.badge-style,
      label,
      number,
      cfg.label-font-size,
      actual-color,
      is-solution,
      label-marker: label-marker,
      metrics: badge-metrics(cfg),
    )


    // ID display below badge (for badge styles)
    let id-block = if show-id and exercise-id != none {
      linebreak()
      text(size: 7pt, fill: rgb("#666666"), style: "italic")[#exercise-id]
    }

    if badge-pos == "above" {
      // Badge alone on a header line, statement at full width underneath. The
      // left column costs its width on *every* line of the exercise, which is
      // expensive in a two-column layout and worse again once the statement
      // holds an enumeration (its own indent stacks on top). Here the badge
      // costs one line, once.
      let header-left = {
        set text(hyphenate: false)
        box[#badge]
        if badge-sub != none { h(4pt); badge-sub }
        if points-next { h(6pt); points-content }
        if title != none { h(6pt); title-strong }
        if show-id and exercise-id != none { id-block }
      }
      // The QR keeps its own line under the header unless it was asked to be
      // wrapped by the text, in which case the body already carries it
      let stacked-body = body
      let qr-block = none
      if qr-pos == "wrap" or qr-pos == "tasks" {
        stacked-body = qr-attach-body(make-exo-qr(qr, cfg), body, cfg)
      } else {
        qr-block = make-exo-qr(qr, cfg)
        stacked-body = qr-attach-body(none, body, cfg)
      }
      return block(
        above: space-above,
        below: space-below,
        width: 100%,
        breakable: true,
      )[
        #let header-right = if not points-right { header-right } else if header-right == none {
          points-content
        } else {
          [#header-right#h(8pt)#points-content]
        }
        #sticky-block(exo-corner-fit(if header-right == none {
          header-left
        } else {
          grid(
            columns: (auto, 1fr),
            column-gutter: 8pt,
            align: (left + horizon, right + horizon),
            header-left,
            header-right,
          )
        }))
        #if points-below { sticky-block(above: 2pt, points-content) }
        #if qr-block != none { sticky-block(above: 4pt, qr-block) }
        #if margin-content != none { sticky-block(above: 4pt, margin-content) }
        #block(above: if header-body-gap == auto { 4pt } else { header-body-gap }, width: 100%, breakable: true)[
          #stacked-body
          #if show-competencies and competencies.len() > 0 { comp-block }
        ]
      ]
    }

    // Margin position and label space (like environments)
    let margin-pos = calc-margin-pos(cfg)
    let label-extra = cfg.label-extra
    let gap = 6pt

    // QR code below the badge, capped to the label column width so it adapts
    // when the user reduces margin-position; with qr-position: "wrap" it goes
    // into the content column instead, wrapped by the exercise text
    let qr-block = none
    let content-body = body
    if qr-pos == "wrap" or qr-pos == "tasks" {
      content-body = qr-attach-body(make-exo-qr(qr, cfg), body, cfg)
    } else {
      qr-block = make-exo-qr(qr, cfg, max-width: margin-pos + label-extra)
      content-body = qr-attach-body(none, body, cfg)
    }

    // Never let the label column content overflow: the column is `auto`, so it
    // takes the width of whatever the label holds (badge, difficulty marker,
    // QR code), and a zero-height strut of the configured margin keeps it from
    // shrinking below the width every exercise, solution and correction lines
    // up on.
    //
    // The obvious alternative — measuring the badge here and passing an
    // explicit column width — is what this replaces: measuring the real badge
    // feeds a layout-dependent value back into the layout, and in a document
    // that both mixes badge styles and resolves page references ("Solution
    // p. 30") the two never agreed, so it never converged ("a measured element
    // did not stabilize"). The strut states the same constraint declaratively,
    // with nothing to converge on.
    let label-col-min = margin-pos + label-extra

    // Build the label column content
    let label-column = {
      set text(hyphenate: false)
      block(width: label-col-min, height: 0pt, spacing: 0pt)
      align(right)[
        #box[#badge]
        #if points-below { block(above: 2pt, points-content) }
        #if badge-sub != none {
          block(above: 3pt, badge-sub)
        }
        #if show-id and exercise-id != none { id-block }
        #if qr-block != none {
          // Block keeps the QR on its own line, close below the badge
          block(above: 4pt, qr-block)
        }
        #if margin-content != none {
          v(4pt)
          margin-content
        }
      ]
    }

    // Use grid - shifted left so labels can extend into page margin
    block(
      above: space-above,
      below: space-below,
      width: 100% + label-extra,
      breakable: true,
      inset: (left: -label-extra, right: label-extra),  // Add right margin to compensate
    )[
      #grid(
        columns: (auto, 1fr),
        column-gutter: gap,
        align: (right + top, left + top),
        // Label column - has space for label, right-aligned
        label-column,
        // Let the grid cell itself break; a redundant block can produce
        // an empty first fragment on Typst 0.13.
        [
          #set par(first-line-indent: 0cm)
          #v(3pt)  // Align with badge text
          // "badge": the points open the statement, right after the label
          // column, which keeps its width (the badge does not move)
          #if title != none {
            let title-line = if points-right {
              [#title-strong#h(1fr)#points-content]
            } else if points-next {
              [#points-content#h(6pt)#title-strong]
            } else { title-strong }
            block(spacing: 0pt, below: if header-body-gap == auto { 0.6em } else { header-body-gap }, width: 100%, exo-corner-fit(title-line))
          }
          // No title line to carry them: the points sit on the right of the
          // statement's first line, in their own column
          #if title == none and points-right {
            grid(columns: (1fr, auto), column-gutter: 8pt, content-body, points-content)
          } else if title == none and points-next {
            grid(columns: (auto, 1fr), column-gutter: 6pt, points-content, content-body)
          } else { content-body }
          #if show-competencies and competencies.len() > 0 { comp-block }
        ],
      )
    ]
  }
}

#let exo-solution-box(number: 1, body, exercise-id: none, show-id: false, qr: none, label-marker: none, badge-position: auto, title: none) = context {
  let cfg = exo-config.get()
  exo-box(
    label: cfg.solution-label,
    number: number,
    body,
    box-type: "solution",
    exercise-id: exercise-id,
    show-id: show-id,
    qr: qr,
    label-marker: label-marker,
    badge-position: badge-position,
    title: if cfg.at("title-in-solutions", default: false) { title },
  )
}

#let exo-correction-box(number: 1, body, exercise-id: none, show-id: false, qr: none, label-marker: none, badge-position: auto, title: none) = context {
  let cfg = exo-config.get()
  exo-box(
    label: cfg.correction-label,
    number: number,
    body,
    box-type: "correction",
    exercise-id: exercise-id,
    show-id: show-id,
    qr: qr,
    label-marker: label-marker,
    badge-position: badge-position,
    title: if cfg.at("title-in-solutions", default: false) { title },
  )
}

// =============================================================================
// Helper Functions for Content Display
// =============================================================================

// Check if content is empty (none or empty content block)
#let is-empty-content(content) = {
  content == none or repr(content) == "[]"
}

// Apply placeholder if content is empty (only in draft mode)
#let apply-placeholder(content, placeholder, draft-mode) = {
  if is-empty-content(content) {
    if draft-mode {
      placeholder
    } else {
      [ ]  // Empty space to maintain box/counter
    }
  } else {
    content
  }
}

// Determine what content to show based on corrDisplay mode and exercise flags
// Returns: array of (type: "solution" or "correction", content: content, qr: ...)
// - may contain 0, 1, or 2 items
#let determine-content-to-show(solution, correction, cfg, exercise-flags, qr-sol: none, qr-corr: none) = {
  let solInCorr = exercise-flags.at("solInCorr", default: false)
  let showCorr = exercise-flags.at("showCorr", default: false)
  let items = ()

  if cfg.corrDisplay == "solution" {
    // Only show solution
    if solution != none {
      let sol-content = apply-placeholder(solution, cfg.solution-placeholder, cfg.draft-mode)
      items.push((type: "solution", content: sol-content))
    }
  } else if cfg.corrDisplay == "correction" {
    // Show correction, and also solution if solInCorr is false
    if correction != none {
      let corr-content = apply-placeholder(correction, cfg.correction-placeholder, cfg.draft-mode)
      items.push((type: "correction", content: corr-content))
    }
    // If solution is NOT already in correction, also show solution
    if not solInCorr and solution != none {
      let sol-content = apply-placeholder(solution, cfg.solution-placeholder, cfg.draft-mode)
      items.push((type: "solution", content: sol-content))
    }
  } else {
    // "mixed" mode: default to solution, but use correction for exercises with showCorr: true
    if showCorr and correction != none {
      let corr-content = apply-placeholder(correction, cfg.correction-placeholder, cfg.draft-mode)
      items.push((type: "correction", content: corr-content))
      // Also show solution if not already in correction
      if not solInCorr and solution != none {
        let sol-content = apply-placeholder(solution, cfg.solution-placeholder, cfg.draft-mode)
        items.push((type: "solution", content: sol-content))
      }
    } else if solution != none {
      let sol-content = apply-placeholder(solution, cfg.solution-placeholder, cfg.draft-mode)
      items.push((type: "solution", content: sol-content))
    } else if correction != none {
      // Fallback to correction if no solution
      let corr-content = apply-placeholder(correction, cfg.correction-placeholder, cfg.draft-mode)
      items.push((type: "correction", content: corr-content))
    }
  }

  // Attach the matching QR code to each item
  items.map(item => {
    item.insert("qr", if item.type == "solution" { qr-sol } else { qr-corr })
    item
  })
}

// Invisible link target (defined at module level: inside exo() the name
// `metadata` is shadowed by the exercise metadata dict)
#let make-link-target(name) = [#metadata(none)#label(name)]

// Epigraph-style inline solution: a short rule + the content, right under
// the statement (no badge box). A small margin label (inline-label, defaults
// to the solution label) makes clear this is the solution. The layout mirrors
// the badge grid so the rule aligns with the exercise content column.
#let inline-solution-block(content, cfg) = context {
  let small-label = {
    let l = cfg.at("inline-label", default: auto)
    if l == auto {
      text(size: 8pt, fill: cfg.solution-color, style: "italic", cfg.solution-label)
    } else {
      l
    }
  }
  let body = {
    set par(first-line-indent: 0cm)
    line(length: cfg.at("inline-rule-length", default: 3cm), stroke: 0.5pt + cfg.solution-color)
    v(0.2em)
    content
  }
  if is-fullwidth-style(cfg.badge-style) {
    block(
      above: cfg.solution-above,
      below: cfg.solution-below,
      width: 100%,
      breakable: true,
    )[
      #if small-label != none [#small-label#v(0.1em)]
      #body
    ]
  } else {
    let label-extra = cfg.label-extra
    block(
      above: cfg.solution-above,
      below: cfg.solution-below,
      width: 100% + label-extra,
      breakable: true,
      inset: (left: -label-extra, right: label-extra),
    )[
      #grid(
        columns: (calc-margin-pos(cfg) + label-extra, 1fr),
        column-gutter: 6pt,
        align: (right + top, left + top),
        align(right, small-label),
        body,
      )
    ]
  }
}

// Render solution/correction items returned by determine-content-to-show.
// - loc: where these items are being placed ("after" enables the inline
//   solution style)
// - link-base: when set (and link-solutions is on), the first item receives
//   the "exb-corr-<base>" link target and every item gets a back-link icon
//   to the exercise
#let show-content-items(items, number, exercise-id, cfg, loc: none, link-base: none, title: none) = {
  let first = true
  for item in items {
    let body = item.content
    let marker = none
    if link-base != none and cfg.at("link-solutions", default: false) {
      if first {
        body = [#make-link-target("exb-corr-" + link-base)#body]
      }
      let icon = cfg.at("backlink-icon", default: none)
      if icon != none {
        marker = link(label("exb-ex-" + link-base), icon)
      }
    }
    first = false
    if item.type == "solution" {
      if loc == "after" and cfg.at("solution-style", default: auto) == "inline" {
        inline-solution-block(body, cfg)
      } else {
        exo-solution-box(
          number: number,
          body,
          exercise-id: exercise-id,
          show-id: cfg.show-id,
          qr: item.at("qr", default: none),
          label-marker: marker,
          title: title,
        )
      }
    } else {
      exo-correction-box(
        number: number,
        body,
        exercise-id: exercise-id,
        show-id: cfg.show-id,
        qr: item.at("qr", default: none),
        label-marker: marker,
        title: title,
      )
    }
  }
}

// Where an item type goes: solutions follow sol-loc (auto = corr-loc),
// corrections follow corr-loc
#let resolve-item-loc(cfg, item-type) = {
  if item-type == "solution" {
    let s = cfg.at("sol-loc", default: auto)
    if s == auto { cfg.corrLoc } else { s }
  } else {
    cfg.corrLoc
  }
}

// True if the exercise should carry a clickable link icon to its deferred
// solution/correction
#let has-deferred-items(items, cfg) = {
  items.any(item => resolve-item-loc(cfg, item.type) != "after")
}

// Textbook-style page reference ("Solution p. 30") shown at the top right of
// the statement, linking to the deferred solution/correction (link-style: "page")
//
// Must be called from inside a context block (all call sites already are). It
// deliberately does *not* open its own `context`: with badge-position "margin"
// the reference is handed to wrap-it, which measures it to reserve the wrap
// zone, and `measure` cannot resolve a nested `context` against the real
// document — it falls back to "the closest matching element", which changes
// from one layout pass to the next ("a measured element did not stabilize",
// and downstream "query for elements labelled <...> did not stabilize").
// Resolving the query in the caller's context makes the measured content plain.
#let make-page-ref(cfg, link-base, items, badge-color) = {
  let target = label("exb-corr-" + link-base)
  let deferred = items.filter(item => resolve-item-loc(cfg, item.type) != "after")
  let ref-label = if deferred.len() > 0 and deferred.first().type == "correction" {
    cfg.correction-label
  } else {
    cfg.solution-label
  }
  let found = query(target)
  let page-num = if found.len() > 0 {
    counter(page).at(found.first().location()).first()
  }
  let fmt = cfg.at("page-ref-format", default: auto)
  let render = num => if fmt == auto {
    let color = cfg.at("page-ref-color", default: auto)
    if color == auto {
      color = if badge-color != auto { badge-color } else { cfg.badge-color }
    }
    text(fill: color, size: 0.92em)[#ref-label p.~#num]
  } else {
    fmt(ref-label, num)
  }
  // The reference sits in an `auto` grid column next to the statement, so its
  // width feeds back into the layout: a page number that grows from 9 to 10
  // would narrow the text column, reflow the statement, shift the pages and
  // change the number again ("page counter did not converge"). Reserve a size
  // computed from an all-9s number of the same digit count (padded to 3), which
  // is the widest number of that width and no longer varies from one layout
  // pass to the next.
  //
  // The same holds for the reference's mere *presence*: on the first layout
  // pass the correction has not been laid out yet, so the query finds nothing.
  // Emitting no reference at all on that pass, and one on the next, changes the
  // layout underneath the very page numbers being resolved, and a document that
  // is close to a page boundary can flip between the two for ever. So the space
  // is reserved either way, and only the text inside it appears once the target
  // is known.
  let digits = if page-num == none { 3 } else { calc.max(3, str(page-num).len()) }
  let size = measure(render(int("9" * digits)))
  // Returns the size alongside the content: with badge-position "margin" the
  // caller must reserve the wrap zone with a placeholder of exactly these
  // dimensions rather than with the reference itself (see attach-page-ref).
  (
    width: size.width,
    height: size.height,
    body: if page-num == none {
      box(width: size.width, height: size.height)
    } else {
      box(width: size.width, align(right, link(target, render(page-num))))
    },
  )
}

// Route the page reference to wherever it belongs for the current layout:
// with badge-position "above" the badge line has room for it on the right;
// otherwise it has to be wrapped into the top right of the statement itself.
// `ref` is the dict returned by make-page-ref, or none when there is nothing
// to link to. Returns the (possibly rewrapped) body and the header slot for
// exo-box.
#let attach-page-ref(cfg, ref, body, badge-pos: auto) = {
  let badge-pos = if badge-pos == auto {
    cfg.at("badge-position", default: "margin")
  } else { badge-pos }
  if ref == none {
    (body: body, header-right: none)
  } else if (
    badge-pos == "above" or is-fullwidth-style(cfg.at("badge-style", default: "box"))
  ) {
    // Goes in a grid cell (or, for the full-width styles, on a line of its own
    // above the statement), which is laid out, never measured — the reference
    // itself can be used as is.
    //
    // The full-width styles used to take the wrap-it branch below instead, and
    // that is what stopped such documents from converging: wrap-it measures the
    // *content* as well as the float, the content carries the exercise's own
    // link target, and `measure` cannot resolve an introspection against the
    // real document — it falls back to the closest matching element, which
    // moved from one layout pass to the next.
    (body: body, header-right: ref.body)
  } else {
    // wrap-it measures the float to size the wrap zone, and `measure` cannot
    // resolve the link's label against the real document: it falls back to
    // "the closest matching element", which differs from one layout pass to
    // the next, so the measurement — and with it the whole document — never
    // settles. Reserve the zone with an empty box of the reference's exact
    // size instead (nothing introspective to resolve, stable by construction)
    // and draw the reference itself out of flow on top, where it is never
    // measured. The placeholder is right-aligned by qr-attach-body, so both
    // land in the same spot.
    let placeholder = box(width: ref.width, height: ref.height)
    (
      body: block(width: 100%, spacing: 0pt, {
        place(top + right, ref.body)
        qr-attach-body(placeholder, body, cfg)
      }),
      header-right: none,
    )
  }
}

// Place solution/correction items per type: immediately after the exercise,
// after a pagebreak, or deferred to the pending queue (end-section /
// end-chapter, printed by exo-print-solutions)
#let place-content-items(items, number, exercise-id, cfg, link-base: none, title: none) = {
  let after-items = ()
  let pagebreak-items = ()
  let deferred = ()
  for item in items {
    let loc = resolve-item-loc(cfg, item.type)
    if loc == "pagebreak" {
      pagebreak-items.push(item)
    } else if loc == "end-section" or loc == "end-chapter" {
      deferred.push((item: item, loc: loc))
    } else {
      after-items.push(item)
    }
  }
  show-content-items(after-items, number, exercise-id, cfg, loc: "after", title: title)
  let label-attached = false
  if pagebreak-items.len() > 0 {
    pagebreak(weak: true)
    show-content-items(pagebreak-items, number, exercise-id, cfg, link-base: link-base, title: title)
    label-attached = true
  }
  for (i, d) in deferred.enumerate() {
    // The "exb-corr" link target must be unique: attach it to the first
    // deferred item only if the pagebreak group didn't already carry it
    let attach = link-base != none and not label-attached and i == 0
    exo-pending-solutions.update(pending => {
      pending.push((
        number: number,
        content: d.item.content,
        type: d.item.type,
        id: exercise-id,
        qr: d.item.at("qr", default: none),
        loc: d.loc,
        link-base: link-base,
        attach-label: attach,
        title: title,
      ))
      pending
    })
  }
}

// =============================================================================
// Main Exercise Function
// =============================================================================

// Worked example (exo(worked: true)): the solution/correction to show. The
// usual corr-display choice first; when it yields nothing (e.g. only a
// correction while corr-display is "solution"), whatever the exercise has.
#let _worked-items(items, solution, correction, cfg, qr-sol: none, qr-corr: none) = {
  if items.len() > 0 { return items }
  if correction != none {
    ((type: "correction", content: correction, qr: qr-corr),)
  } else if solution != none {
    ((type: "solution", content: solution, qr: qr-sol),)
  } else {
    ()
  }
}

// Configuration seen by a worked example: every item is placed "after"
#let _worked-cfg(cfg) = {
  let cfg = cfg
  cfg.corrLoc = "after"
  cfg.sol-loc = "after"
  cfg
}

#let exo(
  exercise: none,
  solution: none,
  correction: none,
  id: auto,
  title: none,           // Optional title shown after "Exercise 1"
  points: none,          // Points of the exercise, shown after the number or the title
                         // (see points-position in exo-setup)
  worked: false,         // Worked example: always show the solution/correction
                         // right after the statement (even with display: "ex"
                         // or a deferred corr-loc)
  margin-content: none,  // Optional content below the badge (e.g., QR code, remarks)
  qr: none,              // QR code: URL string or content, placed per badge style
  qr-sol: none,          // QR code shown on the solution box
  qr-corr: none,         // QR code shown on the correction box
  // Exercise-level display flags
  sol-in-corr: false,      // If true, correction already contains solution (use solution in "correction" mode)
  show-corr: false,       // If true, show correction in "mixed" mode
  optional: false,         // If true, show the optional marker before the exercise label
  corr-given: false,       // If true, show the corr-given marker (correction handed out)
  // Metadata fields
  topic: none,
  level: none,
  difficulty: none,  // Difficulty level (key into difficulty-scale, e.g. 1-5)
  authors: (),  // Array of authors, e.g., ("Nathan", "Raph")
  ..extra-metadata
) = {
  // Step counters first (outside context)
  exo-counter.step()
  exo-display-counter.step()

  context {
    let cfg = exo-config.get()

    // Get number after stepping
    let num = exo-counter.get().first()

  // Generate or use provided ID
  let exercise-id = if id == auto {
    "exo-" + str(num)
  } else {
    id
  }

  // Build metadata dictionary
  let metadata = (
    topic: topic,
    level: level,
    difficulty: difficulty,
    authors: authors,
    optional: optional,
    corr-given: corr-given,
  )
  // Add extra metadata
  for (key, value) in extra-metadata.named() {
    metadata.insert(key, value)
  }

  // Build exercise flags
  let exercise-flags = (
    solInCorr: sol-in-corr,
    showCorr: show-corr,
  )

  // Displayed number (possibly chapter-prefixed) and difficulty badge color
  let disp-num = format-exo-number(cfg, num)
  let ex-badge-color = get-exercise-badge-color(cfg, metadata)

  // Create exercise record
  let exercise-record = (
    id: exercise-id,
    number: num,
    metadata: metadata,
    exercise: exercise,
    solution: solution,
    correction: correction,
    margin-content: margin-content,
    qr: qr,
    qr-sol: qr-sol,
    qr-corr: qr-corr,
    solInCorr: sol-in-corr,
    showCorr: show-corr,
    title: title,
    worked: worked,
  )

  // Register exercise
  exo-registry.update(reg => {
    reg.push(exercise-record)
    reg
  })

  // Display based on show mode
  if cfg.display == "sol" {
    // Only show solution/correction
    let items-to-show = determine-content-to-show(solution, correction, cfg, exercise-flags, qr-sol: qr-sol, qr-corr: qr-corr)
    if worked { items-to-show = _worked-items(items-to-show, solution, correction, cfg, qr-sol: qr-sol, qr-corr: qr-corr) }
    show-content-items(items-to-show, disp-num, exercise-id, cfg, title: title)
  } else if cfg.display == "ex" {
    // Only show exercise
    exo-box(
      label: get-exercise-label(cfg, metadata),
      number: disp-num,
      exercise,
      exercise-id: exercise-id,
      ref-data: _exo-reference-data(
        exercise-id, disp-num, cfg, metadata.at("topic", default: none),
        group: exo-display-counter.get().first(),
      ),
      show-id: cfg.show-id,
      label-marker: get-exercise-marker(cfg, metadata),
      badge-sub: get-difficulty-badge-sub(cfg, metadata),
      margin-content: margin-content,
      qr: qr,
      badge-color: ex-badge-color,
      title: title,
      points: points,
    )
    // Worked example: its solution shows even in the exercises-only version
    if worked {
      let items = determine-content-to-show(solution, correction, cfg, exercise-flags, qr-sol: qr-sol, qr-corr: qr-corr)
      show-content-items(
        _worked-items(items, solution, correction, cfg, qr-sol: qr-sol, qr-corr: qr-corr),
        disp-num, exercise-id, cfg, loc: "after", title: title,
      )
    }
  } else {
    // "both" mode - show exercise and solution/correction
    let items-to-show = determine-content-to-show(solution, correction, cfg, exercise-flags, qr-sol: qr-sol, qr-corr: qr-corr)
    // A worked example keeps its solution right under the statement, whatever
    // corr-loc says (nothing deferred, so no link either)
    let cfg = if worked { _worked-cfg(cfg) } else { cfg }
    if worked { items-to-show = _worked-items(items-to-show, solution, correction, cfg, qr-sol: qr-sol, qr-corr: qr-corr) }

    // Exercise <-> correction links: only when something is actually deferred
    let link-base = none
    let link-marker = none
    let header-right = none
    let exercise-body = exercise
    if cfg.at("link-solutions", default: false) and has-deferred-items(items-to-show, cfg) {
      link-base = str(exo-display-counter.get().first())
      exercise-body = [#make-link-target("exb-ex-" + link-base)#exercise-body]
      if cfg.at("link-style", default: "icon") == "page" {
        let routed = attach-page-ref(
          cfg,
          make-page-ref(cfg, link-base, items-to-show, ex-badge-color),
          exercise-body,
        )
        exercise-body = routed.body
        header-right = routed.header-right
      } else {
        let icon = cfg.at("link-icon", default: none)
        if icon != none {
          link-marker = link(label("exb-corr-" + link-base), icon)
        }
      }
    }

    // Show exercise
    exo-box(
      label: get-exercise-label(cfg, metadata),
      number: disp-num,
      exercise-body,
      exercise-id: exercise-id,
      ref-data: _exo-reference-data(
        exercise-id, disp-num, cfg, metadata.at("topic", default: none),
        group: exo-display-counter.get().first(),
      ),
      show-id: cfg.show-id,
      label-marker: get-exercise-marker(cfg, metadata, extra: link-marker),
      badge-sub: get-difficulty-badge-sub(cfg, metadata),
      margin-content: margin-content,
      qr: qr,
      badge-color: ex-badge-color,
      header-right: header-right,
      title: title,
      points: points,
    )

    // Handle solution/correction display (per-type location)
    place-content-items(items-to-show, disp-num, exercise-id, cfg, link-base: link-base, title: title)
  }
  }  // close context
}  // close function

// =============================================================================
// Multi-column layouts
// =============================================================================

// Typst's default page margin when `page.margin` (or one of its sides) is auto.
#let _default-page-margin(w, h) = 2.5 / 21 * calc.min(w, h)

// Resolve `page.margin` (auto, a length/ratio, or a dictionary) into four
// absolute lengths, so the column rules can be placed in the text area.
#let _resolve-page-margins(m, w, h) = {
  let d = _default-page-margin(w, h)
  let pick(v, base) = {
    if v == auto or v == none { d }
    else if type(v) == ratio { v * base }
    else { v }
  }
  if type(m) == dictionary {
    let rest = m.at("rest", default: auto)
    (
      left: pick(m.at("left", default: m.at("x", default: rest)), w),
      right: pick(m.at("right", default: m.at("x", default: rest)), w),
      top: pick(m.at("top", default: m.at("y", default: rest)), h),
      bottom: pick(m.at("bottom", default: m.at("y", default: rest)), h),
    )
  } else {
    (left: pick(m, w), right: pick(m, w), top: pick(m, h), bottom: pick(m, h))
  }
}

// Vertical separators centred in each gutter of a `count`-column area of the
// given size, offset by (dx, dy). Placed, so they take no space.
#let _column-rules(
  width: 0pt,
  height: 0pt,
  count: 2,
  gutter: 4%,
  rule: none,
  rule-inset: 0pt,
  dx: 0pt,
  dy: 0pt,
) = {
  if rule == none or count < 2 { return }
  let g = if type(gutter) == ratio { gutter * width } else { gutter }
  let colw = (width - g * (count - 1)) / count
  for i in range(1, count) {
    place(
      top + left,
      dx: dx + colw * i + g * (i - 0.5),
      dy: dy + rule-inset,
      line(angle: 90deg, length: height - 2 * rule-inset, stroke: rule),
    )
  }
}

// Scoped `badge-position` switch: exercises inside a narrow column are much
// more readable with the badge above the statement, but the change must not
// leak into the rest of the document.
#let _with-badge-position(pos, body) = {
  if pos == none { return body }
  let pos = if pos == auto { "above" } else { pos }
  context {
    let previous = exo-config.get().at("badge-position", default: "margin")
    exo-setup(badge-position: pos)
    body
    exo-setup(badge-position: previous)
  }
}

// Whole document (or everything after it) in `count` columns, with an optional
// vertical rule between them:
//
//   #show: exo-page-columns.with(count: 2, rule: 0.5pt + gray)
//
// Columns are page columns, so the text flows across pages normally and the
// rule is drawn on every page.
#let exo-page-columns(
  count: 2,
  gutter: 4%,
  rule: none,        // none, or a stroke for the separator, e.g. 0.5pt + gray
  rule-inset: 0pt,   // Shorten the rule by this much at the top and bottom
  badge-position: auto,  // auto = "above" (badges cost no column width),
                         // none = leave the current configuration alone
  body,
) = {
  let bg = context {
    let w = page.width
    let h = page.height
    let m = _resolve-page-margins(page.margin, w, h)
    _column-rules(
      width: w - m.left - m.right,
      height: h - m.top - m.bottom,
      count: count,
      gutter: gutter,
      rule: rule,
      rule-inset: rule-inset,
      dx: m.left,
      dy: m.top,
    )
  }
  set columns(gutter: gutter)
  set page(columns: count, background: bg)
  _with-badge-position(badge-position, body)
}

// Split a body into the pieces a columned grid can distribute. Only a top-level
// sequence can be split — anything else (a single element, or a `styled` node
// wrapping the whole body, which cannot be re-applied to its pieces one by one)
// comes back whole, and the caller falls back to flowing `columns`.
//
// Zero-height companions (the spaces and paragraph breaks between two
// exercises, a `state` update, a bare label) are attached to the piece they
// follow so a column never opens on a stray blank line.
#let _split-into-items(body) = {
  if type(body) != content { return (body,) }
  // Elements that take no room of their own and belong with the piece that
  // *follows* them: `exo()` emits two counter updates before its content, and
  // cutting between them would renumber the exercises. Spaces and paragraph
  // breaks join them so a column never opens on a stray blank line.
  let invisible = ("space", "parbreak", "linebreak", "counter-update",
                   "state-update", "metadata", "styled-empty")

  // `#exo-columns(..)[ #for .. ]` hands over sequence(space, <the loop>, space):
  // everything worth splitting sits one level down. Descend for as long as a
  // sequence holds a single sequence of its own — never through anything else,
  // and in particular never through a `styled` node, whose styles could not be
  // re-applied to the pieces one by one.
  let node = body
  let depth = 0
  while depth < 8 and repr(node.func()) == "sequence" {
    let real = node.children.filter(c => repr(c.func()) not in invisible)
    if real.len() == 1 and repr(real.first().func()) == "sequence" {
      node = real.first()
      depth += 1
    } else {
      break
    }
  }
  if repr(node.func()) != "sequence" { return (node,) }

  let items = ()
  let pending = ()
  for child in node.children {
    if repr(child.func()) in invisible {
      pending.push(child)
    } else {
      items.push(pending.join() + child)
      pending = ()
    }
  }
  // Anything trailing has nothing to lead: keep it with the last piece
  if pending.len() > 0 and items.len() > 0 {
    items.last() = items.last() + pending.join()
  } else if pending.len() > 0 {
    items.push(pending.join())
  }
  items
}

// Lay `items` out in `count` columns with a vertical rule between them.
//
// A grid, unlike `columns`, draws the rule itself at the real height of the
// row, on every page the row breaks over -- so the rule stops where the content
// stops, and a row longer than a page simply continues on the next one. The
// price is that the items have to be handed to the columns up front instead of
// flowing from one into the next.
//
// They are split by count, not by measured height. Measuring would balance the
// columns better, but every item here is a `context` element (an exercise, a
// correction box), and `measure` cannot resolve an introspection against the
// real document -- it falls back to "the closest matching element", which moves
// between layout passes as soon as a document holds several similar boxes, and
// the document then never converges. So: an item much taller than its
// neighbours leaves its column longer than the others, and nothing wobbles.
#let _ruled-columns(count: 2, gutter: 4%, rule: none, items) = {
  let per = calc.ceil(items.len() / count)
  let cells = range(count).map(i => items.slice(
    calc.min(i * per, items.len()),
    calc.min((i + 1) * per, items.len()),
  ).join())

  // Half-gutter spacer columns so the rule lands in the middle of the gutter
  // (a grid line sits on a column edge, never inside a gutter).
  let g = gutter
  let half = if type(g) == ratio { g / 2 } else { g / 2 }
  let cols = ()
  let body = ()
  for i in range(count) {
    if i > 0 {
      cols.push(half)
      cols.push(half)
      body.push([])
      body.push([])
    }
    cols.push(1fr)
    body.push(cells.at(i))
  }
  grid(
    columns: cols,
    align: top,
    ..range(1, count).map(i => grid.vline(x: 3 * i - 1, stroke: rule)),
    ..body,
  )
}

// One columned block inside an otherwise single-column document, with an
// optional vertical rule between the columns:
//
//   #exo-columns(count: 2, rule: 0.5pt + gray)[ ... exercises ... ]
//
// By default the block is `columns` inside a block whose height is estimated
// from the content: it balances well, but the estimate caps the block, so a
// body taller than the estimate is cut off — and a body longer than a page is
// lost outright.
//
// `balance: true` asks instead for the body to be split into its own pieces and
// laid out as a grid (see _ruled-columns), which breaks across pages like any
// other block and stops the rule at the content. It is opt-in because two ruled
// grids in one document — a split block plus corrections in ruled columns —
// together with `exo-auto-chapter` can leave the document short of converging.
//
// For a whole two-column document use `exo-page-columns`.
#let exo-columns(
  count: 2,
  gutter: 4%,
  rule: none,        // none, or a stroke for the separator, e.g. 0.5pt + gray
  rule-inset: 0pt,   // Shorten the rule by this much at the top and bottom
                     // (flowing path only; the grid stops at the content)
  height: auto,      // auto = balance the columns; or a fixed block height
  slack: 3,          // Extra lines added to the estimated column height
                     // (flowing path only)
  balance: auto,     // auto (default) = flow through `columns` in a block of
                     // estimated height; true = split the body between the
                     // columns, which breaks across pages and stops the rule at
                     // the content (needs a body that can be split, and a rule)
  badge-position: auto,  // auto = "above", none = leave the configuration alone
  body,
) = {
  // The body has to be split *before* the badge-position wrapper goes on: that
  // wrapper is a single `context` element, so splitting after it would always
  // yield one piece and silently fall back to the estimate.
  let items = if balance == true and rule != none and height == auto {
    _split-into-items(body)
  } else {
    ()
  }
  if items.len() >= count {
    return _with-badge-position(
      badge-position,
      _ruled-columns(count: count, gutter: gutter, rule: rule, items),
    )
  }

  let body = _with-badge-position(badge-position, body)
  layout(size => context {
    let w = size.width
    let g = if type(gutter) == ratio { gutter * w } else { gutter }
    let colw = (w - g * (count - 1)) / count
    let h = if height == auto {
      // `columns` fills column after column, so an open block would put
      // everything in the first column: give it the balanced height instead.
      let natural = measure(block(width: colw, body)).height
      let line-height = measure(block(width: colw, [X])).height
      calc.min(natural / count + slack * line-height, size.height)
    } else {
      height
    }
    block(width: w, height: h, {
      _column-rules(
        width: w,
        height: h,
        count: count,
        gutter: g,
        rule: rule,
        rule-inset: rule-inset,
      )
      columns(count, gutter: g, body)
    })
  })
}

#let _columned-corrections(count: 1, gutter: 4%, rule: none, items) = {
  if count == none or count <= 1 { return items.join() }
  if rule == none {
    return columns(count, gutter: gutter, items.join())
  }
  _ruled-columns(count: count, gutter: gutter, rule: rule, items)
}

#let exo-print-solutions(title: auto, loc: none) = context {
  let cfg = exo-config.get()
  let pending = exo-pending-solutions.get()

  let to-print = ()
  let to-keep = ()
  for item in pending {
    if loc == none or item.at("loc", default: none) == loc {
      to-print.push(item)
    } else {
      to-keep.push(item)
    }
  }

  if to-print.len() > 0 {
    let section-title = if title == auto {
      // "Corrections" when only corrections are pending, "Solutions" otherwise
      if to-print.all(item => item.at("type", default: "solution") == "correction") {
        cfg.correction-label + "s"
      } else {
        cfg.solution-label + "s"
      }
    } else {
      title
    }

    v(1em)
    text(weight: "bold", size: 12pt)[#section-title]
    v(0.5em)

    // Narrow columns: the badge goes above the correction (it costs no column
    // width there). Passed down to each box as an argument — see exo-box.
    let col-count = cfg.at("corr-columns", default: 1)
    let corr-pos = cfg.at("corr-columns-badge-position", default: auto)
    if corr-pos == auto {
      corr-pos = if col-count != none and col-count > 1 { "above" } else { auto }
    }

    let boxes = ()
    for item in to-print {
      let content = item.at("content", default: none)
      let item-type = item.at("type", default: "solution")
      let item-qr = item.at("qr", default: none)

      // Exercise <-> correction links: link target + back-link icon
      let marker = none
      let link-base = item.at("link-base", default: none)
      if link-base != none and cfg.at("link-solutions", default: false) {
        if item.at("attach-label", default: false) {
          content = [#make-link-target("exb-corr-" + link-base)#content]
        }
        let icon = cfg.at("backlink-icon", default: none)
        if icon != none {
          marker = link(label("exb-ex-" + link-base), icon)
        }
      }

      if item-type == "solution" {
        boxes.push(exo-solution-box(
          number: item.number,
          content,
          exercise-id: item.at("id", default: none),
          show-id: cfg.show-id,
          qr: item-qr,
          label-marker: marker,
          badge-position: corr-pos,
          title: item.at("title", default: none),
        ))
      } else {
        boxes.push(exo-correction-box(
          number: item.number,
          content,
          exercise-id: item.at("id", default: none),
          show-id: cfg.show-id,
          qr: item-qr,
          label-marker: marker,
          badge-position: corr-pos,
          title: item.at("title", default: none),
        ))
      }
    }

    _columned-corrections(
      count: col-count,
      gutter: cfg.at("corr-columns-gutter", default: 4%),
      rule: cfg.at("corr-columns-rule", default: none),
      boxes,
    )
  }

  // Keep only the items deferred to another location. The new value must be a
  // pure function of the previous one: passing `to-keep` would make a state
  // update depend on a value obtained by introspection (the `.get()` above),
  // which closes a cycle in the introspection graph and can stop the document
  // from converging. The predicate below is the same filter, applied lazily.
  exo-pending-solutions.update(pending => if loc == none { () } else {
    pending.filter(item => item.at("loc", default: none) != loc)
  })
}

#let exo-section-end() = {
  exo-print-solutions(loc: "end-section")
}

#let exo-chapter-end() = {
  exo-print-solutions(loc: "end-chapter")
}

// Role of a heading of the given level: "chapter", "section" or none.
// A chapter is level 1, a section level 2 — one level deeper each when
// beautitled has parts enabled (a part counts as a chapter boundary).
// Must be called inside context.
#let _heading-role(level) = {
  let chapter-level = if _beautitled-parts() { 2 } else { 1 }
  if level <= chapter-level { "chapter" } else if level == chapter-level + 1 { "section" }
}

// Wrap the whole document to automate end-of-chapter and end-of-section
// corrections and numbering:
// - before each chapter heading (and at the end of the document) the pending
//   end-section and end-chapter items are printed; after it the exercise
//   counter resets per the counter-reset setting
// - before each section heading the pending end-section items are printed;
//   with `sections` on, the counter also resets after it (counter-reset
//   "section")
//
// sections: auto = on when number-prefix is "section"; true / false to force.
// The levels follow beautitled's `enable-parts` automatically.
//
//   #show: exo-auto-chapter
#let exo-auto-chapter(body, sections: auto) = context {
  // Corrections printed inside the heading show rule would inherit the
  // heading text style (bold, large); capture the base style here to reset it
  let base-size = text.size
  let base-weight = text.weight
  show heading: it => {
    // Headings emitted internally by heading-styling packages (e.g.
    // beautitled's hidden outline headings, labelled <_btl-internal>) must
    // not trigger a chapter boundary: they can sit inside place(hide(..)),
    // where the corrections would print invisibly yet be cleared from the
    // pending queue
    if it.at("label", default: none) == label("_btl-internal") {
      return it
    }
    let level = it.level
    // The role is resolved at the heading itself, so exo-setup and
    // beautitled-setup calls placed after the show rule are taken into account
    context {
      let role = _heading-role(level)
      if role != none {
        set text(size: base-size, weight: base-weight)
        exo-print-solutions(loc: "end-section")
        if role == "chapter" { exo-chapter-end() }
      }
    }
    it
    context {
      let role = _heading-role(level)
      if role == "chapter" {
        exo-chapter-start()
      } else if role == "section" {
        let on = if sections == auto {
          exo-config.get().at("number-prefix", default: none) == "section"
        } else { sections }
        if on { exo-section-start() }
      }
    }
  }
  body
  exo-print-solutions(loc: "end-section")
  exo-chapter-end()
}

// =============================================================================
// Filtering Function
// =============================================================================

#let exo-filter(
  topic: none,
  level: none,
  difficulty: none,  // Filter: matches the exercise's difficulty level
  author: none,  // Filter: matches if author is in exercise's authors array
  custom: none,  // Function (metadata) => bool
  show-solutions: true,
) = {
  exo-display-counter.step()
  context {
  let cfg = exo-config.get()
  let registry = exo-registry.get()

  for exercise in registry {
    let meta = exercise.metadata
    let matches = true

    // Check filters
    if topic != none and meta.topic != topic { matches = false }
    if level != none and meta.level != level { matches = false }
    if difficulty != none {
      let ex-diff = meta.at("difficulty", default: none)
      if ex-diff == none or str(ex-diff) != str(difficulty) { matches = false }
    }
    // Author filter: check if author is in the authors array
    if author != none {
      let ex-authors = meta.at("authors", default: ())
      if author not in ex-authors { matches = false }
    }
    if custom != none and not custom(meta) { matches = false }

    if matches {
      // Build exercise flags from stored data
      let exercise-flags = (
        solInCorr: exercise.at("solInCorr", default: false),
        showCorr: exercise.at("showCorr", default: false),
      )

      if cfg.display != "sol" {
        exo-box(
          label: get-exercise-label(cfg, meta),
          number: exercise.number,
          exercise.exercise,
          exercise-id: exercise.id,
          ref-data: _exo-reference-data(
            exercise.id, exercise.number, cfg, meta.at("topic", default: none),
            group: exo-display-counter.get().first(),
          ),
          show-id: cfg.show-id,
          label-marker: get-exercise-marker(cfg, meta),
          badge-sub: get-difficulty-badge-sub(cfg, meta),
          qr: exercise.at("qr", default: none),
          badge-color: get-exercise-badge-color(cfg, meta),
          title: exercise.at("title", default: none),
        )
      }

      // Handle solution/correction display
      let worked = exercise.at("worked", default: false)
      if (show-solutions and cfg.display != "ex") or worked {
        let sol = exercise.at("solution", default: none)
        let corr = exercise.at("correction", default: none)
        let items-to-show = determine-content-to-show(
          sol, corr, cfg, exercise-flags,
          qr-sol: exercise.at("qr-sol", default: none),
          qr-corr: exercise.at("qr-corr", default: none),
        )
        if worked {
          items-to-show = _worked-items(items-to-show, sol, corr, cfg,
            qr-sol: exercise.at("qr-sol", default: none),
            qr-corr: exercise.at("qr-corr", default: none))
        }
        show-content-items(items-to-show, exercise.number, exercise.id, cfg,
          title: exercise.at("title", default: none))
      }
    }
  }
}
}

// =============================================================================
// Exercise Bank Functions (define without display)
// =============================================================================

// Define an exercise without displaying it (for exercise banks)
#let exo-define(
  exercise: none,
  solution: none,
  correction: none,
  id: auto,
  title: none,       // Optional title shown after "Exercise 1"
  worked: false,     // Worked example: always show the solution after the statement
  competencies: (),  // List of competency tags
  points: none,      // Points for exam mode
  qr: none,          // QR code: URL string or content, placed per badge style
  qr-sol: none,      // QR code shown on the solution box
  qr-corr: none,     // QR code shown on the correction box
  // Exercise-level display flags
  sol-in-corr: false,      // If true, correction already contains solution
  show-corr: false,       // If true, show correction in "mixed" mode
  optional: false,         // If true, show the optional marker before the exercise label
  corr-given: false,       // If true, show the corr-given marker (correction handed out)
  // Metadata fields
  topic: none,
  level: none,
  difficulty: none,  // Difficulty level (key into difficulty-scale, e.g. 1-5)
  authors: (),  // Array of authors, e.g., ("Nathan", "Raph")
  ..extra-metadata
) = {
  // Generate unique ID using counter
  exo-id-counter.step()

  context {
    let id-num = exo-id-counter.get().first()

    // Generate or use provided ID
    let exercise-id = if id == auto {
      "bank-" + str(id-num)
    } else {
      id
    }

    // Build metadata dictionary
    let metadata = (
      topic: topic,
      level: level,
      difficulty: difficulty,
      authors: authors,
      optional: optional,
      corr-given: corr-given,
    )
    // Add extra metadata
    for (key, value) in extra-metadata.named() {
      metadata.insert(key, value)
    }

    // Create exercise record (number will be assigned when displayed)
    let exercise-record = (
      id: exercise-id,
      number: none,  // Not yet assigned
      metadata: metadata,
      exercise: exercise,
      solution: solution,
      correction: correction,
      competencies: competencies,
      points: points,
      qr: qr,
      qr-sol: qr-sol,
      qr-corr: qr-corr,
      solInCorr: sol-in-corr,
      showCorr: show-corr,
      title: title,
      worked: worked,
    )

    // Register exercise without displaying
    exo-registry.update(reg => {
      reg.push(exercise-record)
      reg
    })
  }
}

// Show a specific exercise by ID
#let exo-show(
  id,
  show-solution: auto,  // auto = use current config
  optional: auto,        // auto = use bank metadata; bool = override for this display
  optional-symbol: auto, // auto = use current config; content/none = override for this display
  corr-given: auto,        // auto = use bank metadata; bool = override for this display
  corr-given-symbol: auto, // auto = use current config; content/none = override for this display
) = {
  exo-counter.step()
  exo-display-counter.step()

  context {
    let cfg = exo-config.get()
    let registry = exo-registry.get()
    let num = exo-counter.get().first()

    // Apply page break before if configured
    if cfg.page-break == "before" or cfg.page-break == "around" {
      pagebreak(weak: true)
    }

    // Find exercise by ID
    let found = none
    for exercise in registry {
      if exercise.id == id {
        found = exercise
        break
      }
    }

    if found != none {
      // Determine if we should show solution
      let do-show-solution = if show-solution == auto {
        cfg.display != "ex"
      } else {
        show-solution
      }

      // Get competencies and points (with defaults for backward compatibility)
      let comps = found.at("competencies", default: ())
      let pts = found.at("points", default: none)
      let ex-qr = found.at("qr", default: none)
      let ex-qr-sol = found.at("qr-sol", default: none)
      let ex-qr-corr = found.at("qr-corr", default: none)
      let display-metadata = found.metadata
      if optional != auto {
        display-metadata.insert("optional", optional)
      }
      if corr-given != auto {
        display-metadata.insert("corr-given", corr-given)
      }
      let display-cfg = cfg
      if optional-symbol != auto {
        display-cfg.optional-symbol = optional-symbol
      }
      if corr-given-symbol != auto {
        display-cfg.insert("corr-given-symbol", corr-given-symbol)
      }

      // Get solution and correction
      let sol = found.at("solution", default: none)
      let corr = found.at("correction", default: none)

      // Build exercise flags
      let exercise-flags = (
        solInCorr: found.at("solInCorr", default: false),
        showCorr: found.at("showCorr", default: false),
      )

      // Displayed number (possibly chapter-prefixed) and difficulty badge color
      let disp-num = format-exo-number(cfg, num)
      let ex-badge-color = get-exercise-badge-color(cfg, display-metadata)

      // Check display mode
      if cfg.display-mode == "exam" {
        // EXAM MODE: Use exo-box with points
        let exam-cfg = exam-config.get()

        // Display exercise with points in the badge
        exo-box(
          label: get-exercise-label(display-cfg, display-metadata),
          number: disp-num,
          found.exercise,
          exercise-id: found.id,
          ref-data: _exo-reference-data(
            found.id, disp-num, cfg, display-metadata.at("topic", default: none),
            group: exo-display-counter.get().first(),
          ),
          show-id: cfg.show-id,
          competencies: comps,
          show-competencies: cfg.show-competencies,
          points: pts,
          label-marker: get-exercise-marker(display-cfg, display-metadata),
          badge-sub: get-difficulty-badge-sub(display-cfg, display-metadata),
          qr: ex-qr,
          badge-color: ex-badge-color,
          title: found.at("title", default: none),
        )

        // Show solution if configured
        if exam-cfg.show-solutions {
          let items-to-show = determine-content-to-show(sol, corr, cfg, exercise-flags)
          for item in items-to-show {
            exam-solution-box(item.content)
          }
        }
      } else {
        // EXERCISE MODE: Use default exo-box format (no points)
        // Determine what content to show
        let items-to-show = determine-content-to-show(sol, corr, cfg, exercise-flags, qr-sol: ex-qr-sol, qr-corr: ex-qr-corr)
        // Worked example: solution always shown, right after the statement
        let worked = found.at("worked", default: false)
        let cfg = if worked { _worked-cfg(cfg) } else { cfg }
        if worked { items-to-show = _worked-items(items-to-show, sol, corr, cfg, qr-sol: ex-qr-sol, qr-corr: ex-qr-corr) }
        let show-items = items-to-show.len() > 0 and (cfg.display == "sol" or (cfg.display == "both" and do-show-solution) or worked)
        let ex-title = found.at("title", default: none)

        // Exercise <-> correction links: only when something is actually deferred
        let link-base = none
        let link-marker = none
        let header-right = none
        let exercise-body = found.exercise
        if (cfg.display != "sol" and show-items and cfg.at("link-solutions", default: false)
            and has-deferred-items(items-to-show, cfg)) {
          link-base = str(exo-display-counter.get().first())
          exercise-body = [#make-link-target("exb-ex-" + link-base)#exercise-body]
          if cfg.at("link-style", default: "icon") == "page" {
            let routed = attach-page-ref(
              cfg,
              make-page-ref(cfg, link-base, items-to-show, ex-badge-color),
              exercise-body,
            )
            exercise-body = routed.body
            header-right = routed.header-right
          } else {
            let icon = cfg.at("link-icon", default: none)
            if icon != none {
              link-marker = link(label("exb-corr-" + link-base), icon)
            }
          }
        }

        // Display exercise based on show mode
        if cfg.display != "sol" {
          exo-box(
            label: get-exercise-label(display-cfg, display-metadata),
            number: disp-num,
            exercise-body,
            exercise-id: found.id,
            ref-data: _exo-reference-data(
              found.id, disp-num, cfg, display-metadata.at("topic", default: none),
              group: exo-display-counter.get().first(),
            ),
            show-id: cfg.show-id,
            competencies: comps,
            show-competencies: cfg.show-competencies,
            label-marker: get-exercise-marker(display-cfg, display-metadata, extra: link-marker),
            badge-sub: get-difficulty-badge-sub(display-cfg, display-metadata),
            qr: ex-qr,
            badge-color: ex-badge-color,
            header-right: header-right,
            title: ex-title,
          )
        }

        // Handle solution/correction display (per-type location)
        if show-items {
          if cfg.display == "sol" {
            show-content-items(items-to-show, disp-num, found.id, cfg, title: ex-title)
          } else {
            place-content-items(items-to-show, disp-num, found.id, cfg, link-base: link-base, title: ex-title)
          }
        }
      }

      // Apply page break after if configured
      if cfg.page-break == "after" or cfg.page-break == "around" {
        pagebreak(weak: true)
      }
    } else {
      text(fill: red)[*Error: Exercise "#id" not found*]
    }
  }
}

// Show multiple exercises by IDs
#let exo-show-many(..ids, show-solution: auto) = {
  for id in ids.pos() {
    exo-show(id, show-solution: show-solution)
  }
}

// =============================================================================
// Advanced Filtering
// =============================================================================

// Filter and display exercises with flexible criteria
#let exo-select(
  // Simple filters (match exact value)
  topic: none,
  level: none,
  difficulty: none,   // Filter by difficulty level
  author: none,       // Filter: matches if author is in exercise's authors array
  competency: none,   // Filter by single competency
  // List filters (match any in list)
  topics: none,       // e.g., ("algebra", "geometry")
  levels: none,       // e.g., ("1M", "2M")
  difficulties: none, // e.g., (1, 2) - match any
  competencies: none, // e.g., ("C1.1", "C2.3") - match any
  // Custom filter function
  where: none,       // Function (exercise) => bool
  // Display options
  show-solutions: auto,
  renumber: true,    // Renumber exercises sequentially
  max: none,         // Maximum number to show
  shuffle: false,    // Randomize order (needs seed)
) = {
  // Stepped outside context: base for document-unique link label names
  exo-display-counter.step()

  context {
  let cfg = exo-config.get()
  let registry = exo-registry.get()
  let call-base = exo-display-counter.get().first()

  // Determine solution display
  let do-show-solutions = if show-solutions == auto {
    cfg.display != "ex"
  } else {
    show-solutions
  }

  // Filter exercises
  let filtered = ()
  for exercise in registry {
    let meta = exercise.metadata
    let matches = true

    // Simple exact filters
    if topic != none and meta.topic != topic { matches = false }
    if level != none and meta.level != level { matches = false }
    if difficulty != none {
      let ex-diff = meta.at("difficulty", default: none)
      if ex-diff == none or str(ex-diff) != str(difficulty) { matches = false }
    }
    // Author filter: check if author is in the authors array
    if author != none {
      let ex-authors = meta.at("authors", default: ())
      if author not in ex-authors { matches = false }
    }

    // List filters (match any)
    if topics != none {
      let found = false
      for t in topics {
        if meta.topic == t { found = true; break }
      }
      if not found { matches = false }
    }
    if levels != none {
      let found = false
      for l in levels {
        if meta.level == l { found = true; break }
      }
      if not found { matches = false }
    }
    if difficulties != none {
      let ex-diff = meta.at("difficulty", default: none)
      let found = false
      if ex-diff != none {
        for d in difficulties {
          if str(ex-diff) == str(d) { found = true; break }
        }
      }
      if not found { matches = false }
    }

    // Competency filters
    let ex-comps = exercise.at("competencies", default: ())
    if competency != none {
      if competency not in ex-comps { matches = false }
    }
    if competencies != none {
      let found = false
      for c in competencies {
        if c in ex-comps { found = true; break }
      }
      if not found { matches = false }
    }

    // Custom filter
    if where != none and not where(exercise) { matches = false }

    if matches {
      filtered.push(exercise)
    }
  }

  // Apply max limit
  if max != none and filtered.len() > max {
    filtered = filtered.slice(0, max)
  }

  // Display filtered exercises
  let display-num = 0
  for exercise in filtered {
    display-num += 1
    let num = if renumber { display-num } else { exercise.number }
    let ex-comps = exercise.at("competencies", default: ())
    let pts = exercise.at("points", default: none)
    let ex-qr = exercise.at("qr", default: none)
    let sol = exercise.at("solution", default: none)
    let corr = exercise.at("correction", default: none)

    // Build exercise flags
    let exercise-flags = (
      solInCorr: exercise.at("solInCorr", default: false),
      showCorr: exercise.at("showCorr", default: false),
    )

    // Displayed number (possibly chapter-prefixed) and difficulty badge color
    let disp-num = format-exo-number(cfg, num)
    let ex-badge-color = get-exercise-badge-color(cfg, exercise.metadata)

    // Apply page break before if configured
    if cfg.page-break == "before" or cfg.page-break == "around" {
      pagebreak(weak: true)
    }

    // Check display mode
    if cfg.display-mode == "exam" {
      // EXAM MODE: Use exo-box with points
      let exam-cfg = exam-config.get()

      // Display exercise with points in the badge
      exo-box(
        label: get-exercise-label(cfg, exercise.metadata),
        number: disp-num,
        exercise.exercise,
        exercise-id: exercise.id,
        ref-data: _exo-reference-data(
          exercise.id, disp-num, cfg, exercise.metadata.at("topic", default: none),
          group: call-base,
        ),
        show-id: cfg.show-id,
        competencies: ex-comps,
        show-competencies: cfg.show-competencies,
        points: pts,
        label-marker: get-exercise-marker(cfg, exercise.metadata),
        badge-sub: get-difficulty-badge-sub(cfg, exercise.metadata),
        qr: ex-qr,
        badge-color: ex-badge-color,
        title: exercise.at("title", default: none),
      )

      // Show solution if configured
      if exam-cfg.show-solutions {
        let items-to-show = determine-content-to-show(sol, corr, cfg, exercise-flags)
        for item in items-to-show {
          exam-solution-box(item.content)
        }
      }
    } else {
      // EXERCISE MODE: Use default exo-box format (no points)
      // Determine what content to show
      let items-to-show = determine-content-to-show(
        sol, corr, cfg, exercise-flags,
        qr-sol: exercise.at("qr-sol", default: none),
        qr-corr: exercise.at("qr-corr", default: none),
      )
      // Worked example: solution always shown, right after the statement
      let worked = exercise.at("worked", default: false)
      let cfg = if worked { _worked-cfg(cfg) } else { cfg }
      if worked {
        items-to-show = _worked-items(items-to-show, sol, corr, cfg,
          qr-sol: exercise.at("qr-sol", default: none),
          qr-corr: exercise.at("qr-corr", default: none))
      }
      let show-items = items-to-show.len() > 0 and (cfg.display == "sol" or do-show-solutions or worked)
      let ex-title = exercise.at("title", default: none)

      // Exercise <-> correction links: only when something is actually deferred.
      // Label base combines the call base and the loop index for uniqueness.
      let link-base = none
      let link-marker = none
      let header-right = none
      let exercise-body = exercise.exercise
      if (cfg.display != "sol" and show-items and cfg.at("link-solutions", default: false)
          and has-deferred-items(items-to-show, cfg)) {
        link-base = str(call-base) + "-" + str(display-num)
        exercise-body = [#make-link-target("exb-ex-" + link-base)#exercise-body]
        if cfg.at("link-style", default: "icon") == "page" {
          let routed = attach-page-ref(
            cfg,
            make-page-ref(cfg, link-base, items-to-show, ex-badge-color),
            exercise-body,
          )
          exercise-body = routed.body
          header-right = routed.header-right
        } else {
          let icon = cfg.at("link-icon", default: none)
          if icon != none {
            link-marker = link(label("exb-corr-" + link-base), icon)
          }
        }
      }

      if cfg.display != "sol" {
        exo-box(
          label: get-exercise-label(cfg, exercise.metadata),
          number: disp-num,
          exercise-body,
          exercise-id: exercise.id,
          ref-data: _exo-reference-data(
            exercise.id, disp-num, cfg, exercise.metadata.at("topic", default: none),
            group: call-base,
          ),
          show-id: cfg.show-id,
          competencies: ex-comps,
          show-competencies: cfg.show-competencies,
          label-marker: get-exercise-marker(cfg, exercise.metadata, extra: link-marker),
          badge-sub: get-difficulty-badge-sub(cfg, exercise.metadata),
          qr: ex-qr,
          badge-color: ex-badge-color,
          header-right: header-right,
          title: ex-title,
        )
      }

      // Handle solution/correction display (per-type location)
      if show-items {
        if cfg.display == "sol" {
          show-content-items(items-to-show, disp-num, exercise.id, cfg, title: ex-title)
        } else {
          place-content-items(items-to-show, disp-num, exercise.id, cfg, link-base: link-base, title: ex-title)
        }
      }
    }

    // Apply page break after if configured
    if cfg.page-break == "after" or cfg.page-break == "around" {
      pagebreak(weak: true)
    }
  }
  }  // close context
}

// =============================================================================
// Utility Functions
// =============================================================================

#let exo-get-registry() = context {
  exo-registry.get()
}

#let exo-clear-registry() = {
  exo-registry.update(())
}

// Count exercises matching criteria
#let exo-count(
  topic: none,
  level: none,
  difficulty: none,  // Filter: matches the exercise's difficulty level
  author: none,  // Filter: matches if author is in exercise's authors array
) = context {
  let registry = exo-registry.get()
  let count = 0

  for exercise in registry {
    let meta = exercise.metadata
    let matches = true

    if topic != none and meta.topic != topic { matches = false }
    if level != none and meta.level != level { matches = false }
    if difficulty != none {
      let ex-diff = meta.at("difficulty", default: none)
      if ex-diff == none or str(ex-diff) != str(difficulty) { matches = false }
    }
    // Author filter: check if author is in the authors array
    if author != none {
      let ex-authors = meta.at("authors", default: ())
      if author not in ex-authors { matches = false }
    }

    if matches { count += 1 }
  }

  count
}

// =============================================================================
// Exam Integration
// =============================================================================

// Custom score table that works with exo-box questions
#let exam-score-table(
  ..exercise-ids,
  question-label: "Question",
  points-label: "Points",
  grade-label: "Note",
  total-label: "Total",
) = context {
  let registry = exo-registry.get()
  let ids = exercise-ids.pos()

  // Collect points for each exercise
  let points-list = ()
  let total = 0

  for (idx, id) in ids.enumerate() {
    for exercise in registry {
      if exercise.id == id {
        let pts = exercise.at("points", default: 0)
        points-list.push((num: idx + 1, points: pts))
        total += pts
        break
      }
    }
  }

  // Build table
  let cols = points-list.len() + 1

  table(
    columns: (auto,) * (cols + 1),
    align: center,
    stroke: 0.5pt,
    // Header row
    [*#question-label*], ..points-list.map(p => str(p.num)), [*#total-label*],
    // Points row
    [*#points-label*], ..points-list.map(p => str(p.points)), [*#total*],
    // Grade row (empty for filling in)
    [*#grade-label*], ..points-list.map(p => []), [],
  )
}

// Setup exam configuration (exam-config state is defined at top of file)
#let exam-setup(
  show-solutions: none,
  solution-label: none,
  solution-fill: none,
  solution-stroke: none,
  solution-radius: none,
  solution-inset: none,
  solution-label-color: none,
  question-spacing: none,
) = {
  exam-config.update(cfg => {
    let new = cfg
    if show-solutions != none { new.show-solutions = show-solutions }
    if solution-label != none { new.solution-label = solution-label }
    if solution-fill != none { new.solution-fill = solution-fill }
    if solution-stroke != none { new.solution-stroke = solution-stroke }
    if solution-radius != none { new.solution-radius = solution-radius }
    if solution-inset != none { new.solution-inset = solution-inset }
    if solution-label-color != none { new.solution-label-color = solution-label-color }
    if question-spacing != none { new.question-spacing = question-spacing }
    new
  })
}

// exam-solution-box is defined at top of file
