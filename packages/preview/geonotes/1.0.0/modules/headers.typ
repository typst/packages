// ============================================================================
// GeoNotes — Intestazioni correnti (fisse sul capitolo) e piè di pagina
// ============================================================================
// Regole fondamentali:
// 1. La numerazione delle pagine è SEMPRE posizionata nel footer inferiore.
// 2. Di default ("outer"): pagine dispari in basso a destra, pari in basso a sinistra.
// 3. L'intestazione superiore è legata all'ultima intestazione di livello 1
//    (capitolo corrente), ignorando le sotto-intestazioni di livello 2 e 3.
// 4. Intestazioni e piè di pagina usano `cfg.font.titoli` (sans-serif).

#import "utilities.typ": active-palette, geonotes-body-started, zero-pad-2

/// Verifica se la pagina fisica `p` appartiene alla copertina o al suo retro bianco
#let is-cover-or-front-blank(p) = {
  let markers = query(geonotes-body-started)
  if markers.len() == 0 {
    false
  } else {
    p < markers.first().location().page()
  }
}

/// Formatta il titolo del capitolo corrente per l'intestazione superiore
#let format-header-chapter(cfg, pal, h) = {
  if h == none { return none }
  if h.numbering == none or cfg.stile-capitolo == "nessuno" {
    return h.body
  }
  let nums = counter(heading).at(h.location())
  let n = if nums.len() > 0 { nums.first() } else { 0 }
  if n == 0 { return h.body }
  if cfg.stile-capitolo == "numerato" {
    [#text(fill: pal.tema.main, weight: "semibold", zero-pad-2(n)) — #h.body]
  } else {
    [#text(fill: pal.tema.main, weight: "semibold", [Capitolo #n]) · #h.body]
  }
}

/// Restituisce esclusivamente l'ultimo Heading Level 1 attivo fino alla pagina `p`
#let active-chapter-at(p) = {
  let h1s = query(heading.where(level: 1)).filter(h => h.location().page() <= p)
  if h1s.len() > 0 { h1s.last() } else { none }
}

/// Costruisce la funzione `header` per `#set page(...)`
#let build-header(cfg) = {
  let pal = active-palette(cfg)

  context {
    let p = here().page()

    // Nessuna intestazione su copertina o sul suo eventuale retro bianco
    if is-cover-or-front-blank(p) { return none }

    // Pagine di apertura dei capitoli
    let ch-on-page = query(heading.where(level: 1)).any(h => h.location().page() == p)
    if ch-on-page and not cfg.intestazione-capitolo {
      return none
    }

    let is-odd = calc.odd(p)
    let mode = if is-odd { cfg.intestazione-dispari } else { cfg.intestazione-pari }
    if mode == "none" or mode == none or mode == false {
      return none
    }

    // Ricerca limitata alle sole intestazioni di livello 1
    let cur-ch = active-chapter-at(p)

    let label-content = if mode == "titolo" {
      cfg.titolo
    } else {
      let ch = format-header-chapter(cfg, pal, cur-ch)
      if ch != none { ch } else { cfg.titolo }
    }

    if label-content == none { return none }

    let side = if is-odd { right } else { left }
    let header-text = text(
      font: cfg.font.titoli,
      size: 8.5pt,
      fill: pal.testo-secondario,
      weight: "regular",
      label-content,
    )

    block(width: 100%, {
      align(side, header-text)
      if cfg.linea-intestazione {
        v(3pt)
        line(length: 100%, stroke: 0.45pt + pal.tema.main.transparentize(65%))
      }
    })
  }
}

/// Costruisce la funzione `footer` per `#set page(...)`.
/// Il numero di pagina rimane SEMPRE nella parte inferiore della pagina.
#let build-footer(cfg) = {
  let pal = active-palette(cfg)

  context {
    let p = here().page()

    // Nessun numero di pagina sulla copertina né sul suo retro bianco intenzionale
    if is-cover-or-front-blank(p) { return none }

    if cfg.numerazione == "none" or cfg.numerazione == none or cfg.numerazione == false {
      return none
    }

    let is-odd = calc.odd(p)
    let pos = if cfg.numerazione == "outer" {
      if is-odd { right } else { left }
    } else if cfg.numerazione == "inner" {
      if is-odd { left } else { right }
    } else if cfg.numerazione == "center" {
      center
    } else {
      if is-odd { right } else { left }
    }

    align(
      pos,
      text(
        font: cfg.font.titoli,
        size: 9pt,
        weight: "semibold",
        fill: pal.tema.dark,
        counter(page).display(),
      ),
    )
  }
}
