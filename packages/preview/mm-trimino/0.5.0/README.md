# mm-trimino

*Create triangle and domino matching games with cut sheets.*

Mit `mm-trimino` machen Sie aus einer Liste von Paaren ein Legespiel: Aufgabe und
Lösung, Bruch und Prozent, Vokabel und Übersetzung. Das Paket setzt die Paare auf
dreieckige Kärtchen, die zu einer Figur passen, oder auf Dominos, die eine Kette ergeben.
Sie bekommen beides fertig zum Drucken: das Lösungsbild für die Lehrkraft und den
Schnittbogen mit gemischten, gedrehten Kärtchen.

![Lösungsbild und Schnittbogen eines Triminos zu Brüchen und Prozenten: ein großes Dreieck aus neun Kärtchen, daneben dieselben Kärtchen gemischt](assets/trimino.png)

## Trimino

```typ
#import "@preview/mm-trimino:0.5.0": trimino

#set page(paper: "a4", margin: 1.5cm)

#trimino(title: [Einmaleins], pairs: (
  ([3 · 4], [12]), ([6 · 7], [42]), ([8 · 8], [64]),
  ([9 · 3], [27]), ([7 · 5], [35]), ([4 · 9], [36]),
))
```

Die Form (Dreieck, Sechseck, Stern, Raute, Trapez, Streifen) wählt das Paket nach der
Zahl der Paare; `trimino-shapes(9)` nennt die möglichen, `shape` legt eine fest. Mit
`distractors` stehen auf den Außenkanten Ablenker, die zu nichts passen.

Mit `corners: "wheel"` kontrolliert sich die Klasse selbst: Die Spitzen tragen sechs Farben,
dazu Würfelaugen. Liegt alles richtig, kommt in keinem Kreis eine Farbe doppelt vor.

![Lösungsbild mit farbigen Spitzen und Würfelaugen zur Selbstkontrolle](assets/trimino-loesung.png)

## Domino

```typ
#import "@preview/mm-trimino:0.5.0": domino

#set page(paper: "a4", margin: 1.5cm)

#domino(title: [Summenregel], tags: ([$f'(x)$], [$f(x)$]), pairs: (
  ([$x^5 + x^(-3)$], [$5x^4 - 3/x^4$]),
  ([$x^7 - x^3$], [$7x^6 - 3x^2$]),
  ([$x^2 + x^(-5)$], [$2x - 5/x^6$]),
))
```

![Domino-Kette mit Graphen von Funktionen und ihren Ableitungen, von Start bis Ende gelegt](assets/domino-kette.png)

Die Kette läuft als Treppe von Start bis Ende. Mit `layout: "stack"` liegen die Dominos
untereinander, und mit `back: true` ergeben die Rückseiten ein Lösungswort (`word`).

## Gestaltung

![Dasselbe Trimino in den sieben Themes](assets/themes-trimino.png)

![Dasselbe Domino in den sieben Themes](assets/themes-domino.png)

Sieben Themes: drei klassische und vier, die zu den Themes von
`mm-arbeitsblatt` passen (gleiche Schriften und Motive, Akzent in der
Fachfarbe Mathematik). Jedes gestaltet Kärtchen, Kopf, Dominos und Rückseite.
Die Funktionscodes bleiben in allen gleich: Eckspitzen zur Selbstkontrolle
(`corners: "wheel"`: sechs Farben plus 1–6 Würfelaugen), Anlegerahmen der
Dominos (Lösung dünn und rund, Aufgabe kräftig und eckig, deutlicher
Helligkeitsabstand). Farbe gehört zum Rahmen, nicht zum Inhalt: Graphen in
Tinte zeichnen.

| `theme` | Zweck |
|---|---|
| `"riso"` (Standard) | Pastell je Kärtchen, weiße Felder mit Haarlinie, zweifarbige Drachen in den Ecken; Rückseite creme mit Pastellkonfetti und buntem Schriftzug |
| `"klar"` | schwarz-weiß, kopierfest, ab Klasse 9; Grauleiter mit Augen |
| `"leiste"` | violette Leiste an jeder Kante, Beschriftungen darin |
| `"atlas"` | wie ein modernes Schulbuch: Kärtchen in der Fachfarbe getönt, weiße runde Felder, Titelband mit Kreisen (Source Sans 3) |
| `"skizze"` | verspielt für die Unterstufe: Kreidetöne, gestrichelte Felder, Titel auf Klebeband (Playpen Sans) |
| `"labor"` | technisch für MINT: Haarlinien, Messskalen, Fira Code für Nummern, Millimeterpapier auf der Rückseite |
| `"kontur"` | plakativ: dicke schwarze Umrisse, harte Schatten in der Akzentfarbe, Futura-Versalien |

Ein Dictionary ändert einzelne Schlüssel,
mit `base` auch eines anderen Themes als `"riso"`; Werte dürfen Funktionen
der Akzentfarbe sein: `theme: (base: "atlas", accent: rgb("#d4572a"))`.

Theme-Schlüssel (Auswahl): `font` (`"serifenlos"`, `"klassisch"`,
`"libertinus"`, `"stix"`, ein Name oder `auto`), `math` (Matheschrift des
Dokuments – Typst kann sie nicht abfragen), `fill`, `field`, `field-stroke`,
`answer`, `task`, `accent`, `corner-mark` (`"arc"`, `"kite"`, `"triangle"`,
`"dot"`, `"ticks"`, `none`), `label` (`"field"`, `"plain"`, `"pill"`,
`"outline"`, `"tab"`), `tip`, `pips`, `wheel` (`auto`, `none` oder sechs
Farben), `head`, `back-style`, `wordmark`, `divider`, `shadow`, `chrome`,
`display`, `code`. Die vollständige Liste nennt die
Fehlermeldung zu einem unbekannten Schlüssel.

Beschriftungen stehen standardmäßig in Fira Sans mit Fira Math (New Computer
Modern nur mit `font: "klassisch"` oder wenn das Dokument sie setzt). Mathe
steht immer in Fira Math.

## Drucken und Schneiden

Gut geeignet sind 120–160 g/m² schweres Papier (im Druckertreiber „dickes Papier“ für den
Duplexdruck) und matte Laminierfolie (80–125 µm). `back: true` setzt Rückseiten,
`copies: 8` acht Sätze für die Klasse, `cut-marks: true` Schnittmarken. Für einen
Schneideplotter legt `trimino-cut-file` die Schnittdaten als `.json` oder `.svg` ab.

## Funktionen im Überblick

| Funktion | Zweck |
|---|---|
| `trimino(pairs: (), shape: auto, shape-size: auto, distractors: (), color: auto, seed: 1, side: 6cm, title: none, solution: true, cards: true, number: true, theme: auto, corners: true, label-size: auto, back: false, copies: 1, first-copy: 1, cut-marks: false)` | setzt Lösungsbild und Schnittbogen |
| `domino(pairs: (), layout: "chain", word: auto, loop: false, start: [Start], end: [Ende], tags: none, seed: 1, color: auto, side: 3.5cm, title: none, solution: true, cards: true, theme: auto, label-size: auto, back: false, copies: 1, first-copy: 1, cut-marks: false)` | setzt ein Domino als Kette (zufällige Treppe, Anlegerahmen) oder Stapel (Lösungswort auf der Rückseite) |
| `trimino-cut-file(path)` | legt die Schnittvorlage als `.json` oder `.svg` in ein Bündel |
| `trimino-shapes(count)` | listet die Formen für eine Zahl von Paaren |

Beispiele liegen im Repository unter `examples/`: `brueche-prozente.typ`,
`summenregel-domino.typ` und `graphen-domino.typ`.

## Schriften

Das Paket enthält keine Schriftdateien. Die Themes nennen ihre Wunschschriften
(`atlas` Source Sans 3, `skizze` SF Pro Rounded und Playpen Sans, `labor` Fira
Code, `kontur` Helvetica Neue und Futura); fehlt eine, steht die nächste in der
Liste: Fira Sans, Lato, PT Sans, zuletzt New Computer Modern, das Typst
mitbringt. Empfohlen und frei verfügbar sind Fira Sans, Fira Math und Fira
Code. Sind sie nicht installiert, meldet Typst Warnungen „unknown font
family“, der Satz gelingt trotzdem.

## Lizenz

MIT, siehe `LICENSE`.
