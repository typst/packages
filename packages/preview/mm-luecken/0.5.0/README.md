# mm-luecken

*Create fill-in-the-blank texts with a shuffled word bank.*

Mit mm-luecken setzen Sie Lückentexte für Arbeitsblätter und Klassenarbeiten:
Sie markieren im Text die gesuchten Wörter, das Paket macht daraus Lücken und
zeigt die Wörter in gemischter Reihenfolge als Wortkästen darüber. Die
Mischung ist bei jedem Lauf gleich, Ihr Blatt ändert sich also nicht von
selbst. Eine Lösungsfassung mit den Wörtern in den Lücken gibt es per Option. Form
der Lücken, Farben, Lage der Wortbank, Nummerierung, Ablenkwörter und
Hinweise lassen sich anpassen (siehe „Aussehen anpassen“).

![Lückentext mit drei bunten Wortkästen (Katze, Pferd, Hund) über einem Satz mit drei leeren Lücken](assets/bild-1.png)

## Schnellstart

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word[
  Der #iaword[Hund] bellt. Die #iaword[Katze] miaut. Das #iaword[Pferd] wiehert.
]
```

`insert-a-word[…]` setzt den ganzen Lückentext, `iaword[Wort]` markiert ein
Wort, das zur Lücke werden soll. Auch Formeln sind als Lückenwort möglich.

## Weitere Beispiele

### Gleich breite Lücken, weiter Abstand

Mit `uniform-blanks: true` sind alle Lücken so breit wie das längste Wort,
sodass die Länge der Linie nichts verrät. `spacing` steuert den Abstand
zwischen den Wortkästen.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(spacing: 2em, uniform-blanks: true)[
  Der #iaword[Widerstand] eines Leiters ist #iaword[proportional] zu seiner
  #iaword[Länge].
]
```

![Wortbank mit drei Wörtern über einem Satz mit drei gleich langen Lücken](assets/bild-2.png)

### Lösungsfassung ohne Wortbank

Mit `solutions: true` steht das Wort rot in der Lücke, mit
`word-bank: false` entfällt die Wortbank.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(word-bank: false, solutions: true)[
  Licht breitet sich #iaword[geradlinig] aus.
]
```

![Satz, in dessen Lücke das Wort geradlinig in Rot eingetragen ist, ohne Wortbank](assets/bild-3.png)

### Mehrere Fassungen in einer Datei

`reset-iaword()` beginnt die Zählung der Lückentexte neu. So werden die Wörter
in einer zweiten Fassung wieder genauso gemischt wie am Anfang des Dokuments.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word[Der #iaword[Hund] bellt.]

#reset-iaword()

#insert-a-word[Der #iaword[Hund] bellt.]
```

## Aussehen anpassen

Alle Optionen gehören zu `insert-a-word`, bis auf `hint`: Die kommt an das
einzelne Wort (`iaword`). Ohne diese Optionen sieht der Lückentext aus wie in
den Beispielen oben.

### Ablenkwörter

Mit `distractors` stehen zusätzlich falsche Wörter in der Wortbank. Sie
werden mitgemischt, sodass man ihnen nicht ansieht, dass sie in keine Lücke
passen. In der Lösungsfassung sind sie grau, gestrichelt umrandet und
durchgestrichen: Das bleibt auch im Schwarzweißdruck und ohne Farben
erkennbar.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#insert-a-word(distractors: ([Fläche], [Kraft]))[
  Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].
]

#reset-iaword()

#insert-a-word(distractors: ([Fläche], [Kraft]), solutions: true)[
  Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].
]
```

![Wortbank mit fünf Wortkästen über einem Satz mit drei leeren Lücken; darunter die Lösungsfassung, in der die Ablenkwörter Fläche und Kraft grau, gestrichelt umrandet und durchgestrichen sind](assets/bild-4.png)

Mit `word-bank: false` entfällt die Wortbank samt Ablenkwörtern. Enthält der
Text keine Lücke, stehen die Ablenkwörter allein in der Wortbank.

### Form der Lücken

`blank-style` bestimmt, wie die Lücke aussieht: `"line"` (Linie, Vorgabe),
`"dotted"` (gepunktete Linie), `"box"` (Rahmen) oder `"letters"` (ein
Kästchen je Buchstabe; auch Bindestrich, Apostroph und Satzzeichen bekommen
eins). Bei `"letters"` verrät die Zahl der Kästchen die
Länge des Wortes; mit `uniform-blanks: true` haben alle Lücken des Textes
gleich viele Kästchen. Steht in der Lücke eine Formel oder anderer Inhalt
ohne reinen Text, lässt sich kein Kästchen je Buchstabe setzen. Dann nimmt
das Paket für diese Lücke eine Linie.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]

#insert-a-word(blank-style: "dotted", word-bank: false)[#satz]
#insert-a-word(blank-style: "box", word-bank: false)[#satz]
#insert-a-word(blank-style: "letters", word-bank: false)[#satz]
```

![Derselbe Satz dreimal: mit gepunkteten Lücken, mit Rahmen und mit Buchstabenkästchen](assets/bild-5.png)

### Farben

`theme` ändert die Farben: `"colorful"` (bunte Wortkästen, Vorgabe),
`"mono"` (alles in einer Farbe), `"gray"` (Graustufen, gut lesbar im
Schwarzweißdruck) und `"outline"` (Wortkästen nur mit Rahmen, ohne
Füllung). Bei `"mono"` und `"outline"` wählt `accent` die Farbe; ohne Angabe
sind es Blau bzw. Dunkelgrau.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]

#insert-a-word(theme: "mono")[#satz]
#insert-a-word(theme: "gray")[#satz]
#insert-a-word(theme: "outline")[#satz]
#insert-a-word(theme: "outline", accent: red)[#satz]
```

![Derselbe Lückentext in vier Farbvarianten: einfarbig blau, grau, schwarz umrandet und rot umrandet](assets/bild-6.png)

### Wortbank unten oder links

`bank-position` setzt die Wortbank über den Text (`"top"`, Vorgabe), unter
den Text (`"bottom"`) oder als senkrechte Spalte links daneben (`"left"`).
Die Spalte eignet sich für kurze Texte; sehr lange Texte setzt man besser mit
der Wortbank oben oder unten. `word-bank: false` hat immer Vorrang.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]

#insert-a-word(bank-position: "bottom")[#satz]
#insert-a-word(bank-position: "left")[#satz]
```

![Ein Lückentext mit der Wortbank unter dem Satz und einer mit der Wortbank als Spalte links](assets/bild-7.png)

### Lücken nummerieren

Mit `numbered: true` trägt jede Lücke eine kleine Ziffer. Die Wortbank
bleibt dabei unbeschriftet, sonst wäre die Zuordnung verraten. In der
Lösungsfassung zeigt sie dafür hinter jedem Wort die Nummer seiner Lücke.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword, reset-iaword

#let satz = [Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].]

#insert-a-word(numbered: true)[#satz]

#reset-iaword()

#insert-a-word(numbered: true, solutions: true)[#satz]
```

![Ein Satz mit nummerierten Lücken 1 bis 3; darunter die Lösungsfassung, in der die Wortkästen die Nummern ihrer Lücken tragen](assets/bild-8.png)

### Hinweise in der Lücke

`iaword(hint: …)` gibt den Lernenden einen Anfang vor: `"first"` zeigt den
Anfangsbuchstaben, `"length"` die Zahl der Buchstaben als kleine Zahl hinter
der Lücke. Bei `blank-style: "letters"` ist die Länge schon an den Kästchen
zu sehen, dort wirkt nur `"first"`. Bei Formeln und in der Lösungsfassung
hat `hint` keine Wirkung.

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(word-bank: false)[
  Die #iaword(hint: "first")[Dichte] ist der Quotient aus #iaword(hint: "length")[Masse]
  und Volumen.
]

#insert-a-word(blank-style: "letters", word-bank: false)[
  Die #iaword(hint: "first")[Dichte] ist der Quotient aus #iaword[Masse] und Volumen.
]
```

![Zwei Sätze: in der Linienlücke steht der Anfangsbuchstabe D, die zweite Lücke trägt hinter der Linie die Zahl 5; in der Kästchenlücke steht das D im ersten Kästchen](assets/bild-9.png)

### Alles zusammen

Die Optionen lassen sich beliebig kombinieren, zum Beispiel für ein Blatt
im Schwarzweißdruck mit Buchstabenkästchen, nummerierten Lücken und
Ablenkwörtern:

```typ
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword

#insert-a-word(
  blank-style: "letters", theme: "gray", numbered: true,
  uniform-blanks: true, bank-position: "bottom",
  distractors: ([Kraft], [Fläche]),
)[
  Die #iaword[Dichte] ist der Quotient aus #iaword[Masse] und #iaword[Volumen].
]
```

![Lückentext mit grauen Wortkästen unter dem Satz, nummerierten Buchstabenkästchen als Lücken und zwei Ablenkwörtern](assets/bild-10.png)

## Funktionen und Optionen

| Funktion / Option | Bedeutung | Vorgabe |
|---|---|---|
| `insert-a-word[…]` | setzt den Lückentext mit Wortbank | |
| `iaword[Wort]` | markiert ein Wort als Lücke (im Text von `insert-a-word`) | |
| `iaword(hint: …)` | Hilfe in der Lücke: `"first"` (Anfangsbuchstabe), `"length"` (Buchstabenzahl) oder `none` | `none` |
| `reset-iaword()` | beginnt die Mischung neu, etwa für eine zweite Fassung | |
| `word-bank` | Wortkästen zeigen | `true` |
| `leading` | Zeilenabstand im Text | `1.5em` |
| `spacing` | Abstand zwischen den Wortkästen | `1em` |
| `uniform-blanks` | alle Lücken so breit wie das längste Wort | `false` |
| `solutions` | Wörter in den Lücken zeigen: `true`, `false` oder `auto` | `auto` |
| `distractors` | Ablenkwörter, die zusätzlich in der Wortbank stehen, zum Beispiel `([Maus], [Igel])` | `()` |
| `blank-style` | Form der Lücken: `"line"`, `"dotted"`, `"box"` oder `"letters"` | `"line"` |
| `theme` | Farben: `"colorful"`, `"mono"`, `"gray"` oder `"outline"` | `"colorful"` |
| `accent` | Farbe für `"mono"` und `"outline"` | `auto` |
| `bank-position` | Lage der Wortbank: `"top"`, `"bottom"` oder `"left"` | `"top"` |
| `numbered` | Lücken nummerieren | `false` |

Wörter mit `iaword` gehören in den Text von `insert-a-word`. Steht `iaword`
außerhalb, erscheint eine schlichte Lücke, die in keiner Wortbank vorkommt.

### Lösungen für das ganze Dokument

`solutions: true` zeigt die Lösungen in diesem einen Lückentext, `false`
lässt die Lücken immer leer. Die Vorgabe `auto` richtet sich nach dem Paket
mm-aufgaben: Schalten Sie dort mit `set-options` die Lösungen ein, füllen sich
auch die Lücken. Benutzen Sie mm-aufgaben nicht, bleiben die Lücken bei `auto`
leer.

```typ no-run
#import "@preview/mm-luecken:0.5.0": insert-a-word, iaword
#import "@preview/mm-aufgaben:0.5.0": set-options

#set-options(solutions: "in-place")

#insert-a-word[Der #iaword[Hund] bellt.]
```

## Schriften

Das Paket bringt keine Schriften mit und verwendet die Schrift Ihres
Dokuments. Wenn Sie in Ihrem Dokument Schriften wählen, die auf Ihrem Rechner
fehlen, meldet Typst „unknown font family". Das ist harmlos: Typst nimmt dann
eine andere Schrift.

## Lizenz

MIT, siehe [LICENSE](LICENSE).
