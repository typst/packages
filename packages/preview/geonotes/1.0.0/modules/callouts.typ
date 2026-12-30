// ============================================================================
// GeoNotes — Componenti didattici e scientifici (riquadri configurabili)
// ============================================================================
// Regole grafiche:
// - Etichetta e titolo della callout usano `cfg.font.titoli` (sans-serif) e il
//   colore principale (`col.main`) assegnato alla tipologia di riquadro.
// - Bordo laterale in `col.main` e sfondo chiaro poco saturo (`col.light`).
// - Testo interno in `cfg.font.testo` (serif) per piena coerenza di lettura.

#import "palette.typ": resolve-callout-color
#import "utilities.typ": active-palette, current-chapter-number, geonotes-config-state

/// Motore comune per tutti i riquadri didattici.
/// Misura l'altezza reale del contenuto e decide automaticamente se mantenere
/// il riquadro unito (`breakable: false`) oppure permetterne la divisione tra
/// pagine (`breakable: true`) quando supera `soglia-rottura`.
#let callout-box(
  kind: "definizione",
  etichetta: none,
  numero: none,
  titolo: none,
  colore: auto,
  bordo-completo: false,
  testo-piccolo: false,
  contenuto,
) = {
  context {
    let cfg = geonotes-config-state.get()
    let pal = active-palette(cfg)
    let rq = cfg.riquadri

    let swatch = if colore != auto and colore != none {
      // Consente eventualmente di passare un colore per singola istanza
      import "palette.typ": resolve-color
      resolve-color(colore, monocromatico: cfg.monocromatico)
    } else {
      resolve-callout-color(cfg, kind)
    }

    let full-label = if numero != none {
      [#etichetta #numero]
    } else {
      etichetta
    }

    // Sia l'etichetta che il titolo della callout ereditano `swatch.main`
    let header-row = block(
      width: 100%,
      above: 0pt,
      below: 5.5pt,
      sticky: true,
      {
        text(
          font: cfg.font.titoli,
          size: 8.4pt,
          weight: "bold",
          tracking: 0.08em,
          fill: swatch.main,
          upper(full-label),
        )
        if titolo != none {
          h(0.5em)
          text(font: cfg.font.titoli, weight: "semibold", fill: swatch.main, [·])
          h(0.5em)
          text(
            font: cfg.font.titoli,
            size: 9.8pt,
            weight: "semibold",
            fill: swatch.main,
            titolo,
          )
        }
      },
    )

    let inner-body = {
      set text(font: cfg.font.testo, fill: pal.testo)
      if testo-piccolo {
        set text(size: 0.94em)
        contenuto
      } else {
        contenuto
      }
    }

    let outer-border = swatch.main.transparentize(74%)
    let stroke-spec = if bordo-completo {
      (left: rq.spessore-bordo + swatch.main, rest: 0.55pt + outer-border)
    } else {
      (
        left: rq.spessore-bordo + swatch.main,
        top: 0.4pt + outer-border,
        right: 0.4pt + outer-border,
        bottom: 0.4pt + outer-border,
      )
    }

    let render-block(can-break) = block(
      width: 100%,
      above: rq.spazio-esterno,
      below: rq.spazio-esterno,
      inset: (x: rq.padding-x, y: rq.padding-y),
      fill: swatch.light,
      stroke: stroke-spec,
      radius: (right: rq.raggio, top-left: 1pt, bottom-left: 1pt),
      breakable: can-break,
      {
        header-row
        inner-body
      },
    )

    layout(avail => {
      let measured = measure(width: avail.width, render-block(true))
      let can-break = measured.height > rq.soglia-rottura
      render-block(can-break)
    })
  }
}

/// Restituisce il numero formattato (es. "1.2" o "2") per un contatore di callout
#let format-callout-number(cfg, cnt) = {
  let n = cnt.get().first()
  if cfg.numerazione-per-capitolo and cfg.stile-capitolo != "nessuno" {
    let ch = current-chapter-number()
    if ch > 0 { [#ch.#n] } else { [#n] }
  } else {
    [#n]
  }
}

/// 6.1 Definizione — `#definizione(titolo: none, numerata: auto, colore: auto)[...]`
#let definizione(titolo: none, numerata: auto, colore: auto, contenuto) = {
  let cnt = counter("geonotes-definizione")
  context {
    let cfg = geonotes-config-state.get()
    let use-num = if numerata == auto { cfg.riquadri.numerazione-definizioni } else { numerata }
    if use-num { cnt.step() }
  }
  context {
    let cfg = geonotes-config-state.get()
    let use-num = if numerata == auto { cfg.riquadri.numerazione-definizioni } else { numerata }
    let num = if use-num { format-callout-number(cfg, cnt) } else { none }

    callout-box(
      kind: "definizione",
      etichetta: "Definizione",
      numero: num,
      titolo: titolo,
      colore: colore,
      contenuto,
    )
  }
}

/// 6.2 Concetto chiave — `#concetto(titolo: none, colore: auto)[...]`
#let concetto(titolo: none, colore: auto, contenuto) = callout-box(
  kind: "concetto",
  etichetta: "Concetto chiave",
  titolo: titolo,
  colore: colore,
  contenuto,
)

/// 6.3 Osservazione — `#osservazione(titolo: none, colore: auto)[...]`
#let osservazione(titolo: none, colore: auto, contenuto) = callout-box(
  kind: "osservazione",
  etichetta: "Osservazione",
  titolo: titolo,
  colore: colore,
  contenuto,
)

/// 6.4 Attenzione — `#attenzione(titolo: none, colore: auto)[...]`
#let attenzione(titolo: none, colore: auto, contenuto) = callout-box(
  kind: "attenzione",
  etichetta: "Attenzione",
  titolo: titolo,
  colore: colore,
  contenuto,
)

/// 6.5 Esempio — `#esempio(titolo: none, numerata: auto, colore: auto)[...]`
#let esempio(titolo: none, numerata: auto, colore: auto, contenuto) = {
  let cnt = counter("geonotes-esempio")
  context {
    let cfg = geonotes-config-state.get()
    let use-num = if numerata == auto { cfg.riquadri.numerazione-esempi } else { numerata }
    if use-num { cnt.step() }
  }
  context {
    let cfg = geonotes-config-state.get()
    let use-num = if numerata == auto { cfg.riquadri.numerazione-esempi } else { numerata }
    let num = if use-num { format-callout-number(cfg, cnt) } else { none }

    callout-box(
      kind: "esempio",
      etichetta: "Esempio",
      numero: num,
      titolo: titolo,
      colore: colore,
      contenuto,
    )
  }
}

/// 6.6 Approfondimento — `#approfondimento(titolo: none, colore: auto)[...]`
#let approfondimento(titolo: none, colore: auto, contenuto) = callout-box(
  kind: "approfondimento",
  etichetta: "Approfondimento",
  titolo: titolo,
  colore: colore,
  bordo-completo: true,
  testo-piccolo: true,
  contenuto,
)

/// 6.8 Riepilogo — `#riepilogo(titolo: none, colore: auto)[...]`
#let riepilogo(titolo: none, colore: auto, contenuto) = callout-box(
  kind: "riepilogo",
  etichetta: "Riepilogo",
  titolo: titolo,
  colore: colore,
  bordo-completo: true,
  contenuto,
)
