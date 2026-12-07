// ============================================================================
// GeoNotes — Formule nominate, numerazione per capitolo e riferimenti
// ============================================================================

#import "utilities.typ": active-palette, current-chapter-number, geonotes-config-state

/// State che mappa le etichette (stringa senza < >) al nome della formula.
/// Popolato da `#formula(...)` e consultato da `show ref` per la variante `@tag[!]`.
#let geonotes-formula-names = state("geonotes-formula-names", (:))

/// Funzione `#pausa` — aggiunge uno spazio verticale extra tra paragrafi.
/// Equivale a `#v(1.8em, weak: false)`.
/// Il backslash `\` su riga singola non può essere riutilizzato: Typst lo
/// interpreta sempre come `linebreak()`. Usare `#pausa` come alternativa esplicita.
/// Applica le regole globali per le equazioni matematiche:
/// - etichetta italiana "Equazione" per i riferimenti incrociati nativi
/// - numerazione collegata al capitolo (es. "(1.1)") quando attiva
/// - spaziatura verticale ariosa attorno ai blocchi matematici
/// - `@tag`     → "Formula X.Y"  (cliccabile, colorato, sottolineato)
/// - `@tag[!]`  → "Nome formula (Formula X.Y)" con il nome estratto dallo state
#let apply-equations(cfg, body) = {
  let eq-numbering = if cfg.numerazione-per-capitolo and cfg.stile-capitolo != "nessuno" {
    (..nums) => context {
      let ch = current-chapter-number()
      if ch > 0 {
        numbering("(1.1)", ch, ..nums)
      } else {
        numbering("(1)", ..nums)
      }
    }
  } else {
    "(1)"
  }

  set math.equation(
    numbering: eq-numbering,
    supplement: [Equazione],
    number-align: right + horizon,
  )

  show math.equation.where(block: true): it => {
    set block(breakable: true, above: cfg.spazio-formule, below: cfg.spazio-formule)
    it
  }

  show figure.where(kind: "geonotes-formula"): set block(
    breakable: true,
    above: cfg.spazio-formule,
    below: cfg.spazio-formule,
  )

  // Gestisce `@tag` e `@tag[!]` per figure di tipo "geonotes-formula".
  // - supplemento assente/auto → "Formula X.Y"
  // - supplemento `[!]`       → "Nome formula (Formula X.Y)"
  show ref: it => context {
    let el = it.element
    if el != none and el.func() == figure and el.kind == "geonotes-formula" {
      let loc = el.location()
      let cfg-cur = geonotes-config-state.get()
      let pal = active-palette(cfg-cur)

      // Calcola numero capitolo e numero equazione
      let eq-after = query(selector(math.equation.where(block: true)).after(loc))
      let eq-loc = if eq-after.len() > 0 { eq-after.first().location() } else { loc }
      let ch = counter(heading).at(eq-loc).first()
      let eq-n = counter(math.equation).at(eq-loc).first()
      let num-str = if cfg-cur.numerazione-per-capitolo and cfg-cur.stile-capitolo != "nessuno" and ch > 0 {
        [#ch.#eq-n]
      } else {
        [#eq-n]
      }

      // Determina se l'utente ha scritto `@tag[!]`
      // In Typst, it.supplement è il corpo del supplemento square-bracketed
      let sup = it.supplement
      let use-name = sup != auto and sup != none and {
        let r = repr(sup)
        // "[!]" oppure qualsiasi supplemento non vuoto diverso da auto
        r == "[\u{21}]" or (r != "[]" and r != "[  ]")
      }

      let formula-label = str(it.target)

      let rendered-num = text(
        fill: pal.tema.dark,
        underline(
          stroke: 0.55pt + pal.tema.main.transparentize(25%),
          offset: 1.8pt,
          [Formula #num-str],
        ),
      )

      if use-name {
        // Recupera il nome dello state
        let names = geonotes-formula-names.get()
        let fname = names.at(formula-label, default: none)
        if fname != none {
          link(loc, [#text(fill: pal.tema.dark, fname) #h(0.2em)#rendered-num])
        } else {
          link(loc, rendered-num)
        }
      } else {
        link(loc, rendered-num)
      }
    } else {
      it
    }
  }

  body
}

/// Estrae il contenuto matematico interno quando l'utente passa `[$ ... $]`
#let extract-math-body(eq) = {
  if type(eq) == content and eq.func() == math.equation {
    eq.body
  } else if type(eq) == content and eq.has("children") {
    let meaningful = eq.children.filter(c => c != [ ] and c != parbreak())
    if meaningful.len() == 1 and meaningful.first().func() == math.equation {
      meaningful.first().body
    } else {
      eq
    }
  } else {
    eq
  }
}

/// Nuova funzione `#formula(...)`:
/// - Sintassi principale: `#formula("Legge di Hooke")[$ sigma = E dot epsilon $] <hooke>`
///   oppure `#formula[Legge di Hooke][$ sigma = E dot epsilon $] <hooke>`
/// - Sintassi senza nome: `#formula[$ sigma = E dot epsilon $] <hooke>`
/// - Retrocompatibile con i parametri nominati `nome:`, `numerata:`, `etichetta:`, `nota:`
/// - Registra il nome nello state `geonotes-formula-names` per il supporto a `@tag[!]`
#let formula(
  ..args,
  nome: none,
  numerata: true,
  etichetta: none,
  nota: none,
) = {
  let pos = args.pos()
  assert(
    pos.len() >= 1 and pos.len() <= 2,
    message: "GeoNotes `#formula`: inserire 1 argomento (`#formula[$...$]`) oppure 2 argomenti (`#formula(\"Nome\")[$...$]`).",
  )

  let (formula-name, eq) = if pos.len() == 2 {
    (pos.at(0), pos.at(1))
  } else {
    (nome, pos.at(0))
  }

  let body = extract-math-body(eq)
  let eq-node = if numerata {
    math.equation(block: true, body)
  } else {
    math.equation(block: true, numbering: none, body)
  }

  let inner-block = context {
    let cfg = geonotes-config-state.get()
    let pal = active-palette(cfg)

    block(width: 100%, {
      if formula-name != none {
        align(
          center,
          text(
            font: cfg.font.titoli,
            size: 9.6pt,
            weight: "semibold",
            fill: pal.tema.dark,
            formula-name,
          ),
        )
      }
      {
        show math.equation.where(block: true): set block(
          above: if formula-name != none { 0.45em } else { 0pt },
          below: 0pt,
        )
        eq-node
      }
      if nota != none {
        v(0.35em)
        align(center, text(font: cfg.font.testo, size: 8.8pt, fill: pal.testo-secondario, style: "italic", nota))
      }
    })
  }

  // Avvolgere in `figure(kind: "geonotes-formula", numbering: none)` consente
  // l'aggancio diretto di una `<etichetta>` Typst nativa mantenendo nome + equazione uniti.
  let wrapped = figure(
    inner-block,
    kind: "geonotes-formula",
    supplement: [Formula],
    numbering: none,
    caption: none,
  )

  if etichetta != none {
    // Registra nome nello state usando l'etichetta fornita via parametro
    let key = if type(etichetta) == label { str(etichetta) } else { str(etichetta) }
    if formula-name != none {
      geonotes-formula-names.update(d => {
        d.insert(key, formula-name)
        d
      })
    }
    [#wrapped #etichetta]
  } else {
    wrapped
  }
}

/// Riferimento dedicato alle formule: `#rif-formula(<hooke>)` -> `Formula X.Y`
/// Cliccabile, sottolineato in modo sottile e coerente con il tema cromatico attivo.
/// Mantenuto per retrocompatibilità: preferire la sintassi nativa `@etichetta`.
#let rif-formula(lbl) = context {
  let target = if type(lbl) == label { lbl } else { label(str(lbl)) }
  let matches = query(target)
  assert(
    matches.len() > 0,
    message: "GeoNotes `#rif-formula`: nessuna formula trovata con etichetta " + repr(target) + ".",
  )

  let el = matches.first()
  let loc = el.location()
  let cfg = geonotes-config-state.get()
  let pal = active-palette(cfg)

  let eq-loc = if el.func() == math.equation {
    loc
  } else {
    let after = query(selector(math.equation.where(block: true)).after(loc))
    assert(
      after.len() > 0,
      message: "GeoNotes `#rif-formula`: l'etichetta " + repr(target) + " non contiene un'equazione numerata.",
    )
    after.first().location()
  }

  let ch = counter(heading).at(eq-loc).first()
  let eq-n = counter(math.equation).at(eq-loc).first()
  let num-str = if cfg.numerazione-per-capitolo and cfg.stile-capitolo != "nessuno" and ch > 0 {
    [#ch.#eq-n]
  } else {
    [#eq-n]
  }

  link(
    loc,
    text(
      fill: pal.tema.dark,
      underline(
        stroke: 0.55pt + pal.tema.main.transparentize(25%),
        offset: 1.8pt,
        [Formula #num-str],
      ),
    ),
  )
}
