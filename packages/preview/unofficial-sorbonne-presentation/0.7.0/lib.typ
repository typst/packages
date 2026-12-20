#import "src/themes/sorbonne.typ": sorbonne-template, sorbonne-red, sorbonne-blue, sorbonne-lightblue, sorbonne-yellow, sorbonne-text
#import "src/themes/iplesp.typ": iplesp-template, iplesp-red, iplesp-blue, iplesp-lightblue, iplesp-yellow, iplesp-green, iplesp-teal, iplesp-purple, iplesp-orange, iplesp-slate, iplesp-text
#import "src/themes/sph.typ": sph-template, sph-red, sph-blue, sph-lightblue, sph-yellow, sph-green, sph-teal, sph-purple, sph-orange, sph-slate, sph-text
#import "src/themes/aphp.typ": aphp-template, aphp-navy, aphp-blue, aphp-dark, aphp-gold, aphp-text
#import "src/core.typ": slide, focus-slide, figure-slide, figure-slide-split, acknowledgement-slide, equation-slide, ending-slide, cite-box, alert, muted, subtle, appendix, slide-break, two-col, three-col, grid-2x2, highlight-box, alert-box, example-box, algorithm-box, themed-block, note

// Aliases pour la commodité (par défaut vers Example car c'est le plus ancien)
#let template = sorbonne-template

#import "@preview/presentate:0.3.2": pause, meanwhile, jump, marker, uncover, only, fragments, step-item, reveal-item, pdfpc

// Thèmes typstage. Un package publié n'est importable que par son entrypoint
// (`@preview/…:x.y.z/lib-typstage.typ` est refusé par Typst) : ils sont donc
// exposés ici, dans leur propre module car les deux moteurs définissent des
// noms identiques (slide, pause, alert…). Usage :
//   #import "@preview/unofficial-sorbonne-presentation:x.y.z": typstage-themes
//   #import typstage-themes: *
#import "lib-typstage.typ" as typstage-themes
