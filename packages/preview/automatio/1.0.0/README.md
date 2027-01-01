# automatio

Put facts and tables from the web in a Typst document, with their sources. You write the question where the answer
belongs, a script asks it, and the answer stays in a file beside the document. So the document compiles offline, and it
says the same thing tomorrow.

The answers come from a large language model at [automatio.ai](https://automatio.ai) that searches the web. It can be
wrong: look at the sources before you print.

![A page with a sentence about the Danube Commission with a footnote, and bars for the five longest rivers of Europe](docs/example.png)

```typ no-run
#import "@preview/automatio:1.0.0": automatio
#let (ask, ask-table, ask-rows) = automatio(json("automatio.json"))

#ask("When was the Danube Commission founded, and where is its seat? One sentence.", source: true)

#figure(
  ask-rows(("river", "length in km"), "The five longest rivers of Europe, longest first", rows => {
    let longest = calc.max(..rows.map(row => row.at(1)))
    grid(
      columns: (auto, 1fr), gutter: 6pt, align: (right + horizon, left),
      ..rows.map(((river, km)) => (
        river,
        box(fill: teal.lighten(60%), width: km / longest * 100%, inset: 5pt)[#km km],
      )).flatten(),
    )
  }),
  caption: [The longest rivers of Europe],
)
```

The picture is this document with the answers of 1 January 2027. The two questions cost 129 credits.

## Ask the questions

A Typst document cannot use the network, so a small script does it. It needs Python 3.9 or newer and the `typst` command.

1. Get an account at [automatio.ai](https://automatio.ai). It is free to start with 1,000 credits and no card; paid plans
   start at $18 a month.
2. Make an API key there under Integrations, API keys, and switch on agent runs for it. Put it in the file
   `automatio-key.txt` in your home folder, or in the environment variable `AUTOMATIO_API_KEY`. Never put it in the
   document.
3. Save [automatio.py](https://github.com/automatio-co/automatio-typst/releases/download/v1.0.0/automatio.py) beside your
   document and run

   ```sh
   python automatio.py document.typ
   ```

It makes `automatio.json` if it is not there, and asks only what has no answer yet. In the document, `??` in red stands for
an open question. You can correct an answer in the file by hand: it is not asked again.

| Option | |
| --- | --- |
| `--again` | ask all questions of the document once more |
| `--max 5` | ask nothing when more than this many are open (20) |
| `--file other.json` | another file for the answers |
| `-- --root ..` | what follows `--` goes to `typst` |

In the web app, upload the `automatio.json` that you made on your computer. The script does not run there.

## The functions

`automatio(answers, source: false)` takes the content of the file and returns three functions. Its `source` is the default
for all of them.

- **`ask(question, source: ..)`** is a fact as text.
- **`ask-table(columns, question, missing: [–], source: .., ..options)`** is a table. Columns with numbers only are aligned
  to the right. `options` are those of `table`, for example `stroke: none`.
- **`ask-rows(columns, question, body, source: ..)`** gives the rows to your function, to draw or to calculate. A row is an
  array of numbers, strings, and `none` for a value that was not found.

`columns` is an array of names, with units where they matter. `source: true` puts the addresses and the day in a footnote.
A function does it your way:

```typ no-run
#import "@preview/automatio:1.0.0": automatio
#let (ask,) = automatio(json("automatio.json"), source: (sources, day) => [ (#link(sources.first())[source], #day)])

#ask("How high is the Großglockner in metres?")
```

## What goes where

The text of a question and the names of its columns go to automatio.ai, nothing else of your document. The package itself
only reads the file.

Tested with Typst 0.13 and 0.15 on Linux, macOS and Windows.

This package is made by Automatio, the company behind automatio.ai, and it was written with the help of an AI coding tool.
Questions and problems: [issues](https://github.com/automatio-co/automatio-typst/issues) or support@automatio.ai. MIT
licence.
