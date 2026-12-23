# ECCV 2026 · panoramic-eccv

ECCV 2026 papers with a cropped LNCS review page. This unofficial layout follows the [venue materials](https://eccv.ecva.net/Conferences/2026/SubmissionPolicies) for European Conference on Computer Vision. Check the current author instructions before submission.

## Start a paper

```sh
typst init @preview/panoramic-eccv:0.1.0 my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit `title`, `authors`, `keywords`, `abstract` and `paper-id` in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "@preview/panoramic-eccv:0.1.0": paper, bib-style, appendix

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

The review page is cropped to 146 × 217 mm. The named preview restores a full sheet. Set `paper-id` and edit `running-title` as needed.

Bibliography page links default to review mode. The named preview supports ORCID text links. No external logo or institutional font is bundled.

## Appendices

Use `#show: appendix` for lettered sections (`A`, `A.1`, `B`) within the main page limit. Label a section with `<app:proofs>` and cite it with `@app:proofs` for “Appendix A”. The LNCS class keeps the same page layout and unnumbered run-in headings. Send supplementary files separately.

## Fonts and fidelity

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Latin Modern Roman → New Computer Modern.
- Display uses Latin Modern Roman 12 → Latin Modern Roman → New Computer Modern.
- Sans serif uses Latin Modern Sans 8 → Latin Modern Sans → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses Latin Modern Mono 9 → Latin Modern Mono → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

The last sans-serif fallback is monospaced. For closer spacing, install a proportional family earlier in the list.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`. Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

Panoramic evokes stitching different European views into a single image. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
