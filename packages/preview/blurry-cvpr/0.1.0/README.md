# CVPR 2027 · blurry-cvpr

CVPR 2027 papers with numbered lines and citation links. This unofficial layout follows the [venue materials](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) for Conference on Computer Vision and Pattern Recognition. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/blurry-cvpr:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/blurry-cvpr:0.1.0": paper, bib-style, appendix, supplementary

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
- `keywords` sets PDF metadata in named proofs only. Review drafts omit it.

## Venue settings

Review mode prints the confidentiality header and margin line numbers without showing a paper ID. Set `backrefs: false` to suppress links from bibliography entries to citing pages.

Replace the model usage disclosure. Check line numbering and floats after edits. Use the required conference kit for submission.

## Appendices

Use `#show: appendix` for lettered sections (`A.`, `A.1.`, `B.`) within the main page limit. Label a section with `<app:proofs>` and cite it with `@app:proofs` for “Appendix A”.

For a combined proof, place `#show: supplementary` after the bibliography. It starts a new two-column page with the paper title and “Supplementary Material” across both columns. The page number resets to 1 as in `sec/X_suppl.tex`. Section and line numbers continue. Separate the supplementary pages before submitting the main paper.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

The last sans-serif fallback is monospaced. For closer spacing, install a proportional family earlier in the list.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Blurry gives a computer vision system a small challenge before the first page. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
