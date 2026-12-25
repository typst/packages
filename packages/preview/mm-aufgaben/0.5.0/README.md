# mm-aufgaben

_Set tasks with subtasks, solutions, materials and points._

Mit diesem Paket setzt du Aufgaben für Arbeitsblätter und Klassenarbeiten in Typst: nummerierte Aufgaben mit Teilaufgaben, Lösungen, Material und Punkten. Die Lösungen zeigst du je nach Bedarf direkt an der Aufgabe oder gesammelt am Ende, so entstehen Schülerblatt und Musterlösung aus derselben Datei. Aus den Punkten baut das Paket eine Punktetabelle und einen Erwartungshorizont.

![Aufgabe „Bruchrechnung“ mit zwei Teilaufgaben, Punkten und eingeblendeten Lösungen](assets/bild-1.png)

## Schnellstart

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(solutions: "in-place", points: "all")

#aufgabe(title: [Bruchrechnung], method: "pair")[
  Berechne $3/4 + 1/2$.

  #teilaufgabe[Bestimme den Hauptnenner. #loesung[4] #erwartung(1)[Hauptnenner 4]]
  #teilaufgabe[Addiere die Brüche. #loesung[$5/4$] #erwartung(2)[Ergebnis $5/4$]]
]
```

`aufgabe` setzt die nummerierte Überschrift, `method: "pair"` zeigt das Symbol für Partnerarbeit. Mit `loesung` hinterlegst du die Lösung, mit `erwartung(1)[…]` einen Bewertungspunkt samt Beschreibung. Wer die Lösungen nicht sehen soll, lässt `solutions: "in-place"` einfach weg.

„BE“ steht für Bewertungseinheit, die an vielen Schulen übliche Bezeichnung für Punkte. Wenn du „P“ oder „Punkte“ möchtest, stellst du es mit `points-format` um:

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(
  points: "all",
  points-format: (task: p => [*#p Punkte*], subtask: p => [*[#p P]*]),
)

#aufgabe(title: [Bruchrechnung])[
  Berechne $3/4 + 1/2$.
  #teilaufgabe[Addiere die Brüche. #erwartung(2)[Ergebnis $5/4$]]
]
```

## Punktetabelle und Erwartungshorizont

Aus den Erwartungen entstehen mit zwei Befehlen die Tabelle zum Eintragen der erreichten Punkte und der Erwartungshorizont für die Korrektur.

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(points: "all")

#aufgabe(title: [Bruchrechnung])[
  Berechne $3/4 + 1/2$.

  #teilaufgabe[Bestimme den Hauptnenner. #erwartung(1)[Hauptnenner 4]]
  #teilaufgabe[Addiere die Brüche. #erwartung(2)[Ergebnis $5/4$]]
]

#show-points-table()
#show-expectations()
```

![Aufgabe mit Punkteanzeige, darunter Punktetabelle und Erwartungshorizont](assets/bild-2.png)

## Lösungen gesammelt am Ende

Mit `solutions: "at-end"` bleibt der Aufgabenteil sauber, die Lösungen kommen mit `show-solutions()` an die Stelle, die du wählst, zum Beispiel auf eine eigene Seite. Mehrere Teilaufgaben schreibst du kompakt mit `teilaufgaben`, auf Wunsch in Spalten.

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(solutions: "at-end", points: "tasks")

#aufgabe(title: [Prozentrechnung])[
  Ein Fahrrad kostet 240 €. Es wird um 15 % reduziert. Wie viel kostet es jetzt?
  #loesung[$240 dot 0,85 = 204$ €]
  #erwartung(3)[Rechnung und Ergebnis]
]

#aufgabe(title: [Gleichungen])[
  Löse die Gleichungen.
  #teilaufgaben(
    items: ([$2x + 3 = 11$], [$5x - 4 = 3x + 6$]),
    item-solutions: ([$x = 4$], [$x = 5$]),
  )
]

#show-solutions()
```

![Zwei Aufgaben, darunter gesammelt die Lösungen beider Aufgaben](assets/bild-3.png)

## Material und Platz zum Rechnen

`material` hängt einen Text, ein Bild oder eine Tabelle an die Aufgabe, `workspace` lässt freien Platz zum Schreiben.

```typ
#import "@preview/mm-aufgaben:0.5.0": *

#set-options(materials-pagebreak: none)

#aufgabe(title: [Zeitungsmeldung], method: "group", workspace: v(2cm))[
  Fasst die Meldung in zwei Sätzen zusammen.
  #material(caption: [Meldung vom Schulfest])[
    Beim Schulfest kamen 450 Gäste und spendeten 1 250 € für die Bibliothek.
  ]
]
```

![Aufgabe mit freier Arbeitsfläche und darunter dem Material „Meldung vom Schulfest“](assets/bild-4.png)

Ohne `materials-pagebreak: none` setzt das Paket das Material auf eine eigene Seite.

## Die wichtigsten Funktionen

| Funktion | Wofür |
| --- | --- |
| `aufgabe(title:, method:, workspace:)` | nummerierte Aufgabe; `method` ist `"individual"`, `"pair"` oder `"group"` |
| `teilaufgabe[…]` | einzelne Teilaufgabe (a, b, …), auch mit `workspace:` |
| `teilaufgaben(items:, item-solutions:, columns:)` | mehrere kurze Teilaufgaben auf einmal, mit Lösungen |
| `loesung[…]` | Lösung zur Aufgabe oder Teilaufgabe |
| `erwartung(punkte)[…]` | Bewertungspunkte mit Beschreibung |
| `material(caption:)[…]` | Material zur Aufgabe |
| `set-options(…)` | Einstellungen, siehe unten |
| `show-solutions()`, `show-materials()` | gesammelte Lösungen und Materialien ausgeben |
| `show-expectations()` | Erwartungshorizont |
| `show-points-table()` | Punktetabelle (`possible: "fields"` lässt Felder frei) |
| `get-points`, `format-points`, `has-solutions`, `is-print`, `reset-tasks` | Abfragen und Zurücksetzen für eigene Vorlagen |

Die wichtigsten Einstellungen für `set-options`:

| Option | Werte |
| --- | --- |
| `solutions` | `none`, `"in-place"` (direkt nach jeder Teilaufgabe), `"after-task"`, `"at-end"`, `"only"` (nur Lösungen) |
| `materials` | `none`, `"after-task"`, `"at-end"` |
| `points` | `none`, `"tasks"`, `"subtasks"`, `"all"` |
| `workspaces` | `true` oder `false`: Arbeitsflächen setzen oder auslassen |
| `subtask-numbering` | Nummerierung der Teilaufgaben, zum Beispiel `"a)"` oder `"1.1"` |

Weitere Optionen (etwa `points-position`, `points-format`, `solutions-pagebreak`) stehen in den Doc-Kommentaren in `src/aufgaben.typ`.

## Schriften

Das Paket bringt keine Schriften mit und legt keine fest; es nutzt die Schrift deines Dokuments, zum Beispiel mit `#set text(font: "…")`. Ist eine genannte Schrift nicht installiert, gibt Typst die Warnung „unknown font family" aus und nimmt eine Ersatzschrift. Das ist harmlos.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
