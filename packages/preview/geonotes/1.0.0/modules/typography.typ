// ============================================================================
// GeoNotes — Tipografia, distinzione serif/sans-serif, codice, note e link
// ============================================================================

#import "utilities.typ": active-palette, compute-leading

/// Applica tutte le regole tipografiche globali:
/// - Corpo del testo in font serif (`cfg.font.testo`, nessun fallback sans-serif)
/// - Formule matematiche in font dedicato (`cfg.font.matematica`)
/// - Codice e dati tecnici in monospaziato (`cfg.font.codice`)
/// - Note a piè di pagina native in serif a corpo ridotto con linea discreta
/// - Elementi di interfaccia editoriale in sans-serif (`cfg.font.titoli`)
#let apply-typography(cfg, body) = {
  let pal = active-palette(cfg)
  let fn = cfg.note-pie

  set text(
    lang: cfg.lingua,
    region: cfg.regione,
    font: cfg.font.testo,
    size: cfg.dimensione-testo,
    fill: pal.testo,
    hyphenate: true,
  )

  // Font matematico dedicato armonizzato con il testo serif
  show math.equation: set text(font: cfg.font.matematica)

  // Font monospaziato per dati tecnici e codice
  show raw: set text(font: cfg.font.codice, size: 0.85em)

  show raw.where(block: false): it => box(
    fill: pal.sfondo-neutro,
    inset: (x: 3.5pt, y: 0pt),
    outset: (y: 2pt),
    radius: 2pt,
    stroke: 0.4pt + pal.bordo,
    it,
  )

  show raw.where(block: true): it => block(
    width: 100%,
    above: 1.0em,
    below: 1.0em,
    fill: pal.sfondo-neutro,
    stroke: (left: 2pt + pal.tema.main, rest: 0.5pt + pal.bordo),
    inset: (x: 10pt, y: 8pt),
    radius: 2.5pt,
    breakable: true,
    it,
  )

  // Note a piè di pagina native in EB Garamond / serif
  let fn-line-color = if fn.colore-linea == auto {
    pal.tema.main.transparentize(50%)
  } else {
    fn.colore-linea
  }

  set footnote(numbering: "1")
  set footnote.entry(
    separator: line(
      length: fn.lunghezza-linea,
      stroke: fn.spessore-linea + fn-line-color,
    ),
    clearance: fn.distanza-testo,
    gap: fn.spazio-tra-note,
  )

  show footnote.entry: it => {
    set text(
      font: cfg.font.testo,
      size: fn.dimensione,
      fill: pal.testo,
    )
    set par(
      justify: true,
      leading: compute-leading(fn.interlinea),
      first-line-indent: 0pt,
    )
    it
  }

  // Elenchi puntati e numerati coerenti con il tema cromatico attivo
  set list(
    indent: 0.9em,
    body-indent: 0.55em,
    spacing: 0.52em,
    marker: (
      text(fill: pal.tema.main, [▪]),
      text(fill: pal.testo-secondario, [–]),
      text(fill: pal.testo-secondario, [·]),
    ),
  )

  set enum(
    indent: 0.9em,
    body-indent: 0.55em,
    spacing: 0.52em,
  )

  // Collegamenti esterni e riferimenti incrociati tinti con il tema globale
  show link: it => {
    if type(it.dest) == str {
      set text(fill: pal.tema.dark)
      underline(stroke: 0.45pt + pal.tema.main.transparentize(40%), offset: 1.5pt, it)
    } else {
      it
    }
  }

  show ref: it => {
    set text(fill: pal.tema.dark)
    it
  }

  body
}
