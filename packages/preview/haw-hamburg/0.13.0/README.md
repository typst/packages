# HAW Hamburg Typst Template

This is an **`unofficial`** template for writing a report or thesis in the `HAW Hamburg` Faculty of `Computer Science and Digital Society` style using [Typst](https://github.com/typst/typst).

## Usage

To use this package just add the following code to your [Typst](https://github.com/typst/typst) document:

### Report

```typst
#import "@preview/haw-hamburg:0.13.0": report

#show: report.with(
  language: "en",
  title: "Example title",
  author: "Example author",
  faculty: "Computer Science and Digital Society",
)
```

### Bachelor Thesis

```typst
#import "@preview/haw-hamburg:0.13.0": bachelor-thesis

#show: bachelor-thesis.with(
  language: "en",

  title-de: "Beispiel Titel",
  keywords-de: ("Stichwort", "Wichtig", "Super"),
  abstract-de: "Beispiel Zusammenfassung",

  title-en: "Example title",
  keywords-en: ("Keyword", "Important", "Super"),
  abstract-en: "Example abstract",

  author: "Example author",
  faculty: "Computer Science and Digital Society",
  study-course: "Bachelor of Science Informatik Technischer Systeme",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 1948, month: 12, day: 10),
)
```

### Master Thesis

```typst
#import "@preview/haw-hamburg:0.13.0": master-thesis

#show: master-thesis.with(
  language: "en",

  title-de: "Beispiel Titel",
  keywords-de: ("Stichwort", "Wichtig", "Super"),
  abstract-de: "Beispiel Zusammenfassung",

  title-en: "Example title",
  keywords-en: ("Keyword", "Important", "Super"),
  abstract-en: "Example abstract",

  author: "The Computer",
  faculty: "Computer Science and Digital Society",
  study-course: "Master of Science Computer Science",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 1948, month: 12, day: 10),
)
```

### Exposé

```typst
#import "@preview/haw-hamburg:0.13.0": expose

#show: expose.with(
  language: "en",
  title: "Example title",
  keywords: ("Keyword", "Important", "Super"),
  author: "Example author",
  faculty: "Computer Science and Digital Society",
  supervisors: ("Prof. Dr. Example", "Prof. Dr. Example"),
  submission-date: datetime(year: 1948, month: 12, day: 10),
)
```

## Optional Parameters & Helpers

All template functions (`report`, `expose`, `bachelor-thesis`, `master-thesis`) accept the following optional parameters:

| Parameter | Default | Description |
| --- | --- | --- |
| `supervisors` | `()` | Single examiner string/content or an array of up to two examiners. |
| `submission-date` | `none` | `datetime` printed on the cover / title page and stored in PDF metadata. |
| `before-content` | `none` | Content inserted after the front-matter lists and before page 1 (e.g. list of abbreviations). |
| `after-content` | `none` | Content appended after the main body (e.g. glossary, bibliography, appendix, declaration). |
| `table-of-contents` | `true` | Toggle the table of contents. |
| `list-of-figures` | `true` (theses) / `false` (report, exposé) | Toggle the list of figures (only shown if figures exist). |
| `list-of-tables` | `true` (theses) / `false` (report, exposé) | Toggle the list of tables (only shown if tables exist). |
| `listings` | `true` (theses) / `false` (report, exposé) | Toggle the list of code listings (only shown if raw figures exist). |

Additional exported helpers:

- **`appendix(body)`** — Switches headings to `A.1` numbering with localized `Appendix` / `Anhang` supplements and numbers figures per appendix chapter (`A.1`, `A.2`, ...).
- **`declaration-of-independent-processing`** — Adds the localized HAW Hamburg Declaration of Independent Processing (*Erklärung zur selbstständigen Bearbeitung*). Place it inside `after-content` or at the end of your document.

## Examples

Examples can be found inside of the [templates](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/1053f49cca070131fbfb6ad83549ff042efec1d0/templates) directory

- For Bachelor theses see: [Bachelor thesis example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/1053f49cca070131fbfb6ad83549ff042efec1d0/templates/bachelor-thesis/src)
- For Master theses see: [Master thesis example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/1053f49cca070131fbfb6ad83549ff042efec1d0/templates/master-thesis/src)
- For reports see: [Report example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/1053f49cca070131fbfb6ad83549ff042efec1d0/templates/report/src)
- For exposés see: [Expose example](https://github.com/LasseRosenow/HAW-Hamburg-Typst-Template/tree/1053f49cca070131fbfb6ad83549ff042efec1d0/templates/expose/src)
