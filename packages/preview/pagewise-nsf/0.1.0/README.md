# pagewise-nsf

An NSF Project Description template that checks your draft against the NSF formatting rules
(PAPPG Chapter II.D.2) every time it compiles.

![Draft check panel listing an over-limit page count, a font below its minimum size, a missing Broader Impacts heading and a URL](docs/check.png)

In draft mode, a panel at the top of page 1 reports:

- **page count against your limit** (15 by default; set `page-limit` to what your solicitation says)
- **font and size** against the PAPPG list (Arial, Courier New, Palatino Linotype ≥ 10 pt; Times New Roman, Computer Modern ≥ 11 pt)
- a missing **Broader Impacts** heading (the PAPPG requires a separate section with that label)
- a missing **Results from Prior NSF Support** heading (needed if any PI or co-PI had NSF funding in the past five years)
- **URLs** in the text (the Project Description must be self-contained)

Set `draft: false` for the PDF you upload. The panel goes away, nothing is printed in the margins, and pages
carry no numbers, because Research.gov paginates the PDF itself.

## Usage

In the Typst web app, choose **Start from template** and search for `pagewise-nsf`. With the CLI:

```sh
typst init @preview/pagewise-nsf:0.1.0
```

```typ
#import "@preview/pagewise-nsf:0.1.0": project-description

#show: project-description.with(
  title: "Your proposal title",
  page-limit: 15,
  font: "New Computer Modern", // or "Arial", "Times New Roman", ...
  size: 11pt,
  draft: true,                 // false for the uploaded PDF
)

= Intellectual Merit
...
= Broader Impacts
...
```

The default font, New Computer Modern at 11 pt, ships with Typst, so the template compiles anywhere without
installing anything. Text is set at about 5 lines per vertical inch, below the PAPPG maximum of 6.

## Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `title` | `none` | Stored in the PDF metadata only. NSF takes the title from the cover sheet. |
| `page-limit` | `15` | Page limit for the check. |
| `font` | `"New Computer Modern"` | Must be on the PAPPG list for the check to pass. |
| `size` | `11pt` | Checked against the font's minimum. |
| `draft` | `true` | Shows the check panel. |

## The rest of a proposal

The full **Pagewise Grant Pack** adds every other NSF and NIH proposal document with the same checks: NIH
Specific Aims and Research Strategy (R01/R21/R03), NSF Project Summary, Data Management and Sharing Plan,
Mentoring Plan, Facilities, the Letter of Collaboration, and a CAREER variant. It is a paid pre-order:
https://lotuscascade.gumroad.com/l/pagewise-grant-pack?utm_source=typst-universe&utm_medium=directories&utm_campaign=028-pagewise-typst-grant-templates

## Disclaimer

Your solicitation can override the PAPPG, so always check it. These checks help with formatting. They are not
sponsored-programs advice. Built with AI assistance; each rule was checked against the PAPPG text.

## License

The library (`lib.typ`) is MIT. The template directory (`template/`) is MIT-0, so documents you write from it
carry no licence obligations.
