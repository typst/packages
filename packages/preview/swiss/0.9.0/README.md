# swiss

Clean, consistent documents in the Swiss Style: CVs, letters, reports,
theses, slides, posters, fact sheets, worksheets, exam summaries, or
anything else, all in one design. A 12-column grid, one typeface (Inter,
Regular and Bold), four sizes, flush left, black and grey plus one accent
colour. You write the content; the design and the spacing are done.

![Pages of the CV, letter, report, thesis, slides, poster and other documents, all in the same Swiss Style](docs/hero.png)

## Start

In the web app, choose **Start from template** and search for `swiss`. On
the command line:

```sh
typst init @preview/swiss:0.9.0 my-cv
```

This starts a CV: its content is in `data.yaml`, its look in `main.typ`.
Every other kind of document comes from the same import:

```typ
#import "@preview/swiss:0.9.0": *

#show: letter.with(
  sender: (
    name: "Max Muster",
    address: ("Bahnhofstrasse 1", "8001 Zurich"),
    contact: (Email: "max@example.ch"),
  ),
  recipient: ("Beispiel AG", "Ms Anna Beispiel", "Hauptgasse 2", "3011 Bern"),
  place: "Zurich",
  subject: "Our meeting on Friday",
  closing: "Kind regards",
)

Dear Ms Beispiel

Thank you for your time on Friday.
```

## Documents

| Function | For | Settings |
|---|---|---|
| `cv` | curriculum vitae, from a `data.yaml` file; photo; one or two columns | [cv](https://lucio-orlando.github.io/typst-swiss/docs/templates/cv.html) |
| `dossier` | a job application in one PDF: cover letter, contents, CV, references | [dossier](https://lucio-orlando.github.io/typst-swiss/docs/templates/dossier.html) |
| `letter` | letters for Swiss C5/C6 window envelopes, fold marks, several signers | [letter](https://lucio-orlando.github.io/typst-swiss/docs/templates/letter.html) |
| `report` | title page, contents, numbered chapters, bibliography, appendix | [report](https://lucio-orlando.github.io/typst-swiss/docs/templates/report.html) |
| `thesis` | a report plus abstracts, margin notes, a declaration of originality | [thesis](https://lucio-orlando.github.io/typst-swiss/docs/templates/thesis.html) |
| `slides` | 16:9 or 4:3, section slides, agenda | [slides](https://lucio-orlando.github.io/typst-swiss/docs/templates/slides.html) |
| `poster` | A3 to A0 | [poster](https://lucio-orlando.github.io/typst-swiss/docs/templates/poster.html) |
| `onepager` | fact sheets, flyers: a big title, key figures in a sidebar | [onepager](https://lucio-orlando.github.io/typst-swiss/docs/templates/onepager.html) |
| `worksheet` | exercises with points, a points table, a solution sheet | [worksheet](https://lucio-orlando.github.io/typst-swiss/docs/templates/worksheet.html) |
| `article` | papers: a title block with the abstract, one or two columns, bibliography | [article](https://lucio-orlando.github.io/typst-swiss/docs/templates/article.html) |
| `invoice` | invoices for a window envelope: items, VAT per rate, totals to the cent, a Swiss QR-bill | [invoice](https://lucio-orlando.github.io/typst-swiss/docs/templates/invoice.html) |
| `minutes` | minutes of meetings: agenda, decisions, action items in one table | [minutes](https://lucio-orlando.github.io/typst-swiss/docs/templates/minutes.html) |
| `summary` | exam summaries: small type in two or three columns | [summary](https://lucio-orlando.github.io/typst-swiss/docs/templates/summary.html) |
| `swiss` | anything else: the grid and the type, you arrange the page | [swiss](https://lucio-orlando.github.io/typst-swiss/docs/templates/swiss.html) |

A report, for example:

```typ
#import "@preview/swiss:0.9.0": *

#show: report.with(
  title: "Grids and Legibility",
  subtitle: "A project paper",
  authors: ("Max Muster",),
  institution: "Muster University",
)

= Introduction

#lorem(60)
```

## Make it yours

Three settings work the same in every template:

```typ
#import "@preview/swiss:0.9.0": *

#show: swiss.with(
  title: "Price list",
  accent: rgb("#0055a4"),                  // the one colour
  tokens: (lang: "de", region: "ch"),      // labels and dates in German
  footer: (left: [Muster AG · Zurich], right: page-number),
)

= Coffee
```

`header:` and `footer:` take three slots, `left`, `middle` and `right`,
and the values `logo`, `page-number`, `page-count`, `chapter`, `doc-title`
and `today`. Pass a logo as `logo: path("logo.svg")`. Labels and dates
exist in English, German, French and Italian.

Everything else, from building blocks such as `span-row`, `stat` and
`callout` to the design rules, is in the
[documentation](https://lucio-orlando.github.io/typst-swiss/).

## Font

The documents use **Inter**, Regular and Bold. The web app has it. On your
computer, install Inter from [rsms.me/inter](https://rsms.me/inter/), or
point Typst at its files with `typst compile --font-path <folder>`.
Without it, Typst warns `unknown font family: inter` and sets the text in
its default font.

The payment part of a Swiss QR-bill (`invoice` with `qr-bill`) is set in
Liberation Sans, as the standard asks; `qr-bill: (font: "Arial")` or
`"Helvetica"` uses a font that comes with macOS and Windows instead.

## The command line tool

The [repository](https://github.com/lucio-orlando/typst-swiss) also has
`swiss`, a command that starts documents, builds them, sets a house style
for all of them and moves them to newer versions, and `swiss ui`, an editor
in the browser. Neither is needed for this package.

## Licence

The package is under the [MIT licence](LICENSE). The template files that
`typst init` copies into your project (`template/`) are under
[MIT-0](LICENSE-MIT-0): use them without keeping a copyright notice.
