# tatras-ieee
Typst Template for IEEE papers (two-column style) for use in Slovak language.
This is updated version of the 1st party [Typst template](https://github.com/typst/templates/tree/f9eaec673858c77faa31ba1c659fceb42e400849/charged-ieee) for IEEE papers.

## Usage
You can download this template as `.typ` file or chose it as template in [Typst Universe](https://typst.app/universe).

The template uses the fonts TeX Gyre Termes and TeX Gyre Cursor. The Typst web
app has them; for local compilation install them on your system, otherwise
Typst falls back to other fonts.

## Configuration
You can use following arguments:

- `title`: The paper's title as content.
- `lang`: Language of the labels and of hyphenation: `"sk"` for Slovak
  (default) or `"en"` for English. Labels left at `auto` follow it.
- `authors`: An array of author dictionaries. Each of the author dictionaries
  must have a `name` key and can have the keys `department`, `organization`,
  `location`, `email`, and `orcid`. All keys accept content. A string
  `email` becomes a `mailto:` link and a string `orcid` (e.g.
  `"0000-0002-1825-0097"`) links to orcid.org.
- `thanks`: An unmarked note at the bottom of the first column, like
  `\thanks` in IEEEtran, e.g. for funding (default `none`).
- `pubid`: Publication ID / copyright line centered at the bottom of the first
  page, like `\IEEEpubid` in IEEEtran; both columns of the first page get
  shorter to make room (default `none`). Remember to escape `$` as `\$`.
- `abstract`: The content of a brief summary of the paper or `none`. Appears at
  the top of the first column in boldface.
- `abstract-name`: Label of the abstract: `auto` follows `lang` (default:
  `Abstrakt` / `Abstract`), or any content, e.g. `[Súhrn]`.
- `index-terms`: Index terms to display after the abstract: an array, or a
  single string or content.
- `index-terms-name`: Label of the index terms: `auto` follows `lang`
  (default: `Kľúčové slová` / `Index Terms`), or any content.
- `abstract-name-slovak`, `index-terms-name-slovak`: Deprecated, from 0.1.0.
  `true` gives the Slovak label, `false` the English one, or any content.
  `abstract-name` and `index-terms-name` take precedence.
- `paper-size`: Defaults to `a4`. Specify a [paper size
  string](https://typst.app/docs/reference/layout/page/#parameters-paper) to
  change the page format.
- `bibliography`: The result of a call to the `bibliography` function or `none`.
  Specifying this will configure numeric, IEEE-style citations.
- `bib-name`: The name of the bibliography section (default `auto`:
  `Literatúra` / `References`).
- `figure-reference-supplement`: Name of figures in captions and references
  (default `auto`: `Obr.` / `Fig.`).
- `table-reference-supplement`: Name of tables in captions (in capitals) and
  references (default `auto`: `Tabuľka` / `Table`).
- `section-reference-supplement`: How sections are referred to from within the
  text (default `auto`: `Sekcia` / `Section`).
- `underline-links`: Which external links (URLs, e-mail) are underlined
  (default `2`). References, citations and other internal links are never
  underlined.
    - `0` - no links
    - `1` - links in the body and bibliography only
    - `2` - also links in the front matter (abstract, index terms, `thanks`,
      `pubid`), but not in the author block
    - `3` - all links, including the authors' e-mail and ORCID

## Development
The tests live in the source repository (see `repository` in `typst.toml`),
not in the published package. Run them with `tests/run.sh` (needs `typst`, `python3`, and `pdftotext`
and `pdftoppm` from poppler-utils). Tests in `tests/pass` must compile without
warnings and meet their `// check:`, `// expect-text:` and `// reject-text:`
lines; tests in `tests/fail` must fail with their `// expect-error:` text.
`tests/verify-layout.py` rasterizes a page and checks the text block (edges,
first and last baseline, 56 lines per column) against IEEEtran.cls.
