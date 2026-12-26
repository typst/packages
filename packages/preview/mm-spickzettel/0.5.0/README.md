# mm-spickzettel

*Lay out dense cheat sheets as grids of topic boxes.*

Mit `mm-spickzettel` setzen Sie Übersichten, Merkblätter und Spickzettel als dichtes Raster aus Themenboxen: ein dunkler Reiter mit dem Titel, darunter Zellen mit heller Überschriftenleiste, feine graue Linien dazwischen. Fünf Themen und ein Schwarz-Weiß-Modus ändern das Aussehen, ohne dass Sie den Inhalt anfassen. Jede Zelle ist so hoch wie ihr Inhalt, eine Zelle darf mit `1fr` den Rest füllen, und hat sie mehr Platz als nötig, steht ihr Inhalt senkrecht **mittig**. So passt eine ganze Unterrichtsreihe auf ein A3-Blatt, ohne dass leere Streifen am unteren Zellenrand hängen.

Aus **einem** Quelltext entstehen drei Fassungen: das volle Blatt für die Lehrkraft, ein Lückenblatt (einzelne Stellen sind verdeckt, an ihrer Stelle steht eine Linie) und ein leeres Blatt, das nur das Gerüst zeigt. Gedacht ist das Paket für Lehrkräfte, die ihr Material in Typst setzen.

![Analysis für die Einführungsphase: Potenzfunktionen, ganzrationale Funktionen, Ableitungen und Untersuchen von Funktionen mit Graphen zu f, f′ und f″](assets/beispiel-analysis-einfuehrungsphase.png)

Das Bild zeigt die Analysis der Einführungsphase (Jahrgang 11) auf A3 quer. Der Quelltext liegt im Repository unter `examples/analysis-einfuehrungsphase.typ`; weitere fertige Bögen stehen unter [Beispielbögen](#beispielbögen).

## Schnellstart

`summify` richtet das Blatt ein, `beside` stellt Boxen nebeneinander, `topic` ist eine Box mit Titelreiter, `cell` eine Zelle darin. Mehrere Zellen stehen einfach untereinander.

![Zwei Themenboxen nebeneinander, Kinematik und Dynamik, mit je zwei Zellen und Formeln](assets/schnellstart.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")
#show: summify.with(title: [Physik – Mechanik], paper: "a6")

#beside[
  #topic(title: [Kinematik])[
    #cell(title: [Gleichförmige Bewegung])[$s = v dot t$]
    #cell(title: [Beschleunigte Bewegung])[$s = 1/2 a t^2$]
    #cell(title: [Geschwindigkeit])[$v = a dot t$]
  ]
][
  #topic(title: [Dynamik])[
    #cell(title: [Kraft])[$F = m dot a$]
    #cell(title: [Impuls])[$p = m dot v$]
    #cell(title: [Wechselwirkung])[Actio = Reactio]
  ]
]
```

Ohne Angabe ist das Blatt A3 quer. `paper` und `landscape` wählen ein anderes Format; hier ist es A6 quer, damit das Beispiel kompakt bleibt. Mit `#set text(lang: "de")` trennt Typst die Wörter nach deutschen Regeln. Das Paket trennt sparsam, nur wo sonst große Lücken entstünden. Noch seltener trennt es mit `#set text(costs: (hyphenation: 6000%))` hinter `#show: summify.with(…)`.

## Aufbau eines Blatts

Das Blatt ist ein Raster. `beside` ordnet Boxen **nebeneinander** an, `below` **untereinander**; beide lassen sich verschachteln. `ratios` verteilt den Platz wie `columns` und `rows` bei `grid`: Längen (`4cm`), Bruchteile (`2fr`) oder `auto`.

![Drei Boxen: oben eine breite und eine schmale nebeneinander, unten eine Box mit zwei Spalten, die erste 3 cm breit](assets/aufbau.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Aufbau], paper: "a5")

#below(ratios: (2fr, 1fr))[
  #beside(ratios: (2fr, 1fr))[
    #topic(title: [Breit])[#cell[Zwei Drittel der Breite.]]
  ][
    #topic(title: [Schmal])[#cell[Ein Drittel.]]
  ]
][
  #topic(title: [Spalten mit Linien])[
    #cell-columns(ratios: (3cm, 1fr))[
      #cell(title: [3 cm])[fest]
    ][
      #cell(title: [Rest])[füllt die Breite]
    ]
  ]
]
```

| Anordnung | Richtung | Linien dazwischen | Standard für `ratios` |
| --- | --- | --- | --- |
| `beside` | Boxen nebeneinander | nein | alle gleich breit |
| `below` | Boxen untereinander | nein | alle gleich hoch (`1fr`) |
| `cell-columns` | Zellen nebeneinander | ja | alle gleich breit |
| `cell-rows` | Zellen untereinander | ja | alle `auto` |
| `cell-grid` | beides, mit `direction` | mit `dividers` | wie die Richtung |

### Höhen: `auto` und `1fr`

Zellen in `cell-rows` sind **so hoch wie ihr Inhalt** (`auto`). Eine Zelle mit `1fr` füllt den Rest der Box; ist ihr Inhalt niedriger, steht er dort **senkrecht mittig**. Das ist die Voreinstellung (`valign: horizon`); `valign: top` setzt den Inhalt oben an, `valign: bottom` unten. Dasselbe gilt in Spalten: stehen Zellen in `cell-columns` nebeneinander, wird die niedrigere Zelle neben der höheren mittig gesetzt.

![Eine Box mit drei Zellen: zwei so hoch wie ihr Inhalt, die dritte füllt den Rest der Box und trägt ihren Inhalt in der Mitte, daneben eine Zeile mit Zellen, die oben, mittig und unten ausgerichtet sind](assets/hoehen.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Höhen], paper: "a6")

#topic(title: [auto und 1fr])[
  #cell-rows(ratios: (auto, auto, 1fr))[
    #cell(title: [auto])[Nur so hoch wie der Inhalt.]
  ][
    #cell(title: [auto])[Auch.]
  ][
    #cell-columns[
      #cell(title: [mittig])[Voreinstellung]
    ][
      #cell(title: [oben], valign: top)[mit `valign: top`]
    ][
      #cell(title: [unten], valign: bottom)[mit `valign: bottom`]
    ]
  ]
]
```

Für Spalten gilt dasselbe in der Höhe: `cell-columns` füllt standardmäßig die ganze Höhe, damit die Trennlinien bis zum unteren Rand reichen. Soll eine Spaltenreihe nur so hoch sein wie ihr Inhalt, steht `height: auto` dabei; das braucht man in einer `auto`-Zeile von `cell-rows`. Die Spalten der Reihe sind dann so hoch wie die höchste, und der niedrigere Inhalt steht mittig; `1fr`-Zeilen darin nehmen ihre natürliche Höhe an. Dasselbe gilt für `topic(height: auto)` in einer `auto`-Zeile von `below`, denn eine Box füllt sonst den Platz, den ihr das Raster gibt.

**Wo die Mitte wirkt.** Die senkrechte Ausrichtung braucht eine Zeile oder Spalte mit bestimmter Höhe: `1fr`, eine Länge oder die Höhe einer Spaltenreihe. In einer `auto`-Zeile ist die Zelle ohnehin so hoch wie ihr Inhalt; nur neben einer höheren Zelle derselben Spaltenreihe bleibt etwas zu verteilen. Mehrere `cell` und `section`, die ohne Anordnung direkt in einer `topic` stehen, werden einfach untereinander gestapelt und beginnen oben; wer sie mittig haben will, setzt sie in `cell-rows` oder `cell-columns`. Enthält eine lose Zelle selbst `1fr`-Zeilen oder Spalten, füllt die letzte solche Zelle den Rest der Box.

**Text ohne `cell`.** Steht in einer Anordnung bloßer Text statt einer `cell`, bekommt er denselben Innenabstand wie eine Zelle. Ein `rect` oder eine andere Fläche reicht weiterhin bis an die Linien.

### Freien Platz nutzen

Schrift und Zeilenabstand sind auf dem ganzen Blatt gleich; das Paket skaliert sie nie. Bleibt in einer Zelle trotzdem Platz übrig, gibt es drei Wege, ihn zu nutzen:

1. **Mittig lassen** (Voreinstellung). Der Leerraum verteilt sich gleichmäßig über und unter den Inhalt.
2. **`spread`** (Vorgabe, mit `spread: false` abschaltbar): Der überschüssige Platz wird zwischen den Absätzen und Blöcken einer Zelle verteilt. Der Abstand wächst bis höchstens `2em` (mit `spread: 1.5em` eine eigene Obergrenze); bleibt dann noch Platz, steht der Inhalt mittig. Das lohnt sich bei Zellen mit mehreren Absätzen, Formeln und Grafiken untereinander, nicht bei Zellen mit einem einzigen Block. Eine Zelle, die selbst ein Raster mit `1fr`-Zeilen enthält, füllt sich selbst; dort `spread: false` setzen.
3. **Den Aufbau ändern**: Zeilen mit `auto` statt `1fr`, die Spalten anders aufteilen, eine zusätzliche Zelle einfügen (zum Beispiel einen Merkkasten) oder eine Grafik größer zeichnen. Auf Grafiken (zum Beispiel CeTZ mit fester `length`) wirkt `spread` nicht, sie behalten ihre Größe.

`spread` steht an drei Stellen: `summify(spread: …)` gilt für das ganze Blatt, `topic(spread: …)` für eine Box, `cell(spread: …)` für eine Zelle; die engere Stelle gewinnt.

![Eine Zelle mit drei farbigen Balken und Text: im ersten Bild stehen die Blöcke dicht beieinander, im zweiten mit spread auseinandergezogen](assets/spread.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")
#show: summify.with(title: [spread], paper: "a6")

#topic(title: [Ohne und mit spread])[
  #cell-columns[
    #cell(title: [ohne], spread: false)[
      #rect(width: 100%, height: 5mm, fill: red)
      Text zwischen den Balken.
      #rect(width: 100%, height: 5mm, fill: blue)
    ]
  ][
    #cell(title: [mit spread], spread: true)[
      #rect(width: 100%, height: 5mm, fill: red)
      Text zwischen den Balken.
      #rect(width: 100%, height: 5mm, fill: blue)
    ]
  ]
]
```

Die drei Fassungen (voll, Lücken, leer) bleiben deckungsgleich: `spread` misst auch verdeckten Inhalt, deshalb sitzen alle Abstände in jeder Fassung an derselben Stelle.

Im Beispiel `examples/analytische-geometrie.typ` zeigt `--input stil=a` bis `e` fünf Wege nebeneinander: `a` nur mittig, `b` mit `spread`, `c` mit einer zusätzlichen Zelle, `d` mit größeren Grafiken, `e` alles zusammen (Vorgabe des Beispiels).

### Zu voller Inhalt wird abgeschnitten

Eine Themenbox hat eine feste Höhe und beschneidet ihren Inhalt am Rand (`clip`). Ist der Inhalt höher als die Box, fehlt der Rest **ohne Warnung**: Typst kennt keine Warnfunktion, die ein Paket auslösen könnte. Abgeschnitten wird unten; die Zellen davor bleiben vollständig. Nur eine mittig gesetzte Zelle in einer `1fr`-Zeile, die selbst zu voll ist, verliert oben und unten etwas; mit `valign: top` fehlt auch dort nur der untere Teil. Mit `summify(mark-overflow: true)` umrandet das Paket jede betroffene Box rot und schreibt „Inhalt zu lang“ unten rechts hinein. Dasselbe gilt für eine einzelne Zelle in einer Zeile oder Spalte mit bestimmter Höhe, etwa eine zu volle `1fr`-Zelle, auch wenn die Box insgesamt reicht. Zum Überprüfen einschalten, vor dem Druck wieder weglassen: Die Prüfung misst jede Box und jede Zelle ein zweites Mal und verlängert das Kompilieren etwas.

![Zwei Boxen nebeneinander: die linke mit zu viel Text ist rot umrandet und trägt den Vermerk Inhalt zu lang, die rechte passt](assets/ueberlauf.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Zu voll], paper: "a6", mark-overflow: true)

#beside[
  #topic(title: [Zu viel])[
    #cell-rows(ratios: (auto, 1fr))[
      #cell(title: [A])[#lorem(120)]
    ][
      #cell(title: [B])[#lorem(60)]
    ]
  ]
][
  #topic(title: [Passt])[#cell(title: [A])[kurz]]
]
```

## Zellen und Helfer

`cell` ist die Zelle: mit `title` bekommt sie eine Überschrift (in `"classic"` eine hellgraue Leiste), `align` und `valign` richten den Inhalt waagerecht und senkrecht aus (senkrecht mittig ist die Voreinstellung), `inset` ändert den Innenabstand, `spread` verteilt freien Platz zwischen den Blöcken. `section` setzt eine Überschriftenleiste allein, zum Beispiel über mehreren Zellen. Zellen müssen nicht in einer Anordnung stehen: mehrere `cell` und `section` untereinander in einer Box werden einfach gestapelt.

Fünf kleine Helfer decken typische Spickzettel-Inhalte ab:

| Helfer | Wirkung |
| --- | --- |
| `hl(farbe)[Begriff]` | Begriff farbig und fett hervorheben |
| `def[Begriff][Erklärung]` | Begriff fett, dann seine Erklärung |
| `example[…]` | Beispiel kursiv mit der Marke „z. B.“ |
| `note[…]` | Hinweis mit farbigem Balken |
| `blank[…]` | Stelle im Lückenblatt verdecken (siehe Lernmodus) |

![Eine Zelle mit farbig hervorgehobenem Begriff, einer Definition, einem Beispiel und einem Hinweis](assets/zellen.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")
#show: summify.with(title: [Zellen], paper: "a6")

#topic(title: [Wahrscheinlichkeit], accent: rgb("#2563eb"))[
  #cell(title: [Pfadregel])[
    Ein Pfad im Baumdiagramm ist ein #hl(red)[Ergebnis].
    #def[Pfadregel][Die Wahrscheinlichkeiten längs des Pfades werden multipliziert.]
    #example[$P("Pizza" inter "Mathe") = 0","305 dot 0","885$]
    #note(color: orange)[Nicht die Wahrscheinlichkeiten verschiedener Pfade multiplizieren.]
  ]
  #cell(title: [Summenregel], align: center)[$P(F) = P(E_1) + P(E_2)$]
]
```

## Lernmodus: Lückenblatt und leeres Blatt

Zwei Schalter von `summify` machen aus dem vollen Blatt ein Lernblatt. Der Platz bleibt in jedem Fall gleich groß, nichts verrutscht.

| Fassung | Aufruf | Wirkung |
| --- | --- | --- |
| voll | `summify(…)` | alles sichtbar |
| Lücken | `summify(answers: false)` | die mit `blank` markierten Stellen sind verdeckt |
| leer | `summify(visible: false)` | die Inhalte aller Zellen sind verdeckt, Titel und Leisten bleiben |

Verdeckter Inhalt steht **nicht mehr im Dokument**: Er ist weder zu sehen noch aus der PDF-Datei zu kopieren.

`blank` markiert die Stelle. Eine kurze Stelle mitten im Satz wird zu einer Linie in ihrer Breite, mit `block: true` wird ein ganzer Absatz zu einer linierten Fläche. Bilder und Grafiken bleiben im Lückenblatt stehen; sie verschwinden erst mit `visible: false`. Einzelne Zellen weichen mit `cell(visible: true)` oder `cell(visible: false)` vom Gesamtwert ab.

![Lückenblatt: die Formeln und der Satz sind durch Linien ersetzt, die Überschriften stehen](assets/lernmodus-luecken.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")
#show: summify.with(title: [Lückenblatt], paper: "a6", answers: false)

#topic(title: [Vektoren])[
  #cell(title: [Länge])[
    Die Länge von $arrow(v)$ ist #blank[$abs(arrow(v)) = sqrt(v_1^2 + v_2^2 + v_3^2)$].

    #blank(block: true)[Ein Vektor mit der Länge 1 heißt Einheitsvektor. Man erhält ihn, indem man den Vektor durch seine Länge teilt.]
  ]
]
```

Dasselbe Blatt mit `visible: false` zeigt nur noch das Gerüst, zum Beispiel für ein Blatt, das die Klasse von Grund auf selbst ausfüllt:

![Leeres Blatt: nur Titel, Reiter und Leiste sind sichtbar, die Zelle ist leer](assets/lernmodus-leer.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Leeres Blatt], paper: "a6", visible: false)

#topic(title: [Vektoren])[
  #cell(title: [Länge])[
    Die Länge von $arrow(v)$ ist $abs(arrow(v)) = sqrt(v_1^2 + v_2^2 + v_3^2)$.
  ]
]
```

Aus einer Quelle alle drei Fassungen zu erzeugen, geht am bequemsten mit einer Eingabe auf der Kommandozeile:

```typ
#import "@preview/mm-spickzettel:0.5.0": *

// typst compile --input variante=luecken blatt.typ
#let variante = sys.inputs.at("variante", default: "voll")

#show: summify.with(
  title: [Eine Quelle, drei Fassungen],
  paper: "a6",
  visible: variante != "leer",
  answers: variante == "voll",
)

#topic(title: [Quadrat])[
  #cell(title: [Flächeninhalt])[
    Der Flächeninhalt eines Quadrats ist #blank[$A = a^2$].
  ]
]
```

So entstehen aus `analytische-geometrie.typ` das volle Blatt, das Lückenblatt und das leere Blatt:

![Das Blatt Analytische Geometrie als Lückenblatt: Text und Formeln sind durch hellgraue Linien ersetzt, die Grafiken bleiben](assets/beispiel-luecken.png)

![Das Blatt Analytische Geometrie als leeres Blatt: nur Reiter, Leisten und Linien](assets/beispiel-leer.png)

## Themen

Ein Thema legt fest, wie ein Blatt aufgebaut ist, nicht nur, welche Farben es hat. Es gibt fünf: das Standardthema `"classic"`, seine frühere Fassung `"classic-legacy"` und drei mit eigenem Aufbau. In allen heben sich die Themenboxen, die Zellüberschriften und der Text durch Größe, Gewicht und Form voneinander ab, auch im Schwarz-Weiß-Modus; Schriftgröße und Zeilenabstand des Textes sind auf dem ganzen Blatt gleich.

| Thema | Aufbau | Wofür |
| --- | --- | --- |
| `"classic"` | dunkle Reiter, helle Zellleisten, feine graue Linien, Titel links | viel Inhalt, schlicht und sparsam im Druck (Standard) |
| `"classic-legacy"` | das frühere Classic: schwarze Linien, graue Leisten, Titel mittig, Formeln in New Computer Modern | vorhandene Blätter, die gleich aussehen sollen |
| `"kacheln"` | getönte Boxen mit großer Pille, jede in ihrer Farbe; jede Zelle eine weiße Karte mit Etikett | Übersicht mit mehreren Themen, die an der Farbe zu erkennen sein sollen |
| `"lehrbuch"` | dunkles Band je Thema, Themen (1) und Überschriften (1.1) durchnummeriert | Nachschlagen und Verweisen („siehe 2.4“), Schwarz-Weiß-Druck |
| `"heft"` | Karopapier, weiße Zettel mit Klebestreifen, Titel und Überschriften in Handschrift mit Textmarker, Freihandlinien | Lernzettel, der nach Schulheft aussieht |

Die Bilder zeigen denselben dichten Bogen auf A3 quer mit 8,3 bis 8,5 pt.

**`"classic"`** ist der schlichte Standard und braucht am wenigsten Farbe und Platz.

![classic: dunkle Reiter, helle Zellleisten, feine graue Linien](assets/thema-classic.png)

**`"kacheln"`** eignet sich, wenn man die Themen eines Blatts auf einen Blick an der Farbe finden soll.

![kacheln: drei getönte Boxen in Petrol, Indigo und Rostrot, jede Zelle eine weiße Karte mit Etikett](assets/thema-kacheln.png)

**`"lehrbuch"`** eignet sich zum Nachschlagen, weil jede Zelle eine Nummer hat, auf die man im Unterricht verweisen kann.

![lehrbuch: dunkelblaue Bänder mit Nummer, Nummernkästchen vor jeder Überschrift](assets/thema-lehrbuch.png)

**`"heft"`** eignet sich für Lernzettel und Blätter, die nahbar wirken sollen.

![heft: weiße Zettel mit Klebestreifen auf Karopapier, Überschriften in Handschrift auf orangem Textmarker](assets/thema-heft.png)

Das Thema wählt `summify(theme: "kacheln")`; mitten im Dokument wechselt es `set-theme`. Alle Beispielbögen nehmen es auf der Kommandozeile mit `--input theme=…` entgegen, den Schwarz-Weiß-Modus mit `--input sw=ja`.

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#set text(lang: "de")
#show: summify.with(title: [Mechanik], paper: "a5", theme: "kacheln")

#beside(ratios: (3fr, 2fr))[
  #topic(title: [Kinematik])[
    #cell-columns[
      #cell(title: [Geschwindigkeit], align: center)[$ v = s / t $]
    ][
      #cell(title: [Beschleunigung], align: center)[$ a = (Delta v) / (Delta t) $]
    ]
  ]
][
  #topic(title: [Dynamik])[
    #cell-rows(ratios: (auto, 1fr))[
      #cell(title: [Grundgesetz], align: center)[$F = m dot a$]
    ][
      #cell(title: [Gewichtskraft])[$F_G = m dot g$ mit $g approx 9","81 "m"/"s"^2$]
    ]
  ]
]
```

In `"kacheln"` färbt das Thema die Boxen mit Titel der Reihe nach aus `colors.palette`; `accent` an einer Box geht vor. Lose gestapelte Zellen werden dort ebenfalls Karten, und die letzte füllt den Rest der Box.

Lange Titel brechen in allen Themen um, beim Blatt, bei der Themenbox und bei der Zelle; Reiter, Pille, Band, Klebestreifen und Etikett wachsen mit. Getrennt wird ein Wort nur, wenn es allein nicht in die Zeile passt.

`"kacheln"`, `"lehrbuch"` und `"heft"` brauchen für ihre größeren Titel etwas mehr Höhe als `"classic"`. Wer ein randvolles Blatt umstellt, prüft es am besten einmal mit `mark-overflow: true`.

Die früheren Farbvarianten `"modern-blue"`, `"warm-sunset"` und `"dark-pro"` gibt es nicht mehr; ihre Farben lassen sich über `theme-overrides` setzen. Auch ein Thema namens `"default"` gibt es nicht, `theme:` kann entfallen.

### Schwarz-Weiß-Modus

`summify(monochrome: true)` setzt das ganze Blatt in Grautönen, in jedem Thema und ohne Änderung am Inhalt. Umgefärbt wird auch, was im Blatt selbst farbig ist: Wörter, Formeln, CeTZ-Zeichnungen, Tabellen und Flächen. Rot wird fast schwarz, Blau mittelgrau, Grün heller; so bleiben Linien unterscheidbar.

![kacheln im Schwarz-Weiß-Modus: graue Boxen, Vektoren und Formeln in drei Grautönen](assets/schwarz-weiss.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(title: [Vektoren], paper: "a6", theme: "kacheln", monochrome: true)

#topic(title: [Gerade])[
  #cell(title: [Gleichung])[Der #hl(red)[Stützvektor] $arrow(a)$ und der #hl(blue)[Richtungsvektor] $arrow(v)$]
]
```

Eingebundene Bilder, Farbverläufe und Muster bleiben, wie sie sind. Steht im Text „die rote Linie“, passt das im Schwarz-Weiß-Modus nicht mehr; besser ist ein Name an der Linie.

### Der Aufbau: die Gruppe `style`

Jedes Thema enthält neben `colors`, `spacing`, `sizes` und `typography` die Gruppe `style`. Ihre Werte lassen sich mischen.

| Schlüssel | Werte | Wirkung |
| --- | --- | --- |
| `style.title` | `"center"`, `"headline"`, `"double"`, `"hand"` | Titel des Blatts: mittig; groß und linksbündig; linksbündig über einer starken und einer feinen Linie; mittig auf einem Textmarkerstrich |
| `style.tab` | `"tab"`, `"badge"`, `"band"`, `"tape"` | Titel der Themenbox: Reiter über der Box; große Pille in der Box; Band über die volle Breite; Klebestreifen auf der oberen Kante |
| `style.header` | `"bar"`, `"label"`, `"chip"`, `"highlighter"` | Zellüberschrift: Leiste mit Linien; Etikett in der Ecke; fett, mit `numbering` ein Nummernkästchen davor; Textmarkerstrich hinter dem Text |
| `style.dividers` | `"line"`, `"inset"`, `"hand"`, `"none"` | Linien zwischen Zellen: durchgehend; waagerecht nur so breit wie der Text; Freihandlinien mit freien Enden; keine. Ohne Wirkung bei `box: "cards"` |
| `style.box` | `"outline"`, `"cards"`, `"closed"`, `"note"` | Themenbox: Linie ringsum; getönte Fläche mit einer weißen Karte je Zelle; nur eine Schlusslinie unten; weißer Zettel mit Kontur und Schattenkante |
| `style.numbering` | `"none"`, `"decimal"` | ohne Nummern; Themenboxen (1, 2) bei `tab: "band"` und Überschriften (1.1, 1.2) bei `header: "chip"` durchzählen |
| `style.paper` | `"plain"`, `"grid"` | Seitengrund: weiß; Karos in `colors.grid` |

Einzelne Werte ändert `theme-overrides: (style: (numbering: "none"))`. Ein falscher Wert bricht mit einer deutschen Meldung ab, zum Beispiel ``mm-spickzettel.summify: `theme-overrides.style.dividers: "dick"` ist kein gültiger Wert``.

In einem eigenen Thema dürfen `style`, einzelne Schlüssel daraus sowie `colors.palette`, `colors.grid`, `colors.shadow`, `sizes.headline`, `sizes.divider`, `typography.title-font`, `typography.header-font`, `typography.math-air` und `typography.tracking-limit` fehlen. Dann gelten die Werte von `"classic"`.

Eine einzelne Box bekommt mit `accent` ihre eigene Farbe: Titel, Rahmen oder Karte, Überschriften und Trennlinien darin richten sich danach. Einzelne Werte des ganzen Themas ändert `theme-overrides`, ohne ein ganzes Thema zu bauen.

![Zwei Boxen: die linke mit rotem Akzent, die rechte im Thema mit größerer Schrift und eckigen Ecken](assets/akzent.png)

```typ
#import "@preview/mm-spickzettel:0.5.0": *

#show: summify.with(
  title: [Akzente],
  paper: "a6",
  theme-overrides: (
    typography: (font-size: 11pt),
    sizes: (radius: 0pt),
  ),
)

#beside[
  #topic(title: [Rot], accent: red)[#cell(title: [Leiste])[Akzent der Box]]
][
  #topic(title: [Thema])[#cell(title: [Leiste])[Wie das Thema]]
]
```

`theme-overrides` kennt diese Gruppen:

| Gruppe | Schlüssel |
| --- | --- |
| `colors` | `primary`, `on-primary`, `surface`, `on-surface`, `border`; `palette` (Farben der Themenboxen der Reihe nach), `grid` (Karos), `shadow` (Schattenkante) |
| `spacing` | `page` (`x`, `y`, `top`), `topic`, `section` (Abstand zwischen Zellen), `cell` (Innenabstand) |
| `sizes` | `headline` (Titel des Blatts), `title` und `header` (je `height`, `font-size`), `border`, `divider` (Trennlinien; `auto` = `border`), `radius` |
| `typography` | `font`, `title-font` und `header-font` (`auto` = `font`), `math-font`, `font-size`, `leading`, `spacing`, `math-air` (Mindestluft über und unter hohen Formeln im Text; in `"classic"` 0), `tracking-limit` (Spielraum der Laufweite im Blocksatz), `weights` (`title`, `header`) |
| `style` | `title`, `tab`, `header`, `dividers`, `box`, `numbering`, `paper` |

Mitten im Dokument wechseln `set-theme` und `set-theme-overrides` die Werte.

## Funktionen im Überblick

| Funktion | Wofür |
| --- | --- |
| `summify` | Richtet das Blatt ein: Titel, Papier, Thema, Lernmodus; mit `#show: summify.with(…)` |
| `topic` | Themenbox mit Titel |
| `section` | Überschriftenleiste |
| `cell` | Zelle mit Inhalt, optional mit eigener Überschriftenleiste |
| `beside`, `below` | Boxen nebeneinander oder untereinander |
| `cell-columns`, `cell-rows` | Zellen nebeneinander oder untereinander, mit Trennlinien |
| `cell-grid` | allgemeine Anordnung mit `direction`, `dividers`, `gutter`, `ratios`, `height` |
| `hl`, `def`, `example`, `note` | kleine Helfer für den Inhalt |
| `blank` | Stelle im Lückenblatt verdecken |
| `set-theme`, `set-theme-overrides` | Thema mitten im Dokument wählen oder einzelne Werte ändern |
| `themes` | die vordefinierten Themen als Dictionary |

Alle Parameter, je Funktion. Ein Name ohne Namen davor (zuletzt in der Tabelle) ist der Inhalt, den man in `[…]` anhängt.

**`summify(…)`**

| Parameter | Bedeutung | Vorgabe |
| --- | --- | --- |
| `title` | Titel in der Kopfzeile | `none` |
| `paper` | Papierformat, etwa `"a4"` | `"a3"` |
| `landscape` | Querformat | `true` |
| `visible` | Inhalte der Zellen zeigen (`false` = leeres Blatt) | `true` |
| `answers` | `blank`-Stellen zeigen (`false` = Lückenblatt) | `true` |
| `spread` | freien Platz zwischen den Blöcken einer Zelle verteilen (`true`, `false` oder Obergrenze als Länge) | `true` |
| `mark-overflow` | Boxen und Zellen, deren Inhalt nicht passt, rot umranden | `false` |
| `theme` | Name eines Themas, ein ganzes Thema-Dictionary oder `none` (aktives Thema stehen lassen) | `"classic"` |
| `monochrome` | Schwarz-Weiß-Modus: Thema und farbiger Inhalt in Grautönen | `false` |
| `theme-overrides` | Einzelwerte für `colors`, `spacing`, `sizes`, `typography`, `style` | `(:)` |
| Inhalt | der Inhalt des Blatts | – |

**Anordnungen: `cell-grid`, `beside`, `below`, `cell-columns`, `cell-rows`**

| Parameter | Gilt für | Bedeutung | Vorgabe |
| --- | --- | --- | --- |
| `direction` | `cell-grid` | `"horizontal"` (nebeneinander) oder `"vertical"` (untereinander) | `"horizontal"` |
| `dividers` | `cell-grid` | Trennlinien zwischen den Inhalten | `false` |
| `gutter` | alle | Abstand zwischen den Inhalten | `spacing.topic` bzw. bei Zellen `spacing.section` |
| `ratios` | alle | Spaltenbreiten bzw. Zeilenhöhen wie bei `grid`; nebeneinander genau ein Eintrag je Inhalt | gleich breit bzw. gleich hoch (`below`) oder `auto` (`cell-rows`) |
| `height` | `cell-grid` (nebeneinander), `beside`, `cell-columns` | Höhe der Reihe; `1fr` füllt, `auto` = Höhe des Inhalts | `1fr` |
| Inhalte | alle | die anzuordnenden Boxen oder Zellen | – |

**`topic(…)`**

| Parameter | Bedeutung | Vorgabe |
| --- | --- | --- |
| `title` | Titel der Box; `none` lässt ihn weg | `none` |
| `height` | Höhe der Box samt Titel; `auto` = Höhe des Inhalts | `100%` |
| `width` | Breite des Inhaltsbereichs | `100%` |
| `spread` | Standard für `spread` der Zellen in dieser Box; `auto` folgt `summify` | `auto` |
| `accent` | eigene Farbe der Box für Titel, Rahmen und Überschriften | `auto` (Thema, in `"kacheln"` die nächste Farbe der Palette) |
| `fill` | Füllung hinter dem Titel | `auto` |
| `stroke` | Rahmenlinie | `auto` (Thema) |
| `radius` | Eckenradius; ein Dictionary einzelner Ecken nur ohne `title` | `auto` (Thema) |
| Inhalt | der Inhalt der Box | – |

**`section(…)`**

| Parameter | Bedeutung | Vorgabe |
| --- | --- | --- |
| `fill` | Füllung von Leiste, Etikett, Nummernkästchen oder Textmarkerstrich | `auto` (Akzent der Box oder Thema) |
| `height` | Höhe der Überschrift | `auto` (`sizes.header.height`) |
| Beschriftung | Text der Überschrift | – |

**`cell(…)`**

| Parameter | Bedeutung | Vorgabe |
| --- | --- | --- |
| `title` | Überschrift der Zelle (eine `section`); `none` lässt sie weg | `none` |
| `inset` | Innenabstand; `auto` = waagerecht `spacing.cell`, senkrecht je nach Überschrift etwas weniger (`"classic"`: drei Viertel davon) | `auto` |
| `align` | waagerechte Lage des Inhalts: `left`, `center`, `right` | `left` |
| `valign` | senkrechte Lage des Inhalts: `top`, `horizon`, `bottom` | `horizon` |
| `spread` | freien Platz zwischen den Blöcken verteilen (`true`, `false`, Obergrenze als Länge); `auto` folgt `topic` bzw. `summify` | `auto` |
| `visible` | Inhalt zeigen; `auto` folgt `summify` | `auto` |
| Inhalt | der Inhalt der Zelle | – |

**Helfer**

| Funktion | Parameter | Bedeutung | Vorgabe |
| --- | --- | --- | --- |
| `hl(farbe)[Text]` | `color`, Text, `bold` | Begriff farbig hervorheben, fett oder nicht | `bold: true` |
| `def[Begriff][Erklärung]` | Begriff, Erklärung, `color`, `sep` | Begriff fett, dann die Erklärung; Farbe des Begriffs, Trennzeichen | `color: auto`, `sep: ":"` |
| `example[…]` | Beispiel, `label` | Beispiel kursiv mit Marke | `label: [z. B.]` |
| `note[…]` | Hinweis, `color` | Hinweis mit farbigem Balken | `color: auto` (Thema, in `"kacheln"` die Farbe der Box) |
| `blank[…]` | Antwort, `block`, `width`, `stroke` | Stelle im Lückenblatt verdecken; ganzer Absatz; feste Breite; Linie (`none`: nur Platz, etwa in Tabellen mit eigenen Linien) | `block: false`, `width: auto`, `stroke: auto` |

**Thema**

| Funktion | Parameter | Bedeutung |
| --- | --- | --- |
| `set-theme(thema)` | `theme` | Name oder ganzes Thema-Dictionary für alles, was danach folgt |
| `set-theme-overrides(…)` | `colors`, `spacing`, `sizes`, `typography`, `style` | einzelne Werte des aktiven Themas ändern |

Falsche Angaben meldet das Paket auf Deutsch mit dem Namen der Funktion und einem Beispiel, zum Beispiel `mm-spickzettel.cell: `valign: left` ist waagerecht – …`. Das gilt auch für Werte in `theme-overrides` (falscher Typ, negative Maße, Schriftgröße null), für `ratios` (falscher Eintrag, negatives Maß, eine Anzahl, die nicht zu den Inhalten passt) und für negative Höhen, Breiten, Abstände und Radien.

## Beispielbögen

Neben der Analysis der Einführungsphase (Bild ganz oben) liegen diese Bögen im Repository unter `examples/`:

| Bogen | Datei |
|---|---|
| Analysis (Leistungskurs) | `analysis.typ` |
| Analysis – Grundkurs | `analysis-grundkurs.typ` |
| Analytische Geometrie (Leistungskurs) | `analytische-geometrie.typ` |
| Stochastik (Leistungskurs) | `stochastik.typ` |
| Stochastik – Grundkurs | `stochastik-grundkurs.typ` |
| Analytische Geometrie – Grundkurs | `analytische-geometrie-grundkurs.typ` |
| GeoGebra im Abitur: Befehle für Analysis, Analytische Geometrie und Stochastik | `geogebra.typ` |
| Mechanik auf A4 | `mechanik.typ` |

Die Bögen für Einführungsphase und Grundkurs richten sich nach dem Kerncurriculum Niedersachsen. Die Stochastik-Bögen nennen die Befehle des TI-Nspire, mit `--input rechner=geogebra` die der GeoGebra Suite. `geogebra.typ` lässt mit `--input kurs=ga` die Zeilen für den Leistungskurs weg. Er kommt ohne den 3D-Rechner aus, der im Prüfungsmodus Niedersachsen gesperrt ist.

![Advanced Organizer Analysis auf A3 quer: Ableitung und Funktionsuntersuchung, Integralrechnung, e-Funktion und Wachstum, Scharen und Kurvenanpassung](assets/beispiel-analysis.png)

![Analysis für den Grundkurs: Ableitung, Funktionsuntersuchung, Kurvenanpassung, Integralrechnung, e-Funktion und Wachstum mit durchgerechneten Beispielen](assets/beispiel-analysis-grundkurs.png)

![Advanced Organizer Analytische Geometrie auf A3 quer: drei Bereiche, Grundlagen, Geraden und Ebenen, Geometrische Anwendungen, mit Text, Formeln und farbigen Grafiken](assets/beispiel-analytische-geometrie.png)

![Advanced Organizer Stochastik auf A3 quer: Zufallsgrößen, Baumdiagramme und Vierfeldertafeln, Sigmaregeln, Prognose- und Konfidenzintervalle, Binomial- und Normalverteilung](assets/beispiel-stochastik.png)

![Stochastik für den Grundkurs: Zufallsgrößen, Baumdiagramme, Binomialverteilung mit Pfaden und Säulendiagrammen, Prognoseintervalle](assets/beispiel-stochastik-grundkurs.png)

![Analytische Geometrie für den Grundkurs: Punkte und Vektoren, Geraden, Skalarprodukt und Winkel, Ebenen, Figuren und Körper mit großen Skizzen](assets/beispiel-analytische-geometrie-grundkurs.png)

![GeoGebra im Abitur im Thema heft: je Themenfeld ein Beispiel mit Aufgabe, Befehl und Ergebnis in Tabellen](assets/beispiel-geogebra.png)

![Advanced Organizer Mechanik auf A4 quer: Kinematik, Kräfte, Energie und Impuls mit Diagrammen, schiefer Ebene und Kreisbewegung](assets/beispiel-mechanik.png)

## Schriften

Das Paket bringt keine Schriften mit. Es nimmt jeweils die erste vorhandene Schrift aus einer Reihe; die letzte gehört zu Typst und ist immer da.

| Wofür | Reihe |
| --- | --- |
| Text und Überschriften | Source Sans 3, Fira Sans, PT Sans, New Computer Modern Sans |
| Titel und Überschriften in `"heft"` | Kalam, sonst wie Text und Überschriften |
| Formeln | Fira Math, New Computer Modern Sans Math, New Computer Modern Math |

Kalam ist eine freie Handschrift und nur eine Zugabe: Fehlt sie, stehen Titel und Überschriften in `"heft"` an derselben Stelle in fetter Source Sans. Fehlen Schriften, meldet Typst beim Kompilieren „unknown font family“; das ist harmlos. Eine andere Schrift setzen Sie über `theme-overrides: (typography: (font: "Ihre Schrift"))`.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
