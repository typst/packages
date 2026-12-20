# unofficial-uni-weimar-thesis

An **unofficial** template for a master's thesis at the Bauhaus-Universität
Weimar. It reproduces the layout of a LaTeX thesis template that is used in civil
engineering at this university: title page, declaration, abstract, acknowledgements, table of
contents, lists of acronyms and symbols, chapters, bibliography and appendix.
The positions were measured in the PDF that pdfLaTeX creates from that template.

This template is not affiliated with or endorsed by the Bauhaus-Universität
Weimar. Ask your supervisor which layout your chair requires.

## Usage

Click "Start from template" in the Typst web app and search for
`unofficial-uni-weimar-thesis`, or run this command:

```bash
typst init @preview/unofficial-uni-weimar-thesis:0.1.0
```

The new project contains a chapter that shows figures, tables, listings,
equations, symbols, acronyms, citations and units. A minimal document looks like
this:

```typ
#import "@preview/unofficial-uni-weimar-thesis:0.1.0": *

#show: weimar-thesis.with(
  lang: "en",
  title: [Title of the Thesis],
  author: "First Name Last Name",
  date: "January 2027",
  abstract: [A short summary.],
  keywords: ("Bridges", "Monitoring"),
  acronyms: (SHM: [structural health monitoring]),
)

= Introduction

This thesis is about #ac("SHM"). Later, only #ac("SHM") is printed.
```

## Fonts

The template works without any extra fonts. For the look of the LaTeX template, you
need two free fonts that Typst does not include:

| Font | Used for | Files |
| --- | --- | --- |
| Latin Modern Mono | Code and web addresses | `lmmono10-regular.otf` |
| Arial or Liberation Sans | Official form | `LiberationSans-Regular.ttf`, `LiberationSans-Bold.ttf`, `LiberationSans-BoldItalic.ttf` |

Windows and macOS usually include Arial. Liberation Sans has the same letter widths,
so you only need it if Arial is missing. All other text uses New Computer Modern,
which Typst includes.

**1. Get the fonts**

- Typst web app: download the
  [OTF files of Latin Modern](https://www.gust.org.pl/projects/e-foundry/latin-modern/download)
  and the [TTF files of Liberation](https://github.com/liberationfonts/liberation-fonts/releases),
  unpack them, and upload the files from the table to your project.
- macOS with Homebrew: `brew install --cask font-latin-modern font-liberation`
- Debian and Ubuntu: `sudo apt install fonts-lmodern fonts-liberation`
- Windows: download the files from the links above, select them, right-click and
  choose "Install".

Instead of installing the fonts, you can put the files in a folder `fonts` and run
`typst compile --font-path fonts main.typ`.

**2. Switch on the code font**

The official form finds its font by itself. The code font must be set in `main.typ`:

```typ ignore
#show: weimar-thesis.with(
  code-font: "Latin Modern Mono",
  // ...
)
```

**3. Check the result**

`typst fonts` lists all fonts that Typst finds. The names "Latin Modern Mono" and
"Arial" or "Liberation Sans" must be in the list. If only Liberation Sans is
installed, Typst warns about the unknown font Arial. You can ignore this warning, or
set `font: "Liberation Sans"` in `assignment-form`.

## University logo

The title page shows the wordmark of the university (`src/uni-weimar-logo.svg`).
It belongs to the Bauhaus-Universität Weimar and is **not covered by the license
of this package**. Wikimedia Commons classifies the wordmark as
[a text logo below the threshold of originality](https://commons.wikimedia.org/wiki/File:Logo_of_Bauhaus_University_Weimar.png),
which means that it is not protected by copyright. Other rights, such as trademark
rights, still apply. Use it only for a thesis at this university, and do not change
its colors, shape or proportions. `logo: none` prints the name of the university as
text instead.

## Official form

`assignment-form(...)` creates the form that stands after the title page. All fields
are placeholders, and its text is always in German:

```typ
#import "@preview/unofficial-uni-weimar-thesis:0.1.0": *

#show: weimar-thesis.with(
  cover-letter: assignment-form(
    title: [Title of the Thesis],
    author: [XXX, XXX],
    student-number: [XXX],
    registration-number: [NHRE/20XX/XX],
    examiners: (
      ([Prof. Dr. X. Nachname], [Erstprüfer]),
      ([M.Sc. X. Nachname], [Zweitprüfer]),
    ),
    issued: [XX. Monat 20XX],
    due: [XX. Monat 20XX],
    signatory: [Prof. Dr. Nachname],
  ),
)
```

The argument `header` takes the four lines at the top with the names of the faculty,
the institute and the chair. The form also has the arguments `thesis-type`, `consultation`, `place`,
`signatory-role` and `font`. Replace the form with the signed original before you
submit: `cover-letter: image("cover-letter.pdf")`.

`task-description[...]` creates the page with the description of the task, in the same
font: `task-sheet: task-description(include "chapters/00-task.typ")`. It holds one page
of text. Pass an array of calls for more pages.

## Arguments of `weimar-thesis`

| Argument | Default | Meaning |
| --- | --- | --- |
| `lang` | `"en"` | `"en"` or `"de"`; sets hyphenation and all preset texts |
| `title`, `author`, `date` | placeholders, `none` | Title page and declaration; `author` is a string |
| `place` | `"Weimar"` | Printed before the date |
| `logo` | `auto` | Wordmark of the university; `none` for text, or another image |
| `chair` | placeholder | Name of the chair on the title page |
| `thesis-type`, `degree`, `university`, `faculty` | preset texts | Other lines of the title page |
| `cover-letter`, `task-sheet` | `none` | Full-page inserts: `assignment-form(...)`, `task-description[...]`, an image such as `image("task.pdf", page: 1)`, or an array of images |
| `declaration` | preset text | Text of the declaration; `none` omits the page |
| `abstract`, `acknowledgements` | `none` | Content; the page is omitted if it is `none` |
| `keywords` | `()` | Array of strings, printed below the abstract |
| `acronyms` | `(:)` | Dictionary, see below |
| `show-contents` | `true` | Table of contents |
| `show-lists` | `false` | Lists of figures, tables and listings |
| `show-symbols` | `true` | List of symbols |
| `bibliography` | `none` | `bibliography("references.bib")` |
| `appendix` | `none` | Content with chapters that are numbered A, B, ... |
| `margin` | `(inside: 30mm, outside: 15mm)` | Side margins; use `(left: .., right: ..)` for the same margins on all pages |
| `code-font` | `"DejaVu Sans Mono"` | Font of code and web addresses; use `"Latin Modern Mono"` for the look of the LaTeX template |

## Functions for the text

- `ac("KEY")` prints "long form (short form)" at the first use and the short form
  afterwards. `acp` does the same for the plural. `ace("KEY")['s]` adds an ending
  to the long form. `acs` and `acl` always print the short or the long form.
- `newsym($chi$, [Description], body: $chi(k)$)` prints a symbol and adds it to
  the list of symbols. `body` is optional.
- `short-caption([short], [long])` as a caption prints the short text in the list
  of figures and the long text at the figure.
- `num("12345.678")` and `quan("3.5 kN/cm^2")` set numbers and units. They come from
  the package [zero](https://typst.app/universe/package/zero), and the template
  sets the separators of the chosen language.
- `landscape[...]` sets its content on landscape pages.

An acronym is either the long form alone or a dictionary. `long` is required:

```typc
(
  SHM: [structural health monitoring],
  UAS: (
    short: [UAS],
    long: [unmanned aircraft system],
    short-plural: [UAS],
    long-plural: [unmanned aircraft systems],
  ),
)
```

## Differences to the LaTeX template

- The text block is 165 mm wide, as in the LaTeX PDF. The inner margin is always
  30 mm and the outer margin 15 mm. The LaTeX template has different margins on
  left-hand pages (20 mm and 25 mm).
- The syntax highlighting for SOFiSTiK CADINP is not included. It is switched off
  in the LaTeX template. You can load a syntax file with `#set raw(syntaxes: ..)`.
- Code is set in DejaVu Sans Mono by default, because Typst includes this font. See
  "Fonts" for the font of the LaTeX template.
- The text uses New Computer Modern, which Typst also includes. It is based on
  Latin Modern.
- Without Arial and Liberation Sans, the official form is set in New Computer Modern.
- The bibliography keeps the capital letters of titles as they are written in the
  BibTeX file. The LaTeX template changes them to lowercase.
- LaTeX stretches or compresses vertical space to fill a page. Typst does not.
- The sample text is new. The plot and the grid are redrawn in Typst. The LaTeX
  template shows another photo of the bridge, which must not be redistributed freely.

## License

The package, including the files in `template`, is licensed under MIT-0. The only
exception is the wordmark `src/uni-weimar-logo.svg`, see above. You can use and
change your thesis without attribution.

The sample photo `template/figures/bridge.jpg` is a crop of
[Storebaeltsbroen seen from above](https://commons.wikimedia.org/wiki/File:Storebaeltsbroen_seen_from_above.JPG)
by DrKjaergaard, who released it into the public domain.
