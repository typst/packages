#import "@preview/presentate:0.3.2" as p
#import "@preview/navigator:0.1.8" as nav
#import "shared/visuals.typ" as visuals

// Convention d'accès au dictionnaire `conf`
// ─────────────────────────────────────────
// Champs "core garantis" — toujours présents, initialisés par chaque template :
//   title, author, short-title, short-author, affiliation, subtitle, date,
//   aspect-ratio, text-font, text-size, text-color, primary-color, marker-color,
//   transition-fill, alert-color, logo-transition, logo-slide,
//   show-header-numbering, numbering-format, part-numbering-format,
//   part-title, appendix-title, appendix-main-title, appendix-numbering-format,
//   mapping, bib-style, transitions, show-outline, outline-title, outline-depth,
//   outline-columns, auto-title, progress-bar, slide-break-suffix,
//   footer-author, footer-title, max-length, use-short-title, dark-mode,
//   render-transition-func, focus-slide-func, ending-slide-func,
//   title-logo-func, transition-logo-func,
//   title-smallcaps, progress-bar-height, equation-definitions-width,
//   transition-roadmap-width
//   → Accès direct : conf.field
//
// Champs "optionnels / thème-spécifiques" — absents dans certains thèmes :
//   math-font, handout, header-layout, header-inset-top, margin-top,
//   dark-bg, dark-text, dark-text-secondary, dark-line-color, dark-sep-color,
//   focus-bg-light, focus-bg-dark, focus-text-color, focus-layout,
//   title-bg-light, title-bg-dark, title-slide-func,
//   transition-active-color, transition-text-color, transition-title-color,
//   transition-title-size, transition-title-size-annex, transition-num-size,
//   transition-part-layout, transition-section-layout
//   → Accès défensif : conf.at("field", default: ...)

// État pour la configuration du thème
#let config-state = state("uni-pres-config", none)
#let last-main-page = state("last-main-page", none)
#let logical-slide-counter = counter("uni-pres-logical-slide")
#let appendix-state = state("uni-pres-appendix", false)
#let note-state = state("uni-pres-notes", none)

// --- Helpers internes ---

// Retourne le nombre total de slides hors annexe (ou total si on est dans l'annexe).
#let get-main-slide-count() = {
  let is-annex = appendix-state.get()
  if is-annex {
    logical-slide-counter.final().at(0)
  } else {
    let appendix-marker = query(<uni-pres-appendix-before-reset>)
    if appendix-marker.len() > 0 {
      logical-slide-counter.at(appendix-marker.first().location()).at(0)
    } else {
      logical-slide-counter.final().at(0)
    }
  }
}

// Retourne un dictionnaire (meta, resolved-title, is-continuation) pour le slide courant,
// ou none si aucun marker n'est présent. Doit être appelé dans un contexte (context).
#let resolve-current-slide-meta() = {
  let markers = query(<uni-pres-slide-start>)
  if markers.len() == 0 { return none }
  let current-page = here().page()
  let marker = markers.filter(m => m.location().page() <= current-page).last()
  let meta = marker.value
  let allow-breaks = if type(meta) == dictionary { meta.at("allow-slide-breaks", default: false) } else { false }
  let is-continuation = current-page > marker.location().page() and allow-breaks
  let resolved-title = if type(meta) == dictionary and meta.title != none { meta.title } else { nav.resolve-slide-title(none) }
  (meta: meta, resolved-title: resolved-title, is-continuation: is-continuation)
}

// --- Composants ---

#let note(body) = {
  note-state.update(old => {
    if old == none { body } else { old + parbreak() + body }
  })
}

#let progress-bar-line() = context {
  let conf = config-state.get()
  if conf == none or conf.progress-bar == "none" { return none }
  
  let current = logical-slide-counter.get().at(0)
  let total = get-main-slide-count()

  if total <= 0 or current <= 0 { return none }
  
  let ratio = calc.min(1.0, current / total)
  
  block(width: 100% * ratio, height: conf.at("progress-bar-height", default: 2pt), fill: conf.primary-color)
}

#let empty-slide(fill: none, count: true, body) = {
  set page(margin: 0pt, fill: fill, header: none, footer: none, foreground: none)
  [
    #if count { logical-slide-counter.step() }
    #p.slide(logical-slide: true, {
      [#metadata((title: none, subtitle: none, allow-slide-breaks: false, is-special: true)) <uni-pres-slide-start>]
      body
    })
  ]
}

#let breadcrumb() = context {
  let conf = config-state.get()
  if conf == none { return none }
  
  let fg-color = if conf.dark-mode {
    conf.at("dark-text-secondary", default: white.darken(20%))
  } else {
    gray.darken(20%)
  }
  let sep-color = if conf.dark-mode {
    conf.at("dark-sep-color", default: gray.darken(40%))
  } else {
    gray.lighten(50%)
  }
  
  set text(size: 0.8em, fill: fg-color)
  
  let mapping = conf.mapping
  let level-modes = (:)
  for role in ("part", "section", "subsection") {
    let lvl = mapping.at(role, default: none)
    if lvl != none { level-modes.insert("level-" + str(lvl) + "-mode", "current") }
  }

  nav.progressive-outline(
    ..level-modes,
    layout: "horizontal",
    separator: text(fill: sep-color, "  /  "),
    clickable: false,
    max-length: conf.max-length,
  )
}

#let set-logo = visuals.set-logo

#let base-header(conf, logo-content: none, title-block: none) = context {
  if conf == none { return none }

  let slide-meta = resolve-current-slide-meta()
  if slide-meta == none { return none }
  let meta = slide-meta.meta

  // On ne dessine pas l'en-tête si c'est une slide spéciale (titre, transition, etc.)
  let is-special = if type(meta) == dictionary { meta.at("is-special", default: false) } else { false }
  if is-special { return none }

  visuals.base-header-draw(conf, logo-content, title-block)
}

#let base-footer(conf) = context {
  if conf == none { return none }

  let slide-meta = resolve-current-slide-meta()
  if slide-meta == none { return none }
  let meta = slide-meta.meta

  let is-special = if type(meta) == dictionary { meta.at("is-special", default: false) } else { false }
  if is-special { return none }

  visuals.base-footer-draw(conf, breadcrumb(), context {
    let current = logical-slide-counter.get().at(0)
    let total = get-main-slide-count()
    if current > 0 {
      align(right, [#current / #total])
    }
  })
}

#let apply-layout(breakable: true, body) = context {
  let config = config-state.get()
  let fg-color = if config.dark-mode { white } else { config.text-color }
  set text(font: config.text-font, size: config.text-size, fill: fg-color)
  
  let body-inset-x = config.at("body-inset-x", default: 2.5em)
  if not breakable {
    grid(
      columns: 100%,
      rows: 1fr,
      inset: (x: body-inset-x, top: 0.5em, bottom: 0pt),
      {
        metadata((t: "ContentSlide"))
        body
      }
    )
  } else {
    block(width: 100%, breakable: true, inset: (x: body-inset-x, top: 0.5em, bottom: 0pt), {
      metadata((t: "ContentSlide"))
      body
    })
  }
}

#let base-focus-slide(body, subtitle: none, conf) = {
  empty-slide(fill: visuals.focus-slide-bg-fill(conf), visuals.focus-slide-content(conf, body, subtitle: subtitle))
}

#let focus-slide(body, subtitle: none) = context {
  let conf = config-state.get()
  if conf.at("focus-slide-func", default: none) != none {
    return (conf.focus-slide-func)(body, subtitle: subtitle)
  }
  
  base-focus-slide(body, subtitle: subtitle, conf)
}

// Depuis presentate 0.3.0, une animation placée dans un `context` est
// invisible pour presentate (erreur "unreachable contents"). alert/muted/subtle
// ne lisent donc plus config-state eux-mêmes : ils posent un label, et c'est
// core-template (qui connaît conf) qui fixe la couleur par une règle `show`.
// Ainsi `#alert[a #pause b]` fonctionne, et alert reste utilisable hors slide
// (titres, headings), là où presentate ne passe pas.
#let alert(body) = [#text(weight: "bold", body)<uni-pres-alert>]
#let muted(body) = [#text(body)<uni-pres-muted>]
#let subtle(body) = [#text(body)<uni-pres-subtle>]

#let two-col = visuals.two-col
#let three-col = visuals.three-col
#let grid-2x2 = visuals.grid-2x2

#let render-note-slide(conf, slide-title, body) = {
  let bg = if conf.dark-mode { conf.at("dark-bg", default: rgb("#21232c")) } else { white }
  let accent-color = conf.marker-color
  
  empty-slide(fill: bg, count: false, {
    let txt-color = if conf.dark-mode { white } else { conf.text-color }
    set text(fill: txt-color)
    
    block(width: 100%, inset: (x: 2.5em, top: 2em, bottom: 0.5em), {
      text(size: 0.8em, fill: accent-color, weight: "bold", smallcaps[Notes])
      if slide-title != none {
        text(size: 0.8em, weight: "bold", " : " + slide-title)
      }
      v(-0.5em)
      line(length: 100%, stroke: 0.5pt + accent-color)
    })
    
    block(width: 100%, inset: (x: 2.5em, y: 1em), {
      set text(size: 0.8em)
      set par(justify: true)
      body
    })
  })
}

// --- API ---

#let slide(..args) = {
  let pos = args.pos()
  let named = args.named()
  let manual-title = named.at("title", default: none)
  let subtitle = named.at("subtitle", default: none)
  let allow-slide-breaks = named.at("allow-slide-breaks", default: false)
  let background = named.at("background", default: none)
  let is-special = named.at("is-special", default: false)
  let count = named.at("count", default: true)
  let body = if pos.len() > 0 { pos.at(0) } else { none }
  
  // Filtre les paramètres propres à slide() avant de transmettre le reste à p.slide().
  // Limitation de Typst : on ne peut pas capturer les named args par nom et passer
  // le reste via `..sink` simultanément. Cette liste doit rester synchronisée avec
  // la signature de slide() — tout nouveau paramètre doit y être ajouté.
  let clean-named = named
  for key in ("title", "subtitle", "allow-slide-breaks", "background", "is-special", "count") {
    if key in clean-named {
      let _ = clean-named.remove(key)
    }
  }
  
  [
    #if count { logical-slide-counter.step() }
    // Depuis presentate 0.3.0, une animation (pause, uncover…) placée dans un
    // `context` est invisible pour presentate : apply-layout (qui est un
    // `context`) doit donc passer par body-fn, appliqué après reconstruction
    // de chaque sous-slide, et non envelopper `body` directement.
    #p.slide(..clean-named, body-fn: b => {
      note-state.update(none)
      if background != none {
        context {
          let conf = config-state.get()
          let m-top = conf.at("margin-top", default: 4.5em)
          let m-bottom = 3.0em
          place(top + left, dx: 0pt, dy: -m-top, block(width: 100%, height: 100% + m-top + m-bottom, background))
        }
      }
      [#metadata((title: manual-title, subtitle: subtitle, allow-slide-breaks: allow-slide-breaks, is-special: is-special)) <uni-pres-slide-start>]
      apply-layout(breakable: allow-slide-breaks, b)
    }, body)
    #context {
      let conf = config-state.get()
      if conf != none and conf.at("handout", default: false) {
        let n = note-state.get()
        if n != none {
          let note-title = if manual-title != none { manual-title } else { nav.resolve-slide-title(none) }
          render-note-slide(conf, note-title, n)
        }
      }
    }
  ]
}

#let figure-slide(fig, title: none, subtitle: none, caption: none, ..args) = {
  slide(title: title, subtitle: subtitle, ..args, {
    set align(center + horizon)
    figure(fig, caption: caption)
  })
}

#let figure-slide-split(fig-left, fig-right, title: none, subtitle: none, caption-left: none, caption-right: none, ..args) = {
  slide(title: title, subtitle: subtitle, ..args, {
    set align(center + horizon)
    grid(
      columns: (1fr, 1fr),
      column-gutter: 2em,
      figure(fig-left, caption: caption-left),
      figure(fig-right, caption: caption-right)
    )
  })
}

#let acknowledgement-slide(
  title: "Acknowledgements",
  subtitle: none,
  people: (),
  institutions: (),
  extra: none,
  ..args
) = {
  slide(title: title, subtitle: subtitle, ..args, {
    set align(center + horizon)
    stack(
      dir: ttb,
      spacing: 1.5em,
      
      if people.len() > 0 {
        align(center, grid(
          columns: (auto, auto),
          column-gutter: 2em,
          row-gutter: 1em,
          ..people.map(p => (
            align(right, text(weight: "bold", p.name)),
            align(left, p.role)
          )).flatten()
        ))
      },
      
      if institutions.len() > 0 {
        v(0.5em)
        align(center, institutions.join([ #h(2em) ]))
      },

      if extra != none {
        v(1em)
        extra
      }
    )
  })
}

#let cite-box(bib-key, display-label: none, position: "bottom-right", form: "normal") = context {
  let conf = config-state.get()
  
  let align-pos = if position == "top-right" { top + right }
    else if position == "bottom-left" { bottom + left }
    else { bottom + right }
  
  let dx = if "right" in position { 1em } else { -1em }
  let dy = if "top" in position { -0.3em } else { conf.at("cite-box-bottom-dy", default: 0.3em) }

  let keys = if type(bib-key) == array { bib-key } else if bib-key != none { (bib-key,) } else { () }
  let labels = keys.map(k => if type(k) == str { label(k) } else { k })

  let content = if display-label != none {
    if labels.len() > 0 { 
      place(hide(labels.map(l => cite(l, form: form)).join())) 
    }
    display-label
  } else if labels.len() > 0 {
    labels.map(l => cite(l, form: form)).join(", ")
  } else {
    none
  }

  if content != none {
    let (fill-color, text-color) = if conf.dark-mode {
      (conf.primary-color.darken(60%), white)
    } else {
      (conf.primary-color.lighten(95%), conf.primary-color)
    }
    place(align-pos, dx: dx, dy: dy, block(
      fill: fill-color,
      stroke: 0.5pt + conf.primary-color,
      radius: 3pt,
      inset: 0.4em, 
      text(size: 0.65em, fill: text-color, content)
    ))
  }
}

#let equation-slide(
  equation,
  title: "Equation",
  subtitle: none,
  definitions: none,
  citation: none,
  ..args
) = {
  slide(title: title, subtitle: subtitle, ..args, {
    set align(center + horizon)
    
    stack(
      dir: ttb,
      spacing: 2em,
      
      stack(
        dir: ttb,
        spacing: 0.8em,
        block(
          text(size: 2.5em, equation)
        ),
        if citation != none {
          let key = if type(citation) == dictionary { citation.at("bib-key", default: none) } else { citation }
          let lbl = if type(citation) == dictionary { citation.at("label", default: none) } else { none }
          let keys = if type(key) == array { key } else if key != none { (key,) } else { () }
          let labels = keys.map(k => if type(k) == str { label(k) } else { k })
          
          if labels.len() > 0 { place(hide(labels.map(l => cite(l)).join())) }
          
          let cite-content = if lbl != none { lbl } else { labels.map(l => cite(l)).join(", ") }
          
          context {
            let conf = config-state.get()
            let sig-color = if conf.dark-mode { white.darken(20%) } else { gray.darken(20%) }
            align(right, pad(right: 15%, text(fill: sig-color, size: 0.9em, [--- #cite-content])))
          }
        }
      ),
      
      if definitions != none {
        // bridge : voir les boîtes plus bas (animations dans `definitions`).
        p.bridge(mode: "content", definitions => context {
          let conf = config-state.get()
          let fill-color = if conf.dark-mode { conf.primary-color.darken(60%) } else { conf.primary-color.lighten(95%) }
          let stroke-color = if conf.dark-mode { conf.primary-color.lighten(20%) } else { conf.primary-color }

          block(
            width: conf.at("equation-definitions-width", default: 85%),
            fill: fill-color,
            stroke: (left: 3pt + stroke-color),
            inset: 1.5em,
            radius: (right: 4pt),
            align(left, {
              set par(leading: 0.8em)
              definitions
            })
          )
        })(definitions)
      }
    )
  })
}

#let base-title-slide(conf, body) = {
  empty-slide(fill: visuals.title-slide-bg-fill(conf), count: false, visuals.title-slide-content(conf, body))
}

#let base-ending-slide(conf, body) = {
  empty-slide(fill: visuals.focus-slide-bg-fill(conf), visuals.logo-slot-content(conf, body))
}

#let ending-slide(
  title: [Thanks for watching!],
  subtitle: [Questions?],
  contact: ("email@example.com", "github.com/username")
) = context {
  let conf = config-state.get()
  if conf.at("ending-slide-func", default: none) != none {
    return (conf.ending-slide-func)(title: title, subtitle: subtitle, contact: contact)
  }
  
  base-ending-slide(conf, {
    set text(fill: white)
    align(center + horizon, pad(x: 3em, stack(
      spacing: 1.5em,
      text(size: 2.5em, weight: "bold", title),
      if subtitle != none { text(size: 1.5em, style: "italic", fill: white.transparentize(20%), subtitle) },
      if contact != none and contact != () {
        v(1em)
        set text(size: 1em, weight: "regular")
        if type(contact) == array {
          contact.join([ #h(2em) ])
        } else {
          contact
        }
      }
    )))
  })
}

// --- Boîtes et Blocs ---

#let base-box(title: none, body, color: black, fill-mode: "outline") = context {
  let conf = config-state.get()
  let is-dark = if conf != none { conf.dark-mode } else { false }
  visuals.box-draw(is-dark, title, body, color, fill-mode)
}

#let highlight-box-impl(title: "Key Point", fill-mode: "outline", body, color: blue) = {
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

#let alert-box-impl(title: "Warning", fill-mode: "outline", body, color: red) = {
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

#let example-box-impl(title: "Example", fill-mode: "outline", body, color: rgb("#2E7D32")) = {
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

#let algorithm-box-impl(title: "Algorithm", fill-mode: "outline", body, color: rgb("#455A64"), font: none) = context {
  let conf = config-state.get()
  let resolved-font = if font != none { font } else {
    conf.at("code-font", default: ("Fira Code", "DejaVu Sans Mono"))
  }
  let algorithm-body = {
    set text(font: resolved-font, size: 0.9em)
    show enum: it => {
      grid(
        columns: (1.5em, 1fr),
        column-gutter: 0.8em,
        row-gutter: 0.5em,
        ..it.children.enumerate().map(((i, child)) => (
          align(right, text(fill: gray, str(i + 1) + ":")),
          child.body
        )).flatten()
      )
    }
    body
  }
  base-box(title: title, algorithm-body, color: color, fill-mode: fill-mode)
}

#let themed-block-impl(title: none, fill-mode: "outline", body) = context {
  let conf = config-state.get()
  let color = conf.primary-color
  base-box(title: title, body, color: color, fill-mode: fill-mode)
}

// Même problème que pour alert/muted/subtle ci-dessus, mais les boîtes ont
// besoin de plus que d'une couleur (dark-mode, primary-color, code-font) :
// p.bridge(mode: "content") laisse presentate parcourir leur contenu avant de
// le leur passer, déjà reconstruit, et le `context` n'est évalué qu'après.
// Contrepartie : une boîte ne peut pas être placée dans un `context` à
// l'intérieur d'une slide (presentate le signalerait).
#let highlight-box = p.bridge(highlight-box-impl, mode: "content")
#let alert-box = p.bridge(alert-box-impl, mode: "content")
#let example-box = p.bridge(example-box-impl, mode: "content")
#let algorithm-box = p.bridge(algorithm-box-impl, mode: "content")
#let themed-block = p.bridge(themed-block-impl, mode: "content")

#let appendix() = {
  [#metadata(none) <uni-pres-appendix-before-reset>]
  logical-slide-counter.update(0)
  appendix-state.update(true)
  counter(heading).update(0)
  [#metadata((is-special: true)) <uni-pres-appendix-marker>]
  context {
    let conf = config-state.get()
    focus-slide(upper(conf.appendix-main-title))
  }
}

#let slide-break() = colbreak(weak: true)

// --- Moteur de Template ---

#let base-render-transition = visuals.base-render-transition

#let core-template(
  conf: (:),
  raw-block-style: true,
  body
) = {
  config-state.update(c => conf)
  p.set-options(handout: conf.at("handout", default: false))
  show <uni-pres-alert>: set text(fill: conf.alert-color)
  show <uni-pres-muted>: set text(fill: if conf.dark-mode { luma(70%) } else { gray })
  show <uni-pres-subtle>: set text(fill: if conf.dark-mode { luma(50%) } else { gray.lighten(40%) })

  nav.navigator-config.update(c => {
    c.mapping = conf.mapping
    c.auto-title = conf.auto-title
    c.show-heading-numbering = conf.show-header-numbering
    c.slide-func = empty-slide.with(count: false)
    c.theme-colors = (primary: conf.transition-fill)
    c.use-short-title = conf.use-short-title
    c.transitions = (
      parts: (visibility: (part: "none", section: "none", subsection: "none")),
      sections: (visibility: (part: "none", section: "none", subsection: "current-parent")),
      subsections: (visibility: (part: "none", section: "none", subsection: "current-parent")),
      style: (active-weight: "bold", active-color: white, inactive-opacity: 0.6, completed-opacity: 0.6),
      marker: none,
    ) + conf.transitions
    c.progressive-outline = nav.merge-dicts(
      (
        level-1-mode: "none",
        level-2-mode: "none",
        level-3-mode: "none",
        text-styles: (
          level-1: (active: (weight: "bold", fill: conf.marker-color), completed: (weight: "bold"), inactive: (weight: "bold")),
          level-2: (active: (weight: "regular", fill: conf.marker-color), completed: (weight: "regular"), inactive: (weight: "regular")),
          level-3: (active: (weight: "regular", fill: conf.marker-color), completed: (weight: "regular"), inactive: (weight: "regular"))
        ),
      ),
      base: c.at("progressive-outline", default: (:))
    )
    c
  })

  set page(
    paper: "presentation-" + conf.aspect-ratio, 
    margin: (top: conf.at("margin-top", default: 4.5em), bottom: conf.at("margin-bottom", default: 3.0em), left: conf.at("margin-left", default: 0pt), right: conf.at("margin-right", default: 0pt)),
    header: none, 
    footer: none,
    fill: if conf.dark-mode { conf.at("dark-bg", default: rgb("#21232c")) } else { white },
    foreground: context {
      let c = config-state.get()
      if c == none { return none }
      
      let header-func = c.at("header-func", default: none)
      let footer-func = c.at("footer-func", default: base-footer)

      if header-func != none { place(top + left, header-func(c)) }
      if footer-func != none { place(bottom + left, footer-func(c)) }

      if c.progress-bar != "none" {
        let line = progress-bar-line()
        if c.progress-bar == "top" {
          place(top + left, line)
        } else if c.progress-bar == "bottom" {
          place(bottom + left, line)
        }
      }
    }
  )

  set text(font: conf.text-font, size: conf.text-size, fill: if conf.dark-mode { white } else { conf.text-color })
  
  if raw-block-style {
    show raw.where(block: true): it => {
      let bg-color = if conf.dark-mode { rgb("#2d2d2d") } else { luma(245) }
      let stroke-color = if conf.dark-mode { gray.darken(40%) } else { gray.lighten(50%) }
      let text-color = if conf.dark-mode { white } else { conf.text-color }

      block(
        width: 100%,
        fill: bg-color,
        inset: 10pt,
        radius: 4pt,
        stroke: 0.5pt + stroke-color,
        {
          set text(fill: text-color)
          show block: set block(fill: none, inset: 0pt, radius: 0pt, stroke: none)
          it
        }
      )
    }
  }

  // Notes de bas de page : Typst les compose sur la largeur de la page, or la
  // marge latérale du corps vient de apply-layout (body-inset-x), pas de la page.
  // On l'applique donc aussi aux notes et à leur filet. Convertie en absolu,
  // car l'em d'une note est plus petit que celui du corps.
  let body-inset = conf.at("body-inset-x", default: 2.5em)
  let note-inset = body-inset.abs + body-inset.em * conf.text-size
  set footnote.entry(separator: pad(x: note-inset, line(length: 30%, stroke: 0.5pt)))
  show footnote.entry: it => pad(x: note-inset, it)

  set list(marker: ([•], [‣], [–]).map(m => text(fill: conf.marker-color, m)))
  set enum(numbering: (n) => text(fill: conf.marker-color, weight: "bold", str(n) + "."))
  
  set bibliography(style: conf.bib-style)

  show cite: it => context {
    let c = config-state.get()
    let (fill-color, text-color) = if c.dark-mode {
      (c.primary-color.darken(50%), white)
    } else {
      (c.primary-color.lighten(90%), c.primary-color)
    }
    box(
      inset: (x: 2pt),
      outset: (y: 2pt),
      radius: 2pt,
      fill: fill-color,
      text(fill: text-color, it)
    )
  }
        
  set heading(numbering: (..nums) => context {
    if not conf.show-header-numbering { return none }
    let n = nums.pos()

    // NOTE: appendix-state.get() must NOT be called here. Reading any position-dependent
    // state inside set heading(numbering:) causes layout convergence failures when combined
    // with #pause + mapping, because the numbering function is evaluated in variable
    // rendering contexts (breadcrumbs, outlines, etc.) whose positions shift between passes.
    // Annex transition slides already compute their own numbering via conf.appendix-numbering-format
    // in base-render-transition, so transitions are visually unaffected by this change.

    let role = none
    for (r, lvl) in conf.mapping { if lvl == n.len() { role = r; break } }

    if role == "part" {
      numbering(conf.part-numbering-format, ..n)
    } else if role == "section" or role == "subsection" {
      let start-idx = if conf.mapping.keys().contains("part") { 1 } else { 0 }
      if n.len() > start-idx {
        numbering(conf.numbering-format, ..n.slice(start-idx))
      }
    } else {
      none
    }
  })

  // Page de Titre
  let title-slide-func = conf.at("title-slide-func", default: none)
  if title-slide-func != none {
    title-slide-func(conf)
  }

  if conf.show-outline {
    slide(title: conf.outline-title, {
      // Masquer les numéros de page, les points de suite et les annexes
      show outline.entry: it => context {
        if appendix-state.at(it.element.location()) { return none }
        let element = it.element
        let num = if element.numbering != none {
          numbering(element.numbering, ..counter(heading).at(element.location()))
          h(0.5em)
        }
        // L'indentation est calculée relativement au niveau minimal du mapping
        // (et non depuis le niveau 1 absolu), pour que le premier niveau affiché
        // parte toujours de la marge gauche, quelle que soit la profondeur du mapping.
        // Note : ce renderer custom remplace entièrement outline.entry — le paramètre
        // `indent` de outline() est sans effet ici.
        let min-level = if conf.mapping.len() > 0 { calc.min(..conf.mapping.values()) } else { 1 }
        let indent = (it.level - min-level) * 1.5em
        pad(left: indent, link(element.location(), num + element.body))
      }
      if conf.outline-columns > 1 {
        columns(conf.outline-columns, outline(title: none, depth: conf.outline-depth, indent: 2em))
      } else {
        outline(title: none, depth: conf.outline-depth, indent: 2em)
      }
    })
  }

  show heading: h => context {
    if h.level > 3 { return h }
    
    let is-annex = appendix-state.get()

    let top-level = if conf.mapping.len() > 0 { calc.min(..conf.mapping.values()) } else { 1 }
    if is-annex and h.level > top-level {
      return place(hide(h))
    }

    if conf.at("render-transition-func", default: none) != none {
      return (conf.render-transition-func)(h, is-annex)
    }

    base-render-transition(h, is-annex, conf)
  }
  
  show math.equation: it => {
    let m-font = conf.at("math-font", default: none)
    if m-font != none {
      set text(font: m-font)
      it
    } else {
      it
    }
  }

  body
}
