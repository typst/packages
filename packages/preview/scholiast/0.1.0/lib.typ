// scholiast — Tufte-style margin notes with the feature set of the LaTeX
// `sidenotes` package, built on `marginalia`.
//
// https://github.com/mruessler/scholiast

#import "src/config.typ": set-caption-vpos, setup, sidenote-counter
#import "src/geometry.typ": resolve-side, widen
#import "src/notes.typ": margin-note, side-text, sidenote, sidenote-mark, sidenote-text
#import "src/figures.typ": (
  margin-figure, margin-table, side-caption, wide-block, wide-figure, wide-table,
)

// LaTeX spellings, for porting existing documents.
#import "src/latex.typ": (
  marginfigure, marginnote, margintable, sidecaption, sidecaptionvpos, sidenotemark, sidenotetext,
  sidetext, widefigure, widetable, widetext,
)
