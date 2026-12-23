# KDD 2027 · golden-kdd

KDD 2027 research papers in the ACM conference style. This unofficial layout follows the [venue materials](https://kdd2027.kdd.org/research-track-call-for-papers/) for ACM SIGKDD Conference on Knowledge Discovery and Data Mining. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/golden-kdd:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/golden-kdd:0.1.0": paper, bib-style, appendix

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

The research-track layout uses two columns and outer review rulers. Use `concepts` for CCS content and `balance: false` to turn off short final-page balancing. Set `paper-id` only if the track requests it. It appears below the anonymous byline and in even-page review headers.

Supply a DOI and rights notice only when assigned. Check track-specific page limits, the reference block and any spanning floats.

## Appendices

Place the optional appendix after the references in the same PDF. The submission keeps the two-column paper layout. The camera-ready page limit also covers the references and appendix.

```typst
#import "@preview/golden-kdd:0.1.0": appendix

#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Sections and subsections use `A` and `A.1`. Third-level headings such as `=== Case analysis` use `A.1.1` and run into the paragraph. Cite the first section with `@app:proofs` for “Appendix A”.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Linux Libertine O → Libertinus Serif.
- Display uses Linux Biolinum O → Libertinus Sans → Libertinus Serif.
- Monospace uses Inconsolatazi4 → Inconsolata → DejaVu Sans Mono.
- Math uses Libertinus Math → New Computer Modern Math.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Golden treats knowledge discovery as panning for gold in a dataset. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
