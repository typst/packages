// Interne Helfer von mm-spickzettel. Keine zugesicherte Schnittstelle:
// Namen und Gestalt dürfen sich in jeder Version ändern.
#import "internal/check.typ": fail, check-named, check-type, check-value, fold-name, show-value
#import "themes.typ": themes
#import "mono.typ": keep-gray

/// Sichtbarkeit der Zelleninhalte (`false` = Lernmodus).
#let visible-state = state("schule/summify/visible@1", true)

/// Zeigt `blank`-Stellen (`true`) oder verdeckt sie (`false`).
#let answers-state = state("schule/summify/answers@1", true)

/// Akzentfarbe der Themenbox, in der gerade gesetzt wird (`auto` = keine).
#let accent-state = state("schule/summify/accent@1", auto)

/// Füllt eine Zelle gerade die Höhe ihres Platzes? (`true` nur direkt in einer
/// Zeile oder Spalte einer Anordnung mit bestimmter Höhe.)
#let fill-state = state("schule/summify/fill@1", false)

/// Überschüssigen Platz zwischen den Blöcken verteilen: `false`, `true` oder
/// die Obergrenze des Abstands als Länge.
#let spread-state = state("schule/summify/spread@1", false)

/// Überlaufende Themenboxen rot umranden (`true`).
#let overflow-state = state("schule/summify/overflow@1", false)

/// Steht direkt darüber eine fertige Zelle (`true`), oder ist der obere Rand
/// schon durch Box, Überschrift oder Trennlinie gesetzt (`false`)? Danach setzen
/// die freien Trennlinien (`dividers: "inset"`, `"hand"`) auch zwischen lose
/// gestapelte Zellen eine Linie.
#let seam-state = state("schule/summify/seam@1", false)

/// Zählt die Themenboxen mit Titel: für `colors.palette` und `style.numbering`.
#let topic-counter = counter("schule/summify/topic@1")

/// Zählt die Überschriften in der laufenden Themenbox (`style.numbering`).
#let section-counter = counter("schule/summify/section@1")

/// Das aktive Thema.
#let theme-state = state("schule/summify/theme@1", themes.classic)

// Typst setzt ein Dokument in höchstens fünf Durchläufen. Neuer Inhalt, den erst
// ein Durchlauf hervorbringt, kennt darin noch keinen Stand der Zustände und läse
// bei mehreren Themen in einem Dokument ein falsches. Blatt und Themenbox geben Thema
// und Akzent deshalb zusätzlich als Stil an ihren Inhalt weiter: an der Trennlinie der
// Fußnoten, die in einer Box ohne Wirkung ist. `scope-state` zeigt, ob die
// Zustände an dieser Stelle schon stimmen; dann gelten sie.
#let scope-state = state("schule/summify/scope@1", none)
#let scope-key = "mm-spickzettel/scope"

/// Angaben der umgebenden Themenbox (oder des Blatts) oder `none`: `id`, `theme`, `accent` und
/// `number` (ihre Nummer oder `none`; nur mit ihr bekommen auch die Überschriften
/// eine). Nur in einem `context` aufrufen, ebenso `current-theme` und
/// `current-accent`.
#let scope-here() = {
  let carrier = footnote.entry.separator
  if carrier.func() == metadata and type(carrier.value) == dictionary and scope-key in carrier.value {
    carrier.value.at(scope-key)
  }
}

/// Setzt den Inhalt einer Themenbox oder des Blatts mit diesen Angaben.
#let scoped(id, theme, accent, number, body) = {
  let outer = scope-here()
  set footnote.entry(separator: metadata(((scope-key): (id: id, theme: theme, accent: accent, number: number))))
  scope-state.update(id)
  body
  scope-state.update(if outer == none { none } else { outer.id })
}

/// Das aktive Thema an dieser Stelle.
#let current-theme() = {
  let scope = scope-here()
  if scope == none or scope-state.get() == scope.id { theme-state.get() } else { scope.theme }
}

/// Die Akzentfarbe der Themenbox an dieser Stelle (`auto` = keine).
#let current-accent() = {
  let scope = scope-here()
  if scope == none or scope-state.get() == scope.id { accent-state.get() } else { scope.accent }
}

/// Alte Schlüssel des Thema-Dictionary, je Gruppe: alt → neu.
#let theme-key-renames = (
  spacing: (content: "cell"),
  sizes: (
    title: (text: "font-size"),
    header: (text: "font-size"),
  ),
  typography: ("base-size": "font-size"),
)

/// Legt ein Dictionary rekursiv über ein anderes.
///
/// - base (dictionary): Ausgangswerte
/// - overrides (dictionary): Werte, die Vorrang haben
/// -> dictionary
#let merge(base, overrides) = {
  let result = base
  for (key, value) in overrides {
    if key in base and type(base.at(key)) == dictionary and type(value) == dictionary {
      result.insert(key, merge(base.at(key), value))
    } else {
      result.insert(key, value)
    }
  }
  result
}

/// Ist ein Maß negativ? Gilt für Längen, Anteile, Bruchteile und Zahlen.
///
/// - value (any): beliebiger Wert
/// -> bool
#let is-negative(value) = {
  let t = type(value)
  if t == length { value.abs < 0pt or value.em < 0 }
  else if t == ratio { value < 0% }
  else if t == relative { value.length.abs < 0pt or value.length.em < 0 or value.ratio < 0% }
  else if t == fraction { value < 0fr }
  else if t in (int, float) { value < 0 }
  else { false }
}

/// Bricht ab, wenn ein Maß negativ ist.
///
/// - function (str): Name der aufrufenden Funktion für die Meldung
/// - name (str): Name des Parameters
/// - value (any): der übergebene Wert; Dictionaries werden Wert für Wert geprüft
/// - example (str, none): Beispiel für die Abhilfe
/// -> none
#let check-nonnegative(function, name, value, example: none) = {
  if type(value) == dictionary {
    for (key, entry) in value {
      check-nonnegative(function, name + "." + key, entry, example: example)
    }
  } else if is-negative(value) {
    fail("mm-spickzettel", function,
      "`" + name + ": " + show-value(value) + "` darf nicht negativ sein"
        + if example != none { " – zum Beispiel `" + example + "`" } else { "" })
  }
}

/// Erwartete Werte der Thema-Schlüssel, je Weg.
#let theme-value-kinds = (
  "colors.primary": "color", "colors.on-primary": "color", "colors.surface": "color",
  "colors.on-surface": "color", "colors.border": "color", "colors.palette": "colors",
  "colors.grid": "color", "colors.shadow": "color",
  "spacing.page.x": "length", "spacing.page.y": "length", "spacing.page.top": "length",
  "spacing.topic": "length", "spacing.section": "length", "spacing.cell": "length",
  "sizes.headline": "size",
  "sizes.title.height": "length", "sizes.title.font-size": "size",
  "sizes.header.height": "length", "sizes.header.font-size": "size",
  "sizes.border": "length", "sizes.divider": "length-auto", "sizes.radius": "length",
  "typography.font": "font", "typography.math-font": "font",
  "typography.title-font": "font-auto", "typography.header-font": "font-auto",
  "typography.font-size": "size", "typography.leading": "length",
  "typography.spacing": "length", "typography.math-air": "length", "typography.tracking-limit": "length",
  "typography.weights.title": "weight", "typography.weights.header": "weight",
  // Aufbau: eine Auswahl aus festen Werten
  "style.title": ("center", "headline", "double", "hand"),
  "style.tab": ("tab", "badge", "band", "tape"),
  "style.header": ("bar", "label", "chip", "highlighter"),
  "style.dividers": ("line", "inset", "hand", "none"),
  "style.box": ("outline", "cards", "closed", "note"),
  "style.numbering": ("none", "decimal"),
  "style.paper": ("plain", "grid"),
)

/// Schlüssel, die ein Thema weglassen darf, je Gruppe; es gelten dann die Werte
/// von `"classic"`. `style` darf auch ganz fehlen.
#let optional-theme-keys = (
  colors: ("palette", "grid", "shadow"),
  sizes: ("headline", "divider"),
  typography: ("title-font", "header-font", "math-air", "tracking-limit"),
  style: themes.classic.style.keys(),
)

/// Ergänzt ein Thema um die Werte von `"classic"`, wo es Schlüssel aus
/// `optional-theme-keys` nicht nennt.
///
/// - theme (dictionary): ein geprüftes Thema
/// -> dictionary
#let with-defaults(theme) = {
  let defaults = (:)
  for (group, keys) in optional-theme-keys {
    defaults.insert(group, themes.classic.at(group).pairs().filter(((key, _)) => key in keys).to-dict())
  }
  merge(defaults, theme)
}

/// Schrift der Titel von Blatt und Themenbox.
///
/// - theme (dictionary): das Thema
/// -> str, array, dictionary
#let title-font-of(theme) = {
  let font = theme.typography.title-font
  if font == auto { theme.typography.font } else { font }
}

/// Schrift der Zellüberschriften.
///
/// - theme (dictionary): das Thema
/// -> str, array, dictionary
#let header-font-of(theme) = {
  let font = theme.typography.header-font
  if font == auto { theme.typography.font } else { font }
}

/// Prüft Typ und Wertebereich der Werte eines Thema-Dictionary (auch
/// verschachtelt); die Schlüssel prüft `check-theme-keys`.
///
/// - function (str): Name der aufrufenden Funktion für die Meldung
/// - prefix (str): Vorsatz für den Namen in der Meldung, zum Beispiel `"theme-overrides."`
/// - value (dictionary): das Thema oder Teile davon
/// - path (str): Weg bis hierher
/// -> none
#let check-theme-values(function, prefix, value, path: "") = {
  for (key, entry) in value {
    let here = path + key
    if type(entry) == dictionary and here not in theme-value-kinds {
      check-theme-values(function, prefix, entry, path: here + ".")
      continue
    }
    let kind = theme-value-kinds.at(here, default: none)
    let name = prefix + here
    if type(kind) == array {
      check-value("mm-spickzettel", function, name, entry, kind)
    } else if kind == "color" {
      check-type("mm-spickzettel", function, name, entry, (color, gradient, tiling), example: "blue")
    } else if kind == "colors" {
      check-type("mm-spickzettel", function, name, entry, array, example: "(blue, red)")
      for (i, item) in entry.enumerate() {
        check-type("mm-spickzettel", function, name + "[" + str(i) + "]", item, color, example: "blue")
      }
    } else if kind in ("length", "length-auto") {
      check-type("mm-spickzettel", function, name, entry,
        (length,) + if kind == "length-auto" { (auto,) }, example: "2mm")
      check-nonnegative(function, name, entry, example: "2mm")
    } else if kind == "size" {
      check-type("mm-spickzettel", function, name, entry, length, example: "10pt")
      if is-negative(entry) or entry == 0pt {
        fail("mm-spickzettel", function,
          "`" + name + ": " + show-value(entry) + "` muss größer als null sein – zum Beispiel `10pt`")
      }
    } else if kind in ("font", "font-auto") {
      check-type("mm-spickzettel", function, name, entry,
        (str, array, dictionary) + if kind == "font-auto" { (auto,) }, example: "\"Fira Sans\"")
    } else if kind == "weight" {
      check-type("mm-spickzettel", function, name, entry, (str, int), example: "\"bold\"")
    }
  }
}

/// Prüft die Schlüssel eines Thema-Dictionary (auch verschachtelt) gegen die
/// Gestalt des Themas `"classic"`.
///
/// - function (str): Name der aufrufenden Funktion für die Meldung
/// - name (str): Name des geprüften Parameters oder Schlüssels
/// - value (dictionary): das zu prüfende Dictionary
/// - shape (dictionary): Vorbild mit allen erlaubten Schlüsseln
/// - renames (dictionary): alte Schlüssel dieser Ebene und der Ebenen darunter
/// - complete (bool): alle Schlüssel des Vorbilds müssen vorhanden sein
/// - path (str): Weg von der obersten Ebene bis hierher, zum Beispiel `"sizes.title."`
/// - parameter (str, none, auto): Parameter, in dem das Dictionary steht; `none` nennt ihn nicht, `auto` nimmt `name`
/// -> none
#let check-theme-keys(
  function,
  name,
  value,
  shape,
  renames: theme-key-renames,
  complete: false,
  path: "",
  parameter: auto,
  values: true,
) = {
  check-type("mm-spickzettel", function, name, value, dictionary)
  // Auf der obersten Ebene ist `name` der Parameter; die Funktion
  // `set-theme-overrides` nimmt die Gruppen selbst als Parameter.
  let parameter = if parameter != auto { parameter } else if name == function { none } else { name }
  // Alte Schlüssel mit ihrem ganzen Weg melden: `content` allein läse sich
  // wie eine Aussage über die Funktion `content`.
  let old-keys = renames.pairs().filter(p => type(p.last()) == str).to-dict()
  for key in value.keys() {
    let old = old-keys.keys().find(k => fold-name(k) == fold-name(key))
    if old != none {
      fail("mm-spickzettel", function,
        "Schlüssel `" + path + key + "`"
          + if parameter != none { " in `" + parameter + "`" } else { "" }
          + " heißt jetzt `" + path + old-keys.at(old) + "`")
    }
  }
  check-named("mm-spickzettel", function, value,
    renamed: old-keys,
    allowed: shape.keys(),
    what: "Schlüssel")
  for (key, expected) in shape {
    if key not in value {
      let optional = if path == "" { key == "style" } else {
        key in optional-theme-keys.at(path.trim("."), default: ())
      }
      if complete and not optional {
        fail("mm-spickzettel", function,
          "im Thema fehlt der Schlüssel `" + key + "` in `" + name
            + "` – ein vollständiges Thema angeben oder einzelne Werte über `theme-overrides` ändern")
      }
    } else if type(expected) == dictionary {
      let below = renames.at(key, default: (:))
      check-theme-keys(function, key, value.at(key), expected,
        renames: if type(below) == dictionary { below } else { (:) },
        complete: complete,
        path: path + key + ".",
        parameter: parameter,
        values: false)
    }
  }
  if values and path == "" {
    check-theme-values(function, if parameter != none { parameter + "." } else { "" }, value)
  }
}

/// Liefert die State-Aktualisierung, die Überschreibungen über das aktive
/// Thema legt.
///
/// - function (str): Name der aufrufenden Funktion für die Meldung
/// - name (str): Name des Parameters für die Meldung
/// - overrides (dictionary): Teil-Dictionary eines Themas
/// -> content
#let apply-theme-overrides(function, name, overrides) = {
  check-theme-keys(function, name, overrides, themes.classic)
  theme-state.update(current => keep-gray(current, merge(current, overrides)))
}
