# Changelog

## [0.11.0] - 2026-11-29

- Add the front-matter gap to the normal line pitch after the abstract and
  place JEL codes one line below the keywords.
- Align table notes with the widest table in the figure, wrap them to its
  width, and bring the first note closer to the bottom rule.
- Refine default working-paper typography to 12pt Times (`B = 12pt`), `1.5em`
  first-line paragraph indentation with no inter-paragraph gap, `1.3B`
  single-spaced baseline distance, English hyphenation, non-dotted headings
  (`1`, `1.1`, `1.1.1`) scaled with `B`, STIX Two Math (`theme.math-font`),
  `(1)` equation references, and a 30% `0.5pt` footnote rule with `0.83B`
  entries.
- Add `layout.line-spacing` (`"single"`, `"onehalf"`, `"double"`), keeping
  footnotes, captions, tables, the abstract, and references single-spaced, plus
  `layout.paper` (default `"a4"`).
- Redesign cover (`maketitle: true`) and inline (`maketitle: false`) title
  blocks: unnumbered cover page with body numbering starting at 1 (`0.9B`),
  collapsible top padding (~1/5 down the text area), centred abstract block,
  `B`-scaled label/date sizes, `meta.draft-note`, and plain-text PDF metadata
  (`title`, `author`, `keywords`) safe for rich content.
- Balance wrapped title and subtitle lines, and count `cover-subtitle-gap` /
  `inline-subtitle-gap` from the title's descenders rather than its baseline.
- Add classic figure/table styling: `1.5B` vertical float spacing, top table
  captions and bottom figure captions with bold labels, default 3-rule booktabs
  tables with `table.hline` deduplication, one-line plain-grid opt-out
  (`layout.table-style: "plain"` or `set table(stroke: ...)`), and exported
  `table-note`.
- Indent list and enum markers so item text lines up with the paragraph
  indent, and space block quotes `0.25B` beyond the paragraph spacing instead
  of Typst's `2.4em` / `1.8em`.
- Set bibliography defaults (`chicago-author-date`, `"References"`, `0.95B`
  single-spaced with `0.6B` spacing between entries) via set rules, add
  `layout.bibliography-pagebreak`, and place `meta.bibliography` once before
  the appendix when `#show: appendix` is used.
- Export `appendix` (`#show: appendix` and `appendix.with(pagebreak: false)`)
  with `"A"` / `"A.1"` headings, `"Appendix"` supplement, per-section reset
  `"Table A1"` / `"Figure A1"` numbering, and `"(A1)"` equations.
- Add manuscript options `layout.line-numbers` and `meta.short-title` (both
  suppressed on the cover and on page 1 in inline mode).
- Overhaul `extra.typ` / `template/extra.typ`: remove deprecated `tablex`,
  remove the lime remark fill, add shared-counter `proposition`, `corollary`,
  and `definition` blocks alongside `theorem`, `lemma`, `remark`, and `proof`
  (`∎`) with `1B` vertical spacing.
- Update the optional CeTZ integration to 0.5.3.
- Fix the sample working-paper number in `template/refs.bib` so it renders as
  "Working Paper No. 14" instead of a range.
- Update the starter (`template/main.typ` + `template/refs.bib`), examples,
  README recipes, screenshots, thumbnail, and add `scripts/check.sh`
  verification harness; pin `compiler = "0.15.0"` in `typst.toml`.
- Fix table cell typography and pagination: set `justify: false` on table
  paragraphs and `set table.cell(breakable: false)` so narrow columns do not
  stretch word spacing and multi-line rows stay intact across page breaks.
- Skip emitting `v(cfg.body-start-gap)` when `body-start-gap` is `0pt` (or
  `0em`) so `set page(...)` placed after `#show: paper.with(...)` does not
  produce a blank first page.
- Automatically default `body-paragraph-spacing` to `body-line-leading +
  0.18em` when `body-first-line-indent` is `0em` and no explicit paragraph
  spacing is provided.
- Add `figure-spacing` to `paper-rhythm` (`1.1B` compact, `1.5B` default, `1.8B`
  relaxed) with `layout.figure-spacing` override, plus `layout.heading-numbering`
  (default `"1.1"`), `layout.header` (`auto`, `none`, or custom
  `content`/`context`), and `meta.lang` / `theme.lang` (`"en"`) alongside
  `meta.region` / `theme.region` (`none`).

## [0.10.1] - 2026-08-27

- Reset body-footnote numbering after title-page author notes so the first
  manuscript footnote starts at 1.
- Fixed the release updater to preserve the template's narrow `paper` import
  and update README package-version references.

## [0.10.0] - 2026-07-30

- Introduce grouped `meta`, `theme`, and `layout` dictionaries while preserving
  the flat 0.9.x arguments.
- Add coordinated `compact`, `default`, and `relaxed` rhythm presets, including
  compatibility aliases for `balanced` and `spacious`.
- Rebuild the title block, author grid, front matter, and heading hierarchy
  around semantic typography and grayscale design tokens.
- Narrow the default front-matter measure and slightly open the manuscript
  leading so long abstracts and body pages read more comfortably.
- Keep optional theorem, table, math-conversion, and diagram dependencies out of
  the core template, update the optional CeTZ integration to 0.5.2, and document
  the Typst 0.15 compatibility boundary.
- Replace public sample authors, affiliations, bibliography records, studies,
  data, and results with explicitly fictional material.
- Expand the README with title-mode selection, a first-edit workflow,
  bibliography guidance, common recipes, and troubleshooting.
- Replace the legacy release actions with a workflow that validates the package
  version, compiles both examples, builds a complete archive, and publishes
  through the repository-scoped GitHub token.

## [0.9.1]

- Rename all snake_case variables to kebab-case for consistency.

## [0.9.0]

- Reworked the cover page layout with wider front matter, consistent spacing, and left-aligned footnotes.
- Added layout controls for author grids and typography (`author_columns`, `author_alignment`, `cover_*`, `inline_*`, `body_*`, `frontmatter_gap`).
- Tuned default line and paragraph spacing, including additional lead beneath level-one headings for better readability.
