# IJCAI 2027 · jet-lagged-ijcai

IJCAI 2027 papers with an optional submission ID. This unofficial layout follows the [venue materials](https://ijcai.org/authors_kit/) for International Joint Conference on Artificial Intelligence. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/jet-lagged-ijcai:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` and `paper-id` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/jet-lagged-ijcai:0.1.0": paper, bib-style, appendix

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

Change `paper-id` or set it to `none`. For a named review track, set `anonymous: false` while retaining the review line numbers.

Replace the AI disclosure and follow the authorship policy. This draft omits the submission-specific PDF TemplateVersion field. Use the official author kit to produce the submission.

## Appendices

Place content appendices after the main text and before the unnumbered statements and references. They count toward the page limit. Upload any supplementary material separately.

```typst
#import "@preview/jet-lagged-ijcai:0.1.0": appendix

#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Sections and subsections use `A` and `A.1`. Third-level headings stay unnumbered. Cite the first section with `@app:proofs` for “Appendix A”.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

The last sans-serif fallback is monospaced. For closer spacing, install a proportional family earlier in the list.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Jet-lagged plays on crossing time zones to meet at an international joint conference. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
