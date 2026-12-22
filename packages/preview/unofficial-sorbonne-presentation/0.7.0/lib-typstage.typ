// Second entry point: the typstage-based Example/Laboratory/SPH themes
// (PLAN-FUSION.md). Kept separate from lib.typ because both engines define
// the same names (slide, pause, alert, ...). A published package can only be
// imported through its entrypoint, so lib.typ exposes this file as the
// `typstage-themes` module; importing this file directly only works locally.
//
// Re-exports typstage's own building blocks unchanged (a deck may still
// call `slide`, `section`, `contents`, `pause`, `stagger`, `card`, `callout`,
// etc. directly), plus this package's own additions: `sorbonne-typstage-template`,
// `iplesp-typstage-template` and `sph-typstage-template` (play the role
// `sorbonne-template`/`iplesp-template`/`sph-template` play in lib.typ's
// presentate-based themes -- the latter two built on src/typstage/iplesp.typ
// and src/typstage/sph.typ, which themselves import their generic pieces
// from src/typstage/core.typ rather than duplicating them; see those files'
// own module comments -- sph.typ is a straight copy-and-rename of
// iplesp.typ, kept only until the iplesp theme is retired), `alert`/`muted`/
// `subtle` (content helpers, mirroring lib.typ's own presentate-based ones),
// and `highlight-box`/`alert-box`/
// `example-box`/`algorithm-box`/`themed-block` (also mirroring lib.typ's own
// -- a *different* family from typstage's native `card`/`callout`,
// pixel-identical to presentate's own since both call the same
// shared/visuals.typ drawing code), `two-col`/`three-col`/`grid-2x2` plus
// the Example, Laboratory and SPH palettes, which come straight from
// src/shared/ and so are literally the same functions and the same colors
// lib.typ hands out, and `slide-break`/`make-slide-break` (mirrors presentate's own
// manual break, not its automatic allow-slide-breaks -- see slide-break's
// own doc comment in src/typstage/core.typ for why title and depth are both
// required, and make-slide-break's for the shorthand that only saves
// repeating depth).
#import "@preview/typstage:0.3.0": *
#import "src/typstage/core.typ": (
  sorbonne-typstage-template,
  alert, muted, subtle,
  highlight-box, alert-box, example-box, algorithm-box, themed-block,
  slide-break, make-slide-break,
)
#import "src/typstage/iplesp.typ": iplesp-typstage-template
#import "src/typstage/sph.typ": sph-typstage-template
#import "src/shared/visuals.typ": two-col, three-col, grid-2x2
#import "src/shared/faculties.typ": (
  sorbonne-red, sorbonne-blue, sorbonne-lightblue, sorbonne-yellow, sorbonne-text,
)
#import "src/shared/iplesp-palette.typ": (
  iplesp-red, iplesp-blue, iplesp-lightblue, iplesp-yellow, iplesp-green,
  iplesp-teal, iplesp-purple, iplesp-orange, iplesp-slate, iplesp-text,
)
#import "src/shared/sph-palette.typ": (
  sph-red, sph-blue, sph-lightblue, sph-yellow, sph-green,
  sph-teal, sph-purple, sph-orange, sph-slate, sph-text,
)
