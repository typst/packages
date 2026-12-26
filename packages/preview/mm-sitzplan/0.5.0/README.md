# mm-sitzplan

*Draw seating plans and find the best seating order.*

Mit `mm-sitzplan` zeichnen Sie Sitzpläne für Klassenräume: Den Raum tippen Sie als
kleines Textbild, das Paket macht daraus Gruppentische, Plätze und Pult. Auf Wunsch
sucht es auch die Sitzordnung: Es liest eine Liste, in der steht, wer neben wem und wo
im Raum sitzen möchte, und verteilt die Klasse so, dass möglichst viele Wünsche in
Erfüllung gehen und niemand leer ausgeht.

![Sitzplan mit sechs Vierertischen und Pult, die Namen sind nach den Wünschen der Klasse verteilt](assets/plan.png)

> **In English:** Type a classroom as a small text map and get a drawn seating plan; an
> optional optimizer places the students according to their wishes. Function names, wish
> lists, reports and error messages are German. Drawing alone works in any language: use
> `desk-label: [Teacher]` for the desk.

## Schnellstart

```typ
#import "@preview/mm-sitzplan:0.5.0": sitzplan

#let layout = "
  11.22.33
  11.22.33
  ........
  ...PP..."

#sitzplan(layout, names: ("Anna", "Ben", "Clara", "David", "Emil", "Eva"))
```

Die Namen füllen die Plätze zeilenweise von links nach rechts. Wer die Verteilung nicht
selbst festlegen will, lässt sie [suchen](#sitzordnung-nach-wünschen).

## Den Raum beschreiben

Jedes Zeichen ist ein Feld im Raum. Plätze mit demselben Zeichen gehören zu einem Tisch.

![Drei Räume mit ihrem Textbild: Vierertische mit T, ein Blocktisch mit Kopfplätzen und eine U-Form](assets/tische.png)

| Zeichen | Bedeutung |
|---------|-----------|
| `X` `x` `.` `_` | Freier Platz (unsichtbar) |
| `T` | Ein Sitzplatz; über Kanten zusammenhängende `T` bilden automatisch einen Gruppentisch |
| `0`–`9`, übrige Buchstaben | Ein Sitzplatz mit ausdrücklicher Tischzugehörigkeit: gleiches Zeichen = gleicher Gruppentisch (`A` und `a` sind zwei Tische) |
| `o` `O` `#` | Tischfläche ohne Sitzplatz |
| `P` `p` | Teil des Lehrerpults – alle `P` werden zu **einem** Block zusammengefasst, außer es lägen Sitzplätze darunter |

Leerraum am Zeilenanfang und -ende wird ignoriert, eingerückte Strings sind also erlaubt.
Zwischen den Sitzplätzen eines Gruppentisches wird die Tischfläche automatisch gezeichnet.

Schrift und Schriftgröße übernimmt der Sitzplan vom Dokument. Mit `number: true` stehen
die Platznummern klein in den Ecken, `rotation: 180deg` dreht den Plan in die Sicht vom Pult.

## Sitzordnung nach Wünschen

### 1. Wunschliste als CSV

Spalten mit `|` getrennt:

```csv
Name|Position|Wunsch|Wunsch|Wunsch
Anna Meier|v|Ben Fischer|Clara Weiß|!Max Klein
Ben Fischer||Anna Meier
Clara Weiß|!m|Anna Meier|Ben Fischer
David Kern|hinten rechts|
```

- **Spalte 1** – Name (Pflicht, muss eindeutig sein)
- **Spalte 2** – Sitzwunsch im Raum, darf leer bleiben. Zwei unabhängige Achsen:
  Tiefe `vorne` | `mitte` | `hinten` (`v` | `m` | `h`) und Seite `links` | `rechts` (`l` | `r`),
  Quermitte `mitte-quer`. Beide Achsen lassen sich **kombinieren** – `vorne-rechts`,
  `vorne rechts`, `vorne, rechts`, `vorne/rechts` und `v-r` bedeuten dasselbe.
  Verneinbar mit `!` oder „nicht": `!m`, `nicht vorne`, `vorne-!mitte`.
- **ab Spalte 3** – beliebig viele Namen. Ein führendes `!` heißt „möchte **nicht**
  neben dieser Person sitzen“.

Wunschnamen müssen nicht vollständig sein: Groß-/Kleinschreibung ist egal, ein
Vorname genügt, wenn er nur einmal vorkommt, und Teile dürfen mit Punkt abgekürzt
sein (`Clara W.`). Geraten wird nie: Passt ein Name auf kein Kind („Ben Müller“,
wenn nur Ben Fischer in der Liste steht) oder auf mehrere, bricht das Paket mit
einer Meldung ab, die die Kandidaten nennt. `strict: false` lässt solche Einträge
weg und führt sie im Bericht unter den Hinweisen auf.

### 2. Plan berechnen

```typ
#import "@preview/mm-sitzplan:0.5.0": seating-report, sitzordnung, sitzplan

#let layout = "
  .11.22.
  .11.22.
  .......
  .33.44.
  .33.44.
  .......
  .55.66.
  .55.66.
  .......
  ..PPP.."

// Normalerweise liegt die Wunschliste als Datei vor: read("wuensche.csv")
#let wuensche = "Name|Position|Wunsch|Wunsch|Wunsch
Anna Meier|v|Ben Fischer|Clara Weiß|!Max Klein
Ben Fischer||Anna Meier
Clara Weiß|!m|Anna Meier|Ben Fischer
Max Klein|hinten rechts|Eva Lang
Eva Lang|v|Max Klein
Emil Roth||Eva Lang|Max Klein"

#let plan = sitzordnung(layout, wuensche, seed: 42, quality: "fast")

#sitzplan(layout, names: plan.names)
#seating-report(plan)
```

`seating-report` zeigt, wie gut der Plan passt und welche Wünsche offen bleiben:

![Bericht zur Sitzordnung: 27 von 35 Wünschen erfüllt, dazu je Kind die erfüllten und offenen Wünsche](assets/bericht.png)

Erkannt werden auch `;`, Tabulator und `,` als Trennzeichen sowie Felder in
Anführungszeichen, wie sie Tabellenprogramme schreiben. `read()` verträgt ungleich
lange Zeilen; Typsts `csv(..., delimiter: "|")` verlangt in jeder Zeile gleich viele
Spalten.

### 3. Feste Vorgaben der Lehrkraft

```typ no-run
#let plan = sitzordnung(layout, read("wuensche.csv"), constraints: (
  fixed: ("Ben Fischer": 3),                   // feste Platznummer
  must-front: ("Eva Lang",),                  // auch must-middle/-back/-left/-right
  apart: (("Max Klein", "Moritz Groß"),),     // nie am selben Gruppentisch
  together: (("Ida Berg", "Jonas Kern"),),    // immer am selben Gruppentisch
))
```

Eine Gruppe in `apart` oder `together` darf mehr als zwei Namen haben, die Vorgabe
gilt dann für jedes Paar darin. Die Namen stehen hier genau wie in der Liste.

Vorgaben sind **hart**: der zurückgegebene Plan verletzt sie nie. Lassen sie sich
nicht alle einhalten, bricht die Funktion mit einer Erklärung ab. Die Platznummern
für `fixed` zeigt `sitzplan(..., number: true)` an.

### 4. Reihum gerecht: Vorpläne und Vorrang

`seating-report` legt das Ergebnis unsichtbar im Dokument ab (`seating-result`
allein tut dasselbe ohne Bericht). Auf der Kommandozeile holt es dieser Befehl heraus:

```bash
typst eval 'query(<seating-result>).first().value' --in Plan-1.typ > Plan-1.json
```

Der nächste Plan liest die Datei; wer in keinem Vorplan alle Wünsche bekommen hat,
bekommt diesmal Vorrang. Mit `priority` lassen sich Namen auch von Hand nennen:

```typ no-run
#let plan = sitzordnung(layout, read("wuensche.csv"),
  previous: (json("Plan-1.json"),),
  priority: ("Ida Berg",),
  nobody-empty: true,   // lieber weitersuchen, als jemanden leer ausgehen zu lassen
)
```

## Wie bewertet wird

| Kriterium | Standardgewicht |
|---|---|
| Wunschperson sitzt unmittelbar daneben, gegenüber oder über Eck | `adjacent: 1.0` |
| Wunschperson am selben Gruppentisch, aber weiter weg | `table: 0.9` |
| Zusatz, wenn nur ein Platz dazwischen liegt und `table` auf 0 steht | `near: 0.0` – aus |
| 1., 2. und 3. Wunsch | `ranks: (1.0, 1.0, 1.0)` – gleichwertig |
| 1., 2. und 3. *erfüllter* Wunsch eines Schülers | `tiers: (1.0, 0.7, 0.45)` – fallend |
| Faktor nach Anzahl der *genannten* Namen | `wish-count: (1.0, 1.0, 1.0)` – aus |
| Bonus dafür, überhaupt einen Wunsch erfüllt zu bekommen | `fairness: 2.0` |
| Bonus, wenn ein Kind mit Vorrang *alle* Wünsche bekommt | `priority: 4.0` |
| Abgelehnte Person am selben Tisch | `rejection: -2.0` |
| Erfüllter Positionswunsch je Achse | `position: 0.5` |
| Gemiedene Zone doch zugeteilt | `position-avoided: -0.5` |
| Verletzte Vorgabe `apart`/`together` (wächst bei Bedarf mit) | `constraint: -1000.0` |

`ranks`, `tiers` und `wish-count` haben je ein bis drei Werte; der letzte gilt für
alle weiteren Wünsche. Nur `engine: "typst"` rechnet auch mit längeren Listen.

Zwei Werte sorgen für eine gleichmäßige Verteilung. Der **Fairness-Bonus** greift
an der Schwelle „mindestens ein Wunsch": ohne ihn bekämen wenige Schüler alle
Wünsche und andere gar keinen. Die **Stufen** wirken oberhalb davon: weil der
zweite erfüllte Wunsch weniger zählt als der erste und der dritte noch weniger,
ist eine Sitzordnung, in der alle zwei von drei Wünschen bekommen, mehr wert als
eine, in der die einen drei und die anderen einen bekommen.

`tiers: (1.0, 1.0, 1.0)` schaltet das ab und zählt nur die Gesamtzahl erfüllter
Wünsche; kleinere Werte wie `(1.0, 0.5, 0.25)` verteilen noch strenger gleich.

Naheliegend wäre, zusätzlich Schüler zu bevorzugen, die **wenige Namen genannt**
haben – wer nur einen nennt, hat schließlich keine zweite Chance. Dafür gibt es
`wish-count`, standardmäßig aber ausgeschaltet: der Fairness-Bonus leistet das
bereits, weil er je Schüler einmal gilt, unabhängig von der Länge seiner Liste.
Einschalten mit `weights: (wish-count: (1.3, 1.15, 1.0))`.

`seating-report` zeigt das Ergebnis als Kreuztabelle: eine Reihe je Anzahl
*genannter* Wünsche, darin die Kinder nach Anzahl *erfüllter* Wünsche. So
vermischen sich „drei von drei" und „einer von einem" nicht.

```text
        davon erfüllt:  0   1   2   3
 1 Wunsch genannt       ·   1
2 Wünsche genannt       ·   2   ·
3 Wünsche genannt       ·   3  11  10
```

Dieselben Zahlen stehen in `statistics.distribution` als Dictionary: Schlüssel ist
die Anzahl genannter Wünsche, Wert ein Array, dessen Index die Anzahl erfüllter
Wünsche ist — `distribution.at("3").at(2)` sind also die Kinder, die zwei ihrer
drei Wünsche bekommen haben. Alle Gewichte lassen sich über
`weights: (...)` ändern.

### Position gegen Mitschülerwünsche abwägen

Statt am Gewicht `position` zu drehen, lässt sich direkt angeben, welchen Anteil
die Sitzwünsche im Raum an den insgesamt erreichbaren Punkten haben sollen:

```typ no-run
#sitzordnung(layout, read("wuensche.csv"), position-share: 15%)
```

`0%` ignoriert vorne/hinten/links/rechts vollständig, `50%` stellt beide Seiten
gleich. Das Gewicht wird aus der tatsächlichen Klasse berechnet, der Anteil
stimmt also unabhängig davon, wie viele Positionswünsche überhaupt vorliegen.
Der Bericht weist über `statistics.wish-points` und
`statistics.position-points` aus, wie es tatsächlich ausgegangen ist.

Oft sind nicht alle Positionswünsche zu holen: Eine Zone gilt dem ganzen
Gruppentisch und steht damit unmittelbar gegen die Freundesgruppe.

## Rechenkern und WASM-Plugin

Die Suche läuft standardmäßig im mitgelieferten WASM-Plugin (`src/optimierer.wasm`,
Rust-Quelltext im Repository unter `rust/`). Es ist eine 1:1-Übertragung von `src/optimizer.typ`:
gleicher Zufallsgenerator, gleiche Reihenfolge der Tausche, gleiche Reihenfolge
der Additionen. Bei gleichem `seed` liefern beide Fassungen denselben Plan —
gemessen an einer 30er-Klasse identisch bis zur vierten Nachkommastelle und bis
auf den einzelnen geprüften Tausch.

| | 20 Startpläne | 2000 Startpläne |
|---|---|---|
| `engine: "typst"` | 12,0 s | ~20 min |
| `engine: "wasm"` | 0,22 s | 14,3 s |

Die reine Suche ist damit rund **75-fach schneller**. Nach jedem Plugin-Aufruf
rechnet Typst die gelieferte Sitzordnung selbst nach; weichen die Punktzahlen ab,
bricht das Paket ab, statt still ein falsches Ergebnis zu setzen.

Weil Rechenzeit dadurch billig ist, sind die Voreinstellungen für `quality`
beim WASM-Kern viel großzügiger (50 / 300 / 2000 Startpläne statt 6 / 12 / 30),
und das lohnt sich: an der Testklasse stieg die Punktzahl von 118,5 (20 Versuche)
über 119,4 (100) auf 121,8 (2000).

`engine: "typst"` bleibt als lesbare Referenz erhalten — zum Nachvollziehen des
Verfahrens, zum Ändern ohne Rust-Werkzeuge und als Gegenprobe.

### Plugin neu bauen

Der Rust-Quelltext des Plugins liegt im Repository (`rust/src/lib.rs`, dazu `Cargo.toml`, `Cargo.lock` und `bauen.sh`), gehört aber nicht zum heruntergeladenen Paket. Das Plugin neu zu bauen ist nur zum Nachvollziehen oder Ändern nötig.

```bash
rust/bauen.sh
```

Das Skript führt im Kern aus:

```bash
cd rust
cargo build --release --target wasm32-unknown-unknown
cp target/wasm32-unknown-unknown/release/typlace_optimierer.wasm ../src/optimierer.wasm
```

Braucht `rustup` samt Ziel `wasm32-unknown-unknown` (unter macOS
`brew install rustup`). Das Skript stellt den Toolchain-Pfad voran — liegt
daneben ein Rust aus Homebrew im `PATH`, greift `cargo` sonst zu dessen `rustc`,
dem die Standardbibliothek für `wasm32` fehlt.

## Die Funktionen

| Name | Aufgabe |
|---|---|
| `sitzplan(layout, names: (), …)` | zeichnet den Sitzplan |
| `sitzordnung(layout, students, …)` | sucht die Sitzordnung und liefert den Plan (`plan.names`, `plan.statistics`, …) |
| `wunschliste(source, …)` | liest und prüft eine Wunschliste vorab |
| `seating-report(plan)` | ausführlicher Bericht zu einem Plan |
| `seating-summary(plan)` | eine Zeile Kennzahlen |
| `seating-result(plan)` | legt das Ergebnis unsichtbar für den nächsten Plan ab |
| `default-weights` | die Standardgewichte der Bewertung |

## Parameter

### `sitzplan(layout, ...)`

| Parameter | Typ | Standard | Beschreibung |
|-----------|-----|---------|--------------|
| `names` | `array` | `()` | Namen, zeilenweise auf die Sitzplätze verteilt; mehr Namen als Plätze sind ein Fehler |
| `cell-width` / `cell-height` | `length` | `2cm` / `1.2cm` | Größe einer Zelle |
| `seat-fill` | `color` | helles Blau | Füllfarbe der Sitzplätze |
| `desk-fill` | `color` | Dunkelblau | Füllfarbe des Pults |
| `desk-label` | `content`/`str`/`none` | `[Pult]` | Beschriftung des Pults; `none` lässt sie weg |
| `table-fill` | `auto`/`color`/`none` | `auto` | Tischplatte unter den Plätzen; `none` schaltet sie ab |
| `number` | `bool` | `false` | Platznummern anzeigen |
| `rotation` | `angle` | `0deg` | `0deg`, `90deg`, `180deg`, `270deg` im Uhrzeigersinn |

### `sitzordnung(layout, students, ...)`

| Parameter | Typ | Standard | Beschreibung |
|-----------|-----|---------|--------------|
| `constraints` | `dictionary` | `(:)` | Harte Vorgaben (siehe oben) |
| `weights` | `dictionary` | `(:)` | Abweichungen von den Standardgewichten |
| `position-share` | `auto`/`ratio` | `auto` | Anteil der Sitzwünsche im Raum an den erreichbaren Punkten |
| `engine` | `str` | `"wasm"` | Rechenkern: `"wasm"` oder `"typst"` |
| `seed` | `int` | `42` | Startwert; anderer Seed = anderer Vorschlag |
| `quality` | `str` | `"normal"` | `"fast"`, `"normal"`, `"thorough"` |
| `attempts` / `max-steps` | `auto`/`int` | `auto` | Überschreiben `quality` |
| `front` | `auto`/`str` | `auto` | Vorderseite (`"top"`, `"bottom"`, `"left"`, `"right"`); sonst aus der Pultlage bestimmt |
| `perspective` | `str` | `"student"` | Links/rechts aus Schüler- (`"student"`) oder Plansicht (`"plan"`) |
| `priority` | `array` | `()` | Namen, die diesmal möglichst alle Wünsche bekommen sollen |
| `previous` | `array` | `()` | Ergebnisse früherer Pläne (`json(...)`), daraus folgt der Vorrang |
| `nobody-empty` | `bool` | `false` | Weitersuchen, bis jeder mindestens einen Wunsch hat |
| `max-attempts` | `auto`/`int` | `auto` | Obergrenze dafür, sonst zwanzigmal `attempts` |
| `strict` | `bool` | `true` | Bei unbekannten oder mehrdeutigen Namen abbrechen |
| `duration` | `none`/`str` | `none` | Rechenzeit als Text für den Bericht |

Rückgabe u. a.: `names` (direkt an `sitzplan` weiterreichen), `points`, `statistics`,
`details`, `notes`, `geometry`, `problem`.

### `wunschliste(source, ...)`

| Parameter | Typ | Standard | Beschreibung |
|-----------|-----|---------|--------------|
| `delimiter` | `auto`/`str` | `auto` | Spaltentrenner; `auto` erkennt `\|`, `;`, Tabulator oder `,` |
| `header-row` | `auto`/`bool` | `auto` | Erste Zeile überspringen; `auto` erkennt eine Kopfzeile an „Name" |
| `seat-count` | `none`/`int` | `none` | Anzahl Sitzplätze zur Gegenprüfung |
| `max-wishes` | `int` | `3` | Wünsche je Schüler; überzählige werden verworfen |
| `strict` | `bool` | `true` | Bei unbekannten oder mehrdeutigen Namen abbrechen |

Rückgabe: `(students:, notes:)`; je Schüler `name`, `position: (depth:, side:)`,
`position-avoided`, `wishes`, `rejections`. Die Zonen heißen dort `"front"`,
`"middle"`, `"back"`, `"left"`, `"right"`.

## Hinweise

- Bausteine heißen deutsch (`sitzplan`, `sitzordnung`, `wunschliste`), Parameter und ihre Werte englisch.
  Das Textbild und die Wunschliste sind Daten und bleiben deutsch.
- Steht `cell-width` oder `cell-height` auf `auto`, richten sich die Felder nach den Namen; dann zeichnet
  das Paket einfache Kästchen ohne Tischplatte und runde Ecken.
- Gleicher `seed` ergibt immer denselben Plan.
- Die Zonen `vorne`/`mitte`/`hinten` und `links`/`mitte`/`rechts` gelten für den
  **Gruppentisch als Ganzes**, nicht für einzelne Sitzreihen.
- Links und rechts sind aus Schülersicht gemeint (Blick nach vorne).
- Bei nur zwei Tischreihen gibt es kein „mitte“; solche Wünsche weist der Bericht
  als nicht erfüllbar aus.

### Seed oder Budget?

Der Seed wirkt nur so stark, wie das Budget klein ist. Das Verfahren liefert das
Beste aus `attempts` Startplänen; wie gut dieses Beste ausfällt, schwankt bei
wenigen Versuchen deutlich und bei vielen kaum noch. An einer 30er-Klasse über
sechs Seeds gemessen (Spanne zwischen bestem und schlechtestem Seed):

| Versuche | Spanne |
|---|---|
| 20 | 7,8 Punkte |
| 200 | 1,9 Punkte |
| 2000 | 0,6 Punkte |

Mehr Versuche sind also der verlässliche Hebel, nicht das Durchprobieren von
Seeds — dafür reicht die Voreinstellung `quality: "thorough"`. Verschiedene
Seeds sind dann noch nützlich, um mehrere *gleich gute* Vorschläge
nebeneinanderzulegen.

Die Versuche einzeln neu zu seeden bringt übrigens nichts: der Zufallsstrom läuft
ohnehin durch alle Versuche hindurch, jeder bekommt also frische Zahlen.

## Lizenz

MIT, siehe `LICENSE`.
