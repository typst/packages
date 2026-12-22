# beautitled

[![beautitled on Typst Universe](https://img.shields.io/badge/Typst_Universe-v._0.5.2-239dad?labelColor=eee)](https://typst.app/universe/package/beautitled)
[![Full package manual as PDF](https://img.shields.io/badge/Manual-pdf-333333?labelColor=eee)](https://github.com/nathan-ed/typst-package-beautitled/blob/4c0289011a00b6d5a4fd1873cb014539a85eaaa7/docs/manual.pdf)
[![Distributed under the MIT license](https://img.shields.io/badge/License-MIT-333333?labelColor=eee)](LICENSE)

Sleek, print-friendly heading styles for chapters, sections, parts, and tables of contents. Perfect for textbooks, course materials, academic papers, and any document that needs professional heading styles.

## Features

- **3 next-generation styles** - A focused, sleeker collection for new documents
- **19 legacy styles** - Every existing style remains available with unchanged rendering
- **Print-friendly** - All styles use minimal ink (no heavy backgrounds)
- **Fully configurable** - Colors, sizes, spacing, and numbering
- **Styled Table of Contents** - Each style has a matching TOC design
- **Lists of figures and tables** - `beautitled-figures` / `beautitled-tables` in the same TOC look; a native `#outline(...)` works too
- **Optional parts** - LaTeX-like parts above chapters
- **Appendices** - `#beautitled-appendix()` numbers the chapters that follow A, B, C as "Annexe A", "Appendix A", like LaTeX's `\appendix`
- **Page breaks** - Optional automatic page breaks before chapters
- **Multilingual** - Customizable prefixes for any language
- **Native Typst support** - Works with `= Heading` syntax
- **Cross-references** - native `@label` and `beautitled-ref` for labelled heading refs with optional page numbers, on `= Heading <label>` and `#chapter(label: <label>)` alike

## Quick Start

```typst
#import "@preview/beautitled:0.5.2": *

#beautitled-setup(style: "anchor")
#show: beautitled-init

= My Chapter Title
== My Section Title
=== My Subsection Title
```

## Parts

Typst has generic heading levels, but not a dedicated LaTeX-style `\part`.
`beautitled` provides one with `#part[...]`. By default each part gets its own
dedicated page with the title vertically and horizontally centred — matching
LaTeX's default behavior. Every style has its own coherent part renderer.

```typst
#import "@preview/beautitled:0.5.2": *
#part[Foundations]
#chapter[Numbers]
#section[Integers]
```

### Part with image

```typst no-run
#import "@preview/beautitled:0.5.2": *
#part(
  image: image("cover.png", width: 70%),
  image-caption: [A conceptual overview],
  image-position: "below",  // "above" or "below" (default)
)[Advanced Topics]
```

### Disable full-page parts

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(part-fullpage: false)  // global
#part(fullpage: false)[Appendices]       // per call
```

### Native headings as parts

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(enable-parts: true)
#show: beautitled-init

= Foundations
== Numbers
=== Integers
==== Arithmetic
```

## Appendices

`#beautitled-appendix()` starts the appendix, as `\appendix` does in LaTeX.
The chapters that follow are numbered A, B, C… and named with the appendix
word: "Annexe A", "Appendix A", in their headings, the table of contents and
references. Chapter numbering starts again from A.

```typst
#import "@preview/beautitled:0.5.2": *
#show: beautitled-init

= Results
== Measurements

#beautitled-appendix()

= Raw data         // Annexe A : Raw data
== Protocol        // A.1 where the style shows the chapter in section numbers
= Source code      // Annexe B : Source code
```

- **Sections** read A.1, A.2… wherever the chapter appears in section
  numbers: the `academic`, `educational` and `technical` styles,
  `ref-numbering: "full"`, and custom patterns such as
  `section-numbering: "1.1"`.
- **References** say "Annexe A" from anywhere in the document, and a reference
  from the appendix back to a regular chapter still says "Chapitre 2".
- **The word** follows the chapter prefix ("Chapitre" → "Annexe", "Chapter" →
  "Appendix", "Kapitel" → "Anhang"), otherwise the text language. Set it with
  `appendix-prefix` or `beautitled-appendix(prefix: "Annexe")`; `prefix: none`
  leaves the letter alone.
- **The numbering** is `"A"` by default; `numbering: "I"` (or
  `appendix-numbering`) gives Annexe I, II, III.
- **A look of their own:** any `beautitled-setup` option can be given too, and
  applies from there on: `#beautitled-appendix(style: "minimal")`.
- With parts enabled, appendix chapters are the `==` headings; add a
  `#part[Appendices]` before them if you want a part page.

## Available Styles (22)

### Next-generation collection

These are the recommended choices for new documents. They use calmer
typographic contrast, tighter alignment, finer rules, and less decoration.

| Style | Best for | Character |
|-------|----------|-----------|
| `folio` | Essays, books, academic writing | Quiet contemporary editorial typography |
| `terrace` | Reports and course books | Number and title coupled in a tight, lower-set grid |
| `anchor` | Maximum clarity | One axis and one rail bind the label-number tag directly to the title |

`terrace` and `anchor` include curated vertical-spacing profiles and start
chapters on a new page by default. Passing explicit
`chapter-above`, `section-above`, or `chapter-pagebreak` values still wins.

The optional `heading-font` setting is especially effective with these styles:

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(
  style: "anchor",
  heading-font: "Your Sans Font",
)
```

### Legacy collection (unchanged)

The original 19 style names and renderers are retained for output compatibility.

| Category | Style | Description |
|----------|-------|-------------|
| **Original** | `titled` | Boxed sections with floating labels (legacy default) |
| **General** | `classic` | Traditional with underlines |
| | `modern` | Clean geometric with accent |
| | `elegant` | Refined with ornaments |
| | `bold` | Strong left border |
| | `creative` | Student portfolio style |
| | `minimal` | Ultra-clean |
| | `vintage` | Classic book ornaments |
| **Educational** | `schoolbook` | Textbook style |
| | `notes` | Course notes |
| | `clean` | Maximum simplicity |
| **Academic** | `technical` | Documentation |
| | `academic` | Professional academic |
| | `textbook` | Bold numbers, clear hierarchy |
| | `scholarly` | Centered with thin rules |
| | `classical` | Small caps, minimal |
| | `educational` | Left border with numbers |
| | `structured` | Boxed numbers |
| | `magazine` | Editorial style |

## Style Gallery

<table>
  <tr>
    <td align="center"><img src="gallery/styles/folio.png" width="220" alt="folio style: restrained editorial hierarchy with an oversized chapter number"><br><strong>folio</strong></td>
    <td align="center"><img src="gallery/styles/terrace.png" width="220" alt="terrace style: lower-set chapter number and title in a tight two-column grid"><br><strong>terrace</strong><br><em>spacing-first</em></td>
    <td align="center"><img src="gallery/styles/anchor.png" width="220" alt="anchor style: lower-set chapter label number and title bound by a thin vertical rail"><br><strong>anchor</strong><br><em>clarity-first</em></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/titled.png" width="220" alt="titled style: chapter heading with boxed floating label"><br><strong>titled</strong></td>
    <td align="center"><img src="gallery/styles/classic.png" width="220" alt="classic style: traditional heading with underline"><br><strong>classic</strong></td>
    <td align="center"><img src="gallery/styles/modern.png" width="220" alt="modern style: clean geometric heading with accent bar"><br><strong>modern</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/elegant.png" width="220" alt="elegant style: refined heading with ornamental rules"><br><strong>elegant</strong></td>
    <td align="center"><img src="gallery/styles/bold.png" width="220" alt="bold style: strong left border heading"><br><strong>bold</strong></td>
    <td align="center"><img src="gallery/styles/creative.png" width="220" alt="creative style: student portfolio heading"><br><strong>creative</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/minimal.png" width="220" alt="minimal style: ultra-clean heading with no decoration"><br><strong>minimal</strong></td>
    <td align="center"><img src="gallery/styles/vintage.png" width="220" alt="vintage style: classic book heading with ornaments"><br><strong>vintage</strong></td>
    <td align="center"><img src="gallery/styles/schoolbook.png" width="220" alt="schoolbook style: textbook heading with number badge"><br><strong>schoolbook</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/notes.png" width="220" alt="notes style: course notes heading with tab marker"><br><strong>notes</strong></td>
    <td align="center"><img src="gallery/styles/clean.png" width="220" alt="clean style: maximum simplicity heading"><br><strong>clean</strong></td>
    <td align="center"><img src="gallery/styles/technical.png" width="220" alt="technical style: documentation heading with monospace number"><br><strong>technical</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/academic.png" width="220" alt="academic style: professional academic heading with serif"><br><strong>academic</strong></td>
    <td align="center"><img src="gallery/styles/textbook.png" width="220" alt="textbook style: bold numbered heading with clear hierarchy"><br><strong>textbook</strong></td>
    <td align="center"><img src="gallery/styles/scholarly.png" width="220" alt="scholarly style: centered heading with thin rules"><br><strong>scholarly</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/classical.png" width="220" alt="classical style: small caps heading with minimal decoration"><br><strong>classical</strong></td>
    <td align="center"><img src="gallery/styles/educational.png" width="220" alt="educational style: left border heading with large number"><br><strong>educational</strong></td>
    <td align="center"><img src="gallery/styles/structured.png" width="220" alt="structured style: boxed number with indented heading"><br><strong>structured</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/styles/magazine.png" width="220" alt="magazine style: editorial heading with decorative rule"><br><strong>magazine</strong></td>
    <td></td>
    <td></td>
  </tr>
</table>

## Parts Gallery

<table>
  <tr>
    <td align="center"><img src="gallery/parts/parts-folio.png" width="160" alt="folio style full-page part with restrained editorial typography"><br><strong>folio</strong></td>
    <td align="center"><img src="gallery/parts/parts-terrace.png" width="160" alt="terrace style full-page part with a tightly coupled number and title"><br><strong>terrace</strong></td>
    <td align="center"><img src="gallery/parts/parts-anchor.png" width="160" alt="anchor style full-page part with a grouped label number and title beside a fine rail"><br><strong>anchor</strong></td>
    <td></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/parts/parts-1.png" width="160" alt="modern style full-page part page with accent bar and title centred"><br><strong>modern</strong></td>
    <td align="center"><img src="gallery/parts/parts-2.png" width="160" alt="elegant style full-page part page with ornamental rules and small caps"><br><strong>elegant</strong></td>
    <td align="center"><img src="gallery/parts/parts-3.png" width="160" alt="titled style full-page part page with boxed border"><br><strong>titled</strong></td>
    <td align="center"><img src="gallery/parts/parts-4.png" width="160" alt="scholarly style full-page part page with thin horizontal rules"><br><strong>scholarly</strong></td>
  </tr>
</table>

## TOC Style Gallery

<table>
  <tr>
    <td align="center"><img src="gallery/toc/toc-folio.png" width="200" alt="Table of contents in folio style with restrained editorial rules and a fixed page column"><br><strong>folio</strong></td>
    <td align="center"><img src="gallery/toc/toc-terrace.png" width="200" alt="Table of contents in terrace style using a strict leader-free alignment grid"><br><strong>terrace</strong></td>
    <td align="center"><img src="gallery/toc/toc-anchor.png" width="200" alt="Table of contents in anchor style with railed chapter groups and circled page markers"><br><strong>anchor</strong></td>
    <td></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/toc/toc-titled.png" width="200" alt="Table of contents in titled style with floating chapter labels"><br><strong>titled</strong></td>
    <td align="center"><img src="gallery/toc/toc-classic.png" width="200" alt="Table of contents in classic style with dot leaders"><br><strong>classic</strong></td>
    <td align="center"><img src="gallery/toc/toc-modern.png" width="200" alt="Table of contents in modern style with accent bar"><br><strong>modern</strong></td>
    <td align="center"><img src="gallery/toc/toc-elegant.png" width="200" alt="Table of contents in elegant style with ornamental rules"><br><strong>elegant</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="gallery/toc/toc-bold.png" width="200" alt="Table of contents in bold style with left border"><br><strong>bold</strong></td>
    <td align="center"><img src="gallery/toc/toc-minimal.png" width="200" alt="Table of contents in minimal style with clean layout"><br><strong>minimal</strong></td>
    <td align="center"><img src="gallery/toc/toc-scholarly.png" width="200" alt="Table of contents in scholarly style with centered titles"><br><strong>scholarly</strong></td>
    <td align="center"><img src="gallery/toc/toc-simple.png" width="200" alt="Table of contents in simple style"><br><strong>simple</strong></td>
  </tr>
</table>

## Configuration

### Full Parameter Reference

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(
  // Style
  style: "titled",              // Style name

  // Colors
  primary-color: rgb("#2c3e50"),
  secondary-color: rgb("#7f8c8d"),
  accent-color: rgb("#2980b9"),

  // Font sizes
  part-size: 24pt,
  chapter-size: 18pt,
  section-size: 14pt,
  subsection-size: 12pt,
  subsubsection-size: 11pt,

  // Keep each title on the same page as the text that follows it
  sticky-headings: true,

  // Numbering
  enable-parts: false,          // false: = Chapter, true: = Part and == Chapter
  show-part-number: true,
  show-chapter-number: true,
  show-section-number: true,
  show-subsection-number: true,
  show-chapter-in-section: true,
  ref-numbering: "heading",     // references print the number as the heading shows it; "full": 3.4, 3.4.1
  part-numbering: auto,         // auto keeps the style default; or use "I", "A", ...
  chapter-numbering: auto,
  section-numbering: auto,      // e.g. "1.1"
  subsection-numbering: auto,   // e.g. "1.1.a"
  subsubsection-numbering: auto,

  // Prefixes (localization)
  part-prefix: "Partie",
  chapter-prefix: "Chapitre",
  section-prefix: "Section",
  subsection-prefix: "Sous-section",
  subsubsection-prefix: "Paragraphe",

  // Appendix (see beautitled-appendix)
  appendix-prefix: auto,        // auto: "Annexe", "Appendix"... following chapter-prefix or the text language
  appendix-numbering: "A",      // numbering of appendix chapters

  // Spacing (part-, chapter-, section-, subsection-, subsubsection-)
  section-above: 1em,
  section-below: 0.5em,
  subsubsection-above: auto,    // auto = same as subsection-above
  section-number-gap: auto,     // number to title; auto = the style's own

  // Page breaks
  part-fullpage: true,          // LaTeX-style: part gets its own centred page
  part-pagebreak: true,         // (inline mode) break before parts after the first
  chapter-pagebreak: false,
  chapter-reset-per-part: true, // false: chapters keep counting across parts (1, 2 | 3, 4)

  // Table of Contents
  toc-style: none,              // Different style for TOC (none = same as headings)
  toc-title: auto,              // auto = "Table of Contents" in the text language; none = no title
  lof-title: auto,              // beautitled-figures title (auto = "List of Figures", localized)
  lot-title: auto,              // beautitled-tables title (auto = "List of Tables", localized)
  toc-indent: 1em,
  toc-part-size: 14pt,
  toc-fill: repeat[.],           // none: no leader between title and page
  toc-part-above: auto,          // space before each part entry (auto = the TOC style's own)
  toc-chapter-above: auto,
  toc-section-above: auto,
  toc-subsection-above: auto,
)
```

### Custom numbering patterns

Use Typst numbering patterns to override the rendered numbers while keeping
beautitled's counters, table of contents, and `beautitled-ref` in sync.

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(
  part-numbering: "A",
  chapter-numbering: "I",
  section-numbering: "I.1",
  subsection-numbering: "I.1.a",
  subsubsection-numbering: "I.1.a.i",
)
```

The default value is `auto`, which preserves each style's existing numbering
look.

### Interoperability: native `counter(heading)`

beautitled keeps Typst's built-in `counter(heading)` synchronized with its own
counters (part, chapter, section, ...). Packages that read the heading counter —
theorem numbering, exercise numbering (e.g. exercise-bank's
`number-prefix: "heading"`), running headers — therefore work out of the box,
in both native `= Heading` mode and direct function-call mode:

```typst
#context counter(heading).get()   // e.g. (2, 1) in chapter 1 of part 2
```

Without parts, the first component is the chapter number. With
`enable-parts: true`, it is the part number and the chapter comes second — a
package that only reads the first component should use beautitled's exported
`chapter-counter` instead.

## Table of Contents

```typst
#import "@preview/beautitled:0.5.2": *
// Basic TOC
#beautitled-toc()

// Custom title
#beautitled-toc(title: "Contents")

// Different style for TOC
#beautitled-toc(title: "Index", style: "elegant")
```

The new TOC systems deliberately solve different reading problems: `folio`
uses a fixed page-number column, `terrace` replaces leaders with a strict grid,
and `anchor` visually binds every chapter to its sections.

### Lists of Figures and Tables

`beautitled-figures` lists the
figures in the look of the table of contents (same title, one entry per figure
with its number, caption and page); `beautitled-tables` does the same for tables.

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-figures()   // "List of Figures" ("Table des figures" in French)
#beautitled-tables()    // "List of Tables" ("Liste des tableaux")
#beautitled-figures(kind: raw, title: [Listings])   // any figure kind
#beautitled-figures(target: figure.where(kind: image).or(figure.where(kind: table)),
  title: [Illustrations], style: "classic", level: "chapter")
```

`level` picks the TOC level the entries look like (`"chapter"`, `"section"` by
default, `"subsection"`), `separator` goes between number and caption
(`[ -- ]`). The default titles come from `lof-title` / `lot-title` in
`beautitled-setup` (`auto` = in the text language: en, fr, de, it, es).

A native `#outline(...)` works too under `beautitled-init`: its title is drawn
as a TOC title in the current style instead of becoming a numbered chapter.

### Bibliography

With `enable-parts: true` and `beautitled-init`, the title of `#bibliography(...)`
is an unnumbered chapter, in the document and in the table of contents. Without
parts it is a chapter like the others, numbered. To leave the number out there,
write the title yourself:

```typst no-run
#import "@preview/beautitled:0.5.2": *
#chapter("Bibliography", numbered: false)
#bibliography("refs.bib", title: none)
```

### Mix Heading and TOC Styles

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(style: "titled")
#show: beautitled-init

// TOC uses "scholarly" style
#beautitled-toc(title: "Table of Contents", style: "scholarly")

= First Chapter
...
```

## Page Breaks

```typst
#import "@preview/beautitled:0.5.2": *
#beautitled-setup(
  style: "textbook",
  chapter-pagebreak: true,  // Page break before each chapter
)
#show: beautitled-init
```

## Bare Headers on Opening Pages

`beautitled-opening-page()` is true on a page where a chapter or a part starts.
Use it to leave out the running header, the page number, or both:

```typst
#import "@preview/beautitled:0.5.2": *
#set page(
  header: context if not beautitled-opening-page() [
    #beautitled-header() #h(1fr) #counter(page).display()
  ],
)
```

## Language Presets

```typst
#import "@preview/beautitled:0.5.2": *
#preset-french()   // "Partie", "Chapitre", "Section", "Annexe"
#preset-english()  // "Part", "Chapter", "Section", "Appendix"
#preset-german()   // "Teil", "Kapitel", "Abschnitt", "Anhang"
#preset-no-numbers()
```

## Color Themes

```typst
#import "@preview/beautitled:0.5.2": *
#theme-ocean()   // Blue
#theme-forest()  // Green
#theme-royal()   // Purple
#theme-mono()    // Grayscale
#theme-warm()    // Orange/brown
#theme-coral()   // Red
```

## Changelog

### [0.5.2] - 2026-12-21

#### Added
- `beautitled-opening-page()`: whether a chapter or a part starts on the current page, to keep the header or footer bare there.

#### Fixed
- With `enable-parts: true`, the title of `#bibliography(...)` became a numbered part ("Partie III : Bibliographie"). It is now an unnumbered chapter. Documents without parts render identically.
- `#heading(level: 1, numbering: none)[Preface]` under `beautitled-init` was numbered like any other heading. It now has no number and does not count, at every level.
- From chapter 10 on, the `anchor`, `folio`, `magazine`, `minimal`, `modern` and `terrace` styles wrote "010", "011"; they now write 10, 11.

### [0.5.1] - 2026-12-12

#### Added
- **Sticky headings** (contributed by Vadim Zyamalov, [#8](https://github.com/nathan-ed/typst-package-beautitled/pull/8)): a chapter, section, subsection or subsubsection title no longer ends a page with its text on the next one; it moves to the next page with that text, in every style, with `= Heading` markup and with `#section[...]` calls alike. Titles keep exactly the spacing they had. `sticky-headings: false` turns it off.

#### Fixed
- With direct calls (`#section[...]`), the table of contents, PDF bookmarks and running headers could give the page before the one a title starts.

### [0.5.0] - 2026-12-09

#### Added
- **Appendices:** `#beautitled-appendix()` starts the appendix, as `\appendix` does in LaTeX. Chapters that follow are numbered A, B, C under the appendix word ("Annexe A", "Appendix A", "Anhang A") in their headings, the table of contents, running headers and references; sections read A.1 wherever the chapter shows in section numbers (`academic`, `educational`, `technical`, `ref-numbering: "full"`, patterns such as `"1.1"`). A reference says "Annexe A" from anywhere in the document, and "Chapitre 2" from inside the appendix. Options: `prefix`, `numbering`, and any `beautitled-setup` option for a look of their own; `appendix-prefix` and `appendix-numbering` in `beautitled-setup`; the language presets set the appendix word. Documents without an appendix render identically.

### [0.4.0] - 2026-12-08

#### Added
- `chapter-reset-per-part: false`: chapters keep counting across parts, so a textbook in three parts has no three "Chapitre 1".
- Spacing: `subsubsection-above` / `subsubsection-below` (paragraphs had to share the subsection spacing); `<level>-number-gap` for the space between a heading number and its title, from `part-number-gap` to `subsubsection-number-gap`, in every style; `toc-<level>-above` for the space before each table-of-contents entry, in every TOC style. `auto` keeps the style's own spacing: a document that sets none of them renders identically.
- `ref-numbering: "full"`: hierarchical numbers in references ("Section 3.4", "Sous-section 3.4.1") whatever the style shows.

#### Changed
- **References print the number the heading shows**, in its style: a section displayed "4." is referenced as "Section 4", no longer "Section 3.4"; "Chapitre III" in the roman-numeral styles; "Section 3.4" where the style itself shows the chapter (`academic`, `educational`, `technical`). The previous default mixed both forms ("Section 3.4" but "Sous-section 4.1"). `ref-numbering: "full"` gives hierarchical numbers everywhere. Each style declares its number forms once (`numbers` key), used by its headings and by `beautitled-ref` alike.

#### Fixed
- `toc-title: none` was ignored by `beautitled-setup`, so the TOC kept a title; it now removes it. The default title follows the text language ("Table des matières" in French) like the lists of figures and tables already did.
- `toc-fill: none` was ignored by `beautitled-setup`; it now removes the leader.
- The part line of the table of contents no longer carries the dotted leader in the TOC styles that have no part renderer of their own (`simple`, `classic`, ...).

### [0.3.2] - 2026-11-28

#### Added
- **Lists of figures and tables in the TOC style** ([#7](https://github.com/nathan-ed/typst-package-beautitled/issues/7)): `beautitled-figures(kind: image)` and `beautitled-tables()`, for any figure kind or selector (`target:`), with the title and entry look of the chosen TOC style. Default titles `lof-title` / `lot-title` follow the text language.

#### Fixed
- **A native `#outline(...)` became a numbered chapter under `beautitled-init`** ([#7](https://github.com/nathan-ed/typst-package-beautitled/issues/7)). Its title is a level-1 heading, which the interception turned into "Chapter 1: Contents": it appeared in the table of contents and shifted every chapter number. It is now drawn as a TOC title in the current style, and counts as nothing.

### [0.3.1] - 2026-09-15

#### Added
- Native `@label` references to beautitled headings under `beautitled-init`, with `@label[Sec.]` replacing the prefix word ([#6](https://github.com/nathan-ed/typst-package-beautitled/issues/6))
- `beautitled-show-ref` show rule, for documents that use direct heading calls without `beautitled-init`
- `supplement` parameter on `beautitled-ref`
- `subsection-prefix` and `subsubsection-prefix` options for references

#### Fixed
- `beautitled-ref` on native `= Heading <label>` headings returned numbers one short; it now reads counters after they are stepped
- References follow custom numbering patterns (e.g. `subsection-numbering: "1.1.1"`), exactly as the heading prints

### [0.3.0] - 2026-07-14

#### Added
- Three opt-in next-generation styles: `folio`, `terrace`, and `anchor`
- Spacing-aware chapter-opening profiles for `terrace` and `anchor`; explicit spacing settings remain authoritative
- Matching part and table-of-contents renderers for all three styles
- Exported `beautitled-next-styles` and `beautitled-legacy-styles` registries
- New styles honor `heading-font` without changing legacy renderer output
- Native `counter(heading)` is now kept in sync with beautitled's internal counters (previously it stayed at zero), so heading-counter consumers — theorem packages, exercise-bank's `number-prefix: "heading"`, running headers — work without configuration

#### Compatibility
- All 19 existing style names still resolve to their original renderer
- The default remains `titled`; existing documents do not change unless they opt in

### [0.2.7] - 2026-06-15

#### Added
- `beautitled-header(level: 1)` — new running-header function that returns the title of the most recent chapter (or section) for use in `#set page(header: ...)`, compatible with both `beautitled-init` and direct function calls
- `colon-space()` helper exported for French typographic colon spacing (inserts a non-breaking space before `:` when `text.lang == "fr"`)
- French colon spacing applied to part outline titles automatically
- Custom heading numbering patterns via `numbering-pattern` parameter (e.g. `"1."`, `"A."`, `"I."`) — all 19 themes support per-call overrides through `beautitled-init` and direct heading functions

#### Fixed
- `numbered: false` no longer advances the display counter — unnumbered headings no longer cause gaps in subsequent numbered headings (occurrence counters still increment for correct page-break behavior)
- `beautitled-init` counter undo corrected for multi-level counters — prevents doubled numbering when using native `= Heading` syntax

### v0.2.6 — 2026-06-09

#### Added
- `part-fullpage: true` (new default): each part gets its own vertically and horizontally centred page, matching LaTeX's `\part` behavior — each style has its own coherent part renderer
- `#part(fullpage: false)`: per-call override to use inline parts
- `#part(image: ...)`: optional image on the part page (fullpage mode only)
- `#part(image-caption: ...)`: caption rendered via Typst's native `figure`
- `#part(image-position: "above"|"below")`: place image above or below the title (default: `"below"`)

### v0.2.5 — 2026-06-09

#### Added
- `beautitled-ref` / `btl-ref`: cross-reference any labelled part, chapter, section, subsection, or subsubsection with a clickable, numbered link
  - `show-page: true` appends a page number
  - `short: true` shows the number without the prefix word (e.g. `1.1` instead of `Section 1.1`)
  - Prefix words respect the active language preset

### v0.2.0

- **Fix**: Use Unicode word joiners (`\u{2060}`) around dots in section numbering — prevents decimal-comma localization from rendering "1.2" as "1,2" in affected locales
- Applied to `lib.typ` and all 19 style files
- Compiler requirement updated to `0.14.2`

### v0.1.0

- Initial release: 19 styles, TOC support, language presets, color themes, show-rule integration

## License

MIT License - see LICENSE file for details.
