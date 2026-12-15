# crisp-econ

A clean, classic economics working paper template following American Economic Association (AEA) and standard economics working-paper conventions, ported faithfully from [`hchulkim/econ-paper-template`](https://github.com/hchulkim/econ-paper-template).

![First page of the crisp-econ economics working paper template](thumbnail.png)

## Features

- Classic US Letter layout (`1 in` margins, `10.909 pt` Palatino-style serif body text, `1.2` line spacing, `17 pt` paragraph indentation, and centered Arabic page numbers).
- Full title page with title footnote (`*`), horizontal or vertical author/affiliation blocks with symbolic acknowledgements (`†`, `‡`, ...), optional link to latest version, last-updated date, inset abstract, keywords, optional JEL codes, and a one-flag `blinded` mode for anonymous referee review.
- Built-in original MIT-licensed economics author-year CSL stylesheet (`src/econ.csl`) matching standard economics bibliography conventions (with `chicago-author-date` or any custom CSL also supported).
- Restrained cyan (`#00ADEF`) hyperlinks, cross-references (coloring only reference numbers and citation author-year text), and serif-styled URLs/DOIs.
- Publication-ready `booktabs-table` helper (`top-rule`, `mid-rule`, `bottom-rule`, `cmid-rule`), `table-note` / `figure-note`, `supplementary-heading` for Appendix / Supplementary sections, language-tagged `#F1F3F5` shaded code blocks, and zero-dependency native cross-referenceable theorem/proof environments.
- Zero external package dependencies and built for Typst `0.15`.

## Getting Started

### Using the Typst CLI

Initialize a new working paper project from Typst Universe:

```bash
typst init @preview/crisp-econ:0.1.0 my-paper
cd my-paper
typst compile main.typ
```

### Using the Typst Web App

Click **Start from template** on [typst.app](https://typst.app/) and search for **`crisp-econ`**.

### Minimal Example

```typ
#import "@preview/crisp-econ:0.1.0": *

#show: econ-paper.with(
  title: [Dynamic Effects of Local Industrial Policy],
  authors: (
    (
      name: "Jane Economist",
      affiliations: ((department: "Department of Economics", name: "Example University"),),
    ),
  ),
  date: "December 14, 2026",
  abstract: [This paper estimates dynamic treatment effects using panel microdata.],
  keywords: ("Industrial Policy", "Econometrics"),
)

= Introduction

We evaluate a staggered regional policy using an event-study design.
```

## Configuration Reference

### `econ-paper` Parameters

| Parameter | Default | Description |
|---|---|---|
| `title` | `none` | Paper title (content or string). |
| `title-footnote` | `none` | Optional footnote attached to the title (`*`). |
| `authors` | `()` | Array of author dicts: `(name: ..., affiliations: (...), note: none)`. Each affiliation can be a string/content or `(department: ..., name: ...)`. |
| `author-format` | `"horizontal"` | Author layout on title page: `"horizontal"` (side-by-side) or `"vertical"` (stacked). |
| `date` | `none` | Date string, content, `auto` (today), or `none` shown on the title page. |
| `date-prefix` | `"Last updated "` | Prefix printed before `date`. |
| `article-url` | `none` | Optional URL to the latest version of the working paper. |
| `article-url-label` | `"Link to Latest version"` | Display label for `article-url`. |
| `abstract` | `none` | Abstract content. |
| `keywords` | `()` | Array, string, or content block of keywords. |
| `jel-codes` | `()` | Optional array, string, or content block of JEL classification codes (omitted when empty). |
| `blinded` | `false` | If `true`, hides authors, affiliations, acknowledgements, URL, and date for blind peer review. |
| `indent` | `true` | Enables first-line paragraph indentation (`16.936 pt`). |
| `line-spacing` | `1.2` | Body line-spacing multiplier matching LaTeX `\spacingset{1.2}`. |
| `paper` | `"us-letter"` | Page size (`"us-letter"`, `"a4"`, etc.). |
| `margin` | `1in` | Page margins. |
| `font` | `("TeX Gyre Pagella", "Palatino", "P052", "Libertinus Serif")` | Body text font fallback chain. |
| `math-font` | `("Latin Modern Math", "New Computer Modern Math")` | Math font fallback chain (uses `stylistic-set: 6` with New Computer Modern Math for classic calligraphic glyphs). |
| `mono-font` | `("TeX Gyre Cursor", "Nimbus Mono PS", "Courier New", "DejaVu Sans Mono")` | Monospace font fallback chain for code blocks. |
| `link-color` | `rgb("#00ADEF")` | Color for internal cross-reference numbers. |
| `cite-color` | `rgb("#00ADEF")` | Color for citation author-year text. |
| `url-color` | `rgb("#00ADEF")` | Color for external URLs and DOIs. |
| `bibliography-style` | `auto` | Uses the bundled MIT economics author-year CSL (`src/econ.csl`) by default; pass `"chicago-author-date"` or any valid CSL style/path to override. |

### Helper Functions & Environments

- **`supplementary-heading(title)`**: Centered all-caps bold heading (`APPENDIX`, `SUPPLEMENTARY`, etc.) matching economics appendix sections without suppressing indentation of the following paragraph.
- **`booktabs-table(columns: auto, align: auto, inset: auto, column-gutter: 11.955pt, row-gutter: 0pt, stroke: none, ..args)`**: Publication-quality three-line tables that automatically inject outer top/bottom rules (`0.868 pt`) and a mid rule (`0.542 pt`) below `table.header` with booktabs vertical padding.
- **`top-rule(stroke: 0.868pt + black, ..args)`**, **`mid-rule(stroke: 0.542pt + black, ..args)`**, **`bottom-rule(stroke: 0.868pt + black, ..args)`**, **`cmid-rule(stroke: 0.325pt + black, ..args)`**: Explicit horizontal rules for multi-panel tables.
- **`table-note(body, width: 100%)`**, **`figure-note(body, width: 100%)`**: Single-spaced explanatory notes below tables and figures.
- **Theorem & Proof Blocks**: `theorem`, `proposition`, `lemma`, `corollary`, `assumption`, `definition`, and `remark` (accepting `title: none`, `numbered: true`, `body`; cross-referenceable via `<label>` / `@label`), plus `proof(title: none, qed: sym.square.stroked, body)`.

Example with bibliography and appendix:

```typ no-run
#import "@preview/crisp-econ:0.1.0": *

#show: econ-paper.with(title: [Example Paper])

= Introduction
As shown by #cite(<acemoglu2001>, form: "prose") and @card1994, institutions matter.

#bibliography("bibliography.bib")

#pagebreak()
#supplementary-heading[Appendix]
Supplemental derivations and robustness tables follow here.
```

## Fonts & Bibliography

- **Out-of-the-box compilation:** `crisp-econ` falls back cleanly to Typst's embedded fonts (`Libertinus Serif`, `New Computer Modern Math`, and `DejaVu Sans Mono`), so it compiles immediately on both the Typst CLI and Typst Web App without extra downloads.
- **Exact Palatino + Latin Modern LaTeX look:** Install **TeX Gyre Pagella**, **Latin Modern Math**, and **TeX Gyre Cursor** (included with TeX Live and pre-installed on Typst Web App) for 1:1 visual parity with classic LaTeX/Palatino economics papers.
- **Citations:** Use `@key` for parenthetical citations `(Author, Year)` and `#cite(<key>, form: "prose")` for textual citations `Author (Year)`.

## License & Attribution

This package is dual-licensed under **`MIT AND MIT-0`**:

- **Package code** (`lib.typ`, `src/*`, including the original `src/econ.csl` stylesheet) is licensed under the **MIT License**.
- **Template files** (`template/*`) are licensed under **MIT No Attribution (MIT-0)**, so you can freely edit, publish, and distribute papers initialized from this template without restriction or attribution requirements.

Layout design and typographic specifications are ported from [`hchulkim/econ-paper-template`](https://github.com/hchulkim/econ-paper-template) (MIT License, by Hyoungchul Kim and Wooyong Park), which builds upon [`quarto-journals/jasa`](https://github.com/quarto-journals/jasa) (MIT License). `src/econ.csl` is an original MIT-licensed CSL 1.0.2 stylesheet implementing standard economics author-year formatting conventions.
