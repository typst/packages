# Rastrum

![The Rastrum logo: rows of code run into a five-nibbed staff pen and come out as engraved music, and together they draw the r of the name](images/logo.svg)

Engrave sheet music in your documents. You write the music in a short text
markup, and Rastrum spaces, beams and breaks it into systems like a printed
score.

![The first bars of the Minuet in G for piano, engraved by Rastrum](images/minuet.png)

````typ
#import "@preview/rastrum:0.2.0": score

#score(```
#key(g, major)
#time(3/4)
#tempo(4=112, parens: true)[Allegretto]

#part(piano)[
  #staff[ d4-p g,8( a b c) | d4 g,* g* | e'4( c8 d e f) | g4 g,* g* | ]
  #staff[ <g, b d>2 a4 | b2. | c2. | b2. | ]
]
```)
````

Pitches are relative: each note is the one nearest to the note before it, `'`
raises it an octave and `,` lowers it. `*` is staccato, `-p` a dynamic, and
`( )` a slur.

## Scores from files

`score` takes the source as a string too, so a score can live in its own file:

```typ ignore
#import "@preview/rastrum:0.2.0": score

#score(read("minuet.ras"))
#score(read("orchestra.ras"), staff-space: 1.2mm, transpose: "concert")
#score(read("orchestra.ras"), part: "horn1") // one player's part
```

A score fills the available width and breaks across pages between systems.

## Scores in raw blocks

With the `rastrum-blocks` show rule, every `rastrum` raw block becomes a score:

````typ
#import "@preview/rastrum:0.2.0": rastrum-blocks
#show: rastrum-blocks

```rastrum
#part(flute)[ d4 e f g | a b c d | d1 |. ]
```
````

## Functions

| Function | What it does |
| --- | --- |
| `score(source, ..)` | Engraves a score and places it in the document. |
| `rastrum-blocks` | Show rule that engraves `rastrum` raw blocks. |
| `score-document(source, ..)` | Typesets a whole document from a score: title, pages and all. |
| `part-scores(source, ..)` | Typesets a part score for each player. |
| `part-labels(source, ..)` | The labels of a score's parts. |
| `booklet(pdf, pages: ..)` | Arranges the pages of a PDF for a stapled booklet. |
| `engrave(source, ..)` | The engraving as data, for layouts of your own. |
| `syntax()` | The grammar that highlights Rastrum code: `#set raw(syntaxes: syntax())`. |

`score` also takes `style:`, a dictionary of engraving settings such as
`("beams.thickness": 0.6)`, and `styles:`, `text()` arguments for each kind of
text. The [documentation](https://github.com/fenneltheloon/rastrum/tree/v0.2.0/docs)
covers the markup, every setting and all the functions.

## Fonts

The music symbols are built in. Titles, lyrics, tempo marks and all other text
are set in your document's font. To choose another for a score, use `font:`:

````typ
#import "@preview/rastrum:0.2.0": score

#score(font: "Libertinus Serif", ```
#part(violin)[ d4 e f g | a1 ]
```)
````

## License

Rastrum is licensed under Apache-2.0 (`LICENSE`). `rastrum.wasm` holds the
outlines of the music symbols it draws, taken from
[Bravura](https://github.com/steinbergmedia/bravura), which is licensed under
the SIL Open Font License 1.1 (`OFL.txt`). `rastrum.wasm` is built from the
[Rust source](https://github.com/fenneltheloon/rastrum) with
`scripts/build-plugin.sh`.
