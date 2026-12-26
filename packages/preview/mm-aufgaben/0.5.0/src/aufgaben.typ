// Öffentliche Funktionen von @preview/mm-aufgaben. States, Counter, Options-Schema,
// Theme-Vertrag und alle Helfer stehen in internal.typ.
#import "internal/check.typ": check-named, check-not-empty, check-positional, check-type, check-value, fail
#import "internal.typ": (
  check-options, expectation-rows, fits-in-margin, final-records, fixed-flex-area, in-solution-state, in-subtask-state, in-task-state,
  after-task-state, has-theme, inline-title, is-flex-area, is-known-location, exceeds-page, is-outside-task, keep-together, material-count-before-state,
  material-figure-kind, material-number-state, material-task-number-state, merge-options, method-symbol, option-names,
  options-state, pending-label, points-display, points-text, print-state, records-state, reset-label, right-text-edge,
  shown-task-count-state, solution-callout, solution-output-label, split-if-tall, subtask-figure-kind,
  subtask-number-text, counting-symbol-count, task-counter, task-figure-kind, task-index-state, task-materials,
  task-points, task-solution, task-solution-inline, theme-hook, theme-state, unchanged, unseen,
)

// Erstes Positionsargument des Sinks mit einem der Typen, sonst `none`.
// Für Meldungen, die sagen, wie der Wert benannt geschrieben wird.
#let stray-positional(unknown, ..types) = unknown.pos().find(value => type(value) in types.pos())

/// Ändert Optionen des Pakets ab dieser Stelle im Dokument.
///
/// Jede Option ist ein benannter Parameter. Was nicht angegeben wird, bleibt,
/// wie es ist; `none` schaltet eine Auswahl ab, `points-format: auto` stellt
/// die Paketvorlage wieder her. Namen, Typen und Werte werden geprüft, ein
/// Tippfehler bricht mit einem Vorschlag ab.
///
/// Geprüft wird jeder Aufruf für sich. `solutions-pagebreak: "per-task"`
/// zusammen mit einem anderen `solutions` als `"at-end"` bricht deshalb nur
/// ab, wenn beide im selben Aufruf stehen; steht `solutions-pagebreak`
/// allein, bleibt es ohne `solutions: "at-end"` wirkungslos.
///
/// ```typ
/// #set-options(solutions: "in-place")
/// #set-options(points: "all", workspaces: false)
/// ```
///
/// - solutions (str, none): Lösungen: `none` (nicht zeigen), `"in-place"` (direkt nach jeder Teilaufgabe),
///   `"after-task"` (gesammelt nach jeder Aufgabe), `"at-end"` (gesammelt, Ausgabe mit `show-solutions()`),
///   `"only"` (nur Lösungen, der Aufgabentext entfällt). Start: `none`
/// - solutions-pagebreak (str, none): Umbruch bei `solutions: "at-end"`: `none`, `"before"` (Seitenumbruch vor
///   dem Lösungsblock), `"per-task"` (jede Aufgabe auf eigener Seite). Start: `none`
/// - materials (str, none): Material: `none` (nicht zeigen), `"after-task"` (nach der Aufgabe, zu der es
///   gehört), `"at-end"` (gesammelt, Ausgabe mit `show-materials()`). Start: `"after-task"`
/// - materials-pagebreak (str, none): `"before"`: Material steht auf eigener Seite (bei `"at-end"`:
///   Seitenumbruch vor dem Block); `none`: kein Umbruch. Start: `"before"`
/// - points (str, none): Punkteanzeige: `none`, `"tasks"` (an Aufgaben), `"subtasks"` (an Teilaufgaben),
///   `"all"` (an beiden). Start: `none`
/// - points-total (bool): `false`: keine Summe an Aufgaben mit Teilaufgaben; Aufgaben ohne Teilaufgaben
///   zeigen ihre Punkte weiter. Start: `true`
/// - points-position (str): Punkte der Teilaufgaben am Zeilenende (`"end"`) oder am Seitenrand (`"margin"`).
///   Start: `"end"`
/// - points-format (auto, function, dictionary): Vorlage der Punkteanzeige: eine Funktion `points => content`
///   für beide Ziele oder `(task: f, subtask: g)`; ein Dictionary ändert nur die genannten Ziele.
///   `auto` ist die Paketvorlage („*3 BE*“ und „*[3 BE]*“)
/// - workspaces (bool): Arbeitsflächen (`workspace:`) setzen. Start: `true`
/// - shortcodes (str, none): Kurzschreibweise für Aufgaben und Teilaufgaben in `arbeitsblatt`: `none`,
///   `"tasks"`, `"subtasks"`, `"all"`. Dieses Paket speichert die Option nur. Start: `"subtasks"`
/// - subtask-numbering (str): Typst-Muster für Teilaufgaben. Ein Zählzeichen bekommt die Teilnummer
///   (`"a)"` ergibt „b)“), zwei bekommen Aufgabe und Teil (`"1.1"` ergibt „3.2“).
///   Start: `"a)"`
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let set-options(
  solutions: unchanged,
  solutions-pagebreak: unchanged,
  materials: unchanged,
  materials-pagebreak: unchanged,
  points: unchanged,
  points-total: unchanged,
  points-position: unchanged,
  points-format: unchanged,
  workspaces: unchanged,
  shortcodes: unchanged,
  subtask-numbering: unchanged,
  ..unknown,
) = {
  if stray-positional(unknown, dictionary) != none {
    fail(
      "mm-aufgaben",
      "set-options",
      "Dictionary als Argument – Schlüssel benannt schreiben (`set-options(solutions: \"in-place\")`) oder ein Dictionary mit `..` entpacken",
    )
  }
  check-positional("mm-aufgaben", "set-options", unknown)
  let changes = (
    solutions: solutions,
    solutions-pagebreak: solutions-pagebreak,
    materials: materials,
    materials-pagebreak: materials-pagebreak,
    points: points,
    points-total: points-total,
    points-position: points-position,
    points-format: points-format,
    workspaces: workspaces,
    shortcodes: shortcodes,
    subtask-numbering: subtask-numbering,
  )
  check-named(
    "mm-aufgaben",
    "set-options",
    unknown,
    allowed: option-names,
  )
  check-options("mm-aufgaben", "set-options", changes, renamed: false)
  options-state.update(current => merge-options(current, changes))
}

/// Setzt alle Zähler und Zustände der Aufgaben zurück.
///
/// Nötig für den Bündel-Export (Typst 0.15): Dort sind States und Counter
/// global über alle Dokumente des Bündels. Damit jede Variante wieder bei
/// Aufgabe 1 beginnt und sich Aufgaben, Lösungen und Erwartungen nicht über
/// die Varianten hinweg ansammeln, steht der Aufruf am Anfang jedes
/// Varianten-Dokuments. Mehrere Klassenarbeiten in einer Datei trennt er in
/// Blöcke mit eigenen Punkten. Optionen, Theme und Druckmodus bleiben.
///
/// Setzt auch die Zähler der Bild- und Tabellen-Abbildungen (`figure` mit
/// `kind: image` und `kind: table`) auf 0.
///
/// ```typ
/// #reset-tasks()
/// ```
///
/// -> content
#let reset-tasks() = {
  // Marke VOR dem Zurücksetzen: Der Zustand an dieser Stelle ist der Endstand
  // des vorherigen Blocks (siehe `internal.final-records`).
  [#metadata("reset") #reset-label]
  task-counter.update((0, 0))
  counter(figure.where(kind: task-figure-kind)).update(0)
  counter(figure.where(kind: subtask-figure-kind)).update(0)
  counter(figure.where(kind: material-figure-kind)).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  records-state.update(())
  task-index-state.update(-1)
  material-task-number-state.update(0)
  material-number-state.update(0)
  in-solution-state.update(false)
  shown-task-count-state.update(0)
  in-task-state.update(false)
  after-task-state.update(false)
  in-subtask-state.update(false)
  material-count-before-state.update(0)
}

/// Sind Lösungen eingeschaltet (`solutions` ist nicht `none`)?
///
/// Braucht `context`.
///
/// ```typ
/// #context if has-solutions() [Fassung mit Lösungen]
/// ```
///
/// -> bool
#let has-solutions() = options-state.get().solutions != none

/// Wird die Druckfassung gesetzt?
///
/// Den Druckmodus setzt die Vorlage (`arbeitsblatt(print: true)`); ohne
/// Vorlage ist er `false`. Braucht `context`.
///
/// ```typ
/// #context if is-print() [Druckfassung] else [Bildschirmfassung]
/// ```
///
/// -> bool
#let is-print() = print-state.get()

// Rumpf von `show-solutions` ohne eigenen `context` (braucht `context`).
// `aufgabe` und `teilaufgabe` rufen ihn aus dem `context` heraus auf, in dem
// sie die Option `solutions` schon gelesen haben. Mit `select: "current"`
// reicht er Optionen und Theme an den Lösungskasten weiter. So liegen zwischen
// der Option und dem fertigen Kasten nicht vier ineinander entstehende
// `context`-Ebenen, sondern eine: Typst gibt einem Dokument fünf Durchläufe,
// und jede solche Ebene verbraucht einen.
// Mit "all" liest jeder Kasten weiter selbst: Ein `set-options` im Rumpf einer
// Lösung gilt dann wie bisher für die folgenden Kästen. Sein `context` hält
// aber nur den Index der Aufgabe und die Stelle dieses Aufrufs fest und holt
// den Datensatz von dort (`records-state.at(…)`, derselbe Wert wie hier). Mit
// dem Datensatz selbst im `context` bekäme der Kasten in jedem Durchlauf, in
// dem sich die Datensätze noch ändern, eine neue Stelle im Dokument, läse die
// Optionen dort einen Durchlauf zu spät und verbrauchte so einen der fünf
// („value of state options did not converge").
#let solutions-here(select, subtask-number, inline) = {
  let records = records-state.get()
  // ohne umgebende aufgabe(): nichts
  if select == "current" { records = if records.len() > 0 { (records.last(),) } else { () } }
  let options = options-state.get()
  let at-end = options.solutions == "at-end"
  let call-site = here()
  let solution-box(index, record) = if select == "current" {
    task-solution(record, subtask-number: subtask-number, options: options, theme: theme-state.get())
  } else {
    context {
      let records = records-state.at(call-site)
      if index < records.len() {
        task-solution(
          records.at(index),
          subtask-number: subtask-number,
          options: options-state.get(),
          theme: theme-state.get(),
        )
      }
    }
  }

  if not inline and at-end and options.solutions-pagebreak == "before" {
    pagebreak(weak: true)
  }
  for (index, record) in records.enumerate() {
    if record.solution-records.len() > 0 {
      if inline {
        task-solution-inline(record)
      } else if at-end and options.solutions-pagebreak == "per-task" {
        page(solution-box(index, record))
      } else {
        solution-box(index, record)
      }
    }
  }
}

// Alle noch nicht gezeigten Lösungen als Lösungsblatt.
#let pending-solutions() = {
  context {
    // Steht in einer Lösung ein Kasten aus arbeitsblatt, darf er die Lösungen
    // nicht noch einmal ausgeben. Ein Zustand kann das nicht verhindern: Für
    // eben erst entstandene Stellen kennt ihn Typst noch nicht.
    show pending-label: none
    let records = records-state.get()
    for index in range(shown-task-count-state.get(), records.len()) {
      task-solution-inline(records.at(index))
    }
  }
  context shown-task-count-state.update(records-state.get().len())
}

// Lösungsblatt (`solutions: "only"`): Die Lösungen einer Aufgabe erscheinen
// beim Beginn der nächsten. Nach der letzten Aufgabe des Blocks kommt keine
// mehr; dann erscheinen sie hier, sobald die letzte Lösung erfasst ist. Folgt
// noch ein `show-solutions()` (im Dokument oder aus der Vorlage), gibt dieses
// sie aus.
#let last-solutions() = context {
  if options-state.get().solutions != "only" { return }
  let records = records-state.get()
  if records.len() == 0 or records.last().solution-records.len() == 0 { return }
  let end = final-records()
  if end.len() != records.len() or end.last().solution-records.len() != records.last().solution-records.len() { return }
  let output = selector(solution-output-label).after(here())
  let following = query(selector(reset-label).after(here()))
  if following.len() > 0 { output = output.before(following.first().location()) }
  if query(output).len() == 0 { pending-solutions() }
}

/// Gibt Lösungen aus, die mit `loesung` erfasst wurden.
///
/// Die Vorlagen rufen die Funktion selbst auf; im Dokument braucht man sie
/// nur, wenn Lösungen an einer bestimmten Stelle stehen sollen.
///
/// Mit `solutions: "only"` erscheinen die Lösungen von selbst; der Aufruf gibt
/// dann nur aus, was noch fehlt, und zeigt nichts doppelt.
///
/// `select: "pending"` gibt alle Aufgaben aus, deren Lösungen dieser Aufruf
/// noch nicht gezeigt hat, immer in der Form des Lösungsblatts (wie
/// `inline: true`) und unabhängig von der Option `solutions`. Jede Aufgabe
/// erscheint so höchstens einmal.
///
/// ```typ
/// #show-solutions()
/// #show-solutions(select: "current", subtask-number: 2)
/// #show-solutions(select: "pending")
/// ```
///
/// - select (str): `"all"` (alle Aufgaben), `"current"` (nur die zuletzt begonnene Aufgabe),
///   `"pending"` (alle noch nicht gezeigten, als Lösungsblatt)
/// - subtask-number (int, none): nur die Lösung dieser Teilaufgabe (0 = Lösung zur Aufgabe selbst);
///   `none` zeigt die ganze Aufgabe
/// - inline (bool): ohne Kasten, gesetzt wie eine Aufgabe (Lösungsblatt)
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let show-solutions(select: "all", subtask-number: none, inline: false, ..unknown) = {
  check-positional("mm-aufgaben", "show-solutions", unknown)
  check-named(
    "mm-aufgaben",
    "show-solutions",
    unknown,
    allowed: ("select", "subtask-number", "inline"),
  )
  check-value(
    "mm-aufgaben",
    "show-solutions",
    "select",
    select,
    ("all", "current", "pending"),
  )
  if subtask-number == false {
    fail("mm-aufgaben", "show-solutions", "`subtask-number: false` – das Aus ist `none`")
  }
  check-type("mm-aufgaben", "show-solutions", "subtask-number", subtask-number, (int, none))
  check-type("mm-aufgaben", "show-solutions", "inline", inline, bool)

  if select == "pending" {
    if subtask-number != none {
      fail(
        "mm-aufgaben",
        "show-solutions",
        "`subtask-number` wirkt nicht mit `select: \"pending\"` – eines von beiden weglassen",
      )
    }
    [#metadata(none) #solution-output-label]
    pending-solutions()
    return
  }

  if select == "all" and subtask-number == none { [#metadata(none) #solution-output-label] }
  context if select == "all" and subtask-number == none and options-state.get().solutions == "only" {
    pending-solutions()
  } else {
    solutions-here(select, subtask-number, inline)
  }
}

// Rumpf von `show-materials` ohne eigenen `context` (braucht `context`).
// `aufgabe` ruft ihn aus dem `context` heraus auf, in dem sie die Option
// `materials` schon gelesen hat: So entsteht das Material nach der Aufgabe
// eine `context`-Ebene früher, und Material, das selbst mehrere Durchläufe
// braucht (Tabellen und Zeichnungen fremder Pakete), bleibt innerhalb der
// fünf Durchläufe von Typst.
#let materials-here(select) = {
  let records = records-state.get()
  // ohne umgebende aufgabe(): nichts
  if select == "current" { records = if records.len() > 0 { (records.last(),) } else { () } }
  let options = options-state.get()
  let own-page = options.materials-pagebreak == "before"
  if options.materials == "at-end" and own-page {
    pagebreak(weak: true)
  }
  for record in records {
    if record.material-records.len() > 0 {
      if options.materials == "after-task" and own-page {
        page(task-materials(record))
      } else {
        task-materials(record)
      }
    }
  }
}

/// Gibt Materialien aus, die mit `material` erfasst wurden.
///
/// Mit `materials: "after-task"` geschieht das von selbst nach jeder Aufgabe.
///
/// ```typ
/// #show-materials()
/// #show-materials(select: "current")
/// ```
///
/// - select (str): `"all"` (alle Aufgaben) oder `"current"` (nur die zuletzt begonnene Aufgabe)
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let show-materials(select: "all", ..unknown) = {
  check-positional("mm-aufgaben", "show-materials", unknown)
  check-named(
    "mm-aufgaben",
    "show-materials",
    unknown,
    allowed: ("select",),
  )
  check-value(
    "mm-aufgaben",
    "show-materials",
    "select",
    select,
    ("all", "current"),
  )
  context materials-here(select)
}

/// Summe der Punkte einer Aufgabe oder Teilaufgabe.
///
/// Gezählt werden die Punkte der mit `erwartung` erfassten Erwartungen, und
/// zwar am Ende des laufenden Blocks: Der Wert stimmt schon im Aufgabenkopf.
/// Braucht `context`.
///
/// ```typ
/// #context [Aufgabe 1 hat #get-points(1) Punkte.]
/// #context [Teilaufgabe 2 a) hat #get-points(2, subtask-number: 1) Punkte.]
/// ```
///
/// - task-number (int): Nummer der Aufgabe, ab 1; steht als einziges Argument ohne Namen
/// - subtask-number (int, none): nur diese Teilaufgabe (ab 1; 0 = Punkte direkt an der Aufgabe);
///   `none` ist die Summe der ganzen Aufgabe
/// - index (int, none): Stelle der Aufgabe im Dokument, ab 0; hat Vorrang vor `task-number`
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> int, float
#let get-points(task-number, subtask-number: none, index: none, ..unknown) = {
  check-positional("mm-aufgaben", "get-points", unknown, hint: "nur die Aufgabennummer steht ohne Namen")
  check-named(
    "mm-aufgaben",
    "get-points",
    unknown,
    allowed: ("subtask-number", "index"),
  )
  check-type("mm-aufgaben", "get-points", "task-number", task-number, int, example: "1")
  check-type("mm-aufgaben", "get-points", "subtask-number", subtask-number, (int, none))
  check-type("mm-aufgaben", "get-points", "index", index, (int, none))
  if index != none { return task-points(index, subtask-number: subtask-number) }
  if task-number < 1 { return 0 }
  task-points(task-number - 1, subtask-number: subtask-number)
}

/// Setzt eine Punktzahl mit der Vorlage aus der Option `points-format`.
///
/// Kommazahlen werden auf zwei Stellen gerundet und mit Dezimalkomma
/// geschrieben. Braucht `context`.
///
/// ```typ
/// #context format-points(3)
/// #context format-points(1.5, target: "subtask")
/// ```
///
/// - points (int, float): Punktzahl
/// - target (str): Vorlage für `"task"` (Aufgabe) oder `"subtask"` (Teilaufgabe)
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let format-points(points, target: "task", ..unknown) = {
  check-positional("mm-aufgaben", "format-points", unknown, hint: "nur die Punktzahl steht ohne Namen")
  check-named(
    "mm-aufgaben",
    "format-points",
    unknown,
    allowed: ("target",),
  )
  check-type("mm-aufgaben", "format-points", "points", points, (int, float), example: "3")
  check-value(
    "mm-aufgaben",
    "format-points",
    "target",
    target,
    ("task", "subtask"),
  )
  points-display(points, target: target)
}

/// Zeigt den Erwartungshorizont als Tabelle.
///
/// Jede mit `erwartung` erfasste Erwartung steht mit Teilaufgabe und Punkten
/// in einer Zeile, am Ende die Summe.
///
/// Mit `select: "all"` entsteht ein gemeinsamer Erwartungshorizont über alle
/// Blöcke des Dokuments (zum Beispiel Teil A und Teil B als zwei
/// Klassenarbeiten in einer Datei, getrennt durch `reset-tasks()`): je Block
/// eine Zwischenüberschrift und eine Zwischensumme, am Ende die Gesamtsumme.
///
/// ```typ
/// #show-expectations()
/// #show-expectations(select: "all", blocks: ([Teil A -- ohne Hilfsmittel], [Teil B -- mit Hilfsmitteln]))
/// ```
///
/// - select (str): `"current"` (der laufende Block) oder `"all"` (alle Blöcke des Dokuments)
/// - blocks (array): Zwischenüberschriften der Blöcke für `select: "all"`; fehlende werden als „Teil A“,
///   „Teil B“ ergänzt
/// - grouped (bool): alle Erwartungen einer Teilaufgabe in einer Zeile
/// - achieved (bool): `__ / X` statt `X`, zum Eintragen der erreichten Punkte
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let show-expectations(select: "current", blocks: (), grouped: false, achieved: false, ..unknown) = {
  check-positional("mm-aufgaben", "show-expectations", unknown)
  check-named(
    "mm-aufgaben",
    "show-expectations",
    unknown,
    allowed: ("select", "blocks", "grouped", "achieved"),
  )
  check-value(
    "mm-aufgaben",
    "show-expectations",
    "select",
    select,
    ("current", "all"),
  )
  check-type("mm-aufgaben", "show-expectations", "blocks", blocks, array, example: "([Teil A], [Teil B])")
  check-type("mm-aufgaben", "show-expectations", "grouped", grouped, bool)
  check-type("mm-aufgaben", "show-expectations", "achieved", achieved, bool)
  if blocks.len() > 0 and select != "all" {
    fail(
      "mm-aufgaben",
      "show-expectations",
      "`blocks` wirkt nur mit `select: \"all\"` – `select: \"all\"` ergänzen oder `blocks` weglassen",
    )
  }
  let all-blocks = select == "all"
  context {
    let options = options-state.get()
    let rows = ()
    let total = 0
    let stroke-sum = (left: 0.5pt, right: 0.5pt, top: 1pt, bottom: 0.5pt)
    let shown(points) = if achieved { [#h(1em) / #points-text(points)] } else { [#points-text(points)] }
    let shaded = gray.lighten(70%)
    // Mit eigener Vorlage kennt das Paket die Bezeichnung nicht: neutral „Punkte“.
    let points-heading = if options.points-format == auto [BE] else [Punkte]

    if all-blocks {
      // Endstand jedes Blocks: an jeder Reset-Marke steht der Stand des
      // vorherigen Blocks, am Dokumentende der des letzten.
      let record-blocks = query(reset-label).map(mark => records-state.at(mark.location()))
      record-blocks.push(records-state.final())
      record-blocks = record-blocks.filter(records => records.any(record => record.expectation-records.len() > 0))
      for (position, records) in record-blocks.enumerate() {
        let (block-rows, block-total) = expectation-rows(records, options, grouped: grouped, achieved: achieved)
        let title = blocks.at(position, default: [Teil #numbering("A", position + 1)])
        rows.push(table.cell(colspan: 3, fill: gray.lighten(40%), stroke: stroke-sum, align: left, strong(title)))
        rows += block-rows
        rows.push(table.cell(fill: shaded, stroke: stroke-sum, strong[$Sigma$]))
        rows.push(table.cell(stroke: stroke-sum, strong[Summe #title]))
        rows.push(table.cell(fill: shaded, stroke: stroke-sum, strong(shown(block-total))))
        total += block-total
      }
    } else {
      (rows, total) = expectation-rows(final-records(), options, grouped: grouped, achieved: achieved)
    }

    // Schlusszeile mit der Summe (nur wenn es überhaupt Zeilen gibt)
    if rows.len() > 0 {
      let stroke-total = if all-blocks { (left: 0.5pt, right: 0.5pt, top: 2pt, bottom: 0.5pt) } else { stroke-sum }
      rows.push(table.cell(fill: shaded, stroke: stroke-total, strong[$Sigma$]))
      rows.push(table.cell(stroke: stroke-total, strong(if all-blocks [Gesamtsumme] else [Summe])))
      rows.push(table.cell(fill: shaded, stroke: stroke-total, strong(shown(total))))
      block[
        #block(text(size: 1.25em, weight: "bold")[Erwartungshorizont])
        #table(
          columns: (auto, 1fr, auto),
          align: (center + horizon, left + horizon, center + horizon),
          inset: 8pt,
          stroke: 0.5pt,
          table.header(strong[Nr.], strong[Inhalt], strong(points-heading)),
          ..rows,
        )
      ]
    }
  }
}

/// Zeigt die Punktetabelle: je Aufgabe und Teilaufgabe eine Spalte, darunter
/// die möglichen und die erreichten Punkte.
///
/// Passt die Tabelle nicht in die Breite, wird sie zwischen zwei Aufgaben in
/// mehrere Tabellen geteilt; die Summe steht in der letzten.
///
/// ```typ
/// #show-points-table()
/// #show-points-table(possible: "fields", compact: true)
/// ```
///
/// - possible (str, none): Zeile „mögliche Punkte“: `"shown"` (Punkte eingetragen), `"fields"` (leere Felder
///   zum Eintragen), `none` (die Zeile entfällt)
/// - compact (bool): kleinere Schrift und schmalere Zeilen
/// - subtotals (bool): zusätzliche Spalte mit der Zwischensumme je Aufgabe mit Teilaufgaben
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let show-points-table(possible: "shown", compact: false, subtotals: false, ..unknown) = {
  if unknown.pos().len() == 1 {
    fail(
      "mm-aufgaben",
      "show-points-table",
      "Zeile „mögliche Punkte“ als Positionsargument – benannt schreiben: `possible: \"shown\"`, `possible: \"fields\"` oder `possible: none`",
    )
  }
  check-positional("mm-aufgaben", "show-points-table", unknown)
  check-named(
    "mm-aufgaben",
    "show-points-table",
    unknown,
    allowed: ("possible", "compact", "subtotals"),
  )
  check-value(
    "mm-aufgaben",
    "show-points-table",
    "possible",
    possible,
    (none, "shown", "fields"),
  )
  check-type("mm-aufgaben", "show-points-table", "compact", compact, bool)
  check-type("mm-aufgaben", "show-points-table", "subtotals", subtotals, bool)
  context {
    let records = final-records()
    let options = options-state.get()

    if records.len() == 0 { return }

    let thick-stroke = 1pt // dicker Strich zwischen Spaltengruppen
    let shaded = gray.lighten(70%)
    let tint = if subtotals { shaded } else { white }

    let text-size = if compact { 0.9em } else { 1em }
    let row-height = if compact { 0.9cm } else { 1cm }

    // Beschriftungen der ersten Spalte, je (Schriftgröße, Text)
    let inset = if compact { 5pt } else { 8pt }
    let label-size = if compact { 0.65em } else { 0.9em }
    let task-label = (if compact { 0.8 * text-size } else { text-size }, "Aufgabe")
    let possible-label = (label-size, if compact { "mögl. \nPunkte" } else { "mögliche Punkte" })
    let achieved-label = (label-size, if compact { "Punkte" } else { "erreichte Punkte" })
    let shown-label((size, label)) = text(size, hyphenate: false, strong(label))
    let total = records.map(record => record.expectation-records.map(entry => entry.points).sum(default: 0)).sum()

    // Tabelle über einen Teil der Aufgaben, mit Summenspalte nur im letzten.
    let points-table(records, with-sum) = {
      let header-row-1 = (table.cell(rowspan: 2, fill: shaded, shown-label(task-label)),)
      let header-row-2 = ()
      let columns = (auto,)

      let possible-row = (
        table.cell(fill: shaded, shown-label(possible-label)),
      )
      let achieved-row = (
        table.cell(fill: shaded, shown-label(achieved-label)),
      )

      let cell-width = auto

      for record in records {
        let expectations = record.at("expectation-records", default: ())
        let task-total = expectations.fold(0, (sum, entry) => sum + entry.points)

        let by-subtask = (:)
        for entry in expectations.sorted(key: entry => entry.subtask-number) {
          let key = str(entry.subtask-number)
          if key not in by-subtask.keys() {
            by-subtask.insert(key, ())
          }
          by-subtask.at(key).push(entry)
        }

        // Echte Teilaufgaben nur, wenn es auch Erwartungen an Teilaufgaben gibt.
        let has-subtasks = record.subtask-count > 0
        if has-subtasks and by-subtask.keys().filter(key => key != "0").len() == 0 {
          has-subtasks = false
        }

        if not has-subtasks {
          // Keine Teilaufgaben: eine Spalte für die Aufgabe
          let left-stroke = thick-stroke
          header-row-1.push(table.cell(
            rowspan: 2,
            stroke: (left: left-stroke),
            fill: tint,
            inset: (x: 12pt, y: 8pt),
            text(text-size, strong[#record.task-number]),
          ))

          let own-points = if "0" in by-subtask.keys() {
            by-subtask.at("0").fold(0, (sum, entry) => sum + entry.points)
          } else {
            0
          }

          if possible == "shown" and own-points != 0 {
            possible-row.push(table.cell(stroke: (left: left-stroke), fill: tint, text(text-size, if subtotals {
              strong[#points-text(own-points)]
            } else { [#points-text(own-points)] })))
          } else if possible != none {
            possible-row.push(table.cell(stroke: (left: left-stroke), fill: tint, []))
          }
          achieved-row.push(table.cell(stroke: (left: left-stroke), fill: tint, []))
          columns.push(cell-width)
          continue
        } else {
          // Mit Teilaufgaben: Spalten für alle Teilaufgaben. Punkte direkt an
          // der Aufgabe bekommen eine eigene Spalte „–", damit die Spalten die
          // Summe ergeben.
          let own-points = if "0" in by-subtask.keys() {
            by-subtask.at("0").fold(0, (sum, entry) => sum + entry.points)
          } else { 0 }
          let own-column = own-points != 0
          let colspan = record.subtask-count + (if subtotals { 1 } else { 0 }) + (if own-column { 1 } else { 0 })
          let left-stroke = thick-stroke
          header-row-1.push(table.cell(
            stroke: (bottom: none, left: left-stroke),
            fill: tint,
            colspan: colspan,
            text(text-size, strong[#record.task-number]),
          ))

          // Zwischensumme vor den Teilaufgaben
          if subtotals {
            header-row-2.push(table.cell(stroke: (top: none, left: left-stroke), fill: shaded, text(text-size, [])))
            if possible == "shown" {
              possible-row.push(table.cell(stroke: (left: left-stroke), fill: shaded, text(
                text-size,
                strong[$#points-text(task-total)$],
              )))
            } else if possible == "fields" {
              possible-row.push(table.cell(stroke: (left: left-stroke), fill: shaded, []))
            }
            achieved-row.push(table.cell(stroke: (left: left-stroke), fill: shaded, []))
            columns.push(cell-width)
          }

          if own-column {
            let own-stroke = if subtotals { 0.5pt } else { left-stroke }
            header-row-2.push(table.cell(stroke: (left: own-stroke), text(text-size, strong[–])))
            if possible == "shown" {
              possible-row.push(table.cell(stroke: (left: own-stroke), text(text-size, [$#points-text(own-points)$])))
            } else if possible == "fields" {
              possible-row.push(table.cell(stroke: (left: own-stroke), []))
            }
            achieved-row.push(table.cell(stroke: (left: own-stroke), []))
            columns.push(cell-width)
          }

          // alle Teilaufgaben, nicht nur die mit Erwartungen
          for subtask-number in range(1, record.subtask-count + 1) {
            let key = str(subtask-number)
            let marker = subtask-number-text(record.task-number, subtask-number, pattern: options.subtask-numbering)
            let subtask-points = if key in by-subtask.keys() {
              by-subtask.at(key).fold(0, (sum, entry) => sum + entry.points)
            } else {
              0
            }

            // Dicker Strich links nur an der ersten Spalte der Aufgabe
            let subtask-stroke = if subtask-number == 1 and not subtotals and not own-column { left-stroke } else { 0.5pt }
            header-row-2.push(table.cell(stroke: (left: subtask-stroke), text(text-size, strong[#marker])))
            if possible == "shown" and subtask-points != 0 {
              possible-row.push(table.cell(stroke: (left: subtask-stroke), text(
                text-size,
                [$#points-text(subtask-points)$],
              )))
            } else if possible != none {
              possible-row.push(table.cell(stroke: (left: subtask-stroke), []))
            }
            achieved-row.push(table.cell(stroke: (left: subtask-stroke), []))
            columns.push(cell-width)
          }
        }
      }

      // Summenspalte
      if with-sum {
        header-row-1.push(table.cell(
          rowspan: 2,
          stroke: (left: thick-stroke),
          fill: shaded,
          text(text-size, strong[$Sigma$]),
        ))
        columns.push(if cell-width == auto { auto } else { 1.25 * cell-width })
        if possible == "shown" {
          possible-row.push(table.cell(stroke: (left: thick-stroke), fill: shaded, text(
            text-size,
            strong[#if total != 0 [#points-text(total)]],
          )))
        } else if possible == "fields" {
          possible-row.push(table.cell(stroke: (left: thick-stroke), fill: shaded, []))
        }
        achieved-row.push(table.cell(stroke: (left: thick-stroke), fill: shaded, []))
      }

      table(
        columns: columns,
        rows: (auto, auto, ..if possible != none { (row-height,) }, row-height),
        align: center + horizon,
        inset: inset,
        stroke: 0.5pt,
        ..header-row-1,
        ..header-row-2,
        ..if possible != none { possible-row },
        ..achieved-row,
      )
    }

    layout(size => {
      // Nötige Breite: Nur die erste Spalte darf umbrechen, bis auf ihr
      // längstes Wort. Bei schmaleren Tabellen überdruckten sich die Spalten.
      let labels = (task-label, achieved-label, ..if possible != none { (possible-label,) })
      let natural = calc.max(..labels.map(label => measure(shown-label(label)).width))
      let narrow = calc.max(..labels.map(((size, label)) => {
        calc.max(..label.split().map(word => measure(shown-label((size, word))).width))
      }))
      // Das Wort darf dabei den größten Teil seines Innenabstands aufbrauchen.
      let slack = natural - narrow + 1.5 * inset
      let needed(records, with-sum) = measure(points-table(records, with-sum)).width - slack
      if needed(records, true) <= size.width { return points-table(records, true) }

      // Zu breit: mehrere Tabellen untereinander, getrennt zwischen Aufgaben.
      let parts = ((),)
      for (index, record) in records.enumerate() {
        let grown = (..parts.last(), record)
        if parts.last().len() > 0 and needed(grown, index == records.len() - 1) > size.width {
          parts.push((record,))
        } else {
          parts.last() = grown
        }
      }
      for (index, part) in parts.enumerate() {
        let shown = points-table(part, index == parts.len() - 1)
        // Eine einzelne Aufgabe mit sehr vielen Teilaufgaben: verkleinern
        let width = measure(shown).width
        if needed(part, index == parts.len() - 1) > size.width {
          shown = scale(size.width / width * 100%, reflow: true, shown)
        }
        block(breakable: false, shown)
      }
    })
  }
}


/// Erfasst ein Material und ordnet es der zuletzt begonnenen Aufgabe zu.
///
/// Steht das Material im Rumpf der Aufgabe, erscheint es nach ihr; steht es
/// dahinter, erscheint es an Ort und Stelle.
///
/// Wo das Material erscheint, bestimmen die Optionen `materials` und
/// `materials-pagebreak`. Dieses Paket setzt das Material als Abbildung
/// (`figure(kind: "material")`) ohne eigene Bezeichnung; die Bezeichnung
/// „M1-A“ und die Verweise darauf ergänzt die Vorlage `arbeitsblatt`.
///
/// ```typ
/// #aufgabe(title: [Textanalyse])[Analysiere den Text.]
/// #material(caption: [Auszug aus „Faust I“])[Habe nun, ach! Philosophie …]
/// ```
///
/// - caption (content, str, none): Beschriftung des Materials
/// - label (label, str, none): Marke für Verweise mit `@`
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// - body (content): Inhalt des Materials
/// -> content
#let material(caption: none, label: none, ..unknown, body) = {
  check-positional("mm-aufgaben", "material", unknown, hint: "nur der Inhalt steht ohne Namen")
  check-named("mm-aufgaben", "material", unknown, allowed: ("caption", "label"))
  check-not-empty("mm-aufgaben", "material", "caption", caption, "keine Beschriftung")
  check-type("mm-aufgaben", "material", "caption", caption, (content, str, none))
  check-type("mm-aufgaben", "material", "label", label, (std.label, str, none), example: "<quelle>")
  let entry = [
    // Bricht nur um, wenn es höher ist als die Seite; `sticky` hält Inhalt
    // und Beschriftung zusammen.
    #show figure.where(kind: material-figure-kind): set block(breakable: true)
    #figure(
      context {
        // Überlanges Material beginnt direkt unter seiner Überschrift; mit
        // `sticky` spränge es erst auf die nächste Seite.
        set block(sticky: not exceeds-page(body))
        align(left, split-if-tall({
          set block(sticky: false)
          body
        }))
      },
      caption: caption,
      kind: material-figure-kind,
      supplement: none,
      placement: none,
    ) #if label != none { if type(label) == std.label { label } else { std.label(label) } }
    #v(-0.5em)
    #line(length: 100%, stroke: 0.5pt)
  ]
  context {
    // Hinter der Aufgabe ist deren Material schon ausgegeben: hier zeigen.
    let options = options-state.get()
    let records = records-state.get()
    if options.materials != none and options.solutions != "only" and is-known-location() {
      if records.len() == 0 {
        entry
      } else if options.materials == "after-task" and is-outside-task() and not in-subtask-state.get() {
        let record = records.last()
        let shown = task-materials(
          (..record, material-records: ((body: entry),)),
          first-index: record.material-records.len(),
        )
        if options.materials-pagebreak == "before" { page(shown) } else { shown }
      }
    }
    records-state.update(records => {
      if records.len() > 0 {
        records.at(-1).material-records.push((body: entry))
      }
      records
    })
  }
}

/// Setzt eine nummerierte Aufgabe.
///
/// Die Aufgabe bekommt eine fortlaufende Nummer. Lösungen (`loesung`),
/// Erwartungen (`erwartung`) und Materialien (`material`) im Rumpf oder nach
/// der Aufgabe gehören zu ihr.
///
/// ```typ
/// #aufgabe[Berechne die Summe von 15 und 27.]
/// #aufgabe(title: [Addition], method: "pair")[Berechne …]
/// ```
///
/// - title (content, str, none): Titel der Aufgabe
/// - method (str, none): Sozialform als Symbol: `"individual"` (Einzelarbeit), `"pair"` (Partnerarbeit),
///   `"group"` (Gruppenarbeit)
///   Das Symbol steht im linken Seitenrand, wenn dort Platz ist, sonst vor der Überschrift.
/// - icons (array): weitere Symbole neben der Sozialform, zum Beispiel `(emoji.lightbulb,)`
/// - large (bool): große Überschrift (1.4em statt 1.2em)
/// - number (bool): Aufgabennummer zeigen
/// - workspace (content, none): Arbeitsfläche unter der Aufgabe, zum Beispiel `v(3cm)`; entfällt mit
///   `workspaces: false`
/// - label (label, str, none): Marke für Verweise mit `@`
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// - body (content): Aufgabentext
/// -> content
#let aufgabe(
  title: none,
  method: none,
  icons: (),
  large: true,
  number: true,
  workspace: none,
  label: none,
  ..unknown,
  body,
) = {
  if unknown.pos().len() == 1 and stray-positional(unknown, content, str) != none {
    fail("mm-aufgaben", "aufgabe", "Titel als zweites Inhaltsargument – `aufgabe(title: [...])[...]` schreiben")
  }
  check-positional("mm-aufgaben", "aufgabe", unknown, hint: "nur der Aufgabentext steht ohne Namen")
  check-named(
    "mm-aufgaben",
    "aufgabe",
    unknown,
    allowed: ("title", "method", "icons", "large", "number", "workspace", "label"),
  )
  check-not-empty("mm-aufgaben", "aufgabe", "title", title, "kein Titel")
  check-type("mm-aufgaben", "aufgabe", "title", title, (content, str, none))
  let title = inline-title(title)
  check-value(
    "mm-aufgaben",
    "aufgabe",
    "method",
    method,
    (none, "individual", "pair", "group"),
  )
  check-type("mm-aufgaben", "aufgabe", "icons", icons, array, example: "(emoji.lightbulb,)")
  check-type("mm-aufgaben", "aufgabe", "large", large, bool)
  check-type("mm-aufgaben", "aufgabe", "number", number, bool)
  if workspace == false {
    fail("mm-aufgaben", "aufgabe", "`workspace: false` – das Aus ist `none`")
  }
  check-type("mm-aufgaben", "aufgabe", "workspace", workspace, (content, none), example: "v(3cm)")
  check-type("mm-aufgaben", "aufgabe", "label", label, (std.label, str, none), example: "<aufgabe-1>")

  // `[]` ist „kein Titel"
  let title = if title == [] { none } else { title }
  let attach-label(body) = if label == none { body } else {
    [#body #if type(label) == std.label { label } else { std.label(label) }]
  }

  // "only": Lösungen der VORHERIGEN Aufgaben zeigen, bevor die neue beginnt.
  // So sind auch Lösungen erfasst, die nach dem aufgabe()-Aufruf kamen (z. B.
  // von Shortcode-Teilaufgaben außerhalb des Rumpfs). Die der letzten Aufgabe
  // gibt `last-solutions` aus.
  context if options-state.get().solutions == "only" { pending-solutions() }

  task-counter.step()
  task-counter.update(n => (n, 0)) // Teilaufgaben wieder ab 0
  counter(figure.where(kind: subtask-figure-kind)).update(0)

  context {
    let task-number = task-counter.get().at(0)
    records-state.update(records => {
      records.push((
        task-number: task-number,
        title: title,
        subtask-count: 0,
        solution-records: (),
        material-records: (),
        expectation-records: (),
      ))
      records
    })
    task-index-state.update(index => index + 1)
  }
  in-task-state.update(true)
  after-task-state.update(false)

  // Hängende Marke: Ein Theme mit `task-marker` setzt bei Aufgaben ohne Titel
  // die Nummer neben die erste Textzeile statt in eine eigene Kopfzeile.
  let hanging() = theme-hook("task-marker") != none and title == none and number and label == none

  if title != none or number {
    context {
      let options = options-state.get()
      if options.solutions == "only" {
        // Unsichtbarer Anker, damit `@label`-Verweise (z. B. in Lösungen) auch
        // im Lösungsdokument funktionieren und der Zähler weiterläuft.
        place(hide(attach-label(figure(kind: task-figure-kind, supplement: [Aufgabe], placement: none, []))))
        return
      }
      if hanging() {
        // Zähler wie bei der Kopf-Abbildung weiterschalten (Verweise „1.1")
        counter(figure.where(kind: task-figure-kind)).step()
        return
      }
      let hook = theme-hook("task")
      let with-points = options.points in ("tasks", "all") and options.points-total
      // Das Symbol der Sozialform steht im Seitenrand, wenn dort Platz ist, damit
      // Überschriften mit und ohne Symbol fluchten; sonst vor der Überschrift.
      let head-size = if large and hook == none { 1.4em } else { 1.2em }
      // Im Rand immer gleich groß, damit die Symbole untereinander fluchten.
      let margin-size = 1.2em.to-absolute()
      let margin-symbol = if method != none { text(size: margin-size, method-symbol(method) + h(0.35em)) }
      let margin-width = if method != none { measure(margin-symbol).width } else { 0pt }
      let in-margin = method != none and fits-in-margin(margin-width)
      let symbols = if method != none and not in-margin { (method-symbol(method),) } else { () } + icons
      let head = figure(
        kind: task-figure-kind,
        supplement: [Aufgabe],
        placement: none,
        gap: 0pt,
        if hook != none {
          let points = if with-points { task-points(task-index-state.get()) } else { 0 }
          if in-margin {
            let symbol-fill = theme-hook("task-icon-fill")
            // Das Symbol hat keine eigene Höhe: Der Kasten gibt ihm die seiner
            // Zeichnung (0,76 em), damit es mittig neben der Überschrift steht.
            place(left + horizon, dx: -margin-width, {
              set text(fill: symbol-fill) if symbol-fill != none
              block(height: 0.76 * margin-size, align(bottom, margin-symbol))
            })
          }
          align(left, hook(
            marker: if number { [#str(task-counter.get().first())] } else { none },
            title: title,
            icons: symbols,
            points: if points != 0 { points-display(points, target: "task") } else { none },
            large: large,
          ))
        } else {
          // Abbildungen sind zentriert; ein Titel über mehrere Zeilen steht links.
          set align(left)
          text(
            weight: "bold",
            size: head-size,
            // Ohne Leerzeichen am Anfang: Hinter dem Symbol im Rand fiele es nicht weg.
            if in-margin { h(-margin-width) + margin-symbol } + [#if symbols.len() > 0 { symbols.join(h(0.3em)) + [ ] }#if number { "Aufgabe " + str(task-counter.get().first()) + if title != none { ":" } else { "" } }
              #if title != none [#title]
              #h(1fr)
              #if with-points {
                let points = task-points(task-index-state.get())
                if points != 0 {
                  points-display(points, target: "task")
                }
              }
            ],
          )
        },
      )
      if label != none [
        #block(
          width: 100%,
          above: 1.8em,
          below: 1em,
          spacing: 0pt,
          // Mit Theme: Kopf nie allein am Seitenende
          sticky: hook != none,
          [
            #head
            #if type(label) == std.label { label } else { std.label(label) }
          ],
        )
      ] else [
        #block(
          width: 100%,
          above: 1.8em,
          below: 1em,
          spacing: 0pt,
          // Mit Theme: Kopf nie allein am Seitenende
          sticky: hook != none,
          head,
        )
      ]
    }
  }
  // Rumpf. Mit "only" unsichtbar setzen, damit loesung() und erwartung()
  // trotzdem erfasst werden.
  context {
    if options-state.get().solutions == "only" {
      if body != none and body != [] { place(hide(unseen(body))) }
    } else if hanging() {
      let theme = theme-state.get()
      let width = theme.at("task-marker-width", default: 2.2em)
      // block mit inset statt pad: pad wäre nur so breit wie sein Inhalt,
      // zentrierte Tabellen säßen dann zu weit links.
      keep-together(above: 1.8em, below: 1em, block(width: 100%, inset: (left: width), {
        place(top + left, dx: -width, (theme.at("task-marker"))(task-counter.get().first()))
        if body != none { body }
      }))
    } else if body != none and body != [] {
      if has-theme() {
        // Im ersten Durchlauf ist `solutions: "only"` noch nicht bekannt; ein
        // Seitenumbruch im Rumpf bräche dann im Block ab.
        keep-together(above: 1em, block(width: 100%, if is-known-location() { body } else { unseen(body) }))
      } else { body }
    }
  }
  // Arbeitsfläche
  context if workspace != none and options-state.get().workspaces and options-state.get().solutions != "only" {
    if not is-flex-area(workspace) {
      block(width: 100%, inset: (x: 0em, y: 0.5em))[#workspace]
    } else if page.height == auto {
      block(width: 100%, inset: (x: 0em, y: 0.5em), fixed-flex-area(workspace))
    } else {
      // im Textfluss, damit sie sich den freien Platz mit anderen teilt
      block(height: workspace.height, width: 100%, above: 0.5em, below: 0.5em, workspace)
    }
  }
  // Material nach der Aufgabe
  context {
    let options = options-state.get()
    if (
      options.materials == "after-task"
        and records-state.get().last().material-records.len() > 0
        and options.solutions != "only"
        // Ist die Stelle noch nicht bekannt, gehört das Material vielleicht zu einer
        // anderen Aufgabe; in einem Kasten bräche der Umbruch dann sofort ab.
        and is-known-location()
    ) {
      if options.materials-pagebreak == "before" {
        pagebreak(weak: true)
      }
      materials-here("current")
    }
  }
  // Lösungen an Ort und Stelle
  context if options-state.get().solutions == "in-place" {
    solutions-here("current", 0, false)
  }
  // Lösungen nach der Aufgabe
  context if options-state.get().solutions == "after-task" {
    solutions-here("current", none, false)
  }
  // "only": Die Lösungen dieser Aufgabe erscheinen beim Beginn der nächsten;
  // nur die der letzten Aufgabe stehen hier.
  last-solutions()
  // Ohne Summe im Kopf: Punkte nur bei Aufgaben ohne Teilaufgaben, nach der Aufgabe
  context {
    let options = options-state.get()
    if options.points in ("tasks", "all") and not options.points-total and options.solutions != "only" {
      let index = task-index-state.get()
      // Endstand des Blocks: Teilaufgaben, die erst nach dem Aufgabenrumpf
      // kommen (Shortcodes), sind sonst noch nicht gezählt.
      let record = final-records().at(index)
      if record.subtask-count == 0 {
        let points = task-points(index)
        if points != 0 {
          block(text(weight: "bold", size: 1.4em, h(1fr) + points-display(points, target: "task")))
        }
      }
    }
  }
  in-task-state.update(false)
  after-task-state.update(true)
  // Abstand nach der Aufgabe (nach allem: Arbeitsfläche, Material, Lösungen).
  // Direkt hinter Material auf eigener Seite entfällt er: Er stünde auf einer
  // neuen Seite, die am Dokumentende leer bliebe.
  context {
    let options = options-state.get()
    let record = records-state.get().at(-1, default: none)
    let ends-with-own-page = (
      record != none
        and record.material-records.len() > 0
        and options.materials == "after-task"
        and options.materials-pagebreak == "before"
        and options.solutions != "only"
        and not (options.solutions == "after-task" and record.solution-records.len() > 0)
        and not (options.solutions == "in-place" and record.solution-records.any(entry => entry.subtask-number == 0))
    )
    if not ends-with-own-page { v(1cm, weak: true) }
  }
}

/// Setzt eine Teilaufgabe innerhalb einer `aufgabe`.
///
/// Teilaufgaben werden nach der Option `subtask-numbering` nummeriert
/// (Start: a), b), c) …).
///
/// ```typ
/// #aufgabe(title: [Gleichungen])[
///   #teilaufgabe[$x^2 - 5x + 6 = 0$]
///   #teilaufgabe(marker: [★])[$x^2 - 9 = 0$]
/// ]
/// ```
///
/// - marker (content, str, none): eigene Beschriftung statt der Nummer; `none` setzt die gewöhnliche Nummer
/// - workspace (content, none): Arbeitsfläche unter der Teilaufgabe; entfällt mit `workspaces: false`
/// - label (label, str, none): Marke für Verweise mit `@`
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// - body (content): Text der Teilaufgabe
/// -> content
#let teilaufgabe(marker: none, workspace: none, label: none, ..unknown, body) = {
  check-positional("mm-aufgaben", "teilaufgabe", unknown, hint: "nur der Text der Teilaufgabe steht ohne Namen")
  check-named(
    "mm-aufgaben",
    "teilaufgabe",
    unknown,
    allowed: ("marker", "workspace", "label"),
  )
  // `marker: ""` bleibt erlaubt: eine Teilaufgabe ohne sichtbare Marke wie
  // `item-label: ""` in 0.3.1 (`none` hieße „die gewöhnliche Nummer").
  check-type("mm-aufgaben", "teilaufgabe", "marker", marker, (content, str, none))
  if workspace == false {
    fail("mm-aufgaben", "teilaufgabe", "`workspace: false` – das Aus ist `none`")
  }
  check-type("mm-aufgaben", "teilaufgabe", "workspace", workspace, (content, none), example: "v(3cm)")
  check-type("mm-aufgaben", "teilaufgabe", "label", label, (std.label, str, none), example: "<teil-a>")

  task-counter.step(level: 2)

  context {
    records-state.update(records => {
      if records.len() > 0 {
        records.at(-1).subtask-count += 1
      }
      records
    })
  }

  context {
    let records = records-state.get()
    material-count-before-state.update(if records.len() > 0 { records.last().material-records.len() } else { 0 })
  }
  in-subtask-state.update(true)
  context {
    let task-number = task-counter.get().at(0)
    let subtask-number = task-counter.get().at(1, default: 1)
    let index = task-index-state.get()

    let options = options-state.get()
    let with-points = options.points in ("subtasks", "all")
    let at-margin = options.points-position == "margin"

    let item = enum(
      start: subtask-number,
      numbering: n => context [
        #let shown = if marker != none { marker } else { subtask-number-text(task-number, n) }
        #let hook = theme-hook("subtask")
        #if hook != none { hook(shown) } else { shown }
      ],
      {
        // block statt box: Die Nummer steht an der ersten Zeile, auch wenn die
        // Teilaufgabe mit einer Tabelle oder Abbildung beginnt.
        block(
          width: 100%,
          {
            align(left, {
              // Punkte am rechten Seitenrand (außerhalb des Textbereichs)
              if with-points and at-margin {
                context {
                  let points = task-points(index, subtask-number: task-counter.get().at(1))
                  if points != 0 {
                    // linksbündig am Seitenrand, auch wenn die Teilaufgabe in
                    // einem schmaleren Container (z. B. einer grid-Spalte) steht
                    let shown = align(left, text(fill: black, size: 0.88em, hyphenate: false)[#box(
                        width: 2cm,
                        [#points-display(points, target: "subtask")],
                      )])
                    let edge = right-text-edge()
                    if edge == none {
                      place(right, dx: 2mm, box(width: 0cm, shown))
                    } else {
                      place(top + left, dx: edge - here().position().x + 2mm, box(width: 0cm, shown))
                    }
                  }
                }
              }
              body
              // Punkte am Zeilenende
              if with-points and not at-margin {
                context {
                  let points = task-points(index, subtask-number: task-counter.get().at(1))
                  if points != 0 {
                    // Mindestabstand, damit die Punkte nicht am letzten Wort kleben
                    h(1.5em)
                    // Rutschen die Punkte in eine neue Zeile, nimmt der leere
                    // Kasten den Bruchteilabstand mit: Sie stehen auch dort rechts.
                    box()
                    sym.wj
                    h(1fr)
                    sym.wj
                    box(
                      align(
                        top + right,
                        text(fill: black, size: 0.88em)[#points-display(points, target: "subtask")],
                      ),
                    )
                  }
                }
              }
              // Arbeitsfläche
              if workspace != none and options.workspaces {
                if not is-flex-area(workspace) { workspace } else if page.height == auto { fixed-flex-area(workspace) }
              }
            })
          },
        )
      },
    )
    // Verweise (`@label`) im selben Schema wie die Teilaufgabe selbst
    let reference-numbering = if counting-symbol-count(options.subtask-numbering) >= 2 {
      (..n) => subtask-number-text(task-number, subtask-number, pattern: options.subtask-numbering)
    } else { options.subtask-numbering }
    let item = split-if-tall(item)
    let shown = if label != none [
      #figure(kind: subtask-figure-kind, supplement: "Teilaufgabe", placement: none, item, numbering: reference-numbering) #if type(label) == std.label { label } else { std.label(label) }
    ] else [
      #figure(kind: subtask-figure-kind, supplement: "Teilaufgabe", placement: none, item, numbering: reference-numbering)
    ]
    // Eine Teilaufgabe, die länger ist als die Seite, bricht um.
    show figure.where(kind: subtask-figure-kind): set block(breakable: true)
    // "only": unsichtbar setzen, damit loesung() und erwartung() im Rumpf
    // trotzdem erfasst werden (wie in aufgabe()).
    if options.solutions == "only" {
      place(hide(unseen(shown)))
    } else {
      shown
      if is-flex-area(workspace) and options.workspaces and page.height != auto {
        // eingerückt wie der Inhalt der Teilaufgabe
        block(height: workspace.height, width: 100%, inset: (left: 1.6em), above: 0.4em, below: 0.6em, workspace)
      }
    }
  }
  in-subtask-state.update(false)
  context if options-state.get().solutions == "in-place" {
    let subtask-number = if task-counter.get().len() > 1 { task-counter.get().at(1) } else { 0 }
    solutions-here("current", subtask-number, false)
  }
  // Teilaufgabe nach dem Aufgabenrumpf (z. B. Shortcode `+ …` nach `= Titel`):
  // Die Ausgabe am Ende von aufgabe() ist schon gelaufen, daher Lösungen
  // ("after-task") und Material dieser Teilaufgabe hier ausgeben.
  context {
    let options = options-state.get()
    let records = records-state.get()
    if is-outside-task() and options.solutions != "only" and records.len() > 0 {
      let subtask-number = task-counter.get().at(1, default: 0)
      if options.solutions == "after-task" {
        solutions-here("current", subtask-number, false)
      }
      if options.materials == "after-task" {
        let record = records.last()
        let before = material-count-before-state.get()
        let added = record.material-records.slice(calc.min(before, record.material-records.len()))
        if added.len() > 0 {
          let shown = task-materials((..record, material-records: added), first-index: before)
          if options.materials-pagebreak == "before" { page(shown) } else { shown }
        }
      }
    } else if is-outside-task() { last-solutions() }
  }
}

/// Erfasst eine Lösung für die laufende Aufgabe oder Teilaufgabe.
///
/// Die Lösung gehört zur zuletzt begonnenen Teilaufgabe, sonst zur zuletzt
/// begonnenen Aufgabe. Ob und wo sie erscheint, bestimmt die Option
/// `solutions`.
///
/// ```typ
/// #aufgabe[Berechne $7 dot 8$.]
/// #loesung[$7 dot 8 = 56$]
/// ```
///
/// - body (content): Inhalt der Lösung
/// -> content
#let loesung(body) = {
  context {
    let options = options-state.get()
    let subtask-number = if task-counter.get().len() > 1 { task-counter.get().at(1) } else { 0 }
    let in-task = in-task-state.get()
    let in-subtask = in-subtask-state.get()

    // Außerhalb jeder Aufgabe, oder im Aufgabenrumpf nach einer Teilaufgabe
    // (dann ist deren Lösungsausgabe schon vorbei): an Ort und Stelle zeigen,
    // statt die Lösung einer Aufgabe zuzuordnen, deren Ausgabe schon lief.
    let free = (
      not in-task
        and not in-subtask
        and (
          options.solutions in ("in-place", "after-task")
            or (options.solutions == "only" and records-state.get().len() == 0)
        )
    )
    let after-subtask = in-task and not in-subtask and subtask-number > 0 and options.solutions == "in-place"
    if free or after-subtask {
      let title = if after-subtask {
        [Lösung #subtask-number-text(task-counter.get().at(0), subtask-number, pattern: options.subtask-numbering)]
      } else [Lösung]
      solution-callout(title: title, theme: theme-state.get(), body)
      return
    }

    records-state.update(records => {
      if records.len() > 0 {
        records.at(-1).solution-records.push((subtask-number: subtask-number, body: body))
      }
      records
    })
    // Hinter der letzten Aufgabe eines Lösungsblatts
    if options.solutions == "only" and is-outside-task() and not in-subtask { last-solutions() }
  }
}

/// Erfasst eine Erwartung für die laufende Aufgabe oder Teilaufgabe.
///
/// Die Erwartung gehört wie eine Lösung zur zuletzt begonnenen Teilaufgabe.
/// Punkte für die Aufgabe selbst stehen deshalb vor der ersten Teilaufgabe.
///
/// Die Punkte stehen als Zahl vorn, die Beschreibung als Inhalt dahinter.
/// Ohne Zahl zählt die Erwartung 0 Punkte. Aus den Erwartungen entstehen die
/// Punkteanzeige, `show-expectations` und `show-points-table`.
///
/// ```typ
/// #erwartung(2)[Ergebnis korrekt berechnet]
/// #erwartung[Antwort ist nachvollziehbar begründet]
/// ```
///
/// - ..args (arguments): `[Beschreibung]` oder `(Punkte)[Beschreibung]`; Punkte als `int` oder `float`
/// -> content
#let erwartung(..args) = {
  if "points" in args.named() {
    fail("mm-aufgaben", "erwartung", "Punkte als benanntes Argument – als Zahl vorn schreiben: `erwartung(2)[...]`")
  }
  check-named("mm-aufgaben", "erwartung", args)
  check-positional(
    "mm-aufgaben",
    "erwartung",
    args,
    min: 1,
    max: 2,
    hint: "`erwartung[...]` oder `erwartung(2)[...]` schreiben",
  )
  let positional = args.pos()
  let body = positional.last()
  let points = 0
  if positional.len() == 2 {
    if type(body) in (int, float) {
      fail("mm-aufgaben", "erwartung", "Punkte als zweites Argument – die Zahl steht vorn: `erwartung(2)[...]`")
    }
    points = positional.first()
    check-type("mm-aufgaben", "erwartung", "points", points, (int, float), example: "2")
  }
  if type(body) in (int, float) {
    fail("mm-aufgaben", "erwartung", "die Beschreibung fehlt – `erwartung(" + repr(body) + ")[...]` schreiben")
  }
  context {
    let subtask-number = if task-counter.get().len() > 1 { task-counter.get().at(1) } else { 0 }
    records-state.update(records => {
      if records.len() > 0 {
        records.at(-1).expectation-records.push((subtask-number: subtask-number, body: body, points: points))
      }
      records
    })
  }
}

/// Setzt mehrere Teilaufgaben in einem Raster.
///
/// Mit `numbering: "a)"` sind die Einträge echte Teilaufgaben (`teilaufgabe`)
/// und folgen der Option `subtask-numbering`. Jedes andere Muster (etwa
/// `"i)"`) setzt schlichte, so nummerierte Einträge, die den Zähler der
/// Teilaufgaben nicht verändern.
///
/// ```typ
/// #aufgabe[
///   #teilaufgaben(columns: 2, items: ([$2 + 3$], [$5 dot 7$]), item-solutions: ([$5$], [$35$]))
/// ]
/// ```
///
/// - items (array): die Teilaufgaben, je ein Inhalt
/// - item-solutions (array): Lösungen in der Reihenfolge der `items`
/// - columns (auto, int): Anzahl der Spalten; `auto` setzt alle nebeneinander
/// - numbering (str, function): `"a)"` für echte Teilaufgaben, sonst ein Typst-Muster oder eine Funktion
///   `nummer => inhalt` für schlichte Einträge
/// - gutter (length, relative, ratio, fraction): Abstand zwischen Spalten und zwischen Zeilen
/// - align (auto, alignment, array, function): Ausrichtung in den Zellen wie bei `table`; `auto` übernimmt
///   die Umgebung
/// - inset (length, relative, ratio, dictionary, array, function): Innenabstand der Zellen wie bei `table`
/// - ..unknown (arguments): fängt unbekannte Namen für eine verständliche Meldung ab, nimmt nichts an
/// -> content
#let teilaufgaben(
  items: (),
  item-solutions: (),
  columns: auto,
  numbering: "a)",
  gutter: 1.25em,
  align: auto,
  inset: 0pt,
  ..unknown,
) = {
  if stray-positional(unknown, content) != none {
    fail("mm-aufgaben", "teilaufgaben", "Aufzählung als Inhalt – die Teilaufgaben als `items: ([...], [...])` schreiben")
  }
  check-positional("mm-aufgaben", "teilaufgaben", unknown)
  check-named(
    "mm-aufgaben",
    "teilaufgaben",
    unknown,
    allowed: ("items", "item-solutions", "columns", "numbering", "gutter", "align", "inset"),
  )
  check-type("mm-aufgaben", "teilaufgaben", "items", items, array, example: "([...], [...])")
  check-type("mm-aufgaben", "teilaufgaben", "item-solutions", item-solutions, array, example: "([...], [...])")
  check-type("mm-aufgaben", "teilaufgaben", "columns", columns, (auto, int), example: "2")
  check-type("mm-aufgaben", "teilaufgaben", "numbering", numbering, (str, function), example: "\"a)\"")
  // Länge, Anteil und ihre Summe sind in Typst drei Typen; die Meldung nennt sie einmal.
  if type(gutter) not in (length, relative, ratio, fraction) {
    check-type("mm-aufgaben", "teilaufgaben", "gutter", gutter, (relative, fraction), example: "1em")
  }
  check-type(
    "mm-aufgaben",
    "teilaufgaben",
    "align",
    align,
    (auto, alignment, array, function),
    example: "center",
  )
  if type(inset) not in (length, relative, ratio, dictionary, array, function) {
    check-type("mm-aufgaben", "teilaufgaben", "inset", inset, (relative, dictionary, array, function), example: "5pt")
  }

  let cells = ()
  for (position, item) in items.enumerate() {
    let solution = item-solutions.at(position, default: none)
    if numbering == "a)" {
      cells.push(teilaufgabe[#item #if solution != none { loesung(solution) }])
    } else {
      // Eigene Nummerierung (etwa "i)" für eine Liste innerhalb einer
      // Teilaufgabe): schlichte Einträge, die keine Teilaufgabe mitzählen.
      let numbered(body) = grid(
        columns: (auto, 1fr),
        column-gutter: 0.4em,
        std.numbering(numbering, position + 1),
        body,
      )
      // Die Lösung trägt ihre Nummer selbst, denn sie steht nicht beim Eintrag.
      cells.push(numbered[#item #if solution != none { loesung(numbered(solution)) }])
    }
  }
  table(
    stroke: none,
    inset: inset,
    align: align,
    columns: (1fr,) * (if columns != auto { columns } else { items.len() }),
    column-gutter: gutter,
    row-gutter: gutter,
    ..cells,
  )
}
