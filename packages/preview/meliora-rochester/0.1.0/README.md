# meliora-rochester

A Typst template for University of Rochester dissertations, reproducing the
[LaTeX template](https://www.overleaf.com/latex/templates/university-of-rochester-dissertation/vytybmqytypw)
by Dan Gildea and the
[dissertation manual](https://www.rochester.edu/graduate-education/academic-resources/dissertation-manual/).

[Example PDF](https://github.com/jiwonac/meliora-rochester-typst/blob/v0.1.0/example.pdf)

## Usage

```typ
#import "@preview/meliora-rochester:0.1.0": *

#show: dissertation.with(
  title: [The Title of the Dissertation],
  author: "Your Name",
  supervisor: [Professor Advisor Name],
  department: [Department of Your Field \ School of Your Department],
  year: 2027,
  dedication: [For the people who made this possible.],
  biographical-sketch: [Degrees and positions held, in the third person.],
  acknowledgments: [Thanks to your advisor, committee and family.],
  abstract: [The problem, the approach and the main results.],
  contributors: [The committee, contributions of others, and funding.],
)

= Introduction
Cite sources as @Knuth81.

#bibliography("references.bib")

#show: appendix
= Supplementary material
```

```bash
typst init @preview/meliora-rochester:0.1.0
```

Needs Typst 0.14 or later. The front matter is printed in the order the
manual requires; pages are numbered in roman numerals until the first chapter.

| Argument | Default | Meaning |
|---|---|---|
| `title`, `author`, `supervisor`, `department` | required | Title page. Separate lines with `\`. |
| `degree` | `[Doctor of Philosophy]` | |
| `university` | `[University of Rochester \ Rochester, New York]` | |
| `year` | current year | Year of expected degree conferral. |
| `proposal` | `false` | Title page of a thesis proposal. |
| `dedication`, `acknowledgments` | `none` | Optional pages. |
| `biographical-sketch`, `abstract`, `contributors` | `none` | Required by the manual. |
| `list-of-tables`, `list-of-figures` | `true` | |
| `figure-lists` | `()` | Lists of further figure kinds, e.g. `((title: [List of Algorithms], kind: "algorithm"),)`. |
| `extra-lists`, `extra-front-matter` | `none` | Further lists, or sections such as a disclaimer made with `front-matter-section(title, body)`. |
| `foreword` | `none` | A foreword; arabic numbering starts with it. |
| `fonts` | `default-fonts`: Nimbus Roman, Nimbus Mono, New Computer Modern Math | See [Fonts](#fonts); `tex-fonts` adds Nimbus Roman TeX. |
| `link-color` | `rgb(0%, 0%, 50%)` | Links, citations and table-of-contents entries. |
| `compat` | `true` | TeX emulation switches; see [TeX emulation](#tex-emulation). |

Also exported: `appendix`, `indent`, `front-matter-section`, the font presets
`default-fonts` and `tex-fonts`, and the `TeX` and `LaTeX` logos.

### Coming from LaTeX

| LaTeX | Typst |
|---|---|
| `\chapter{..}`, `\section{..}`, `\subsection{..}`, `\subsubsection{..}` | `=`, `==`, `===`, `====` |
| `\paragraph{..}`, `\subparagraph{..}` (run-in) | `=====`, `======` |
| `\chapter*{..}` | `#heading(numbering: none, outlined: false)[..]` |
| `\cite{k}`, `\citet{k}` | `#cite(<k>, form: "prose")` → Lamport (1986) |
| `\citep{k}` | `@k` → (Lamport, 1986) |
| `\citep[p.~5]{k}` | `@k[p.~5]` |
| `\citeyearpar{k}` | `(#cite(<k>, form: "year"))` |
| `\begin{equation}` | `$ ... $` (numbered) |
| `\[ .. \]` | `#math.equation(block: true, numbering: none, $..$)` |
| `\begin{figure}[h] .. \caption{..}` | `#figure(.., caption: [..])` |
| `\begin{figure}[t]`, `[b]` | `#figure(.., placement: top)`, `bottom` |
| `Figure~\ref{x}` | `Figure~#ref(<x>, supplement: none)` (`@x` prints and links "Figure 1.1" whole) |
| `\hline` | `table.hline()` |
| `\begin{quote}`, `\begin{verbatim}` | `#quote(block: true)[..]`, a raw block |
| `itemize`, `enumerate`, `description` | `-`, `+`, `/ Term: ..` |
| `\appendix` | `#show: appendix` |

A paragraph after a list, quotation or code block is not indented; start it
with `#indent` to indent it, as LaTeX does after a blank line.

## Fonts

Install URW Nimbus Roman and Nimbus Mono (`fonts-urw-base35` on Debian and
Ubuntu), the fonts of pdfTeX's `times` package. Math uses New Computer Modern
Math, which Typst bundles.

typst.app does not include Nimbus Roman or Nimbus Mono; upload their `.otf`
files from [urw-base35-fonts](https://github.com/ArtifexSoftware/urw-base35-fonts)
to the project. Without them, the text falls back to Typst's default font.

For line breaks closer to LaTeX's, build "Nimbus Roman TeX", Nimbus Roman with
TeX's kerning, with
[`make_tex_fonts.py`](https://github.com/jiwonac/meliora-rochester-typst/blob/v0.1.0/tools/make_tex_fonts.py)
(needs [uv](https://docs.astral.sh/uv/) and TeX Live), then pass
`fonts: tex-fonts`:

```bash
uv run make_tex_fonts.py --output ~/.local/share/fonts/nimbus-roman-tex
```

## TeX emulation

Each switch of `compat` emulates one TeX behavior. `compat: false` turns all
off; `compat: (sentence-spacing: false)` turns off one.

| Switch | TeX behavior |
|---|---|
| `sentence-spacing` | Wider space after `.`, `?`, `!` and `:` unless an uppercase letter precedes them (`\nonfrenchspacing`). Use `~` after abbreviations. |
| `line-breaking` | Justification costs tuned to TeX's line breaks (86% of lines identical, against 70% with Typst's defaults). |
| `page-breaking` | Allows a paragraph's first or last line alone on a page. |
| `flush-margins` | No hanging punctuation in the margin. |
| `display-skips` | Smaller skips around a display after a short line (`\abovedisplayshortskip`). |
| `verbatim-glyphs` | `'`, `` ` ``, `^` and `~` in code print as ’ ‘ ˆ ˜, as in LaTeX's OT1 encoding. |
| `page-shrink` | Shrinks vertical gaps to fit a page, as TeX's page builder does. Compiles take about 2.5 times as long. |
| `citation-link-parens` | Colors only the author and year of a citation, as hyperref does. |

## License

This package is licensed under MIT; `template/` under MIT-0. The original
LaTeX template by Dan Gildea is licensed under CC BY 4.0.
