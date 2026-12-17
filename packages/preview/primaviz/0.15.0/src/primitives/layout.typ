// layout.typ - Re-export hub for layout utilities
//
// Functions are implemented in focused modules:
//   sizing.typ  — resolve-size, page-grid
//   fonts.typ   — text measuring (text-width, text-height, max-text-width), font fitting
//                 (fit-font-size, fit-cell-label, label-fits-inside, try-fit-label),
//                 label thinning (label-stride, spread-indices, thin-indices, fit-pitch)
//                 and placement (pin, place-centered, spread-labels)
//
// This file re-exports everything so existing imports continue to work.

#import "sizing.typ": *
#import "fonts.typ": *
