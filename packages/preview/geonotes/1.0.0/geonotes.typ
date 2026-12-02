// ============================================================================
// GeoNotes — Entrypoint del template editoriale accademico per Typst
// ============================================================================
// Importabile in qualsiasi documento tramite:
//   #import "geonotes.typ": *
//   #show: geonotes.with(titolo: "...", tema: "Blu", docente: "...", anno: "2026/2027")

#import "config.typ": geonotes-config
#import "modules/palette.typ": available-color-names, palette, resolve-color
#import "modules/utilities.typ": geonotes-config-state, resolve-config
#import "modules/typography.typ": apply-typography
#import "modules/paragraphs.typ": apply-paragraphs, pausa
#import "modules/page.typ": start-document-body
#import "modules/headers.typ": build-footer, build-header
#import "modules/headings.typ": apply-headings, render-toc
#import "modules/equations.typ": apply-equations, formula, rif-formula
#import "modules/figures.typ": apply-figures, figura, figura-affiancata, griglia-figure
#import "modules/tables.typ": apply-tables, tabella
#import "modules/bibliography.typ": apply-bibliography, bibliografia
#import "modules/callouts.typ": (
  approfondimento,
  attenzione,
  concetto,
  definizione,
  esempio,
  osservazione,
  riepilogo,
)

/// Funzione principale del template GeoNotes.
/// Accetta qualsiasi opzione definita in `config.typ` come parametro nominato.
#let geonotes(..args, body) = {
  let overrides = args.named()
  let cfg = resolve-config(overrides)

  let doc-author = if cfg.autore != none {
    cfg.autore
  } else if cfg.docente != none {
    cfg.docente
  } else {
    ()
  }

  set document(
    title: cfg.titolo,
    author: doc-author,
  )

  set page(
    paper: cfg.formato,
    margin: cfg.margini,
    numbering: cfg.stile-numero-pagina,
    header: build-header(cfg),
    footer: build-footer(cfg),
  )

  show: doc => apply-typography(cfg, doc)
  show: doc => apply-paragraphs(cfg, doc)
  show: doc => apply-headings(cfg, doc)
  show: doc => apply-equations(cfg, doc)
  show: doc => apply-figures(cfg, doc)
  show: doc => apply-tables(cfg, doc)
  show: doc => apply-bibliography(cfg, doc)

  geonotes-config-state.update(cfg)

  start-document-body(cfg)
  render-toc(cfg)

  body
}
