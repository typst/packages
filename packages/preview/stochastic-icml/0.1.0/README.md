# ICML 2027 · stochastic-icml

ICML 2027 papers with a two-column review layout. This unofficial layout follows the [venue materials](https://icml.cc/Conferences/2027/CallForPapers) for International Conference on Machine Learning. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/stochastic-icml:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/stochastic-icml:0.1.0": paper, bib-style, appendix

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

## Venue settings

The first column reserves space for affiliations and the publication notice. Set `corresponding` to the zero-based contact author index. Set `stretch-abstract: false` for compact spacing after a manual break.

Replace the AI disclosure and impact statement. The review ruler has 55 positions per page. Check the official font and source requirements before submitting.

## Appendices

After the bibliography, use `#show: appendix` to start a new page with one column, as in the ICML example. Use `#show: appendix.with(columns: 2)` to keep two columns. Headings follow `A.`, `A.1.`, `B.` and references such as `@app:proofs` print “Appendix A” for a section labeled `<app:proofs>`. Page numbers and review rulers continue across the break.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Stochastic is a nod to stochastic gradient descent and the occasional unpredictable review. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
