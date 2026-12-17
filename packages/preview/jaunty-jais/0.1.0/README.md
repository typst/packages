# jaunty-jais

Manuscript template for submissions to the *Journal of the Association for
Information Systems* (JAIS). It follows the journal's
[author information](https://aisel.aisnet.org/jais/authorinfo.html) and
[style guide](https://aisel.aisnet.org/jais/style_for_authors.pdf):
Times New Roman 12 pt, double-spaced, numbered headings, JAIS table and figure
formatting, footnotes, and APA 7th edition references.

This is an unofficial template, not affiliated with JAIS or the Association for
Information Systems. Check the current guidelines before you submit.

## Usage

Start a project from the template:

```sh
typst init @preview/jaunty-jais:0.1.0
```

Or set up a document yourself:

```typst
#import "@preview/jaunty-jais:0.1.0": jais, appendix

#show: jais.with(
  title: [Your Manuscript Title],
  abstract: [Your abstract.],
  keywords: ("Keyword One", "Keyword Two"),
)

= Introduction

Prior work @smith2020example shows ...

#bibliography("references.bib", title: "References")

#show: appendix

= Survey Instrument
```

## Parameters

### `jais`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `[Untitled]` | Manuscript title |
| `abstract` | content or `none` | `none` | Abstract |
| `keywords` | array of strings | `()` | Keywords |
| `paragraph-style` | string | `"block"` | `"block"` for unindented paragraphs with space between them (as in the JAIS style guide), or `"indent"` for first-line indents |

### `appendix`

`#show: appendix` starts a new page and switches level-1 headings to
"Appendix A. Title", "Appendix B. Title", with subsections numbered A.1, A.2.
Put it after the bibliography.

## Formatting

- **Headings** are numbered 1, 1.1, 1.1.1 and bold. JAIS allows at most three
  levels and wants the main words capitalized. Type the capitalization yourself.
- **Tables** get a caption above the table, 1/4 pt borders between cells and a
  bold header row (mark the first row with `table.header`). Put table notes in
  the last row, e.g. `table.cell(colspan: 3, align: left)[_Note:_ ...]`. In
  cells, capitalize only the first word.
- **Figures** get a caption below. Keep figures and tables portrait-width; JAIS
  moves anything that needs landscape orientation to an appendix.
- **Footnotes** use `#footnote[...]`. JAIS doesn't use endnotes.
- **Long quotations** (more than 40 words) written with
  `#quote(block: true)[...]` are indented and italicized.

## References

Citations use the standard APA 7th edition style. The bundled `apa.csl` (the
unmodified file from the
[CSL styles repository](https://github.com/citation-style-language/styles))
is applied automatically, so call `#bibliography(...)` without a `style:`
argument. Use `#cite(<key>, form: "prose")` for narrative citations such as
"Creswell & Creswell (2017)".

JAIS departs from APA in a few ways. It doesn't routinely use DOIs, so leave
`doi` fields out of your `.bib` entries. It also needs no page numbers for
conference proceedings, and no dates or locations for conference
presentations.

## Other JAIS requirements

The template doesn't enforce these:

- Research articles longer than 15,000 words get extra scrutiny. Manuscripts
  over 65 pages, including everything, are not sent out for review.
- Keep the manuscript anonymous for double-blind review.
- At least one author must be an AIS member.
- The cover letter states the paper category, the word count (including
  references and appendices) and 2–3 suggested senior editors, and includes the
  GenAI transparency form.

## License

The `template/` directory is MIT-0. The bundled `apa.csl` is CC BY-SA 3.0, from
the [CSL styles repository](https://github.com/citation-style-language/styles).
Everything else is MIT. See [LICENSE](LICENSE).
