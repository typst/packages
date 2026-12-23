# RLJ 2026.8.11 · rewarding-rlj

RLJ and RLC papers with a separate contribution cover. This unofficial layout follows the [venue materials](https://rlj.org/authors-guide) for Reinforcement Learning Journal. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/rewarding-rlj:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/rewarding-rlj:0.1.0": paper, bib-style, appendix, supplementary

#show: paper.with(
  title: [When Attention Sees Double],
  authors: ((name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),),
  abstract: [We examine how repeated keys affect softmax attention.],
  contributions: ((claim: [Repeated keys change the attention distribution.], contextualization: [The query stays fixed.]),),
  review: true,
)

= Introduction
A camera sees a red kite against a blue sky. What happens if the model sees the kite patch twice?
```

- `paper` formats the document. Each author record contains a name, affiliation and email. Use `running-title` to shorten long headers where supported.
- `bib-style` supplies the bibliography style. The starter calls `#bibliography("references.bib", style: bib-style)`.

## Venue settings

The first sheet is a cover. Edit `summary` and the `contributions` records in the starter. Each record pairs a claim with context. Manuscript page numbering restarts after the cover.

Keep the cover to one sheet. This package serves RLC and RLJ using the August 2026 rolling style. Check the current journal kit before submission.

## Appendices

Place the appendices before the bibliography. RLJ counts these pages towards
the main text limit. Put supplementary material after the bibliography.

```typst
#import "@preview/rewarding-rlj:0.1.0": appendix, supplementary

#show: appendix
= Proofs <app:proofs>
== First lemma
= Experiments

// Keep your bibliography here.

#show: supplementary
We report the parameters used in each run.
```

The headings use A, A.1 and B. Cite the first with `@app:proofs` for “Appendix A”.
For one unnumbered appendix, use `#heading(numbering: none)[Appendix]` instead.

The supplement starts a new page with the RLJ title, peer review notice and rule. Page, line
and section numbers continue. Either rule can also wrap a block of content,
for example `#supplementary[Additional results.]`.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

The last sans-serif fallback is monospaced. For closer spacing, install a proportional family earlier in the list.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Rewarding is both a reinforcement learning signal and the feeling of a productive experiment. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
