// millefeuille — PDF layers (OCG) and PDF annotations for Typst.
//
// The same library, in two languages: `ocgfr` and `annotfr` (comments, error messages and button labels in French)
// and `ocgen` and `annoten` (the same in English). Both expose exactly the same functions.
// `ocg*` holds the layers; `annot*` holds the PDF annotations (annot-note, annot-highlight, annot-attach).
//
//   #import "@preview/millefeuille:0.1.0": ocgen, annoten
//   #import ocgen: *
//   #import annoten: *
//
// or, to keep the names in a namespace:
//
//   #import "@preview/millefeuille:0.1.0": ocgen
//   #ocgen.gap[42]
#import "ocg.typ" as ocgfr
#import "ocg_en.typ" as ocgen
#import "annot.typ" as annotfr
#import "annot_en.typ" as annoten
