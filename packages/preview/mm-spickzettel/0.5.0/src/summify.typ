// =============================================================================
// mm-spickzettel 0.5.0 – Zusammenfassungen und Spickzettel im Raster
// =============================================================================
#import "internal/check.typ": fail, check-named, check-value, check-type, check-not-empty, check-positional
#import "internal.typ": visible-state, answers-state, accent-state, theme-state, fill-state, spread-state, overflow-state, seam-state, topic-counter, section-counter, check-theme-keys, apply-theme-overrides, merge, check-nonnegative, with-defaults, current-accent, current-theme, scoped
#import "themes.typ": themes
#import "mono.typ": gray-theme, keep-gray, monochrome-rules, shade, to-gray-if
#import "parts.typ": cell-inset, fill-rest, is-bare, is-plain, is-prose, is-tall, mark, overflow-check, parts, rebuild, stretches
#import "hand.typ": grid-paper
#import "pieces.typ": on-color, line-color-of, divider-color-of, divider-width, sheet-title, has-free-dividers, free-divider, seam-line, end-seam, topic-title, topic-frame, cell-header
#import "cards.typ"

// Typen, die mehrere Parameter gemeinsam haben.
#let fill-types = (color, gradient, tiling, none, auto)

// Prüft ein Maß: Länge, Anteil oder beides zusammen, dazu die Typen aus `more`.
#let check-size(function, name, value, more: (), example: none) = {
  if type(value) not in (length, ratio) {
    check-type("mm-spickzettel", function, name, value, (relative, ..more), example: example)
  }
  check-nonnegative(function, name, value, example: example)
}

// Prüft `spread`: Schalter oder Obergrenze des Abstands.
#let check-spread(function, value) = {
  check-type("mm-spickzettel", function, "spread", value, (bool, length, auto), example: "true")
  check-nonnegative(function, "spread", value, example: "1.5em")
}

// -----------------------------------------------------------------------------
// Thema
// -----------------------------------------------------------------------------

/// Setzt das aktive Thema.
///
/// Wählt ein vordefiniertes Thema über seinen Namen oder setzt ein eigenes,
/// vollständiges Thema-Dictionary (Gestalt wie ein Eintrag von `themes`).
/// Wirkt auf alle Boxen, Leisten und Zellen, die danach folgen.
///
/// ```typ
/// #set-theme("kacheln")
/// ```
///
/// - theme (str, dictionary): Name eines Themas aus `themes` oder ein vollständiges Thema-Dictionary; `style` und einzelne Schlüssel (siehe `themes`) dürfen fehlen und nehmen dann die Werte von `"classic"`
/// -> content
#let set-theme(theme) = {
  check-value("mm-spickzettel", "set-theme", "theme", theme, (..themes.keys(), dictionary))
  if type(theme) == str {
    theme-state.update(old => keep-gray(old, with-defaults(themes.at(theme))))
  } else {
    check-theme-keys("set-theme", "theme", theme, themes.classic, complete: true)
    theme-state.update(old => keep-gray(old, with-defaults(theme)))
  }
}

/// Überschreibt einzelne Werte des aktiven Themas.
///
/// Jede Gruppe ist ein Teil-Dictionary; nur die genannten Schlüssel ändern
/// sich, alle anderen bleiben, wie das aktive Thema sie setzt.
///
/// ```typ
/// #set-theme-overrides(colors: (primary: red), sizes: (radius: 0pt))
/// ```
///
/// - colors (dictionary): Farben: `primary`, `on-primary`, `surface`, `on-surface`, `border`, `palette` (Liste), `grid`, `shadow`
/// - spacing (dictionary): Abstände: `page` (`x`, `y`, `top`), `topic`, `section`, `cell`
/// - sizes (dictionary): Maße: `headline`, `title` und `header` (je `height`, `font-size`), `border`, `divider`, `radius`
/// - typography (dictionary): Schrift: `font`, `title-font`, `header-font`, `math-font`, `font-size`, `leading`, `spacing`, `math-air`, `tracking-limit`, `weights` (`title`, `header`)
/// - style (dictionary): Aufbau: `title`, `tab`, `header`, `dividers`, `box`, `numbering`, `paper` (Werte siehe `themes`)
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// -> content
#let set-theme-overrides(
  colors: (:),
  spacing: (:),
  sizes: (:),
  typography: (:),
  style: (:),
  ..deprecated,
) = {
  check-positional("mm-spickzettel", "set-theme-overrides", deprecated,
    hint: "die Gruppen benannt schreiben, zum Beispiel `set-theme-overrides(colors: (primary: red))`")
  check-named("mm-spickzettel", "set-theme-overrides", deprecated,
    allowed: ("colors", "spacing", "sizes", "typography", "style"))
  apply-theme-overrides("set-theme-overrides", "set-theme-overrides", (
    colors: colors,
    spacing: spacing,
    sizes: sizes,
    typography: typography,
    style: style,
  ))
}

// -----------------------------------------------------------------------------
// Vorlage
// -----------------------------------------------------------------------------

/// Richtet ein Blatt im Rasterformat ein.
///
/// Setzt Seite, Schrift und Thema. Der Inhalt füllt genau eine Seite und wird
/// mit `beside`, `below`, `topic` und `cell` gegliedert. Gedacht für
/// `#show: summify.with(…)`. Aus einer Quelle entstehen drei Fassungen: das
/// volle Blatt, ein Lückenblatt (`answers: false` verdeckt die `blank`-Stellen)
/// und ein leeres Blatt (`visible: false` verdeckt die Zellen).
///
/// ```typ
/// #show: summify.with(title: [Mechanik], paper: "a5", theme: "kacheln")
///
/// #beside[
///   #topic(title: [Kinematik])[#cell[$s = v dot t$]]
/// ][
///   #topic(title: [Dynamik])[#cell[$F = m dot a$]]
/// ]
/// ```
///
/// - title (content, str, none): Titel in der Kopfzeile; `none` lässt die Kopfzeile leer
/// - paper (str): Papierformat wie bei `page`
/// - landscape (bool): Querformat
/// - visible (bool): Inhalte der Zellen zeigen; `false` blendet sie aus (Lernmodus), der Platz bleibt frei
/// - answers (bool): `blank`-Stellen zeigen; `false` verdeckt sie und setzt eine Linie an ihre Stelle
/// - spread (bool, length): Überschüssigen Platz in Zellen zwischen den Absätzen und Blöcken verteilen (Schrift und Zeilenabstand bleiben gleich); eine Länge ist die Obergrenze des Abstands, `true` nimmt `2em`
/// - mark-overflow (bool): Themenboxen und Zellen, deren Inhalt nicht in ihren Platz passt, rot umranden
/// - theme (str, dictionary, none): Name eines Themas aus `themes` oder ein vollständiges Thema-Dictionary (`style` und einzelne Schlüssel (siehe `themes`) dürfen fehlen, dann gelten die Werte von `"classic"`); `none` lässt das aktive Thema stehen
/// - theme-overrides (dictionary): einzelne Werte, die über das Thema gelegt werden, mit den Gruppen `colors`, `spacing`, `sizes`, `typography`, `style`
/// - monochrome (bool): Schwarz-Weiß-Modus: Das Thema und alles Farbige im Inhalt (Wörter, Formeln, Zeichnungen, Flächen) erscheinen in Grautönen; Bilder bleiben, wie sie sind
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// - body (content): Inhalt des Blatts
/// -> content
#let summify(
  title: none,
  paper: "a3",
  landscape: true,
  visible: true,
  answers: true,
  spread: true,
  mark-overflow: false,
  theme: "classic",
  theme-overrides: (:),
  monochrome: false,
  ..deprecated,
  body,
) = {
  check-positional("mm-spickzettel", "summify", deprecated,
    hint: "nur der Inhalt steht ohne Namen, alles andere benannt (`title: [...]`)")
  let old-hide = deprecated.named().at("hide-content", default: none)
  check-named("mm-spickzettel", "summify", deprecated,
    renamed: (
      flipped: "landscape",
      hide-content: "visible" + if type(old-hide) == bool { ": " + repr(not old-hide) } else { "" },
    ),
    allowed: ("title", "paper", "landscape", "visible", "answers", "spread", "mark-overflow", "theme", "theme-overrides", "monochrome"))
  check-not-empty("mm-spickzettel", "summify", "title", title, "kein Titel")
  check-type("mm-spickzettel", "summify", "title", title, (content, str, none))
  check-type("mm-spickzettel", "summify", "paper", paper, str, example: "\"a4\"")
  check-type("mm-spickzettel", "summify", "landscape", landscape, bool)
  check-type("mm-spickzettel", "summify", "visible", visible, bool)
  check-type("mm-spickzettel", "summify", "answers", answers, bool)
  check-spread("summify", spread)
  check-type("mm-spickzettel", "summify", "mark-overflow", mark-overflow, bool)
  check-type("mm-spickzettel", "summify", "monochrome", monochrome, bool)
  check-value("mm-spickzettel", "summify", "theme", theme, (none, ..themes.keys(), dictionary))
  if type(theme) == dictionary {
    check-theme-keys("summify", "theme", theme, themes.classic, complete: true)
  }
  check-theme-keys("summify", "theme-overrides", theme-overrides, themes.classic)

  context {
    // Thema auflösen: Name, eigenes Dictionary oder das aktive Thema
    let active = if theme == none {
      current-theme()
    } else if type(theme) == str {
      with-defaults(themes.at(theme))
    } else {
      with-defaults(theme)
    }
    if theme-overrides != (:) {
      active = merge(active, theme-overrides)
    }
    if monochrome { active = gray-theme(active) } else { let _ = active.remove("monochrome", default: none) }
    show: if monochrome { monochrome-rules } else { it => it }
    theme-state.update(active)
    visible-state.update(visible)
    answers-state.update(answers)
    spread-state.update(spread)
    overflow-state.update(mark-overflow)
    fill-state.update(false)
    seam-state.update(false)
    // jedes Blatt zählt neu
    topic-counter.update(0)

    let typo = active.typography
    // Silbentrennung nur, wenn es ohne sie nicht gut geht: hohe Kosten halten Wörter
    // zusammen, solange der Absatz dadurch nicht auseinanderfällt
    set text(size: typo.font-size, font: typo.font, hyphenate: true, costs: (hyphenation: 1500%))
    set par(justify: true, leading: typo.leading, spacing: typo.spacing)
    // etwas Spielraum in der Laufweite: gleichmäßigere Wortabstände in schmalen Spalten
    let flex = typo.tracking-limit
    set par(justification-limits: (spacing: (min: 80%, max: 150%), tracking: (min: -flex, max: flex))) if flex != 0pt
    set block(spacing: typo.spacing)
    set list(indent: 0pt, body-indent: 0.5em, spacing: typo.leading * 1.2, marker: [•])
    set enum(indent: 0pt, body-indent: 0.5em, spacing: typo.leading * 1.2)
    show math.equation: set text(font: typo.math-font)
    // Typst lässt Formeln in der Zeile um 70 % des Zeilenabstands in ihn hineinragen.
    // Brüche und Wurzeln berührten so die Unterlängen darüber; eine unsichtbare
    // Stütze macht ihre Zeile höher. Sie steht vor und hinter der Formel, denn die
    // kann selbst umbrechen; `sym.wj` hält sie an ihr fest.
    let resolve(value) = value.abs + value.em * typo.font-size.to-absolute()
    let strut = calc.max(resolve(typo.math-air) - 0.3 * resolve(typo.leading), 0pt)
    show math.equation.where(block: false): it => {
      if strut > 0pt and is-tall(it.body) {
        let post = box(width: 0pt, inset: (y: strut), box(width: 100cm, hide(it)))
        post + sym.wj + it + sym.wj + post
      } else {
        it
      }
    }

    set page(paper, flipped: landscape)
    context {
      let margin = active.spacing.page
      // Ein langer Titel bricht um, die Kopfzeile wächst mit
      let head = sheet-title(active, title, (if landscape { page.height } else { page.width }) - 2 * margin.x)
      set page(
        margin: (top: margin.top + head.extra, x: margin.x, y: margin.y),
        header-ascent: 0mm,
        header: head.body,
        background: if active.style.paper == "grid" { grid-paper(5mm, 0.5pt, active.colors.grid) },
      )

      block(width: 100%, height: 100%, breakable: false, above: 0pt, below: 0pt, scoped("sheet", active, auto, none, body))
    }
  }
}

// -----------------------------------------------------------------------------
// Anordnung im Raster
// -----------------------------------------------------------------------------

// Prüft die gemeinsamen Parameter der Anordnungsfunktionen.
#let check-arrangement(function, gutter, ratios, height, cells, allowed, lines-hint: none, direction: "horizontal") = {
  if "dividers" in allowed {
    check-named("mm-spickzettel", function, cells,
      renamed: (gap: "gutter", lines: "dividers"),
      allowed: allowed)
  } else {
    check-named("mm-spickzettel", function, cells,
      renamed: (gap: "gutter"),
      removed: (lines: lines-hint),
      allowed: allowed)
  }
  check-size(function, "gutter", gutter, more: (fraction, auto), example: "2mm")
  // wie `columns`/`rows` von `grid`: Liste, Anzahl oder ein einzelnes Maß
  if type(ratios) not in (length, ratio) {
    check-type("mm-spickzettel", function, "ratios", ratios,
      (array, int, relative, fraction, auto, none), example: "(2fr, 1fr)")
  }
  check-size(function, "height", height, more: (fraction, auto), example: "1fr")
  // `ratios` einzeln prüfen: Einträge sind Maße, eine Zahl ist die Anzahl
  let count = cells.pos().len()
  if type(ratios) == array {
    for (i, entry) in ratios.enumerate() {
      if type(entry) not in (length, ratio) {
        check-type("mm-spickzettel", function, "ratios[" + str(i) + "]", entry, (relative, fraction, auto), example: "1fr")
      }
      check-nonnegative(function, "ratios[" + str(i) + "]", entry, example: "1fr")
    }
  } else if type(ratios) == int {
    if ratios < 1 {
      fail("mm-spickzettel", function,
        "`ratios: " + str(ratios) + "` – eine Zahl ist die Anzahl der Spalten oder Zeilen und muss mindestens 1 sein; Maße als Liste schreiben, zum Beispiel `ratios: (1fr, 2fr)`")
    }
  } else {
    check-nonnegative(function, "ratios", ratios, example: "1fr")
  }
  // Spalten: genau ein Eintrag je Inhalt, sonst bricht Typst die Reihe um
  if direction == "horizontal" {
    let given = if type(ratios) == array { ratios.len() } else if type(ratios) == int { ratios } else { none }
    if given != none and given != count {
      fail("mm-spickzettel", function,
        "`ratios` hat " + str(given) + if given == 1 { " Eintrag" } else { " Einträge" } + " für " + str(count) + if count == 1 { " Inhalt" } else { " Inhalte" } + " – für jede Spalte genau einen Eintrag angeben, zum Beispiel `ratios: " + repr(count * (1fr,)) + "`")
    }
  }
}

// Setzt eine geprüfte Anordnung. `gap` ist der Schlüssel in `spacing`, den
// `gutter: auto` nimmt.
#let arrangement(direction, dividers, gutter, ratios, height, items, gap: "topic") = {
  let make(fills, group) = context {
    let theme = current-theme()
    let count = items.len()
    let accent = current-accent()
    let across = direction == "horizontal"
    let free = has-free-dividers(theme)

    let (columns, rows) = if across {
      (if ratios == none { count * (1fr,) } else { ratios }, height)
    } else {
      ((1fr,), if ratios == none { count * (auto,) } else { ratios })
    }
    // In einem Platz ohne bestimmte Höhe hat `1fr` nichts zu verteilen: dann ist
    // jede Zeile so hoch wie ihr Inhalt
    let natural = fills == false
    if natural {
      let flat(track) = if type(track) == fraction { auto } else { track }
      rows = if type(rows) == array { rows.map(flat) } else { flat(rows) }
    }

    let gutter-value = if gutter == auto { theme.spacing.at(gap) } else { gutter }

    // Karten statt Trennlinien: jeder Platz ist eine eigene Karte
    if dividers and theme.style.box == "cards" {
      return cards.card-grid(theme, accent, items, direction, columns, rows, gutter-value, group: group)
    }

    // Eine Zelle füllt die Höhe ihres Platzes nur in einer Zeile mit bestimmter
    // Höhe (`1fr`, Länge); in einer `auto`-Zeile ist sie so hoch wie ihr Inhalt.
    let row-fills(rows, i) = {
      let track = if across { rows } else if type(rows) == array {
        rows.at(calc.min(i, rows.len() - 1))
      } else {
        rows
      }
      track != auto and type(track) != int
    }

    // `shown: false` verdeckt den Inhalt, aber nicht die Trennlinien
    let shown = group == none or group.shown

    let arranged(rows, natural: natural) = {
      let entries = ()
      for (i, item) in items.enumerate() {
        let fills = not natural and row-fills(rows, i)
        let bare = dividers and is-bare(item)
        // loser Text bekommt den Innenabstand einer Zelle
        let prose = bare and is-prose(item)
        let item = if prose { pad(..cell-inset(theme, none), item) } else { item }
        let divider = if free and dividers and i > 0 {
          free-divider(theme, accent, vertical: across,
            shift: if type(gutter-value) == length { -gutter-value / 2 } else { 0pt })
        }
        entries.push({
          if free {
            if not bare { divider }
            seam-state.update(false)
          }
          fill-state.update(fills)
          // Zellen richten sich selbst aus; bloßer Inhalt steht zwischen freien
          // Trennlinien mittig wie in einer Zelle, zwischen Rasterlinien oben
          let body = if natural or not shown { rebuild(item, shown: shown, natural: natural) } else { item }
          if bare and fills and (free or prose) { std.align(horizon, body) } else { body }
          fill-state.update(false)
          // Zellen prüfen sich selbst; bloßer Inhalt bringt seinen Innenabstand mit
          if bare and fills { overflow-check(item, slack: if prose { 0pt } else { theme.spacing.cell * 1.5 }) }
          // über Flächen, die bis an den Rand reichen
          if bare { divider }
        })
        if dividers and theme.style.dividers == "line" and i < count - 1 {
          let line = divider-color-of(theme, accent) + divider-width(theme)
          entries.push(if across { grid.vline(stroke: line) } else { grid.hline(stroke: line) })
        }
      }
      grid(
        columns: columns,
        rows: rows,
        align: top,
        column-gutter: if across { gutter-value } else { 0pt },
        row-gutter: if across { 0pt } else { gutter-value },
        ..entries
      )
    }

    let body = if dividers and across and rows == auto {
      // Alle Zellen der Reihe sind so hoch wie die höchste: dann reichen die
      // Trennlinien bis unten, und niedrigerer Inhalt steht in der Mitte
      layout(size => arranged(measure(std.block(width: size.width, arranged(auto, natural: true))).height, natural: false))
    } else {
      arranged(rows)
    }

    if free and dividers {
      // unter einer fertigen Zelle: Trennlinie über der ganzen Anordnung
      stack(dir: ttb, spacing: 0pt, seam-line(theme), body)
      end-seam(theme)
    } else {
      body
    }
  }
  let tracks = if direction == "horizontal" { (height,) } else if type(ratios) == array { ratios } else { (ratios,) }
  mark(if dividers { "grid" } else { "layout" },
    plain: is-plain(items, direction),
    stretch: tracks.any(track => type(track) == fraction),
    make: make,
    make(auto, none))
}

/// Ordnet Inhalte in einem Raster nebeneinander oder untereinander an.
///
/// Grundlage für `beside`, `below`, `cell-columns` und `cell-rows`: die
/// Richtung ist wählbar, Trennlinien lassen sich zuschalten. Nebeneinander
/// teilt `ratios` die Spaltenbreiten, untereinander die Zeilenhöhen; ohne
/// Angabe sind Spalten gleich breit und Zeilen so hoch wie ihr Inhalt (`auto`).
/// Ein Eintrag `1fr` füllt den Rest.
///
/// ```typ
/// #cell-grid(direction: "vertical", ratios: (auto, 1fr), dividers: true)[Oben][Unten]
/// ```
///
/// - direction (str): Richtung: `"horizontal"` (nebeneinander) oder `"vertical"` (untereinander)
/// - dividers (bool): Trennlinien zwischen den Inhalten
/// - gutter (length, relative, fraction, auto): Abstand zwischen den Inhalten; `auto` nimmt `spacing.topic` aus dem Thema
/// - ratios (array, int, length, ratio, relative, fraction, auto, none): Spaltenbreiten oder Zeilenhöhen wie `columns` und `rows` von `grid`, zum Beispiel `(2fr, 1fr)`; `none` teilt Spalten gleichmäßig und setzt Zeilen auf `auto`
/// - height (length, relative, fraction, auto): nur nebeneinander: Höhe der Reihe; `1fr` füllt den verfügbaren Platz (die Trennlinien reichen bis unten), `auto` nimmt nur die Höhe des Inhalts
/// - ..cells (content): die anzuordnenden Inhalte
/// -> content
#let cell-grid(
  direction: "horizontal",
  dividers: false,
  gutter: auto,
  ratios: none,
  height: 1fr,
  ..cells,
) = {
  check-arrangement("cell-grid", gutter, ratios, height, cells,
    ("direction", "dividers", "gutter", "ratios", "height"), direction: direction)
  check-value("mm-spickzettel", "cell-grid", "direction", direction, ("horizontal", "vertical"))
  check-type("mm-spickzettel", "cell-grid", "dividers", dividers, bool)

  arrangement(direction, dividers, gutter, ratios, height, cells.pos())
}

/// Ordnet Boxen nebeneinander an, ohne Trennlinien.
///
/// Gedacht für Themenboxen (`topic`). Ohne `ratios` sind alle Spalten gleich
/// breit; die Reihe füllt die Höhe.
///
/// ```typ
/// #beside(ratios: (1fr, 2fr))[Links][Rechts]
/// ```
///
/// - gutter (length, relative, fraction, auto): Abstand zwischen den Inhalten; `auto` nimmt `spacing.topic` aus dem Thema
/// - ratios (array, int, length, ratio, relative, fraction, auto, none): Spaltenbreiten wie `columns` von `grid`; `none` teilt gleichmäßig
/// - height (length, relative, fraction, auto): Höhe der Reihe; `1fr` füllt den Platz, `auto` nimmt die Höhe des Inhalts
/// - ..cells (content): die anzuordnenden Inhalte
/// -> content
#let beside(gutter: auto, ratios: none, height: 1fr, ..cells) = {
  check-arrangement("beside", gutter, ratios, height, cells, ("gutter", "ratios", "height"),
    lines-hint: "Trennlinien setzt `cell-grid(direction: \"horizontal\", dividers: true)`")
  cell-grid(direction: "horizontal", gutter: gutter, ratios: ratios, height: height, ..cells.pos())
}

/// Ordnet Boxen untereinander an, ohne Trennlinien.
///
/// Gedacht für Themenboxen (`topic`), die den Platz ihrer Zeile füllen. Ohne
/// `ratios` teilen sich alle Zeilen die Höhe gleichmäßig (`1fr`). Für Inhalte,
/// die nur so hoch sein sollen wie nötig, `auto` einsetzen, zum Beispiel
/// `(auto, 1fr)`; eine Themenbox in einer `auto`-Zeile braucht dann
/// `height: auto`.
///
/// ```typ
/// #below(ratios: (2fr, 1fr))[Oben][Unten]
/// ```
///
/// - gutter (length, relative, fraction, auto): Abstand zwischen den Inhalten; `auto` nimmt `spacing.topic` aus dem Thema
/// - ratios (array, int, length, ratio, relative, fraction, auto, none): Zeilenhöhen wie `rows` von `grid`; `none` teilt gleichmäßig
/// - ..cells (content): die anzuordnenden Inhalte
/// -> content
#let below(gutter: auto, ratios: none, ..cells) = {
  check-arrangement("below", gutter, ratios, 1fr, cells, ("gutter", "ratios"), direction: "vertical",
    lines-hint: "Trennlinien setzt `cell-grid(direction: \"vertical\", dividers: true)`")
  let heights = if ratios == none { cells.pos().len() * (1fr,) } else { ratios }
  cell-grid(direction: "vertical", gutter: gutter, ratios: heights, ..cells.pos())
}

/// Ordnet Zellen nebeneinander an, mit Trennlinien dazwischen.
///
/// Gedacht für Zellen (`cell`) innerhalb einer Themenbox. Die Linien reichen
/// bis zum unteren Rand des verfügbaren Platzes.
///
/// ```typ
/// #cell-columns(ratios: (1fr, 1fr))[#cell[Links]][#cell[Rechts]]
/// ```
///
/// - gutter (length, relative, fraction, auto): Abstand zwischen den Zellen; `auto` nimmt `spacing.section` aus dem Thema
/// - ratios (array, int, length, ratio, relative, fraction, auto, none): Spaltenbreiten wie `columns` von `grid`; `none` teilt gleichmäßig
/// - height (length, relative, fraction, auto): Höhe der Reihe; `1fr` füllt den Platz, `auto` nimmt die Höhe des Inhalts (nötig in einer `auto`-Zeile von `cell-rows`)
/// - ..cells (content): die anzuordnenden Zellen
/// -> content
#let cell-columns(gutter: auto, ratios: none, height: 1fr, ..cells) = {
  check-arrangement("cell-columns", gutter, ratios, height, cells, ("gutter", "ratios", "height"),
    lines-hint: "`cell-columns` setzt immer Trennlinien; ohne sie `cell-grid(direction: \"horizontal\")` schreiben")
  arrangement("horizontal", true, gutter, ratios, height, cells.pos(), gap: "section")
}

/// Ordnet Zellen untereinander an, mit Trennlinien dazwischen.
///
/// Gedacht für Zellen (`cell`) innerhalb einer Themenbox. Jede Zeile ist so
/// hoch wie ihr Inhalt; mit `ratios: (auto, 1fr)` füllt die letzte Zelle den
/// Rest.
///
/// ```typ
/// #cell-rows(ratios: (auto, 1fr))[#cell[Oben]][#cell[Unten]]
/// ```
///
/// - gutter (length, relative, fraction, auto): Abstand zwischen den Zellen; `auto` nimmt `spacing.section` aus dem Thema
/// - ratios (array, int, length, ratio, relative, fraction, auto, none): Zeilenhöhen wie `rows` von `grid`; `none` setzt alle Zeilen auf `auto`
/// - ..cells (content): die anzuordnenden Zellen
/// -> content
#let cell-rows(gutter: auto, ratios: none, ..cells) = {
  check-arrangement("cell-rows", gutter, ratios, 1fr, cells, ("gutter", "ratios"), direction: "vertical",
    lines-hint: "`cell-rows` setzt immer Trennlinien; ohne sie `cell-grid(direction: \"vertical\")` schreiben")
  arrangement("vertical", true, gutter, ratios, 1fr, cells.pos(), gap: "section")
}

// -----------------------------------------------------------------------------
// Inhaltsblöcke
// -----------------------------------------------------------------------------

// Inhalt einer Themenbox, in der Zellen lose untereinander stehen. Enthält eine
// davon `1fr`-Zeilen, rechnen die sonst mit der Höhe der ganzen Box, und was
// daneben steht, fällt heraus. Dann bekommt die letzte solche Zelle genau den
// Rest der Höhe, alle anderen sind so hoch wie ihr Inhalt.
#let stacked(body, fills) = {
  let found = parts(body)
  let last = found.position(part => part.at("stretch", default: false))
  if last == none { return body }
  last = found.len() - 1 - found.rev().position(part => part.at("stretch", default: false))
  // Ein Raster allein oder am Ende nimmt sich den Rest schon selbst
  if found.at(last).kind != "cell" and last == found.len() - 1 and found.slice(0, last).all(part => not part.at("stretch", default: false)) {
    return body
  }
  let rows = ()
  let items = ()
  for (i, part) in found.enumerate() {
    let stretch = part.at("stretch", default: false)
    if stretch and i == last and fills {
      rows.push(1fr)
      items.push(if part.kind == "cell" { (part.make)(true, none) } else { part.body })
    } else {
      let item = if stretch { (part.make)(false, none) } else { part.body }
      if rows.len() > 0 and rows.last() == auto { items.last() += item } else {
        rows.push(auto)
        items.push(item)
      }
    }
  }
  grid(columns: (1fr,), rows: rows, ..items)
}

/// Themenbox mit Titel.
///
/// Rahmen für einen thematischen Bereich des Blatts: oben der Titel, darunter
/// der Inhalt. Wie Titel und Box aussehen, bestimmt das Thema (`style.tab`,
/// `style.box`): im Thema `"classic"` ein Reiter über dem umrandeten Inhalt, in
/// `"kacheln"` eine große Pille in einer getönten Box, in `"lehrbuch"` ein Band
/// mit Nummer, in `"heft"` ein Klebestreifen auf einem Zettel. Der Inhalt
/// beginnt oben. Mehrere `cell` und `section` stehen untereinander, ohne
/// abgeschnitten zu werden. Mit `accent` bekommt eine einzelne Box ihre eigene
/// Farbe.
///
/// ```typ
/// #topic(title: [Kinematik], accent: blue)[
///   #cell(title: [Weg])[$s = v dot t$]
///   #cell(title: [Geschwindigkeit])[$v = s / t$]
/// ]
/// ```
///
/// - title (content, str, none): Titel der Box; `none` lässt ihn weg
/// - height (length, relative, auto): Höhe der Box samt Titel; `100%` füllt den Platz der Rasterzelle, `auto` nimmt die Höhe des Inhalts
/// - width (length, relative, fraction, auto): Breite des Inhaltsbereichs
/// - spread (bool, length, auto): Platz in den Zellen der Box zwischen den Blöcken verteilen (siehe `cell`); `auto` folgt `spread` von `summify`
/// - accent (color, auto): eigene Farbe dieser Box für Titel, Rahmen, Überschriften und Trennlinien; `auto` nimmt das Thema (in `"kacheln"` die nächste Farbe aus `colors.palette`)
/// - fill (color, gradient, tiling, none, auto): Füllung hinter dem Titel; `auto` nimmt `accent` oder `colors.primary` aus dem Thema
/// - stroke (stroke, length, color, dictionary, none, auto): Rahmenlinie; `auto` nimmt `colors.border` und `sizes.border` aus dem Thema
/// - radius (length, relative, dictionary, auto): Eckenradius; `auto` nimmt `sizes.radius` aus dem Thema. Ein Dictionary mit einzelnen Ecken (wie bei `box`) geht nur ohne `title`
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// - body (content): Inhalt der Themenbox
/// -> content
#let topic(
  title: none,
  height: 100%,
  width: 100%,
  spread: auto,
  accent: auto,
  fill: auto,
  stroke: auto,
  radius: auto,
  ..deprecated,
  body,
) = {
  check-positional("mm-spickzettel", "topic", deprecated,
    hint: "Titel als zweites Inhaltsargument – `topic(title: [...])[...]` schreiben")
  check-named("mm-spickzettel", "topic", deprecated,
    allowed: ("title", "height", "width", "spread", "accent", "fill", "stroke", "radius"))
  check-not-empty("mm-spickzettel", "topic", "title", title, "kein Titel")
  check-type("mm-spickzettel", "topic", "title", title, (content, str, none))
  check-size("topic", "height", height, more: (auto,), example: "10cm")
  check-size("topic", "width", width, more: (fraction, auto))
  check-spread("topic", spread)
  check-type("mm-spickzettel", "topic", "accent", accent, (color, auto), example: "blue")
  check-type("mm-spickzettel", "topic", "fill", fill, fill-types)
  check-type("mm-spickzettel", "topic", "stroke", stroke,
    (std.stroke, length, color, gradient, tiling, dictionary, none, auto), example: "1pt + black")
  check-size("topic", "radius", radius, more: (dictionary, auto), example: "4pt")
  if title != none and type(radius) == dictionary {
    fail("mm-spickzettel", "topic",
      "`radius` als Dictionary neben `title` – mit Titel ein einzelnes Maß angeben, zum Beispiel `radius: 4pt`")
  }

  if title != none { topic-counter.step() }
  context {
    let theme = current-theme()
    let style = theme.style
    // Ohne eigene Farbe der Reihe nach eine aus der Palette des Themas
    let palette = theme.colors.palette
    let accent = if accent == auto and title != none and palette.len() > 0 {
      palette.at(calc.rem(topic-counter.get().first() - 1, palette.len()))
    } else {
      accent
    }
    let accent = shade(theme, accent)
    let fill = shade(theme, fill)
    let numbered = style.numbering == "decimal" and title != none
    let radius-value = if radius == auto { theme.sizes.radius } else { radius }

    // Karten: Zellen mit Fugen in die getönte Fläche setzen
    let gap = theme.spacing.section
    let body = if style.box == "cards" {
      pad(
        x: gap, bottom: gap,
        // unter der Pille ist die Fuge schon da; ohne den halben Kartenrand
        // schnitte die Box dessen obere Hälfte ab
        top: if style.tab == "badge" and title != none { theme.sizes.border / 2 } else { gap },
        cards.arrange(theme, accent, parts(body), fills: height != auto),
      )
    } else {
      stacked(body, height != auto)
    }

    let outer-spread = spread-state.get()
    let marking = overflow-state.get()

    // Der Inhalt beginnt oben; die Akzentfarbe gilt für die Überschriften darin
    let content = {
      accent-state.update(accent)
      fill-state.update(false)
      seam-state.update(false)
      if numbered { section-counter.update(0) }
      if spread != auto { spread-state.update(spread) }
      if marking and height != auto {
        layout(size => {
          // Wird der Inhalt abgeschnitten? Dann rot umranden.
          let needed = measure(std.block(width: size.width, body)).height
          body
          if needed > size.height + 0.5pt {
            place(top + left, dx: 0.75pt, dy: 0.75pt,
              rect(width: size.width - 1.5pt, height: size.height - 1.5pt, stroke: 1.5pt + red, fill: none, radius: 2pt))
            place(bottom + right, dx: -1mm, dy: -1mm,
              text(red, size: 7pt, weight: "bold")[Inhalt zu lang])
          }
        })
      } else {
        body
      }
      if spread != auto { spread-state.update(outer-spread) }
      accent-state.update(auto)
      seam-state.update(false)
    }
    let content = scoped(here().position(), theme, accent, if numbered { topic-counter.get().first() }, content)
    // Setzt Titel und Rahmen um den Inhalt; `room` ist die Breite der Box
    let build(room) = {
      let head = topic-title(theme, title, room,
        fill: if fill != auto { fill } else if accent != auto { accent } else { theme.colors.primary },
        ink: if accent != auto and fill == auto { on-color(accent) } else { theme.colors.on-primary },
        stroke: if stroke != auto { stroke } else if style.box == "outline" { line-color-of(theme, accent) + theme.sizes.border } else { none },
        radius: radius-value,
        numbered: numbered,
      )

      // Titel im Rahmen: der Inhalt bekommt den Rest der Höhe
      let content = if head.inside == 0pt { content } else {
        stack(
          dir: ttb,
          spacing: 0pt,
          if head.row != none { head.row } else { v(head.inside) },
          box(
            width: if width == auto { auto } else { 100% },
            height: if height == auto { auto } else { 100% - head.inside },
            clip: true,
            content,
          ),
        )
      }

      let framed(width, height, corners) = topic-frame(theme, accent, width,
        if height == auto { auto } else { height - head.above }, corners, content, stroke: stroke, titled: title != none)

      if head.tab != none {
        // Reiter und Inhalt lückenlos übereinander
        stack(dir: ttb, spacing: 0pt, head.tab,
          framed(width, height, (bottom-left: radius-value, bottom-right: radius-value, top-right: radius-value)))
      } else if head.overlay != none {
        std.block(width: width, height: height, above: 0pt, below: 0pt, breakable: false, {
          v(head.above, weak: false)
          framed(if width == auto { auto } else { 100% }, if height == auto { auto } else { 100% }, radius-value)
          place(top + center, head.overlay)
        })
      } else {
        framed(width, height, radius-value)
      }
    }
    if title == none {
      build(0pt)
    } else {
      layout(size => build(if type(width) in (length, ratio, relative) {
        let wanted = width + 0% + 0pt
        wanted.length.to-absolute() + wanted.ratio * size.width
      } else {
        size.width
      }))
    }
  }
}

/// Überschrift innerhalb einer Themenbox.
///
/// Setzt eine Überschrift in eine eigene Zeile. Das Thema (`style.header`)
/// bestimmt ihre Gestalt: eine Leiste mit Linien oben und unten (`"bar"`), ein
/// Etikett in der Ecke der Karte (`"label"`), fetter Text mit Nummernkästchen
/// (`"chip"`) oder ein Textmarkerstrich hinter dem Text (`"highlighter"`). Eine
/// `cell` mit `title` benutzt sie selbst.
///
/// ```typ
/// #section[Gleichförmige Bewegung]
/// ```
///
/// - fill (color, gradient, tiling, none, auto): Füllung von Leiste, Etikett, Nummernkästchen oder Textmarkerstrich; `auto` nimmt die Akzentfarbe der Themenbox oder `colors.surface` aus dem Thema
/// - height (length, relative, fraction, auto): Höhe der Überschrift; `auto` nimmt `sizes.header.height` aus dem Thema
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// - body (content, str, none): Text der Überschrift; `none` setzt eine leere
/// -> content
#let section(fill: auto, height: auto, ..deprecated, body) = {
  check-positional("mm-spickzettel", "section", deprecated,
    hint: "nur die Beschriftung steht ohne Namen – der Inhalt des Abschnitts folgt danach in `cell[...]`")
  if "title" in deprecated.named() {
    fail("mm-spickzettel", "section", "Beschriftung als `title:` – `section[...]` schreiben")
  }
  check-named("mm-spickzettel", "section", deprecated, allowed: ("fill", "height"))
  check-type("mm-spickzettel", "section", "fill", fill, fill-types)
  check-size("section", "height", height, more: (fraction, auto), example: "6mm")
  check-type("mm-spickzettel", "section", "body", body, (content, str, none), example: "[Text]")

  mark("section", title: body, fill: fill, height: height, context {
    let theme = current-theme()
    let header = cell-header(theme, body, fill: to-gray-if(theme, fill), height: height)
    if has-free-dividers(theme) {
      // Die Trennlinie braucht die Überschrift als Bezug, sonst stünde sie oben in der Box
      std.block(width: 100%, height: if type(height) == fraction { height } else { auto }, above: 0pt, below: 0pt,
        stack(dir: ttb, spacing: 0pt, seam-line(theme), header))
    } else {
      header
    }
  })
}

/// Zelle mit Inhalt innerhalb einer Themenbox.
///
/// Setzt den Inhalt in die Zelle, auf Wunsch unter einer Überschrift. Hat die Zelle mehr Höhe als ihr Inhalt braucht (eine
/// `1fr`-Zeile, eine niedrigere Zelle neben einer höheren), steht der Inhalt
/// senkrecht mittig (`valign: horizon`); das gilt in den Anordnungen
/// `cell-rows`, `cell-columns` und `cell-grid` mit bestimmter Höhe. Mehrere
/// Zellen ohne Anordnung stehen einfach untereinander, jede so hoch wie ihr
/// Inhalt. Mit `spread` wird der überschüssige Platz zwischen den Absätzen und
/// Blöcken der Zelle verteilt; Schriftgröße und Zeilenabstand bleiben überall
/// gleich. Im Lernmodus (`visible: false`) bleibt der Platz frei, die
/// Überschrift bleibt stehen.
///
/// ```typ
/// #cell(title: [Formel], align: center)[$ v = s / t $]
/// ```
///
/// - title (content, str, none): Überschrift der Zelle, gesetzt wie `section`; `none` lässt sie weg
/// - inset (length, relative, dictionary, auto): Innenabstand; `auto` nimmt waagerecht `spacing.cell` aus dem Thema und senkrecht etwas weniger, je nach Überschrift (`"classic"`: drei Viertel davon)
/// - align (alignment): waagerechte Ausrichtung des Inhalts
/// - valign (alignment): senkrechte Ausrichtung des Inhalts: `top`, `horizon` (Vorgabe, mittig) oder `bottom`; wirkt in einer Zelle, die mehr Höhe hat als ihr Inhalt
/// - spread (bool, length, auto): überschüssige Höhe zwischen den Absätzen und Blöcken der Zelle verteilen, so weit, bis der Inhalt die Zelle füllt oder der Abstand die Obergrenze erreicht (`true` = `2em`, eine Länge ist die Obergrenze); der Rest bleibt über und unter dem Inhalt nach `valign`. `auto` folgt `topic` bzw. `summify`
/// - visible (bool, auto): Inhalt zeigen; `auto` folgt `visible` von `summify`
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// - body (content): Inhalt der Zelle
/// -> content
#let cell(
  title: none,
  inset: auto,
  align: left,
  valign: horizon,
  spread: auto,
  visible: auto,
  ..deprecated,
  body,
) = {
  check-positional("mm-spickzettel", "cell", deprecated,
    hint: "Überschrift als zweites Inhaltsargument – `cell(title: [...])[...]` schreiben")
  let old = deprecated.named()
  let old-hide = old.at("hide", default: auto)
  check-named("mm-spickzettel", "cell", deprecated,
    renamed: (
      align-content: "align",
      hide: "visible: " + if type(old-hide) == bool { repr(not old-hide) } else { "auto" },
    ),
    allowed: ("title", "inset", "align", "valign", "spread", "visible"))
  check-not-empty("mm-spickzettel", "cell", "title", title, "keine Überschrift")
  check-type("mm-spickzettel", "cell", "title", title, (content, str, none))
  check-size("cell", "inset", inset, more: (dictionary, auto), example: "2mm")
  check-type("mm-spickzettel", "cell", "align", align, alignment)
  check-type("mm-spickzettel", "cell", "valign", valign, alignment, example: "horizon")
  check-spread("cell", spread)
  check-type("mm-spickzettel", "cell", "visible", visible, (bool, auto), example: "false")
  if align.axis() == "vertical" {
    fail("mm-spickzettel", "cell", "`align: " + repr(align) + "` ist senkrecht – für die waagerechte Lage `left`, `center` oder `right`, senkrecht gilt `valign`")
  }
  if valign.axis() == "horizontal" {
    fail("mm-spickzettel", "cell", "`valign: " + repr(valign) + "` ist waagerecht – für die senkrechte Lage `top`, `horizon` oder `bottom`, waagerecht gilt `align`")
  }

  let make(fills, group) = context {
    let theme = current-theme()
    let as-card = theme.style.box == "cards"
    let filling = if fills == auto { fill-state.get() } else { fills }
    let shown = if visible == auto { visible-state.get() } else { visible }

    // Eine Zelle, die nur weitere Zellen anordnet, ist selbst keine Karte
    let inner = if as-card { parts(body) } else { () }
    if inner.len() == 1 and inner.first().kind == "grid" {
      let outer-visible = visible-state.get()
      visible-state.update(shown)
      if title == none {
        (inner.first().make)(filling, (joined: false, shown: shown))
      } else {
        cards.headed(theme, current-accent(), title, inner.first(), fills: filling, shown: shown)
      }
      visible-state.update(outer-visible)
      return
    }

    // Ordnet der Inhalt selbst Zellen an, bleiben im leeren Blatt deren Trennlinien
    // stehen; nur was in ihnen steht, wird verdeckt.
    let wants-height = stretches(body)
    let arranging = parts(body).any(part => part.kind != none)
    let natural = wants-height and not filling
    let body = if arranging and (natural or not shown) { rebuild(body, shown: shown, natural: natural) } else { body }

    let inset-value = if inset == auto { cell-inset(theme, title) } else { inset }
    let spreading = if spread == auto { spread-state.get() } else { spread }
    let cap = if type(spreading) == length { spreading } else if spreading == true { 2em } else { none }

    // Der Platz wird gemessen, auch wenn der Inhalt verdeckt ist: so haben alle
    // drei Fassungen des Blatts dieselben Abstände.
    let spaced = if cap != none {
      let base = theme.typography.spacing
      layout(size => {
        let at(gap) = {
          set par(spacing: gap)
          set std.block(spacing: gap)
          fill-rest(body, gap)
        }
        // Der Block füllt die Höhe, damit `fr`-Zeilen im Inhalt wie sonst den Rest bekommen
        let put(gap) = std.block(width: 100%, height: size.height, above: 0pt, below: 0pt, std.align(align + valign, at(gap)))
        let height-at(gap) = measure(std.block(width: size.width, at(gap))).height
        let room = size.height
        let (base, cap) = (base.to-absolute(), cap.to-absolute())
        if room > 100000pt or cap <= base or height-at(base) >= room {
          put(base)
        } else if height-at(cap) <= room {
          put(cap)
        } else {
          let (low, high) = (0.0, 1.0)
          for _ in range(7) {
            let mid = (low + high) / 2
            if height-at(base + (cap - base) * mid) <= room { low = mid } else { high = mid }
          }
          put(base + (cap - base) * low)
        }
      })
    } else {
      fill-rest(body, par.spacing)
    }

    // Überschrift und Inhalt übereinander. Nur in einer Zeile mit bestimmter Höhe
    // (`fills`) hat die Zelle Platz übrig; sonst richtet sich der Inhalt nur
    // waagerecht aus, und zu langer Inhalt würde nur unten abgeschnitten.
    let assemble(header, fills) = {
      let content = block(
        width: 100%,
        height: if fills { 100% } else { auto },
        inset: inset-value,
        above: 0pt,
        below: 0pt,
        std.align(if fills { align + valign } else { align }, if fills { spaced } else { body }),
      )
      let content = if shown or arranging { content } else { hide(content) }
      if fills { content += overflow-check(block(width: 100%, inset: inset-value, body)) }
      if header == none {
        content
      } else if fills {
        grid(columns: (1fr,), rows: (auto, 1fr), header, content)
      } else {
        stack(dir: ttb, spacing: 0pt, header, content)
      }
    }

    // `visible` an der Zelle gilt auch für die Zellen, die in ihr stehen
    let outer-visible = visible-state.get()
    let switch = arranging and shown != outer-visible
    if switch { visible-state.update(shown) }

    if as-card {
      let accent = current-accent()
      cards.when-filling(filling, fills => cards.card(
        theme, accent, fills: fills, joined: group != none and group.joined,
        assemble(if title != none { cards.label-box(theme, accent, title) }, fills),
      ))
    } else {
      let fills = filling and (valign != top or cap != none or wants-height or overflow-state.get())
      block(
        width: 100%,
        height: if fills { 100% } else { auto },
        above: 0pt,
        below: 0pt,
        breakable: false,
        {
          if title == none { seam-line(theme) }
          assemble(if title != none { section(title) }, fills)
        },
      )
      end-seam(theme)
    }
    if switch { visible-state.update(outer-visible) }
  }
  mark("cell", plain: title == none, stretch: stretches(body), make: make, make(auto, none))
}

// -----------------------------------------------------------------------------
// Kleine Helfer für den Inhalt
// -----------------------------------------------------------------------------

/// Hebt einen Begriff farbig hervor.
///
/// ```typ
/// Der Vektor heißt #hl(red)[Stützvektor].
/// ```
///
/// - color (color): Farbe der Hervorhebung
/// - body (content, str): hervorzuhebender Text
/// - bold (bool): fett setzen
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// -> content
#let hl(color, body, bold: true, ..deprecated) = {
  check-positional("mm-spickzettel", "hl", deprecated,
    hint: "Farbe und Text, mehr nicht – `hl(red)[Begriff]` schreiben")
  check-named("mm-spickzettel", "hl", deprecated, allowed: ("bold",))
  check-type("mm-spickzettel", "hl", "color", color, std.color, example: "red")
  check-type("mm-spickzettel", "hl", "body", body, (content, str), example: "[Begriff]")
  check-type("mm-spickzettel", "hl", "bold", bold, bool)
  text(fill: color, weight: if bold { "bold" } else { "regular" }, body)
}

/// Setzt einen Begriff fett, gefolgt von seiner Erklärung.
///
/// ```typ
/// #def[Pfadregel][Die Wahrscheinlichkeit eines Ergebnisses ist das Produkt entlang des Pfades.]
/// ```
///
/// - term (content, str): der erklärte Begriff
/// - body (content, str): die Erklärung
/// - color (color, auto): Farbe des Begriffs; `auto` lässt die Textfarbe
/// - sep (content, str): Zeichen zwischen Begriff und Erklärung
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// -> content
#let def(term, body, color: auto, sep: ":", ..deprecated) = {
  check-positional("mm-spickzettel", "def", deprecated,
    hint: "Begriff und Erklärung, mehr nicht – `def[Begriff][Erklärung]` schreiben")
  check-named("mm-spickzettel", "def", deprecated, allowed: ("color", "sep"))
  check-type("mm-spickzettel", "def", "term", term, (content, str), example: "[Begriff]")
  check-type("mm-spickzettel", "def", "body", body, (content, str), example: "[Erklärung]")
  check-type("mm-spickzettel", "def", "color", color, (std.color, auto), example: "blue")
  check-type("mm-spickzettel", "def", "sep", sep, (content, str), example: "\":\"")
  let head = strong(term)
  [#if color == auto { head } else { text(fill: color, head) }#sep #body]
}

/// Setzt ein Beispiel kursiv, mit einer Marke davor.
///
/// ```typ
/// #example[$P("Pizza") = 30","5%$]
/// ```
///
/// - body (content, str): das Beispiel
/// - label (content, str): Marke vor dem Beispiel
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// -> content
#let example(body, label: [z. B.], ..deprecated) = {
  check-positional("mm-spickzettel", "example", deprecated,
    hint: "nur das Beispiel steht ohne Namen – `example[…]` schreiben")
  check-named("mm-spickzettel", "example", deprecated, allowed: ("label",))
  check-type("mm-spickzettel", "example", "body", body, (content, str), example: "[Beispiel]")
  check-type("mm-spickzettel", "example", "label", label, (content, str), example: "[Beispiel]")
  [#text(weight: "bold", label) #emph(body)]
}

/// Setzt einen farbig abgesetzten Hinweis.
///
/// ```typ
/// #note(color: red)[Vorzeichen beachten!]
/// ```
///
/// - body (content, str): der Hinweis
/// - color (color, auto): Farbe von Balken und Hintergrund; `auto` nimmt `colors.primary` aus dem Thema, bei Themen mit `colors.palette` die Farbe der Box
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// -> content
#let note(body, color: auto, ..deprecated) = {
  check-positional("mm-spickzettel", "note", deprecated,
    hint: "nur der Hinweis steht ohne Namen – `note[…]` schreiben")
  check-named("mm-spickzettel", "note", deprecated, allowed: ("color",))
  check-type("mm-spickzettel", "note", "body", body, (content, str), example: "[Hinweis]")
  check-type("mm-spickzettel", "note", "color", color, (std.color, auto), example: "red")
  context {
    let theme = current-theme()
    let accent = current-accent()
    let tone = if color != auto {
      shade(theme, color)
    } else if theme.colors.palette.len() > 0 and accent != auto {
      accent // farbige Boxen: der Hinweis in der Farbe der Box
    } else {
      theme.colors.primary
    }
    block(
      width: 100%,
      fill: tone.lighten(88%),
      stroke: (left: 2pt + tone),
      inset: (x: 1.5mm, y: 1mm),
      body,
    )
  }
}

/// Verdeckt eine Stelle im Lückenblatt.
///
/// Mit `answers: true` (Vorgabe von `summify`) steht der Inhalt ganz normal da.
/// Mit `answers: false` bleibt der Platz gleich groß, der Inhalt ist nicht
/// mehr im Dokument zu finden und eine Linie zeigt, wo er hingehört. Eine kurze
/// Stelle mitten im Satz bekommt eine Linie in ihrer Breite; mit `block: true`
/// wird ein ganzer Absatz zu einer linierten Fläche gleicher Höhe. Bilder
/// bleiben stehen; sie blendet nur `visible: false` der Zelle aus.
///
/// ```typ
/// Die Länge ist #blank[$abs(arrow(v))$].
///
/// #blank(block: true)[Ein Vektor beschreibt eine Verschiebung im Raum.]
/// ```
///
/// - body (content, str): die Antwort
/// - block (bool): ganzen Absatz verdecken: linierte Fläche statt einer Linie
/// - width (length, auto): feste Breite der Lücke; `auto` nimmt die Breite der Antwort
/// - stroke (stroke, length, color, auto, none): Linie der Lücke; `auto` setzt eine dünne graue Linie, `none` lässt nur den Platz frei (für Tabellen, deren Zeilen schon Linien haben)
/// - ..deprecated (arguments): fängt alte und unbekannte Namen ab, nimmt nichts an
/// -> content
#let blank(body, block: false, width: auto, stroke: auto, ..deprecated) = {
  check-positional("mm-spickzettel", "blank", deprecated,
    hint: "nur die Antwort steht ohne Namen – `blank[…]` schreiben")
  check-named("mm-spickzettel", "blank", deprecated, allowed: ("block", "width", "stroke"))
  check-type("mm-spickzettel", "blank", "body", body, (content, str), example: "[Antwort]")
  check-type("mm-spickzettel", "blank", "block", block, bool)
  check-type("mm-spickzettel", "blank", "width", width, (length, auto), example: "2cm")
  check-nonnegative("blank", "width", width, example: "2cm")
  check-type("mm-spickzettel", "blank", "stroke", stroke,
    (std.stroke, length, color, auto, none), example: "0.5pt + gray")

  context {
    let rule = if stroke == auto { 0.5pt + luma(110) } else { stroke }
    if answers-state.get() {
      body
    } else if stroke == none {
      // Nur Platz freihalten, etwa in einer Tabelle mit eigenen Zeilenlinien
      if block { std.block(hide(body)) } else {
        box(width: if width == auto { measure(body).width } else { width }, height: measure(body).height, hide(body))
      }
    } else if block {
      // Zeilenabstand messen und eine Fläche mit Linien im selben Takt füllen
      let one = measure(std.block(width: 100pt, [A])).height
      let two = measure(std.block(width: 100pt, [A#linebreak()A])).height
      let ruled = tiling(
        size: (20pt, two - one),
        place(top + left, line(start: (0pt, one - 0.2em), end: (20pt, one - 0.2em), stroke: rule)),
      )
      std.block(fill: ruled, hide(body))
    } else {
      let size = measure(body)
      let target = if width == auto { size.width } else { width }
      box(width: target, height: size.height, stroke: (bottom: rule), outset: (bottom: 0.2em), hide(body))
    }
  }
}
