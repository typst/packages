// ============================================================================
// GeoNotes — Impostazione pagina, copertina editoriale e avvio del corpo
// ============================================================================

#import "utilities.typ": active-palette, geonotes-body-started

/// Genera la pagina di copertina editoriale in stile libro universitario.
/// Tutti gli elementi di titolazione e metadati usano `cfg.font.titoli` (sans-serif)
/// e il tema cromatico globale; l'eventuale descrizione introduttiva usa `cfg.font.testo`.
#let render-cover(cfg) = {
  let pal = active-palette(cfg)

  set par(justify: false, leading: 0.65em, first-line-indent: 0pt)

  block(width: 100%, height: 100%, {
    // Intestazione istituzionale superiore
    if cfg.istituzione != none or cfg.anno != none {
      block(width: 100%, grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        if cfg.istituzione != none {
          box(
            width: 100%,
            text(
              font: cfg.font.titoli,
              size: 8pt,
              weight: "semibold",
              tracking: 0.045em,
              fill: pal.testo-secondario,
              upper(cfg.istituzione),
            ),
          )
        },
        if cfg.anno != none {
          box(
            fill: pal.tema.light,
            stroke: 0.6pt + pal.tema.main.transparentize(55%),
            inset: (x: 8pt, y: 3.5pt),
            radius: 2pt,
            text(
              font: cfg.font.titoli,
              size: 9pt,
              weight: "semibold",
              fill: pal.tema.dark,
              [A.A. #cfg.anno],
            ),
          )
        },
      ))
      v(6pt)
      line(length: 100%, stroke: 0.75pt + pal.bordo)
    }

    v(1fr)

    // Banda laterale architettonica e titolo principale
    block(
      inset: (left: 16pt, top: 6pt, bottom: 6pt),
      stroke: (left: 3.5pt + pal.tema.main),
      {
        if cfg.corso != none {
          text(
            font: cfg.font.titoli,
            size: 10pt,
            weight: "semibold",
            tracking: 0.09em,
            fill: pal.tema.main,
            upper(cfg.corso),
          )
          v(8pt)
        }

        text(
          font: cfg.font.titoli,
          size: 28pt,
          weight: "bold",
          fill: pal.tema.dark,
          hyphenate: false,
          cfg.titolo,
        )

        if cfg.sottotitolo != none {
          v(10pt)
          text(
            font: cfg.font.titoli,
            size: 13pt,
            weight: "regular",
            fill: pal.testo-secondario,
            cfg.sottotitolo,
          )
        }
      },
    )

    if cfg.descrizione != none {
      v(24pt)
      block(
        width: 88%,
        text(
          font: cfg.font.testo,
          size: 10.8pt,
          fill: pal.testo-secondario,
          cfg.descrizione,
        ),
      )
    }

    v(2fr)

    // Blocco metadati inferiori (docente, autore, anno)
    line(length: 100%, stroke: 0.8pt + pal.tema.main.transparentize(40%))
    v(12pt)

    let meta-items = ()
    if cfg.docente != none {
      meta-items.push(([Docente], cfg.docente))
    }
    if cfg.autore != none {
      meta-items.push(([A cura di], cfg.autore))
    }
    if cfg.anno != none and cfg.istituzione == none {
      meta-items.push(([Anno accademico], cfg.anno))
    }

    if meta-items.len() > 0 {
      grid(
        columns: meta-items.len() * (1fr,),
        column-gutter: 18pt,
        ..meta-items.map(((etichetta, valore)) => stack(
          spacing: 3pt,
          text(
            font: cfg.font.titoli,
            size: 8pt,
            weight: "semibold",
            tracking: 0.08em,
            fill: pal.tema.main,
            upper(etichetta),
          ),
          text(
            font: cfg.font.titoli,
            size: 10.5pt,
            weight: "semibold",
            fill: pal.testo,
            valore,
          ),
        )),
      )
    }
  })
}

/// Avvia il corpo principale dopo la copertina.
/// Se `retro-copertina-bianco` è `true` (predefinito), inserisce un'unica pagina
/// bianca intenzionale sul retro della copertina in modo che indice/contenuto
/// inizi sul recto (pagina dispari). In caso contrario passa alla pagina successiva.
#let start-document-body(cfg) = {
  if cfg.copertina {
    render-cover(cfg)
    if cfg.retro-copertina-bianco {
      pagebreak(to: "odd")
    } else {
      pagebreak()
    }
    counter(page).update(1)
  }
  [#metadata("body-start") #geonotes-body-started]
}
