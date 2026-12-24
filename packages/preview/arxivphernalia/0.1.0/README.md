# arxivphernalia

Write arXiv preprints in Typst that look the way arXiv preprints look.

The measurements come from [`arxiv.sty`](https://github.com/kourgeorge/arxiv-style).

<p>
  <img alt="First page of the template, with title, authors, abstract and the first two sections" src="docs/page-1.png" width="49%">
  <img alt="Second page of the template, with a figure, a table, lists and references" src="docs/page-2.png" width="49%">
</p>

## Getting started

In the web app, choose "Start from template" and search for `arxivphernalia`.
On the command line:

```sh
typst init @preview/arxivphernalia:0.1.0
```

This gives you a `main.typ` that shows the common elements of a paper, and a `refs.bib`.
If you would rather start from an empty file, this is enough:

```typ
#import "@preview/arxivphernalia:0.1.0": *

#show: arxiv.with(
  title: [On the Coupling of Markov Chains],
  authors: (
    (
      name: "John Doe",
      affiliation: ([Department of Typstphernalia], [Typstmaxxing University]),
      email: "john@typstphernalia.edu",
      orcid: "0000-0006-1337-1729",
    ),
  ),
  abstract: [We solve P = NP.],
  keywords: ("Complexity Theory"),
)

= Introduction

Every paper starts somewhere.
```

You need Typst 0.14 or later. The default fonts ship with Typst, so there is nothing to install.

## Options of `arxiv`

| Option | Default | Meaning |
| --- | --- | --- |
| `title` | `none` | Title of the paper. |
| `short-title` | `auto` | Title in the running head. `auto` repeats `title`, unless it needs more than two lines there. Then the head stays empty until you set this. |
| `authors` | `()` | Array of dictionaries, see [Authors](#authors). |
| `affiliations` | `(:)` | Shared affiliations by key, see [Authors](#authors). |
| `date` | `auto` | A `datetime` or any content. `auto` is the day you compile. |
| `abstract` | `none` | The abstract. |
| `keywords` | `()` | Array of strings. They also go into the PDF metadata. |
| `classification` | `(:)` | Subject codes, for example `("MSC 2020": ("62F15", "65C05"))`. Printed below the keywords. |
| `notice` | `[A Preprint]` | Text under the title and in the running head. |
| `paper` | `"us-letter"` | Paper size, for example `"a4"`. |
| `font` | `"New Computer Modern"` | Text font, see [Fonts](#fonts). |
| `math-font` | `"New Computer Modern Math"` | Math font. |
| `link-color` | `rgb("#00007f")` | Color of links, citations and references. `none` leaves them black. |
| `stamp` | `none` | arXiv identifier in the left margin, see [Submitting to arXiv](#submitting-to-arxiv). |

Every option can be left out.

### Authors

An author is a dictionary. Only `name` is required, and it has to be a string because it goes into the PDF metadata.

| Key | Meaning |
| --- | --- |
| `name` | Full name. |
| `affiliation` | Content, or an array with one entry per line. |
| `email` | Email address. |
| `orcid` | ORCID iD, bare or as a URL. |
| `note` | A footnote, or an array of them. |

The name and the icon link to the ORCID record. The check digit of the iD is verified, so a mistyped iD is an error and not a link to a stranger.

Authors with the same `note` share one footnote mark. That is how you do equal contribution:

```typ
#import "@preview/arxivphernalia:0.1.0": *

#let equal = [Equal contribution.]

#show: arxiv.with(
  title: [Many Hands],
  authors: (
    (name: "Ada One", affiliation: "stat", note: equal),
    (name: "Bob Two", affiliation: ("stat", "bio"), note: (equal, [Corresponding author.])),
    (name: "Cyd Three", affiliation: "bio"),
  ),
  affiliations: (
    stat: [Department of Typstphernalia, First University],
    bio: [Institute of Typstmaxxing, Second University],
  ),
)
```

The example also shows the second layout. Without `affiliations`, each author gets a block with their own affiliation, which works well for up to four or five people. With `affiliations`, the names are printed together and numbers point to the list of affiliations.

## In the body

`#show: appendix` switches to appendix numbering. Sections after it are A, B and so on, and references to them say "Appendix A".

`toprule`, `midrule`, `bottomrule` and `cmidrule(first, last)` are the rules of LaTeX's booktabs, for use inside `table`. Tables have no other lines by default.

```typ
#import "@preview/arxivphernalia:0.1.0": *

#table(
  columns: 3,
  toprule,
  table.cell(colspan: 2)[Part], [Size],
  cmidrule(1, 2),
  [Name], [Description], [µm],
  midrule,
  [Axon], [Output terminal], [10],
  bottomrule,
)
```

Level 4 and 5 headings (`====`) run into the paragraph, like `\paragraph` in LaTeX. Write the text on the line right after the heading. A blank line in between breaks the paragraph.

Everything else is plain Typst. A `set` rule after `#show: arxiv.with(...)` overrides the template, so `#set math.equation(numbering: none)` turns off equation numbers. `#set page(...)` is the one to watch: Typst starts a new page for it, which leaves the title alone on the first one.

A table in a `figure` does not break across pages unless you ask for it with `#show figure: set block(breakable: true)`.

### Citations

Citations look like natbib's: `@key` gives "[Doe, 1970]" and `#cite(<key>, form: "prose")` gives "Doe [1970]". The reference list is alphabetical, in the manner of `plainnat`. For numbers, pick another style: `#bibliography(bibtex("refs.bib"), style: "ieee")`.

You can bring the `.bib` file of a LaTeX paper as it is. Load it through `bibtex`, as the template does:

```typ no-run
#bibliography(bibtex("refs.bib"))
```

Typst reads BibTeX by itself, but it loses a few things on the way, and `bibtex` puts them back:

- An entry with an arXiv number in `eprint` and no `url` or `doi` gets a link to arXiv. The natbib styles in LaTeX ignore `eprint` too, so this is better than what you had.
- An address in `howpublished = {\url{...}}` becomes the `url` of the entry. Typst would print the `\url` or, if there is a `note`, drop the address.
- `\url{...}` anywhere else becomes the plain address.

Your file is not changed. `bibliography("refs.bib")` still works if you don't need any of this. For several files, write `#bibliography((bibtex("a.bib"), bibtex("b.bib")))`.

Keys with a slash, such as the ones from DBLP, don't work with `@`. Cite them with `#cite(label("DBLP:journals/corr/KingmaB14"))`.

## Fonts

`arxiv.sty` sets text in Times. This template defaults to New Computer Modern because Typst bundles it, and because most of arXiv is set in Computer Modern anyway. For the Times look, pass a font that you have:

```typ
#import "@preview/arxivphernalia:0.1.0": *

#show: arxiv.with(title: [In Times], font: "TeX Gyre Termes")
```

TeX Gyre Termes is a good choice because it has small caps, which the title needs. In a font without them, such as Nimbus Roman, the title is set in ordinary letters.

## Submitting to arXiv

arXiv does not list Typst among its [accepted formats](https://info.arxiv.org/help/submit/index.html), but it accepts PDF.
Its rule against PDFs made from TeX does not concern you.
Compile the paper and upload the PDF by itself.

The defaults meet the [format requirements](https://info.arxiv.org/help/policies/format_requirements.html): 1 inch margins, 10 point type, single spacing. Those requirements also rule out line numbers, margin notes and highlighted text, so take them out of your draft before you submit. File names may only contain letters, digits and `_+-.,=`.

The PDF is tagged for screen readers.
If you give images and equations an `alt` text, it also passes `typst compile --pdf-standard ua-1`.

arXiv prints the identifier in the left margin of the first page itself.
Leave `stamp` alone for the upload. It is there for the copy on your own website, once the paper has a number:

```typ
#import "@preview/arxivphernalia:0.1.0": *

#show: arxiv.with(
  title: [Already on arXiv],
  stamp: (
    id: "2601.01234v1",
    category: "stat.ML",
    date: datetime(year: 2026, month: 1, day: 5),
  ),
)
```

## Differences from `arxiv.sty`

- The text font, as explained above.
- Links are dark blue. LaTeX draws colored boxes around them.
- With shared affiliations, email addresses are listed under the affiliations. The LaTeX template puts them in footnotes.
- Pages are not stretched to equal height, because Typst cannot do that.
- Figures stay where you write them. Pass `placement: auto` to `figure` to let one float.

## License

The package is licensed under either of [Apache License 2.0](LICENSE-APACHE) or [MIT license](LICENSE-MIT), at your option. Copyright 2026 Typstphernalia.

The files in `template/` are the exception. They are under [MIT-0](LICENSE-MIT-0), so your paper owes nobody an attribution.

The ORCID iD icon in `assets/orcid.svg` belongs to ORCID, which [released it under CC0](https://doi.org/10.23640/07243.5008697). "ORCID" and the icon are trademarks of ORCID, Inc.

This is not an official arXiv package. It is not affiliated with, reviewed by or endorsed by arXiv, whose name is a registered trademark.

Unless you say otherwise, any contribution you submit for inclusion in this package is dual licensed as above, without additional terms.
