# ICAPS 2027 · punctual-icaps

ICAPS 2027 papers using the AAAI Press layout. This unofficial layout follows the [venue materials](https://icaps27.icaps-conference.org/calls/cfp/) for International Conference on Automated Planning and Scheduling. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/punctual-icaps:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/punctual-icaps:0.1.0": paper, bib-style, appendix

#show: paper.with(
  title: [When Attention Sees Double],
  authors: ((name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),),
  abstract: [We examine how repeated keys affect softmax attention.],
  review: true,
)

= Introduction
A camera sees a red kite against a blue sky. What happens if the model sees the kite patch twice?
```

- `paper` formats the document. Each author record contains a name, affiliation and email. Use `running-title` to shorten long headers where supported.
- `bib-style` supplies the bibliography style. The starter calls `#bibliography("references.bib", style: bib-style)`.
- `run-in(title, body)` starts a paragraph with an inline heading.
- `keywords` sets PDF metadata in named proofs only. Review drafts omit it.

## Venue settings

ICAPS uses the AAAI Press format. The two-column layout includes a review notice and run-in headings. Override `notice` when you have the required text.

Verify the requirements of your ICAPS track and replace the example notice. Footnote order and line wrapping can differ from the author kit.

## Appendices

Prepare a supplementary appendix as a separate anonymous PDF. Use the same heading style as in the paper.

```typst
#import "@preview/punctual-icaps:0.1.0": appendix

#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Headings stay unnumbered by default. To number them, set `#set heading(numbering: "1.1")` before the main text. Appendices then use `A`, `A.1` and `B`, and `@app:proofs` prints “Appendix A”.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses TeXGyreTermesX → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Punctual is the ideal outcome of a well-planned schedule. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
