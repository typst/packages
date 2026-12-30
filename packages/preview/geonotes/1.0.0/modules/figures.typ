// ============================================================================
// GeoNotes — Figure scientifiche, immagini affiancate, griglie e didascalie
// ============================================================================

#import "utilities.typ": active-palette, current-chapter-number, geonotes-config-state

/// Applica le regole globali per figure e didascalie in italiano:
/// - Etichetta ("Figura X.Y —", "Tabella X.Y —") in `cfg.font.titoli` (sans-serif)
///   con il colore del tema globale
/// - Testo della didascalia in `cfg.font.testo` (serif) a corpo ridotto
#let apply-figures(cfg, body) = {
  let pal = active-palette(cfg)

  let fig-numbering = if cfg.numerazione-per-capitolo and cfg.stile-capitolo != "nessuno" {
    (..nums) => context {
      let ch = current-chapter-number()
      if ch > 0 {
        numbering("1.1", ch, ..nums)
      } else {
        numbering("1", ..nums)
      }
    }
  } else {
    "1"
  }

  show figure.where(kind: image): set block(
    above: cfg.spazio-figure,
    below: cfg.spazio-figure,
  )

  show figure.where(kind: image): set figure(
    supplement: [Figura],
    numbering: fig-numbering,
  )

  show figure.where(kind: table): set figure(
    supplement: [Tabella],
    numbering: fig-numbering,
  )

  // Posizionamento canonico: didascalia in basso per immagini, in alto per tabelle
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)

  show figure.caption: it => {
    set text(font: cfg.font.testo, size: 9.2pt, fill: pal.testo-secondario)
    set par(justify: true, leading: 0.55em)
    block(width: 92%, {
      text(
        font: cfg.font.titoli,
        size: 8.9pt,
        weight: "semibold",
        fill: pal.tema.main,
        {
          it.supplement
          if it.numbering != none {
            [ ]
            context it.counter.display(it.numbering)
          }
          [ — ]
        },
      )
      it.body
    })
  }

  body
}

/// Funzione `#figura(...)` per immagini scientifiche centrate, allineate o a tutta larghezza.
#let figura(
  contenuto,
  didascalia: none,
  larghezza: auto,
  allineamento: center,
  posizionamento: none,
  bordo: false,
  etichetta: none,
) = {
  let wrapped = context {
    let cfg = geonotes-config-state.get()
    let pal = active-palette(cfg)

    let inner = if larghezza != auto {
      box(width: larghezza, {
        set image(width: 100%)
        contenuto
      })
    } else {
      contenuto
    }

    let framed = if bordo {
      box(
        stroke: 0.6pt + pal.bordo,
        inset: 4pt,
        radius: 2pt,
        fill: white,
        inner,
      )
    } else {
      inner
    }

    align(allineamento, framed)
  }

  let fig = figure(
    wrapped,
    kind: image,
    supplement: [Figura],
    caption: didascalia,
    placement: posizionamento,
  )

  if etichetta != none {
    [#fig #etichetta]
  } else {
    fig
  }
}

/// Funzione `#figura-affiancata(...)` per disporre più figure affiancate con eventuali
/// etichette secondarie (a), (b), ... in sans-serif e una didascalia numerata comune.
#let figura-affiancata(
  elementi,
  didascalia: none,
  colonne: auto,
  spaziatura: 12pt,
  etichette-lettere: true,
  posizionamento: none,
  etichetta: none,
) = {
  let n = elementi.len()
  let cols = if colonne == auto { n * (1fr,) } else { colonne }

  let content = context {
    let cfg = geonotes-config-state.get()
    let pal = active-palette(cfg)
    let letters = ("a", "b", "c", "d", "e", "f", "g", "h")

    grid(
      columns: cols,
      column-gutter: spaziatura,
      row-gutter: 10pt,
      align: bottom + center,
      ..elementi.enumerate().map(((idx, item)) => {
        let (body, subcap) = if type(item) == dictionary {
          (item.at("contenuto"), item.at("didascalia", default: none))
        } else {
          (item, none)
        }
        let prefix = if etichette-lettere and idx < letters.len() {
          [(#letters.at(idx))]
        } else {
          none
        }

        stack(
          spacing: 5pt,
          {
            set image(width: 100%)
            body
          },
          if prefix != none or subcap != none {
            text(font: cfg.font.testo, size: 8.8pt, fill: pal.testo-secondario, {
              if prefix != none {
                text(font: cfg.font.titoli, weight: "semibold", fill: pal.tema.main, prefix)
                if subcap != none { [ ] }
              }
              if subcap != none { subcap }
            })
          },
        )
      }),
    )
  }

  let fig = figure(
    content,
    kind: image,
    supplement: [Figura],
    caption: didascalia,
    placement: posizionamento,
  )

  if etichetta != none {
    [#fig #etichetta]
  } else {
    fig
  }
}

/// Funzione `#griglia-figure(...)` per tavole comparative o gruppi multi-pannello
#let griglia-figure(
  elementi,
  colonne: 2,
  didascalia: none,
  spaziatura: 10pt,
  posizionamento: none,
  etichetta: none,
) = {
  let cols = if type(colonne) == int { colonne * (1fr,) } else { colonne }
  figura-affiancata(
    elementi,
    didascalia: didascalia,
    colonne: cols,
    spaziatura: spaziatura,
    posizionamento: posizionamento,
    etichetta: etichetta,
  )
}
