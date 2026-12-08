# Changelog

## [1.1.0] - 2026-11-29

### Added

- `closing.signature` for rendering a left-aligned signature image between the
  salutation and typed name using `signature-spacing`.
- `layout.paper` (default `"a4"`) supporting any Typst paper size (such as
  `"us-letter"`) while keeping the masthead at the same distance from the
  top-left corner.
- `layout.recipient-line-spacing` and matching `recipient-line-spacing` rhythm
  tokens (`0.45em` compact, `0.55em` default, `0.7em` relaxed) for tighter
  recipient address blocks.
- Automatic PDF title and author metadata via `set document` derived from the
  plain text of `profile.name` (and statement `title`), while preserving user
  `#set document(...)` overrides.
- Local verification harness (`scripts/check.sh` with `--ci`, `--png`, and
  `--diff`) and fictional regression fixtures (`tests/two-page-letter.typ`,
  `tests/stress-statement.typ`, `tests/signature.typ`, `tests/refs.bib`).

### Changed

- Removed the secondary rule beneath the statement title (`doc-title-rule-gap`
  and `statement-title-rule-gap` remain accepted as no-ops) and collapsed the
  title-to-leading-H1 gap via weak spacing so it equals the larger of
  `doc-title-content-gap` and `heading-1-before`.
- Upgraded statement level-1 headings to `12pt` bold in the accent colour
  (`#1e3a5f` by default; overridable via `theme.heading-1-size`). Level-2
  headings remain `10.8pt` italic ink.
- Enabled the compact continuation header (`Name · Cover letter · n / N`) by
  default on multi-page cover letters (`layout.repeat-header: true`), matching
  statements; single-page letters remain unmarked and explicit
  `layout.repeat-header: false` keeps the previous behaviour.
- Tightened recipient block line spacing to `recipient-line-spacing` while
  keeping the gap to the subject unchanged.
- Tightened the continuation header to match `modernpro-cv`: its rule now sits
  about 4pt below the running head, and `header-ascent` defaults to the
  rhythm's `header-content-gap` (7pt / 12pt / 14pt) instead of `1em`, leaving
  about 11pt between the rule and the body.
- Declared `compiler = "0.15.0"` and excluded `/tests/` and `/scripts/` in
  `typst.toml`.

### Documentation

- Updated the README with 1.1.0 defaults, new layout and closing options,
  signature and US Letter recipes, and regenerated previews, thumbnail, and
  `example-statement.pdf`.

## [1.0.3] - 2026-09-29

### Fixed

- Center contact icons by their visible glyph bounds within the first text line,
  preventing Font Awesome metrics and legacy baseline overrides from changing
  alignment or row spacing.
- Let split and centered first-page headers grow beyond their minimum height
  so additional or wrapped contacts do not overlap in letters and statements.
- Center all identity lines by default in centered headers, while honoring
  explicit alignment settings.
- Wrap long contact labels without changing link destinations, align icons
  with the first line, and top-align tall split headers.

### Documentation

- Clarified minimum header height, contact wrapping, centered alignment
  overrides, and matching headers across documents. Added configuration recipes
  and local regression commands for the header fixes.

## [1.0.2] - 2026-09-04

### Changed

- Increased default and relaxed line, paragraph, header, and heading spacing so
  cover letters and statements have a more comfortable reading rhythm.
- Replaced example, starter, and preview content with explicitly fictional
  Exampleland data and reserved `.invalid` addresses.

## [1.0.1] - 2026-08-27

### Fixed

- Fixed configuration fallback resolution so explicit theme, layout, and
  legacy argument values are no longer ignored when a default exists.
- Removed the obsolete `template/profile.typ` asset from the release workflow.

## [1.0.0] - 2026-07-30

Visual redesign, plus a body-style bug fix that changed how every letter has
rendered since 0.0.x. The configuration API stays backward compatible: every
legacy parameter still resolves.

### Fixed

- **Body text styling never applied.** `apply-letter-body-style` set `text` and
  `par` rules inside a helper that produced no content, so Typst scoped them to
  that helper and discarded them. Letters therefore rendered at Typst's 11pt
  default with default leading and paragraph spacing, while the greeting and the
  signature — styled inline — rendered at the configured 10.8pt. `body-size`,
  `line-spacing`, `paragraph-spacing`, `justify`, `first-line-indent`, and
  `link-colour` were all inert. These rules now live in the template body.
- **Header lines overlapped.** Typst measures a line box down to the baseline, so
  the descenders of a 19pt name hung outside it and collided with the role line
  below. The identity block now extends its bottom edge.
- The statement title used a `heading`, so the level-1 show rule overrode its own
  spacing tokens. It is now a plain block.

### Changed

- Rebuilt the visual system to match modernpro-cv 2.0.0: a single serif family in
  two weights, a restrained academic size ladder, and four colours. Body text is
  10.8pt; page margins are 2.2cm left and right with a fixed 2cm top margin,
  identical to the CV.
- The first-page identity area now has an explicit height and isolated paragraph
  spacing, so the CV, cover letter, and statement place their header rule at the
  same vertical and horizontal coordinates.
- Research and teaching statements enable a compact continuation header by
  default. It includes the candidate name, document title, and page count.
- Contact rendering now mirrors modernpro-cv, including optional icons, so the
  same `profile` dictionary drives a CV, a cover letter, and a statement.
- Paragraph spacing is now clearly larger than line spacing, so paragraphs read
  as separate blocks.
- `resolve-letter-config` takes named arguments instead of 28 positional ones.
- Public examples now use explicitly fictional people, institutions, projects,
  claims, reserved domains, and placeholder identifiers.
- The README now covers document selection, a first-edit workflow, shared
  profiles, common recipes, continuation headers, and troubleshooting.
- The release workflow now validates the package version, compiles both
  document types, builds a complete archive, and publishes with the
  repository-scoped GitHub token.

### Added

- `preset: "compact" | "default" | "relaxed"` replaces `layout: (density: ...)`,
  which still works. `accent:` sets the document's one colour in one place.
- Each starter keeps its editable profile dictionary inline, so cover letters
  and statements are self-contained single-file documents.
- Added `header-height` and `page-numbering` layout controls for exceptional
  mastheads and continuation pages.

## [0.0.8] - 2025-12-10

### Added

- **Extensive Customization Options**: Added 20+ new parameters for fine-grained control over appearance and layout
  - **Colour Options**: `link-colour` for customizing hyperlink colors
  - **Font Size Options**: `cl-title-size`, `supplement-size` for cover letter title and supplement text
  - **Layout Options**: `line-spacing`, `paragraph-spacing`, `contact-separator` for text flow control
  - **Header Alignment**: `name-align`, `address-align`, `contact-align` for flexible header positioning
  - **Font Weight Options**: `name-weight`, `body-weight`, `salutation-weight`, `signature-weight` for typography control
  - **Date Format**: `date-format` parameter for customizing auto-generated date display
  - **Signature Spacing**: `closing-spacing`, `signature-spacing`, `supplement-spacing` for professional signature blocks

### Changed

- **Default Parameter Values**: Changed default values from empty strings to `none` for better semantic clarity
  - `font-type`, `name`, and all `recipient` fields now default to `none`
  - Improved condition checks to handle `none`, `[]`, and `""` consistently
- **Signature Block Layout**: Redesigned with improved spacing defaults optimized for electronic documents
  - `closing-spacing`: `0.8em` (space before salutation)
  - `signature-spacing`: `0.3em` (space for signature, increase to 2em+ for printed versions)
  - `supplement-spacing`: `0.8em` (space before enclosures/attachments)
- **Header Display Logic**: Name, address, and contacts now only display when provided (not empty)

### Fixed

- **Supplements Display Bug**: Fixed issue where `supplements` parameter was displaying raw code instead of rendered content
  - Changed type checking from string comparison to proper type objects (`type(supplements) == array`)
- **Contact Display**: Now properly uses `contact-separator` parameter and `link-colour` if specified

### Improved

- **Documentation**: Comprehensive README update with categorized parameter tables
- **Examples**: Updated all example and template files with commented customization options
- **Flexibility**: Templates now support both electronic and print versions with adjustable spacing

## [0.0.7] - Previous

### Added

- Allow both `coverletter` and `statement` templates to accept a `margin` argument for configurable page layouts.
