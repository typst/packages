// The package's public API: the thesis template and appendices.
#import "thesis.typ": thesis
#import "appendix.typ": appendix

// Shared with laurea-report-unofficial, which imports them from this package.
// `render-appendices` prints the collected appendices; templates call it at
// the end of the document. `laurea-harvard` is the citation style as bytes,
// for `set bibliography(style: ..)` in another package.
#import "appendix.typ": render_appendices as render-appendices
#let laurea-harvard = read("laurea-harvard.csl", encoding: none)
