# mm-raster

_Draw squared, dotted and lined writing areas and coordinate grids._

Mit mm-raster setzt du karierte, linierte und punktierte Schreibfelder,
Millimeterpapier und Koordinatensysteme in deine Arbeitsblätter,
Klassenarbeiten und Klausurbögen: für Rechnungen, Skizzen, Graphen,
Begründungen oder Kopfzeilen wie Name und Datum. Du gibst die Zeilenzahl oder
die Höhe an, und das Feld passt sich der Seitenbreite an. Felder können sich
auch den freien Platz der Seite teilen, sodass jede Aufgabe genau so viel Raum
bekommt, wie noch übrig ist.

![Ein kariertes Feld mit vier Zeilen unter der Aufforderung "Rechne und schreibe auf" und ein liniertes Feld mit drei Zeilen unter "Begründe in ganzen Sätzen"](assets/bild-1.png)

## Schnellstart

```typ
#import "@preview/mm-raster:0.5.0": kariert, liniert

Rechne und schreibe auf:
#kariert(4)
Begründe in ganzen Sätzen:
#liniert(3)
```

Die Zahl vorn ist die Zeilenzahl. Ohne Angabe entsteht ein Feld mit einer Zeile.

## Weitere Beispiele

### Feste Höhe und Breite

Mit `height` legst du die Höhe fest, mit `columns` die Breite in Kästchen. Die
Größe eines Kästchens stellst du mit `grid-size` ein.

```typ
#import "@preview/mm-raster:0.5.0": kariert

#kariert(height: 2cm, columns: 12)
#kariert(3, columns: 8, grid-size: 0.7cm)
```

![Zwei karierte Felder: oben vier Zeilen mit zwölf Kästchen Breite, darunter drei Zeilen mit acht größeren Kästchen](assets/bild-2.png)

### Linierte Felder mit Beschriftung

Mit `items` stehen Beschriftungen wie "Name:" direkt auf den Linien. Die
Zeilenzahl ergibt sich dann aus der Zahl der Beschriftungen.

```typ
#import "@preview/mm-raster:0.5.0": liniert

#liniert(
  items: ([Name:], [Datum:], [Klasse:]),
)
Notizen:
#liniert(2, line-height: 1.2cm)
```

![Drei Linien mit den Beschriftungen Name, Datum und Klasse und darunter zwei weitere Linien unter "Notizen"](assets/bild-3.png)

### Felder, die sich den freien Platz teilen

Mit einem Anteil wie `1fr` oder `2fr` als Höhe teilen sich mehrere Felder den
Platz, der auf der Seite übrig bleibt. Hier bekommt die zweite Aufgabe doppelt
so viel Platz wie die erste.

```typ
#import "@preview/mm-raster:0.5.0": kariert, liniert

#set page(height: 12cm)
Erste Aufgabe
#kariert(1fr)
Zweite Aufgabe
#liniert(2fr)
```

![Eine Seite mit zwei Aufgaben: ein kariertes Feld für die erste und ein doppelt so hohes liniertes Feld für die zweite Aufgabe](assets/bild-4.png)

### Text und Zeichnungen im Raster

Mit `overlay` steht eine Aufgabenstellung oben links im Raster. Mit
`annotations` zeichnest du zusätzlich Linien oder Beschriftungen hinein, etwa
für Musterlösungen. Die Einheit ist dabei ein Kästchen. Gezeichnet wird mit
CeTZ (`@preview/cetz`), das beim ersten Import automatisch geladen wird.

```typ
#import "@preview/mm-raster:0.5.0": kariert
#import "@preview/cetz:0.4.2": draw

#kariert(
  5,
  columns: 16,
  overlay: [Verbinde A und B.],
  annotations: {
    draw.line((2, 1), (10, 3), stroke: black)
    draw.content((2, 1), [A], anchor: "north-east", padding: 0.1)
    draw.content((10, 3), [B], anchor: "south-west", padding: 0.1)
  },
)
```

![Ein kariertes Feld mit der Aufgabe "Verbinde A und B" und einer eingezeichneten Strecke zwischen den Punkten A und B](assets/bild-5.png)

### Linierte Felder mit Rand, Zeilennummern und Schreiblinien

Mit `margin: true` steht links eine senkrechte Randlinie (2 cm vom Rand; eine
Länge wie `margin: 3cm` stellt den Abstand ein). Mit `numbered: true` stehen
Zeilennummern am Rand, von oben gezählt. Mit `style: "schreiblinien"` bekommt
jede Zeile drei Hilfslinien zum Schreibenlernen: Grundlinie, gestrichelte
Mittellinie und helle Oberlinie.

```typ
#import "@preview/mm-raster:0.5.0": liniert

#liniert(3, margin: true, numbered: true)
#liniert(2, style: "schreiblinien", line-height: 1.2cm)
```

![Drei Linien mit roter Randlinie und den Zeilennummern 1 bis 3 am Rand](assets/bild-10.png)

![Zwei Schreiblinien-Zeilen mit Grundlinie, gestrichelter Mittellinie und heller Oberlinie](assets/bild-11.png)

### Punktraster

`punktiert` setzt Punkte im Abstand `grid-size` statt Linien, gut für
Skizzen, Netze und Figuren. Die Optionen entsprechen denen von `kariert`;
zusätzlich stellt `dot-size` die Punktgröße und `stroke` die Farbe der Punkte
ein. Auch hier teilt `punktiert(1fr)` sich den freien Platz der Seite.

```typ
#import "@preview/mm-raster:0.5.0": punktiert

Skizziere das Netz eines Würfels:
#punktiert(6)
```

![Ein Punktraster mit sechs Zeilen unter der Aufforderung "Skizziere das Netz eines Würfels"](assets/bild-6.png)

### Millimeterpapier

`millimeter` zeichnet feine Linien im Abstand von 1 mm, kräftigere bei 5 mm
und 1 cm. Die Zahl vorn ist die Höhe in Zentimetern; mit `height` und `width`
legst du Längen fest, `stroke` ändert die Farbe. In `annotations` ist die
Einheit ein Zentimeter. `millimeter(1fr)` teilt sich den freien Platz.

```typ
#import "@preview/mm-raster:0.5.0": millimeter
#import "@preview/cetz:0.4.2": draw

Zeichne die Strecke von A nach B und miss sie:
#millimeter(
  4,
  annotations: {
    draw.line((1, 1), (6.4, 2.9), stroke: black)
    draw.content((1, 1), [A], anchor: "north-east", padding: 0.1)
    draw.content((6.4, 2.9), [B], anchor: "south-west", padding: 0.1)
  },
)
```

![Millimeterpapier mit einer eingezeichneten Strecke zwischen den Punkten A und B](assets/bild-7.png)

### Koordinatensystem

`koordinatensystem` zeichnet ein Gitter mit Achsen, Pfeilen, Zahlen und
Beschriftungen wie auf einem Arbeitsblatt. Mit `x-range` und `y-range` legst du
die Bereiche fest, mit `unit-size` die Länge einer Einheit (ein Gitterkästchen).
Die Achsen kreuzen sich im Nullpunkt, liegt er nicht im Bereich, am Rand.

```typ
#import "@preview/mm-raster:0.5.0": koordinatensystem

#koordinatensystem(x-range: (-3, 6), y-range: (-2, 5), unit-size: 0.8cm)
```

![Ein Koordinatensystem mit Gitter, Achsen, Pfeilen und Zahlen von minus drei bis sechs und von minus zwei bis fünf](assets/bild-8.png)

Mit `x-label` und `y-label` beschriftest du die Achsen. `ticks: false` lässt
die Zahlen weg, `grid: false` das Gitter, `arrows: false` die Pfeilspitzen;
`grid-step` und `tick-step` stellen den Abstand von Gitterlinien und Zahlen
ein. In `annotations` ist die Einheit eine Einheit der Achsen, so zeichnest du
zum Beispiel Graphen für eine Musterlösung:

```typ
#import "@preview/mm-raster:0.5.0": koordinatensystem
#import "@preview/cetz:0.4.2": draw

#koordinatensystem(
  x-range: (-3, 3),
  y-range: (-3, 4),
  unit-size: 0.8cm,
  y-label: $f(x)$,
  annotations: {
    let punkte = range(-24, 25).map(i => (i / 8, 0.5 * calc.pow(i / 8, 2) - 1.5))
    draw.line(..punkte, stroke: rgb("#2060C0") + 1.2pt)
  },
)
```

![Ein Koordinatensystem mit dem Graphen einer nach oben geöffneten Parabel, die die x-Achse bei etwa plus und minus 1,7 schneidet](assets/bild-9.png)

Soll sich das Koordinatensystem nach dem Platz richten, schreibst du `auto` als
größten Wert: `x-range: (0, auto)` füllt die Textbreite oder die Breite aus
`width`. In der Höhe gehört zu `y-range: (0, auto)` immer eine Angabe in
`height`, zum Beispiel `height: 8cm` oder `height: 1fr` für den freien Platz der
Seite; ohne sie wird das Koordinatensystem rund 5 cm hoch. Lässt du bei `width`
oder `height` den Bereich ganz weg, liegt die 0 möglichst in der Mitte.

Stehen die Zahlen bei kleinem `unit-size` zu dicht, hilft ein größerer
`tick-step`, zum Beispiel `tick-step: 2`.

### Seitenumbruch und Breite

Ein Feld bricht nicht um: Passt es nicht mehr auf die Seite, rückt es als Ganzes
auf die nächste. Ein Feld, das höher ist als eine Seite, wird unten
abgeschnitten, ohne dass Typst warnt. Für mehrere Seiten setzt du deshalb mehrere
Felder oder füllst jede Seite mit `kariert(1fr)`.

Ohne Angabe der Breite besteht ein Raster aus so vielen ganzen Kästchen, wie in
die Textbreite passen. Auf Seiten mit `width: auto` gibt es keine Textbreite, dort
brauchen die Felder `columns` oder `width`.

## Funktionen und Optionen

| Funktion | Zweck |
| --- | --- |
| `kariert(zeilen, ..)` | Kariertes Feld; Zeilenzahl vorn, ohne Angabe eine Zeile |
| `liniert(zeilen, ..)` | Liniertes Feld; Zeilenzahl vorn, ohne Angabe eine Zeile |
| `punktiert(zeilen, ..)` | Punktraster; Zeilenzahl vorn, ohne Angabe eine Zeile |
| `millimeter(höhe, ..)` | Millimeterpapier; Höhe in Zentimetern vorn, ohne Angabe 5 cm |
| `koordinatensystem(..)` | Koordinatensystem mit Gitter, Achsen, Zahlen und Beschriftung |
| `flex-area(höhe, zeichnen)` | Eigenes flexibles Feld: `höhe` ist ein Anteil wie `1fr`, `zeichnen` bekommt die tatsächliche Höhe und gibt den Inhalt zurück |
| `is-flex-area(inhalt)` | Prüft, ob etwas ein flexibles Feld ist (`true` oder `false`) |

Die wichtigsten Optionen von `kariert`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `columns` | Breite in Kästchen (nicht zusammen mit `width`) | ganze Kästchen in der verfügbaren Breite |
| `width` | Breite als Länge (nicht zusammen mit `columns`) | wie bei `columns` |
| `height` | feste Höhe statt der Zeilenzahl | aus der Zeilenzahl |
| `grid-size` | Kantenlänge eines Kästchens | `0.5cm` |
| `items`, `item-rows` | Beschriftungen im Raster und Kästchen je Beschriftung | keine, `2` |
| `overlay` | Inhalt oben links über dem Raster | keiner |
| `annotations` | CeTZ-Zeichnung über dem Raster | keine |
| `stroke` | Stil der Gitterlinien | helles Grau |
| `fill` | Hintergrund des Felds | weiß |

Die wichtigsten Optionen von `liniert`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `width` | Breite des Felds | verfügbare Breite |
| `line-height` | Höhe einer Zeile | `1cm` |
| `items`, `item-rows` | Beschriftungen auf den Linien und Zeilen je Beschriftung (nicht zusammen mit `1fr`) | keine, `1` |
| `stroke` | Stil der Linien | helles Grau |
| `style` | `"plain"` (einfache Linien) oder `"schreiblinien"` (Lineatur mit Mittellinie) | `"plain"` |
| `margin` | senkrechte Randlinie: `true` (2 cm), eine Länge oder `false` | `false` |
| `numbered` | Zeilennummern am Rand | `false` |

Die wichtigsten Optionen von `punktiert` (zusätzlich zu den Optionen von
`kariert` bis auf `stroke`, das hier die Farbe der Punkte bestimmt):

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `grid-size` | Abstand der Punkte | `0.5cm` |
| `dot-size` | Durchmesser eines Punkts | `1.2pt` |
| `stroke` | Farbe der Punkte | dunkles Grau |

Die wichtigsten Optionen von `millimeter`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `width` | Breite des Papiers | verfügbare Breite |
| `height` | feste Höhe statt der Zentimeterzahl | aus der Zahl vorn |
| `stroke` | Farbe der Linien (die feinen sind heller) | Orange |
| `overlay`, `annotations`, `fill` | Text oben links, Zeichnung (Einheit 1 cm), Hintergrund | keine, keine, weiß |

Die wichtigsten Optionen von `koordinatensystem`:

| Option | Bedeutung | Vorgabe |
| --- | --- | --- |
| `x-range`, `y-range` | Bereich der Achse als `(min, max)`; `max` darf `auto` sein | `(-5, 5)`, mit `width` oder `height` um 0 herum |
| `unit-size` | Länge einer Einheit (ein Gitterkästchen) | `1cm` |
| `width`, `height` | Breite und Höhe; bestimmen den Bereich, `height: 1fr` macht das Feld flexibel | aus dem Bereich |
| `x-label`, `y-label` | Beschriftung der Achsen | `x`, `y` |
| `ticks`, `tick-step` | Zahlen an den Achsen und ihr Abstand | an, `1` |
| `grid`, `grid-step` | Gitter und sein Abstand | an, `1` |
| `arrows` | Pfeilspitzen an den Achsen | an |
| `annotations` | CeTZ-Zeichnung (Einheit der Achsen) | keine |
| `stroke`, `axis-stroke`, `fill` | Stil von Gitter und Achsen, Hintergrund | Grau, schwarz, keiner |

Bei falschen Angaben, zum Beispiel einer Zeilenzahl zusammen mit `height`,
bricht das Paket mit einer verständlichen Meldung ab.

## Schriften

Das Paket bringt keine Schriften mit. Beschriftungen und Aufgabentexte nutzen
die Schrift deines Dokuments, die Bilder oben zeigen die Typst-Standardschrift.
Wenn du in deinem Dokument eine Schrift einstellst, die auf dem Rechner fehlt,
meldet Typst "unknown font family" und nimmt eine Ersatzschrift. Das ist nur
eine Warnung und ändert nichts an den Rastern.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
