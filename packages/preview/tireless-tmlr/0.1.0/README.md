# TMLR · tireless-tmlr

TMLR articles with review and preprint modes. This unofficial layout follows the [venue materials](https://www.jmlr.org/tmlr/) for Transactions on Machine Learning Research. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/tireless-tmlr:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/tireless-tmlr:0.1.0": paper, bib-style, appendix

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

The default is an anonymous journal draft. A named proof shows a publication header only when you supply `publication-date`. Set `openreview` to the public forum URL when assigned. Use `preprint: true` to suppress both fields even if a date is set.

Use the public forum URL and the assigned publication month only when available. Check line breaks after changing fonts or bibliography data.

## Appendices

Place `#show: appendix` once after the references. The rule keeps the current page and switches section numbering to letters.

```typst
#import "@preview/tireless-tmlr:0.1.0": appendix

#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

The first two headings read “A Proofs” and “A.1 Lemmas”. Cite the first with `@app:proofs` to print “Appendix A”.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Latin Modern Roman → New Computer Modern.
- Sans serif uses Latin Modern Sans → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses Latin Modern Mono → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

The last sans-serif fallback is monospaced. For closer spacing, install a proportional family earlier in the list.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Tireless is a nod to year-round rolling submissions. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
