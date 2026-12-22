// Aliases spelled as in the LaTeX `sidenotes` package, for anyone porting a
// document across. The kebab-case names in the other modules are canonical.

#import "config.typ": set-caption-vpos
#import "notes.typ": margin-note, side-text, sidenote, sidenote-mark, sidenote-text
#import "figures.typ": margin-figure, margin-table, side-caption, wide-block, wide-figure, wide-table

#let sidenotemark = sidenote-mark
#let sidenotetext = sidenote-text
#let marginnote = margin-note
#let sidetext = side-text
#let sidecaption = side-caption
#let sidecaptionvpos = set-caption-vpos
#let marginfigure = margin-figure
#let margintable = margin-table
#let widefigure = wide-figure
#let widetable = wide-table
#let widetext = wide-block
