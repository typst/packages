// ============================================================================
// GeoNotes — Gestione dei paragrafi e della spaziatura verticale naturale
// ============================================================================

#import "utilities.typ": compute-leading, geonotes-config-state

/// Spazio verticale esplicito fra paragrafi. Il backslash resta il linebreak nativo Typst.
#let pausa() = context {
  let cfg = geonotes-config-state.get()
  v(cfg.spazio-paragrafo-extra, weak: false)
}

/// Configura i paragrafi secondo le norme editoriali GeoNotes:
/// - nessun rientro della prima riga (salvo override)
/// - spaziatura verticale automatica (~0.65em)
/// - interlinea confortevole (~1.25)
/// - testo giustificato senza alterare elenchi, formule o didascalie
#let apply-paragraphs(cfg, body) = {
  let lead = compute-leading(cfg.interlinea)

  set par(
    justify: cfg.allineamento,
    leading: lead,
    spacing: cfg.spazio-paragrafi,
    first-line-indent: cfg.rientro,
  )

  // Nelle didascalie e nelle celle di tabella l'allineamento può restare pulito
  // senza ereditare forzature indesiderate; Typst mantiene comunque il comportamento nativo.
  body
}
