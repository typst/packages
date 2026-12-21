# Kestrel Extarticle

Write technical reports in Typst with the type sizes and text area of
LaTeX’s [extarticle](https://ctan.org/pkg/extsizes). This is an independent
implementation. It needs no TeX installation.

```typst
#import "@preview/kestrel-extarticle:0.1.0": extarticle, maketitle, abstract
#show: extarticle.with(paper: "a4", fontsize: 11pt)

#maketitle(title: [Water balance], author: [Field Methods Group], date: [Worked example])
#abstract[An empty tank receives 640 litres during a 10 mm storm.]

= Method
Assume a roof area of 80 square metres and a collection efficiency of 80%.

$ V = 80 times 10 times 0.8 = 640 $ <volume>

The result in @volume is in litres.
```

Start a new project with `typst init @preview/kestrel-extarticle:0.1.0`.
Typst 0.15 or later is required.

## Layout options

Pass these arguments to `extarticle.with`.

| Argument | Default | Effect |
| --- | --- | --- |
| `fontsize` | `10pt` | Select 8, 9, 10, 11, 12, 14, 17 or 20 pt. Other positive sizes scale the 10 pt profile. |
| `font` | `"New Computer Modern"` | Body font family |
| `paper` | `"us-letter"` | Also accepts `"us-legal"`, `"executive"`, `"a4"`, `"a5"`, `"b5"` |
| `landscape` | `false` | Swap page dimensions |
| `margin` | `auto` | Override the calculated text area with a Typst length or margin dictionary |
| `sides` | `"oneside"` | Use `"twoside"` for mirrored automatic margins and alternating marks |
| `columns` | `1` | Set to 2 for a spanning title and two columns |
| `titlepage` | `false` | Give title and abstract separate pages |
| `page-style` | `"plain"` | Also accepts `"empty"`, `"headings"` or `"myheadings"` with `manual-mark: [Short title]` |
| `draft` | `false` | Add a draft footer on numbered pages |
| `leqno`, `fleqn` | `false` | Move equation numbers left or indent displays from the left |
| `openbib` | `false` | Increase hanging indentation in the manual bibliography |

## Writing a report

The title and abstract inherit the document size. Omit the date for today.
Use headings of levels 1 through 3 for numbered sections and
`#outline(title: [Contents])` for a contents list. Use `#figure` with a
caption and label for tables and images. Display equations are numbered
by default. To suppress numbers use `#set math.equation(numbering: none)`.

Import any additional helpers by name. Use `#description((([Term], [Meaning]),))`
for definitions, `#appendices[...]` for lettered sections at the end, `#quote-block[...]`, `#quotation[...]` or `#verse[...]`
for indented passages, and `#extarticle-float(kind: "table", caption: [Data], table(columns: 1, [Value]))`
for a captioned table. Use `#extarticle-bibliography[...]` for manual entries
or Typst’s native bibliography for linked citations.

## Differences from LaTeX

The named sizes select TeX point values converted to physical lengths.
For example, 14 pt selects a 14.4 TeX point body. The automatic text area
uses a size-dependent line width and a whole number of baseline intervals.
Typst handles line breaks, floats, references and page breaks. Heading spacing,
running marks, run-in headings and bibliography indentation are approximations.
Draft mode labels pages instead of marking overfull lines. This template
does not interpret LaTeX commands.

## License

MIT. The additional permission in LICENSE allows use and redistribution
of the starter document without attribution.
