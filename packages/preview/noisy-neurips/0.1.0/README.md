# NeurIPS 2026 · noisy-neurips

NeurIPS 2026 papers with review lines and track options. This unofficial layout follows the [venue materials](https://neurips.cc/Conferences/2026/CallForPapers) for Conference on Neural Information Processing Systems. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/noisy-neurips:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/noisy-neurips:0.1.0": paper, bib-style, appendix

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
- `checklist(source, answers: ())` takes the official questionnaire as a string and an array of answer and justification pairs.

## Venue settings

The main track starts in anonymous review mode. Change `track` for position papers, workshops or other tracks. Creative AI and Education show names by default. Use `preprint: true` for a named draft without the conference notice.

The short example omits the mandatory checklist. Put the unmodified 2026 `checklist.tex` from the author kit beside `main.typ`. Compile with `--input checklist=on`. Unanswered items display red TODO markers. Fill in all 16 answers and justifications in `main.typ`. The parser reads text and does not run TeX. Use the official sources for submission.

## Appendices

Place `#show: appendix` once after the references and before the paper checklist. The rule keeps the current page and switches section numbering to letters.

```typst
#import "@preview/noisy-neurips:0.1.0": appendix

#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

The first two headings read “A Proofs” and “A.1 Lemmas”. Cite the first with `@app:proofs` to print “Appendix A”.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses Latin Modern Mono → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

The last sans-serif fallback is monospaced. For closer spacing, install a proportional family earlier in the list.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Noisy nods to noise in neural signals and stochastic training. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
