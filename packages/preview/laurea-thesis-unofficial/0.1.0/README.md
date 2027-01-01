# Laurea Thesis (unofficial)

A Typst template for theses at Laurea University of Applied Sciences (Finland). It follows Laurea's official Word template, `Thesis template.docx`.

This is an unofficial package. It is not made or endorsed by Laurea University of Applied Sciences.

For reports, essays and other long assignments, use [`laurea-report-unofficial`](https://typst.app/universe/package/laurea-report-unofficial), which follows Laurea's `Long document template with logo.docx`.

## Features

- Cover pages with title, author, degree and publication details
- Abstract page with Laurea's structured fields
- Numbered headings (levels 1–3)
- Table of contents, list of figures and list of tables
- Bibliography in Laurea's Harvard citation style
- Appendices, numbered and listed in the table of contents

## Getting started

In the Typst web app, choose **Start from template** and search for `laurea-thesis-unofficial`. On the command line:

```bash
typst init @preview/laurea-thesis-unofficial:0.1.0 my-thesis
cd my-thesis
typst watch main.typ
```

The new project has a complete example thesis in `main.typ` and a sample `references.bib`.

## Usage

```typ
#import "@preview/laurea-thesis-unofficial:0.1.0": thesis, appendix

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

### Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `"Thesis Title"` | Thesis title |
| `author` | str | `"First Last"` | Author's full name |
| `degree` | str | `"Degree"` | Degree, e.g. "Bachelor of Business Administration" |
| `programme` | str | `"Degree Programme"` | Degree programme, e.g. "Business Management" |
| `month` | str | `"Month"` | Month of publication |
| `year` | str | `"Year"` | Year of publication |
| `abstract` | content | `"Abstract text here."` | Abstract text |
| `keywords` | array | `()` | 3–5 keywords |
| `page-count` | int | `0` | Total page count, shown on the abstract page |
| `logo-path` | str, content | `"laurea-logo.png"` | Logo: a file in the package, or your own `image(..)` |
| `bar-path` | str, content | `"bar-image.png"` | Cover bar: a file in the package, or your own `image(..)` |
| `csl-style` | str, bytes | `"laurea-harvard.csl"` | Citation style: a file in the package, or your own `read("my.csl", encoding: none)` |
| `font` | str, array | `("Aptos", "Trebuchet MS", "Open Sans", "Noto Sans")` | Font family, or a list tried in order; see [Fonts](#fonts) |

A string path for `logo-path`, `bar-path` or `csl-style` is looked up inside the package, so it can't point to a file in your project. Pass your own file as content or bytes instead:

```typ
#show: thesis.with(
  logo-path: image("my-logo.png"),
  csl-style: read("my-style.csl", encoding: none),
)
```

### Bibliography

The citation style is applied for you. Call `#bibliography("your-file.bib")` at the end of the document; the `.bib` path is relative to your document. Zotero can export your library as BibTeX (**Export Items… → BibTeX**). The [Better BibTeX](https://retorque.re/zotero-better-bibtex/) plugin can keep that file up to date automatically.

```typ
According to @westerman2014, digital transformation...
```

### Appendices

```typ
#appendix[Interview Guide][
  + Describe your company's digital maturity.
  + What challenges have you faced?
]
```

Each `#appendix[Title][body]` becomes "Appendix 1: Title", "Appendix 2: Title" and so on. They are printed at the end of the document under an "Appendices" heading and listed in the table of contents. Without any appendices, nothing is printed.

## Formatting

- **Font:** Aptos 11pt, see [Fonts](#fonts)
- **Line spacing:** 150%
- **Cover margins:** left 2cm, right 1cm, top 6.8cm, bottom 1.5cm
- **Body margins:** left 4cm, right 2cm, top 2.7cm, bottom 1.5cm
- **Space above headings:** level 1 1.27cm, levels 2–3 0.423cm

### Fonts

Laurea's template uses Aptos, the Microsoft 365 default font. Typst packages can't ship fonts, and Aptos isn't free to redistribute, so the template uses the first of these that it finds:

1. **Aptos**, as in the Word template. It comes with Microsoft 365.
2. **Trebuchet MS**, the Word template's own fallback. It comes with Windows and macOS.
3. **Open Sans**, a free font by Aptos's designer with a similar look. It runs about 8% wider, so a document set in it is a little longer than in Word.
4. **Noto Sans**, a free font similar to Open Sans.

For an exact match with Word, including page count, install Aptos (on the command line, Typst uses your system fonts), or upload its font files to your project in the web app. Typst warns `unknown font family` for each font in the list it can't find, even when a later one is used; those warnings are harmless.

To use another font everywhere, cover pages included, pass it to the template: `thesis.with(font: "Your Font", ..)`. A list is tried in order.

## For other packages

The package also exports what `laurea-report-unofficial` shares with it: `render-appendices()`, which prints the collected appendices, and `laurea-harvard`, the citation style as bytes for `set bibliography(style: ..)`.

## License

The package is licensed under `MIT AND MIT-0`:

- **MIT:** the package code and the citation style in `src/`, see [LICENSE](LICENSE).
- **MIT-0:** the starter files in `template/`. Copy them into your own documents without keeping a notice.

`src/laurea-logo.png` and `src/bar-image.png` are part of Laurea University of Applied Sciences' visual identity and are not covered by these licenses. Laurea publishes its logos for download in its [media bank](https://media.laurea.fi), linked from its [media page](https://www.laurea.fi/en/about-us/for-the-media/); questions about using them go to viestinta@laurea.fi.

Source and issues: [github.com/Snoozyman/laurea-templates](https://github.com/Snoozyman/laurea-templates).
