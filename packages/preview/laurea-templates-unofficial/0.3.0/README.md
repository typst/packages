# Laurea Templates for Typst

Typst templates matching the official Laurea University of Applied Sciences Word templates:

- **`thesis`** — matches the official `Thesis template.docx`
- **`long-report`** — matches the official `Long document template with logo.docx` (SFS 2487 layout)

Both are shipped as a single Typst package and share a common appendix module.

This is an unofficial package. It is not made or endorsed by Laurea University of Applied Sciences.

## Features

Thesis:
- Matches the official `Thesis template.docx` formatting
- Cover pages (title, author, degree, publication info)
- Abstract page with structured fields
- Headings (1–3) with auto-numbering
- Table of contents, list of figures/tables
- Bibliography with Harvard (Laurea) citation style
- Appendices support

Long report:
- Matches the official `Long document template with logo.docx` (SFS 2487)
- Cover page, header with authors and page numbers
- Headings (1–3) with auto-numbering
- Table of contents, list of figures/tables
- Bibliography with Harvard (Laurea) citation style
- Appendices support

## Repository Structure

```
src/
├── lib.typ          # Entry point — imports the templates & appendix module
├── thesis.typ       # Thesis template
├── long-report.typ  # Long report template
├── appendix.typ     # Shared appendix module
├── laurea-harvard.csl
└── laurea-logo*.png, bar-image.png
scripts/
└── install.sh       # Install as a local Typst package (Linux & macOS)
template/            # Template projects (main.typ, long-report.typ, references.bib)
example-thesis.typ   # Example thesis document
example-long-report.typ  # Example long report document
```

The sample `references.bib` used by the examples and template projects lives in `template/`.

## Quick Start

### Install locally (Linux & macOS)

No publishing required — install the package locally with the bundled script:

```bash
git clone https://github.com/Snoozyman/laurea-templates.git
cd laurea-templates
bash scripts/install.sh
```

This copies the package into Typst's local packages directory, on macOS `~/Library/Application Support/typst/packages/local/laurea-templates-unofficial/<version>` and on Linux `~/.local/share/typst/packages/local/laurea-templates-unofficial/<version>`. Re-run the script after pulling updates, uninstall with `bash scripts/install.sh --uninstall`, or print the install path with `--where`.

Then scaffold a new project:

```bash
typst init @local/laurea-templates-unofficial:0.3.0 my-thesis
cd my-thesis
typst compile main.typ
```

The project folder contains both the thesis (`main.typ`) and long-report (`long-report.typ`) template examples. For live preview while editing, use `typst watch main.typ` instead of `typst compile`.

### From Typst Universe

```bash
typst init @preview/laurea-templates-unofficial:0.3.0 my-thesis
cd my-thesis
typst compile main.typ
```

The starter files import `@preview/laurea-templates-unofficial`. The install script rewrites that import to `@local` when you install locally.

### Manual local install (alternative)

```bash
mkdir -p ~/.local/share/typst/packages/local/laurea-templates-unofficial/0.3.0
cp -r src typst.toml ~/.local/share/typst/packages/local/laurea-templates-unofficial/0.3.0/
cp -r template ~/.local/share/typst/packages/local/laurea-templates-unofficial/0.3.0/
```

The starters import `@preview/laurea-templates-unofficial`, so change their import to `@local/laurea-templates-unofficial:0.3.0` after a manual install. Then compile the template:

```bash
typst compile template/main.typ
```

To use the example thesis or long report instead:

```bash
typst compile example-thesis.typ
typst compile example-long-report.typ
```

Both examples reference the sample bibliography at `template/references.bib`.

## Usage

### Thesis

```typ
#import "@preview/laurea-templates-unofficial:0.3.0": thesis, appendix

#show: thesis.with(
  title: [Digital Transformation in SMEs],
  author: "Maija Meikäläinen",
  degree: "Bachelor of Business Administration",
  programme: "Business Management",
  month: "May",
  year: "2026",
  page-count: 48,
  abstract: [Your abstract text here.],
  keywords: ("digital transformation", "SMEs", "Finland"),
)

= Introduction
...
#bibliography("references.bib")
```

### Long report

```typ
#import "@preview/laurea-templates-unofficial:0.3.0": long-report, appendix

#show: long-report.with(
  title: [Digital Transformation in SMEs],
  authors: ("Maija Meikäläinen",),
  date: "May 2026",
  teacher: "Dr. John Doe",
  document-type: "Report",
  study-unit: "Digital Business Strategies",
)

= Introduction
...
#bibliography("references.bib")
```

## Parameters

### `thesis`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | str | `"Thesis Title"` | Thesis title |
| `author` | str | `"First Last"` | Author's full name |
| `degree` | str | `"Degree"` | Degree type (e.g. "Bachelor of Business Administration") |
| `programme` | str | `"Degree Programme"` | Programme name (e.g. "Business Management") |
| `month` | str | `"Month"` | Month of publication |
| `year` | str | `"Year"` | Year of publication |
| `abstract` | str | `"Abstract text here."` | Abstract text |
| `keywords` | array | `()` | List of 3–5 keywords |
| `page-count` | int | `0` | Total page count (shown on abstract page) |
| `logo-path` | str\|content | `"laurea-logo.png"` | Logo: a file bundled in the package, or your own `image("…")` |
| `bar-path` | str\|content | `"bar-image.png"` | Cover bar: a file bundled in the package, or your own `image("…")` |
| `csl-style` | str | `"laurea-harvard.csl"` | CSL style file path |

The citation style is applied automatically via the `csl-style` parameter. To render your bibliography, call `#bibliography("your-file.bib")` yourself at the end of the document — the `.bib` path resolves relative to your document, and the style is applied for you.

To use your own logo file, pass it as an image. A plain string is looked up inside the package, so it can't point to a file in your project:

```typ
#show: thesis.with(logo-path: image("my-logo.png"))
```

### `long-report`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | str | `"Document Title"` | Document title |
| `authors` | array | `("First Last",)` | List of author names |
| `date` | str | `"Day Month Year"` | Date when ready |
| `teacher` | str\|none | `none` | Teacher's name (optional) |
| `study-unit` | str\|none | `none` | Study unit / course name (optional) |
| `document-type` | str | `"Report"` | Document type (e.g. "Report") |
| `logo-path` | str\|content | `"laurea-logo-vaaka.png"` | Logo: a file bundled in the package, or your own `image("…")` |
| `csl-style` | str | `"laurea-harvard.csl"` | CSL style file path |

As with `thesis`, render your bibliography with `#bibliography("your-file.bib")` at the end of the document; the style is applied automatically.

## Appendices

Both templates share a common appendix module (`src/appendix.typ`). Appendix items are collected with `#appendix` and automatically rendered at the end of the document with an "Appendices" heading, an outline entry, and auto-numbering.

```typ
#appendix[Interview Guide][
  The interview guide included the following questions:
  + Describe your company's digital maturity.
  + What challenges have you faced?
]

#appendix[Consent Form][
  *Informed Consent Form*
  I consent to participate in the research study...
]
```

Each `#appendix[Title][body]` becomes `Appendix 1: Title`, `Appendix 2: Title`, and so on. If no appendices are declared, nothing is rendered. Appendices appear in the table of contents automatically.

## Formatting Reference

Thesis:
- **Font:** Aptos 11pt (fallback: Trebuchet MS)
- **Line spacing:** 150%
- **Cover margins:** L 2cm, R 1cm, T 6.8cm, B 1.5cm
- **Body margins:** L 4cm, R 2cm, T 2.7cm, B 1.5cm
- **Heading 1:** 1.27cm above
- **Heading 2:** 0.423cm above
- **Heading 3:** 0.423cm above

Long report (SFS 2487):
- **Font:** Aptos 11pt
- **Line spacing:** 1.2
- **Margins:** L 2cm, R/T/B 1cm

## Zotero Integration

This template uses BibTeX for citations. Zotero can export your library as a `.bib` file.

### Export from Zotero

1. Select the references you want to cite in Zotero
2. Right-click → **Export Items...**
3. Choose **BibTeX** as the format
4. Save as `references.bib` in your project folder

### Alternative: Zotero-BibTeX Plugin

For automatic syncing, install the [Better BibTeX for Zotero](https://retorque.re/zotero-better-bibtex/) plugin:

1. In Zotero, go to **Edit → Preferences → Better BibTeX**
2. Enable **Keep updated** and set the auto-export path to your project folder
3. Export once as BibTeX — the file updates automatically when you add/change references

### Cite in Typst

```typ
According to @westerman2014, digital transformation...

As shown by @verhoef2021 and @braun2006...

#bibliography("references.bib")
```

## License

The package is licensed under `MIT AND MIT-0 AND CC-BY-SA-3.0`:

- **MIT:** the package code in `src/`, see [LICENSE](LICENSE).
- **MIT-0:** the starter files in `template/`. Copy them into your own documents without keeping a notice.
- **CC BY-SA 3.0:** the citation style `src/laurea-harvard.csl`, as stated in the file ([license text](https://creativecommons.org/licenses/by-sa/3.0/legalcode)).

### Laurea logos

`src/laurea-logo.png`, `src/laurea-logo-vaaka.png` and `src/bar-image.png` are Laurea University of Applied Sciences' visual identity and are not covered by the licenses above. Laurea publishes its logos for download in its [media bank](https://media.laurea.fi), linked from its [media page](https://www.laurea.fi/en/about-us/for-the-media/); questions about using them go to viestinta@laurea.fi.
