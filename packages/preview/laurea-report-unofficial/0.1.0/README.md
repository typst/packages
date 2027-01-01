# Laurea Report (unofficial)

A Typst template for reports, essays and other long assignments at Laurea University of Applied Sciences (Finland). It follows Laurea's official Word template, `Long document template with logo.docx`, which uses the SFS 2487 layout.

This is an unofficial package. It is not made or endorsed by Laurea University of Applied Sciences.

For theses, use [`laurea-thesis-unofficial`](https://typst.app/universe/package/laurea-thesis-unofficial). This package uses that one's appendices and citation style, and Typst downloads it for you.

## Features

- Cover page with Laurea's logo and the SFS 2487 document header
- Authors and page numbers ("1 (10)") in the header of every page
- Numbered headings (levels 1–3)
- Table of contents, list of figures and list of tables
- Bibliography in Laurea's Harvard citation style
- Appendices, numbered and listed in the table of contents

## Getting started

In the Typst web app, choose **Start from template** and search for `laurea-report-unofficial`. On the command line:

```bash
typst init @preview/laurea-report-unofficial:0.1.0 my-report
cd my-report
typst watch main.typ
```

The new project has a complete example report in `main.typ` and a sample `references.bib`.

## Usage

```typ
#import "@preview/laurea-report-unofficial:0.1.0": long-report, appendix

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

### Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `"Document Title"` | Document title |
| `authors` | array | `("First Last",)` | Author names, in alphabetical order |
| `date` | str | `"Day Month Year"` | Date the document is ready |
| `teacher` | str, none | `none` | Teacher's name (optional) |
| `study-unit` | str, none | `none` | Study unit or course name (optional) |
| `document-type` | str | `"Report"` | Document type, e.g. "Report" or "Essay" |
| `logo-path` | str, content | `"laurea-logo-vaaka.png"` | Logo: a file in the package, or your own `image(..)` |
| `csl-style` | bytes, str | Laurea Harvard | Citation style: your own `read("my.csl", encoding: none)`, or a built-in style name |
| `font` | str, array | `("Aptos", "Open Sans", "Noto Sans")` | Font family, or a list tried in order; see [Fonts](#fonts) |

To use your own logo or citation style, pass the file as content or bytes. A string can't point to a file in your project: for `logo-path` it is looked up inside the package, and for `csl-style` it names one of Typst's built-in styles, such as `"apa"`.

```typ
#show: long-report.with(
  logo-path: image("my-logo.png"),
  csl-style: read("my-style.csl", encoding: none),
)
```

### Bibliography

The citation style is applied for you. Call `#bibliography("your-file.bib")` at the end of the document; the `.bib` path is relative to your document. Zotero can export your library as BibTeX (**Export Items… → BibTeX**).

### Appendices

```typ
#appendix[Interview Guide][
  + Describe your company's digital maturity.
  + What challenges have you faced?
]
```

Each `#appendix[Title][body]` becomes "Appendix 1: Title", "Appendix 2: Title" and so on. They are printed at the end of the document under an "Appendices" heading and listed in the table of contents.

## Formatting (SFS 2487)

- **Font:** Aptos 11pt, see [Fonts](#fonts)
- **Line spacing:** 1.2
- **Margins:** left 2cm, right 1cm, bottom 1cm, with room for the header at the top

### Fonts

Laurea's template uses Aptos, the Microsoft 365 default font. Typst packages can't ship fonts, and Aptos isn't free to redistribute, so the template uses the first of these that it finds:

1. **Aptos**, as in the Word template. It comes with Microsoft 365.
2. **Open Sans**, a free font by Aptos's designer with a similar look. It runs about 8% wider, so a document set in it is a little longer than in Word.
3. **Noto Sans**, a free font similar to Open Sans.

For an exact match with Word, including page count, install Aptos (on the command line, Typst uses your system fonts), or upload its font files to your project in the web app. Typst warns `unknown font family` for each font in the list it can't find, even when a later one is used; those warnings are harmless.

To use another font everywhere, cover pages included, pass it to the template: `long-report.with(font: "Your Font", ..)`. A list is tried in order.

## License

The package is licensed under `MIT AND MIT-0`:

- **MIT:** the package code in `src/`, see [LICENSE](LICENSE).
- **MIT-0:** the starter files in `template/`. Copy them into your own documents without keeping a notice.

`src/laurea-logo-vaaka.png` is part of Laurea University of Applied Sciences' visual identity and is not covered by these licenses. Laurea publishes its logos for download in its [media bank](https://media.laurea.fi), linked from its [media page](https://www.laurea.fi/en/about-us/for-the-media/); questions about using them go to viestinta@laurea.fi.

Source and issues: [github.com/Snoozyman/laurea-templates](https://github.com/Snoozyman/laurea-templates).
