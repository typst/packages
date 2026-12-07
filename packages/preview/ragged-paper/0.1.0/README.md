# Ragged Paper

Small two-column academic paper with bibliography.

Import it:

```typ
#import "@preview/ragged-paper:0.1.0": ragged-paper

#show: ragged-paper.with(
  title: "My Paper",
  authors: [Ada Example],
  affiliation: [Example Lab],
  abstract: [One paragraph summary.],
)

= Introduction

Your text.
```

Or start from the template, which comes with a figure, a citation, and a
bibliography already wired up:

```bash
typst init @preview/ragged-paper:0.1.0
```

See [example.pdf](example.pdf) for the rendered template.

## Arguments

| Argument | Type | Default | Purpose |
| --- | --- | --- | --- |
| `title` | string | `"Untitled Paper"` | Paper title, also set as the PDF document title |
| `authors` | content | `[]` | Author line, centered under the title |
| `affiliation` | content | `[]` | Smaller line under the authors |
| `abstract` | content | `[]` | Single-column abstract block before the body |

Everything after the abstract is set in two columns. The template deliberately
stays small: set your own fonts, sizes, or numbering on top of it rather than
waiting for options.

## License

MIT-0 — see [LICENSE](LICENSE). You can use, modify, and distribute the template
contents without attribution.

This is a companion template for [TypstRAG](https://github.com/berlogabob/TypstRAG).
The Python RAG itself is not a Typst Universe package.
