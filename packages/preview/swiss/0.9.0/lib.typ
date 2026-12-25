// typst-swiss — Swiss Style documents for Typst.
//   #import "@preview/swiss:0.9.0": *   (swiss new writes the newest release)

// Tokens
#import "src/tokens.typ": defaults, make-tokens, merge, check-tokens, scale-tokens, theme, pitch, leading, line-gap

// Grid
#import "src/grid.typ": span-row, span-width, columns-from, grid-overlay, tracks, hang-width

// Components
#import "src/components.typ": (
  type-size, muted, accent, vu, hrule, label-row, meta-list, marker, tag-line,
  callout, stat, split, md, auto-link,
)
#import "src/i18n.typ": format-date

// Headers and footers: values for their slots
#import "src/band.typ": logo, page-number, page-count, chapter, doc-title, today

// Blocks: code, terminals, quotes, timelines, …
#import "src/blocks.typ": code, source, subfigure, subfigures, format-number, quote-block, timeline, steps, checklist, terminal, file-tree, diff, api-endpoint, qr-code, placeholder

// Templates
#import "src/templates/swiss.typ": swiss
#import "src/templates/cv.typ": cv, cv-section, cv-entry
#import "src/longform.typ": sidenote, margin-note, todo, comment, added, removed, wide, abbr, term, index, part, landscape-page, appendix
#import "src/templates/report.typ": report
#import "src/templates/letter.typ": letter
#import "src/templates/invoice.typ": invoice
#import "src/templates/dossier.typ": dossier
#import "src/templates/summary.typ": summary
#import "src/templates/thesis.typ": thesis
#import "src/templates/slides.typ": slides, statement, focus, full-image
#import "src/templates/poster.typ": poster
#import "src/templates/onepager.typ": onepager
// Study blocks: theorem, definition, lemma, example, proof
#import "src/study.typ": theorem, definition, lemma, example, proof
#import "src/templates/article.typ": article
#import "src/templates/minutes.typ": minutes, decision, action
#import "src/templates/worksheet.typ": worksheet, exercise, solution, blank, choice, lines, squares, points-overview, per-variant
