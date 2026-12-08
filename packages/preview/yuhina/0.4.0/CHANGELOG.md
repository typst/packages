# Changelog

All notable changes to yuhina are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## Versioning

yuhina follows [Semantic Versioning](https://semver.org/). The public API consists of the names exported by `lib.typ` and their parameters, as listed in the README; everything under `src/` that `lib.typ` does not export is internal and may change at any time.

Before 1.0.0:

- Breaking changes (removing or renaming a public name, changing a parameter or a default output) bump the minor version, e.g. 0.1.0 → 0.2.0.
- New features that keep existing documents working also bump the minor version.
- Bug fixes bump the patch version, e.g. 0.1.0 → 0.1.1.

From 1.0.0 on, breaking changes bump the major version, new features the minor version, and bug fixes the patch version.

Changes in how a document looks, such as a different fallback font or heading number, are listed under "Changed" even when no name or parameter changes.

## [0.4.0] - 2026-12-07

### Added

- `page`, `text`, `par`, `footnote` and `heading` for `common-style`: dictionaries passed on to the rule of the same name, e.g. `par: (first-line-indent: 2em)` or `footnote: (size: 9pt, line-height: 12pt)`. Unknown keys are an error. Templates such as flamegold no longer need to apply the rules one by one to change these settings.
- `weight` and `sizes` for `heading-style`: the heading weight (default `"bold"`) and an array of sizes per level, e.g. `(18pt, 14pt)` for journals that set headings in regular Kai at fixed sizes. Sizes are show-set rules, so later `show heading` rules that rewrite a heading still get them.
- macOS support: `--input USE_MAC=1` limits the font lists to Times New Roman, Arial, Songti TC, Heiti TC and BiauKaiTC (downloaded in Font Book), plus the bundled Libertinus Serif. PingFang TC is not used, because Typst cannot read the format macOS 15 and later store it in.

### Changed

- **Breaking (output):** `ref-style` now prints references to footnotes as "註" plus the note's number, e.g. `@fn` gives "註5" and `@fn[前揭註]` gives "前揭註5", instead of Typst's superscript marker, which reads like another footnote in Chinese text. Moved from flamegold so that every template gets it.
- Without a flag, the font lists now include Songti TC, Heiti TC and BiauKaiTC after the Windows fonts and before the Linux fallbacks, so documents on macOS use these fonts. On Windows and Linux without a flag, each causes one more `unknown font family` warning.
- Songti TC counts as a CJK font with a real bold face, so it gets no fake bold when it is the first CJK font in the list.

### Fixed

- A font flag with an unrecognized value, such as `--input USE_LINUX=yes`, is now an error. It used to be ignored silently, leaving the full font lists in place. Accepted values are `1`, `true`, `0` and `false`, in any case.
- `document-style` (and so `common-style`) no longer fails with "expected string, found content" when an author's name is content, such as `(name: [張三])`, which `title-block` already accepted. Names are converted to plain text for the PDF metadata, and authors without a name are left out.
- `footnote-style` no longer lets a wide footnote marker, such as a four-digit number or a run of asterisks, run into the footnote text. The marker column stays 1.25em wide and only grows, to the marker's width plus 0.2em, when the marker does not fit; footnotes numbered up to 999 keep their current layout.

## [0.3.0] - 2026-12-01

### Added

- `size` and `line-height` for `footnote-style`, for journal styles that specify footnotes as a font size plus a minimum line height (e.g. 9pt on 12pt).

### Changed

- The minimum compiler version is now Typst 0.15.0 instead of 0.15.1; yuhina needs nothing from the 0.15.1 patch release.
- **Breaking:** `ref-style` no longer takes `large`. It tells from each heading's numbering whether the "Ch. 1" level is present, so it can no longer disagree with `heading-style`. Remove `large:` from any `ref-style.with(...)` call.
- References to headings that were renumbered after `heading-style`, e.g. with `set heading(numbering: "1.1")`, now use Typst's default format instead of a yuhina path that did not match the printed number.
- In footnote text, a line break in the source right after a Chinese character or full-width punctuation mark no longer prints a space, so citations can be written one per line (moved from flamegold). Line breaks inside elements such as `strong` or `emph` are not affected.

## [0.2.0] - 2026-11-27

Tagged in the repository but not published to Typst Universe; its changes first ship there in 0.3.0.

### Added

- `hfn` for footnotes inside headings. A plain `footnote` in a heading is copied into the outline, which prints it again at the bottom of the page and shifts every later footnote number; `hfn` prints nothing in the outline. It relies on `heading-style` (included in `common-style`).

## [0.1.0] - 2026-11-23

Initial release.

### Added

- Font lists `font-song`, `font-hei`, `font-kai`, `font-yuan` and `font-fsong`, preferring the Windows/Office fonts common in Taiwan and falling back to Libertinus and Noto CJK TC.
- `--input USE_WIN=1` and `--input USE_LINUX=1` to keep only the fonts of one platform and avoid `unknown font family` warnings.
- Real bold for CJK fonts that ship a bold face and fake bold (via cuti) for those that do not.
- Inline styles `keyword` and `inquote`; `title-block` and `normalize-authors` for title and author blocks.
- Typesetting rules that can be applied one by one: `document-style`, `page-style`, `text-style`, `par-style`, `quote-style`, `list-style`, `figure-style`, `footnote-style`, `heading-style` and `ref-style`; `common-style` applies all of them.
- Six heading levels numbered 壹、一、(一)、1.、(1)、①, with an optional chapter level "Ch. 1" (`large: true`).
- Centered level-1 headings, numbered or not, and a space below every heading equal to the paragraph spacing, so that a heading followed directly by another heading is spaced like one followed by body text.
- Cross-references to headings that print the full heading path, e.g. 見壹、二、(三).
- `plain-links` to drop link styling from the rest of the document.

[0.4.0]: https://github.com/zhenhuang-tw/yuhina/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/zhenhuang-tw/yuhina/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/zhenhuang-tw/yuhina/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/zhenhuang-tw/yuhina/releases/tag/v0.1.0
