# Changelog

## 0.2.0

- Restore the original Metropolis frame for `vibrant`: teal title bars,
  vertically centered content, progress footer, and matching cover, section,
  and focus slides. The other four themes retain their existing appearance.
- Check vibrant heading contrast, typography overrides, reveals, and cover dates.
- Upgrade `callout` with `primary` and `secondary` kinds, custom `color`, outer
  hairline borders, `compact` list spacing, and `size` overrides, and add
  `highlight-col` target-column emphasis to `data_table`.
- Add pure-Typst talk gadgets to `deck.gadgets`: `compare_table`, `avatar`,
  `avatar_chip`, `term`, `rlink`, `hl`, `say`, `cite_note`, `stacked_bar`,
  `fit_height`, and `qr_card`.
- Add opt-in palette-aware dialogue builders via `chat-gadgets` returning `chat`,
  `msg`, and `chat_sys`.
- Accept `font` in `setup(...)`, add `fonts.linux`, `fonts.macos`, and
  `fonts.cjk_macos` presets, support `--input font=...` in the starter and
  gallery, and add `--font-path` plus local `DejaVu Sans` discovery to
  `tests/check.py`.

## 0.1.0

Initial standalone release, extracted from sci-brain's `write-slides` library.

- Five coordinated themes and nine reusable slide layouts.
- Figure, table, statistics, theory, conclusion, and annotation components.
- Per-deck text sizes and individual typography overrides.
- Six-slide starter, full component gallery, and API documentation.
- Headers and footers with quiet defaults; author-provided capitalization.
- Validation on Typst 0.14.0 and 0.15.1, including all five themes at 20, 22,
  and 24 pt for the starter.
