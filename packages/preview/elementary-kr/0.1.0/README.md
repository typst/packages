# KR 2026 · elementary-kr

KR 2026 papers with the review topic line. This unofficial layout follows the [venue materials](https://kr.org/KR2026/submission.html) for International Conference on Principles of Knowledge Representation and Reasoning. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/elementary-kr:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/elementary-kr:0.1.0": paper, bib-style, appendix

#show: paper.with(
  title: [When Attention Sees Double],
  authors: ((name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),),
  abstract: [We examine how repeated keys affect softmax attention.],
  keywords: ("self-attention", "softmax"),
  review: true,
)

= Introduction
A camera sees a red kite against a blue sky. What happens if the model sees the kite patch twice?
```

- `paper` formats the document. Each author record contains a name, affiliation and email. Use `running-title` to shorten long headers where supported.
- `bib-style` supplies the bibliography style. The starter calls `#bibliography("references.bib", style: bib-style)`.
- `theorem(kind: …, title: …, body)` sets a numbered theorem with an optional title.
- `proof(body)` sets a proof block.
- `run-in(title, body)` starts a paragraph with an inline heading.

## Venue settings

The review byline uses the content areas in `keywords`. The package also exports `theorem`, `proof` and `run-in` for formal arguments.

Use the 2026 kit when comparing this layout. The custom PDF tag used by the publisher is absent in this draft.

## Appendices

Place appendices after the main text and any acknowledgments, before the references. They count toward the page limit. Upload any supplementary material separately.

```typst
#import "@preview/elementary-kr:0.1.0": appendix

#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Sections and subsections use `A` and `A.1`. Third-level headings stay unnumbered. Cite the first section with `@app:proofs` for “Appendix A”.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Elementary is a detective-fiction wink at the art of logical inference. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
