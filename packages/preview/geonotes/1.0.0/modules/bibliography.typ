// ============================================================================
// GeoNotes — Gestione nativa della bibliografia e delle citazioni
// ============================================================================

#import "utilities.typ": active-palette, geonotes-config-state

/// Applica le impostazioni globali alla bibliografia nativa di Typst.
/// In questo modo è possibile usare direttamente `#bibliography("file.bib")`
/// da qualunque documento, ereditando titolo in italiano, stile e tipografia.
#let apply-bibliography(cfg, body) = {
  let pal = active-palette(cfg)

  set cite(form: "normal")
  set bibliography(
    title: cfg.bibliografia.titolo,
    style: cfg.bibliografia.stile,
  )

  show bibliography: it => {
    set par(justify: true, leading: 0.58em, spacing: 0.55em)
    set text(size: 9.8pt, fill: pal.testo)
    it
  }

  body
}

/// Wrapper opzionale `#bibliografia(...)`.
/// Accetta:
/// - `bytes` letti nel documento chiamante (`read("references.bib", encoding: none)`)
/// - un percorso assoluto alla root del progetto (`"/examples/references.bib"`)
/// - un elemento `#bibliography("references.bib")` già costruito dal chiamante
#let bibliografia(
  fonte,
  titolo: auto,
  stile: auto,
  completa: false,
) = context {
  let cfg = geonotes-config-state.get()
  let bib-title = if titolo == auto { cfg.bibliografia.titolo } else { titolo }
  let bib-style = if stile == auto { cfg.bibliografia.stile } else { stile }

  if type(fonte) == content and fonte.func() == bibliography {
    fonte
  } else {
    bibliography(
      fonte,
      title: bib-title,
      style: bib-style,
      full: completa,
    )
  }
}
