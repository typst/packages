# Changelog

Every published version of `@preview/epiphany`, newest first. Versions follow semantic
versioning; before 1.0, a minor version may change what existing documents use, and its entry
says how to migrate.

## 0.1.0

The first release.

- `report`: the title block, abstract, contents and lists of figures, tables and algorithms
  (`lists`, with short titles from `brief`), page and type for the PDF, and the colours (`theme`)
  and fonts (`fonts`) of a document; `appendix` for lettered sections.
- Exposition: `question`, `scene`, `filmstrip`, `step` and `story`, `translate`, `cards`,
  `swatch` and `takeaway`.
- Formal statements and asides: `definition`, `lemma`, `theorem`, `proposition`, `invariant`,
  `proof`, `algorithm`, and the callouts `note`, `pitfall`, `implementation` and `callout`.
- Pseudocode as data: `pseudocode` with `ln`, `require` and `ensure`, drawn in full or with lines
  in focus.
- HTML export (Typst 0.15): every primitive writes semantic elements with `ep-` classes, styled by
  `web/epiphany.css`; a document is a standalone web page, or is hosted by a site with
  `web: (standalone: false)`. `drawing` makes a Typst drawing an inline SVG.
- Live figures: `live` is an interactive figure on the web and a still picture with a link in the
  PDF; `web/live.js` provides `register` and `lightLines` for the page's widgets.
- The template, `typst init @preview/epiphany:0.1.0`: one section in the recommended order.
- Licensed under MIT No Attribution: a document started from the template carries no license
  notice.
