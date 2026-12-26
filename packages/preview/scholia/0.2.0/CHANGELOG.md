# Changelog

## 0.2.0

- Expand inline equations containing stacked fractions (`math.frac`) to glyph
  bounds (`top-edge: "bounds"`, `bottom-edge: "bounds"`) when active text edges
  are at Typst's defaults, preventing line-to-line collisions while leaving
  display equations and explicit `text` edge overrides untouched.
- Default tables to ragged-right alignment (`show table: set par(justify: false)`)
  so justified body prose does not stretch narrow cells.
- Propagate `fonts:` overrides through `active-fonts` state across every
  component (`cover`, headings, headers, footers, `note`, `whisper`, `sidenote`,
  `recall`, `TODO`, `knot-style`, `label-it`, `proof`, `block-head`, `trigger`,
  `yourturn`, `answer`, and `solution`), supporting single font strings, Typst
  font descriptor dictionaries `(name: ..., covers: ...)`, and fallback arrays.
- Render level-2 (`==`) and level-3 (`===`) headings as true run-in headings
  when followed by an inline paragraph (preserving labels, `outline()` entries,
  numbering, `heading.offset`, `#set` scopes, and downstream `#show heading`
  priority, while falling back to standalone sticky blocks before non-paragraph
  elements) and make `frame` figures breakable across pages.
- Add `layout: "marginalia" | "wide" | "workbook"`, `margin`, and `header`
  options on `scholia`, degrading `sidenote` and `recall` to bordered aside
  blocks when the marginalia side column is disabled.
- Expose `title:` on `yourturn` and add `answer` and `solution` aliases for
  workbook scaffolds.
- Unify package author metadata to `EY2234 <@Eryc123Y>` in `typst.toml`.

## 0.1.0

- Initial Typst Universe release: STEM study-notes template with light and dark
  palettes, `notes` and `book` prose presets, twelve section-tied `frame-it`
  theorem knots (`theorem`, `lemma`, `proposition`, `corollary`, `conjecture`,
  `claim`, `definition`, `axiom`, `assumption`, `notation`, `example`, and
  `remark`), `marginalia` side notes and `recall` prompts, `fillin` blanks,
  `TODO` proof gaps, and `yourturn` active-recall workspaces.
