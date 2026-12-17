// ============================================================================
// GeoNotes — Gerarchia dei titoli, numerazione solo su livello 1 e indice
// ============================================================================

#import "utilities.typ": active-palette, zero-pad-2

/// Azzera i contatori collegati al capitolo all'ingresso di ogni nuovo capitolo numerato
#let reset-chapter-counters() = {
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  counter(math.equation).update(0)
  counter("geonotes-definizione").update(0)
  counter("geonotes-esempio").update(0)
}

/// Formatta l'apertura di un capitolo (livello 1) in sans-serif (`cfg.font.titoli`)
#let render-chapter-heading(cfg, pal, it) = {
  let is-numbered = it.numbering != none and cfg.stile-capitolo != "nessuno"
  let nums = if is-numbered { counter(heading).at(it.location()) } else { () }
  let ch-num = if nums.len() > 0 { nums.first() } else { 0 }

  let kicker = if is-numbered and ch-num > 0 {
    if cfg.stile-capitolo == "numerato" {
      text(
        font: cfg.font.titoli,
        size: 9.5pt,
        weight: "semibold",
        tracking: 0.1em,
        fill: pal.tema.main,
        [SEZIONE #zero-pad-2(ch-num)],
      )
    } else {
      text(
        font: cfg.font.titoli,
        size: 9.5pt,
        weight: "semibold",
        tracking: 0.12em,
        fill: pal.tema.main,
        [CAPITOLO #ch-num],
      )
    }
  } else {
    none
  }

  let title-text = if is-numbered and ch-num > 0 and cfg.stile-capitolo == "numerato" {
    [#text(fill: pal.tema.main, zero-pad-2(ch-num)) #text(fill: pal.testo-secondario, [—]) #it.body]
  } else {
    it.body
  }

  let opening = cfg.apertura-capitolo

  block(
    width: 100%,
    above: cfg.spaziatura-titoli.cap-sopra,
    below: cfg.spaziatura-titoli.cap-sotto,
    sticky: true,
    {
      if opening == "classica" {
        if kicker != none and cfg.stile-capitolo != "numerato" {
          kicker
          v(6pt)
        }
        text(
          font: cfg.font.titoli,
          size: 21pt,
          weight: "bold",
          fill: pal.tema.dark,
          hyphenate: false,
          title-text,
        )
        v(10pt)
        line(length: 100%, stroke: 1.1pt + pal.tema.main)
      } else if opening == "compatta" {
        if kicker != none and cfg.stile-capitolo != "numerato" {
          kicker
          v(3pt)
        }
        text(
          font: cfg.font.titoli,
          size: 18pt,
          weight: "bold",
          fill: pal.tema.dark,
          hyphenate: false,
          title-text,
        )
        v(6pt)
        line(length: 100%, stroke: 0.75pt + pal.tema.main.transparentize(45%))
      } else {
        // Stile predefinito "editoriale"
        v(6pt)
        line(length: 38pt, stroke: 2.5pt + pal.tema.main)
        v(9pt)
        if kicker != none and cfg.stile-capitolo != "numerato" {
          kicker
          v(5pt)
        }
        text(
          font: cfg.font.titoli,
          size: 21.5pt,
          weight: "bold",
          fill: pal.tema.dark,
          hyphenate: false,
          title-text,
        )
        v(10pt)
        line(length: 100%, stroke: 0.65pt + pal.tema.main.transparentize(60%))
      }
    },
  )
}

/// Applica le regole tipografiche e strutturali per tutti i livelli di titolo.
/// Di default (`profondita-numerazione: 1`), soltanto le intestazioni di livello 1
/// ricevono una numerazione; i livelli 2, 3, 4 e 5 sono privi di numerazione ma
/// mantengono una chiara gerarchia visiva per dimensione, peso, colore e spaziatura.
#let apply-headings(cfg, body) = {
  let pal = active-palette(cfg)

  let heading-numbering = if cfg.stile-capitolo == "nessuno" {
    none
  } else {
    (..nums) => {
      let arr = nums.pos()
      if arr.len() > cfg.profondita-numerazione {
        none
      } else if arr.len() == 1 and cfg.stile-capitolo == "numerato" {
        zero-pad-2(arr.first())
      } else {
        arr.map(str).join(".")
      }
    }
  }

  set heading(
    numbering: heading-numbering,
    supplement: it => if it.depth == 1 { [Capitolo] } else { [Sezione] },
  )

  // Livello 1 — Capitoli: pagebreak(weak: true), nessuna pagina vuota forzata
  show heading.where(level: 1): it => {
    let wants-break = (
      cfg.nuova-pagina-capitolo == true
        or cfg.nuova-pagina-capitolo == "any"
        or cfg.nuova-pagina-capitolo == "always"
    )
    if wants-break {
      pagebreak(weak: true)
    }

    if cfg.numerazione-per-capitolo and it.numbering != none and cfg.stile-capitolo != "nessuno" {
      reset-chapter-counters()
    }

    render-chapter-heading(cfg, pal, it)
  }

  // Livello 2 — Sezioni (senza numerazione per default, sans-serif Bold)
  show heading.where(level: 2): it => block(
    width: 100%,
    above: cfg.spaziatura-titoli.sez-sopra,
    below: cfg.spaziatura-titoli.sez-sotto,
    sticky: true,
    {
      set text(
        font: cfg.font.titoli,
        size: 13.8pt,
        weight: "bold",
        fill: pal.tema.dark,
        hyphenate: false,
      )
      if it.numbering != none {
        let num = if type(it.numbering) == function {
          (it.numbering)(..counter(heading).at(it.location()))
        } else {
          counter(heading).display(it.numbering)
        }
        if num != none and num != "" and num != [] {
          text(fill: pal.tema.main, num)
          h(0.55em)
        }
      }
      it.body
    },
  )

  // Livello 3 — Sottosezioni (senza numerazione per default, sans-serif Semibold)
  show heading.where(level: 3): it => block(
    width: 100%,
    above: cfg.spaziatura-titoli.sottosez-sopra,
    below: cfg.spaziatura-titoli.sottosez-sotto,
    sticky: true,
    {
      set text(
        font: cfg.font.titoli,
        size: 11.4pt,
        weight: "semibold",
        fill: pal.testo,
        hyphenate: false,
      )
      if it.numbering != none {
        let num = if type(it.numbering) == function {
          (it.numbering)(..counter(heading).at(it.location()))
        } else {
          counter(heading).display(it.numbering)
        }
        if num != none and num != "" and num != [] {
          text(fill: pal.tema.main, num)
          h(0.5em)
        }
      }
      it.body
    },
  )

  // Livello 4 — Paragrafi titolati (esclusi dall'indice con profondita-indice: 3)
  show heading.where(level: 4): it => block(
    width: 100%,
    above: cfg.spaziatura-titoli.par-sopra,
    below: cfg.spaziatura-titoli.par-sotto,
    sticky: true,
    text(
      font: cfg.font.titoli,
      size: 10.3pt,
      weight: "semibold",
      fill: pal.tema.main,
      hyphenate: false,
      it.body,
    ),
  )

  // Livello 5+ — Sottoparagrafi
  show heading.where(level: 5): it => block(
    width: 100%,
    above: 9pt,
    below: 4pt,
    sticky: true,
    text(
      font: cfg.font.titoli,
      size: 9.6pt,
      weight: "medium",
      style: "italic",
      fill: pal.testo-secondario,
      it.body,
    ),
  )

  body
}

/// Genera l'indice automatico in italiano con gerarchia spaziale e visiva evidente.
/// Di default `profondita-indice` è `3` (livelli 1, 2, 3 inclusi; livello 4+ esclusi).
#let render-toc(cfg) = {
  let mode = cfg.indice
  if mode == "nessuno" or mode == none or mode == false {
    return none
  }

  let pal = active-palette(cfg)
  let depth = if mode == "sintetico" {
    1
  } else if type(mode) == int {
    mode
  } else {
    cfg.profondita-indice
  }

  show outline: set text(font: cfg.font.titoli)
  set par(leading: 0.62em)
  let toc-style = cfg.stile-indice

  // Livello 1 — Capitoli: grassetto, massima evidenza e ampia spaziatura superiore
  show outline.entry.where(level: 1): it => block(
    width: 100%,
    above: toc-style.capitolo-sopra,
    below: toc-style.capitolo-sotto,
    sticky: true,
    {
      set text(font: cfg.font.titoli, size: toc-style.capitolo-dimensione, weight: "bold", fill: pal.tema.dark)
      link(it.element.location(), it.indented(it.prefix(), it.inner()))
    },
  )

  // Livello 2 — Sezioni: solo titolo (niente numero di pagina, niente fill, niente prefisso)
  show outline.entry.where(level: 2): it => block(
    width: 100%,
    above: toc-style.sezione-sopra,
    below: toc-style.sezione-sotto,
    pad(left: 1.5em, {
      set text(font: cfg.font.titoli, size: toc-style.sezione-dimensione, weight: "semibold", fill: pal.testo)
      link(it.element.location(), it.body())
    }),
  )

  // Livello 3 — Sottosezioni: solo titolo, stile subordinato
  show outline.entry.where(level: 3): it => block(
    width: 100%,
    above: toc-style.sottosezione-sopra,
    below: toc-style.sottosezione-sotto,
    pad(left: 2.9em, {
      set text(font: cfg.font.titoli, size: toc-style.sottosezione-dimensione, weight: "regular", fill: pal.testo-secondario)
      link(it.element.location(), it.body())
    }),
  )

  outline(
    title: [Indice],
    depth: depth,
    indent: 0pt,
  )
}
