// ============================================================================
// GeoNotes — Sistema di tabelle scientifiche con centratura verticale nativa
// ============================================================================

#import "utilities.typ": active-palette, geonotes-config-state

/// Combina un allineamento orizzontale con `+ horizon` se non è già presente
/// una componente verticale esplicita, garantendo la centratura verticale nativa.
#let with-vertical-center(al) = {
  if al == auto or al == none {
    center + horizon
  } else if type(al) == alignment {
    if al.y == none { al + horizon } else { al }
  } else {
    al
  }
}

/// Applica lo stile editoriale predefinito alle tabelle native di Typst
/// utilizzando il tema cromatico globale, intestazioni sans-serif e celle centrate verticalmente.
#let apply-tables(cfg, body) = {
  let pal = active-palette(cfg)
  let tb = cfg.tabelle

  show figure.where(kind: table): set block(
    breakable: true,
    above: cfg.spazio-figure,
    below: cfg.spazio-figure,
  )

  set table(
    align: center + horizon,
    inset: (x: tb.padding-x, y: tb.padding-y),
    stroke: (x, y) => (
      top: if y == 0 { 1.15pt + pal.tema.main } else if y == 1 { 0.85pt + pal.tema.main } else { 0.35pt + pal.bordo },
      bottom: 0.45pt + pal.bordo,
      left: none,
      right: none,
    ),
    fill: (x, y) => {
      if y == 0 {
        pal.tema.light
      } else if tb.righe-alternate and calc.odd(y) {
        pal.sfondo-neutro
      } else {
        none
      }
    },
  )

  show table.cell.where(y: 0): set text(
    font: cfg.font.titoli,
    size: 9.2pt,
    weight: "semibold",
    fill: pal.tema.dark,
  )

  body
}

/// Funzione dedicata `#tabella(...)` per tabelle scientifiche:
/// - Allineamento verticale sempre al centro (`horizon`) per tutte le celle della riga
/// - Allineamento orizzontale configurabile per colonna (di default: prima colonna a sinistra
///   per etichette/descrizioni e colonne successive centrate per dati numerici)
/// - Intestazioni sans-serif evidenziate e celle in font serif
#let tabella(
  colonne: auto,
  intestazione: (),
  righe: (),
  didascalia: none,
  allineamento: auto,
  larghezza: 100%,
  righe-alternate: auto,
  compatta: false,
  nota: none,
  posizionamento: none,
  etichetta: none,
) = {
  let tbl-content = context {
    let cfg = geonotes-config-state.get()
    let pal = active-palette(cfg)
    let alt = if righe-alternate == auto { cfg.tabelle.righe-alternate } else { righe-alternate }

    let n-cols = if intestazione.len() > 0 {
      intestazione.len()
    } else if righe.len() > 0 {
      righe.first().len()
    } else {
      0
    }

    let col-spec = if colonne != auto {
      colonne
    } else if n-cols > 0 {
      n-cols * (1fr,)
    } else {
      auto
    }

    let resolved-align = if allineamento == auto {
      if n-cols > 0 {
        range(n-cols).map(idx => if idx == 0 { left + horizon } else { center + horizon })
      } else {
        center + horizon
      }
    } else if type(allineamento) == array {
      allineamento.map(with-vertical-center)
    } else if type(allineamento) == function {
      (x, y) => with-vertical-center(allineamento(x, y))
    } else {
      with-vertical-center(allineamento)
    }

    let pad-x = if compatta { 5pt } else { cfg.tabelle.padding-x }
    let pad-y = if compatta { 4.5pt } else { cfg.tabelle.padding-y }
    let font-sz = if compatta { 9pt } else { 9.8pt }

    let has-header = intestazione.len() > 0
    let total-rows = (if has-header { 1 } else { 0 }) + righe.len()

    let tbl = {
      set text(font: cfg.font.testo, size: font-sz, fill: pal.testo)
      set par(justify: false, leading: 0.52em)
      table(
        columns: col-spec,
        align: resolved-align,
        inset: (x: pad-x, y: pad-y),
        fill: (x, y) => {
          if has-header and y == 0 {
            pal.tema.light
          } else if alt and ((has-header and calc.even(y) and y > 0) or (not has-header and calc.odd(y))) {
            pal.sfondo-neutro
          } else {
            none
          }
        },
        stroke: (x, y) => (
          top: if y == 0 {
            1.15pt + pal.tema.main
          } else if has-header and y == 1 {
            0.85pt + pal.tema.main
          } else {
            0.35pt + pal.bordo
          },
          bottom: if y == total-rows - 1 {
            1.05pt + pal.tema.main
          } else {
            none
          },
          left: none,
          right: none,
        ),
        ..if has-header {
          (
            table.header(
              ..intestazione.map(h => text(
                font: cfg.font.titoli,
                size: if compatta { 8.6pt } else { 9.2pt },
                weight: "semibold",
                fill: pal.tema.dark,
                h,
              )),
            ),
          )
        },
        ..righe.flatten(),
      )
    }

    block(width: larghezza, {
      tbl
      if nota != none {
        v(4.5pt)
        align(left, text(font: cfg.font.testo, size: 8.6pt, fill: pal.testo-secondario, style: "italic", nota))
      }
    })
  }

  let fig = figure(
    tbl-content,
    kind: table,
    supplement: [Tabella],
    caption: didascalia,
    placement: posizionamento,
  )

  if etichetta != none {
    [#fig #etichetta]
  } else {
    fig
  }
}
