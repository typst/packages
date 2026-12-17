# jaunty-jais

Manuscript template for submissions to the *Journal of the Association for
Information Systems* (JAIS). It follows the journal's
[author information](https://aisel.aisnet.org/jais/authorinfo.html) and
[style guide](https://aisel.aisnet.org/jais/style_for_authors.pdf):
Times New Roman 12 pt, double-spaced, numbered headings, JAIS table and figure
formatting, footnotes, and APA 7th edition references. The manuscript is
anonymous by default for double-blind review, and the same file builds a named
version.

This is an unofficial template, not affiliated with JAIS or the Association for
Information Systems. Check the current guidelines before you submit.

## Usage

Start a project from the template:

```sh
typst init @preview/jaunty-jais:0.2.2
```

Or set up a document yourself:

```typst no-run
#import "@preview/jaunty-jais:0.2.2": jais, appendix, anon, acknowledgments, note

#show: jais.with(
  title: [Your Manuscript Title],
  authors: (
    (name: [Ann Author], affiliation: [Some University], email: "ann@example.edu"),
  ),
  abstract: [Your abstract.],
  keywords: ("Keyword One", "Keyword Two"),
)

= Introduction

Prior work @smith2020example shows ...
Data came from #anon[Some University]'s registrar.

#acknowledgments[We thank ...]

#bibliography("references.bib", title: "References")

#show: appendix

= Survey Instrument
```

## Parameters

### `jais`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `[Untitled]` | Manuscript title |
| `authors` | array of dictionaries | `()` | Each has `name` and optional `affiliation` and `email`. Printed only when `anonymous` is false |
| `anonymous` | `auto` or bool | `auto` | Leave authors, acknowledgments and `anon[...]` text out, and keep names out of the PDF metadata. `auto` is true unless you compile with `--input anonymous=false` |
| `notes` | `auto` or bool | `auto` | Show `note[...]` drafting notes. `auto` shows them in the named build only |
| `dois` | bool | `false` | Print DOIs in the reference list. JAIS doesn't routinely use them |
| `abstract` | content or `none` | `none` | Abstract |
| `keywords` | array of strings | `()` | Keywords |
| `paragraph-style` | string | `"block"` | `"block"` for unindented paragraphs with space between them (as in the JAIS style guide), or `"indent"` for first-line indents |

### Anonymous and named builds

JAIS review is double-blind. With the default `anonymous: auto`, the
manuscript compiles anonymously, and the command line switches it:

```sh
typst compile main.typ                                    # anonymous, for submission
typst compile --input anonymous=false main.typ named.pdf  # with authors
```

Setting `anonymous: true` or `false` in the file overrides the command line.
The anonymous build leaves out:

- the author block under the title, and the author names in the PDF metadata
- `#acknowledgments[...]`, an unnumbered "Acknowledgments" section you put
  before the bibliography (during review, acknowledgments go in the cover
  letter)
- `#anon[...]` text, which is replaced with "[masked for review]". Use it for
  anything that identifies you: institutions, IRB protocol numbers, funding,
  links to your own materials. `#anon(mask: [XXXX])[2023-114]` sets a
  different mask.
- `#note[...]` drafting notes, unless you set `notes: true`

Self-citations in the third person ("Smith (2020) found ...") don't need
masking. Check the PDF before you submit: anything outside `anon` still prints.

### `appendix`

`#show: appendix` starts a new page and switches level-1 headings to
"Appendix A. Title", "Appendix B. Title", with subsections numbered A.1, A.2.
Tables and figures are numbered A1, A2, ... in each appendix, and `@label`
references to appendix headings read "Appendix A". Put it after the
bibliography.

`#show: appendix.with(online: true)` numbers an online appendix instead:
"Online Appendix S1. Title", subsections S1.1, tables S1.1, S1.2. Use it in a
separate file that starts with `#show: jais.with(...)`.

### `xref`

`#xref(<label>, "S4")` is a normal reference when `<label>` is in the current
document, and otherwise prints "Online Appendix S4" (for an appendix name
starting with "S") or "Appendix A in the article". Use it when the article and
an online appendix refer to each other.

### `note`

`#note[...]` prints a small red "NOTE:" for your co-authors. `tag:` changes
the label, e.g. `let check = note.with(tag: [AUTHOR CHECK])`.

## Formatting

- **Headings** are numbered 1, 1.1, 1.1.1 and bold. JAIS allows at most three
  levels and wants the main words capitalized. Type the capitalization yourself.
  As in the JAIS style guide, they are 14, 12 and 11 pt by level, with the
  text starting 0.3, 0.4 and 0.5 in from the margin. The title, headings and
  captions are dark blue (#1F497D).
- **The title** is 18 pt bold, centered and single-spaced, like the style
  guide's own. Capitalize its main words.
- **Tables** get a caption above the table, 1/4 pt borders between cells and a
  bold header row (mark the first row with `table.header`). Table text is
  10 pt and single-spaced, with the first column left-aligned and the rest
  centered; pass `align:` to a table to change that. Put table notes in the
  last row, e.g. `table.cell(colspan: 3, align: left)[_Note:_ ...]`. In cells,
  capitalize only the first word.
- **Figures** get a caption below. Keep figures and tables portrait-width.
  JAIS can't take landscape pages in the body, so put a wide table in an
  appendix on a landscape page: `#page(flipped: true)[#figure(...)]`.
- **Footnotes** use `#footnote[...]`. JAIS doesn't use endnotes. Footnote
  text starts at the margin, one space after the number.
- **Long quotations** (more than 40 words) written with
  `#quote(block: true, attribution: [@key[p. 10]])[...]` are indented and
  italicized. The citation follows the quotation's closing period and isn't
  italicized.
- **Dashes:** JAIS uses no en dashes, so the template prints every en dash
  (including `--` and page ranges in references) as a hyphen. Use `---` for
  em dashes.

## References

Citations use the standard APA 7th edition style. The bundled `apa.csl` (the
unmodified file from the
[CSL styles repository](https://github.com/citation-style-language/styles))
is applied automatically, so call `#bibliography(...)` without a `style:`
argument. Use `#cite(<key>, form: "prose")` for narrative citations such as
"Creswell and Creswell (2017)": as JAIS asks, narrative citations join authors
with "and" and parenthetical ones with "&".

The reference list is single-spaced with 6 pt between entries, as in the
style guide's own list, so a long list doesn't eat into the page limit.

JAIS departs from APA in a few ways. It doesn't routinely use DOIs, so the
template leaves them out of the reference list (set `dois: true` to print
them). It needs no page numbers for conference proceedings, and no dates or
locations for conference presentations. Page ranges use hyphens.

The template also corrects three quirks of Typst's citation engine: a title
ending in "?" or "!" no longer gets an extra period, entries with only a year
no longer print "(2024,)", and narrative citations no longer print "&".

Typst prints titles as your `.bib` file has them. APA and JAIS want sentence
case for article, book and conference paper titles ("Research design:
Qualitative, quantitative, and mixed methods approaches") and title case for
journal and proceedings names, so fix the case in the `.bib` file.

One quirk it can't correct: an `@incollection` entry (what Zotero exports for
a chapter in an edited book) prints the book title twice
([typst/hayagriva#309](https://github.com/typst/hayagriva/issues/309)).
Change those entries to `@inbook`; with an `editor` field they print the
correct APA form, "In M. P. Zanna (Ed.), _Book title_ (Vol. 40, pp. 193-236).
Publisher."

## Fonts

The template needs Times New Roman. Without it, Typst warns "unknown font
family" and sets the document in its default typeface instead.

- **Windows and macOS** have the font already.
- **typst.app** doesn't have it. Upload the font files (`times.ttf`,
  `timesbd.ttf`, `timesi.ttf`, `timesbi.ttf` from a Windows or macOS machine)
  to your project, and Typst will find them.
- **Elsewhere** (Linux, or to keep the fonts with the project), put the files
  in a folder such as `fonts/` and point Typst at it. The command line doesn't
  look in project folders by itself:

  ```sh
  typst compile --font-path fonts main.typ
  ```

  or set `TYPST_FONT_PATHS=fonts` in your environment.

## Other JAIS requirements

The template doesn't enforce these:

- Research articles longer than 15,000 words get extra scrutiny. Manuscripts
  over 65 pages, including everything, are not sent out for review.
- Only text inside `#anon[...]` is masked. Check the anonymous PDF for
  anything else that identifies you.
- At least one author must be an AIS member.
- The cover letter states the paper category, the word count (including
  references and appendices) and 2–3 suggested senior editors, and includes the
  GenAI transparency form.

## License

The `template/` directory is MIT-0. The bundled `apa.csl` is CC BY-SA 3.0, from
the [CSL styles repository](https://github.com/citation-style-language/styles).
Everything else is MIT. See [LICENSE](LICENSE).
