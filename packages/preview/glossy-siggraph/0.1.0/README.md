# SIGGRAPH 2027 · glossy-siggraph

SIGGRAPH 2027 technical papers in journal style. This unofficial layout follows the [venue materials](https://s2027.siggraph.org/program/technical-papers/) for ACM SIGGRAPH Conference on Computer Graphics and Interactive Techniques. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/glossy-siggraph:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` and `paper-id` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/glossy-siggraph:0.1.0": paper, bib-style, appendix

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

The technical-paper layout uses author–year citations and a journal-style title. Set `teaser` for a wide lead illustration and `paper-id` for review.

The proof omits unassigned journal metadata. Check teaser sizing and the rights line. Use the required publisher sources for submission.

## Appendices

To remain eligible for the Conference Paper track, keep appendices out of the main PDF. Use a separate anonymous document for supplemental material.

```typst
#import "@preview/glossy-siggraph:0.1.0": appendix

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

Glossy describes both a reflective material in rendering and a polished printed page. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
