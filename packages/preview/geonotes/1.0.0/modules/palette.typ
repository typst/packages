// ============================================================================
// GeoNotes — Modulo centralizzato della palette cromatica standard
// ============================================================================
// Ogni colore standard dispone di tre varianti calibrate per l'editoria
// scientifica su carta:
//   - `main`  : colore principale per titoli, bordi, filetti e accenti
//   - `light` : tinta molto chiara e poco satura per gli sfondi delle callout
//   - `dark`  : variante scura ad alto contrasto per etichette e testi colorati

#let palette = (
  Blu: (
    main: rgb("#2B547E"),
    light: rgb("#F0F4F8"),
    dark: rgb("#1B3654"),
  ),
  Verde: (
    main: rgb("#2F6B4F"),
    light: rgb("#EFF6F2"),
    dark: rgb("#1D4633"),
  ),
  "Verde bosco": (
    main: rgb("#254E36"),
    light: rgb("#EDF3EF"),
    dark: rgb("#163222"),
  ),
  Rosso: (
    main: rgb("#9E332E"),
    light: rgb("#FAF0EF"),
    dark: rgb("#6E201D"),
  ),
  Arancio: (
    main: rgb("#B35C1E"),
    light: rgb("#FBF3EC"),
    dark: rgb("#7A3C11"),
  ),
  Giallo: (
    main: rgb("#9A7414"),
    light: rgb("#FCF8EC"),
    dark: rgb("#694E0A"),
  ),
  Viola: (
    main: rgb("#5D478B"),
    light: rgb("#F4F1F8"),
    dark: rgb("#3D2D5E"),
  ),
  Magenta: (
    main: rgb("#8E3163"),
    light: rgb("#F9EFF4"),
    dark: rgb("#5E1E40"),
  ),
  Porpora: (
    main: rgb("#6E2B6B"),
    light: rgb("#F6EFF6"),
    dark: rgb("#491A47"),
  ),
)

/// Palette monocromatica calibrata per la stampa in bianco e nero
#let monochrome-swatch = (
  main: rgb("#2B3036"),
  light: rgb("#F3F4F6"),
  dark: rgb("#16181C"),
)

/// Token neutri condivisi (testo corpo, testi secondari, filetti sottili)
#let neutral-tokens = (
  testo: rgb("#1D2126"),
  testo-secondario: rgb("#5A626A"),
  bordo: rgb("#D5DCE2"),
  sfondo-neutro: rgb("#F5F6F7"),
)

/// Restituisce l'elenco formattato dei nomi colore validi per i messaggi d'errore
#let available-color-names() = palette.keys().join(", ")

/// Risolve un nome colore della palette (o un dizionario personalizzato)
/// restituendo sempre `(main: ..., light: ..., dark: ...)`.
/// Genera un errore esplicito e leggibile se il nome non esiste.
#let resolve-color(spec, monocromatico: false) = {
  if monocromatico {
    return monochrome-swatch
  }
  if type(spec) == dictionary and "main" in spec and "light" in spec and "dark" in spec {
    return spec
  }
  if type(spec) == str {
    if spec in palette {
      return palette.at(spec)
    }
    // Ricerca tollerante su maiuscole/minuscole
    let norm = lower(spec.trim())
    for (k, v) in palette.pairs() {
      if lower(k) == norm {
        return v
      }
    }
    panic("GeoNotes: colore '" + spec + "' non presente nella palette. Colori disponibili: " + available-color-names() + ".")
  }
  panic("GeoNotes: specifica colore non valida ('" + repr(spec) + "'). Usare un nome della palette (" + available-color-names() + ") o un dizionario (main, light, dark).")
}

/// Restituisce la triade `(main, light, dark)` del tema globale attivo
#let resolve-theme(cfg) = {
  resolve-color(cfg.tema, monocromatico: cfg.monocromatico)
}

/// Restituisce la triade `(main, light, dark)` per una specifica tipologia di callout
#let resolve-callout-color(cfg, kind) = {
  let overrides = cfg.at("colori", default: (:))
  let chosen = if kind in overrides and overrides.at(kind) != auto and overrides.at(kind) != none {
    overrides.at(kind)
  } else {
    cfg.tema
  }
  resolve-color(chosen, monocromatico: cfg.monocromatico)
}
