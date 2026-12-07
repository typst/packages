# CogSci Template

A [Typst](https://typst.app/) template for submissions to the _Annual Conference of the [Cognitive Science Society](https://cognitivesciencesociety.org/) (**CogSci**)_.

|                    Anonymized                    |                        Final                        |
| :----------------------------------------------: | :-------------------------------------------------: |
| ![Anonymized submission](preview-anonymized.png) | ![Final submission with authors](preview-final.png) |

## Usage

You will typically want to use this template by initializing a project with the 6-page full paper example. The example document (previewed above) provides formatting specifications and examples of citations, figures, tables, footnotes, and acknowledgments. You can generate the example document (*a*) in the Typst web app or (*b*) locally. If you don't need the example document, you can instead (*c*) import the template functions in any Typst file.

The initialized project also includes a 2-page short summary starter, `two-page-summary.typ`.
In the web app, set it as the main file; locally, compile it in place of `main.typ`.

### (*a*) Initialize the template in the Typst web app

Follow this link to open `cogsci-conference` in the template selector of the Typst web app: <https://typst.app/app?template=cogsci-conference&version=0.1.4>.

Or, on the [Typst Universe `cogsci-conference` project page](https://typst.app/universe/package/cogsci-conference), click the "Create project in app" button.

Or, on the [Typst web app](https://typst.app/) dashboard, click "Start from template" and search for `cogsci-conference`.

**Note**: You need to log in to a typst.app account.

### (*b*) Initialize the template locally

You can use the [Typst CLI](https://github.com/typst/typst) to initialize the template locally:

```shell
typst init @preview/cogsci-conference
cd cogsci-conference
```

See [Local Usage Notes](#local-usage-notes) below.

### (*c*) Import the template functions

The API is described in the [Parameters](#parameters) section below.

```typst
#import "@preview/cogsci-conference:0.1.4": cogsci, format-authors

#show: cogsci.with(
  title: [CogSci Typst Template],
  author-info: format-authors(
    authors: (
      (name: [Author N. One], email: "a1@uni.edu", super: [1]),
      (name: [Author Number Two], super: [2]),
    ),
    affiliations: (
      (super: [1], affil: [Department of Hypothetical Sciences, University of Illustrations]),
      (super: [2], affil: [Department of Example Studies, University of Demonstrations]),
    ),
  ),
  abstract: [The abstract.],
  keywords: ("keyword1", "keyword2", "keyword3"),
  anonymize: true,
  hyphenate: true,
)

// Document content...

#bibliography("bibliography.bib")
```

### Local Usage Notes

#### Editing with [Tinymist](https://myriad-dreamin.github.io/tinymist/)

If you're using Typst locally, I recommend the [Tinymist Typst VS Code Extension](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) for [Visual Studio Code](https://code.visualstudio.com/), which provides an integrated language server with live preview, semantic highlighting, hover documentation, and linting.

#### Fonts

This template requires the fonts [TeX Gyre Termes](https://www.gust.org.pl/projects/e-foundry/tex-gyre) and [TeX Gyre Termes Math](https://www.gust.org.pl/projects/e-foundry/tg-math/index_html), which are distributed under the [GUST Font License (GFL)](https://tug.org/fonts/licenses/GUST-FONT-LICENSE.txt). The Typst web app includes these fonts automatically.[^font-warning] To use this template locally, download the OTF files from:

- [TeX Gyre Termes](https://www.gust.org.pl/projects/e-foundry/tex-gyre/termes)
- [TeX Gyre Termes Math](https://www.gust.org.pl/projects/e-foundry/tg-math/download)

You can either install these fonts system-wide or pass the path to a directory containing the OTF files to the compiler. See the [Typst documentation on fonts](https://typst.app/docs/reference/text/text/#parameters-font) for details.

#### Compilation

To compile a PDF using the Typst CLI:

```shell
typst compile --font-path <path-to-fonts-dir> main.typ output.pdf
```

Use `--font-path <path-to-fonts-dir>` to specify a directory containing the OTF files. If the fonts are installed system-wide, omit `--font-path`.

With the [Tinymist Typst VS Code Extension](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist), specify the font directory with the `tinymist.fontPaths` setting (see the Tinymist [documentation](https://myriad-dreamin.github.io/tinymist/config/vscode.html) for details).

Specifying a [PDF standard](https://typst.app/docs/reference/pdf/#pdf-standards) like `--pdf-standard a-3u` is optional.

For continuous compilation during editing, use watch mode:

```shell
typst watch --font-path <path-to-fonts-dir> main.typ
```

## Parameters

The `cogsci()` template function accepts the following parameters:

### Document Metadata

- **`title`** (content or string): The paper title.

- **`author-info`** (content): Formatted author information (ignored when `anonymize` is `true`). The template exports the [`format-authors()`](#author-formatting) helper function, which formats author information automatically. If you wish to format the author information manually, pass content directly to `author-info`.[^author-metadata]

- **`abstract`** (content or string): The paper abstract.

- **`keywords`** (array): Array of keyword strings.

### Author Formatting

The `format-authors()` function accepts authors and affiliations in several formats,
for example with keyword arguments (arrays of dictionaries):

```typst
#import "@preview/cogsci-conference:0.1.4": cogsci, format-authors

#show: cogsci.with(
  author-info: format-authors(
    authors: (
      (name: [Author N. One], email: "a1@uni.edu", super: [1]),
      (name: [Author Number Two], super: [2]),
    ),
    affiliations: (
      (super: [1], affil: [Department of Hypothetical Sciences, University of Illustrations]),
      (super: [2], affil: [Department of Example Studies, University of Demonstrations]),
    ),
  ),
  anonymize: false,
)
```

Or with positional arguments (no superscripts):

```typst
#import "@preview/cogsci-conference:0.1.4": cogsci, format-authors

#show: cogsci.with(
  author-info: format-authors(
    (
      (name: [Author N. One], email: "a1@uni.edu"),
      (name: [Author Number Two]),
    ),
    [Shared Affiliation Details],
  ),
  anonymize: false,
)
```

You can also bypass `format-authors()` and pass formatted content directly:

```typst
#import "@preview/cogsci-conference:0.1.4": cogsci

#show: cogsci.with(
  author-info: [
    #text(size: 11pt)[*Author N. One (a1\@uni.edu)#super[1] \& Author Number Two#super[2]*] \
    #super[1~]Department of Hypothetical Sciences, University of Illustrations \
    #super[2~]Department of Example Studies, University of Demonstrations
  ],
  anonymize: false,
)
```

### Submission Control

- **`anonymize`** (boolean): `true` (the default, as in the LaTeX style) for double-blind review submissions:
  hides author information behind the "Anonymous CogSci submission" placeholder and sets the PDF author to "Anonymous".
  Set it to `false` for final camera-ready submissions with author details, and for 2-page short summaries.

### Formatting Options

- **`hyphenate`** (boolean): Set to `false` to disable hyphenation throughout the document (useful for proofreading). Default is `true`.

### Manual Overrides

The template exposes manual overrides for `text()`, `page()`, and `document()`.
It's advised that you not use these. If you absolutely need to change the language, region, or document metadata, you can override the defaults by supplying a dictionary.

- **`text-kwargs`** (dictionary): Expands into `set text(..text-kwargs)`.
- **`page-kwargs`** (dictionary): Expands into `set page(..page-kwargs)`.
- **`document-kwargs`** (dictionary): Expands into `set document(..document-kwargs)`.
  An `author` here replaces the names from `format-authors()`, unless `anonymize` is `true`.

While submissions should use US Letter paper, you can switch the paper size to A4 (e.g., to print a draft before submission) with the `paper` parameter:

- **`paper`** (string): `"us-letter"` (default) or `"a4"`.
  The text block is 7 × 9.25 inches on either paper; the right and bottom margins follow from the paper size.

### Bibliography

Call `bibliography()` at the end of your document:

```typst
#import "@preview/cogsci-conference:0.1.4": cogsci

#show: cogsci.with(title: [CogSci Typst Template])

As shown by @August2007.

#bibliography("bibliography.bib")
```

Typst's `bibliography()` function accepts a BibLaTeX `.bib` file or a Hayagriva `.yaml`/`.yml` file. The template uses the APA citation style with a hanging indent of 1/8 inch.

**Note**: If passing a `.bib` file, use the Bib***La***TeX format (not BibTeX).

### Figures and Tables

To float a figure or table to the top or bottom of its column, give it a `placement` (e.g., `placement: top`).
Add `scope: "parent"` to a floating figure to set it across both columns.

### Equations

Display equations are numbered, and you can refer to a labeled one in the text:

```typst
#import "@preview/cogsci-conference:0.1.4": cogsci

#show: cogsci.with(title: [CogSci Typst Template])

We define $phi$ as:
$ phi := (1 + sqrt(5)) / 2 $ <def1>
and use @def1 below.
```

To leave a display equation unnumbered, write it as `#math.equation(block: true, numbering: none, $ … $)`.

Typst lets a formula that is too wide run into its number, so keep numbered equations narrower than the column.

## Requirements

- Typst `v0.15.0` or later (use the [web app](https://typst.app/) or [install locally](https://github.com/typst/typst?tab=readme-ov-file#installation), e.g., with `brew install typst`).
- [TeX Gyre Termes](https://www.gust.org.pl/projects/e-foundry/tex-gyre/termes) and [TeX Gyre Termes Math](https://www.gust.org.pl/projects/e-foundry/tg-math/download) fonts.
  - The Typst web app includes these fonts automatically. For local compilation, download the OTF files from the links above and either install them system-wide or pass the directory containing the OTF files to the compiler.

## License

This template is distributed under the MIT License.

## Related

Latest submission guidelines: <https://cognitivesciencesociety.org/submissions/>.

Cognitive Science Society template repository (includes 6-page full paper and 2-page short summary examples that use this template): <https://github.com/neilbramley/cogscisoc/>.

## Author

[![GitHub: daeh](https://img.shields.io/badge/github-daeh-181717?style=for-the-badge&logo=github)](https://github.com/daeh) [![Personal website: daeh.info](https://img.shields.io/badge/personal%20website-daeh.info-orange?style=for-the-badge)](https://daeh.info) [![Bluesky: @dae.bsky.social](https://img.shields.io/badge/bsky-@dae.bsky.social-skyblue?style=for-the-badge&logo=bluesky)](https://bsky.app/profile/dae.bsky.social)

[^font-warning]: Typst warns about every font in the template's list that it cannot find,
    so you may see `unknown font family: times new roman` (e.g., in the Typst web app).
    Times New Roman is only a fallback after TeX Gyre Termes; if TeX Gyre Termes is available, ignore the warning.

[^author-metadata]: Author names from `format-authors()` set the PDF author metadata; custom content does not.
