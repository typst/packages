// Fonctions de dessin partagées entre les moteurs presentate et typstage.
// Convention : chaque fonction ici est paramétrée uniquement par `conf` (un
// dictionnaire brut) et du contenu déjà résolu par l'appelant — aucun appel
// à `config-state`, `logical-slide-counter`, `resolve-current-slide-meta`,
// `empty-slide`/`p.slide`, ou toute autre API propre à un moteur en
// particulier. Ces fonctions doivent rester compilables sans dépendre de
// `src/core.typ`. Voir PLAN-FUSION.md (typst-sorbonne-typstage/) pour le
// contexte de cette extraction (Phase 0).
#import "@preview/navigator:0.1.8" as nav

// --- Utilitaire logo (pur) ---

#let set-logo(logo, ..args) = {
  if type(logo) == str {
    image(logo, ..args)
  } else if type(logo) == content {
    let w = args.named().at("width", default: auto)
    let h = args.named().at("height", default: auto)
    box(width: w, height: h, logo)
  } else {
    logo
  }
}

// --- Grilles génériques ---

#let two-col(left, right, columns: (1fr, 1fr), gutter: 2em) = {
  grid(
    columns: columns,
    column-gutter: gutter,
    left,
    right
  )
}

#let three-col(left, center, right, columns: (1fr, 1fr, 1fr), gutter: 2em) = {
  grid(
    columns: columns,
    column-gutter: gutter,
    left,
    center,
    right
  )
}

#let grid-2x2(tl, tr, bl, br, columns: (1fr, 1fr), rows: (auto, auto), gutter: 2em) = {
  grid(
    columns: columns,
    rows: rows,
    column-gutter: gutter,
    row-gutter: gutter,
    tl,
    tr,
    bl,
    br
  )
}

// --- Boîtes et blocs ---

#let box-draw(is-dark, title, body, color, fill-mode) = {
  let (fill-body, stroke-box) = if fill-mode == "fill" {
    (if is-dark { color.darken(60%) } else { color.lighten(90%) }, 0.5pt + (if is-dark { color.lighten(20%) } else { color }))
  } else if fill-mode == "full" {
    (if is-dark { color.darken(40%) } else { color.lighten(80%) }, 0.5pt + (if is-dark { color.lighten(20%) } else { color }))
  } else if fill-mode == "transparent" {
    (none, none)
  } else {
    // outline
    (none, 0.5pt + (if is-dark { color.lighten(20%) } else { color }))
  }

  // Choisit blanc ou noir selon la luminosité perçue du fond du titre.
  // Coefficients ITU-R BT.601 ; seuil à 0.75 pour garder le blanc sur les
  // couleurs saturées (ex. jaune Example Lettres) et ne basculer au noir
  // que sur les fonds vraiment pâles ou blancs.
  let title-fg = if color.space() == luma {
    if color.components().first() / 100% > 0.75 { black } else { white }
  } else {
    let c = color.components()
    let lum = 0.299 * c.at(0) / 100% + 0.587 * c.at(1) / 100% + 0.114 * c.at(2) / 100%
    if lum > 0.75 { black } else { white }
  }

  block(
    width: 100%,
    radius: 4pt,
    clip: true,
    stroke: stroke-box,
    stack(
      spacing: 0pt,
      if title != none {
        block(
          width: 100%,
          fill: color,
          inset: 0.6em,
          text(fill: title-fg, weight: "bold", title)
        )
      },
      block(
        width: 100%,
        fill: fill-body,
        inset: 0.8em,
        body
      )
    )
  )
}

// --- Header / Footer ---

// Taille et position (x, y depuis le coin haut-gauche de la page) d'un logo
// dont on connaît la géométrie d'encre (`metrics`, voir faculties.typ), pour que
// l'encre ait la hauteur `ink-height` et soit à `margin` des bords gauche et haut.
// Deux fichiers rognés différemment se superposent donc exactement.
#let logo-placement(metrics, ink-height, margin) = {
  let w = ink-height / (metrics.bottom - metrics.top)
  (width: w, x: margin - metrics.left * w, y: margin - metrics.top * w, center: margin + ink-height / 2)
}

// Placement des logos du thème Example, commun aux deux moteurs. `entry` est une
// entrée de faculties.typ. Logos fournis par le thème : l'encre a partout (slides
// normales, transitions, clair ou sombre) la taille qu'elle a dans le logo couleur
// large de 4.5em, et est à une largeur de « S » des bords. Logos personnalisés
// (`custom-*`) : géométrie inconnue, donc largeur 4.5em à (2em, 0.8em).
// `em` : taille du texte de base, à donner en absolu si le contexte d'appel en
// a une autre (titre de slide typstage).
#let sorbonne-logo-positions(entry, dark-mode, custom-slide: false, custom-transition: false, em: 1em) = {
  let w = 4.5 * em
  let ref = entry.logo-slide-metrics
  let themed(metrics) = logo-placement(metrics, (ref.bottom - ref.top) * w, ref.s-width * w)
  let custom = (width: w, x: 2 * em, y: 0.8 * em, center: themed(ref).center)
  (
    slide: if custom-slide { custom }
      else if dark-mode { themed(entry.logo-transition-metrics) }
      else { themed(ref) },
    transition: if custom-transition { custom } else { themed(entry.logo-transition-metrics) },
  )
}

#let place-logo(logo, pos, dx: 0pt, dy: 0pt) = place(top + left,
  dx: pos.x + dx,
  dy: pos.y + dy,
  // Hauteur explicite : sinon l'image peut être réduite à celle du conteneur
  box(width: pos.width, height: pos.width, set-logo(logo, width: pos.width)))

// Disposition "grid" : le logo est aligné en haut, indépendamment du titre, pour
// ne pas bouger quand celui-ci passe sur plusieurs lignes. Si `conf.logo-slide-pos`
// (voir logo-placement) est fourni, il fixe la position absolue du logo et
// `logo-content` est ignoré ; sinon le logo est à (2em, top-inset).
// Pas de `measure()` ici : il empêche la convergence des gros documents.
#let base-header-draw(conf, logo-content, title-block) = {
  let x-inset = 2em
  let top-inset = conf.at("header-inset-top", default: 0.8em)

  block(width: 100%, height: conf.at("margin-top", default: 4.5em), inset: (x: x-inset, top: top-inset, bottom: 0.2em), {
    if conf.at("header-layout", default: "grid") == "stack" {
      stack(dir: ttb, spacing: 0.5em,
        logo-content,
        title-block
      )
    } else {
      let pos = conf.at("logo-slide-pos", default: none)
      let logo-cell = if pos == none { logo-content } else {
        // Hauteur choisie pour qu'un titre court soit centré sur l'encre du logo
        box(width: 4.5em, height: 2 * (pos.center - top-inset),
          place-logo(conf.logo-slide, pos, dx: -x-inset, dy: -top-inset))
      }
      grid(
        columns: (auto, 1fr),
        column-gutter: 1.5em,
        align: (left + top, horizon),
        logo-cell,
        title-block
      )
    }
  })
}

#let base-footer-draw(conf, breadcrumb-content, slide-num-content) = {
  let fg-color = if conf.dark-mode {
    conf.at("dark-text-secondary", default: white.darken(20%))
  } else {
    gray.darken(20%)
  }
  let line-color = if conf.dark-mode {
    conf.at("dark-line-color", default: gray.darken(60%))
  } else {
    gray.lighten(80%)
  }

  block(width: 100%, height: 3.0em, inset: (x: 2.5em, bottom: 0.8em, top: 0.2em), {
    set text(size: 0.65em, fill: fg-color)
    line(length: 100%, stroke: 0.5pt + line-color)
    v(0.5em)

    let show-author = conf.footer-author
    let show-title = conf.footer-title

    if not show-author and not show-title {
      grid(
        columns: (1fr, auto),
        align: (left, right),
        breadcrumb-content,
        slide-num-content
      )
    } else {
      grid(
        columns: (1fr, 1fr, 1fr),
        align: (left, center, right),
        text(size: 0.9em, weight: "regular", {
          if show-author { conf.short-author }
          if show-author and show-title [ #h(0.5em) · #h(0.5em) ]
          if show-title { conf.short-title }
        }),
        breadcrumb-content,
        slide-num-content
      )
    }
  })
}

// --- Title / ending / focus slides (contenu ; le conteneur "slide vide"
// reste propre à chaque moteur : empty-slide côté presentate) ---

#let title-slide-bg-fill(conf) = {
  if conf.dark-mode {
    conf.at("title-bg-dark", default: conf.primary-color.darken(40%))
  } else {
    conf.at("title-bg-light", default: conf.primary-color)
  }
}

#let title-slide-content(conf, body) = {
  if conf.at("title-logo-func", default: none) != none {
    (conf.title-logo-func)(conf)
  }
  body
}

// Formule partagée par focus-slide et ending-slide (identique dans
// l'original : toutes deux retombent sur les clés focus-bg-dark/light).
#let focus-slide-bg-fill(conf) = {
  if conf.dark-mode {
    conf.at("focus-bg-dark", default: conf.primary-color.darken(40%))
  } else {
    conf.at("focus-bg-light", default: conf.primary-color)
  }
}

#let logo-slot-content(conf, body) = {
  if conf.at("transition-logo-func", default: none) != none {
    (conf.transition-logo-func)(conf)
  }
  body
}

#let focus-slide-content(conf, body, subtitle: none) = {
  // Logo slot
  if conf.at("transition-logo-func", default: none) != none {
    (conf.transition-logo-func)(conf)
  }

  let is-dark = conf.dark-mode
  let text-color = if is-dark { white } else { conf.at("focus-text-color", default: white) }
  set text(fill: text-color)

  if conf.at("focus-layout", default: "centered") == "boxed" {
    let box-fill = if is-dark { conf.at("dark-bg", default: black) } else { white }
    align(center + horizon, block(
      width: 80%,
      inset: 2em,
      stroke: (left: 5pt + conf.primary-color),
      fill: box-fill,
      align(left, stack(dir: ttb, spacing: 1em,
        text(size: 2.5em, weight: "bold", fill: if is-dark { white } else { conf.primary-color }, body),
        if subtitle != none {
          text(size: 1.5em, weight: "regular", style: "italic", fill: text-color.transparentize(20%), subtitle)
        }
      ))
    ))
  } else {
    // Default centered layout (Example style)
    set text(weight: "bold")
    align(center + horizon, pad(x: 3em, stack(dir: ttb, spacing: 1em,
      text(size: 2.5em, body),
      if subtitle != none {
        text(size: 1.5em, weight: "regular", style: "italic", fill: text-color.transparentize(20%), subtitle)
      }
    )))
  }
}

// --- Transitions (part/section) ---
// Déjà indépendant de tout moteur dans l'original : ne lit que `conf`, `h`
// (le heading actif) et les primitives Typst natives (counter/numbering) en
// plus de navigator (dépendance partagée par les deux moteurs).

#let base-render-transition(h, is-annex, conf) = {
  let mapping = conf.mapping

  nav.render-transition(
    h,
    top-padding: 0pt,
    use-short-title: false,
    content-wrapper: (roadmap, h, active) => {
      let is-dark = conf.dark-mode
      let text-color = if is-dark { conf.at("dark-text", default: white) } else { conf.at("transition-text-color", default: white) }
      set text(fill: text-color, font: conf.text-font)

      // Slot pour les logos (configuré par le thème)
      if conf.at("transition-logo-func", default: none) != none {
        (conf.transition-logo-func)(conf)
      }

      let roadmap-visible = {
        let active-color = if is-dark { white } else { conf.at("transition-active-color", default: white) }
        show text.where(fill: conf.marker-color): set text(fill: active-color)
        roadmap
      }

      let role = none
      for (r, lvl) in mapping { if lvl == h.level { role = r; break } }

      // --- CASE 1: PART TRANSITION (or Appendix Section if no parts) ---
      // La seconde condition gère le cas d'un mapping sans niveau "partie" (ex: section-only) :
      // dans l'annexe, les sections sont alors promues en transitions de type "partie" pour
      // garantir un rendu visuel cohérent (titre centré pleine page) à un seul niveau hiérarchique.
      if role == "part" or (is-annex and role == "section" and not mapping.keys().contains("part")) {
         let num = if is-annex {
           numbering(conf.appendix-numbering-format, counter(heading).at(h.location()).at(0))
         } else {
           numbering(conf.part-numbering-format, counter(heading).at(h.location()).at(0))
         }

         let muted-text = text-color.transparentize(40%)
         let title-text = if is-dark { white } else { conf.at("transition-title-color", default: white) }

         if conf.at("transition-part-layout", default: "centered") == "grid" {
           align(center + horizon, block(width: 90%, grid(
             columns: (auto, 1fr),
             column-gutter: 3em,
             align: horizon,
             stack(dir: ttb, spacing: 0.5em,
               if conf.show-header-numbering {
                 text(size: 1.2em, weight: "bold", fill: muted-text, smallcaps(if is-annex { conf.appendix-title } else { conf.at("part-title", default: [Part]) }))
                 text(size: 6em, weight: "bold", fill: muted-text, num)
               }
             ),
             block(
               inset: (left: 2em, y: 0.5em),
               stroke: (left: 2pt + muted-text),
               text(size: 2.8em, weight: "bold", fill: title-text, upper(h.body))
             )
           )))
         } else {
           align(center + horizon, stack(
            spacing: 1.5em,
            if conf.show-header-numbering {
              let num-prefix = if is-annex { conf.appendix-title + " " } else { "" }
              text(size: if is-annex { 4em } else { 6em }, weight: "bold", fill: muted-text, num-prefix + num)
            },
            text(size: 3em, weight: "bold", fill: title-text, upper(h.body))
          ))
         }

      } else {
        // --- CASE 2: SECTION TRANSITION (with Roadmap) ---
        let part-lvl = mapping.at("part", default: none)
        let active-part = if part-lvl != none { active.at("h" + str(part-lvl), default: none) } else { none }

        let section-lvl = mapping.at("section", default: 1)
        let section-head = active.at("h" + str(section-lvl), default: h)
        let count = counter(heading).at(section-head.location())
        let start-idx = if mapping.keys().contains("part") { 1 } else { 0 }
        let nums = count.slice(start-idx)
        let fmt-num = if is-annex {
          numbering(conf.appendix-numbering-format, ..nums)
        } else {
          numbering(conf.numbering-format, ..nums)
        }

        let muted-text = text-color.transparentize(40%)
        let title-text = if is-dark { white } else { conf.at("transition-title-color", default: white) }

        if conf.at("transition-section-layout", default: "stack") == "grid" {
          pad(x: 3em, stack(
            dir: ttb,
            v(22%),
            if active-part != none {
              block(inset: (bottom: 2em), text(size: 1.2em, weight: "bold", fill: muted-text, upper(active-part.body)))
            },
            grid(
              columns: (auto, 1fr),
              column-gutter: 3em,
              if conf.show-header-numbering {
                text(size: conf.at("transition-num-size", default: 6em), weight: "bold", fill: muted-text, fmt-num)
              },
              block(
                inset: (left: 2em, y: 0.5em),
                stroke: (left: 2pt + muted-text),
                stack(spacing: 1em,
                  text(size: conf.at("transition-title-size", default: 2.5em), weight: "bold", fill: title-text, upper(section-head.body)),
                  block(width: 80%, align(left, roadmap-visible))
                )
              )
            )
          ))
        } else {
          if active-part != none {
            place(top + right, pad(top: 2.5em, right: 3em, text(size: 0.8em, fill: muted-text, weight: "bold", upper(active-part.body))))
          }
          pad(x: 2em, stack(
            dir: ttb,
            v(15%),
            align(center, stack(
              spacing: 0.8em,
              if conf.show-header-numbering {
                let prefix = if is-annex { conf.appendix-title + " " } else { "" }
                if is-annex {
                  text(size: conf.at("transition-title-size-annex", default: 3.5em), weight: "bold", fill: title-text, prefix + fmt-num + " " + smallcaps(section-head.body))
                } else {
                  text(size: conf.at("transition-num-size", default: 6em), weight: "bold", fill: muted-text, fmt-num)
                }
              },
              if not is-annex { text(size: conf.at("transition-title-size", default: 2.2em), weight: "bold", fill: title-text, smallcaps(section-head.body)) },
              v(1.2em),
              block(width: conf.at("transition-roadmap-width", default: 60%), align(left, roadmap-visible))
            ))
          ))
        }
      }
    }
  )
}
