#import "@preview/arxivphernalia:0.1.0": *

#show: arxiv.with(
  title: [A Template for the _arXiv_ Style],
  short-title: [_arXiv_ Template],
  authors: (
    (
      name: "John Doe",
      affiliation: (
        [Department of Typstphernalia],
        [Typstmaxxing University],
      ),
      email: "john@typstphernalia.edu",
      orcid: "0000-0006-1337-1729",
      note: [Use a note for a web page, a second address or equal contribution,
        _not_ for acknowledging funding agencies.],
    ),
    (
      name: "Jane Doe",
      affiliation: (
        [Institute of Typstmaxxing],
        [Second University],
      ),
      email: "jane@typstphernalia.edu",
    ),
  ),
  // The date of compilation. Pass a `datetime` to fix it.
  date: auto,
  abstract: [
    We solve P = NP. The abstract is one paragraph that says what you did, how
    you did it and what you found. Readers decide here whether to open the
    paper, so put the main result in it, with a number if you have one. arXiv
    shows the abstract on its own page and in the daily listing, where citations
    and references to sections do not work, so leave them out. The listing
    accepts at most 1920 characters.
  ],
  keywords: ("Complexity Theory", "Second keyword", "More"),
  // classification: ("MSC 2020": ("62F15", "65C05")),
)

= Introduction

Replace this text with your own. Paragraphs are separated by a blank line and
are not indented. Cite a paper with `@key`, as in @vaswani2017attention, or make
the authors part of the sentence: #cite(<metropolis1953equation>, form: "prose")
proposed the method that #cite(<hastings1970monte>, form: "prose") generalized.
Several citations in a row are merged @kingma2014adam @knuth1984texbook.

= Headings: first level <sec:headings>

Label a heading to refer to it, as in @sec:headings.#footnote[Footnotes are
  numbered from 1. The notes of the authors use symbols and do not count.]

== Headings: second level

Displayed equations are numbered. Label one to refer to it, as in @eq:accept.

$
  alpha(x, x') = min(1, (pi(x') q(x | x')) / (pi(x) q(x' | x)))
$ <eq:accept>

=== Headings: third level

Third-level headings are the last ones with a number.

==== Paragraph
Fourth-level headings run into the text. Start the text on the line right after
the heading, without a blank line in between.

= Figures, tables and lists

== Figures

@fig:sample shows a figure. Use `image("plot.svg", alt: "...")` for your own,
and describe it in `alt` for people who use a screen reader.

#figure(
  rect(width: 45%, height: 3cm, fill: luma(94%), stroke: 0.5pt),
  caption: [A sample figure. The caption goes below.],
  alt: "An empty gray rectangle",
) <fig:sample>

== Tables

@tab:neuron has the rules of the `booktabs` package for LaTeX.

#figure(
  table(
    columns: 3,
    align: left,
    toprule,
    table.header(
      table.cell(colspan: 2, align: center)[Part],
      [],
      cmidrule(1, 2),
      [Name], [Description], [Size (µm)],
    ),
    midrule, [Dendrite], [Input terminal],
    [$tilde$100], [Axon], [Output terminal],
    [$tilde$10], [Soma], [Cell body],
    [up to $10^6$], bottomrule,
  ),
  caption: [A sample table. The caption goes above.],
) <tab:neuron>

== Lists

- Items start with a hyphen.
- They can be nested:
  + with numbers,
  + or with more hyphens.

#heading(numbering: none)[Acknowledgments]

Thank your colleagues and your funding agencies here.

// `bibtex` keeps arXiv numbers and web addresses that Typst would drop.
#bibliography(bibtex("refs.bib"))

#show: appendix

= Proofs <app:proofs>

Everything after `#show: appendix` is numbered with letters, as in @app:proofs.
