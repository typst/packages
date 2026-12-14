# Platen

Platen is a small terminal emulator and screen renderer written in pure
Typst. Feed it a control sequence, then draw the screen that results: for
books, manuals and slides that explain how terminals behave.

The platen is the roller of a typewriter or teleprinter, where the
characters are struck onto the paper.

It models the ideal terminal of ECMA-48, the DEC VT manuals and xterm's
ctlseqs, and follows xterm where DEC and xterm disagree. A conformance
harness in [its repository](https://gitlab.com/zygoon/typst-platen) checks
it against xterm on every change, and against VTE, kitty, Ghostty,
Alacritty, WezTerm, foot, Contour, Rex, iTerm2, Terminal.app, Windows
Terminal and conhost when run by hand.

Drawings are black on white by default, with teaching aids a real terminal
cannot show: marks, callouts, arrows, rulers, before and after comparisons,
step strips, and drawings of keys and the mouse for what the terminal sends
back.

## A first screen

```typ
#import "@preview/platen:0.1.0"

#let t = platen.terminal(rows: 4, cols: 30, lines: ("$ ls", "notes.txt  todo.txt"), cursor: (3, 1))
#let t = platen.feed(t, "$ printf '\\e[1mhi\\e[0m'\r\n", "\u{1b}[1mhi\u{1b}[0m")
#platen.render(t, rulers: true)
```

![A four-row terminal with rulers, showing a shell session that ends in the word hi in bold](docs/example-1.png)

`terminal` makes a state, `feed` sends input to it and returns a new state,
and `render` draws it. States are plain dictionaries and every function is
pure, so a document can keep several states and draw any of them.

## Input in token notation

Control sequences are easier to read, and to get right, as an array of
tokens. In an array a control name (`"ESC"`, `"CSI"`, `"OSC"`, `"ST"`,
`"BEL"`, any C0 name, `"SP"`, `"DEL"`) stands for that control and every
other string is literal; `platen.literal("SO")` is text that only looks
like a control name.

```typ
#import "@preview/platen:0.1.0"

#let t = platen.terminal(rows: 4, cols: 20, lines: ("first line", "second line", "third line"))
#platen.compare(t, ("CSI", "2", ";", "8", "H", "CSI", "K"), rulers: true, cursor-arrow: true)
```

![Two screens side by side: CUP moves the cursor to row 2, column 8, then EL erases the rest of that row; the erased cells are hatched and an arrow shows the cursor's move](docs/example-2.png)

`compare` draws a screen, the sequence, and the screen that results, and
marks the cells that changed. `strip` does the same for several steps:

```typ
#import "@preview/platen:0.1.0"

#let t = platen.terminal(rows: 3, cols: 8)
#platen.strip(t, ("abc", ("CR",), ("LF",), "xy"), size: 7pt)
```

![Four small screens in a row, one after each of abc, CR, LF and xy](docs/example-3.png)

## Marks, callouts and arrows

Rows and columns are 1-based everywhere, as in CUP. A range is a
`(from, to)` pair.

```typ
#import "@preview/platen:0.1.0"

#let t = platen.feed(
  platen.terminal(rows: 3, cols: 28),
  "See ", "\u{1b}]8;;https://typst.app\u{1b}\\", "the site", "\u{1b}]8;;\u{1b}\\", " for more.",
)
#platen.render(
  t,
  show-links: true,
  marks: (platen.mark(1, (5, 12), style: "badge"),),
  callouts: platen.links(t).map(l => platen.callout(l.row, l.cols, raw(l.uri), side: "bottom")),
  arrows: (platen.arrow((1, 23), (2, 1), bend: 0.2, label: [CR LF]),),
)
```

![A screen whose text carries an OSC 8 hyperlink, with a numbered mark around the link, a callout naming its URI, and a curved arrow labelled CR LF from the cursor to the start of the next row](docs/example-4.png)

## What the terminal sends

`key`, `mouse`, `focus` and `paste` describe what a person does; `encode`
says what the terminal sends for it in the state it is in, and
`input-strip` draws it.

```typ
#import "@preview/platen:0.1.0"

#let t = platen.terminal(rows: 2, cols: 12)
#let app = platen.feed(t, ("CSI", "?", "1", "h"))  // DECCKM: application cursor keys
#platen.input-strip(t, (platen.key("Up"), platen.key("c", mods: "ctrl")), size: 7pt)
#platen.input-strip(app, (platen.key("Up"),), size: 7pt)
```

![Keycaps for Up and Ctrl+C with what xterm sends for each, then Up again in application cursor key mode, which sends SS3 A](docs/example-5.png)

## Testing a figure

Every figure is computed, so a document can check what it shows:

```typ
#import "@preview/platen:0.1.0"

#let t = platen.feed(platen.terminal(rows: 2, cols: 10), "abc", ("CSI", "2", "D"), "X")
#assert.eq(platen.screen-text(t), ("aXc", ""))
#assert.eq(platen.cell(t, 1, 2).ch, "X")
#assert.eq(platen.tokens("\u{1b}[1;31mhi"), ("CSI", "1", ";", "31", "m", "hi"))
```

## Reference

The full API, with every option, is documented at the top of
[`platen.typ`](https://gitlab.com/zygoon/typst-platen/-/blob/main/platen.typ).
In short:

- Emulator: `terminal`, `feed`, `steps`, `literal`, `tokens`,
  `screen-text`, `row-text`, `cell`, `pen`, `diff`, `links`.
- Renderer: `render`, `mark`, `callout`, `arrow`, `compare`, `strip`,
  `show-seq`.
- Input: `key`, `mouse`, `focus`, `paste`, `encode`, `reports`, `explain`,
  `keycap`, `keystroke`, `mouse-glyph`, `pointer`, `input-strip`.

Names that start with an underscore are internal and may change.

Modelled beyond the basics: the alternate screen, scrolling margins
(including DECLRMM), insert and replace mode, tab stops, DEC Special
Graphics, SGR including colours, underline styles and OSC 8 hyperlinks,
wide characters and combining marks, DECDWL and DECDHL, DECSCNM, the
rectangular area functions, DECSCA with selective erase, VT52 mode,
DECCOLM, xterm's reverse wraparound, and the kitty keyboard flags.

Not modelled (each is logged in `state.log` when received): DA1 and DA2,
DECRQSS, DECRQCRA, window operations, character sets other than ASCII,
UK and DEC Special Graphics, the GR half of the code, the payloads of DCS,
APC, PM and SOS, and OSC other than 0, 1, 2 and 8. There is no scrollback
and only one page. Blinking text does not blink; `render`'s `blink`
option says how to print it.

## Fonts

The screen is set in DejaVu Sans Mono, which ships with Typst, so the
examples above need no fonts installed. Any monospace font works through
`render`'s `font` option (set `edges` to its ascent and descent so that box
drawing joins). For CJK text or emoji, name a font that has them in
`wide-font`; when no font has a character, `wide: "box"` draws its code
point instead.

## Development

Platen is developed at <https://gitlab.com/zygoon/typst-platen>, where
issues and merge requests are welcome. `typst compile test.typ` runs the
unit tests, `typst compile demo.typ` draws a gallery of everything Platen
can draw, and `conformance/` holds the harness that compares it with real
terminals (see its README).

## License

Platen is licensed under the [Apache License 2.0](LICENSE).
