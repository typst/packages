# FeynDrawGram

Render Feynman diagrams drawn in the
[FeynDrawGram web app](https://mbarbieri.it/feyndrawgram/) as native Typst
graphics, with labels typeset by your document.

![Electron and positron annihilating into a virtual photon, which produces a quark pair exchanging a gluon](examples/diagram.svg)

## Usage

1. Draw the diagram in the web app and choose **Typst Export**. You get a
   `.tfdg` file.
2. Put the file next to your document and render it:

```typ no-run
#import "@preview/feyndrawgram:2.0.0": feyndrawgram

#figure(
  feyndrawgram(json("diagram.tfdg")),
  caption: [Quark pair production.],
)
```

The figure above is [diagram.typ](examples/diagram.typ), which renders
[diagram.tfdg](examples/diagram.tfdg).

## Reference

```typ no-run
#feyndrawgram(data, unit: auto, scale: 1)
```

- `data` (dictionary): the diagram file, read with `json`.
- `unit` (auto or length): the output length of one diagram unit. With `auto`
  the diagram has the size shown in the web app.
- `scale` (number): a ratio multiplying `unit`. For example, `scale: 0.5` halves
  the diagram.

`unit` and `scale` resize everything: geometry, stroke widths, dashes, patterns
and MathJax labels. Source-code labels are the exception, as explained below.

## Labels

The web app has two kinds of labels:

- **Source code**: the text is evaluated as Typst markup, so `$p_1$` is Typst
  math. The label takes font and size from your document and does not change size
  with the diagram.
- **MathJax**: the label looks as in the web app, with its own size and color.
  **Typst Export** stores its rendering in the `.tfdg` file.

Source-code labels are evaluated with `eval`, so only render files you trust.

## Diagrams from version 1

Files saved by version 1 of the web app are recognized and drawn by the original
version 1 renderer, so they look the same as before.

The `use-cetz-decorations` parameter of version 1.0.0 no longer exists. If you
need it, keep importing `@preview/feyndrawgram:1.0.0`.

## Authors

Martino Barbieri, Luigi de Gennaro.

## License

Copyright (C) 2026 Martino Barbieri, Luigi de Gennaro. Released under the GNU General Public
License, version 3 or (at your option) any later version. See
[LICENSE](LICENSE).
