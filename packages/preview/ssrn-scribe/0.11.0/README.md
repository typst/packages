# SSRN Scribe

SSRN Scribe is a dependency-light Typst template for working papers, preprints,
and general academic manuscripts. Its defaults follow the conventional SSRN
working-paper pattern: an unnumbered title page, centered author metadata and
abstract block, 12pt Times-style body typography with indented paragraphs,
STIX Two Math, booktabs tables, Chicago author-date references, monochrome
output, and one-inch margins.

All authors, institutions, studies, data, and results in the repository examples
are fictional.

## Preview

### Separate title page

[![Working-paper title page](screenshots/paper-title.png)](screenshots/paper-title.png)

### Manuscript body

[![Working-paper body](screenshots/paper-body.png)](screenshots/paper-body.png)

### Compact inline-title variant

[![Inline-title working paper](screenshots/paper-brief.png)](screenshots/paper-brief.png)

## Choose a title mode

| Use case | Setting | Result |
| --- | --- | --- |
| Working paper, preprint, or review manuscript | `maketitle: true` | Unnumbered title page followed by the manuscript body starting on page 1 |
| Short paper, note, handout, or internal draft | `maketitle: false` | Compact title block at the top of page 1 (numbered 1) |

The title mode changes only the front matter. Body typography and heading
numbering remain consistent.

## Quick start

Create a project from Typst Universe:

```bash
typst init @preview/ssrn-scribe:0.11.0
cd ssrn-scribe
typst compile main.typ
```

The generated project contains:

```text
ssrn-scribe/
├── main.typ   # working-paper starter with equation, table, bibliography, and appendix
├── refs.bib   # fictional starter bibliography
└── extra.typ  # optional theorem, tablem, and CeTZ diagram helpers
```

The core template exports `paper`, `appendix`, and `table-note` with zero
external package dependencies. `extra.typ` is only loaded when you import it
explicitly.

During editing, rebuild automatically with:

```bash
typst watch main.typ
```

### First edit checklist

1. Replace the placeholder title, author fields, abstract, and keywords in
   `main.typ`.
2. Choose separate or inline title mode with `layout.maketitle`.
3. Write the manuscript with ordinary Typst headings, equations, and figures.
4. Replace the fictional entries in `refs.bib` with your own bibliography.
5. Compile and inspect the title page, first body page, heading hierarchy,
   equations, tables, references, and appendix.

## Minimal example

```typst
#import "@preview/ssrn-scribe:0.11.0": paper, appendix, table-note

#show: paper.with(
  meta: (
    title: [Your Paper Title],
    authors: (
      (name: "Your Name", affiliation: "Your Institution"),
    ),
    abstract: [State the question, method, main result, and contribution.],
    keywords: [Keyword one, Keyword two],
  ),
  layout: (
    maketitle: true,
    preset: "default",
  ),
)

= Introduction
Your paper starts here.
```

Typst passes the remaining document body to `paper.with(...)` automatically.

## Recommended manuscript workflow

- Keep title-page and document metadata in `meta`.
- Keep typography and font overrides in `theme`.
- Keep page geometry, spacing, and manuscript options in `layout`.
- Write the manuscript body after `#show: paper.with(...)`, and switch to
  `#show: appendix` at the start of appendix sections.
- Import `extra.typ` only when the paper needs theorem, `tablem`, or CeTZ
  diagram helpers.

Start from the defaults and override only settings required by a venue or
submission stage. This makes later migrations easier than copying individual
font and spacing rules into the manuscript.

## Configuration model

Settings are grouped by purpose so the starter stays memorable:

| Group | Use it for |
| --- | --- |
| `meta` | Title, subtitle, short title, authors, date, draft note, abstract, keywords, JEL codes, acknowledgments, language/region, and bibliography |
| `theme` | Body, heading, and math fonts, language/region, semantic colors, and type sizes |
| `layout` | Title-page mode, paper size, margins, header, heading numbering, line spacing, line numbers, table style, figure spacing, bibliography pagebreak, author grid, and rhythm preset |

### Author fields

Each author accepts `name` and optional `department`, `affiliation`, `email`, and
`note` fields. A `note` becomes a symbol title-page footnote, while body
footnotes restart at `1`.

### PDF metadata

SSRN Scribe automatically populates PDF `title`, `author`, and `keywords`
metadata from `meta` as plain text. Rich Typst content in titles or keywords
is converted safely without compilation errors.

### Bibliography

Typst accepts BibLaTeX `.bib` files and Hayagriva `.yaml` files. SSRN Scribe
sets `"chicago-author-date"` and title `"References"` as Typst `set` rules, so
both `meta.bibliography` and a manual `#bibliography(...)` inherit them while
explicit `style:` or `title:` arguments still win:

```typst
meta: (
  bibliography: bibliography("refs.bib"),
)
```

Use citation keys normally in the document:

```typst
Prior work motivates the scheduling rule @keller2024.
```

By default, `meta.bibliography` starts on a new page in cover mode and continues
on the same page in inline mode (`layout.bibliography-pagebreak: auto`). If the
body calls `#show: appendix`, references are placed automatically once before
the appendix.

## Default working-paper design

The defaults deliberately avoid a branded or editorial look. They follow the
monochrome Times working-paper convention used across economics, law, business,
and social-science papers distributed through SSRN.

| Role | Default |
| --- | --- |
| Body font | `Times New Roman`, 12pt (`B`); `Libertinus Serif` fallback |
| Heading font | Follows body font; H1 `1.2B` bold, H2 `1.05B` bold, H3 `1B` italic |
| Title block | Centred title (`1.6B` bold; `1.45B` inline) and subtitle (`1.15B`); wrapped lines are balanced, and the subtitle gap counts from the title's descenders |
| Math font | `STIX Two Math`; `New Computer Modern Math` fallback |
| Equation numbering | `(1)` right-aligned; `@eq` references render `(1)` as links |
| Main text and headings | `#111111` |
| Muted metadata | `#444444` |
| Links | Black, preserving grayscale output |
| Rules | Neutral gray `#8a8a8a` |
| Paper and margins | A4 with 2.54cm margins on all sides |
| Line spacing | `"single"` (~`1.3B` baseline distance); `"onehalf"` (~`1.5B`) and `"double"` (~`2.0B`) available |
| Paragraphs | `1.5em` first-line indent (none after headings/blocks), no extra gap (defaults to `body-line-leading + 0.18em` when `body-first-line-indent` is `0em`), justified, English hyphenation (configurable via `lang` / `region`) |
| Lists and quotes | List and enum text lines up with the `1.5em` paragraph indent; block quotes add `0.25B` to the paragraph spacing above and below |
| Footnotes | 30% `0.5pt` rule, `0.83B` single-spaced entries, `0.5em` gap |
| Tables and figures | Booktabs rules (`0.8pt` top/bottom, `0.5pt` under header, no vertical rules), unjustified non-splitting cells, table captions on top, figure captions below, `0.92B` bold labels, `1.5B` vertical spacing (`layout.figure-spacing` or preset rhythm) |
| Bibliography | `chicago-author-date`, `"References"`, `0.95B` single-spaced with `0.6B` spacing between entries |

Semantic theme values can be overridden together:

```typst
#let theme = (
  font: ("Times New Roman", "Libertinus Serif"),
  heading-font: ("Times New Roman", "Libertinus Serif"),
  math-font: ("STIX Two Math", "New Computer Modern Math"),
  body-size: 12pt,
  text: rgb("#111111"),
  heading: rgb("#111111"),
  muted: rgb("#444444"),
  accent: rgb("#111111"),
  rule: rgb("#8a8a8a"),
)
```

The main type-size overrides are `body-size`, `title-size`, `subtitle-size`, and
`author-size`.

## Layout options

Common layout keys are:

| Key | Purpose | Default |
| --- | --- | --- |
| `preset` | Coordinated rhythm: `"compact"`, `"default"`, or `"relaxed"` | `"default"` |
| `maketitle` | Put front matter on an unnumbered title page | `true` |
| `paper` | Any Typst paper name (e.g., `"a4"`, `"us-letter"`) | `"a4"` |
| `margin` | Page margin | `(left: 2.54cm, right: 2.54cm, top: 2.54cm, bottom: 2.54cm)` |
| `header` | Running header: `auto` (uses `meta.short-title`), `none`, or custom `content`/`context` (hidden on cover and inline page 1) | `auto` |
| `heading-numbering` | Section heading numbering pattern (e.g., `"1.1"`, `"I.A"`) or `none` | `"1.1"` |
| `line-spacing` | Body line spacing: `"single"`, `"onehalf"`, or `"double"` | `"single"` |
| `line-numbers` | Continuous left-margin line numbers on body pages (never on cover or inline page 1) | `false` |
| `table-style` | Default table styling: `"booktabs"` or `"plain"` | `"booktabs"` |
| `figure-spacing` | Vertical spacing above and below table, image, and raw figures | `1.5B` (`1.1B` compact, `1.8B` relaxed) |
| `bibliography-pagebreak` | Pagebreak before `meta.bibliography`: `auto`, `true`, or `false` | `auto` |
| `author-columns` | Override the automatic 1–3 column author grid | `none` |
| `author-alignment` | Align each author block | `center` |
| `cover-text-width` | Width of the centred abstract block | `86%` |
| `body-line-leading` | Explicit override for body line leading (beats `line-spacing`) | `0.64em` at default preset |
| `body-paragraph-spacing` | Explicit override for spacing between body paragraphs | equals `body-line-leading` (`+ 0.18em` when indent is `0em`) |
| `body-first-line-indent` | First-line paragraph indent | `1.5em` |
| `body-start-gap` | Vertical gap before body content (`0pt` emits no spacer before post-`paper` page rules) | `6pt` (`4pt` compact, `8pt` relaxed) |
| `body-text-spacing` | Word spacing | `100%` |

`preset` is also accepted as a top-level argument, matching modernpro-cv and
modernpro-coverletter.

Each preset scales title-page spacing, author rows, front matter, single-spaced
body leading, figure spacing, and the space above and below all three heading
levels with `B`. Footnotes, captions, tables, the abstract, and references remain
single-spaced in every `line-spacing` mode.

Language and regional hyphenation can be set in `meta` or `theme` via `lang`
(default `"en"`) and `region` (default `none`, e.g., `"GB"` or `"US"`).

## Optional advanced helpers

The generated `extra.typ` file provides restrained theorem/proof environments,
`eq`, `treemap`, `tablem`, and CeTZ diagram utilities. Enable it only in papers
that need those features:

```typst
#import "extra.typ": *
#show: great-theorems-init
```

`extra.typ` exports `theorem`, `lemma`, `proposition`, `corollary` (bold label
`"Theorem 1 (Title)."`, italic body), `definition` (bold label, upright body),
`remark` (italic label, upright body, no fill), and `proof` (italic `"Proof."`
label, upright body, right-aligned `∎`), sharing one sequential counter with
`1B` vertical spacing and no background fills.

Earlier starters can still use their table, rule and span helpers. The bundled
`extra.typ` implements these with native Typst tables. If your paper uses
third-party callbacks such as `map-cells`, keep its original local `extra.typ`
when updating the paper template.

The full [`example.typ`](example.typ) demonstrates theorem, proposition, proof,
booktabs table with `table-note`, and bibliography usage. The smaller
[`example-brief.typ`](example-brief.typ) uses only the core template in inline
mode.

## Common recipes

### Double spacing for journal submission

```typst
layout: (
  line-spacing: "double",
)
```

Use `"onehalf"` for 1.5× spacing. Footnotes, captions, tables, the abstract,
and references automatically stay single-spaced.

### Add continuous line numbers

```typst
layout: (
  line-numbers: true,
)
```

Line numbers render in the left margin at `0.75B` muted and never appear on the
cover page or on page 1 in inline mode.

### Add or customize a running head

```typst
meta: (
  short-title: [Queue-aware Scheduling for Shared Equipment],
)
```

By default (`layout.header: auto`), `short-title` renders centred in `0.85B`
muted italic on body pages only (never on the cover or on page 1 in inline
mode), while page numbers stay at the bottom centre. Pass `layout.header` to
supply arbitrary `content`/`context` directly (still auto-hidden on cover and
inline page 1), or `layout: (header: none)` to disable the header:

```typst
layout: (
  header: context {
    align(right, text(size: 0.85em, style: "italic")[Draft — Page #here().page()])
  },
)
```

### Customize heading numbering and locale

```typst
meta: (
  lang: "en",
  region: "GB",
)
layout: (
  heading-numbering: none, // or e.g. "I.A"
)
```

### Add a draft note

```typst
meta: (
  date: "November 2026",
  draft-note: [Preliminary draft — comments welcome.],
)
```

### Use US Letter paper

```typst
layout: (
  paper: "us-letter",
)
```

### Add an appendix and place references before it

```typst
#import "@preview/ssrn-scribe:0.11.0": paper, appendix

#show: paper.with(
  meta: (
    title: [Your Paper Title],
    bibliography: bibliography("refs.bib"),
  ),
)

= Introduction
Main text citing @keller2024. See @app-proofs for the derivation.

#show: appendix

= Proofs and Auxiliary Tables <app-proofs>
The derivation uses the same assumptions as the main text.
```

When `meta.bibliography` is set and `#show: appendix` is called, references are
rendered once before the appendix automatically. Appendix headings use `"A"` /
`"A.1"` with supplement `"Appendix"`, figures and tables number `"A1"` / `"B1"`
(resetting in each appendix section), and equations number `"(A1)"`. Use
`#show: appendix.with(pagebreak: false)` to keep the appendix on the current
page, or `layout.bibliography-pagebreak: false` to keep references on the same
page.

### Add table notes or restore plain grid tables

A note starts at the table’s left edge and wraps to its width.

```typst
#import "@preview/ssrn-scribe:0.11.0": paper, table-note

#figure(
  kind: table,
  caption: [Baseline estimates.],
)[
  #table(
    columns: 3,
    align: (left, right, right),
    table.header([*Model*], [*Estimate*], [*Std. Error*]),
    [Baseline], [0.42], [0.09],
  )
  #table-note[Notes: Standard errors in column 3 are clustered by facility.]
]
```

To restore a full plain grid instead of booktabs rules, either set
`layout: (table-style: "plain")` or add `#set table(stroke: 0.5pt)` in your
document.

### Override the math font

```typst
theme: (
  math-font: ("New Computer Modern Math",),
)
```

### Use an inline title

```typst
layout: (
  maketitle: false,
)
```

### Set two author columns

```typst
layout: (
  author-columns: 2,
  author-alignment: center,
)
```

### Add JEL codes and acknowledgments

```typst
meta: (
  JEL: [C61, C63],
  acknowledgments: [Add acknowledgments here.],
)
```

### Prepare a roomier review copy

```typst
layout: (
  preset: "relaxed",
)
```

## Legacy flat API

Older documents can continue to pass flat arguments such as `title`, `authors`,
`font`, `fontsize`, `body-line-leading`, `body-paragraph-spacing`, and
`maketitle` directly to `paper`. Explicit user values continue to win over new
defaults. New documents should use `meta`, `theme`, and `layout`.

If grouped and flat values are mixed, grouped values win. This lets existing
documents migrate one group at a time without changing their content.

## Troubleshooting

- **Missing-font warnings (`unknown font family`):** Typst warns for every
  uninstalled font family listed in a fallback tuple, even when a fallback
  succeeds. On Linux or CI environments without `Times New Roman` or
  `STIX Two Math`, install those fonts or override `theme.font`,
  `theme.heading-font`, and `theme.math-font` with installed families such as
  `"Libertinus Serif"` and `"New Computer Modern Math"`.
- **Page 1 contains only front matter:** this is the expected
  `maketitle: true` working-paper layout; select `false` for an inline title.
- **An optional helper import fails:** remove the `extra.typ` import when those
  helpers are unused, or update the package versions inside that file.
- **The manuscript feels too tight:** select `preset: "relaxed"` or
  `line-spacing: "onehalf"` before changing individual leading or heading gaps.
- **References do not appear:** pass the constructed bibliography through
  `meta.bibliography` (or place `#bibliography("refs.bib")` in the body) and
  include at least one citation.

## Local development

See the [source repository’s development guide](https://github.com/jxpeng98/Typst-Paper-Template#local-development) for examples and verification commands.

## Release notes

See the [changelog](CHANGELOG.md) for version history.

All people, institutions, studies, and results in the examples are fictional.

## License

This template is released under the MIT License. See [LICENSE](LICENSE).
