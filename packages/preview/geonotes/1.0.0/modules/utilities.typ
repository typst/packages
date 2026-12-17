// ============================================================================
// GeoNotes — Utilità comuni e gestione configurazione
// ============================================================================

#import "../config.typ": geonotes-config
#import "palette.typ": neutral-tokens, resolve-callout-color, resolve-theme

/// Chiave di stato globale usata dai componenti indipendenti (riquadri, figure, tabelle, formule)
#let geonotes-config-state = state("geonotes-config", geonotes-config)

/// Stato interno per tracciare l'inizio del corpo editoriale dopo la copertina
#let geonotes-body-started = <geonotes-body-start>

/// Unisce ricorsivamente due dizionari (sovrascrivendo solo le chiavi fornite)
#let merge-dict(base, overrides) = {
  if overrides == none { return base }
  let result = base
  for (k, v) in overrides.pairs() {
    if k in result and type(result.at(k)) == dictionary and type(v) == dictionary {
      result.insert(k, merge-dict(result.at(k), v))
    } else {
      result.insert(k, v)
    }
  }
  result
}

/// Risolve la configurazione completa a partire dalle opzioni passate dall'utente
/// e valida subito tema e colori così da segnalare eventuali nomi errati in fase iniziale.
#let resolve-config(overrides) = {
  let cfg = merge-dict(geonotes-config, overrides)
  let _ = resolve-theme(cfg)
  for k in cfg.at("colori", default: (:)).keys() {
    let _ = resolve-callout-color(cfg, k)
  }
  cfg
}

/// Restituisce un record unificato con tema attivo (`tema`) e token neutri
#let active-palette(cfg) = {
  let theme = resolve-theme(cfg)
  (
    tema: theme,
    testo: if cfg.monocromatico { rgb("#15171A") } else { neutral-tokens.testo },
    testo-secondario: neutral-tokens.testo-secondario,
    bordo: neutral-tokens.bordo,
    sfondo-neutro: neutral-tokens.sfondo-neutro,
  )
}

/// Converte un valore `interlinea` (numero come 1.3 oppure lunghezza come 0.65em)
/// nel parametro `leading` di Typst.
/// Con font serif accademici (EB Garamond / Libertinus Serif), un fattore 1.25-1.35
/// corrisponde in Typst a un `leading` intorno a 0.60em-0.70em.
#let compute-leading(interlinea) = {
  if type(interlinea) == length {
    interlinea
  } else if type(interlinea) == int or type(interlinea) == float {
    let clamped = calc.max(1.0, float(interlinea))
    (clamped - 0.65) * 1em
  } else {
    0.65em
  }
}

/// Formatta un numero a due cifre (es. 1 -> "01")
#let zero-pad-2(n) = {
  if n < 10 { "0" + str(n) } else { str(n) }
}

/// Restituisce il numero di capitolo corrente (intero >= 0) alla posizione attuale
#let current-chapter-number() = {
  let nums = counter(heading).get()
  if nums.len() > 0 { nums.first() } else { 0 }
}
