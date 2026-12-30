# exzellenz-tum-article

An **unofficial** Typst template for scientific articles in the corporate design
of the Technical University of Munich (TUM). It reproduces the layout of the LaTeX
class `tumarticle` (TUM_Article v2.0): TUM logo with three-line headline, title
block with authors, affiliations, ORCID and e-mail, abstract, headings, captions,
footnotes and the TUM boxes. The positions were measured against the PDF that
pdflatex produces from the LaTeX template.

This template is not affiliated with or endorsed by TUM.

## Usage

You can use this template in the Typst web app by clicking "Start from template"
on the dashboard and searching for `exzellenz-tum-article`.

Alternatively, you can use the CLI to kick this project off using the command

```bash
typst init @preview/exzellenz-tum-article
```

Typst will create a new directory with all the files needed to get you started.

## Fonts

The template uses the free fonts of the LaTeX template:

- **TeX Gyre Termes** (text, `font: "times"`) and **TeX Gyre Heros** (headings)
- **TeX Gyre Termes Math** (formulas)
- optional: TeX Gyre Pagella and TeX Gyre Pagella Math (`font: "palatino"`),
  Libertinus Math (`font: "libertine"`)

Download them from https://www.gust.org.pl/projects/e-foundry/tex-gyre and
install them on your system, or upload the `.otf` files to your web app project.
On the command line you can also point Typst to a folder: `typst compile --font-path fonts main.typ`.
Without these fonts, Typst uses its built-in fonts and the document looks different.

## Configuration

This template exports the `exzellenz-tum-article` function with the following named arguments:

- `lang`: String - `"en"` or `"de"` (default `"en"`)
- `font`: String - `"times"`, `"helvet"`, `"palatino"` or `"libertine"` (default `"times"`)
- `columns`: Integer - `1` or `2` (default `2`)
- `paper`: String - `"a4"` (default), `"a5"`, `"a3"`, `"a2"`, `"a1"`, `"a0"`
- `headline`: String - `"threeliner"` (default), `"twoliner"`, `"oneliner"`, `"logothreeliner"`, `"tumlogo"`
- `title`, `subtitle`: Content
- `authors`: Array of dictionaries with the keys `name`, `affil`, `orcid`, `email` (all except `name` optional)
- `affiliations`: Array of content, or of dictionaries with the keys `mark` and `name`
- `date`: Content - `auto` = today (default), `none` = no date
- `chair`, `department`, `university`: Content - lines of the headline next to the TUM logo
- `department-logo`: Content - logo left of the headline (for `"logothreeliner"`)
- `email-layout`: String - `"multiline"` (default) or `"oneline"`
- `keywords`: Array of strings - PDF keywords

`affil` can be a number, a string or an array (`affil: (1, 2)`). Affiliation numbers
are only printed when there is more than one affiliation.

The template will initialize your project with a sample call to the `exzellenz-tum-article` function.

## Functions for the document body

- `#abstract[...]` - abstract with the blue "Abstract" label
- `= Section`, `== Subsection`, `=== Subsubsection` - numbered headings
- `#paragraph[Title] Text ...` - run-in paragraph heading (like LaTeX `\paragraph`)
- `#tum-box(title: [...], color: tum-blue)[...]` - framed box with title bar
- `#tum-box-variant(...)`, `#tum-box-fill(...)`, `#tum-box-inverse(...)` - other box styles
- `#tum-highlight[...]` - highlighted text
- `#tum-logo(height: 10mm)` - the TUM logo
- `tum-blue`, `tum-orange`, `tum-green`, `tum-ext-red`, ... - TUM colors

Figures float to the top or bottom of the column (`placement: none` keeps a figure
in place, `scope: "parent"` spans both columns). Table captions are set above the
table, figure captions below. Tables have no rules by default; add `table.hline()`
where you want a line.

## Differences to the LaTeX output

- Typst breaks and hyphenates lines itself, so some lines end at different words.
- LaTeX stretches the vertical space so that both columns end on the same line. Typst does not.
- Large integrals in displayed equations are smaller with TeX Gyre Termes Math than with newtxmath.
- Code is set in DejaVu Sans Mono instead of newtxtt.
- `==== Heading` gives a heading on its own line. Use `#paragraph[...]` for a run-in heading.

## Development

The source code is at https://github.com/jhagerer/tum-article-typst.

- `src/lib.typ` exports the public functions, `src/article.typ` contains the template and `template/main.typ` the starter document.
- `scripts/package.sh @preview` installs the package locally as `@preview/exzellenz-tum-article`,
  so that `template/main.typ` compiles before the package is published.
- With [just](https://github.com/casey/just): `just test` (install and compile),
  `just thumbnail` (render `thumbnail.png`), `just package PATH` (copy the package files to PATH).
