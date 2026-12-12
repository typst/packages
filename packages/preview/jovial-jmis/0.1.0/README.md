# jovial-jmis

Manuscript template for submissions to the *Journal of Management Information
Systems* (JMIS). It follows the journal's
[Information for Contributors](https://www.jmis-web.org/info-for-contributors):
12-point Times New Roman, double-spaced, left-justified text with numbered
pages, an anonymized manuscript, figures and tables collected at the end of the
paper, and JMIS-style numbered references. The same requirements appear in
Taylor & Francis's
[instructions for authors](https://www.tandfonline.com/action/authorSubmission?show=instructions&journalCode=mmis20).

This is an unofficial template, not affiliated with JMIS or Taylor & Francis.
Check the current guidelines before you submit.

## Usage

Start a project from the template:

```sh
typst init @preview/jovial-jmis:0.1.0
```

This creates two files:

- `main.typ`: the anonymized manuscript
- `title-page.typ`: the title page for your cover letter. JMIS wants author
  names, affiliations, contact details, funding and author bios there, not in
  the manuscript.

Compile each one to its own PDF. The manuscript looks like this:

```typst
#import "@preview/jovial-jmis:0.1.0": jmis

#show: jmis.with(
  title: [Your Manuscript Title],
  abstract: [Up to 150 words, with no citations.],
  keywords: ("keyword one", "keyword two"),
)

= Introduction

Prior work @smith2020example shows ...

#bibliography("references.bib", title: "References")
```

## Parameters

### `jmis`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `[Untitled]` | Manuscript title |
| `abstract` | content or `none` | `none` | Abstract (JMIS limit: 150 words, no citations) |
| `keywords` | array of strings | `()` | Key words and phrases |
| `figures-at-end` | bool | `true` | Move figures and tables to the end of the paper, one per page, and leave "[Insert Figure 1 about here]" in the text. Set `false` to keep them inline while drafting. |
| `heading-numbering` | `none` or string | `none` | Heading numbering pattern, e.g. `"1.1"` |
| `paragraph-style` | string | `"indent"` | `"indent"` for first-line indents, or `"block"` for unindented paragraphs with space between them |

### `jmis-title-page`

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `title` | content | `[Untitled]` | Manuscript title |
| `authors` | array of dictionaries | `()` | Each needs `name` and `affiliation`. Optional: `address`, `email` (string), `phone`, `bio` |
| `corresponding` | int | `0` | Index (from 0) of the corresponding author |
| `funding` | content or `none` | `none` | Funding sources |
| `acknowledgments` | content or `none` | `none` | Other acknowledgments |

## Figures and tables

Write figures and tables where they belong in the text, with labels as usual.
The template moves them to the end and leaves a placement marker, and
references such as `@fig:design` still give the right number. Table captions
go above the table, and figure captions go below.

## References

Citations use the JMIS numbered style: references are sorted alphabetically
and numbered, and cited in the text as `[3]`. The bundled
`journal-of-management-information-systems.csl` is applied automatically, so
call `#bibliography(...)` without a `style:` argument. For a page number, write
`@key[p. 42]`, which gives `[3:p. 42]`. Name authors in running text yourself,
e.g. `Creswell and Creswell @creswell2017research`.

JMIS only requires the exact reference format after acceptance. At submission
the list needs to be alphabetized and numbered.

## Other JMIS requirements

The template doesn't enforce these:

- The complete manuscript should generally not exceed 40 pages, unless the
  cover letter gives a persuasive justification. An online appendix can go in
  a separate file.
- Keep the manuscript anonymous. References to your own work may stay in the
  reference list. A survey instrument that isn't in the paper goes in a
  separate anonymized attachment.
- The cover letter can nominate non-conflicting reviewers.
- Email the manuscript and the cover letter as two attachments to the
  address on the contributors page, with the subject line "JMIS Submission".
- Taylor & Francis's checklist also asks for 3–6 keywords, a disclosure
  (competing interests) statement, a declaration of generative AI use, and a
  data availability statement. Put these on the title page or at the end of
  the manuscript. `jmis-title-page` has `funding` and `acknowledgments`, and
  any extra content after the show rule appears at the end of the title page.

## License

The `template/` directory is MIT-0. The bundled CSL file is CC BY-SA 3.0, from
the [CSL styles repository](https://github.com/citation-style-language/styles).
Everything else is MIT. See [LICENSE](LICENSE).
