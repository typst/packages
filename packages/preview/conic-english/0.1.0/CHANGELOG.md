# Changelog

## 0.1.0 — 2026-12-04

First public release.

- Question types: multiple choice (3 or 4 options), pronunciation / stress, error identification
  (`#g[...]` with A–D labels), sentence arrangement, True / False / Not given, matching,
  word completion, sentence rewriting, essay, and grouped items (passages, notices, leaflets, listening).
- Correct option marked by wrapping it in `True(...)`; optional per-exam-code option shuffling
  (`de-anh(tron-pa: true)`, `khoa-pa: true` to keep a question's order).
- One source → four outputs via `--input ho-so=`: `dethi` (student paper), `loigiai` (answers +
  explanations), `dapan` (answer key only), `beamer` (16:9 slides, one question per slide).
- Automatic answer table (`#bang-dap-an()`), page footer "Trang x / y – Mã đề …".
- Compact A4 layout: Times New Roman 10.5 pt, narrow margins (a 40-question test fits on 4 pages).
- Slides: blanks of questions already shown keep their answers filled in the passage.
- `de-anh(co-chu:, gian-dong:)`: adjustable font size and line-spacing factor to fit a test onto fewer pages.
- `#bien[...]` markup command: text of a sign / short notice printed bold inside a frame
  (for "What does the sign say?" questions).
