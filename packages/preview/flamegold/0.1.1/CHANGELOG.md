# Changelog

All notable changes to flamegold are documented in this file. The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and flamegold follows [Semantic Versioning](https://semver.org/). The public API consists of the names exported by `lib.typ` and their parameters, as listed in the README. Before 1.0.0, breaking changes bump the minor version.

## [0.1.1] - Unreleased

### Fixed

- Subsequent citations now include the title when two works by the same author, first cited in the same footnote, would otherwise look identical (rule 2.14). Previously this only worked for works from the same year.
- Straight quotes in titles are now converted to the quote marks of the source's language. An English title used to get `「」`.
- When two authors share a family name, footnotes now follow the name order set by the CSL style, e.g. "Zimmermann, Frank" (rule 4.1.5).

## [0.1.0] - 2026-12-21

First release.

### Added

- `paper`: a template for Traditional Chinese law papers with a Chinese cover, an optional English cover, abstracts, keywords, an outline on its own page and running headers.
- `preset` for `paper`: imitates the layout of a journal, `"NTULJ"` (National Taiwan University Law Journal) or `"TULR"` (Taipei University Law Review), named after the codes in the journals' DOIs. Without it, `paper` uses a generic layout.
- `ncite` and `ncitef`: citations inside a footnote, and footnotes with a single citation.
- Note-style CSL citations from BibLaTeX or CSL-JSON files, processed by a modified copy of citrus 0.2.1 in `lib/citrus`.
- A bibliography grouped by language and, for Chinese sources, by type. `bib-order`, `bib-pagebreak`, `bib-outlined`, `bib-bookmarked` and `list-cases` control its order, placement and contents.
- `keyword`, `inquote`, `hfn` and the font lists `font-song`, `font-hei`, `font-kai`, `font-yuan` and `font-fsong`, re-exported from yuhina 0.4.0.
- A starter paper for `typst init` with `flamegold-minimal.csl`, a minimal version of the 2026 Law Journals Citation Style Guide, both licensed under MIT-0. It covers rules 2.7, 2.8 and 2.14 for Chinese sources and 3.3 and 3.6 for English ones, and does not support other languages.

### Changed

- For users of earlier clones of the repository: the presets `"ntulj"` and `"ntpu"` are now called `"NTULJ"` and `"TULR"`. The old names are an error.
