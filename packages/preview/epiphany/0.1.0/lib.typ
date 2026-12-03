// epiphany: explanatory technical documents that show an idea, say it, then state it formally,
// in a paged PDF and on the web.
//
//   #import "@preview/epiphany:0.1.0": *
//   #show: report.with(title: [...], authors: ((name: [...]),), abstract: [...])
//
// The README documents every primitive and how they combine.

#import "src/theme.typ": default-theme, drawing, theme, web
#import "src/report.typ": appendix, report
#import "src/environments.typ": (
  algorithm, callout, definition, implementation, invariant, lemma, note, pitfall, proof,
  proposition, theorem,
)
#import "src/pseudocode.typ": ensure, ln, pseudocode, require
#import "src/exposition.typ": cards, filmstrip, question, scene, step, story, swatch, takeaway, translate
#import "src/lists.typ": brief
#import "src/live.typ": live
